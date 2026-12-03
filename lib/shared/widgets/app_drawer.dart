import 'package:flutter/material.dart';

import '../../app_state.dart';

enum AppSection {
  dashboard,
  addExpense,
  members,
  shoppingList,
  payments,
  monthlyKhata,
  expenseHistory,
  reports,
  settings,
}

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({
    super.key,
    required this.appState,
    required this.currentSection,
    required this.onSelectSection,
  });

  final AppState appState;
  final AppSection currentSection;
  final ValueChanged<AppSection> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final loc = appState.loc;
    final activeMember = appState.memberById(appState.activeMemberId);

    final items = <(AppSection, IconData, String)>[
      (AppSection.dashboard, Icons.dashboard_outlined, loc.tr('dashboard')),
      (AppSection.addExpense, Icons.add_shopping_cart, loc.tr('add_expense')),
      (AppSection.members, Icons.groups_outlined, loc.tr('members')),
      (AppSection.shoppingList, Icons.checklist_rtl, loc.tr('shopping_list')),
      (AppSection.payments, Icons.payments_outlined, loc.tr('payments')),
      (AppSection.monthlyKhata, Icons.calendar_month, loc.tr('monthly_khata')),
      (AppSection.expenseHistory, Icons.history, loc.tr('expense_history')),
      (AppSection.reports, Icons.picture_as_pdf_outlined, loc.tr('reports')),
      (AppSection.settings, Icons.settings_outlined, loc.tr('settings')),
    ];

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Theme.of(context).colorScheme.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.soup_kitchen_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    loc.tr('app_title'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activeMember?.name ?? 'Handi Khata',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final (section, icon, label) = items[index];
                  final selected = section == currentSection;
                  return ListTile(
                    leading: Icon(
                      icon,
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(
                      label,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    selected: selected,
                    onTap: () {
                      Navigator.pop(context);
                      onSelectSection(section);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
