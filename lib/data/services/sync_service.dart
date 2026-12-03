import 'dart:convert';

import '../models/expense_model.dart';
import '../models/payment_model.dart';
import '../models/sync_queue_item.dart';
import '../models/sync_status.dart';
import '../repositories/khata_repository.dart';

class SyncRunResult {
  const SyncRunResult({
    required this.pushedCount,
    required this.pulledCount,
    required this.failedCount,
    required this.isCloudConfigured,
    this.message,
  });

  final int pushedCount;
  final int pulledCount;
  final int failedCount;
  final bool isCloudConfigured;
  final String? message;
}

/// Abstract adapter for cloud sync (implemented by FirestoreSyncAdapter once
/// Firebase configuration is added to the project).
abstract class RemoteSyncAdapter {
  bool get isConfigured;
  Future<void> pushQueueItem(SyncQueueItem item);
  Future<List<ExpenseModel>> fetchRemoteExpenses({DateTime? since});
  Future<List<PaymentModel>> fetchRemotePayments({DateTime? since});
}

/// Default offline-only adapter used until Firebase Auth & Firestore are configured.
/// Preserves all local pending changes safely in SQLite without deleting anything.
class OfflineOnlySyncAdapter implements RemoteSyncAdapter {
  @override
  bool get isConfigured => false;

  @override
  Future<void> pushQueueItem(SyncQueueItem item) async {
    throw StateError('Firebase cloud sync is not configured yet.');
  }

  @override
  Future<List<ExpenseModel>> fetchRemoteExpenses({DateTime? since}) async =>
      const [];

  @override
  Future<List<PaymentModel>> fetchRemotePayments({DateTime? since}) async =>
      const [];
}

class SyncService {
  SyncService(this._repository, {RemoteSyncAdapter? remoteAdapter})
      : _remoteAdapter = remoteAdapter ?? OfflineOnlySyncAdapter();

  final KhataRepository _repository;
  final RemoteSyncAdapter _remoteAdapter;

  bool get isCloudConfigured => _remoteAdapter.isConfigured;

  /// Synchronizes pending local queue items and pulls remote updates.
  /// Never deletes local records if sync fails or cloud is unconfigured.
  Future<SyncRunResult> synchronize({bool isOnline = true}) async {
    if (!isOnline) {
      return SyncRunResult(
        pushedCount: 0,
        pulledCount: 0,
        failedCount: 0,
        isCloudConfigured: _remoteAdapter.isConfigured,
        message: 'Offline mode active. Changes remain safely queued in SQLite.',
      );
    }

    if (!_remoteAdapter.isConfigured) {
      return const SyncRunResult(
        pushedCount: 0,
        pulledCount: 0,
        failedCount: 0,
        isCloudConfigured: false,
        message:
            'Cloud sync not configured. See FIREBASE_SETUP.md to enable Firestore sync.',
      );
    }

    final pendingItems = await _repository.getPendingSyncItems();
    var pushed = 0;
    var failed = 0;

    for (final item in pendingItems) {
      try {
        await _remoteAdapter.pushQueueItem(item);
        await _repository.markSyncItemStatus(item, SyncStatus.synced);
        pushed++;
      } catch (e) {
        await _repository.markSyncItemStatus(
          item,
          SyncStatus.failed,
          error: e.toString(),
        );
        failed++;
      }
    }

    var pulled = 0;
    try {
      final remoteExpenses = await _remoteAdapter.fetchRemoteExpenses();
      for (final remote in remoteExpenses) {
        final applied = await _repository.upsertRemoteExpense(remote);
        if (applied) pulled++;
      }

      final remotePayments = await _remoteAdapter.fetchRemotePayments();
      for (final remote in remotePayments) {
        final applied = await _repository.upsertRemotePayment(remote);
        if (applied) pulled++;
      }
    } catch (e) {
      return SyncRunResult(
        pushedCount: pushed,
        pulledCount: pulled,
        failedCount: failed,
        isCloudConfigured: true,
        message: 'Partial sync error: $e',
      );
    }

    return SyncRunResult(
      pushedCount: pushed,
      pulledCount: pulled,
      failedCount: failed,
      isCloudConfigured: true,
      message: 'Synced $pushed pushed, $pulled pulled.',
    );
  }

  /// Helper to decode queued payload safely if needed by adapters.
  Map<String, dynamic> decodePayload(SyncQueueItem item) {
    return jsonDecode(item.payloadJson) as Map<String, dynamic>;
  }
}
