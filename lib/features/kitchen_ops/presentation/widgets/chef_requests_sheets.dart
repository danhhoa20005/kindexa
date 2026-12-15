import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_procurement_request_sheet.dart';

export 'chef_procurement_request_sheet.dart';

/// Bottom sheet tạo phiếu đề xuất nhà bếp (`POST /nutrition/requests`).
Future<void> showCreateKitchenRequestSheet(BuildContext context, {required ChefSafetyInventoryBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateKitchenRequestBody(bloc: bloc));
}

class _CreateKitchenRequestBody extends StatefulWidget {
  const _CreateKitchenRequestBody({required this.bloc});

  final ChefSafetyInventoryBloc bloc;

  @override
  State<_CreateKitchenRequestBody> createState() => _CreateKitchenRequestBodyState();
}

class _CreateKitchenRequestBodyState extends State<_CreateKitchenRequestBody> {
  final _codeCtrl = TextEditingController(
    text: 'KR-${SchoolTime.todayKey().replaceAll('-', '')}-${DateTime.now().millisecondsSinceEpoch % 1000}',
  );
  final _titleCtrl = TextEditingController();
  final _itemNameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _unitCtrl = TextEditingController(text: 'kg');
  final _costCtrl = TextEditingController(text: '0');
  String _type = 'ingredient_purchase';
  String _priority = 'medium';
  String? _error;
  bool _costInvalid = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _itemNameCtrl.dispose();
    _qtyCtrl.dispose();
    _unitCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _codeCtrl.text.trim();
    final title = _titleCtrl.text.trim();
    final itemName = _itemNameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final unit = _unitCtrl.text.trim();
    final cost = parseStrictNonNegativeVnd(_costCtrl.text);
    if (code.isEmpty || title.isEmpty || itemName.isEmpty || qty == null || qty <= 0 || unit.isEmpty || cost == null) {
      setState(() {
        _costInvalid = cost == null;
        _error = context.l10n.kitchErrKitchenReqFields;
      });
      return;
    }
    widget.bloc.add(
      ChefKitchenRequestCreated(
        requestCode: code,
        requestType: _type,
        title: title,
        priority: _priority,
        items: [KitchenRequestItem(name: itemName, quantity: qty, unit: unit, estimatedCost: cost)],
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
          Text(l10n.kitchCreateKitchenReqTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.kitchFieldRequestCode, controller: _codeCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.kitchFieldRequestTitle,
            controller: _titleCtrl,
            errorText: _error != null && _titleCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.kitchFieldRequestType),
                  items: [
                    DropdownMenuItem(value: 'ingredient_purchase', child: Text(l10n.kitchReqTypeIngredient)),
                    DropdownMenuItem(value: 'equipment_repair', child: Text(l10n.kitchReqTypeEqRepair)),
                    DropdownMenuItem(value: 'equipment_new', child: Text(l10n.kitchReqTypeBuyEquipShort)),
                    DropdownMenuItem(value: 'special_diet', child: Text(l10n.kitchReqTypeSpecialDietShort)),
                    DropdownMenuItem(value: 'cleaning_supplies', child: Text(l10n.kitchReqTypeCleaning)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _type = v);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _priority,
                  decoration: InputDecoration(labelText: l10n.kitchFieldPriority),
                  items: [
                    DropdownMenuItem(value: 'low', child: Text(l10n.kitchPriorityLow)),
                    DropdownMenuItem(value: 'medium', child: Text(l10n.kitchPriorityNormal)),
                    DropdownMenuItem(value: 'high', child: Text(l10n.kitchPriorityHigh)),
                    DropdownMenuItem(value: 'urgent', child: Text(l10n.kitchPriorityUrgent)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _priority = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.kitchFieldItemNameReq,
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
                child: AppTextField(label: l10n.kitchFieldUnitReq, controller: _unitCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldEstCostVnd,
                  controller: _costCtrl,
                  keyboardType: TextInputType.number,
                  errorText: _costInvalid ? l10n.kitchErrKitchenReqFields : null,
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
          if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnSendKitchenReq, icon: Icons.send_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
