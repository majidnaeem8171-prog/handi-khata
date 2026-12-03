import 'sync_status.dart';

class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.groupId,
    required this.memberId,
    required this.creatorId,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pending,
    this.isDeleted = false,
    required this.idempotencyKey,
  });

  final String id;
  final String groupId;
  final String memberId;
  final String creatorId;
  final double amount;
  final DateTime paymentDate;
  final String paymentMethod;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;
  final bool isDeleted;
  final String idempotencyKey;

  String get monthKey =>
      '${paymentDate.year.toString().padLeft(4, '0')}-${paymentDate.month.toString().padLeft(2, '0')}';

  PaymentModel copyWith({
    String? id,
    String? groupId,
    String? memberId,
    String? creatorId,
    double? amount,
    DateTime? paymentDate,
    String? paymentMethod,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
    bool? isDeleted,
    String? idempotencyKey,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      memberId: memberId ?? this.memberId,
      creatorId: creatorId ?? this.creatorId,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'member_id': memberId,
      'creator_id': creatorId,
      'amount': amount,
      'payment_date': paymentDate.toIso8601String(),
      'month_key': monthKey,
      'payment_method': paymentMethod,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sync_status': syncStatus.value,
      'is_deleted': isDeleted ? 1 : 0,
      'idempotency_key': idempotencyKey,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'] as String,
      groupId: map['group_id'] as String,
      memberId: map['member_id'] as String,
      creatorId: map['creator_id'] as String,
      amount: (map['amount'] as num).toDouble(),
      paymentDate: DateTime.parse(map['payment_date'] as String),
      paymentMethod: map['payment_method'] as String,
      notes: (map['notes'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.fromString(map['sync_status'] as String?),
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
      idempotencyKey: map['idempotency_key'] as String,
    );
  }
}
