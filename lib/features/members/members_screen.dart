import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_state.dart';
import '../../shared/widgets/privacy_amount.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final loc = appState.loc;
    final summary = appState.allTimeSummary;
    final dateFmt = DateFormat('dd MMM yyyy');

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: summary.memberSummaries.length,
      itemBuilder: (context, index) {
        final item = summary.memberSummaries[index];
        final memberExpenses = appState.expenses
            .where((e) => e.memberId == item.member.id)
            .toList();

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: ExpansionTile(
              leading: CircleAvatar(
                child: Text(item.member.name.substring(0, 1)),
              ),
              title: Text(
                item.member.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${memberExpenses.length} entries',
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loc.tr('individual_expenses')),
                    PrivacyAmount(amount: item.expenseShare, compact: true),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loc.tr('total_payments')),
                    PrivacyAmount(amount: item.totalPayments, compact: true),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loc.tr('remaining_balance')),
                    PrivacyAmount(amount: item.remainingBalance, compact: true),
                  ],
                ),
                if (memberExpenses.isNotEmpty) ...[
                  const Divider(height: 20),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      loc.tr('expense_history'),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...memberExpenses.take(10).map((e) {
                    final creator =
                        appState.memberById(e.creatorId)?.name ?? e.creatorId;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${e.itemName} (${e.quantity} ${e.unit})'),
                      subtitle: Text(
                        '${dateFmt.format(e.purchaseDate)} • By $creator',
                      ),
                      trailing: PrivacyAmount(
                        amount: e.totalAmount,
                        compact: true,
                        iconSize: 16,
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
