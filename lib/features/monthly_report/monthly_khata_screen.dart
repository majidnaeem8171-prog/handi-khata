import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_state.dart';
import '../../shared/widgets/privacy_amount.dart';

class MonthlyKhataScreen extends StatelessWidget {
  const MonthlyKhataScreen({super.key, required this.appState});

  final AppState appState;

  String _formatMonthTitle(String monthKey) {
    final parts = monthKey.split('-');
    final dt = DateTime(int.parse(parts[0]), int.parse(parts[1]), 1);
    return DateFormat('MMMM yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final loc = appState.loc;
    final monthKey = appState.selectedMonthKey;
    final summary = appState.summaryForMonth(monthKey);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Month Navigation
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => appState.shiftSelectedMonth(-1),
                  icon: const Icon(Icons.chevron_left, size: 28),
                  tooltip: 'Previous month',
                ),
                Text(
                  _formatMonthTitle(monthKey),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  onPressed: () => appState.shiftSelectedMonth(1),
                  icon: const Icon(Icons.chevron_right, size: 28),
                  tooltip: 'Next month',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Monthly Totals (Hidden by default)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loc.tr('monthly_total_expenses')),
                    PrivacyAmount(amount: summary.totalExpenses, compact: true),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loc.tr('total_payments')),
                    PrivacyAmount(amount: summary.totalPayments, compact: true),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loc.tr('remaining_balance')),
                    PrivacyAmount(
                      amount: summary.outstandingBalance,
                      compact: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Category-wise expenses
        Text(
          loc.tr('category'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (summary.categorySummaries.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(loc.tr('no_expenses_yet')),
            ),
          )
        else
          ...summary.categorySummaries.map(
            (cat) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(cat.categoryName),
                  subtitle: Text('${cat.entryCount} entries'),
                  trailing: PrivacyAmount(
                    amount: cat.totalAmount,
                    compact: true,
                    iconSize: 18,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),

        // Member-wise expenses
        Text(
          loc.tr('members'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ...summary.memberSummaries.map(
          (m) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                title: Text(
                  m.member.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Row(
                  children: [
                    Text('${loc.tr('total_payments')}: '),
                    Expanded(
                      child: PrivacyAmount(
                        amount: m.totalPayments,
                        compact: true,
                        iconSize: 16,
                      ),
                    ),
                  ],
                ),
                trailing: PrivacyAmount(
                  amount: m.expenseShare,
                  compact: true,
                  iconSize: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
