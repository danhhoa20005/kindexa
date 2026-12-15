import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../bloc/hr_payroll_comms_bloc.dart';
import 'hr_payroll_detail_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 4 — Tạo bảng lương nháp (**Lucian #462** trượt xác nhận) & theo dõi tiến độ duyệt/chi trả.
///
/// SECURITY: HR chỉ được lập bảng lương nháp (`POST /hr/payroll/generate`) và theo dõi;
/// KHÔNG hiển thị nút đối soát (Kế toán), phê duyệt (Hiệu trưởng) hay chi trả (Kế toán).
class HrPayrollTab extends StatelessWidget {
  const HrPayrollTab({super.key, required this.state});

  final HrPayrollCommsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final l10n = context.l10n;
    final sem = context.semantic;
    final report = state.payrollReport;
    final payrolls = report?.payrolls ?? const <HrPayrollEntry>[];
    final revealed = state.salaryRevealed;

    if (state.status == LoadStatus.failure && report == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HrMonthSelector(month: state.month, onChanged: (m) => bloc.add(HrPayrollMonthChanged(m))),
          const SizedBox(height: AppSpacing.sm),
          AppErrorState(
            failure: state.failure ?? state.partialFailure ?? const UnknownFailure(),
            onRetry: () => bloc.add(HrPayrollMonthChanged(state.month)),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrMonthSelector(month: state.month, onChanged: (m) => bloc.add(HrPayrollMonthChanged(m))),
        const SizedBox(height: AppSpacing.xs),
        LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: l10n.hrOpsPayRoleSepTitle,
          message: l10n.hrOpsPayRoleSepMsg,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.hrOpsPayGenerateBtn,
                icon: Icons.calculate_outlined,
                loading: state.submitStatus == SubmitStatus.submitting,
                onPressed: () => _openGenerateSheet(context, bloc),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: PrivacyRevealButton(
                revealed: revealed,
                onToggle: () => bloc.add(const HrPayrollSalaryRevealToggled()),
                onAutoHide: () => bloc.add(const HrPayrollSalaryRevealHidden()),
                showLabel: l10n.hrOpsPayShowSalary,
                hideLabel: l10n.hrOpsPayHideSalary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (report != null) ...[
          HnStatStrip(
            items: [
              HnStatItem(
                label: l10n.hrOpsPayStatSlips,
                value: '${report.totalEmployees}',
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              HnStatItem(
                label: l10n.hrOpsPayStatTotalNet,
                value: PrivacyMask.money(report.totalNet, revealed: revealed),
                accentColor: sem.success,
              ),
            ],
          ),
          if (report.salaryReviewCount > 0 || report.exceptionEntries.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              button: true,
              label: l10n.hrOpsPayExceptionSemantic,
              child: InkWell(
                borderRadius: AppRadius.card,
                onTap: report.exceptionEntries.isNotEmpty
                    ? () => showHrPayrollExceptionDetailSheet(
                        context,
                        entry: report.exceptionEntries.first,
                        revealed: revealed,
                        flaggedEntries: report.exceptionEntries,
                      )
                    : null,
                child: LucianInlineAlert(
                  tone: report.shortfallCount > 0 ? LucianAlertTone.danger : LucianAlertTone.warning,
                  title: l10n.hrOpsPayExceptionBannerTitle,
                  message: _exceptionBannerMessage(report, l10n),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
        if (payrolls.isEmpty)
          AppEmptyState(
            title: l10n.hrOpsPayEmptyTitle(state.month.displayLabel),
            message: l10n.hrOpsPayEmptyMsg,
            icon: Icons.payments_outlined,
          )
        else
          for (final entry in payrolls) ...[
            _PayrollMonitorCard(
              entry: entry,
              revealed: revealed,
              onTap: () => showHrPayrollExceptionDetailSheet(context, entry: entry, revealed: revealed),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  static String _exceptionBannerMessage(HrPayrollReport report, AppLocalizations l10n) {
    final parts = <String>[
      if (report.salaryReviewCount > 0) l10n.hrOpsPayExLowBase(report.salaryReviewCount),
      if (report.shortfallCount > 0) l10n.hrOpsPayExShortfall(report.shortfallCount),
      if (report.unconfirmedInsuranceCount > 0) l10n.hrOpsPayExUnconfirmedIns(report.unconfirmedInsuranceCount),
    ];
    if (parts.isEmpty) return l10n.hrOpsPayExDefaultMsg;
    return l10n.hrOpsPayExJoinedMsg(parts.join(' · '));
  }

  Future<void> _openGenerateSheet(BuildContext context, HrPayrollCommsBloc bloc) {
    return showAppBottomSheet<void>(
      context,
      builder: (sheetCtx) {
        final l10n = sheetCtx.l10n;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.hrOpsPayGenSheetTitle(state.month.displayLabel),
                style: Theme.of(sheetCtx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.sm),
              LucianInlineAlert(
                tone: LucianAlertTone.info,
                title: l10n.hrOpsPayGenPreserveTitle,
                message: l10n.hrOpsPayGenPreserveMsg(state.month.displayLabel),
              ),
              const SizedBox(height: AppSpacing.md),
              LucianSlideConfirm(
                label: l10n.hrOpsPayGenSlideLabel,
                confirmedLabel: l10n.hrOpsPayGenSlideDone,
                onConfirmed: () {
                  bloc.add(const HrDraftPayrollGenerated());
                  Navigator.of(sheetCtx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PayrollMonitorCard extends StatelessWidget {
  const _PayrollMonitorCard({required this.entry, required this.revealed, required this.onTap});

  final HrPayrollEntry entry;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.payrollStatus(entry.status);
    final workDaysStr = entry.actualWorkDays == entry.actualWorkDays.roundToDouble()
        ? '${entry.actualWorkDays.round()}'
        : '${entry.actualWorkDays}';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(entry.employeeName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${entry.employeeCode} · ${PreschoolEnums.positionLabel(entry.position)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          if (entry.hasAnyException) ...[
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (entry.hasLowBaseSalary)
                  AppStatusChip(label: l10n.hrOpsPayChipLowBase, tone: StatusTone.warning, dense: true),
                if (entry.hasDeductionShortfall)
                  AppStatusChip(label: l10n.hrOpsPayChipShortfall, tone: StatusTone.danger, dense: true),
                if (entry.needsInsuranceConfirmation)
                  AppStatusChip(label: l10n.hrOpsPayChipNoIns, tone: StatusTone.warning, dense: true),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.hrOpsPayWorkdaysLine(
              workDaysStr,
              entry.standardWorkDays,
              _formatDays(entry.paidLeaveDays),
              _formatDays(entry.unpaidLeaveDays),
            ),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.hrOpsPayGrossLine(PrivacyMask.money(entry.grossSalary, revealed: revealed)),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              Text(
                l10n.hrOpsPayNetLine(PrivacyMask.money(entry.netSalary, revealed: revealed)),
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDays(double v) => v == v.truncateToDouble() ? '${v.toInt()}' : '$v';
}
