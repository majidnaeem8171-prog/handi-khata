import 'package:flutter_test/flutter_test.dart';
import 'package:handi_khata/core/constants/app_constants.dart';
import 'package:handi_khata/data/database/database_helper.dart';
import 'package:handi_khata/data/models/expense_model.dart';
import 'package:handi_khata/data/models/payment_model.dart';
import 'package:handi_khata/data/models/sync_queue_item.dart';
import 'package:handi_khata/data/models/sync_status.dart';
import 'package:handi_khata/data/repositories/khata_repository.dart';
import 'package:handi_khata/data/services/sync_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeRemoteAdapter implements RemoteSyncAdapter {
  _FakeRemoteAdapter({
    this.shouldFailPush = false,
    this.remoteExpenses = const [],
    this.remotePayments = const [],
  });

  bool shouldFailPush;
  final List<SyncQueueItem> pushedItems = [];
  final List<ExpenseModel> remoteExpenses;
  final List<PaymentModel> remotePayments;

  @override
  bool get isConfigured => true;

  @override
  Future<void> pushQueueItem(SyncQueueItem item) async {
    if (shouldFailPush) {
      throw Exception('Simulated network error');
    }
    pushedItems.add(item);
  }

  @override
  Future<List<ExpenseModel>> fetchRemoteExpenses({DateTime? since}) async =>
      remoteExpenses;

  @override
  Future<List<PaymentModel>> fetchRemotePayments({DateTime? since}) async =>
      remotePayments;
}

