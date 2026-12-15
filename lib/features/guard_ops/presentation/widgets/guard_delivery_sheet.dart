import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_logs_bloc.dart';

/// Bottom sheet ghi nhận xe giao hàng nhà cung cấp vào cổng (`POST /guard/deliveries`).
Future<void> showGuardCreateDeliverySheet(
  BuildContext context, {
  required GuardLogsBloc bloc,
  required List<GuardExpectedOrder> expectedOrders,
  GuardExpectedOrder? initialOrder,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _CreateDeliverySheetBody(bloc: bloc, expectedOrders: expectedOrders, initialOrder: initialOrder),
  );
}

class _CreateDeliverySheetBody extends StatefulWidget {
  const _CreateDeliverySheetBody({required this.bloc, required this.expectedOrders, this.initialOrder});

  final GuardLogsBloc bloc;
  final List<GuardExpectedOrder> expectedOrders;
  final GuardExpectedOrder? initialOrder;

  @override
  State<_CreateDeliverySheetBody> createState() => _CreateDeliverySheetBodyState();
}

class _CreateDeliverySheetBodyState extends State<_CreateDeliverySheetBody> {
  final _supplierCtrl = TextEditingController();
  final _driverCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _itemsCtrl = TextEditingController();
  final _recipientCtrl = TextEditingController();
  final _areaCtrl = TextEditingController(text: PureL10n.pGuardDefaultDeliveryArea());
  final _noteCtrl = TextEditingController();
  String _selectedOrderId = '';
  String? _error;
  bool _submitted = false;
  bool _awaitingSubmit = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialOrder != null) _applyOrder(widget.initialOrder!);
  }

  void _applyOrder(GuardExpectedOrder order) {
    _selectedOrderId = order.id;
    if (order.supplierName.isNotEmpty) _supplierCtrl.text = order.supplierName;
    if (order.itemsSummary.isNotEmpty) _itemsCtrl.text = order.itemsSummary;
  }

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _driverCtrl.dispose();
    _phoneCtrl.dispose();
    _plateCtrl.dispose();
    _itemsCtrl.dispose();
    _recipientCtrl.dispose();
    _areaCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _clearErrorOnEdit(String _) {
    if (_error != null || _submitted) {
      setState(() => _error = null);
    }
  }

  void _submit() {
    if (_awaitingSubmit || widget.bloc.state.unknownOutcome) return;
    if (_supplierCtrl.text.trim().isEmpty ||
        _driverCtrl.text.trim().isEmpty ||
        _itemsCtrl.text.trim().isEmpty ||
        _recipientCtrl.text.trim().isEmpty) {
      setState(() {
        _submitted = true;
        _error = context.l10n.guardDeliveryValidationError;
      });
      return;
    }
    setState(() {
      _submitted = false;
      _error = null;
      _awaitingSubmit = true;
    });
    widget.bloc.add(
      GuardDeliveryCreated(
        CreateGuardDeliveryParams(
          purchaseOrderId: _selectedOrderId,
          supplierName: _supplierCtrl.text,
          driverName: _driverCtrl.text,
          phone: _phoneCtrl.text,
          vehiclePlate: _plateCtrl.text,
          itemsDescription: _itemsCtrl.text,
          recipientName: _recipientCtrl.text,
          allowedArea: _areaCtrl.text,
          note: _noteCtrl.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocConsumer<GuardLogsBloc, GuardLogsState>(
      bloc: widget.bloc,
      listenWhen: (a, b) => _awaitingSubmit && a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          _awaitingSubmit = false;
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          if (state.unknownOutcome) {
            setState(() {
              _awaitingSubmit = false;
              _error = null;
            });
            return;
          }
          final fail = state.submitFailure;
          final msg = fail != null ? failureMessage(l10n, fail) : l10n.errorServer;
          final codeSuffix = (fail?.code != null && fail!.code!.isNotEmpty) ? ' [${fail.code}]' : '';
          setState(() {
            _awaitingSubmit = false;
            _error = '$msg$codeSuffix';
          });
        }
      },
      builder: (context, state) {
        final busy = _awaitingSubmit && state.submitStatus == SubmitStatus.submitting;
        final locked = state.unknownOutcome;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.guardDeliveryLogInBtn, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              if (locked) ...[
                AppUnknownWriteState(
                  title: l10n.guardUnknownOutcomeTitle,
                  message: l10n.guardUnknownOutcomeFallback,
                  reconcileLabel: l10n.guardReloadStatusBtn,
                  onReconcile: () {
                    widget.bloc.add(const GuardLogsRefreshed());
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (widget.expectedOrders.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: _selectedOrderId,
                  decoration: InputDecoration(labelText: l10n.guardDeliveryLinkPoLabel),
                  items: [
                    DropdownMenuItem(value: '', child: Text(l10n.guardDeliveryNoPoOption)),
                    for (final po in widget.expectedOrders)
                      DropdownMenuItem(value: po.id, child: Text('${po.orderCode} · ${po.supplierName}')),
                  ],
                  onChanged: busy
                      ? null
                      : (v) {
                          setState(() {
                            _selectedOrderId = v ?? '';
                            final match = widget.expectedOrders.where((o) => o.id == _selectedOrderId).firstOrNull;
                            if (match != null) _applyOrder(match);
                          });
                        },
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              AppTextField(
                label: l10n.guardDeliverySupplierField,
                controller: _supplierCtrl,
                enabled: !busy,
                errorText: _submitted && _supplierCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardDeliveryDriverField,
                controller: _driverCtrl,
                enabled: !busy,
                errorText: _submitted && _driverCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardDeliveryItemsField,
                controller: _itemsCtrl,
                enabled: !busy,
                maxLines: 2,
                errorText: _submitted && _itemsCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardDeliveryRecipientField,
                controller: _recipientCtrl,
                enabled: !busy,
                errorText: _submitted && _recipientCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardPhoneLabel,
                controller: _phoneCtrl,
                enabled: !busy,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardVehiclePlateLabel,
                controller: _plateCtrl,
                enabled: !busy,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.guardAllowedAreaField, controller: _areaCtrl, enabled: !busy),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.commonNote, controller: _noteCtrl, enabled: !busy, maxLength: 500, maxLines: 2),
              if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.guardDeliverySubmitBtn,
                icon: Icons.local_shipping_rounded,
                loading: busy,
                onPressed: (busy || locked) ? null : _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
