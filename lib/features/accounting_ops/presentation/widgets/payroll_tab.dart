import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Phân mục 1 của Tab Chi & Lương: Bảng lương tháng với chế độ che lương mặc định ([PrivacyMask]).
///
/// SECURITY: Kế toán CHỈ có quyền điều chỉnh nháp (`draft`), chuyển `draft → reviewed`
/// và chi trả `confirmed → paid`. Tuyệt đối KHÔNG hiển thị nút xác nhận (`confirmed` — của Hiệu trưởng).
class PayrollTab extends StatelessWidget {
  const PayrollTab({
    super.key,
    required this.state,
    required this.onToggleReveal,
    required this.onAutoHide,
    required this.onAdjustPayroll,
    required this.onMarkReviewed,
    required this.onMarkPaid,
    this.onGeneratePayroll,
    this.onOpenSalaryConfigs,
    this.onTapPayroll,
  });

  final AccountantExpensesState state;
  final VoidCallback onToggleReveal;
  final VoidCallback onAutoHide;
  final ValueChanged<PayrollRecord> onAdjustPayroll;
  final ValueChanged<PayrollRecord> onMarkReviewed;
  final ValueChanged<PayrollRecord> onMarkPaid;
  final VoidCallback? onGeneratePayroll;
  final VoidCallback? onOpenSalaryConfigs;
  final ValueChanged<PayrollRecord>? onTapPayroll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = state.payrollSummary;
    final payrolls = summary?.payrolls ?? const <PayrollRecord>[];
    final revealed = state.salaryRevealed;
    final isClosed = state.isPeriodClosed;
    final writeLocked = isClosed || !state.canMutate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!revealed) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.visibility_off_outlined,
            title: l10n.acctSalaryProtectedTitle,
            message: l10n.acctSalaryProtectedMsg,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCardHeader(
                title: Text(
                  l10n.acctTotalPayrollMonthHeader(state.month.displayLabel),
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: Text(l10n.acctPayslipsFullCount(summary?.totalEmployees ?? 0)),
                trailing: PrivacyRevealButton(
                  revealed: revealed,
                  onToggle: onToggleReveal,
                  onAutoHide: onAutoHide,
                  showLabel: l10n.acctShowSalary,
                  hideLabel: l10n.acctHideSalary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              MoneyRow(
                label: l10n.acctTotalNetPayLabel,
                value: PrivacyMask.money(summary?.totalNet ?? 0, revealed: revealed),
                emphasize: true,
              ),
              if (onGeneratePayroll != null || onOpenSalaryConfigs != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (onGeneratePayroll != null)
                      AppButton(
                        label: l10n.acctGeneratePayrollBtn,
                        icon: Icons.calculate_outlined,
                        expand: false,
                        onPressed: writeLocked ? null : onGeneratePayroll,
                      ),
                    if (onOpenSalaryConfigs != null)
                      AppButton(
                        label: l10n.acctSalaryConfigBtn,
                        icon: Icons.settings_suggest_outlined,
                        variant: AppButtonVariant.outlined,
                        expand: false,
                        onPressed: onOpenSalaryConfigs,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (payrolls.isEmpty)
          AppEmptyState(
            title: l10n.acctNoPayrollMonthTitle,
            message: l10n.acctNoPayrollMonthMsg,
            icon: Icons.payments_outlined,
          )
        else
          for (final record in payrolls) ...[
            _PayrollCard(
              record: record,
              revealed: revealed,
              isPeriodClosed: isClosed,
              writeLocked: writeLocked,
              onTap: onTapPayroll == null ? null : () => onTapPayroll!(record),
              onAdjust: () => onAdjustPayroll(record),
              onMarkReviewed: () => onMarkReviewed(record),
              onMarkPaid: () => onMarkPaid(record),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _PayrollCard extends StatelessWidget {
  const _PayrollCard({
    required this.record,
    required this.revealed,
    required this.isPeriodClosed,
    required this.writeLocked,
    required this.onAdjust,
    required this.onMarkReviewed,
    required this.onMarkPaid,
    this.onTap,
  });

  final PayrollRecord record;
  final bool revealed;
  final bool isPeriodClosed;
  final bool writeLocked;
  final VoidCallback onAdjust;
  final VoidCallback onMarkReviewed;
  final VoidCallback onMarkPaid;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (label, tone, icon) = AccountingStatusHelpers.payrollStatus(record.status);
    final readyForReview =
        record.insuranceConfirmed && record.insuranceBasisNote.isNotEmpty && record.deductionShortfall == 0;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(record.employeeName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${record.employeeCode}${record.departmentName.isNotEmpty ? ' · ${record.departmentName}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: label, tone: tone, icon: icon),
          ),
          const SizedBox(height: AppSpacing.xs),
          MoneyRow(
            label: l10n.acctGrossShortLabel,
            value: PrivacyMask.money(record.grossSalary, revealed: revealed),
          ),
          MoneyRow(
            label: l10n.acctNetShortLabel,
            value: PrivacyMask.money(record.netSalary, revealed: revealed),
            emphasize: true,
            valueColor: semantic.success,
          ),
          Text(
            l10n.acctWorkAndInsuranceLine(
              record.actualWorkDays,
              record.standardWorkDays,
              record.insuranceConfirmed ? l10n.acctConfirmedLabel : l10n.acctUnconfirmedLabel,
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
          ),
          if (record.status == 'draft' && !readyForReview) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.acctInsuranceConfirmHint, style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning)),
          ],
          if (record.status == 'paid') ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              '${l10n.acctPaidOnDate(Formatters.date(record.paidAt))} · ${AccountingStatusHelpers.paymentMethodLabel(record.paymentMethod)}${record.paymentReference.isNotEmpty ? ' (${record.paymentReference})' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ],
          if (record.canEditAdjustments || record.canMarkPaid) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (record.canEditAdjustments)
                  AppButton(
                    label: l10n.acctAdjustAndInsurance,
                    icon: Icons.tune_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: writeLocked ? null : onAdjust,
                  ),
                if (record.canMarkReviewed)
                  AppButton(
                    label: l10n.acctSendToPrincipalReview,
                    icon: Icons.send_outlined,
                    variant: AppButtonVariant.tonal,
                    expand: false,
                    onPressed: (writeLocked || !readyForReview) ? null : onMarkReviewed,
                  ),
                if (record.canMarkPaid)
                  AppButton(
                    label: isPeriodClosed ? l10n.acctPeriodClosedShort : l10n.acctConfirmPaySalary,
                    icon: Icons.payments_outlined,
                    expand: false,
                    onPressed: writeLocked ? null : onMarkPaid,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
