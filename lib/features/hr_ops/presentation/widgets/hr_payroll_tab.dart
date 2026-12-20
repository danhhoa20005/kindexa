import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../bloc/hr_payroll_comms_bloc.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 4 HR — Bảng chấm công tổng hợp tháng (`GET /timekeeping/timesheet/monthly`).
///
/// SECURITY (`7bdc44cd` Segregation of Duties):
/// - HR chỉ quản lý ngày công, giờ làm và cảnh báo chấm công tháng; không chứa trường tiền lương.
/// - Mọi thao tác định mức lương hợp đồng, lập bảng lương nháp và chi trả thuộc độc quyền Kế toán.
class HrPayrollTab extends StatelessWidget {
  const HrPayrollTab({super.key, required this.state});

  final HrPayrollCommsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final l10n = context.l10n;
    final sem = context.semantic;
    final report = state.monthlyTimesheetReport;
    final rows = report?.rows ?? const <HrMonthlyTimesheetRow>[];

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
          title: l10n.hrOpsTimesheetRoleSepTitle,
          message: l10n.hrOpsTimesheetRoleSepMsg,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (report != null) ...[
          HnStatStrip(
            items: [
              HnStatItem(
                label: l10n.hrOpsTimesheetStatStaff,
                value: '${report.totalEmployees}',
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              HnStatItem(label: l10n.hrOpsTimesheetStatActive, value: '${report.activeWorkers}', accentColor: sem.info),
              HnStatItem(
                label: l10n.hrOpsTimesheetStatTotalCong,
                value: _fmtNum(report.totalCong),
                accentColor: sem.success,
              ),
              HnStatItem(
                label: l10n.hrOpsTimesheetStatAlerts,
                value: '${report.totalAlerts}',
                accentColor: report.totalAlerts > 0 ? sem.warning : sem.neutral,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (rows.isEmpty)
          AppEmptyState(
            title: l10n.hrOpsTimesheetEmptyTitle(state.month.displayLabel),
            message: l10n.hrOpsTimesheetEmptyMsg,
            icon: Icons.calendar_month_outlined,
          )
        else
          for (final row in rows) ...[
            _MonthlyTimesheetRowCard(row: row, standardWorkDays: report?.standardWorkDays ?? 26),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  static String _fmtNum(double v) => v == v.truncateToDouble() ? '${v.toInt()}' : v.toStringAsFixed(1);
}

class _MonthlyTimesheetRowCard extends StatelessWidget {
  const _MonthlyTimesheetRowCard({required this.row, required this.standardWorkDays});

  final HrMonthlyTimesheetRow row;
  final int standardWorkDays;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final posLabel = PreschoolEnums.positionLabel(row.position);
    final subtitleParts = <String>[
      if (row.employeeCode.isNotEmpty) row.employeeCode,
      if (posLabel.isNotEmpty) posLabel,
      if (row.departmentName.isNotEmpty) row.departmentName,
    ];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(row.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              subtitleParts.join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: '${_fmt(row.totalCong)}/$standardWorkDays',
              tone: row.totalCong >= standardWorkDays
                  ? StatusTone.success
                  : (row.totalCong > 0 ? StatusTone.info : StatusTone.neutral),
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.hrOpsTimesheetCongLine(
              _fmt(row.totalCong),
              standardWorkDays,
              row.actualPresentDays,
              _fmt(row.paidLeaveDays),
            ),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.hrOpsTimesheetHoursLine(_fmt(row.normalHours), _fmt(row.overtimeHours)),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (row.hasAlerts) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (row.lateCount > 0)
                  AppStatusChip(
                    label: l10n.hrOpsTimesheetLateChip(row.lateCount, row.totalLateMinutes),
                    tone: StatusTone.warning,
                    dense: true,
                  ),
                if (row.missingCheckoutCount > 0)
                  AppStatusChip(
                    label: l10n.hrOpsTimesheetMissingOutChip(row.missingCheckoutCount),
                    tone: StatusTone.danger,
                    dense: true,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _fmt(double v) => v == v.truncateToDouble() ? '${v.toInt()}' : v.toStringAsFixed(1);
}
