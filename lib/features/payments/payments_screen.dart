import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utilities/khata_calculator.dart';
import '../../shared/widgets/privacy_amount.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  Future<void> _showAddPaymentDialog() async {
    final loc = widget.appState.loc;
    final members = widget.appState.members;
    var selectedMemberId = widget.appState.activeMemberId;
    var selectedMethod = AppConstants.paymentMethods.first;
    var selectedDate = DateTime.now();
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(loc.tr('add_payment')),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: members.any((m) => m.id == selectedMemberId)
                        ? selectedMemberId
                        : members.first.id,
                    decoration:
                        InputDecoration(labelText: loc.tr('member_name')),
                    items: members
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(m.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedMemberId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        InputDecoration(labelText: loc.tr('payment_amount')),
                    validator: (v) {
                      final val = double.tryParse(v?.trim() ?? '');
                      if (val == null || val <= 0) return 'Invalid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedMethod,
                    decoration:
                        InputDecoration(labelText: loc.tr('payment_method')),
                    items: AppConstants.paymentMethods
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedMethod = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: loc.tr('payment_date'),
                        suffixIcon: const Icon(Icons.calendar_today),
                      ),
                      child: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    decoration: InputDecoration(labelText: loc.tr('notes')),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(loc.tr('cancel')),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                await widget.appState.addPayment(
                  memberId: selectedMemberId,
                  amount: double.parse(amountController.text.trim()),
                  paymentDate: selectedDate,
                  paymentMethod: selectedMethod,
                  notes: notesController.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: Text(loc.tr('save')),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.tr('payment_saved'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.appState.loc;
    final summary = widget.appState.allTimeSummary;
    final payments = widget.appState.payments;
    final dateFmt = DateFormat('dd MMM yyyy');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Calculation mode selector
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.tr('calculation_mode'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SegmentedButton<CalculationMode>(
                  segments: [
                    ButtonSegment(
                      value: CalculationMode.equalSplit,
                      label: Text(loc.tr('equal_split')),
                    ),
                    ButtonSegment(
                      value: CalculationMode.individualTracking,
                      label: Text(loc.tr('individual_tracking')),
                    ),
                  ],
                  selected: {widget.appState.calculationMode},
                  onSelectionChanged: (set) {
                    widget.appState.setCalculationMode(set.first);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Financial Totals (Hidden by default with eye icons)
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
        const SizedBox(height: 12),

        ElevatedButton.icon(
          onPressed: _showAddPaymentDialog,
          icon: const Icon(Icons.add),
          label: Text(loc.tr('add_payment')),
        ),
        const SizedBox(height: 16),

        Text(
          loc.tr('payments'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (payments.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(child: Text(loc.tr('no_payments_yet'))),
            ),
          )
        else
          ...payments.map((payment) {
            final memberName =
                widget.appState.memberById(payment.memberId)?.name ?? '';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.payments_outlined),
                  ),
                  title: Text(
                    memberName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${payment.paymentMethod} • ${dateFmt.format(payment.paymentDate)}'
                    '${payment.notes.isNotEmpty ? ' • ${payment.notes}' : ''}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrivacyAmount(
                        amount: payment.amount,
                        compact: true,
                        iconSize: 18,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            widget.appState.deletePayment(payment.id),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
