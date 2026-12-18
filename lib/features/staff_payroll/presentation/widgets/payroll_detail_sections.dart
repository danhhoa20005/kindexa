import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_payroll_entities.dart';

/// Nội dung chi tiết phiếu lương với cơ chế che số tiền mặc định (`PrivacyMask`).
class PayrollDetailSections extends StatelessWidget {
  const PayrollDetailSections({
    super.key,
    required this.slip,
    required this.employee,
    required this.lastUpdated,
    required this.revealed,
  });

  final PayrollSlip slip;
  final StaffEmployeeInfo? employee;
  final DateTime? lastUpdated;
  final bool revealed;

  String _fmtDays(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);

  String _money(int amount, String locale) => PrivacyMask.money(amount, revealed: revealed, locale: locale);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final (statusLabel, statusTone) = switch (slip.status) {
      'paid' => (l10n.payrollStatusPaid, StatusTone.success),
      'confirmed' => (l10n.payrollStatusConfirmed, StatusTone.info),
      'reviewed' => (l10n.payrollStatusReviewed, StatusTone.warning),
      _ => (l10n.payrollStatusDraft, StatusTone.neutral),
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: lastUpdated),
          ),
        HnStaggerReveal(
          index: 0,
          child: AppCard(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCardHeader(
                  title: Text(
                    employee?.fullName.isNotEmpty == true ? employee!.fullName : l10n.payrollNetSalary,
                    style: theme.textTheme.titleSmall,
                  ),
                  trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.payrollNetSalary,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                LucianRollingMetric(
                  value: _money(slip.netSalary, locale),
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${l10n.payrollWorkDays}: ${l10n.payrollWorkDaysValue(_fmtDays(slip.actualWorkDays), _fmtDays(slip.standardWorkDays))}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStaggerReveal(
          index: 1,
          child: AppCard(
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.payments_outlined,
                  label: l10n.payrollBaseSalary,
                  value: _money(slip.baseSalary, locale),
                ),
                if (slip.overtimePay > 0)
                  InfoRow(
                    icon: Icons.more_time_rounded,
                    label: l10n.payrollOvertimePay,
                    value: _money(slip.overtimePay, locale),
                  ),
              ],
            ),
          ),
        ),
        AppSectionHeader(title: l10n.payrollAllowancesSection),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                icon: Icons.workspace_premium_outlined,
                label: l10n.payrollAllowancePosition,
                value: _money(slip.allowances.position, locale),
              ),
              InfoRow(
                icon: Icons.lunch_dining_outlined,
                label: l10n.payrollAllowanceLunch,
                value: _money(slip.allowances.lunch, locale),
              ),
              InfoRow(
                icon: Icons.add_circle_outline,
                label: l10n.payrollAllowanceOther,
                value: _money(slip.allowances.other, locale),
              ),
              const Divider(height: AppSpacing.sm),
              InfoRow(
                icon: Icons.summarize_outlined,
                label: l10n.payrollAllowanceTotal,
                value: _money(slip.allowances.total, locale),
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.payrollDeductionsSection),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                icon: Icons.health_and_safety_outlined,
                label: l10n.payrollDeductionInsurance,
                value: _money(slip.deductions.insurance, locale),
              ),
              InfoRow(
                icon: Icons.account_balance_wallet_outlined,
                label: l10n.payrollDeductionAdvance,
                value: _money(slip.deductions.advancePayment, locale),
              ),
              InfoRow(
                icon: Icons.remove_circle_outline,
                label: l10n.payrollDeductionOther,
                value: _money(slip.deductions.other, locale),
              ),
              const Divider(height: AppSpacing.sm),
              InfoRow(
                icon: Icons.summarize_outlined,
                label: l10n.payrollDeductionTotal,
                value: _money(slip.deductions.total, locale),
              ),
            ],
          ),
        ),
        if (slip.note.isNotEmpty || slip.paymentReference.isNotEmpty || slip.paidAt != null) ...[
          AppSectionHeader(title: l10n.payrollDetailsSection),
          AppCard(
            child: Column(
              children: [
                if (slip.paymentMethod.isNotEmpty)
                  InfoRow(
                    icon: Icons.credit_card_outlined,
                    label: l10n.payrollPaymentMethod,
                    value: slip.paymentMethod == 'cash' ? l10n.payrollMethodCash : l10n.payrollMethodBank,
                  ),
                if (slip.paymentReference.isNotEmpty)
                  InfoRow(
                    icon: Icons.tag_outlined,
                    label: l10n.payrollPaymentRef,
                    value: PrivacyMask.code(slip.paymentReference, revealed: revealed),
                  ),
                if (slip.paidAt != null)
                  InfoRow(
                    icon: Icons.event_available_outlined,
                    label: l10n.payrollPaidAt,
                    value: Formatters.date(slip.paidAt, locale),
                  ),
                if (slip.note.isNotEmpty) InfoRow(icon: Icons.notes_outlined, label: l10n.commonNote, value: slip.note),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.payrollPrivacyNote,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
