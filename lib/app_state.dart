import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'core/constants/app_constants.dart';
import 'core/localization/app_language.dart';
import 'core/localization/app_localizations.dart';
import 'core/utilities/khata_calculator.dart';
import 'data/models/audit_log_model.dart';
import 'data/models/category_model.dart';
import 'data/models/expense_model.dart';
import 'data/models/member_model.dart';
import 'data/models/payment_model.dart';
import 'data/models/shopping_item_model.dart';
import 'data/repositories/khata_repository.dart';
import 'data/services/report_service.dart';
import 'data/services/settings_service.dart';
import 'data/services/sync_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    required KhataRepository repository,
    required SettingsService settingsService,
    required SyncService syncService,
    required ReportService reportService,
  })  : _repository = repository,
        _settingsService = settingsService,
        _syncService = syncService,
        _reportService = reportService;

  final KhataRepository _repository;
  final SettingsService _settingsService;
  final SyncService _syncService;
  final ReportService _reportService;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AppLanguage _language = AppLanguage.english;
  AppLanguage get language => _language;
  AppLocalizations get loc => AppLocalizations(_language);

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  CalculationMode _calculationMode = CalculationMode.equalSplit;
  CalculationMode get calculationMode => _calculationMode;

  String _activeMemberId = AppConstants.defaultMembers().first.id;
  String get activeMemberId => _activeMemberId;

  List<MemberModel> _members = [];
  List<MemberModel> get members => _members;

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  List<ExpenseModel> _expenses = [];
  List<ExpenseModel> get expenses => _expenses;

  List<PaymentModel> _payments = [];
  List<PaymentModel> get payments => _payments;

  List<ShoppingItemModel> _shoppingItems = [];
  List<ShoppingItemModel> get shoppingItems => _shoppingItems;

  List<AuditLogModel> _auditLogs = [];
  List<AuditLogModel> get auditLogs => _auditLogs;

  List<String> _knownItems = [];
  List<String> get knownItems => _knownItems;

  int _pendingSyncCount = 0;
  int get pendingSyncCount => _pendingSyncCount;

  String? _lastSyncMessage;
  String? get lastSyncMessage => _lastSyncMessage;

  bool get isCloudSyncConfigured => _syncService.isCloudConfigured;
  ReportService get reportService => _reportService;
  KhataRepository get repository => _repository;

  String _selectedMonthKey = DateFormat('yyyy-MM').format(DateTime.now());
  String get selectedMonthKey => _selectedMonthKey;

  MemberModel? memberById(String id) {
    for (final m in _members) {
      if (m.id == id) return m;
    }
    return null;
  }

  CategoryModel? categoryById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<ExpenseModel> expensesForMonth(String monthKey) {
    return _expenses.where((e) => e.monthKey == monthKey).toList();
  }

  List<PaymentModel> paymentsForMonth(String monthKey) {
    return _payments.where((p) => p.monthKey == monthKey).toList();
  }

  GroupKhataSummary summaryForMonth(String monthKey) {
    return KhataCalculator.calculate(
      members: _members,
      expenses: expensesForMonth(monthKey),
      payments: paymentsForMonth(monthKey),
      mode: _calculationMode,
    );
  }

  GroupKhataSummary get allTimeSummary => KhataCalculator.calculate(
        members: _members,
        expenses: _expenses,
        payments: _payments,
        mode: _calculationMode,
      );

  GroupKhataSummary get currentMonthSummary =>
      summaryForMonth(DateFormat('yyyy-MM').format(DateTime.now()));

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _language = await _settingsService.loadLanguage();
    _themeMode = await _settingsService.loadThemeMode();
    _calculationMode = await _settingsService.loadCalculationMode();
    _activeMemberId = await _settingsService.loadActiveMemberId();

    await reloadAll();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadAll() async {
    _members = await _repository.getMembers();
    _categories = await _repository.getCategories();
    _expenses = await _repository.getExpenses();
    _payments = await _repository.getPayments();
    _shoppingItems = await _repository.getShoppingItems();
    _auditLogs = await _repository.getAuditLogs();
    _knownItems = await _repository.getKnownItemNames();
    _pendingSyncCount = await _repository.getPendingSyncCount();
    notifyListeners();
  }

  void setSelectedMonthKey(String monthKey) {
    _selectedMonthKey = monthKey;
    notifyListeners();
  }

  void shiftSelectedMonth(int deltaMonths) {
    final parts = _selectedMonthKey.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final nextDate = DateTime(year, month + deltaMonths, 1);
    _selectedMonthKey = DateFormat('yyyy-MM').format(nextDate);
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    await _settingsService.saveLanguage(lang);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _settingsService.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> setCalculationMode(CalculationMode mode) async {
    _calculationMode = mode;
    await _settingsService.saveCalculationMode(mode);
    notifyListeners();
  }

  Future<void> setActiveMemberId(String memberId) async {
    _activeMemberId = memberId;
    await _settingsService.saveActiveMemberId(memberId);
    notifyListeners();
  }

  Future<CategoryModel> addCustomCategory({
    required String nameEn,
    String? nameRoman,
    String? nameUr,
  }) async {
    final created = await _repository.addCustomCategory(
      nameEn: nameEn,
      nameRoman: nameRoman,
      nameUr: nameUr,
    );
    await reloadAll();
    return created;
  }

  Future<ExpenseModel> addExpense({
    required String memberId,
    required String purchasedById,
    required String paidById,
    required String itemName,
    required String categoryId,
    required String categoryName,
    required double quantity,
    required String unit,
    double? unitPrice,
    required double totalAmount,
    required DateTime purchaseDate,
    String notes = '',
  }) async {
    final created = await _repository.addExpense(
      memberId: memberId,
      purchasedById: purchasedById,
      paidById: paidById,
      creatorId: _activeMemberId,
      itemName: itemName,
      categoryId: categoryId,
      categoryName: categoryName,
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
      totalAmount: totalAmount,
      purchaseDate: purchaseDate,
      notes: notes,
    );
    await reloadAll();
    return created;
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    await _repository.updateExpense(
      expense,
      performedByMemberId: _activeMemberId,
    );
    await reloadAll();
  }

  Future<void> deleteExpense(String expenseId) async {
    await _repository.deleteExpense(
      expenseId,
      performedByMemberId: _activeMemberId,
    );
    await reloadAll();
  }

  Future<PaymentModel> addPayment({
    required String memberId,
    required double amount,
    required DateTime paymentDate,
    required String paymentMethod,
    String notes = '',
  }) async {
    final created = await _repository.addPayment(
      memberId: memberId,
      creatorId: _activeMemberId,
      amount: amount,
      paymentDate: paymentDate,
      paymentMethod: paymentMethod,
      notes: notes,
    );
    await reloadAll();
    return created;
  }

  Future<void> deletePayment(String paymentId) async {
    await _repository.deletePayment(
      paymentId,
      performedByMemberId: _activeMemberId,
    );
    await reloadAll();
  }

  Future<void> addShoppingItem({
    required String itemName,
    required String categoryId,
    required double quantity,
    required String unit,
    String notes = '',
  }) async {
    await _repository.addShoppingItem(
      itemName: itemName,
      categoryId: categoryId,
      quantity: quantity,
      unit: unit,
      addedByMemberId: _activeMemberId,
      notes: notes,
    );
    await reloadAll();
  }

  Future<void> toggleShoppingItemPurchased(ShoppingItemModel item) async {
    final now = DateTime.now().toUtc();
    final nextPurchased = !item.isPurchased;
    await _repository.updateShoppingItem(
      item.copyWith(
        isPurchased: nextPurchased,
        purchasedByMemberId: nextPurchased ? _activeMemberId : null,
        clearPurchasedBy: !nextPurchased,
        purchasedAt: nextPurchased ? now : null,
        clearPurchasedAt: !nextPurchased,
      ),
    );
    await reloadAll();
  }

  Future<void> updateShoppingItem(ShoppingItemModel item) async {
    await _repository.updateShoppingItem(item);
    await reloadAll();
  }

  Future<void> deleteShoppingItem(String id) async {
    await _repository.deleteShoppingItem(id);
    await reloadAll();
  }

  Future<SyncRunResult> triggerSync({bool isOnline = true}) async {
    final result = await _syncService.synchronize(isOnline: isOnline);
    _lastSyncMessage = result.message;
    await reloadAll();
    return result;
  }
}
