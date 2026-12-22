import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet điều chỉnh thưởng/khấu trừ & xác nhận BHXH phiếu lương nháp (`PATCH /hr/payroll/:id/adjustments`).
Future<PayrollAdjustmentInput?> showPayrollAdjustSheet(BuildContext context, {required PayrollRecord record}) {
  return showAppBottomSheet<PayrollAdjustmentInput>(context, builder: (_) => _PayrollAdjustForm(record: record));
}

class _PayrollAdjustForm extends StatefulWidget {
  const _PayrollAdjustForm({required this.record});

  final PayrollRecord record;

  @override
  State<_PayrollAdjustForm> createState() => _PayrollAdjustFormState();
}

class _PayrollAdjustFormState extends State<_PayrollAdjustForm> {
  late final _otherAllowCtrl = TextEditingController(
    text: VndThousandsInputFormatter.formatDigits(widget.record.otherAllowance),
  );
  late final _insCtrl = TextEditingController(
    text: VndThousandsInputFormatter.formatDigits(widget.record.insuranceDeduction),
  );
  late final _advCtrl = TextEditingController(
    text: VndThousandsInputFormatter.formatDigits(widget.record.advancePayment),
  );
  late final _otherDedCtrl = TextEditingController(
    text: VndThousandsInputFormatter.formatDigits(widget.record.otherDeduction),
  );
  late final _basisCtrl = TextEditingController(text: widget.record.insuranceBasisNote);
  late final _noteCtrl = TextEditingController(text: widget.record.note);
  late bool _insuranceConfirmed = widget.record.insuranceConfirmed;
  String? _error;

  @override
  void dispose() {
    _otherAllowCtrl.dispose();
    _insCtrl.dispose();
    _advCtrl.dispose();
    _otherDedCtrl.dispose();
    _basisCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final otherAllow = VndThousandsInputFormatter.parseDigits(_otherAllowCtrl.text);
    final ins = VndThousandsInputFormatter.parseDigits(_insCtrl.text);
    final adv = VndThousandsInputFormatter.parseDigits(_advCtrl.text);
    final otherDed = VndThousandsInputFormatter.parseDigits(_otherDedCtrl.text);
    if ([otherAllow, ins, adv, otherDed].any((v) => v == null)) {
      setState(() => _error = l10n.acctErrAdjustmentsNonNegative);
      return;
    }
    if (_insuranceConfirmed && _basisCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.acctErrInsuranceBasisRequired);
      return;
    }
    Navigator.of(context).pop(
      PayrollAdjustmentInput(
        payrollId: widget.record.id,
        otherAllowance: otherAllow!,
        insuranceDeduction: ins!,
        advancePayment: adv!,
        otherDeduction: otherDed!,
        insuranceConfirmed: _insuranceConfirmed,
        insuranceBasisNote: _basisCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
      ),
    );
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
            Text(l10n.acctAdjustPayslipTitle, style: Theme.of(context).textTheme.titleMedium),
            Text(
              '${widget.record.employeeName} (${widget.record.employeeCode})',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.acctBonusAllowanceVndField,
              controller: _otherAllowCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctInsuranceDedVndField,
              controller: _insCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctSalaryAdvanceVndField,
              controller: _advCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctOtherDedVndField,
              controller: _otherDedCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.acctConfirmInsuranceSwitch),
              value: _insuranceConfirmed,
              onChanged: (v) => setState(() => _insuranceConfirmed = v),
            ),
            AppTextField(
              label: l10n.acctInsuranceBasisField,
              controller: _basisCtrl,
              hint: l10n.acctInsuranceBasisHint,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctAccountantNoteField, controller: _noteCtrl, maxLines: 2),
            if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: l10n.acctSavePayrollAdjustBtn, icon: Icons.save_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet xác nhận chi trả bảng lương đã được Hiệu trưởng xác nhận (`confirmed → paid`) kèm **Lucian #462**.
Future<PayrollPayInput?> showPayrollPaySheet(BuildContext context, {required PayrollRecord record}) {
  return showAppBottomSheet<PayrollPayInput>(context, builder: (_) => _PayrollPayForm(record: record));
}

class _PayrollPayForm extends StatefulWidget {
  const _PayrollPayForm({required this.record});

  final PayrollRecord record;

  @override
  State<_PayrollPayForm> createState() => _PayrollPayFormState();
}

class _PayrollPayFormState extends State<_PayrollPayForm> {
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _refCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  bool get _canConfirm => SchoolTime.parseDateKey(_dateCtrl.text.trim()) != null && _refCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _dateCtrl.addListener(_refresh);
    _refCtrl.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() => _error = null);
  }

  @override
  void dispose() {
    _dateCtrl
      ..removeListener(_refresh)
      ..dispose();
    _refCtrl
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) {
      setState(() {
        _error = l10n.acctErrPayrollPaidDateFormat;
        _slideReset++;
      });
      return;
    }
    if (_refCtrl.text.trim().isEmpty) {
      setState(() {
        _error = l10n.acctErrPayrollRefRequired;
        _slideReset++;
      });
      return;
    }
    Navigator.of(context).pop(
      PayrollPayInput(
        payrollId: widget.record.id,
        paidDate: _dateCtrl.text.trim(),
        paymentMethod: _method,
        paymentReference: _refCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            Text(
              l10n.acctConfirmPayrollPayTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              l10n.acctEmployeePeriodSubtitle(widget.record.employeeName, widget.record.month, widget.record.year),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.payments_outlined,
              title: l10n.acctConfirmApprovedPayrollAlertTitle,
              message: l10n.acctConfirmApprovedPayrollAlertMsg,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: l10n.acctPayrollPaidDateField, controller: _dateCtrl),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final m in const ['bank_transfer', 'cash'])
                  AppFilterChip(
                    label: AccountingStatusHelpers.paymentMethodLabel(m),
                    selected: _method == m,
                    onSelected: (_) => setState(() => _method = m),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: l10n.acctVoucherOrRefRequiredField, controller: _refCtrl),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              AppInlineErrorText(message: _error!),
            ] else if (!_canConfirm) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.acctSlideUnlockPayrollHint,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              key: ValueKey('payroll-pay-$_slideReset'),
              label: l10n.acctSlideConfirmPayroll,
              confirmedLabel: l10n.acctSlideSubmittingPayroll,
              destructive: true,
              enabled: _canConfirm,
              onConfirmed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet quản lý Định mức lương hợp đồng nhân sự dành cho Kế toán (`GET/PATCH /timekeeping/payroll-salary-configs`).
