import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';
import 'accounting_write_recovery_banner.dart';

export 'tuition_adjust_sheet.dart';

/// Các hành động có thể mở từ 1 hóa đơn học phí.
enum InvoiceActionChoice { collect, adjust, receipt }

/// Bottom sheet chọn hành động trên một hóa đơn học phí.
Future<InvoiceActionChoice?> showInvoiceActionsSheet(
  BuildContext context, {
  required AccountantInvoice invoice,
  required bool isPeriodClosed,
}) {
  return showAppBottomSheet<InvoiceActionChoice>(
    context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(invoice.studentName, style: Theme.of(ctx).textTheme.titleMedium),
            Text(
              l10n.acctClassPeriodSubtitle(invoice.className, invoice.period),
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            MoneyRow(label: l10n.acctKpiTotalBilled, value: Formatters.money(invoice.totalAmount)),
            MoneyRow(label: l10n.acctCollectedShort, value: Formatters.money(invoice.paidAmount)),
            MoneyRow(
              label: l10n.acctRemainingToCollect,
              value: Formatters.money(invoice.remainingAmount),
              emphasize: true,
            ),
            const SizedBox(height: AppSpacing.md),
            if (invoice.canCollect)
              AppButton(
                label: isPeriodClosed ? l10n.acctRecordPaymentClosed : l10n.acctRecordPayment,
                icon: Icons.payments_outlined,
                onPressed: isPeriodClosed ? null : () => Navigator.of(ctx).pop(InvoiceActionChoice.collect),
              ),
            if (invoice.canCollect) const SizedBox(height: AppSpacing.xs),
            if (invoice.canAdjust)
              AppButton(
                label: l10n.acctAdjustDiscountSurcharge,
                icon: Icons.tune_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: isPeriodClosed ? null : () => Navigator.of(ctx).pop(InvoiceActionChoice.adjust),
              ),
            if (invoice.canAdjust) const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.acctViewPaymentsAndReceipts,
              icon: Icons.receipt_long_outlined,
              variant: AppButtonVariant.tonal,
              onPressed: () => Navigator.of(ctx).pop(InvoiceActionChoice.receipt),
            ),
          ],
        ),
      );
    },
  );
}

Widget _sheetBody(BuildContext context, List<Widget> children) => Padding(
  padding: EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.xs,
    AppSpacing.lg,
    MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
  ),
  child: SingleChildScrollView(
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  ),
);

