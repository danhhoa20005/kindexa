import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_procurement_request_sheet.dart';

export 'chef_inventory_export_sheet.dart';

/// Bottom sheet nhập kho nguyên liệu mới (`POST /nutrition/inventory/import`).
Future<void> showImportInventorySheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required List<KitchenIngredient> ingredients,
  required List<KitchenSupplier> suppliers,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ImportInventoryBody(bloc: bloc, ingredients: ingredients, suppliers: suppliers),
  );
}

class _ImportInventoryBody extends StatefulWidget {
  const _ImportInventoryBody({required this.bloc, required this.ingredients, required this.suppliers});

  final ChefSafetyInventoryBloc bloc;
  final List<KitchenIngredient> ingredients;
  final List<KitchenSupplier> suppliers;

  @override
  State<_ImportInventoryBody> createState() => _ImportInventoryBodyState();
}

class _ImportInventoryBodyState extends State<_ImportInventoryBody> {
  late String? _ingredientId = widget.ingredients.isNotEmpty ? widget.ingredients.first.id : null;
  String? _supplierId;
  final _qtyCtrl = TextEditingController(text: '10');
  final _costCtrl = TextEditingController(text: '0');
  final _supplierNameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: PureL10n.pKitchDefaultColdStorage());
  final _batchCtrl = TextEditingController();
  DateTime _expiryDate = SchoolTime.now().add(const Duration(days: 7));
  String? _error;
  bool _costInvalid = false;

  @override
  void initState() {
    super.initState();
    if (widget.suppliers.isNotEmpty) {
      _supplierId = widget.suppliers.first.id;
      _supplierNameCtrl.text = widget.suppliers.first.name;
    }
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _costCtrl.dispose();
    _supplierNameCtrl.dispose();
    _locationCtrl.dispose();
    _batchCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final ingId = _ingredientId;
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final cost = parseStrictNonNegativeVnd(_costCtrl.text);
    final supName = _supplierNameCtrl.text.trim();
    final loc = _locationCtrl.text.trim();

    if (ingId == null || qty == null || qty <= 0 || cost == null || supName.isEmpty || loc.isEmpty) {
      setState(() {
        _costInvalid = cost == null;
        _error = context.l10n.kitchErrImportInvalid;
      });
      return;
    }
    final ingredient = widget.ingredients.firstWhere((e) => e.id == ingId);
    widget.bloc.add(
      ChefInventoryImported(
        ingredientId: ingId,
        quantity: qty,
        unit: ingredient.unit,
        costPerUnit: cost,
        expiryDateKey: SchoolTime.dateKey(_expiryDate),
        supplierId: _supplierId,
        supplierName: supName,
        storageLocation: loc,
        batchNumber: _batchCtrl.text.trim().isEmpty ? null : _batchCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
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
          Text(l10n.kitchImportTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _ingredientId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.kitchFieldIngredientReq),
            items: [
              for (final i in widget.ingredients)
                DropdownMenuItem(value: i.id, child: Text('${i.name} (${KitchenIngredient.unitLabel(i.unit)})')),
            ],
            onChanged: (v) => setState(() => _ingredientId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldImportQty,
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldUnitPriceVnd,
                  controller: _costCtrl,
                  keyboardType: TextInputType.number,
                  errorText: _costInvalid ? l10n.kitchErrImportInvalid : null,
                  onChanged: (_) {
                    if (_error != null || _costInvalid) {
                      setState(() {
                        _error = null;
                        _costInvalid = false;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_available_rounded),
            title: Text(l10n.kitchExpiryDateColon(Formatters.date(_expiryDate))),
            trailing: TextButton(
              onPressed: () async {
                final picked = await pickAppDate(context, initial: _expiryDate);
                if (picked != null && mounted) setState(() => _expiryDate = picked);
              },
              child: Text(l10n.kitchBtnPickDate),
            ),
          ),
          if (widget.suppliers.isNotEmpty)
            DropdownButtonFormField<String?>(
              initialValue: _supplierId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.kitchFieldSelectSupplier),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l10n.kitchDropdownEnterSupplierBelow)),
                for (final s in widget.suppliers) DropdownMenuItem(value: s.id, child: Text(s.name)),
              ],
              onChanged: (v) {
                setState(() {
                  _supplierId = v;
                  if (v != null) _supplierNameCtrl.text = widget.suppliers.firstWhere((s) => s.id == v).name;
                });
              },
            ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldSupplierNameReq, controller: _supplierNameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldStorageLocReq, controller: _locationCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldBatchOptional, controller: _batchCtrl),
          if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnConfirmImport, icon: Icons.move_to_inbox_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
