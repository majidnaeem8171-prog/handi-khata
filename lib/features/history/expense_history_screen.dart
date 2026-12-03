import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_state.dart';
import '../../data/models/expense_model.dart';
import '../../shared/widgets/privacy_amount.dart';
import '../expenses/add_expense_screen.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  final _searchController = TextEditingController();
  String? _selectedMemberId;
  String? _selectedCategoryId;
  DateTime? _selectedDate;
  String? _selectedMonthKey;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExpenseModel> _filteredExpenses() {
    final q = _searchController.text.trim().toLowerCase();
    return widget.appState.expenses.where((e) {
      if (_selectedMemberId != null && e.memberId != _selectedMemberId) {
        return false;
      }
      if (_selectedCategoryId != null && e.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_selectedMonthKey != null && e.monthKey != _selectedMonthKey) {
        return false;
      }
      if (_selectedDate != null) {
        final sameDay = e.purchaseDate.year == _selectedDate!.year &&
            e.purchaseDate.month == _selectedDate!.month &&
            e.purchaseDate.day == _selectedDate!.day;
        if (!sameDay) return false;
      }
      if (q.isNotEmpty) {
        final memberName =
            widget.appState.memberById(e.memberId)?.name.toLowerCase() ?? '';
        final match = e.itemName.toLowerCase().contains(q) ||
            e.categoryName.toLowerCase().contains(q) ||
            e.notes.toLowerCase().contains(q) ||
            memberName.contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _openEditExpense(ExpenseModel expense) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: Text(widget.appState.loc.tr('edit'))),
          body: AddExpenseScreen(
            appState: widget.appState,
            existingExpense: expense,
            onSaved: () => Navigator.of(ctx).pop(),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(ExpenseModel expense) async {
    final loc = widget.appState.loc;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.tr('delete')),
        content: Text('${expense.itemName} (${expense.quantity} ${expense.unit})'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.tr('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.appState.deleteExpense(expense.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.appState.loc;
    final filtered = _filteredExpenses();
    final dateFmt = DateFormat('dd MMM yyyy');
    final monthKeys = widget.appState.expenses
        .map((e) => e.monthKey)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: loc.tr('search_hint'),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              DropdownButton<String?>(
                value: _selectedMemberId,
                hint: Text(loc.tr('members')),
                items: [
                  DropdownMenuItem(value: null, child: Text('All ${loc.tr('members')}')),
                  ...widget.appState.members.map(
                    (m) => DropdownMenuItem(value: m.id, child: Text(m.name)),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedMemberId = v),
              ),
              const SizedBox(width: 10),
              DropdownButton<String?>(
                value: _selectedCategoryId,
                hint: Text(loc.tr('category')),
                items: [
                  DropdownMenuItem(value: null, child: Text('All ${loc.tr('category')}')),
                  ...widget.appState.categories.map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.localizedName(widget.appState.language)),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedCategoryId = v),
              ),
              const SizedBox(width: 10),
              DropdownButton<String?>(
                value: _selectedMonthKey,
                hint: Text(loc.tr('monthly_khata')),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All Months')),
                  ...monthKeys.map(
                    (m) => DropdownMenuItem(value: m, child: Text(m)),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedMonthKey = v),
              ),
              const SizedBox(width: 10),
              ActionChip(
                avatar: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                  _selectedDate == null
                      ? loc.tr('purchase_date')
                      : dateFmt.format(_selectedDate!),
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  setState(() => _selectedDate = picked);
                },
              ),
              if (_selectedDate != null)
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _selectedDate = null),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(child: Text(loc.tr('no_expenses_yet'))),
            ),
          )
        else
          ...filtered.map((expense) {
            final memberName =
                widget.appState.memberById(expense.memberId)?.name ?? '';
            final creatorName =
                widget.appState.memberById(expense.creatorId)?.name ?? '';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(
                    '${expense.itemName} (${expense.quantity} ${expense.unit})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${expense.categoryName} • $memberName • ${dateFmt.format(expense.purchaseDate)}\n'
                    'Creator: $creatorName • Sync: ${expense.syncStatus.value}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrivacyAmount(
                        amount: expense.totalAmount,
                        compact: true,
                        iconSize: 18,
                      ),
                      PopupMenuButton<String>(
                        onSelected: (action) {
                          if (action == 'edit') {
                            _openEditExpense(expense);
                          } else if (action == 'delete') {
                            _confirmDelete(expense);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(loc.tr('edit')),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(loc.tr('delete')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        if (widget.appState.auditLogs.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Audit History (${widget.appState.auditLogs.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...widget.appState.auditLogs.take(10).map((log) {
            final who =
                widget.appState.memberById(log.performedByMemberId)?.name ??
                    log.performedByMemberId;
            return Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.fact_check_outlined),
                title: Text('${log.entityType.toUpperCase()} • ${log.action}'),
                subtitle: Text('By $who • ${log.createdAt.toLocal()}'),
              ),
            );
          }),
        ],
      ],
    );
  }
}
