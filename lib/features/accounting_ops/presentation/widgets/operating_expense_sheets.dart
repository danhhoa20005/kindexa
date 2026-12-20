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
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_disburse_sheets.dart';
import 'accounting_status_helpers.dart';

AccountantExpensesBloc? _tryReadExpensesBloc(BuildContext context) {
  try {
    return context.read<AccountantExpensesBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Bottom sheet tạo đề xuất chi vận hành (`POST /finance/operating-expense-requests` kèm `Idempotency-Key` ghim phiên).
Future<CreateOperatingRequestInput?> showCreateOperatingRequestSheet(
  BuildContext context, {
  AccountantExpensesBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final resolvedBloc = bloc ?? _tryReadExpensesBloc(context);
  if (resolvedBloc != null &&
      (resolvedBloc.state.pendingWrite != null ||
          resolvedBloc.state.restoredPendingMarker != null ||
          !resolvedBloc.state.canMutate)) {
    return showPendingExpenseWriteSheet<CreateOperatingRequestInput>(context, bloc: resolvedBloc);
  }
  return showAppBottomSheet<CreateOperatingRequestInput>(
    context,
    builder: (_) => _CreateOperatingRequestForm(bloc: resolvedBloc, pinnedIdempotencyKey: pinnedIdempotencyKey),
  );
}

class _CreateOperatingRequestForm extends StatefulWidget {
  const _CreateOperatingRequestForm({this.bloc, this.pinnedIdempotencyKey});

  final AccountantExpensesBloc? bloc;
  final String? pinnedIdempotencyKey;

  @override
  State<_CreateOperatingRequestForm> createState() => _CreateOperatingRequestFormState();
}

class _CreateOperatingRequestFormState extends State<_CreateOperatingRequestForm> {
  late final IdempotencyKeySlot _idempotencySlot;
  String _category = 'utilities';
  final _payeeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _idempotencySlot = IdempotencyKeySlot(pinnedKey: widget.pinnedIdempotencyKey);
  }

  @override
  void dispose() {
    _payeeCtrl.dispose();
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.bloc?.state.canMutate == false) return;
    final l10n = context.l10n;
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (_payeeCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.acctErrPayeeRequired);
      return;
    }
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.acctErrExpenseDescRequired);
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = l10n.acctErrProposedAmountPositive);
      return;
    }
    final payee = _payeeCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final input = CreateOperatingRequestInput(
      category: _category,
      payee: payee,
      description: desc,
      amount: amount,
      idempotencyKey: _idempotencySlot.resolveForPayload('$_category|$payee|$desc|$amount'),
    );
    final bloc = widget.bloc;
    if (bloc != null) {
      setState(() => _error = null);
      bloc.add(AccountantOperatingRequestCreated(input));
    } else {
      Navigator.of(context).pop(input);
    }
  }

  Widget _buildBody(BuildContext context, {bool submitting = false}) {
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
            Text(l10n.acctCreateOperatingRequestTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final c in const ['utilities', 'rent', 'maintenance', 'services', 'other'])
                  AppFilterChip(
                    label: AccountingStatusHelpers.operatingCategoryLabel(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: l10n.acctPayeeRequiredField, controller: _payeeCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctExpenseDescRequiredField, controller: _descCtrl, maxLines: 2),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctProposedAmountVndField,
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: submitting ? l10n.acctSubmittingProposal : l10n.acctSubmitProposalForApproval,
              icon: Icons.send_outlined,
              onPressed: submitting ? null : _submit,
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
          (b.submitStatus == SubmitStatus.failure && a.submitFailure != b.submitFailure),
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && mounted) {
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure && mounted) {
          setState(() {
            _error = state.submitFailure != null
                ? failureMessage(context.l10n, state.submitFailure!)
                : context.l10n.acctOperatingRequestFailedFallback;
          });
        }
      },
      builder: (context, state) => PopScope(
        canPop: state.submitStatus != SubmitStatus.submitting,
        child: _buildBody(context, submitting: !state.canMutate),
      ),
    );
  }
}

/// Bottom sheet giải ngân khoản chi vận hành đã duyệt (`POST /finance/operating-expenses` kèm `Idempotency-Key` ghim & `LucianSlideConfirm`).
Future<RecordOperatingExpenseInput?> showRecordOperatingExpenseSheet(
  BuildContext context, {
  required OperatingExpenseRequestItem request,
  AccountantExpensesBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  return showHardenedOperatingExpenseSheet(
    context,
    request: request,
    bloc: bloc,
    pinnedIdempotencyKey: pinnedIdempotencyKey,
  );
}
