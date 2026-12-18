import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet xuất bếp theo quy tắc FEFO (`POST /nutrition/inventory/export`).
Future<void> showExportInventorySheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required List<KitchenIngredient> ingredients,
  List<KitchenInventoryLot> inventoryLots = const [],
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ExportInventoryBody(bloc: bloc, ingredients: ingredients, inventoryLots: inventoryLots),
  );
}

class _ExportInventoryBody extends StatefulWidget {
  const _ExportInventoryBody({required this.bloc, required this.ingredients, required this.inventoryLots});

  final ChefSafetyInventoryBloc bloc;
  final List<KitchenIngredient> ingredients;
  final List<KitchenInventoryLot> inventoryLots;

  @override
  State<_ExportInventoryBody> createState() => _ExportInventoryBodyState();
}

class _ExportInventoryBodyState extends State<_ExportInventoryBody> {
  late String? _ingredientId = widget.ingredients.isNotEmpty ? widget.ingredients.first.id : null;
  String _mealType = 'lunch';
  final _qtyCtrl = TextEditingController(text: '1');
  final _reasonCtrl = TextEditingController(text: PureL10n.pKitchDefaultExportReason());
  String? _error;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  KitchenIngredient? get _selectedIngredient {
    for (final i in widget.ingredients) {
      if (i.id == _ingredientId) return i;
    }
    return null;
  }

  double _availableStockFor(KitchenIngredient ing) {
    return widget.inventoryLots
        .where(
          (l) =>
              l.ingredientId == ing.id &&
              l.quantity > 0 &&
              l.status != 'expired' &&
              l.status != 'disposed' &&
              l.status != 'depleted' &&
              l.unit.trim().toLowerCase() == ing.unit.trim().toLowerCase(),
        )
        .fold<double>(0, (sum, l) => sum + l.quantity);
  }

  void _submit() {
    final ingId = _ingredientId;
    final selected = _selectedIngredient;
    final available = selected == null ? 0.0 : _availableStockFor(selected);
    final qty = double.tryParse(_qtyCtrl.text.trim());
    if (ingId == null || qty == null || qty <= 0 || qty > available) {
      setState(() => _error = context.l10n.kitchErrExportInvalid);
      return;
    }
    widget.bloc.add(
      ChefInventoryExported(ingredientId: ingId, quantity: qty, mealType: _mealType, reason: _reasonCtrl.text.trim()),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selected = _selectedIngredient;
    final unitLabel = selected == null ? '' : KitchenIngredient.unitLabel(selected.unit);
    final available = selected == null ? 0.0 : _availableStockFor(selected);
    final availText = available == available.roundToDouble() ? '${available.round()}' : available.toStringAsFixed(2);

    final stackFields = MediaQuery.sizeOf(context).width < 360 || MediaQuery.textScalerOf(context).scale(1) >= 1.35;
    final qtyField = AppTextField(
      label: unitLabel.isEmpty ? l10n.kitchFieldExportQty : l10n.kitchFieldExportQtyUnit(unitLabel),
      controller: _qtyCtrl,
      keyboardType: TextInputType.number,
    );
    final mealDropdown = DropdownButtonFormField<String>(
      initialValue: _mealType,
      isExpanded: true,
      decoration: InputDecoration(labelText: l10n.kitchFieldMeal),
      items: [
        for (final s in KitchenMealSlot.values) DropdownMenuItem(value: s.apiValue, child: Text(s.label)),
        DropdownMenuItem(value: 'general', child: Text(l10n.kitchMealGeneralAllDay)),
      ],
      onChanged: (v) {
        if (v != null) setState(() => _mealType = v);
      },
    );

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.kitchExportTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.kitchExportSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _ingredientId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.kitchFieldExportIngredient),
            items: [
              for (final i in widget.ingredients)
                DropdownMenuItem(value: i.id, child: Text('${i.name} (${KitchenIngredient.unitLabel(i.unit)})')),
            ],
            onChanged: (v) => setState(() => _ingredientId = v),
          ),
          if (selected != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.kitchExportAvailLine(unitLabel, availText),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: available > 0 ? theme.colorScheme.primary : theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          if (stackFields) ...[
            qtyField,
            const SizedBox(height: AppSpacing.xs),
            mealDropdown,
          ] else
            Row(
              children: [
                Expanded(child: qtyField),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: mealDropdown),
              ],
            ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldExportReason, controller: _reasonCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnConfirmExportFefo, icon: Icons.outbox_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
