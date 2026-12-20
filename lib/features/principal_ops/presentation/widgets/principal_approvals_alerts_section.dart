import 'package:flutter/material.dart';

import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Khối hàng đợi chờ duyệt và cảnh báo điều hành ưu tiên dùng thẻ nhóm [HnGroupedCard],
/// hiển thị lỗi tải từng phần trung thực thay vì che dấu bằng trạng thái xanh (`PR01`).
class PrincipalApprovalsAndAlertsSection extends StatelessWidget {
  const PrincipalApprovalsAndAlertsSection({
    super.key,
    required this.isVicePrincipal,
    this.summary,
    this.workCounts,
    this.alerts,
    this.workFailure,
    this.alertsFailure,
    this.onRetry,
    this.onOpenApprovals,
    this.onOpenOperations,
    this.onOpenAlertsSheet,
  });

  final bool isVicePrincipal;
  final ExecutiveSummary? summary;
  final PrincipalWorkCounts? workCounts;
  final PrincipalAlerts? alerts;
  final Failure? workFailure;
  final Failure? alertsFailure;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenApprovals;
  final VoidCallback? onOpenOperations;
  final VoidCallback? onOpenAlertsSheet;

  /// Tổng trên thẻ và từng dòng phải dùng cùng nguồn, kể cả khi chỉ có dữ liệu nhân sự.
  static List<ApprovalCounterItem> countersFor(
    BuildContext context, {
    required bool isVicePrincipal,
    required ExecutiveSummary? summary,
    required PrincipalWorkCounts? workCounts,
  }) {
    if (summary == null) return const [];
    final counters = isVicePrincipal ? summary.academicCareApprovals : summary.executiveApprovals;
    if (counters.isNotEmpty || workCounts != null) return counters;
    final hr = summary.hr;
    final payroll = hr.payrollPendingCount ?? 0;
    final l10n = context.l10n;
    return [
      if (hr.pendingLeaveCount > 0)
        ApprovalCounterItem(key: 'leave', label: l10n.prinQueueStaffLeaves, count: hr.pendingLeaveCount),
      if (!isVicePrincipal && payroll > 0)
        ApprovalCounterItem(key: 'payroll', label: l10n.prinQueuePayroll, count: payroll),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counters = countersFor(context, isVicePrincipal: isVicePrincipal, summary: summary, workCounts: workCounts);
    final queueRows = _buildQueueRows(context, counters);
    final alertRows = _buildAlertRows(context);
    final alertsAction = onOpenAlertsSheet ?? onOpenOperations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinApprovalQueueHeader, topPadding: AppSpacing.md),
        if (workFailure != null)
          AppNoticeBanner(
            tone: StatusTone.warning,
            title: l10n.prinApprovalQueueLoadError,
            message: failureMessage(l10n, workFailure!),
            actionLabel: onRetry != null ? l10n.commonRetry : null,
            onAction: onRetry,
          ),
        if (queueRows.isNotEmpty) ...[
          if (workFailure != null) const SizedBox(height: AppSpacing.xs),
          HnGroupedCard(children: queueRows),
        ] else if (workFailure == null)
          PrincipalEmptyQueueCard(message: l10n.prinApprovalQueueEmpty),
        AppSectionHeader(title: l10n.prinTodayPriorityAlertsHeader, topPadding: AppSpacing.md),
        if (alertsFailure != null) ...[
          AppNoticeBanner(
            tone: StatusTone.warning,
            title: l10n.prinOperationalAlertsLoadError,
            message: failureMessage(l10n, alertsFailure!),
            actionLabel: onRetry != null ? l10n.commonRetry : null,
            onAction: onRetry,
          ),
          if (alerts != null) const SizedBox(height: AppSpacing.xs),
        ],
        if (alerts == null && alertsFailure == null)
          PrincipalEmptyQueueCard(message: l10n.prinNoOperationalAlerts)
        else if (alerts != null) ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            onTap: alertsAction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppStatusChip(
                      label: l10n.prinChipMissingTeachers(alerts!.missingTeacherTotal),
                      tone: alerts!.missingTeacherTotal > 0 ? StatusTone.danger : StatusTone.success,
                      dense: true,
                    ),
                    AppStatusChip(
                      label: l10n.prinChipSecurityIncidents(alerts!.openSecurityIncidents),
                      tone: alerts!.openSecurityIncidents > 0 ? StatusTone.danger : StatusTone.success,
                      dense: true,
                    ),
                    AppStatusChip(
                      label: l10n.prinChipMealDiscrepancies(alerts!.mealDiscrepanciesCount),
                      tone: alerts!.mealDiscrepanciesCount > 0 ? StatusTone.warning : StatusTone.success,
                      dense: true,
                    ),
                    AppStatusChip(
                      label: l10n.prinChipWaitingPickup(alerts!.totalAtSchool),
                      tone: StatusTone.info,
                      dense: true,
                    ),
                  ],
                ),
                if (alertsAction != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        l10n.prinViewAlertDetails,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
                      ),
                      Icon(Icons.chevron_right_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (alertRows.isNotEmpty) ...[const SizedBox(height: AppSpacing.xs), HnGroupedCard(children: alertRows)],
        ],
      ],
    );
  }

  static String _assetForApprovalKey(String key) {
    final k = key.toLowerCase();
    if (k.contains('payroll')) return HoaNangKitAssets.modulePayroll;
    if (k.contains('expense') || k.contains('refund') || k.contains('tuition') || k.contains('finance')) {
      return HoaNangKitAssets.moduleFees;
    }
    if (k.contains('leave')) return HoaNangKitAssets.moduleStaffLeave;
    if (k.contains('profile')) return HoaNangKitAssets.moduleProfileEdit;
    if (k.contains('feedback')) return HoaNangKitAssets.moduleFeedback;
    if (k.contains('menu') || k.contains('kitchen') || k.contains('meal') || k.contains('procurement')) {
      return HoaNangKitAssets.moduleMeal;
    }
    return HoaNangKitAssets.moduleAttendance;
  }

  List<Widget> _buildQueueRows(BuildContext context, List<ApprovalCounterItem> counters) {
    final l10n = context.l10n;
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    if (counters.isNotEmpty) {
      return [
        for (final item in counters)
          HnGroupedRow(
            title: item.label,
            subtitle: item.amount != null && !isVicePrincipal ? Formatters.money(item.amount) : null,
            icon: Icons.approval_rounded,
            imageAsset: _assetForApprovalKey(item.key),
            tintContainer: item.count > 0 ? wBg : iBg,
            tintForeground: item.count > 0 ? wFg : iFg,
            trailing: AppStatusChip(
              label: l10n.prinRecordsCount(item.count),
              tone: item.count > 0 ? StatusTone.warning : StatusTone.neutral,
              dense: true,
            ),
            showChevron: onOpenApprovals != null,
            onTap: onOpenApprovals,
          ),
      ];
    }
    if (workCounts == null) return const [];
    final items = <(String, int, IconData, String)>[
      if (!isVicePrincipal) ...[
        (l10n.prinQueuePayroll, workCounts!.payroll, Icons.payments_outlined, HoaNangKitAssets.modulePayroll),
        (
          l10n.prinQueueOperatingExpenses,
          workCounts!.operatingExpenses,
          Icons.receipt_long_outlined,
          HoaNangKitAssets.moduleFees,
        ),
        (l10n.prinQueueRefunds, workCounts!.refunds, Icons.currency_exchange_rounded, HoaNangKitAssets.moduleFees),
      ],
      (l10n.prinQueueStaffLeaves, workCounts!.leave, Icons.event_busy_outlined, HoaNangKitAssets.moduleStaffLeave),
      (
        l10n.prinQueueProfileChanges,
        workCounts!.profileChanges,
        Icons.manage_accounts_outlined,
        HoaNangKitAssets.moduleProfileEdit,
      ),
      (l10n.prinQueueParentFeedback, workCounts!.parentFeedback, Icons.forum_outlined, HoaNangKitAssets.moduleFeedback),
    ];
    return [
      for (final (label, count, icon, asset) in items)
        HnGroupedRow(
          title: label,
          icon: icon,
          imageAsset: asset,
          tintContainer: count > 0 ? wBg : iBg,
          tintForeground: count > 0 ? wFg : iFg,
          trailing: AppStatusChip(
            label: '$count',
            tone: count > 0 ? StatusTone.warning : StatusTone.neutral,
            dense: true,
          ),
          showChevron: onOpenApprovals != null,
          onTap: onOpenApprovals,
        ),
    ];
  }

  List<Widget> _buildAlertRows(BuildContext context) {
    if (alerts == null || alerts!.overdueItems.isEmpty) return const [];
    final l10n = context.l10n;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final onTap = onOpenAlertsSheet ?? onOpenOperations;
    return [
      for (final item in alerts!.overdueItems.take(6))
        if (!isVicePrincipal || (item.type != 'payroll' && item.type != 'refund' && item.type != 'expense'))
          HnGroupedRow(
            title: PrincipalApprovalLabels.overdueHeadline(item),
            icon: Icons.schedule_rounded,
            imageAsset: HoaNangKitAssets.moduleAllergyAlert,
            tintContainer: dBg,
            tintForeground: dFg,
            trailing: AppStatusChip(
              label: l10n.prinOverdueDaysShort(item.daysOverdue),
              tone: StatusTone.danger,
              dense: true,
            ),
            showChevron: onTap != null,
            onTap: onTap,
          ),
    ];
  }
}
