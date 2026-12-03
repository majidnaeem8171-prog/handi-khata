import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/expenses/add_expense_screen.dart';
import 'features/history/expense_history_screen.dart';
import 'features/members/members_screen.dart';
import 'features/monthly_report/monthly_khata_screen.dart';
import 'features/payments/payments_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shopping/shopping_list_screen.dart';
import 'shared/widgets/app_drawer.dart';

class HandiKhataApp extends StatelessWidget {
  const HandiKhataApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return MaterialApp(
          title: appState.loc.tr('app_title'),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: appState.themeMode,
          locale: appState.language.flutterLocale,
          supportedLocales: const [
            Locale('en'),
            Locale('en', 'PK'),
            Locale('ur'),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            return Directionality(
              textDirection: appState.language.textDirection,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: HandiHomeShell(appState: appState),
        );
      },
    );
  }
}

class HandiHomeShell extends StatefulWidget {
  const HandiHomeShell({super.key, required this.appState});

  final AppState appState;

  @override
  State<HandiHomeShell> createState() => _HandiHomeShellState();
}

class _HandiHomeShellState extends State<HandiHomeShell> {
  AppSection _section = AppSection.dashboard;

  void _navigateTo(AppSection section) {
    setState(() => _section = section);
  }

  String _titleForSection(AppSection section) {
    final loc = widget.appState.loc;
    switch (section) {
      case AppSection.dashboard:
        return loc.tr('app_title');
      case AppSection.addExpense:
        return loc.tr('add_expense');
      case AppSection.members:
        return loc.tr('members');
      case AppSection.shoppingList:
        return loc.tr('shopping_list');
      case AppSection.payments:
        return loc.tr('payments');
      case AppSection.monthlyKhata:
        return loc.tr('monthly_khata');
      case AppSection.expenseHistory:
        return loc.tr('expense_history');
      case AppSection.reports:
        return loc.tr('reports');
      case AppSection.settings:
        return loc.tr('settings');
    }
  }

  Widget _bodyForSection(AppSection section) {
    switch (section) {
      case AppSection.dashboard:
        return DashboardScreen(
          appState: widget.appState,
          onNavigate: _navigateTo,
        );
      case AppSection.addExpense:
        return AddExpenseScreen(
          appState: widget.appState,
          onSaved: () => _navigateTo(AppSection.dashboard),
        );
      case AppSection.members:
        return MembersScreen(appState: widget.appState);
      case AppSection.shoppingList:
        return ShoppingListScreen(appState: widget.appState);
      case AppSection.payments:
        return PaymentsScreen(appState: widget.appState);
      case AppSection.monthlyKhata:
        return MonthlyKhataScreen(appState: widget.appState);
      case AppSection.expenseHistory:
        return ExpenseHistoryScreen(appState: widget.appState);
      case AppSection.reports:
        return ReportsScreen(appState: widget.appState);
      case AppSection.settings:
        return SettingsScreen(appState: widget.appState);
    }
  }

  int _bottomNavIndex(AppSection section) {
    switch (section) {
      case AppSection.dashboard:
        return 0;
      case AppSection.addExpense:
        return 1;
      case AppSection.shoppingList:
        return 2;
      case AppSection.payments:
        return 3;
      case AppSection.monthlyKhata:
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appState.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final loc = widget.appState.loc;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForSection(_section)),
        actions: [
          IconButton(
            tooltip: loc.tr('settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _navigateTo(AppSection.settings),
          ),
        ],
      ),
      drawer: AppNavigationDrawer(
        appState: widget.appState,
        currentSection: _section,
        onSelectSection: _navigateTo,
      ),
      body: _bodyForSection(_section),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomNavIndex(_section),
        onDestinationSelected: (idx) {
          const mapping = [
            AppSection.dashboard,
            AppSection.addExpense,
            AppSection.shoppingList,
            AppSection.payments,
            AppSection.monthlyKhata,
          ];
          _navigateTo(mapping[idx]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            label: loc.tr('dashboard'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            label: loc.tr('add_expense'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.checklist_rtl),
            label: loc.tr('shopping_list'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.payments_outlined),
            label: loc.tr('payments'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month),
            label: loc.tr('monthly_khata'),
          ),
        ],
      ),
    );
  }
}