Future<void> showAccountantSalaryConfigsSheet(BuildContext context, {required AccountantExpensesBloc bloc}) {
  bloc.add(const AccountantSalaryConfigsRequested());
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<AccountantExpensesBloc>.value(value: bloc, child: const _SalaryConfigsSheetBody()),
  );
}

class _SalaryConfigsSheetBody extends StatelessWidget {
  const _SalaryConfigsSheetBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocBuilder<AccountantExpensesBloc, AccountantExpensesState>(
      builder: (context, state) {
        final bloc = context.read<AccountantExpensesBloc>();
        final revealed = state.salaryRevealed;
        final canEdit = (state.periodInfo == null || state.periodInfo!.isOpen) && state.canMutate;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.acctSalaryConfigSheetTitle,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.salaryConfigsLoading)
                  const AppSkeleton(itemCount: 3)
                else if (state.salaryConfigs.isEmpty)
                  AppEmptyState(icon: Icons.payments_outlined, title: l10n.acctSalaryConfigEmpty)
                else
                  for (final entry in state.salaryConfigs) ...[
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      onTap: canEdit
                          ? () async {
                              final input = await _showEditSingleSalaryConfig(context, entry: entry);
                              if (input != null && context.mounted) {
                                bloc.add(AccountantSalaryConfigUpdated(input));
                              }
                            }
                          : null,
                      child: AppCardHeader(
                        title: Text(
                          entry.fullName,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${entry.employeeCode} · ${PreschoolEnums.positionLabel(entry.position)}\n'
                          '${PrivacyMask.money(entry.baseSalary, revealed: revealed)} · '
                          '${l10n.acctStandardWorkDaysField}: ${entry.standardWorkDays}',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: canEdit
                            ? const Icon(Icons.edit_outlined, size: AppSizes.iconSm)
                            : const Icon(Icons.lock_outline_rounded, size: AppSizes.iconSm),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<UpdateSalaryConfigInput?> _showEditSingleSalaryConfig(
    BuildContext context, {
    required AccountantSalaryConfigEntry entry,
  }) {
    return showAppBottomSheet<UpdateSalaryConfigInput>(
      context,
      showCloseButton: true,
      builder: (_) => _SingleSalaryConfigEditForm(entry: entry),
    );
  }
}

class _SingleSalaryConfigEditForm extends StatefulWidget {
  const _SingleSalaryConfigEditForm({required this.entry});

  final AccountantSalaryConfigEntry entry;

  @override
  State<_SingleSalaryConfigEditForm> createState() => _SingleSalaryConfigEditFormState();
}

class _SingleSalaryConfigEditFormState extends State<_SingleSalaryConfigEditForm> {
  late final _baseCtrl = TextEditingController(text: VndThousandsInputFormatter.formatDigits(widget.entry.baseSalary));
  late final _posCtrl = TextEditingController(
    text: VndThousandsInputFormatter.formatDigits(widget.entry.positionAllowance),
  );
  late final _lunchCtrl = TextEditingController(
    text: VndThousandsInputFormatter.formatDigits(widget.entry.lunchAllowance),
  );
  late final _daysCtrl = TextEditingController(text: '${widget.entry.standardWorkDays}');
  String? _error;

  @override
  void dispose() {
    _baseCtrl.dispose();
    _posCtrl.dispose();
    _lunchCtrl.dispose();
    _daysCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = widget.entry;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${entry.fullName} (${entry.employeeCode})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.acctBaseSalaryField,
              controller: _baseCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctPositionAllowanceField,
              controller: _posCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctLunchAllowanceField,
              controller: _lunchCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctStandardWorkDaysField,
              controller: _daysCtrl,
              keyboardType: TextInputType.number,
            ),
            if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.acctSaveSalaryConfigBtn,
              icon: Icons.save_outlined,
              onPressed: () {
                final base = AccountingStatusHelpers.parseVnd(_baseCtrl.text);
                final pos = AccountingStatusHelpers.parseVnd(_posCtrl.text);
                final lunch = AccountingStatusHelpers.parseVnd(_lunchCtrl.text);
                if ([base, pos, lunch].any((v) => v == null)) {
                  setState(() => _error = l10n.acctErrAmountsNonNegative);
                  return;
                }
                final days = int.tryParse(_daysCtrl.text.trim());
                if (days == null || days < 1 || days > 31) {
                  setState(() => _error = '${l10n.acctStandardWorkDaysField}: 1–31');
                  return;
                }
                Navigator.of(context).pop(
                  UpdateSalaryConfigInput(
                    employeeId: entry.employeeId,
                    baseSalary: base!,
                    positionAllowance: pos!,
                    lunchAllowance: lunch!,
                    standardWorkDays: days,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
