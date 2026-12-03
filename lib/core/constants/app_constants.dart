import '../../data/models/category_model.dart';
import '../../data/models/member_model.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Handi Khata';
  static const String appNameUrdu = 'ہانڈی کھاتہ';
  static const String defaultGroupId = 'handi_khata_shared_group_5';
  static const String currencySymbol = 'Rs.';
  static const String databaseName = 'handi_khata.db';
  static const int databaseVersion = 1;

  static const List<String> defaultUnits = [
    'kg',
    'g',
    'liter',
    'ml',
    'piece',
    'dozen',
    'packet',
    'plate',
    'bottle',
  ];

  static const List<String> paymentMethods = [
    'Cash',
    'EasyPaisa',
    'JazzCash',
    'Bank Transfer',
    'Other',
  ];

  /// Exact five default members as required.
  static List<MemberModel> defaultMembers({DateTime? now}) {
    final timestamp = now ?? DateTime.utc(2026, 1, 1);
    return [
      MemberModel(
        id: 'member_shahbram_lala',
        groupId: defaultGroupId,
        name: 'Shahbram Lala',
        sortOrder: 1,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      MemberModel(
        id: 'member_shahid_dasti',
        groupId: defaultGroupId,
        name: 'Shahid Dasti',
        sortOrder: 2,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      MemberModel(
        id: 'member_ehtasham_tabish',
        groupId: defaultGroupId,
        name: 'Ehtasham Tabish',
        sortOrder: 3,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      MemberModel(
        id: 'member_majid',
        groupId: defaultGroupId,
        name: 'Majid',
        sortOrder: 4,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      MemberModel(
        id: 'member_shakir',
        groupId: defaultGroupId,
        name: 'Shakir',
        sortOrder: 5,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    ];
  }

  /// Exact 14 default shopping categories with English, Roman Urdu, and Urdu labels.
  static List<CategoryModel> defaultCategories({DateTime? now}) {
    final timestamp = now ?? DateTime.utc(2026, 1, 1);
    return [
      CategoryModel(
        id: 'cat_vegetables',
        groupId: defaultGroupId,
        nameEn: 'Vegetables',
        nameRoman: 'Sabziyan',
        nameUr: 'سبزیاں',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_meat',
        groupId: defaultGroupId,
        nameEn: 'Meat',
        nameRoman: 'Gosht',
        nameUr: 'گوشت',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_chicken',
        groupId: defaultGroupId,
        nameEn: 'Chicken',
        nameRoman: 'Murghi',
        nameUr: 'مرغی',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_roti',
        groupId: defaultGroupId,
        nameEn: 'Roti',
        nameRoman: 'Roti',
        nameUr: 'روٹی',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_rice',
        groupId: defaultGroupId,
        nameEn: 'Rice',
        nameRoman: 'Chawal',
        nameUr: 'چاول',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_dahi',
        groupId: defaultGroupId,
        nameEn: 'Dahi',
        nameRoman: 'Dahi',
        nameUr: 'دہی',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_milk',
        groupId: defaultGroupId,
        nameEn: 'Milk',
        nameRoman: 'Doodh',
        nameUr: 'دودھ',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_cooking_oil',
        groupId: defaultGroupId,
        nameEn: 'Cooking Oil',
        nameRoman: 'Cooking Oil',
        nameUr: 'کوکنگ آئل',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_ghee',
        groupId: defaultGroupId,
        nameEn: 'Ghee',
        nameRoman: 'Ghee',
        nameUr: 'گھی',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_spices',
        groupId: defaultGroupId,
        nameEn: 'Spices',
        nameRoman: 'Masalay',
        nameUr: 'مصالحے',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_salt',
        groupId: defaultGroupId,
        nameEn: 'Salt',
        nameRoman: 'Namak',
        nameUr: 'نمک',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_breakfast',
        groupId: defaultGroupId,
        nameEn: 'Breakfast',
        nameRoman: 'Nashta',
        nameUr: 'ناشتہ',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_drinks',
        groupId: defaultGroupId,
        nameEn: 'Drinks',
        nameRoman: 'Mashroobat',
        nameUr: 'مشروبات',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      CategoryModel(
        id: 'cat_other',
        groupId: defaultGroupId,
        nameEn: 'Other',
        nameRoman: 'Deegar',
        nameUr: 'دیگر',
        isCustom: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    ];
  }

  /// Suggested preset kitchen items for quick autocomplete selection.
  static const Map<String, String> defaultItemSuggestions = {
    'Tomatoes': 'cat_vegetables',
    'Onions': 'cat_vegetables',
    'Potatoes': 'cat_vegetables',
    'Green Chillies': 'cat_vegetables',
    'Garlic': 'cat_vegetables',
    'Ginger': 'cat_vegetables',
    'Beef': 'cat_meat',
    'Mutton': 'cat_meat',
    'Chicken Boneless': 'cat_chicken',
    'Whole Chicken': 'cat_chicken',
    'Tandoori Roti': 'cat_roti',
    'Naan': 'cat_roti',
    'Basmati Rice': 'cat_rice',
    'Fresh Dahi': 'cat_dahi',
    'Fresh Milk': 'cat_milk',
    'Cooking Oil 1L': 'cat_cooking_oil',
    'Desi Ghee': 'cat_ghee',
    'Banaspati Ghee': 'cat_ghee',
    'Red Chilli Powder': 'cat_spices',
    'Turmeric (Haldi)': 'cat_spices',
    'Garam Masala': 'cat_spices',
    'Iodized Salt': 'cat_salt',
    'Eggs': 'cat_breakfast',
    'Bread': 'cat_breakfast',
    'Tea Leaves': 'cat_breakfast',
    'Sugar': 'cat_breakfast',
    'Water Bottle': 'cat_drinks',
    'Soft Drink': 'cat_drinks',
  };
}
