import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../bloc/hr_directory_state.dart';
import '../bloc/hr_today_ops_state.dart';
import 'hr_payroll_detail_sheet.dart';
import 'hr_shift_replacement_sheets.dart';
import 'hr_shortage_sheet.dart';
import 'hr_timetable_sheet.dart';

/// Thẻ trung tâm điều hành "Cần xử lý hôm nay" (`HR01`) đặt ngay trên bộ chuyển danh bạ của màn Trang chủ HR.
///
/// NOTE: Tách bạch rõ **Đã chấm công / Nghỉ phép / Chưa có dữ liệu công** — tuyệt đối
/// không đánh đồng thiếu dữ liệu chấm công thành "Vắng mặt".
class HrTodayTriageCard extends StatelessWidget {
  const HrTodayTriageCard({super.key, required this.state, this.todayOpsState, this.onCreateReplacement});

  final HrDirectoryState state;
  final HrTodayOpsState? todayOpsState;
  final ValueChanged<ReplacementCreateDraft>? onCreateReplacement;

  @override
  Widget build(BuildContext context) {
    final canAttendance = isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.timekeeping]);
    final canStaffing = isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.classrooms]);
    final canHr = isTenantModuleEnabled(context, TenantModules.hr);
    if (!canAttendance && !canStaffing && !canHr) return const SizedBox.shrink();

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final snap = todayOpsState?.snapshot;
    final activeStaff = state.employees.where((e) => !e.isResigned).toList(growable: false);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(
              l10n.hrOpsTriageTitle,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            trailing: _buildHeaderChip(snap, l10n),
          ),
          if (todayOpsState?.status == LoadStatus.loading && snap == null) ...[
            const SizedBox(height: AppSpacing.xs),
            const LinearProgressIndicator(minHeight: 3),
          ],
          if (snap != null) ...[
            const SizedBox(height: AppSpacing.xs),
            _PresenceSummaryRow(
              snapshot: snap,
              activeEmployeeCount: state.activeCount,
              dirOnLeaveCount: state.onLeaveCount,
            ),
            if (snap.hasPartialFailures) ...[
              const SizedBox(height: AppSpacing.xs),
              AppNoticeBanner(
                tone: StatusTone.warning,
                icon: Icons.cloud_off_rounded,
                title: l10n.hrOpsTriagePartialTitle,
                message: l10n.hrOpsTriagePartialMsg(snap.partialFailureLabels.join(', ')),
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.xs),
          if (canStaffing)
            HnGroupedRow(
              title: l10n.hrOpsTriageClassStaffing,
              subtitle: _shortageSubtitle(snap, l10n),
              icon: Icons.school_rounded,
              imageAsset: HoaNangKitAssets.moduleSchool,
              tintContainer: (snap?.totalShortageAlerts ?? 0) > 0 ? dBg : sBg,
              tintForeground: (snap?.totalShortageAlerts ?? 0) > 0 ? dFg : sFg,
              trailing: snap != null && snap.staffingLoaded
                  ? AppStatusChip(
                      dense: true,
                      label: snap.totalShortageAlerts > 0
                          ? l10n.hrOpsTriageShortageChip(snap.totalShortageAlerts)
                          : l10n.hrOpsTriageSufficientChip,
                      tone: snap.totalShortageAlerts > 0 ? StatusTone.danger : StatusTone.success,
                    )
                  : null,
              showChevron: true,
              onTap: () {
                if (snap != null && snap.staffingLoaded) {
                  showHrShortageSheet(
                    context,
                    dateKey: snap.dateKey,
                    overview: snap.staffingOverview,
                    leaveOverview: snap.leaveOverview,
                    employees: activeStaff,
                    onCreateReplacement: onCreateReplacement,
                  );
                } else {
                  context.go(AppPaths.hrStaffing);
                }
              },
            ),
          if (canAttendance && canStaffing) const Divider(height: AppSpacing.sm),
          if (canAttendance)
            HnGroupedRow(
              title: l10n.hrOpsTriageAttendanceLeave,
              subtitle: _pendingSubtitle(snap, l10n),
              icon: Icons.access_time_filled_rounded,
              imageAsset: HoaNangKitAssets.moduleTimekeeping,
              tintContainer: iBg,
              tintForeground: iFg,
              trailing: snap != null && (snap.leaveLoaded || snap.correctionsLoaded)
                  ? AppStatusChip(
                      dense: true,
                      label: snap.totalPendingPrincipalCount > 0
                          ? l10n.hrOpsTriagePendingPrincipalCount(snap.totalPendingPrincipalCount)
                          : l10n.hrOpsPendingPrincipalShort,
                      tone: snap.totalPendingPrincipalCount > 0 ? StatusTone.warning : StatusTone.info,
                    )
                  : null,
              showChevron: true,
              onTap: () => context.go(AppPaths.hrAttendance),
            ),
          if (canHr && snap != null) ...[
            const Divider(height: AppSpacing.sm),
            HnGroupedRow(
              title: snap.timesheetLoaded
                  ? '${l10n.hrOpsTimesheetTab} ${snap.payrollMonth.displayLabel}'
                  : l10n.hrOpsTriagePayrollExceptionsTitle(snap.payrollMonth.displayLabel),
              subtitle: _payrollSubtitle(snap, l10n),
              icon: snap.timesheetLoaded ? Icons.calendar_view_month_rounded : Icons.payments_outlined,
              imageAsset: HoaNangKitAssets.modulePayroll,
              tintContainer: snap.payrollExceptionCount > 0 ? wBg : sBg,
              tintForeground: snap.payrollExceptionCount > 0 ? wFg : sFg,
              trailing: (snap.timesheetLoaded || snap.payrollLoaded)
                  ? AppStatusChip(
                      dense: true,
                      label: snap.payrollExceptionCount > 0
                          ? l10n.hrOpsTriageExceptionCount(snap.payrollExceptionCount)
                          : l10n.hrOpsTriageStable,
                      tone: snap.payrollExceptionCount > 0 ? StatusTone.warning : StatusTone.success,
                    )
                  : null,
              showChevron: true,
              onTap: () {
                final flagged = snap.payrollExceptionEntries;
                if (flagged.isNotEmpty) {
                  showHrPayrollExceptionDetailSheet(
                    context,
                    entry: flagged.first,
                    revealed: false,
                    flaggedEntries: flagged,
                  );
                } else {
                  context.go(AppPaths.hrPayroll);
                }
              },
            ),
            const Divider(height: AppSpacing.sm),
            HnGroupedRow(
              title: l10n.hrOpsTriageSchedule7Days,
              subtitle: _scheduleSubtitle(snap, l10n),
              icon: Icons.calendar_month_rounded,
              imageAsset: HoaNangKitAssets.moduleCalendar,
              tintContainer: iBg,
              tintForeground: iFg,
              showChevron: true,
              onTap: () => showHrTimetableSheet(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderChip(HrTodayOpsSnapshot? snap, AppLocalizations l10n) {
    if (snap != null && snap.totalShortageAlerts > 0) {
      return AppStatusChip(
        dense: true,
        label: l10n.hrOpsTriageHeaderShortages(snap.totalShortageAlerts),
        tone: StatusTone.danger,
      );
    }
    if (state.onLeaveCount > 0) {
      return AppStatusChip(
        dense: true,
        label: l10n.hrOpsTriageHeaderOnLeave(state.onLeaveCount),
        tone: StatusTone.warning,
      );
    }
    return AppStatusChip(dense: true, label: l10n.hrOpsTriageHeaderQuick, tone: StatusTone.info);
  }

  String _shortageSubtitle(HrTodayOpsSnapshot? snap, AppLocalizations l10n) {
    if (snap == null || !snap.staffingLoaded) {
      return l10n.hrOpsTriageShortageSubDefault;
    }
    if (snap.totalShortageAlerts > 0) {
      return l10n.hrOpsTriageShortageSubAlert(snap.missingTeacherTotal, snap.uncoveredShiftsCount);
    }
    return l10n.hrOpsTriageShortageSubOk(snap.staffingOverview?.totalClassrooms ?? 0);
  }

  String _pendingSubtitle(HrTodayOpsSnapshot? snap, AppLocalizations l10n) {
    if (snap == null || (!snap.leaveLoaded && !snap.correctionsLoaded)) {
      return l10n.hrOpsTriagePendingSubDefault;
    }
    return l10n.hrOpsTriagePendingSubCounts(snap.pendingLeaveCount, snap.pendingCorrectionsCount);
  }

  String _payrollSubtitle(HrTodayOpsSnapshot snap, AppLocalizations l10n) {
    if (snap.timesheetLoaded) {
      final ts = snap.monthlyTimesheetReport;
      if (ts == null || ts.totalEmployees == 0) return l10n.hrOpsTimesheetEmptyMsg;
      if (ts.totalAlerts > 0) return l10n.hrOpsTriagePayrollSubExceptions(ts.totalAlerts);
      return l10n.hrOpsTriagePayrollSubOk(ts.totalEmployees);
    }
    if (!snap.payrollLoaded) return l10n.hrOpsTriagePayrollSubNotLoaded;
    if (snap.payrollExceptionCount > 0) {
      return l10n.hrOpsTriagePayrollSubExceptions(snap.payrollExceptionCount);
    }
    final count = snap.payrollReport?.totalEmployees ?? 0;
    return count > 0 ? l10n.hrOpsTriagePayrollSubOk(count) : l10n.hrOpsTriagePayrollSubEmpty;
  }

  String _scheduleSubtitle(HrTodayOpsSnapshot snap, AppLocalizations l10n) {
    if (!snap.staffingLoaded || snap.staffingOverview == null) {
      return l10n.hrOpsTriageScheduleSubDefault;
    }
    final ov = snap.staffingOverview!;
    return l10n.hrOpsTriageScheduleSubLoaded(ov.totalClassrooms, ov.duties.length);
  }
}

class _PresenceSummaryRow extends StatelessWidget {
  const _PresenceSummaryRow({required this.snapshot, required this.activeEmployeeCount, required this.dirOnLeaveCount});

  final HrTodayOpsSnapshot snapshot;
  final int activeEmployeeCount;
  final int dirOnLeaveCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final onLeave = snapshot.leaveLoaded ? snapshot.approvedLeaveTodayCount : dirOnLeaveCount;
    final baseTotal = activeEmployeeCount > 0 ? activeEmployeeCount : snapshot.totalAttendanceRows;
    final noDataCount = snapshot.attendanceLoaded
        ? (baseTotal - snapshot.checkedInCount - onLeave).clamp(0, baseTotal)
        : 0;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _PresencePill(
              label: l10n.hrOpsPresenceCheckedIn,
              value: snapshot.attendanceLoaded ? '${snapshot.checkedInCount}' : '—',
              accent: sem.success,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _PresencePill(label: l10n.hrOpsLeaveTab, value: '$onLeave', accent: sem.warning),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _PresencePill(
              label: l10n.hrOpsPresenceNoData,
              value: snapshot.attendanceLoaded ? '$noDataCount' : l10n.hrOpsNotLoadedShort,
              accent: sem.info,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresencePill extends StatelessWidget {
  const _PresencePill({required this.label, required this.value, required this.accent});

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: AppRadius.input,
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppReadableText(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: accent),
            singleLineOnly: true,
          ),
          const SizedBox(height: AppSpacing.xxs),
          AppReadableText(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            preferSingleLine: true,
            minSingleLineScale: 0.88,
          ),
        ],
      ),
    );
  }
}
