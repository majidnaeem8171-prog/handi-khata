import 'app_language.dart';

class AppLocalizations {
  AppLocalizations(this.language);

  final AppLanguage language;

  String tr(String key) {
    final map = _translations[key];
    if (map == null) return key;
    return map[language] ?? map[AppLanguage.english] ?? key;
  }

  static const Map<String, Map<AppLanguage, String>> _translations = {
    'app_title': {
      AppLanguage.english: 'Handi Khata',
      AppLanguage.romanUrdu: 'Handi Khata',
      AppLanguage.urdu: 'ہانڈی کھاتہ',
    },
    'shared_kitchen_ledger': {
      AppLanguage.english: 'Shared Kitchen Ledger (5 Members)',
      AppLanguage.romanUrdu: 'Mushtarka Kitchen Khata (5 Afrad)',
      AppLanguage.urdu: 'مشترکہ کچن کھاتہ (5 افراد)',
    },
    'dashboard': {
      AppLanguage.english: 'Dashboard',
      AppLanguage.romanUrdu: 'Dashboard',
      AppLanguage.urdu: 'ڈیش بورڈ',
    },
    'add_expense': {
      AppLanguage.english: 'Add Expense',
      AppLanguage.romanUrdu: 'Kharcha Darj Karein',
      AppLanguage.urdu: 'خرچہ درج کریں',
    },
    'members': {
      AppLanguage.english: 'Members',
      AppLanguage.romanUrdu: 'Afrad',
      AppLanguage.urdu: 'ممبران',
    },
    'shopping_list': {
      AppLanguage.english: 'Shopping List',
      AppLanguage.romanUrdu: 'Saman Ki List',
      AppLanguage.urdu: 'خریداری کی فہرست',
    },
    'payments': {
      AppLanguage.english: 'Payments',
      AppLanguage.romanUrdu: 'Adayegi / Payments',
      AppLanguage.urdu: 'ادائیگیاں',
    },
    'monthly_khata': {
      AppLanguage.english: 'Monthly Khata',
      AppLanguage.romanUrdu: 'Mahana Khata',
      AppLanguage.urdu: 'ماہانہ کھاتہ',
    },
    'expense_history': {
      AppLanguage.english: 'Expense History',
      AppLanguage.romanUrdu: 'Kharchon Ka Record',
      AppLanguage.urdu: 'اخراجات کی تاریخ',
    },
    'reports': {
      AppLanguage.english: 'Reports & Backup',
      AppLanguage.romanUrdu: 'Reports aur Backup',
      AppLanguage.urdu: 'رپورٹس اور بیک اپ',
    },
    'settings': {
      AppLanguage.english: 'Settings',
      AppLanguage.romanUrdu: 'Settings',
      AppLanguage.urdu: 'سیٹنگز',
    },
    'monthly_total_expenses': {
      AppLanguage.english: 'Monthly Total Expenses',
      AppLanguage.romanUrdu: 'Mahana Kul Kharcha',
      AppLanguage.urdu: 'ماہانہ کل اخراجات',
    },
    'total_payments': {
      AppLanguage.english: 'Total Payments',
      AppLanguage.romanUrdu: 'Kul Adayegi',
      AppLanguage.urdu: 'کل ادائیگیاں',
    },
    'remaining_balance': {
      AppLanguage.english: 'Remaining Balance',
      AppLanguage.romanUrdu: 'Baqaya Raqam',
      AppLanguage.urdu: 'بقایا رقم',
    },
    'individual_expenses': {
      AppLanguage.english: 'Individual Expenses',
      AppLanguage.romanUrdu: 'Har Fard Ka Kharcha',
      AppLanguage.urdu: 'انفرادی اخراجات',
    },
    'tap_eye_to_reveal': {
      AppLanguage.english: 'Tap eye icon to view',
      AppLanguage.romanUrdu: 'Dekhne ke liye aankh dabain',
      AppLanguage.urdu: 'دیکھنے کے لیے آنکھ دبائیں',
    },
    'member_name': {
      AppLanguage.english: 'Member Name',
      AppLanguage.romanUrdu: 'Fard Ka Naam',
      AppLanguage.urdu: 'ممبر کا نام',
    },
    'purchased_by': {
      AppLanguage.english: 'Purchased By',
      AppLanguage.romanUrdu: 'Kharidar',
      AppLanguage.urdu: 'خریدنے والا',
    },
    'paid_by': {
      AppLanguage.english: 'Paid By',
      AppLanguage.romanUrdu: 'Raqam Kis Ne Di',
      AppLanguage.urdu: 'ادائیگی کرنے والا',
    },
    'item_name': {
      AppLanguage.english: 'Item Name',
      AppLanguage.romanUrdu: 'Cheez Ka Naam',
      AppLanguage.urdu: 'چیز کا نام',
    },
    'category': {
      AppLanguage.english: 'Category',
      AppLanguage.romanUrdu: 'Qism / Category',
      AppLanguage.urdu: 'کیٹیگری',
    },
    'quantity': {
      AppLanguage.english: 'Quantity',
      AppLanguage.romanUrdu: 'Miqdar',
      AppLanguage.urdu: 'مقدار',
    },
    'unit': {
      AppLanguage.english: 'Unit',
      AppLanguage.romanUrdu: 'Ikai / Unit',
      AppLanguage.urdu: 'یونٹ',
    },
    'unit_price_pkr': {
      AppLanguage.english: 'Unit Price (PKR)',
      AppLanguage.romanUrdu: 'Fi Ikai Qeemat (PKR)',
      AppLanguage.urdu: 'فی یونٹ قیمت (روپے)',
    },
    'total_price_pkr': {
      AppLanguage.english: 'Total Price (PKR)',
      AppLanguage.romanUrdu: 'Kul Qeemat (PKR)',
      AppLanguage.urdu: 'کل قیمت (روپے)',
    },
    'direct_total_mode': {
      AppLanguage.english: 'Enter Total Amount Directly',
      AppLanguage.romanUrdu: 'Seedhi Kul Raqam Likhein',
      AppLanguage.urdu: 'براہ راست کل رقم درج کریں',
    },
    'auto_calc_mode': {
      AppLanguage.english: 'Auto-Calculate (Qty × Price)',
      AppLanguage.romanUrdu: 'Khud Hisab (Miqdar × Qeemat)',
      AppLanguage.urdu: 'خودکار حساب (مقدار × قیمت)',
    },
    'purchase_date': {
      AppLanguage.english: 'Purchase Date',
      AppLanguage.romanUrdu: 'Kharidari Ki Tareekh',
      AppLanguage.urdu: 'خریداری کی تاریخ',
    },
    'notes': {
      AppLanguage.english: 'Additional Notes',
      AppLanguage.romanUrdu: 'Izafi Tafseel',
      AppLanguage.urdu: 'اضافی نوٹس',
    },
    'preview_and_save': {
      AppLanguage.english: 'Preview & Save',
      AppLanguage.romanUrdu: 'Jaiza Aur Mehfooz Karein',
      AppLanguage.urdu: 'جائزہ لیں اور محفوظ کریں',
    },
    'confirm_save': {
      AppLanguage.english: 'Confirm & Save',
      AppLanguage.romanUrdu: 'Tasdeeq Aur Save',
      AppLanguage.urdu: 'تصدیق اور محفوظ کریں',
    },
    'save': {
      AppLanguage.english: 'Save',
      AppLanguage.romanUrdu: 'Save Karein',
      AppLanguage.urdu: 'محفوظ کریں',
    },
    'cancel': {
      AppLanguage.english: 'Cancel',
      AppLanguage.romanUrdu: 'Mansookh',
      AppLanguage.urdu: 'منسوخ کریں',
    },
    'edit': {
      AppLanguage.english: 'Edit',
      AppLanguage.romanUrdu: 'Tabdeel Karein',
      AppLanguage.urdu: 'ترمیم',
    },
    'delete': {
      AppLanguage.english: 'Delete',
      AppLanguage.romanUrdu: 'Hazaf Karein',
      AppLanguage.urdu: 'حذف کریں',
    },
    'payment_amount': {
      AppLanguage.english: 'Payment Amount (PKR)',
      AppLanguage.romanUrdu: 'Adayegi Ki Raqam (PKR)',
      AppLanguage.urdu: 'ادائیگی کی رقم (روپے)',
    },
    'payment_date': {
      AppLanguage.english: 'Payment Date',
      AppLanguage.romanUrdu: 'Adayegi Ki Tareekh',
      AppLanguage.urdu: 'ادائیگی کی تاریخ',
    },
    'payment_method': {
      AppLanguage.english: 'Payment Method',
      AppLanguage.romanUrdu: 'Adayegi Ka Tariqa',
      AppLanguage.urdu: 'ادائیگی کا طریقہ',
    },
    'add_payment': {
      AppLanguage.english: 'Add Payment',
      AppLanguage.romanUrdu: 'Payment Darj Karein',
      AppLanguage.urdu: 'ادائیگی درج کریں',
    },
    'calculation_mode': {
      AppLanguage.english: 'Expense Calculation Mode',
      AppLanguage.romanUrdu: 'Hisab Ka Tariqa',
      AppLanguage.urdu: 'حساب کتاب کا طریقہ',
    },
    'equal_split': {
      AppLanguage.english: 'Equal Split (5 Members)',
      AppLanguage.romanUrdu: 'Barabar Taqseem (5 Afrad)',
      AppLanguage.urdu: 'برابر تقسیم (5 ممبران)',
    },
    'individual_tracking': {
      AppLanguage.english: 'Individual Tracking',
      AppLanguage.romanUrdu: 'Har Fard Ka Alag Hisab',
      AppLanguage.urdu: 'انفرادی حساب',
    },
    'language': {
      AppLanguage.english: 'Language',
      AppLanguage.romanUrdu: 'Zuban',
      AppLanguage.urdu: 'زبان',
    },
    'theme_mode': {
      AppLanguage.english: 'Appearance',
      AppLanguage.romanUrdu: 'Theme Mode',
      AppLanguage.urdu: 'تھیم موڈ',
    },
    'light_mode': {
      AppLanguage.english: 'Light',
      AppLanguage.romanUrdu: 'Roshan (Light)',
      AppLanguage.urdu: 'لائٹ موڈ',
    },
    'dark_mode': {
      AppLanguage.english: 'Dark',
      AppLanguage.romanUrdu: 'Andhera (Dark)',
      AppLanguage.urdu: 'ڈارک موڈ',
    },
    'system_mode': {
      AppLanguage.english: 'System',
      AppLanguage.romanUrdu: 'System',
      AppLanguage.urdu: 'سسٹم',
    },
    'active_member': {
      AppLanguage.english: 'Active Phone User (Creator)',
      AppLanguage.romanUrdu: 'Mojooda Istimal Kuninda',
      AppLanguage.urdu: 'موجودہ صارف (اندراج کنندہ)',
    },
    'offline_ready': {
      AppLanguage.english: 'Offline-First SQLite Active',
      AppLanguage.romanUrdu: 'Bina Internet Kaam Kar Raha Hai',
      AppLanguage.urdu: 'آف لائن ڈیٹا بیس فعال ہے',
    },
    'pending_sync': {
      AppLanguage.english: 'Pending Sync',
      AppLanguage.romanUrdu: 'Sync Baqi Hai',
      AppLanguage.urdu: 'سنک باقی ہے',
    },
    'synced': {
      AppLanguage.english: 'Synced',
      AppLanguage.romanUrdu: 'Sync Mukammal',
      AppLanguage.urdu: 'سنک مکمل',
    },
    'sync_now': {
      AppLanguage.english: 'Sync Now',
      AppLanguage.romanUrdu: 'Abhi Sync Karein',
      AppLanguage.urdu: 'ابھی سنک کریں',
    },
    'add_custom_category': {
      AppLanguage.english: 'Add Custom Category',
      AppLanguage.romanUrdu: 'Nayi Category Shamil Karein',
      AppLanguage.urdu: 'نئی کیٹیگری شامل کریں',
    },
    'search_hint': {
      AppLanguage.english: 'Search item, category, or member...',
      AppLanguage.romanUrdu: 'Cheez, category ya naam talash karein...',
      AppLanguage.urdu: 'چیز، کیٹیگری یا نام تلاش کریں...',
    },
    'no_expenses_yet': {
      AppLanguage.english: 'No expenses recorded yet.',
      AppLanguage.romanUrdu: 'Abhi tak koi kharcha darj nahi.',
      AppLanguage.urdu: 'ابھی تک کوئی خرچہ درج نہیں ہے۔',
    },
    'no_payments_yet': {
      AppLanguage.english: 'No payments recorded yet.',
      AppLanguage.romanUrdu: 'Abhi tak koi payment darj nahi.',
      AppLanguage.urdu: 'ابھی تک کوئی ادائیگی درج نہیں ہے۔',
    },
    'quick_actions': {
      AppLanguage.english: 'Quick Actions',
      AppLanguage.romanUrdu: 'Fauri Kaam',
      AppLanguage.urdu: 'فوری کارروائیاں',
    },
    'recent_expenses': {
      AppLanguage.english: 'Recent Expenses',
      AppLanguage.romanUrdu: 'Haaliya Kharchay',
      AppLanguage.urdu: 'حالیہ اخراجات',
    },
    'payable': {
      AppLanguage.english: 'Payable',
      AppLanguage.romanUrdu: 'Dena Baqi',
      AppLanguage.urdu: 'واجب الادا',
    },
    'advance': {
      AppLanguage.english: 'Advance',
      AppLanguage.romanUrdu: 'Jama Shuda',
      AppLanguage.urdu: 'پیشگی جمع',
    },
    'settled': {
      AppLanguage.english: 'Settled',
      AppLanguage.romanUrdu: 'Hisab Barabar',
      AppLanguage.urdu: 'حساب برابر',
    },
    'export_pdf': {
      AppLanguage.english: 'Export Monthly PDF',
      AppLanguage.romanUrdu: 'Mahana PDF Banayein',
      AppLanguage.urdu: 'ماہانہ پی ڈی ایف بنائیں',
    },
    'export_excel': {
      AppLanguage.english: 'Export Excel Report',
      AppLanguage.romanUrdu: 'Excel Report Banayein',
      AppLanguage.urdu: 'ایکسل رپورٹ بنائیں',
    },
    'share_whatsapp': {
      AppLanguage.english: 'Share Summary (WhatsApp)',
      AppLanguage.romanUrdu: 'WhatsApp Par Share Karein',
      AppLanguage.urdu: 'واٹس ایپ پر شیئر کریں',
    },
    'backup_local': {
      AppLanguage.english: 'Create Local Backup',
      AppLanguage.romanUrdu: 'Local Backup Banayein',
      AppLanguage.urdu: 'مقامی بیک اپ بنائیں',
    },
    'restore_local': {
      AppLanguage.english: 'Restore From Backup',
      AppLanguage.romanUrdu: 'Backup Se Wapas Layein',
      AppLanguage.urdu: 'بیک اپ بحال کریں',
    },
    'added_by': {
      AppLanguage.english: 'Added by',
      AppLanguage.romanUrdu: 'Shamil kiya',
      AppLanguage.urdu: 'شامل کرنے والا',
    },
    'purchased': {
      AppLanguage.english: 'Purchased',
      AppLanguage.romanUrdu: 'Kharida gaya',
      AppLanguage.urdu: 'خریدا گیا',
    },
    'pending': {
      AppLanguage.english: 'Pending',
      AppLanguage.romanUrdu: 'Baqi hai',
      AppLanguage.urdu: 'باقی ہے',
    },
    'expense_saved': {
      AppLanguage.english: 'Expense saved offline!',
      AppLanguage.romanUrdu: 'Kharcha offline save ho gaya!',
      AppLanguage.urdu: 'خرچہ آف لائن محفوظ ہو گیا!',
    },
    'payment_saved': {
      AppLanguage.english: 'Payment saved offline!',
      AppLanguage.romanUrdu: 'Payment offline save ho gayi!',
      AppLanguage.urdu: 'ادائیگی آف لائن محفوظ ہو گئی!',
    },
  };
}
