import '../../core/localization/app_language.dart';
import 'sync_status.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.groupId,
    required this.nameEn,
    required this.nameRoman,
    required this.nameUr,
    this.isCustom = false,
    this.syncStatus = SyncStatus.synced,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String groupId;
  final String nameEn;
  final String nameRoman;
  final String nameUr;
  final bool isCustom;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  String localizedName(AppLanguage language) {
    switch (language) {
      case AppLanguage.english:
        return nameEn;
      case AppLanguage.romanUrdu:
        return nameRoman.isNotEmpty ? nameRoman : nameEn;
      case AppLanguage.urdu:
        return nameUr.isNotEmpty ? nameUr : nameEn;
    }
  }

  String displayWithUrdu(AppLanguage language) {
    if (language == AppLanguage.urdu) return nameUr;
    if (nameUr.isEmpty || nameUr == localizedName(language)) {
      return localizedName(language);
    }
    return '${localizedName(language)} ($nameUr)';
  }

  CategoryModel copyWith({
    String? id,
    String? groupId,
    String? nameEn,
    String? nameRoman,
    String? nameUr,
    bool? isCustom,
    SyncStatus? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      nameEn: nameEn ?? this.nameEn,
      nameRoman: nameRoman ?? this.nameRoman,
      nameUr: nameUr ?? this.nameUr,
      isCustom: isCustom ?? this.isCustom,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'name_en': nameEn,
      'name_roman': nameRoman,
      'name_ur': nameUr,
      'is_custom': isCustom ? 1 : 0,
      'sync_status': syncStatus.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      groupId: map['group_id'] as String,
      nameEn: map['name_en'] as String,
      nameRoman: (map['name_roman'] as String?) ?? (map['name_en'] as String),
      nameUr: (map['name_ur'] as String?) ?? (map['name_en'] as String),
      isCustom: (map['is_custom'] as int? ?? 0) == 1,
      syncStatus: SyncStatus.fromString(map['sync_status'] as String?),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