AccountantTuitionBloc? _tryReadTuitionBloc(BuildContext context) {
  try {
    return context.read<AccountantTuitionBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Bottom sheet ghi nhận thanh toán học phí (`POST /finance/payment` kèm `Idempotency-Key` ghim phiên & **Lucian #462**).
Future<RecordPaymentInput?> showRecordPaymentSheet(
  BuildContext context, {
  required AccountantInvoice invoice,
  AccountantTuitionBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final resolvedBloc = bloc ?? _tryReadTuitionBloc(context);
  if (resolvedBloc != null &&
      (resolvedBloc.state.pendingPayment != null ||
          resolvedBloc.state.pendingRefund != null ||
          resolvedBloc.state.restoredPendingMarker != null)) {
    return showPendingTuitionPaymentSheet(context, bloc: resolvedBloc);
  }
  return showAppBottomSheet<RecordPaymentInput>(
    context,
    builder: (_) =>
        _RecordPaymentForm(invoice: invoice, bloc: resolvedBloc, pinnedIdempotencyKey: pinnedIdempotencyKey),
  );
}

/// Mở lại đúng khoản thu đã gửi, không dựng biểu mẫu từ số dư của hóa đơn khác.
Future<RecordPaymentInput?> showPendingTuitionPaymentSheet(
  BuildContext context, {
  required AccountantTuitionBloc bloc,
}) {
  if (bloc.state.pendingPayment == null &&
      bloc.state.pendingRefund == null &&
      bloc.state.restoredPendingMarker == null) {
    return Future.value();
  }
  return showAppBottomSheet<RecordPaymentInput>(
    context,
    builder: (_) => BlocConsumer<AccountantTuitionBloc, AccountantTuitionState>(
      bloc: bloc,
      listenWhen: (previous, current) =>
          (previous.pendingPayment != null && current.pendingPayment == null) ||
          (previous.pendingRefund != null && current.pendingRefund == null) ||
          (previous.restoredPendingMarker != null && current.restoredPendingMarker == null),
      listener: (context, state) {
        if (state.pendingPayment == null && state.pendingRefund == null && state.restoredPendingMarker == null) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) => PopScope(
        canPop: state.submitStatus != SubmitStatus.submitting,
        child: _sheetBody(context, [
          Text(context.l10n.acctUnknownWriteTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          PendingTuitionPaymentCard(bloc: bloc, state: state, detailed: true),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: context.l10n.commonClose,
            variant: AppButtonVariant.outlined,
            onPressed: state.submitStatus == SubmitStatus.submitting ? null : () => Navigator.of(context).maybePop(),
          ),
        ]),
      ),
    ),
  );
}

/// Khoản thu chờ được giữ trong BLoC; đóng sheet không tạo intent hay khóa mới.
class PendingTuitionPaymentCard extends StatelessWidget {
  const PendingTuitionPaymentCard({super.key, required this.bloc, required this.state, this.detailed = false});

  final AccountantTuitionBloc bloc;
  final AccountantTuitionState state;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final pending = state.pendingPayment;
    final pendingRefund = state.pendingRefund;
    final restored = state.restoredPendingMarker;
    if (pending == null && pendingRefund == null && restored == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final submitting = state.submitStatus == SubmitStatus.submitting;
    final loading = state.paymentsStatus == LoadStatus.loading || state.status.isBusy;
    final canRetryPayment =
        pending != null &&
        state.pendingPaymentReadSucceeded &&
        !submitting &&
        pending.idempotencyKey?.isNotEmpty == true;
    final canRetryRefund =
        pendingRefund != null &&
        state.pendingRefundReadSucceeded &&
        !submitting &&
        pendingRefund.idempotencyKey?.isNotEmpty == true;
    final restoredInvoiceId =
        restored != null && restored.operationKind == 'record_payment' && restored.targetId.isNotEmpty
        ? restored.targetId
        : null;
    return AppCard(
      key: const ValueKey<String>('accounting.pendingPayment'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pending != null) ...[
            Text(l10n.acctPendingPaymentFixedIntent, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.acctInvoiceNumberHash(pending.invoiceId), style: theme.textTheme.bodySmall),
            Text(l10n.acctAmountInflow, style: theme.textTheme.bodySmall),
            Text(Formatters.money(pending.amount), style: theme.textTheme.titleMedium),
            if (detailed) ...[
              const SizedBox(height: AppSpacing.xs),
              Text('${l10n.acctMethodLabel}: ${AccountingStatusHelpers.paymentMethodLabel(pending.method)}'),
              if (pending.txnRef.isNotEmpty) Text('${l10n.acctTransactionRefLabel}: ${pending.txnRef}'),
              if (pending.note.isNotEmpty) Text(l10n.acctNoteWithText(pending.note)),
            ],
          ] else if (pendingRefund != null) ...[
            Text(l10n.acctPayTuitionRefundTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.acctPendingPaymentFixedIntent, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('${l10n.acctMethodLabel}: ${AccountingStatusHelpers.paymentMethodLabel(pendingRefund.method)}'),
            if (detailed) ...[
              Text('${l10n.acctActualPaidDateField}: ${pendingRefund.paidDate}'),
              Text('${l10n.acctExpenseVoucherRequiredField}: ${pendingRefund.documentNumber}'),
              if (pendingRefund.transactionRef.isNotEmpty)
                Text('${l10n.acctTransactionRefLabel}: ${pendingRefund.transactionRef}'),
            ],
          ] else if (restored != null) ...[
            Text(
              l10n.acctRestoredPendingWriteNotice(
                restored.targetId.isNotEmpty ? restored.targetId : restored.operationKind,
              ),
              style: theme.textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            key: const ValueKey<String>('accounting.reloadPendingPayment'),
            label: l10n.acctReloadStatus,
            loading: loading,
            variant: AppButtonVariant.outlined,
            onPressed: submitting || loading
                ? null
                : () {
                    final targetInv = pending?.invoiceId ?? restoredInvoiceId;
                    if (targetInv != null && pendingRefund == null) {
                      bloc.add(AccountantTuitionPaymentsLoaded(targetInv));
                    } else {
                      bloc.add(const AccountantTuitionRefreshed());
                    }
                  },
          ),
          if (pending != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const ValueKey<String>('accounting.retryPendingPayment'),
              label: l10n.acctRetryPendingPayment,
              loading: submitting,
              onPressed: canRetryPayment ? () => bloc.add(const AccountantTuitionPendingPaymentRetried()) : null,
            ),
          ] else if (pendingRefund != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const ValueKey<String>('accounting.retryPendingRefund'),
              label: l10n.acctRetryPendingPayment,
              loading: submitting,
              onPressed: canRetryRefund ? () => bloc.add(const AccountantTuitionPendingRefundRetried()) : null,
            ),
          ] else if (restored != null && !restored.storageCorrupted) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const ValueKey<String>('accounting.ackRestoredTuition'),
              label: l10n.acctConfirmLedgerReconciled,
              onPressed: state.restoredMarkerReadSucceeded && !submitting && !loading
                  ? () => bloc.add(const AccountantTuitionRestoredMarkerReconciled())
                  : null,
            ),
          ],
          if (!detailed) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.commonDetails,
              variant: AppButtonVariant.outlined,
              onPressed: submitting ? null : () => showPendingTuitionPaymentSheet(context, bloc: bloc),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecordPaymentForm extends StatefulWidget {
  const _RecordPaymentForm({required this.invoice, this.bloc, this.pinnedIdempotencyKey});
  final AccountantInvoice invoice;
  final AccountantTuitionBloc? bloc;
  final String? pinnedIdempotencyKey;

  @override
  State<_RecordPaymentForm> createState() => _RecordPaymentFormState();
}

class _RecordPaymentFormState extends State<_RecordPaymentForm> {
  late final IdempotencyKeySlot _idempotencySlot;
  late final _amountCtrl = TextEditingController(text: '${widget.invoice.remainingAmount}');
  final _txnRefCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  bool get _canConfirm {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.invoice.remainingAmount) return false;
    return _method == 'cash' || _txnRefCtrl.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _idempotencySlot = IdempotencyKeySlot(pinnedKey: widget.pinnedIdempotencyKey);
    _amountCtrl.addListener(_refreshValidity);
    _txnRefCtrl.addListener(_refreshValidity);
  }

  void _refreshValidity() {
    if (mounted) setState(() => _error = null);
  }

  void _failValidation(String message) => setState(() {
    _error = message;
    _slideReset++;
  });

  @override
  void dispose() {
    _amountCtrl.removeListener(_refreshValidity);
    _txnRefCtrl.removeListener(_refreshValidity);
    _amountCtrl.dispose();
    _txnRefCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.bloc?.state.canMutate == false) return;
    final l10n = context.l10n;
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.invoice.remainingAmount) {
      return _failValidation(l10n.acctErrPaymentRange(Formatters.money(widget.invoice.remainingAmount)));
    }
    if (_method != 'cash' && _txnRefCtrl.text.trim().isEmpty) {
      return _failValidation(l10n.acctErrNonCashRefRequired);
    }
    final cleanRef = _method == 'cash' ? '' : _txnRefCtrl.text.trim();
    final cleanNote = _noteCtrl.text.trim();
    final key = _idempotencySlot.resolveForPayload('${widget.invoice.id}|$amount|$_method|$cleanRef|$cleanNote');
    final input = RecordPaymentInput(
      invoiceId: widget.invoice.id,
      amount: amount,
      method: _method,
      txnRef: cleanRef,
      note: cleanNote,
      idempotencyKey: key,
    );
    final bloc = widget.bloc;
    if (bloc != null) {
      bloc.add(AccountantTuitionPaymentRecorded(input));
    } else {
      Navigator.of(context).pop(input);
    }
  }

  Widget _buildBody(BuildContext context, {bool locked = false, AccountantTuitionState? state}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _sheetBody(context, [
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.acctRecordPayment,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            tooltip: l10n.commonClose,
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            onPressed: state?.submitStatus == SubmitStatus.submitting ? null : () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      Text(
        l10n.acctStudentRemainingSubtitle(widget.invoice.studentName, Formatters.money(widget.invoice.remainingAmount)),
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: AppSpacing.sm),
      if (state?.writeRecoveryFailure != null)
        AccountingWriteRecoveryBanner(
          failure: state!.writeRecoveryFailure,
          onReload: () => widget.bloc!.add(const AccountantTuitionRefreshed()),
        ),
      if (state?.writeRecoveryFailure != null && state?.pendingPayment != null) ...[
        Text(l10n.acctPendingPaymentFixedIntent, style: theme.textTheme.bodySmall),
        AppButton(
          label: l10n.acctRetryPendingPayment,
          onPressed: state!.pendingPaymentReadSucceeded && state.submitStatus != SubmitStatus.submitting
              ? () => widget.bloc!.add(const AccountantTuitionPendingPaymentRetried())
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
      LucianInlineAlert(
        tone: LucianAlertTone.info,
        icon: Icons.verified_user_outlined,
        title: l10n.acctIdempotentPaymentTitle,
        message: l10n.acctIdempotentRetryMsg,
      ),
      const SizedBox(height: AppSpacing.sm),
      AppTextField(
        label: l10n.acctAmountPaidVndField,
        controller: _amountCtrl,
        enabled: !locked,
        keyboardType: TextInputType.number,
        inputFormatters: const [VndThousandsInputFormatter()],
        prefixIcon: Icons.payments_outlined,
      ),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final m in const ['cash', 'bank_transfer', 'ewallet'])
            AppFilterChip(
              label: AccountingStatusHelpers.paymentMethodLabel(m),
              selected: _method == m,
              onSelected: locked
                  ? null
                  : (_) => setState(() {
                      _method = m;
                      _error = null;
                    }),
            ),
        ],
      ),
      if (_method != 'cash') ...[
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.acctBankQrRefRequiredField,
          controller: _txnRefCtrl,
          prefixIcon: Icons.tag_rounded,
          enabled: !locked,
        ),
      ],
      const SizedBox(height: AppSpacing.sm),
      AppTextField(label: l10n.acctNoteOptionalField, controller: _noteCtrl, maxLines: 2, enabled: !locked),
      if (_error != null) ...[
        const SizedBox(height: AppSpacing.xs),
        AppInlineErrorText(message: _error!),
      ] else if (!_canConfirm) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          _method != 'cash' ? l10n.acctSlideUnlockPaymentRefHint : l10n.acctSlideUnlockPaymentHint,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      LucianSlideConfirm(
        key: ValueKey('pay-slide-$_slideReset'),
        label: l10n.acctSlideConfirmPayment,
        confirmedLabel: l10n.acctSlideSubmittingPayment,
        enabled: _canConfirm && !locked,
        onConfirmed: _submit,
      ),
    ]);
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
                : context.l10n.acctPaymentFailedFallback,
          );
        }
      },
      builder: (context, state) => PopScope(
        canPop: state.submitStatus != SubmitStatus.submitting,
        child: _buildBody(context, locked: !state.canMutate, state: state),
      ),
    );
  }
}
