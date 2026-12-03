import 'sync_status.dart';

class SyncQueueItem {
  const SyncQueueItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    required this.idempotencyKey,
    this.retryCount = 0,
    this.lastError,
    this.status = SyncStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String entityType; // 'expense', 'payment', 'shopping_item', 'category'
  final String entityId;
  final String operation; // 'upsert', 'delete'
  final String payloadJson;
  final String idempotencyKey;
  final int retryCount;
  final String? lastError;
  final SyncStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'operation': operation,
      'payload_json': payloadJson,
      'idempotency_key': idempotencyKey,
      'retry_count': retryCount,
      'last_error': lastError,
      'status': status.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory SyncQueueItem.fromMap(Map<String, dynamic> map) {
    return SyncQueueItem(
      id: map['id'] as String,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as String,
      operation: map['operation'] as String,
      payloadJson: map['payload_json'] as String,
      idempotencyKey: map['idempotency_key'] as String,
      retryCount: (map['retry_count'] as num?)?.toInt() ?? 0,
      lastError: map['last_error'] as String?,
      status: SyncStatus.fromString(map['status'] as String?),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