void main() {
  sqfliteFfiInit();

  late DatabaseHelper dbHelper;
  late KhataRepository repository;

  setUp(() async {
    dbHelper = DatabaseHelper(
      customPath: inMemoryDatabasePath,
      databaseFactoryOverride: databaseFactoryFfi,
    );
    await dbHelper.database;
    repository = KhataRepository(dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  test('offline expense add, edit, delete creates audit logs & sync queue',
      () async {
    final members = await repository.getMembers();
    expect(members.length, 5);

    final added = await repository.addExpense(
      memberId: members[0].id,
      purchasedById: members[0].id,
      paidById: members[0].id,
      creatorId: members[0].id,
      itemName: 'Tomatoes',
      categoryId: 'cat_vegetables',
      categoryName: 'Vegetables',
      quantity: 2,
      unit: 'kg',
      unitPrice: 120,
      totalAmount: 240,
      purchaseDate: DateTime.utc(2026, 3, 2),
      notes: 'Fresh',
    );

    expect(added.syncStatus, SyncStatus.pending);
    expect(await repository.getPendingSyncCount(), 1);

    final updated = await repository.updateExpense(
      added.copyWith(totalAmount: 260),
      performedByMemberId: members[1].id,
    );
    expect(updated.totalAmount, 260);
    expect(await repository.getPendingSyncCount(), 2);

    await repository.deleteExpense(
      added.id,
      performedByMemberId: members[2].id,
    );

    final activeExpenses = await repository.getExpenses();
    expect(activeExpenses, isEmpty);

    final logs = await repository.getAuditLogs();
    expect(logs.length, 3);
    expect(logs.map((l) => l.action).toSet(), {'create', 'update', 'delete'});
  });

  test('adding payment stores offline payment separately from expenses',
      () async {
    final members = await repository.getMembers();
    final payment = await repository.addPayment(
      memberId: members[3].id,
      creatorId: members[3].id,
      amount: 2000,
      paymentDate: DateTime.utc(2026, 3, 2),
      paymentMethod: 'JazzCash',
      notes: 'Monthly share',
    );

    expect(payment.amount, 2000);
    expect((await repository.getExpenses()), isEmpty);
    expect((await repository.getPayments()).length, 1);
    expect(await repository.getPendingSyncCount(), 1);
  });

  test('prevents duplicate records via idempotency key and remote upsert',
      () async {
    final members = await repository.getMembers();
    final first = await repository.addExpense(
      memberId: members[0].id,
      purchasedById: members[0].id,
      paidById: members[0].id,
      creatorId: members[0].id,
      itemName: 'Roti',
      categoryId: 'cat_roti',
      categoryName: 'Roti',
      quantity: 10,
      unit: 'piece',
      totalAmount: 200,
      purchaseDate: DateTime.utc(2026, 3, 2),
      idempotencyKey: 'unique_txn_123',
    );

    final duplicateAttempt = await repository.addExpense(
      memberId: members[0].id,
      purchasedById: members[0].id,
      paidById: members[0].id,
      creatorId: members[0].id,
      itemName: 'Roti',
      categoryId: 'cat_roti',
      categoryName: 'Roti',
      quantity: 10,
      unit: 'piece',
      totalAmount: 200,
      purchaseDate: DateTime.utc(2026, 3, 2),
      idempotencyKey: 'unique_txn_123',
    );

    expect(duplicateAttempt.id, first.id);
    expect((await repository.getExpenses()).length, 1);

    // Remote upsert with same idempotency key & older timestamp does not duplicate.
    await repository.upsertRemoteExpense(
      first.copyWith(
        id: 'remote_different_id',
        updatedAt: first.updatedAt.subtract(const Duration(minutes: 5)),
      ),
    );
    expect((await repository.getExpenses()).length, 1);
  });

  test('synchronization pushes pending changes and preserves data on failure',
      () async {
    final members = await repository.getMembers();
    await repository.addExpense(
      memberId: members[4].id,
      purchasedById: members[4].id,
      paidById: members[4].id,
      creatorId: members[4].id,
      itemName: 'Dahi',
      categoryId: 'cat_dahi',
      categoryName: 'Dahi',
      quantity: 1,
      unit: 'kg',
      totalAmount: 220,
      purchaseDate: DateTime.utc(2026, 3, 2),
    );

    // Simulate sync failure -> local data must NOT be deleted.
    final failingAdapter = _FakeRemoteAdapter(shouldFailPush: true);
    final failingSync = SyncService(repository, remoteAdapter: failingAdapter);
    final failResult = await failingSync.synchronize(isOnline: true);

    expect(failResult.failedCount, 1);
    expect((await repository.getExpenses()).length, 1);
    expect(await repository.getPendingSyncCount(), 1);

    // Now simulate online recovery with a remote expense from another member.
    final now = DateTime.now().toUtc();
    final remoteExpense = ExpenseModel(
      id: 'remote_exp_1',
      groupId: AppConstants.defaultGroupId,
      memberId: members[1].id,
      purchasedById: members[1].id,
      paidById: members[1].id,
      creatorId: members[1].id,
      itemName: 'Ghee',
      categoryId: 'cat_ghee',
      categoryName: 'Ghee',
      quantity: 1,
      unit: 'kg',
      totalAmount: 550,
      purchaseDate: now,
      createdAt: now,
      updatedAt: now,
      idempotencyKey: 'remote_idem_1',
    );

    final remotePayment = PaymentModel(
      id: 'remote_pay_1',
      groupId: AppConstants.defaultGroupId,
      memberId: members[1].id,
      creatorId: members[1].id,
      amount: 300,
      paymentDate: now,
      paymentMethod: 'Cash',
      createdAt: now,
      updatedAt: now,
      idempotencyKey: 'remote_pay_idem_1',
    );

    final workingAdapter = _FakeRemoteAdapter(
      shouldFailPush: false,
      remoteExpenses: [remoteExpense],
      remotePayments: [remotePayment],
    );
    final workingSync = SyncService(repository, remoteAdapter: workingAdapter);
    final okResult = await workingSync.synchronize(isOnline: true);

    expect(okResult.pushedCount, 1);
    expect(okResult.pulledCount, 2);
    expect(await repository.getPendingSyncCount(), 0);
    expect((await repository.getExpenses()).length, 2);
    expect((await repository.getPayments()).length, 1);
  });
}
