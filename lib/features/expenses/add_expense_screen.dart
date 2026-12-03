import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utilities/currency_formatter.dart';
import '../../data/models/category_model.dart';
import '../../data/models/expense_model.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({
    super.key,
    required this.appState,
    this.existingExpense,
    this.onSaved,
  });

  final AppState appState;
  final ExpenseModel? existingExpense;
  final VoidCallback? onSaved;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController();
  final _totalController = TextEditingController();
  final _notesController = TextEditingController();

  late String _memberId;
  late String _purchasedById;
  late String _paidById;
  late String _categoryId;
  late String _unit;
  late DateTime _purchaseDate;
  bool _directTotalEntry = false;
  bool _isSaving = false;
  int _autocompleteResetKey = 0;

  @override
  void initState() {
    super.initState();
    final members = widget.appState.members;
    final defaultMemberId = members.isNotEmpty
        ? widget.appState.activeMemberId
        : AppConstants.defaultMembers().first.id;
    final categories = widget.appState.categories;
    final defaultCatId =
        categories.isNotEmpty ? categories.first.id : 'cat_vegetables';

    final existing = widget.existingExpense;
    if (existing != null) {
      _memberId = existing.memberId;
      _purchasedById = existing.purchasedById;
      _paidById = existing.paidById;
      _categoryId = existing.categoryId;
      _unit = existing.unit;
      _purchaseDate = existing.purchaseDate;
      _itemController.text = existing.itemName;
      _qtyController.text = existing.quantity.toString();
      if (existing.unitPrice != null) {
        _unitPriceController.text = existing.unitPrice.toString();
        _directTotalEntry = false;
      } else {
        _directTotalEntry = true;
      }
      _totalController.text = existing.totalAmount.toStringAsFixed(2);
      _notesController.text = existing.notes;
    } else {
      _memberId = defaultMemberId;
      _purchasedById = defaultMemberId;
      _paidById = defaultMemberId;
      _categoryId = defaultCatId;
      _unit = AppConstants.defaultUnits.first;
      _purchaseDate = DateTime.now();
    }

    _qtyController.addListener(_recalculateIfNeeded);
    _unitPriceController.addListener(_recalculateIfNeeded);
  }

  @override
  void dispose() {
    _itemController.dispose();
    _qtyController.dispose();
    _unitPriceController.dispose();
    _totalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _recalculateIfNeeded() {
    if (_directTotalEntry) return;
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text.trim());
    if (qty > 0 && unitPrice != null && unitPrice >= 0) {
      final total = qty * unitPrice;
      _totalController.text = total.toStringAsFixed(2);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _purchaseDate = picked);
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final enController = TextEditingController();
    final urController = TextEditingController();
    final loc = widget.appState.loc;

    final created = await showDialog<CategoryModel>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.tr('add_custom_category')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: enController,
              decoration: const InputDecoration(
                labelText: 'Category Name (English / Roman)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: urController,
              decoration: const InputDecoration(
                labelText: 'Urdu Label (Optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.tr('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              if (enController.text.trim().isEmpty) return;
              final cat = await widget.appState.addCustomCategory(
                nameEn: enController.text.trim(),
                nameRoman: enController.text.trim(),
                nameUr: urController.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx, cat);
            },
            child: Text(loc.tr('save')),
          ),
        ],
      ),
    );

    if (created != null && mounted) {
      setState(() => _categoryId = created.id);
    }
  }

  Future<void> _previewAndSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final loc = widget.appState.loc;
    final qty = double.tryParse(_qtyController.text.trim()) ?? 1;
    final unitPrice = _directTotalEntry
        ? null
        : double.tryParse(_unitPriceController.text.trim());
    final total = double.tryParse(_totalController.text.trim()) ?? 0;

    final category = widget.appState.categoryById(_categoryId) ??
        widget.appState.categories.first;
    final memberName = widget.appState.memberById(_memberId)?.name ?? '';
    final purchasedByName =
        widget.appState.memberById(_purchasedById)?.name ?? '';
    final paidByName = widget.appState.memberById(_paidById)?.name ?? '';
    final dateFmt = DateFormat('dd MMM yyyy');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.tr('preview_and_save')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _PreviewRow(loc.tr('item_name'), _itemController.text.trim()),
              _PreviewRow(
                loc.tr('category'),
                category.displayWithUrdu(widget.appState.language),
              ),
              _PreviewRow(loc.tr('quantity'), '$qty $_unit'),
              if (unitPrice != null)
                _PreviewRow(
                  loc.tr('unit_price_pkr'),
                  CurrencyFormatter.formatPkr(unitPrice),
                ),
              _PreviewRow(
                loc.tr('total_price_pkr'),
                CurrencyFormatter.formatPkr(total),
              ),
              _PreviewRow(loc.tr('member_name'), memberName),
              _PreviewRow(loc.tr('purchased_by'), purchasedByName),
              _PreviewRow(loc.tr('paid_by'), paidByName),
              _PreviewRow(loc.tr('purchase_date'), dateFmt.format(_purchaseDate)),
              if (_notesController.text.trim().isNotEmpty)
                _PreviewRow(loc.tr('notes'), _notesController.text.trim()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.tr('confirm_save')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSaving = true);
    try {
      final existing = widget.existingExpense;
      if (existing != null) {
        await widget.appState.updateExpense(
          existing.copyWith(
            memberId: _memberId,
            purchasedById: _purchasedById,
            paidById: _paidById,
            itemName: _itemController.text.trim(),
            categoryId: category.id,
            categoryName: category.nameEn,
            quantity: qty,
            unit: _unit,
            unitPrice: unitPrice,
            clearUnitPrice: unitPrice == null,
            totalAmount: total,
            purchaseDate: _purchaseDate,
            notes: _notesController.text.trim(),
          ),
        );
      } else {
        await widget.appState.addExpense(
          memberId: _memberId,
          purchasedById: _purchasedById,
          paidById: _paidById,
          itemName: _itemController.text.trim(),
          categoryId: category.id,
          categoryName: category.nameEn,
          quantity: qty,
          unit: _unit,
          unitPrice: unitPrice,
          totalAmount: total,
          purchaseDate: _purchaseDate,
          notes: _notesController.text.trim(),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.tr('expense_saved'))),
        );
        if (existing == null) {
          _itemController.clear();
          _unitPriceController.clear();
          _totalController.clear();
          _notesController.clear();
          _qtyController.text = '1';
          setState(() => _autocompleteResetKey++);
        }
        widget.onSaved?.call();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.appState.loc;
    final members = widget.appState.members;
    final categories = widget.appState.categories;
    final knownItems = widget.appState.knownItems;
    final dateFmt = DateFormat('dd MMM yyyy');

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Member Name Dropdown
          DropdownButtonFormField<String>(
            value: members.any((m) => m.id == _memberId) ? _memberId : null,
            decoration: InputDecoration(labelText: loc.tr('member_name')),
            items: members
                .map(
                  (m) => DropdownMenuItem(value: m.id, child: Text(m.name)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _memberId = v);
            },
          ),
          const SizedBox(height: 12),

          // Purchased By & Paid By
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: members.any((m) => m.id == _purchasedById)
                      ? _purchasedById
                      : null,
                  decoration: InputDecoration(labelText: loc.tr('purchased_by')),
                  items: members
                      .map(
                        (m) =>
                            DropdownMenuItem(value: m.id, child: Text(m.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _purchasedById = v);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value:
                      members.any((m) => m.id == _paidById) ? _paidById : null,
                  decoration: InputDecoration(labelText: loc.tr('paid_by')),
                  items: members
                      .map(
                        (m) =>
                            DropdownMenuItem(value: m.id, child: Text(m.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _paidById = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Item Name with Autocomplete (existing items OR brand new item)
          Autocomplete<String>(
            key: ValueKey(_autocompleteResetKey),
            initialValue: TextEditingValue(text: _itemController.text),
            optionsBuilder: (textEditingValue) {
              final query = textEditingValue.text.trim().toLowerCase();
              if (query.isEmpty) return knownItems.take(12);
              return knownItems.where(
                (item) => item.toLowerCase().contains(query),
              );
            },
            onSelected: (selected) {
              _itemController.text = selected;
              final suggestedCat =
                  AppConstants.defaultItemSuggestions[selected];
              if (suggestedCat != null &&
                  categories.any((c) => c.id == suggestedCat)) {
                setState(() => _categoryId = suggestedCat);
              }
            },
            fieldViewBuilder: (ctx, controller, focusNode, onSubmitted) {
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  labelText: loc.tr('item_name'),
                  hintText: 'e.g., Tomatoes, Chicken, Roti...',
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                onChanged: (v) => _itemController.text = v,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              );
            },
          ),
          const SizedBox(height: 12),

          // Category dropdown + Add Custom Category button
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: categories.any((c) => c.id == _categoryId)
                      ? _categoryId
                      : null,
                  decoration: InputDecoration(labelText: loc.tr('category')),
                  items: categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            c.displayWithUrdu(widget.appState.language),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _categoryId = v);
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _showAddCategoryDialog,
                tooltip: loc.tr('add_custom_category'),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Quantity & Unit
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _qtyController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: loc.tr('quantity')),
                  validator: (v) {
                    final numVal = double.tryParse(v?.trim() ?? '');
                    if (numVal == null || numVal <= 0) return 'Invalid qty';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  value: AppConstants.defaultUnits.contains(_unit)
                      ? _unit
                      : AppConstants.defaultUnits.first,
                  decoration: InputDecoration(labelText: loc.tr('unit')),
                  items: AppConstants.defaultUnits
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _unit = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Auto-calc vs Direct Total Switch
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              _directTotalEntry
                  ? loc.tr('direct_total_mode')
                  : loc.tr('auto_calc_mode'),
            ),
            value: _directTotalEntry,
            onChanged: (val) {
              setState(() {
                _directTotalEntry = val;
                if (!val) _recalculateIfNeeded();
              });
            },
          ),

          if (!_directTotalEntry) ...[
            TextFormField(
              controller: _unitPriceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: loc.tr('unit_price_pkr')),
              validator: (v) {
                if (_directTotalEntry) return null;
                final val = double.tryParse(v?.trim() ?? '');
                if (val == null || val <= 0) return 'Enter valid price';
                return null;
              },
            ),
            const SizedBox(height: 12),
          ],

          TextFormField(
            controller: _totalController,
            readOnly: !_directTotalEntry,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: loc.tr('total_price_pkr')),
            validator: (v) {
              final val = double.tryParse(v?.trim() ?? '');
              if (val == null || val <= 0) return 'Enter valid total';
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Purchase Date
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: loc.tr('purchase_date'),
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              child: Text(dateFmt.format(_purchaseDate)),
            ),
          ),
          const SizedBox(height: 12),

          // Notes
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: InputDecoration(labelText: loc.tr('notes')),
          ),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: _isSaving ? null : _previewAndSave,
            icon: const Icon(Icons.preview),
            label: Text(loc.tr('preview_and_save')),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
