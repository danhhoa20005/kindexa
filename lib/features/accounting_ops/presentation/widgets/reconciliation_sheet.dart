import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet đối soát quỹ cuối ngày (`PUT /finance/cashbook/reconciliation`).
Future<DailyReconciliationInput?> showDailyReconciliationSheet(
  BuildContext context, {
  required CashbookDaySummary day,
}) {
  return showAppBottomSheet<DailyReconciliationInput>(context, builder: (_) => _DailyReconciliationForm(day: day));
}

class _DailyReconciliationForm extends StatefulWidget {
  const _DailyReconciliationForm({required this.day});

  final CashbookDaySummary day;

  @override
  State<_DailyReconciliationForm> createState() => _DailyReconciliationFormState();
}

class _DailyReconciliationFormState extends State<_DailyReconciliationForm> {
  late final CashMethodTotals _seed = widget.day.reconciliation?.actual ?? widget.day.totals;
  late final _cashInCtrl = TextEditingController(text: '${_seed.cashIn}');
  late final _cashOutCtrl = TextEditingController(text: '${_seed.cashOut}');
  late final _bankInCtrl = TextEditingController(text: '${_seed.bankIn}');
  late final _bankOutCtrl = TextEditingController(text: '${_seed.bankOut}');
  late final _walletInCtrl = TextEditingController(text: '${_seed.walletIn}');
  late final _walletOutCtrl = TextEditingController(text: '${_seed.walletOut}');
  late final _evidenceCtrl = TextEditingController(text: widget.day.reconciliation?.evidenceReference ?? '');
  late final _noteCtrl = TextEditingController(text: widget.day.reconciliation?.note ?? '');
  final _reasonCtrl = TextEditingController();
  String? _error;

  int get _expectedRevision => widget.day.reconciliation?.revision ?? 0;

  @override
  void dispose() {
    _cashInCtrl.dispose();
    _cashOutCtrl.dispose();
    _bankInCtrl.dispose();
    _bankOutCtrl.dispose();
    _walletInCtrl.dispose();
    _walletOutCtrl.dispose();
    _evidenceCtrl.dispose();
    _noteCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final cashIn = AccountingStatusHelpers.parseVnd(_cashInCtrl.text);
    final cashOut = AccountingStatusHelpers.parseVnd(_cashOutCtrl.text);
    final bankIn = AccountingStatusHelpers.parseVnd(_bankInCtrl.text);
    final bankOut = AccountingStatusHelpers.parseVnd(_bankOutCtrl.text);
    final walletIn = AccountingStatusHelpers.parseVnd(_walletInCtrl.text);
    final walletOut = AccountingStatusHelpers.parseVnd(_walletOutCtrl.text);
    if ([cashIn, cashOut, bankIn, bankOut, walletIn, walletOut].any((v) => v == null)) {
      setState(() => _error = l10n.acctErrReconNonNegative);
      return;
    }
    if (_evidenceCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.acctErrReconEvidenceRequired);
      return;
    }
    if (_expectedRevision > 0 && _reasonCtrl.text.trim().length < 5) {
      setState(() => _error = l10n.acctErrReconReasonMinLen);
      return;
    }
    Navigator.of(context).pop(
      DailyReconciliationInput(
        workDate: widget.day.workDate,
        actual: CashMethodTotals(
          cashIn: cashIn!,
          cashOut: cashOut!,
          bankIn: bankIn!,
          bankOut: bankOut!,
          walletIn: walletIn!,
          walletOut: walletOut!,
        ),
        evidenceReference: _evidenceCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
        expectedRevision: _expectedRevision,
        changeReason: _reasonCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final book = widget.day.totals;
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
            Text(
              l10n.acctReconSheetTitle(Formatters.dateKeyDisplay(widget.day.workDate)),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              l10n.acctReconBookSummary(
                Formatters.money(book.cashIn),
                Formatters.money(book.cashOut),
                Formatters.money(book.bankIn),
                Formatters.money(book.bankOut),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.acctActualCashInField,
              controller: _cashInCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctActualCashOutField,
              controller: _cashOutCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctActualBankInField,
              controller: _bankInCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctActualBankOutField,
              controller: _bankOutCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctActualWalletInField,
              controller: _walletInCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctActualWalletOutField,
              controller: _walletOutCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctReconEvidenceField,
              controller: _evidenceCtrl,
              hint: l10n.acctReconEvidenceHint,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctReconNoteField, controller: _noteCtrl, maxLines: 2),
            if (_expectedRevision > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.acctReconUpdateReasonField, controller: _reasonCtrl),
            ],
            if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: l10n.acctSaveDailyReconBtn, icon: Icons.fact_check_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
