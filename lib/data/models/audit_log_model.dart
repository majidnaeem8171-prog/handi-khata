class AuditLogModel {
  const AuditLogModel({
    required this.id,
    required this.groupId,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.performedByMemberId,
    this.beforeJson,
    this.afterJson,
    required this.createdAt,
  });

  final String id;
  final String groupId;
  final String entityType; // 'expense', 'payment', 'shopping_item'
  final String entityId;
  final String action; // 'create', 'update', 'delete'
  final String performedByMemberId;
  final String? beforeJson;
  final String? afterJson;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'entity_type': entityType,
      'entity_id': entityId,
      'action': action,
      'performed_by_member_id': performedByMemberId,
      'before_json': beforeJson,
      'after_json': afterJson,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AuditLogModel.fromMap(Map<String, dynamic> map) {
    return AuditLogModel(
      id: map['id'] as String,
      groupId: map['group_id'] as String,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as String,
      action: map['action'] as String,
      performedByMemberId: map['performed_by_member_id'] as String,
      beforeJson: map['before_json'] as String?,
      afterJson: map['after_json'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
