import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_status_helpers.dart';
import 'accounting_write_recovery_banner.dart';
import 'tuition_payment_sheets.dart';

/// Bottom sheet tạo đề nghị hoàn học phí (`POST /finance/refund-requests`).
Future<CreateRefundInput?> showCreateRefundSheet(
  BuildContext context, {
  required List<AccountantInvoice> refundableInvoices,
}) {
  return showAppBottomSheet<CreateRefundInput>(
    context,
    builder: (_) => _CreateRefundForm(invoices: refundableInvoices),
  );
}

class _CreateRefundForm extends StatefulWidget {
  const _CreateRefundForm({required this.invoices});

  final List<AccountantInvoice> invoices;

  @override
  State<_CreateRefundForm> createState() => _CreateRefundFormState();
}

class _CreateRefundFormState extends State<_CreateRefundForm> {
  late String _invoiceId = widget.invoices.first.id;
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  AccountantInvoice get _selected => widget.invoices.firstWhere((e) => e.id == _invoiceId);

  void _submit() {
    final l10n = context.l10n;
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > _selected.paidAmount) {
      setState(() => _error = l10n.acctErrRefundRange(Formatters.money(_selected.paidAmount)));
      return;
    }
    if (_reasonCtrl.text.trim().length < 5) {
      setState(() => _error = l10n.acctErrRefundReasonMinLen);
      return;
    }
    Navigator.of(context)
        .pop(CreateRefundInput(invoiceId: _invoiceId, amount: amount, reason: _reasonCtrl.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.acctCreateRefundTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _invoiceId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.acctSelectPaidInvoiceField),
              items: [
                for (final inv in widget.invoices)
                  DropdownMenuItem(
                    value: inv.id,
                    child: Text(
                      l10n.acctInvoiceDropdownItem(inv.studentName, inv.className, Formatters.money(inv.paidAmount)),
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _invoiceId = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.acctProposedRefundVndField,
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: l10n.acctRefundReasonField, controller: _reasonCtrl, maxLines: 2),
            if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: l10n.acctSubmitRefundRequestBtn, icon: Icons.send_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

AccountantTuitionBloc? _tryReadTuitionBloc(BuildContext context) {
  try {
    return context.read<AccountantTuitionBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Bottom sheet chi trả yêu cầu hoàn học phí đã duyệt (`POST /finance/refund-requests/:id/pay` kèm `Idempotency-Key` ghim phiên & **Lucian #462**).
Future<PayRefundInput?> showPayRefundSheet(
  BuildContext context, {
  required TuitionRefundEntry refund,
  AccountantTuitionBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final resolvedBloc = bloc ?? _tryReadTuitionBloc(context);
  if (resolvedBloc != null &&
      (resolvedBloc.state.pendingRefund != null ||
          resolvedBloc.state.pendingPayment != null ||
          resolvedBloc.state.restoredPendingMarker != null)) {
    return showPendingTuitionPaymentSheet(context, bloc: resolvedBloc).then((_) => null);
  }
  return showAppBottomSheet<PayRefundInput>(
    context,
    builder: (_) => _PayRefundForm(refund: refund, bloc: resolvedBloc, pinnedIdempotencyKey: pinnedIdempotencyKey),
  );
}

class _PayRefundForm extends StatefulWidget {
  const _PayRefundForm({required this.refund, this.bloc, this.pinnedIdempotencyKey});

  final TuitionRefundEntry refund;
  final AccountantTuitionBloc? bloc;
  final String? pinnedIdempotencyKey;

  @override
  State<_PayRefundForm> createState() => _PayRefundFormState();
}

class _PayRefundFormState extends State<_PayRefundForm> {
  late final IdempotencyKeySlot _idempotencySlot;
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _docCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;
  bool _hasSubmittedOnce = false;

  bool get _canConfirm {
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) return false;
    if (_docCtrl.text.trim().isEmpty) return false;
    return _method != 'bank_transfer' || _refCtrl.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _idempotencySlot = IdempotencyKeySlot(pinnedKey: widget.pinnedIdempotencyKey);
    _dateCtrl.addListener(_refresh);
    _docCtrl.addListener(_refresh);
    _refCtrl.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() => _error = null);
  }

  void _failValidation(String message) => setState(() {
    _error = message;
    _slideReset++;
  });

  @override
  void dispose() {
    _dateCtrl.removeListener(_refresh);
    _docCtrl.removeListener(_refresh);
    _refCtrl.removeListener(_refresh);
    _dateCtrl.dispose();
    _docCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.bloc?.state.canMutate == false) return;
    final l10n = context.l10n;
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) {
      return _failValidation(l10n.acctErrPaidDateFormat);
    }
    if (_docCtrl.text.trim().isEmpty) return _failValidation(l10n.acctErrRefundDocRequired);
    if (_method == 'bank_transfer' && _refCtrl.text.trim().isEmpty) {
      return _failValidation(l10n.acctErrBankTransferRefRequired);
    }
    final paidDate = _dateCtrl.text.trim();
    final doc = _docCtrl.text.trim();
    final ref = _method == 'cash' ? '' : _refCtrl.text.trim();
    final input = PayRefundInput(
      refundId: widget.refund.id,
      paidDate: paidDate,
      method: _method,
      documentNumber: doc,
      transactionRef: ref,
      idempotencyKey: _idempotencySlot.resolveForPayload('${widget.refund.id}|$paidDate|$_method|$doc|$ref'),
    );
    _hasSubmittedOnce = true;
    final bloc = widget.bloc;
    if (bloc != null) {
      bloc.add(AccountantTuitionRefundPaid(input));
    } else {
      Navigator.of(context).pop(input);
    }
  }

  Widget _buildBody(
    BuildContext context, {
    bool submitting = false,
    bool locked = false,
    AccountantTuitionState? state,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final disabled = submitting || locked;
    return PopScope(
      canPop: !submitting,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.acctPayTuitionRefundTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                '${widget.refund.studentName} · ${Formatters.money(widget.refund.amount)}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state?.writeRecoveryFailure != null && widget.bloc != null) ...[
                AccountingWriteRecoveryBanner(
                  failure: state!.writeRecoveryFailure,
                  onReload: () => widget.bloc!.add(const AccountantTuitionRefreshed()),
                ),
                if (state.pendingRefund != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    key: const ValueKey<String>('accounting.retryPendingRefundInline'),
                    label: l10n.acctRetryPendingPayment,
                    loading: submitting,
                    onPressed: state.pendingRefundReadSucceeded && !submitting
                        ? () => widget.bloc!.add(const AccountantTuitionPendingRefundRetried())
                        : null,
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
              ],
              LucianInlineAlert(
                tone: LucianAlertTone.warning,
                icon: Icons.currency_exchange_rounded,
                title: l10n.acctConfirmRefundPayoutTitle,
                message: l10n.acctIdempotentRetryMsg,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(label: l10n.acctActualPaidDateField, controller: _dateCtrl, enabled: !disabled),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final m in const ['cash', 'bank_transfer'])
                    AppFilterChip(
                      label: AccountingStatusHelpers.paymentMethodLabel(m),
                      selected: _method == m,
                      onSelected: disabled
                          ? null
                          : (_) => setState(() {
                              _method = m;
                              _error = null;
                            }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(label: l10n.acctExpenseVoucherRequiredField, controller: _docCtrl, enabled: !disabled),
              if (_method == 'bank_transfer') ...[
                const SizedBox(height: AppSpacing.sm),
                AppTextField(label: l10n.acctBankRefRequiredField, controller: _refCtrl, enabled: !disabled),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.xs),
                AppInlineErrorText(message: _error!),
              ] else if (!_canConfirm) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _method == 'bank_transfer' ? l10n.acctSlideUnlockRefundRefHint : l10n.acctSlideUnlockRefundHint,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              LucianSlideConfirm(
                key: ValueKey('refund-slide-$_slideReset'),
                label: l10n.acctSlideConfirmRefund,
                confirmedLabel: l10n.acctSlideSubmittingRefund,
                destructive: true,
                enabled: _canConfirm && !disabled,
                onConfirmed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    if (bloc == null) return _buildBody(context);
    return BlocConsumer<AccountantTuitionBloc, AccountantTuitionState>(
      bloc: bloc,
      listenWhen: (a, b) =>
          a.submitStatus != b.submitStatus ||
          a.writeRecoveryFailure != b.writeRecoveryFailure ||
          (b.submitStatus == SubmitStatus.failure && a.submitFailure != b.submitFailure),
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && mounted) {
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure && mounted) {
          _failValidation(
            state.submitFailure != null
                ? failureMessage(context.l10n, state.submitFailure!)
                : context.l10n.acctRefundPayFailedFallback,
          );
        }
      },
      builder: (context, state) => _buildBody(
        context,
        submitting: state.submitStatus == SubmitStatus.submitting,
        locked: !state.canMutate || (_hasSubmittedOnce && state.writeRecoveryFailure != null),
        state: state,
      ),
    );
  }
}
