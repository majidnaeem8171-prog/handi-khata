import '../../data/models/expense_model.dart';
import '../../data/models/member_model.dart';
import '../../data/models/payment_model.dart';

enum CalculationMode {
  equalSplit('equal_split'),
  individualTracking('individual_tracking');

  const CalculationMode(this.value);
  final String value;

  static CalculationMode fromString(String? value) {
    return value == individualTracking.value
        ? CalculationMode.individualTracking
        : CalculationMode.equalSplit;
  }
}

class MemberFinancialSummary {
  const MemberFinancialSummary({
    required this.member,
    required this.directExpenses,
    required this.expenseShare,
    required this.totalPayments,
    required this.remainingBalance,
  });

  final MemberModel member;

  /// Total expenses attributed directly to this member (or paid/recorded under them).
  final double directExpenses;

  /// Effective share used in balance calculation (equal split or individual).
  final double expenseShare;

  /// Total separate payments made by this member (never mixed with purchase expenses).
  final double totalPayments;

  /// Positive = member still owes to the shared khata.
  /// Negative = member has paid an advance / excess.
  final double remainingBalance;

  bool get isSettled => remainingBalance.abs() < 0.5;
  bool get hasPayable => remainingBalance >= 0.5;
  bool get hasAdvance => remainingBalance <= -0.5;
}

class CategoryExpenseSummary {
  const CategoryExpenseSummary({
    required this.categoryId,
    required this.categoryName,
    required this.totalAmount,
    required this.entryCount,
  });

  final String categoryId;
  final String categoryName;
  final double totalAmount;
  final int entryCount;
}

class GroupKhataSummary {
  const GroupKhataSummary({
    required this.totalExpenses,
    required this.totalPayments,
    required this.outstandingBalance,
    required this.memberSummaries,
    required this.categorySummaries,
    required this.calculationMode,
  });

  final double totalExpenses;
  final double totalPayments;
  final double outstandingBalance;
  final List<MemberFinancialSummary> memberSummaries;
  final List<CategoryExpenseSummary> categorySummaries;
  final CalculationMode calculationMode;
}

class KhataCalculator {
  KhataCalculator._();

  static GroupKhataSummary calculate({
    required List<MemberModel> members,
    required List<ExpenseModel> expenses,
    required List<PaymentModel> payments,
    required CalculationMode mode,
  }) {
    final activeExpenses = expenses.where((e) => !e.isDeleted).toList();
    final activePayments = payments.where((p) => !p.isDeleted).toList();

    final totalExpenses = activeExpenses.fold<double>(
      0.0,
      (sum, item) => sum + item.totalAmount,
    );
    final totalPayments = activePayments.fold<double>(
      0.0,
      (sum, item) => sum + item.amount,
    );

    final memberCount = members.isEmpty ? 1 : members.length;
    final equalShare = totalExpenses / memberCount;

    final directExpensesByMember = <String, double>{};
    for (final expense in activeExpenses) {
      directExpensesByMember[expense.memberId] =
          (directExpensesByMember[expense.memberId] ?? 0.0) +
              expense.totalAmount;
    }

    final paymentsByMember = <String, double>{};
    for (final payment in activePayments) {
      paymentsByMember[payment.memberId] =
          (paymentsByMember[payment.memberId] ?? 0.0) + payment.amount;
    }

    final memberSummaries = members.map((member) {
      final direct = directExpensesByMember[member.id] ?? 0.0;
      final paid = paymentsByMember[member.id] ?? 0.0;
      final share = mode == CalculationMode.equalSplit ? equalShare : direct;
      final remaining = share - paid;

      return MemberFinancialSummary(
        member: member,
        directExpenses: direct,
        expenseShare: share,
        totalPayments: paid,
        remainingBalance: remaining,
      );
    }).toList();

    final categoryTotals = <String, double>{};
    final categoryNames = <String, String>{};
    final categoryCounts = <String, int>{};

    for (final expense in activeExpenses) {
      categoryTotals[expense.categoryId] =
          (categoryTotals[expense.categoryId] ?? 0.0) + expense.totalAmount;
      categoryNames[expense.categoryId] = expense.categoryName;
      categoryCounts[expense.categoryId] =
          (categoryCounts[expense.categoryId] ?? 0) + 1;
    }

    final categorySummaries = categoryTotals.entries.map((entry) {
      return CategoryExpenseSummary(
        categoryId: entry.key,
        categoryName: categoryNames[entry.key] ?? 'Other',
        totalAmount: entry.value,
        entryCount: categoryCounts[entry.key] ?? 0,
      );
    }).toList()
      ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

    return GroupKhataSummary(
      totalExpenses: totalExpenses,
      totalPayments: totalPayments,
      outstandingBalance: totalExpenses - totalPayments,
      memberSummaries: memberSummaries,
      categorySummaries: categorySummaries,
      calculationMode: mode,
    );
  }
}
