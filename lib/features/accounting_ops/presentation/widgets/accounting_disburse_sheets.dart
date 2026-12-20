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
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_status_helpers.dart';
import 'accounting_write_recovery_banner.dart';

AccountantExpensesBloc? tryReadExpensesBloc(BuildContext context) {
  try {
    return context.read<AccountantExpensesBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Mở hộp thoại hiển thị đúng thao tác chi/lương đang đóng băng chờ đối soát (`KX-01`, `KX-03`, `AT-03`).
Future<T?> showPendingExpenseWriteSheet<T>(BuildContext context, {required AccountantExpensesBloc bloc}) {
  if (bloc.state.pendingWrite == null && bloc.state.restoredPendingMarker == null) {
    return Future<T?>.value();
  }
  return showAppBottomSheet<T>(
    context,
    builder: (_) => BlocConsumer<AccountantExpensesBloc, AccountantExpensesState>(
      bloc: bloc,
      listenWhen: (prev, curr) =>
          (prev.pendingWrite != null && curr.pendingWrite == null) ||
          (prev.restoredPendingMarker != null && curr.restoredPendingMarker == null),
      listener: (context, state) {
        if (state.pendingWrite == null && state.restoredPendingMarker == null) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) => PopScope(
        canPop: state.submitStatus != SubmitStatus.submitting,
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
                Text(context.l10n.acctUnknownWriteTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                PendingExpenseWriteCard(bloc: bloc, state: state, detailed: true),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: context.l10n.commonClose,
                  variant: AppButtonVariant.outlined,
                  onPressed: state.submitStatus == SubmitStatus.submitting
                      ? null
                      : () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Thẻ đóng băng thao tác chi/lương đang chờ đối soát hoặc khôi phục sau đóng tiến trình (`KX-01`, `KX-03`).
class PendingExpenseWriteCard extends StatelessWidget {
  const PendingExpenseWriteCard({super.key, required this.bloc, required this.state, this.detailed = false});

  final AccountantExpensesBloc bloc;
  final AccountantExpensesState state;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final pending = state.pendingWrite;
    final restored = state.restoredPendingMarker;
    if (pending == null && restored == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final submitting = state.submitStatus == SubmitStatus.submitting;
    final loading = state.status.isBusy;

    return AppCard(
      key: const ValueKey<String>('accounting.pendingExpenseWrite'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pending != null) ...[
            Text(l10n.acctPendingExpenseFixedIntent, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            ..._buildPendingSummary(context, pending, theme),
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
            key: const ValueKey<String>('accounting.reloadPendingExpense'),
            label: l10n.acctReloadStatus,
            loading: loading,
            variant: AppButtonVariant.outlined,
            onPressed: submitting || loading ? null : () => bloc.add(const AccountantExpensesRefreshed()),
          ),
          if (pending != null && pending.supportsSafeReplay) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const ValueKey<String>('accounting.retryPendingExpense'),
              label: l10n.acctRetryPendingExpense,
              loading: submitting,
              onPressed: state.canReplayPendingWrite
                  ? () => bloc.add(const AccountantExpensesPendingWriteRetried())
                  : null,
            ),
          ] else if ((pending != null && !pending.supportsSafeReplay) ||
              (pending == null && restored != null && !restored.storageCorrupted)) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const ValueKey<String>('accounting.ackRestoredExpense'),
              label: l10n.acctConfirmLedgerReconciled,
              onPressed:
                  ((pending != null ? state.pendingWriteReadSucceeded : state.restoredMarkerReadSucceeded) &&
                      !submitting &&
                      !loading)
                  ? () => bloc.add(const AccountantExpensesRestoredMarkerReconciled())
                  : null,
            ),
          ],
          if (!detailed) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.commonDetails,
              variant: AppButtonVariant.outlined,
              onPressed: submitting ? null : () => showPendingExpenseWriteSheet<void>(context, bloc: bloc),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildPendingSummary(BuildContext context, PendingExpenseWrite pending, ThemeData theme) {
    final l10n = context.l10n;
    return switch (pending) {
      PendingPurchaseExpenseWrite(:final input) => [
        Text(Formatters.money(input.amount), style: theme.textTheme.titleMedium),
        if (detailed) ...[
          Text('${l10n.acctMethodLabel}: ${AccountingStatusHelpers.paymentMethodLabel(input.method)}'),
          Text(l10n.acctDocShort(input.documentNumber).trim()),
          if (input.transactionRef.isNotEmpty) Text('${l10n.acctTransactionRefLabel}: ${input.transactionRef}'),
        ],
      ],
      PendingOperatingExpenseWrite(:final input) => [
        Text(input.requestId, style: theme.textTheme.bodySmall),
        if (detailed) ...[
          Text('${l10n.acctMethodLabel}: ${AccountingStatusHelpers.paymentMethodLabel(input.method)}'),
          Text(l10n.acctDocShort(input.documentNumber).trim()),
        ],
      ],
      PendingOperatingRequestWrite(:final input) => [
        Text('${input.payee} · ${Formatters.money(input.amount)}', style: theme.textTheme.titleSmall),
        if (detailed) Text(input.description, style: theme.textTheme.bodySmall),
      ],
      PendingPayrollPaidWrite(:final input) => [
        Text('${input.payrollId} · ${input.paidDate}', style: theme.textTheme.bodySmall),
      ],
      PendingPayrollReviewedWrite(:final payrollId) => [Text(payrollId, style: theme.textTheme.bodySmall)],
      PendingPayrollAdjustedWrite(:final input) => [Text(input.payrollId, style: theme.textTheme.bodySmall)],
      PendingPayrollGeneratedWrite(:final month) => [Text(month.displayLabel, style: theme.textTheme.bodySmall)],
      PendingSalaryConfigWrite(:final input) => [Text(input.employeeId, style: theme.textTheme.bodySmall)],
    };
  }
}

/// Bottom sheet giải ngân chi mua sắm (`POST /finance/expenses`) đã tăng cường bảo mật `AC06` & `KX-01`:
/// không bao giờ mở biểu mẫu tạo khóa mới khi còn thao tác chi chưa xác minh.
Future<RecordPurchaseExpenseInput?> showHardenedPurchaseExpenseSheet(
  BuildContext context, {
  required ExpenseOrderItem order,
  AccountantExpensesBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final resolvedBloc = bloc ?? tryReadExpensesBloc(context);
  if (resolvedBloc != null &&
      (resolvedBloc.state.pendingWrite != null ||
          resolvedBloc.state.restoredPendingMarker != null ||
          !resolvedBloc.state.canMutate)) {
    return showPendingExpenseWriteSheet<RecordPurchaseExpenseInput>(context, bloc: resolvedBloc);
  }
  final l10n = context.l10n;
  return showAppBottomSheet<RecordPurchaseExpenseInput>(
    context,
    builder: (_) => _DisburseModalShell<RecordPurchaseExpenseInput>(
      title: l10n.acctRecordPurchaseExpense,
      subtitle: l10n.acctPoDisburseSubtitle(
        order.orderCode,
        order.supplierName,
        Formatters.money(order.remainingAmount),
      ),
      slideLabel: l10n.acctSlideConfirmPurchase,
      confirmedLabel: l10n.acctSlideSubmittingPurchase,
      maxAmount: order.remainingAmount,
      showAmountField: true,
      bloc: resolvedBloc,
      pinnedIdempotencyKey: pinnedIdempotencyKey,
      buildInput:
          ({
            required amount,
            required paidAt,
            required method,
            required doc,
            required ref,
            required note,
            required key,
          }) => RecordPurchaseExpenseInput(
            orderId: order.id,
            amount: amount,
            paidAt: paidAt,
            method: method,
            documentNumber: doc,
            transactionRef: ref,
            note: note,
            idempotencyKey: key,
          ),
      onDispatch: (b, input) => b.add(AccountantPurchaseExpenseRecorded(input)),
    ),
  );
}

/// Bottom sheet giải ngân chi vận hành (`POST /finance/operating-expenses`) đã tăng cường bảo mật `AC06` & `KX-01`.
Future<RecordOperatingExpenseInput?> showHardenedOperatingExpenseSheet(
  BuildContext context, {
  required OperatingExpenseRequestItem request,
  AccountantExpensesBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final resolvedBloc = bloc ?? tryReadExpensesBloc(context);
  if (resolvedBloc != null &&
      (resolvedBloc.state.pendingWrite != null ||
          resolvedBloc.state.restoredPendingMarker != null ||
          !resolvedBloc.state.canMutate)) {
    return showPendingExpenseWriteSheet<RecordOperatingExpenseInput>(context, bloc: resolvedBloc);
  }
  final l10n = context.l10n;
  return showAppBottomSheet<RecordOperatingExpenseInput>(
    context,
    builder: (_) => _DisburseModalShell<RecordOperatingExpenseInput>(
      title: l10n.acctRecordApprovedOperatingTitle,
      subtitle: '${request.payee} · ${Formatters.money(request.amount)}',
      slideLabel: l10n.acctSlideConfirmOperating,
      confirmedLabel: l10n.acctSlideSubmittingOperating,
      maxAmount: request.amount,
      showAmountField: false,
      bloc: resolvedBloc,
      pinnedIdempotencyKey: pinnedIdempotencyKey,
      buildInput:
          ({
            required amount,
            required paidAt,
            required method,
            required doc,
            required ref,
            required note,
            required key,
          }) => RecordOperatingExpenseInput(
            requestId: request.id,
            paidAt: paidAt,
            method: method,
            documentNumber: doc,
            transactionRef: ref,
            note: note,
            idempotencyKey: key,
          ),
      onDispatch: (b, input) => b.add(AccountantOperatingExpenseRecorded(input)),
    ),
  );
}

typedef _DisburseInputBuilder<T> = T Function({
  required int amount,
  required String paidAt,
  required String method,
  required String doc,
  required String ref,
  required String note,
  required String key,
});

class _DisburseModalShell<T> extends StatefulWidget {
  const _DisburseModalShell({
    required this.title,
    required this.subtitle,
    required this.slideLabel,
    required this.confirmedLabel,
    required this.maxAmount,
    required this.showAmountField,
    required this.buildInput,
    required this.onDispatch,
    this.bloc,
    this.pinnedIdempotencyKey,
  });

  final String title;
  final String subtitle;
  final String slideLabel;
  final String confirmedLabel;
  final int maxAmount;
  final bool showAmountField;
  final _DisburseInputBuilder<T> buildInput;
  final void Function(AccountantExpensesBloc bloc, T input) onDispatch;
  final AccountantExpensesBloc? bloc;
  final String? pinnedIdempotencyKey;

  @override
  State<_DisburseModalShell<T>> createState() => _DisburseModalShellState<T>();
}

class _DisburseModalShellState<T> extends State<_DisburseModalShell<T>> {
  late final IdempotencyKeySlot _idempotencySlot;
  late final _amountCtrl = TextEditingController(text: '${widget.maxAmount}');
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _docCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  @override
  void initState() {
    super.initState();
    _idempotencySlot = IdempotencyKeySlot(pinnedKey: widget.pinnedIdempotencyKey);
    _amountCtrl.addListener(_onChanged);
    _dateCtrl.addListener(_onChanged);
    _docCtrl.addListener(_onChanged);
    _refCtrl.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() => _error = null);
  }

  bool get _canConfirm {
    if (widget.showAmountField) {
      final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
      if (amount == null || amount <= 0 || amount > widget.maxAmount) return false;
    }
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) return false;
    if (_docCtrl.text.trim().isEmpty) return false;
    if (_method == 'bank_transfer' && _refCtrl.text.trim().isEmpty) return false;
    return true;
  }

  @override
  void dispose() {
    _amountCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _dateCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _docCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _refCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _failValidation(String message) => setState(() {
    _error = message;
    _slideReset++;
  });

  void _submit() {
    if (widget.bloc?.state.canMutate == false) return;
    final l10n = context.l10n;
    final amount = widget.showAmountField ? AccountingStatusHelpers.parseVnd(_amountCtrl.text) : widget.maxAmount;
    if (amount == null || amount <= 0 || amount > widget.maxAmount) {
      return _failValidation(l10n.acctErrDisburseRange(Formatters.money(widget.maxAmount)));
    }
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) return _failValidation(l10n.acctErrPaidDateFormat);
    if (_docCtrl.text.trim().isEmpty) return _failValidation(l10n.acctErrExpenseDocRequired);
    if (_method == 'bank_transfer' && _refCtrl.text.trim().isEmpty) {
      return _failValidation(l10n.acctErrBankTransferRefRequired);
    }
    final paidAt = _dateCtrl.text.trim();
    final doc = _docCtrl.text.trim();
    final ref = _method == 'cash' ? '' : _refCtrl.text.trim();
    final note = _noteCtrl.text.trim();
    final key = _idempotencySlot.resolveForPayload('$amount|$paidAt|$_method|$doc|$ref|$note');
    final input = widget.buildInput(
      amount: amount,
      paidAt: paidAt,
      method: _method,
      doc: doc,
      ref: ref,
      note: note,
      key: key,
    );
    final bloc = widget.bloc;
    if (bloc != null) {
      widget.onDispatch(bloc, input);
    } else {
      Navigator.of(context).pop(input);
    }
  }

  Widget _buildBody(BuildContext context, {bool locked = false, AccountantExpensesState? state}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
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
            Row(
              children: [
                Expanded(
                  child: Text(widget.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                  onPressed: state?.submitStatus == SubmitStatus.submitting
                      ? null
                      : () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(widget.subtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            if (state?.writeRecoveryFailure != null && widget.bloc != null)
              AccountingWriteRecoveryBanner(
                failure: state!.writeRecoveryFailure,
                onReload: () => widget.bloc!.add(const AccountantExpensesRefreshed()),
              ),
            if ((state?.pendingWrite != null || state?.restoredPendingMarker != null) && widget.bloc != null) ...[
              PendingExpenseWriteCard(bloc: widget.bloc!, state: state!, detailed: true),
              const SizedBox(height: AppSpacing.sm),
            ],
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.verified_user_outlined,
              title: l10n.acctIdempotentDisburseTitle,
              message: l10n.acctIdempotentDisburseMsg,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (widget.showAmountField) ...[
              AppTextField(
                label: l10n.acctExpenseAmountVndField,
                controller: _amountCtrl,
                enabled: !locked,
                keyboardType: TextInputType.number,
                inputFormatters: const [VndThousandsInputFormatter()],
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppTextField(label: l10n.acctActualPaidDateField, controller: _dateCtrl, enabled: !locked),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final m in const ['bank_transfer', 'cash'])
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
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctExpenseVoucherRequiredField, controller: _docCtrl, enabled: !locked),
            if (_method == 'bank_transfer') ...[
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.acctBankRefRequiredField, controller: _refCtrl, enabled: !locked),
            ],
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctNoteLabel, controller: _noteCtrl, enabled: !locked),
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
              key: ValueKey('disburse-slide-$_slideReset'),
              label: widget.slideLabel,
              confirmedLabel: widget.confirmedLabel,
              destructive: true,
              enabled: _canConfirm && !locked,
              onConfirmed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    if (bloc == null) return _buildBody(context);
    return BlocConsumer<AccountantExpensesBloc, AccountantExpensesState>(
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
                : context.l10n.acctDisburseFailedFallback,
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
