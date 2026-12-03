import 'sync_status.dart';

class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.groupId,
    required this.memberId,
    required this.purchasedById,
    required this.paidById,
    required this.creatorId,
    required this.itemName,
    required this.categoryId,
    required this.categoryName,
    required this.quantity,
    required this.unit,
    this.unitPrice,
    required this.totalAmount,
    required this.purchaseDate,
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
  final String purchasedById;
  final String paidById;
  final String creatorId;
  final String itemName;
  final String categoryId;
  final String categoryName;
  final double quantity;
  final String unit;
  final double? unitPrice;
  final double totalAmount;
  final DateTime purchaseDate;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;
  final bool isDeleted;
  final String idempotencyKey;

  String get monthKey =>
      '${purchaseDate.year.toString().padLeft(4, '0')}-${purchaseDate.month.toString().padLeft(2, '0')}';

  ExpenseModel copyWith({
    String? id,
    String? groupId,
    String? memberId,
    String? purchasedById,
    String? paidById,
    String? creatorId,
    String? itemName,
    String? categoryId,
    String? categoryName,
    double? quantity,
    String? unit,
    double? unitPrice,
    bool clearUnitPrice = false,
    double? totalAmount,
    DateTime? purchaseDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
    bool? isDeleted,
    String? idempotencyKey,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      memberId: memberId ?? this.memberId,
      purchasedById: purchasedById ?? this.purchasedById,
      paidById: paidById ?? this.paidById,
      creatorId: creatorId ?? this.creatorId,
      itemName: itemName ?? this.itemName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: clearUnitPrice ? null : (unitPrice ?? this.unitPrice),
      totalAmount: totalAmount ?? this.totalAmount,
      purchaseDate: purchaseDate ?? this.purchaseDate,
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
      'purchased_by_id': purchasedById,
      'paid_by_id': paidById,
      'creator_id': creatorId,
      'item_name': itemName,
      'category_id': categoryId,
      'category_name': categoryName,
      'quantity': quantity,
      'unit': unit,
      'unit_price': unitPrice,
      'total_amount': totalAmount,
      'purchase_date': purchaseDate.toIso8601String(),
      'month_key': monthKey,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sync_status': syncStatus.value,
      'is_deleted': isDeleted ? 1 : 0,
      'idempotency_key': idempotencyKey,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      groupId: map['group_id'] as String,
      memberId: map['member_id'] as String,
      purchasedById: map['purchased_by_id'] as String,
      paidById: map['paid_by_id'] as String,
      creatorId: map['creator_id'] as String,
      itemName: map['item_name'] as String,
      categoryId: map['category_id'] as String,
      categoryName: map['category_name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      unitPrice: (map['unit_price'] as num?)?.toDouble(),
      totalAmount: (map['total_amount'] as num).toDouble(),
      purchaseDate: DateTime.parse(map['purchase_date'] as String),
      notes: (map['notes'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.fromString(map['sync_status'] as String?),
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
      idempotencyKey: map['idempotency_key'] as String,
    );
  }
}
