import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

final RegExp _plainVndDigitsPattern = RegExp(r'^\d+$');
final RegExp _groupedVndDigitsPattern = RegExp(r'^[1-9]\d{0,2}([.,\s]\d{3})+$');

/// Phân tích số tiền nguyên không âm (`"0"`, `"45000"`, `"45.000"`, `"1,250,000"`).
/// Trả về `null` nếu chuỗi rỗng, âm, chứa chữ cái hoặc sai nhóm hàng nghìn.
int? parseStrictNonNegativeVnd(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (_plainVndDigitsPattern.hasMatch(trimmed)) {
    return int.tryParse(trimmed);
  }
  if (_groupedVndDigitsPattern.hasMatch(trimmed)) {
    return int.tryParse(trimmed.replaceAll(RegExp(r'[.,\s]'), ''));
  }
  return null;
}

/// Bottom sheet tạo đề xuất mua sắm tập trung (`POST /procurement/requests`).
Future<void> showCreateProcurementRequestSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required List<ProcurementCatalogItem> catalogItems,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _CreateProcurementBody(bloc: bloc, catalogItems: catalogItems),
  );
}

class _CreateProcurementBody extends StatefulWidget {
  const _CreateProcurementBody({required this.bloc, required this.catalogItems});

  final ChefSafetyInventoryBloc bloc;
  final List<ProcurementCatalogItem> catalogItems;

  @override
  State<_CreateProcurementBody> createState() => _CreateProcurementBodyState();
}

class _CreateProcurementBodyState extends State<_CreateProcurementBody> {
  String? _selectedCatalogId;
  String _category = 'food';
  String _urgency = 'normal';
  final _itemNameCtrl = TextEditingController();
  final _unitCtrl = TextEditingController(text: PureL10n.pKitchDefaultUnitPiece());
  final _qtyCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController(text: '0');
  final _reasonCtrl = TextEditingController();
  String? _error;
  bool _priceInvalid = false;

  @override
  void dispose() {
    _itemNameCtrl.dispose();
    _unitCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _itemNameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final price = parseStrictNonNegativeVnd(_priceCtrl.text);
    final reason = _reasonCtrl.text.trim();
    if (name.isEmpty || qty == null || qty < 1 || price == null || reason.isEmpty) {
      setState(() {
        _priceInvalid = price == null;
        _error = context.l10n.kitchErrProcurementFields;
      });
      return;
    }
    widget.bloc.add(
      ChefProcurementRequestCreated(
        category: _category,
        urgency: _urgency,
        reason: reason,
        items: [
          ProcurementRequestItem(
            itemId: _selectedCatalogId,
            itemName: name,
            quantity: qty,
            unit: _unitCtrl.text.trim().isEmpty ? PureL10n.pKitchDefaultUnitPiece() : _unitCtrl.text.trim(),
            estimatedPrice: price,
          ),
        ],
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
          Text(l10n.kitchCreateProcurementTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          if (widget.catalogItems.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              initialValue: _selectedCatalogId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.kitchFieldCatalogOptional),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l10n.kitchDropdownManualItem)),
                for (final item in widget.catalogItems) DropdownMenuItem(value: item.id, child: Text(item.name)),
              ],
              onChanged: (id) {
                setState(() {
                  _selectedCatalogId = id;
                  if (id != null) {
                    final found = widget.catalogItems.firstWhere((e) => e.id == id);
                    _itemNameCtrl.text = found.name;
                    _unitCtrl.text = found.unit;
                    _priceCtrl.text = '${found.defaultUnitPrice}';
                    _category = found.category;
                  }
                });
              },
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_category),
                  initialValue: const {'food', 'equipment', 'stationery', 'toy', 'furniture', 'it'}.contains(_category)
                      ? _category
                      : 'food',
                  itemHeight: null,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.kitchFieldCategory),
                  items: [
                    DropdownMenuItem(value: 'food', child: Text(l10n.kitchProcCatFood)),
                    DropdownMenuItem(value: 'equipment', child: Text(l10n.kitchProcCatEquip)),
                    DropdownMenuItem(value: 'stationery', child: Text(PureL10n.pPrinProcStationery(l10n.localeName))),
                    DropdownMenuItem(value: 'toy', child: Text(PureL10n.pPrinProcToy(l10n.localeName))),
                    DropdownMenuItem(value: 'furniture', child: Text(PureL10n.pPrinProcFurniture(l10n.localeName))),
                    DropdownMenuItem(value: 'it', child: Text(PureL10n.pPrinProcIt(l10n.localeName))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _urgency,
                  decoration: InputDecoration(labelText: l10n.kitchFieldUrgency),
                  items: [
                    DropdownMenuItem(value: 'normal', child: Text(l10n.kitchPriorityNormal)),
                    DropdownMenuItem(value: 'urgent', child: Text(l10n.kitchUrgencyUrgent)),
                    DropdownMenuItem(value: 'critical', child: Text(l10n.kitchUrgencyCritical)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _urgency = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.kitchFieldProcItemNameReq,
            controller: _itemNameCtrl,
            errorText: _error != null && _itemNameCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldQtyReq,
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: l10n.kitchFieldUnit, controller: _unitCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldUnitPriceVnd,
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  errorText: _priceInvalid ? l10n.kitchErrProcurementFields : null,
                  onChanged: (_) {
                    if (_error != null || _priceInvalid) {
                      setState(() {
                        _error = null;
                        _priceInvalid = false;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.kitchFieldProcReasonReq,
            controller: _reasonCtrl,
            maxLines: 2,
            errorText: _error != null && _reasonCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.kitchBtnSendProcurement,
            icon: Icons.shopping_cart_checkout_rounded,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
