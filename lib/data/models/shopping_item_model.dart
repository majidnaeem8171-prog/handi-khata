import 'sync_status.dart';

class ShoppingItemModel {
  const ShoppingItemModel({
    required this.id,
    required this.groupId,
    required this.itemName,
    required this.categoryId,
    required this.quantity,
    required this.unit,
    this.isPurchased = false,
    required this.addedByMemberId,
    this.purchasedByMemberId,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
    this.purchasedAt,
    this.syncStatus = SyncStatus.pending,
    this.isDeleted = false,
  });

  final String id;
  final String groupId;
  final String itemName;
  final String categoryId;
  final double quantity;
  final String unit;
  final bool isPurchased;
  final String addedByMemberId;
  final String? purchasedByMemberId;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? purchasedAt;
  final SyncStatus syncStatus;
  final bool isDeleted;

  ShoppingItemModel copyWith({
    String? id,
    String? groupId,
    String? itemName,
    String? categoryId,
    double? quantity,
    String? unit,
    bool? isPurchased,
    String? addedByMemberId,
    String? purchasedByMemberId,
    bool clearPurchasedBy = false,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? purchasedAt,
    bool clearPurchasedAt = false,
    SyncStatus? syncStatus,
    bool? isDeleted,
  }) {
    return ShoppingItemModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      itemName: itemName ?? this.itemName,
      categoryId: categoryId ?? this.categoryId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isPurchased: isPurchased ?? this.isPurchased,
      addedByMemberId: addedByMemberId ?? this.addedByMemberId,
      purchasedByMemberId: clearPurchasedBy
          ? null
          : (purchasedByMemberId ?? this.purchasedByMemberId),
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      purchasedAt: clearPurchasedAt ? null : (purchasedAt ?? this.purchasedAt),
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'item_name': itemName,
      'category_id': categoryId,
      'quantity': quantity,
      'unit': unit,
      'is_purchased': isPurchased ? 1 : 0,
      'added_by_member_id': addedByMemberId,
      'purchased_by_member_id': purchasedByMemberId,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'purchased_at': purchasedAt?.toIso8601String(),
      'sync_status': syncStatus.value,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory ShoppingItemModel.fromMap(Map<String, dynamic> map) {
    return ShoppingItemModel(
      id: map['id'] as String,
      groupId: map['group_id'] as String,
      itemName: map['item_name'] as String,
      categoryId: map['category_id'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      isPurchased: (map['is_purchased'] as int? ?? 0) == 1,
      addedByMemberId: map['added_by_member_id'] as String,
      purchasedByMemberId: map['purchased_by_member_id'] as String?,
      notes: (map['notes'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      purchasedAt: map['purchased_at'] != null
          ? DateTime.parse(map['purchased_at'] as String)
          : null,
      syncStatus: SyncStatus.fromString(map['sync_status'] as String?),
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }
}
