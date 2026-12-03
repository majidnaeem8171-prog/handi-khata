import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_state.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/privacy_amount.dart';
import '../../shared/widgets/sync_status_badge.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigate,
  });

  final AppState appState;
  final ValueChanged<AppSection> onNavigate;

  @override
  Widget build(BuildContext context) {
    final loc = appState.loc;
    final summary = appState.currentMonthSummary;
    final activeMember = appState.memberById(appState.activeMemberId);
    final recentExpenses = appState.expenses.take(5).toList();
    final dateFmt = DateFormat('dd MMM yyyy');

    return RefreshIndicator(
      onRefresh: appState.reloadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header strip with active member and sync status
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.tr('shared_kitchen_ledger'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activeMember?.name ?? '',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              SyncStatusBadge(
                pendingCount: appState.pendingSyncCount,
                isCloudConfigured: appState.isCloudSyncConfigured,
                loc: loc,
                onTap: () async {
                  final result = await appState.triggerSync();
                  if (context.mounted && result.message != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result.message!)),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Main Monthly Summary Card (All financial amounts hidden by default)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.tr('monthly_total_expenses'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        loc.tr('tap_eye_to_reveal'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  PrivacyAmount(
                    amount: summary.totalExpenses,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.tr('total_payments'),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            PrivacyAmount(
                              amount: summary.totalPayments,
                              compact: true,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.tr('remaining_balance'),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            PrivacyAmount(
                              amount: summary.outstandingBalance,
                              compact: true,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Large Quick Action Buttons
          Text(
            loc.tr('quick_actions'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => onNavigate(AppSection.addExpense),
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(loc.tr('add_expense')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onNavigate(AppSection.payments),
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(loc.tr('payments')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.25,
            children: [
              _QuickTile(
                icon: Icons.checklist_rtl,
                label: loc.tr('shopping_list'),
                onTap: () => onNavigate(AppSection.shoppingList),
              ),
              _QuickTile(
                icon: Icons.calendar_month,
                label: loc.tr('monthly_khata'),
                onTap: () => onNavigate(AppSection.monthlyKhata),
              ),
              _QuickTile(
                icon: Icons.history,
                label: loc.tr('expense_history'),
                onTap: () => onNavigate(AppSection.expenseHistory),
              ),
              _QuickTile(
                icon: Icons.groups_outlined,
                label: loc.tr('members'),
                onTap: () => onNavigate(AppSection.members),
              ),
              _QuickTile(
                icon: Icons.picture_as_pdf_outlined,
                label: loc.tr('reports'),
                onTap: () => onNavigate(AppSection.reports),
              ),
              _QuickTile(
                icon: Icons.settings_outlined,
                label: loc.tr('settings'),
                onTap: () => onNavigate(AppSection.settings),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Individual Member Summaries (Hidden by default)
          Text(
            loc.tr('individual_expenses'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...summary.memberSummaries.map((memberSummary) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            child: Text(
                              memberSummary.member.name.substring(0, 1),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              memberSummary.member.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          _BalanceStatusChip(
                            summary: memberSummary,
                            loc: loc,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.tr('individual_expenses'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                PrivacyAmount(
                                  amount: memberSummary.expenseShare,
                                  compact: true,
                                  iconSize: 18,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.tr('remaining_balance'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                PrivacyAmount(
                                  amount: memberSummary.remainingBalance,
                                  compact: true,
                                  iconSize: 18,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),

          // Recent Expenses
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.tr('recent_expenses'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                onPressed: () => onNavigate(AppSection.expenseHistory),
                child: Text(loc.tr('expense_history')),
              ),
            ],
          ),
          if (recentExpenses.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(child: Text(loc.tr('no_expenses_yet'))),
              ),
            )
          else
            ...recentExpenses.map((expense) {
              final memberName =
                  appState.memberById(expense.memberId)?.name ?? '';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(
                      '${expense.itemName} (${expense.quantity} ${expense.unit})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${expense.categoryName} • $memberName • ${dateFmt.format(expense.purchaseDate)}',
                    ),
                    trailing: PrivacyAmount(
                      amount: expense.totalAmount,
                      compact: true,
                      iconSize: 18,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 26,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceStatusChip extends StatelessWidget {
  const _BalanceStatusChip({required this.summary, required this.loc});

  final dynamic summary;
  final dynamic loc;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;
    if (summary.isSettled) {
      label = loc.tr('settled');
      color = Colors.green;
    } else if (summary.hasPayable) {
      label = loc.tr('payable');
      color = Colors.orange.shade800;
    } else {
      label = loc.tr('advance');
      color = Colors.teal;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
