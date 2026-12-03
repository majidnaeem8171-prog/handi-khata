import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/shopping_item_model.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  Future<void> _showItemDialog({ShoppingItemModel? existing}) async {
    final loc = widget.appState.loc;
    final categories = widget.appState.categories;
    final nameController = TextEditingController(text: existing?.itemName ?? '');
    final qtyController = TextEditingController(
      text: existing != null ? existing.quantity.toString() : '1',
    );
    final notesController = TextEditingController(text: existing?.notes ?? '');
    var selectedCategoryId = existing?.categoryId ??
        (categories.isNotEmpty ? categories.first.id : 'cat_vegetables');
    var selectedUnit = existing?.unit ?? AppConstants.defaultUnits.first;
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? loc.tr('shopping_list') : loc.tr('edit'),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(labelText: loc.tr('item_name')),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: categories.any((c) => c.id == selectedCategoryId)
                        ? selectedCategoryId
                        : categories.first.id,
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
                      if (v != null) {
                        setDialogState(() => selectedCategoryId = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration:
                              InputDecoration(labelText: loc.tr('quantity')),
                          validator: (v) {
                            final q = double.tryParse(v?.trim() ?? '');
                            if (q == null || q <= 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: AppConstants.defaultUnits.contains(selectedUnit)
                              ? selectedUnit
                              : AppConstants.defaultUnits.first,
                          decoration:
                              InputDecoration(labelText: loc.tr('unit')),
                          items: AppConstants.defaultUnits
                              .map(
                                (u) => DropdownMenuItem(value: u, child: Text(u)),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => selectedUnit = v);
                            }
                          },
                        ),
                      ),
                    ],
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
              onPressed: () => Navigator.pop(ctx),
              child: Text(loc.tr('cancel')),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final qty = double.parse(qtyController.text.trim());
                if (existing == null) {
                  await widget.appState.addShoppingItem(
                    itemName: nameController.text.trim(),
                    categoryId: selectedCategoryId,
                    quantity: qty,
                    unit: selectedUnit,
                    notes: notesController.text.trim(),
                  );
                } else {
                  await widget.appState.updateShoppingItem(
                    existing.copyWith(
                      itemName: nameController.text.trim(),
                      categoryId: selectedCategoryId,
                      quantity: qty,
                      unit: selectedUnit,
                      notes: notesController.text.trim(),
                    ),
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(loc.tr('save')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.appState.loc;
    final items = widget.appState.shoppingItems;

    return Scaffold(
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_basket_outlined, size: 56),
                    const SizedBox(height: 12),
                    Text(loc.tr('shopping_list')),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final addedBy =
                    widget.appState.memberById(item.addedByMemberId)?.name ??
                        item.addedByMemberId;
                final purchasedBy = item.purchasedByMemberId != null
                    ? widget.appState
                        .memberById(item.purchasedByMemberId!)
                        ?.name
                    : null;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: CheckboxListTile(
                      value: item.isPurchased,
                      onChanged: (_) =>
                          widget.appState.toggleShoppingItemPurchased(item),
                      title: Text(
                        '${item.itemName} (${item.quantity} ${item.unit})',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: item.isPurchased
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        '${loc.tr('added_by')}: $addedBy'
                        '${item.isPurchased && purchasedBy != null ? ' • ${loc.tr('purchased')}: $purchasedBy' : ' • ${loc.tr('pending')}'}',
                      ),
                      secondary: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _showItemDialog(existing: item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                widget.appState.deleteShoppingItem(item.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemDialog(),
        icon: const Icon(Icons.add),
        label: Text(loc.tr('save')),
      ),
    );
  }
}
