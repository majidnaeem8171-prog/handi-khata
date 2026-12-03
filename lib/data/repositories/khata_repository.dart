import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/audit_log_model.dart';
import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../models/member_model.dart';
import '../models/payment_model.dart';
import '../models/shopping_item_model.dart';
import '../models/sync_queue_item.dart';
import '../models/sync_status.dart';

class KhataRepository {
  KhataRepository(this._dbHelper, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final DatabaseHelper _dbHelper;
  final Uuid _uuid;

  Future<List<MemberModel>> getMembers() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'members',
      where: 'is_active = 1',
      orderBy: 'sort_order ASC',
    );
    return rows.map(MemberModel.fromMap).toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'categories',
      orderBy: 'is_custom ASC, created_at ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<CategoryModel> addCustomCategory({
    required String nameEn,
    String? nameRoman,
    String? nameUr,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final category = CategoryModel(
      id: 'cat_custom_${_uuid.v4()}',
      groupId: AppConstants.defaultGroupId,
      nameEn: nameEn.trim(),
      nameRoman: (nameRoman?.trim().isNotEmpty ?? false)
          ? nameRoman!.trim()
          : nameEn.trim(),
      nameUr: (nameUr?.trim().isNotEmpty ?? false)
          ? nameUr!.trim()
          : nameEn.trim(),
      isCustom: true,
      syncStatus: SyncStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('categories', category.toMap());
      await _enqueueSync(
        txn,
        entityType: 'category',
        entityId: category.id,
        operation: 'upsert',
        payload: category.toMap(),
        idempotencyKey: category.id,
        now: now,
      );
    });
    return category;
  }

  Future<List<ExpenseModel>> getExpenses({
    String? monthKey,
    String? memberId,
    String? categoryId,
    String? searchQuery,
    bool includeDeleted = false,
  }) async {
    final db = await _dbHelper.database;
    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (!includeDeleted) {
      whereParts.add('is_deleted = 0');
    }
    if (monthKey != null && monthKey.isNotEmpty) {
      whereParts.add('month_key = ?');
      whereArgs.add(monthKey);
    }
    if (memberId != null && memberId.isNotEmpty) {
      whereParts.add('member_id = ?');
      whereArgs.add(memberId);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      whereParts.add('category_id = ?');
      whereArgs.add(categoryId);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim().toLowerCase()}%';
      whereParts.add(
        '(LOWER(item_name) LIKE ? OR LOWER(category_name) LIKE ? OR LOWER(notes) LIKE ?)',
      );
      whereArgs.addAll([q, q, q]);
    }

    final rows = await db.query(
      'expenses',
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'purchase_date DESC, created_at DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<List<String>> getKnownItemNames() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT DISTINCT item_name FROM expenses
      WHERE is_deleted = 0
      ORDER BY item_name ASC
    ''');
    final dbItems = rows
        .map((r) => r['item_name'] as String)
        .where((s) => s.trim().isNotEmpty);
    final combined = <String>{
      ...AppConstants.defaultItemSuggestions.keys,
      ...dbItems,
    }.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return combined;
  }

  Future<ExpenseModel> addExpense({
    required String memberId,
    required String purchasedById,
    required String paidById,
    required String creatorId,
    required String itemName,
    required String categoryId,
    required String categoryName,
    required double quantity,
    required String unit,
    double? unitPrice,
    required double totalAmount,
    required DateTime purchaseDate,
    String notes = '',
    String? idempotencyKey,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final key = idempotencyKey ?? _uuid.v4();

    // Prevent duplicate creation when the same idempotencyKey already exists locally.
    final existing = await db.query(
      'expenses',
      where: 'idempotency_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return ExpenseModel.fromMap(existing.first);
    }

    final expense = ExpenseModel(
      id: _uuid.v4(),
      groupId: AppConstants.defaultGroupId,
      memberId: memberId,
      purchasedById: purchasedById,
      paidById: paidById,
      creatorId: creatorId,
      itemName: itemName.trim(),
      categoryId: categoryId,
      categoryName: categoryName,
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
      totalAmount: totalAmount,
      purchaseDate: purchaseDate,
      notes: notes.trim(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      isDeleted: false,
      idempotencyKey: key,
    );

    await db.transaction((txn) async {
      await txn.insert('expenses', expense.toMap());
      await _writeAuditLog(
        txn,
        entityType: 'expense',
        entityId: expense.id,
        action: 'create',
        performedByMemberId: creatorId,
        afterMap: expense.toMap(),
        now: now,
      );
      await _enqueueSync(
        txn,
        entityType: 'expense',
        entityId: expense.id,
        operation: 'upsert',
        payload: expense.toMap(),
        idempotencyKey: expense.idempotencyKey,
        now: now,
      );
    });

    return expense;
  }

  Future<ExpenseModel> updateExpense(
    ExpenseModel updated, {
    required String performedByMemberId,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final existingRows = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [updated.id],
      limit: 1,
    );
    final beforeMap = existingRows.isNotEmpty ? existingRows.first : null;

    final nextExpense = updated.copyWith(
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    await db.transaction((txn) async {
      await txn.update(
        'expenses',
        nextExpense.toMap(),
        where: 'id = ?',
        whereArgs: [nextExpense.id],
      );
      await _writeAuditLog(
        txn,
        entityType: 'expense',
        entityId: nextExpense.id,
        action: 'update',
        performedByMemberId: performedByMemberId,
        beforeMap: beforeMap,
        afterMap: nextExpense.toMap(),
        now: now,
      );
      await _enqueueSync(
        txn,
        entityType: 'expense',
        entityId: nextExpense.id,
        operation: 'upsert',
        payload: nextExpense.toMap(),
        idempotencyKey: '${nextExpense.idempotencyKey}_${now.microsecondsSinceEpoch}',
        now: now,
      );
    });

    return nextExpense;
  }

  Future<void> deleteExpense(
    String expenseId, {
    required String performedByMemberId,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final existingRows = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [expenseId],
      limit: 1,
    );
    if (existingRows.isEmpty) return;

    final before = ExpenseModel.fromMap(existingRows.first);
    final deleted = before.copyWith(
      isDeleted: true,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    await db.transaction((txn) async {
      await txn.update(
        'expenses',
        deleted.toMap(),
        where: 'id = ?',
        whereArgs: [expenseId],
      );
      await _writeAuditLog(
        txn,
        entityType: 'expense',
        entityId: expenseId,
        action: 'delete',
        performedByMemberId: performedByMemberId,
        beforeMap: before.toMap(),
        afterMap: deleted.toMap(),
        now: now,
      );
      await _enqueueSync(
        txn,
        entityType: 'expense',
        entityId: expenseId,
        operation: 'delete',
        payload: deleted.toMap(),
        idempotencyKey: '${deleted.idempotencyKey}_del_${now.microsecondsSinceEpoch}',
        now: now,
      );
    });
  }

  Future<List<PaymentModel>> getPayments({
    String? monthKey,
    String? memberId,
    bool includeDeleted = false,
  }) async {
    final db = await _dbHelper.database;
    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (!includeDeleted) {
      whereParts.add('is_deleted = 0');
    }
    if (monthKey != null && monthKey.isNotEmpty) {
      whereParts.add('month_key = ?');
      whereArgs.add(monthKey);
    }
    if (memberId != null && memberId.isNotEmpty) {
      whereParts.add('member_id = ?');
      whereArgs.add(memberId);
    }

    final rows = await db.query(
      'payments',
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'payment_date DESC, created_at DESC',
    );
    return rows.map(PaymentModel.fromMap).toList();
  }

  Future<PaymentModel> addPayment({
    required String memberId,
    required String creatorId,
    required double amount,
    required DateTime paymentDate,
    required String paymentMethod,
    String notes = '',
    String? idempotencyKey,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final key = idempotencyKey ?? _uuid.v4();

    final existing = await db.query(
      'payments',
      where: 'idempotency_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return PaymentModel.fromMap(existing.first);
    }

    final payment = PaymentModel(
      id: _uuid.v4(),
      groupId: AppConstants.defaultGroupId,
      memberId: memberId,
      creatorId: creatorId,
      amount: amount,
      paymentDate: paymentDate,
      paymentMethod: paymentMethod,
      notes: notes.trim(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      isDeleted: false,
      idempotencyKey: key,
    );

    await db.transaction((txn) async {
      await txn.insert('payments', payment.toMap());
      await _writeAuditLog(
        txn,
        entityType: 'payment',
        entityId: payment.id,
        action: 'create',
        performedByMemberId: creatorId,
        afterMap: payment.toMap(),
        now: now,
      );
      await _enqueueSync(
        txn,
        entityType: 'payment',
        entityId: payment.id,
        operation: 'upsert',
        payload: payment.toMap(),
        idempotencyKey: payment.idempotencyKey,
        now: now,
      );
    });

    return payment;
  }

  Future<void> deletePayment(
    String paymentId, {
    required String performedByMemberId,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final rows = await db.query(
      'payments',
      where: 'id = ?',
      whereArgs: [paymentId],
      limit: 1,
    );
    if (rows.isEmpty) return;

    final before = PaymentModel.fromMap(rows.first);
    final deleted = before.copyWith(
      isDeleted: true,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    await db.transaction((txn) async {
      await txn.update(
        'payments',
        deleted.toMap(),
        where: 'id = ?',
        whereArgs: [paymentId],
      );
      await _writeAuditLog(
        txn,
        entityType: 'payment',
        entityId: paymentId,
        action: 'delete',
        performedByMemberId: performedByMemberId,
        beforeMap: before.toMap(),
        afterMap: deleted.toMap(),
        now: now,
      );
      await _enqueueSync(
        txn,
        entityType: 'payment',
        entityId: paymentId,
        operation: 'delete',
        payload: deleted.toMap(),
        idempotencyKey: '${deleted.idempotencyKey}_del_${now.microsecondsSinceEpoch}',
        now: now,
      );
    });
  }

  Future<List<ShoppingItemModel>> getShoppingItems() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'shopping_items',
      where: 'is_deleted = 0',
      orderBy: 'is_purchased ASC, created_at DESC',
    );
    return rows.map(ShoppingItemModel.fromMap).toList();
  }

  Future<ShoppingItemModel> addShoppingItem({
    required String itemName,
    required String categoryId,
    required double quantity,
    required String unit,
    required String addedByMemberId,
    String notes = '',
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final item = ShoppingItemModel(
      id: _uuid.v4(),
      groupId: AppConstants.defaultGroupId,
      itemName: itemName.trim(),
      categoryId: categoryId,
      quantity: quantity,
      unit: unit,
      isPurchased: false,
      addedByMemberId: addedByMemberId,
      notes: notes.trim(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    await db.transaction((txn) async {
      await txn.insert('shopping_items', item.toMap());
      await _enqueueSync(
        txn,
        entityType: 'shopping_item',
        entityId: item.id,
        operation: 'upsert',
        payload: item.toMap(),
        idempotencyKey: item.id,
        now: now,
      );
    });
    return item;
  }

  Future<ShoppingItemModel> updateShoppingItem(ShoppingItemModel item) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final updated = item.copyWith(
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );
    await db.transaction((txn) async {
      await txn.update(
        'shopping_items',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
      await _enqueueSync(
        txn,
        entityType: 'shopping_item',
        entityId: updated.id,
        operation: 'upsert',
        payload: updated.toMap(),
        idempotencyKey: '${updated.id}_${now.microsecondsSinceEpoch}',
        now: now,
      );
    });
    return updated;
  }

  Future<void> deleteShoppingItem(String id) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    final rows = await db.query(
      'shopping_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;

    final existing = ShoppingItemModel.fromMap(rows.first);
    final deleted = existing.copyWith(
      isDeleted: true,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    await db.transaction((txn) async {
      await txn.update(
        'shopping_items',
        deleted.toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
      await _enqueueSync(
        txn,
        entityType: 'shopping_item',
        entityId: id,
        operation: 'delete',
        payload: deleted.toMap(),
        idempotencyKey: '${id}_del_${now.microsecondsSinceEpoch}',
        now: now,
      );
    });
  }

  Future<List<AuditLogModel>> getAuditLogs({int limit = 100}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'audit_logs',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(AuditLogModel.fromMap).toList();
  }

  Future<List<SyncQueueItem>> getPendingSyncItems() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'sync_queue',
      where: 'status != ?',
      whereArgs: [SyncStatus.synced.value],
      orderBy: 'created_at ASC',
    );
    return rows.map(SyncQueueItem.fromMap).toList();
  }

  Future<int> getPendingSyncCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM sync_queue WHERE status != ?',
      [SyncStatus.synced.value],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Inserts or updates a remote expense while preventing duplicate records
  /// and preserving newer local edits.
  Future<bool> upsertRemoteExpense(ExpenseModel remote) async {
    final db = await _dbHelper.database;
    final existing = await db.query(
      'expenses',
      where: 'id = ? OR idempotency_key = ?',
      whereArgs: [remote.id, remote.idempotencyKey],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert(
        'expenses',
        remote.copyWith(syncStatus: SyncStatus.synced).toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      return true;
    }

    final local = ExpenseModel.fromMap(existing.first);
    if (remote.updatedAt.isAfter(local.updatedAt)) {
      await db.update(
        'expenses',
        remote.copyWith(id: local.id, syncStatus: SyncStatus.synced).toMap(),
        where: 'id = ?',
        whereArgs: [local.id],
      );
      return true;
    }
    return false;
  }

  /// Inserts or updates a remote payment while preventing duplicate records.
  Future<bool> upsertRemotePayment(PaymentModel remote) async {
    final db = await _dbHelper.database;
    final existing = await db.query(
      'payments',
      where: 'id = ? OR idempotency_key = ?',
      whereArgs: [remote.id, remote.idempotencyKey],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert(
        'payments',
        remote.copyWith(syncStatus: SyncStatus.synced).toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      return true;
    }

    final local = PaymentModel.fromMap(existing.first);
    if (remote.updatedAt.isAfter(local.updatedAt)) {
      await db.update(
        'payments',
        remote.copyWith(id: local.id, syncStatus: SyncStatus.synced).toMap(),
        where: 'id = ?',
        whereArgs: [local.id],
      );
      return true;
    }
    return false;
  }

  Future<void> markSyncItemStatus(
    SyncQueueItem item,
    SyncStatus status, {
    String? error,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc();
    await db.transaction((txn) async {
      await txn.update(
        'sync_queue',
        {
          'status': status.value,
          'retry_count':
              status == SyncStatus.failed ? item.retryCount + 1 : item.retryCount,
          'last_error': error,
          'updated_at': now.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [item.id],
      );

      final table = _tableForEntityType(item.entityType);
      if (table != null) {
        await txn.update(
          table,
          {'sync_status': status.value},
          where: 'id = ?',
          whereArgs: [item.entityId],
        );
      }
    });
  }

  Future<Map<String, dynamic>> exportBackupPayload() async {
    final db = await _dbHelper.database;
    return {
      'version': AppConstants.databaseVersion,
      'group_id': AppConstants.defaultGroupId,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'members': await db.query('members'),
      'categories': await db.query('categories'),
      'expenses': await db.query('expenses'),
      'payments': await db.query('payments'),
      'shopping_items': await db.query('shopping_items'),
      'audit_logs': await db.query('audit_logs'),
    };
  }

  Future<void> restoreBackupPayload(Map<String, dynamic> payload) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('expenses');
      await txn.delete('payments');
      await txn.delete('shopping_items');
      await txn.delete('audit_logs');
      await txn.delete('sync_queue');

      final categories =
          (payload['categories'] as List<dynamic>? ?? const []);
      for (final row in categories) {
        await txn.insert(
          'categories',
          Map<String, dynamic>.from(row as Map),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final expenses = (payload['expenses'] as List<dynamic>? ?? const []);
      for (final row in expenses) {
        await txn.insert(
          'expenses',
          Map<String, dynamic>.from(row as Map),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final payments = (payload['payments'] as List<dynamic>? ?? const []);
      for (final row in payments) {
        await txn.insert(
          'payments',
          Map<String, dynamic>.from(row as Map),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final shopping =
          (payload['shopping_items'] as List<dynamic>? ?? const []);
      for (final row in shopping) {
        await txn.insert(
          'shopping_items',
          Map<String, dynamic>.from(row as Map),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final logs = (payload['audit_logs'] as List<dynamic>? ?? const []);
      for (final row in logs) {
        await txn.insert(
          'audit_logs',
          Map<String, dynamic>.from(row as Map),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
    await _dbHelper.seedDefaultData(db);
  }

  String? _tableForEntityType(String entityType) {
    switch (entityType) {
      case 'expense':
        return 'expenses';
      case 'payment':
        return 'payments';
      case 'shopping_item':
        return 'shopping_items';
      case 'category':
        return 'categories';
      default:
        return null;
    }
  }

  Future<void> _writeAuditLog(
    Transaction txn, {
    required String entityType,
    required String entityId,
    required String action,
    required String performedByMemberId,
    Map<String, dynamic>? beforeMap,
    Map<String, dynamic>? afterMap,
    required DateTime now,
  }) async {
    final log = AuditLogModel(
      id: _uuid.v4(),
      groupId: AppConstants.defaultGroupId,
      entityType: entityType,
      entityId: entityId,
      action: action,
      performedByMemberId: performedByMemberId,
      beforeJson: beforeMap == null ? null : jsonEncode(beforeMap),
      afterJson: afterMap == null ? null : jsonEncode(afterMap),
      createdAt: now,
    );
    await txn.insert('audit_logs', log.toMap());
  }

  Future<void> _enqueueSync(
    Transaction txn, {
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
    required String idempotencyKey,
    required DateTime now,
  }) async {
    final item = SyncQueueItem(
      id: _uuid.v4(),
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payloadJson: jsonEncode(payload),
      idempotencyKey: idempotencyKey,
      status: SyncStatus.pending,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('sync_queue', item.toMap());
  }
}
