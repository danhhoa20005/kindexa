import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_attendance_detail_sheet.dart';
import 'hr_audit_detail_sheet.dart';
import 'hr_leave_correction_sheets.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 3 (`HR04`/`HR05`/`HR08`) — Chấm công toàn trường kèm bộ lọc trạng thái,
/// bản công chi tiết chỉ xem, hàng đợi đơn điều chỉnh (CHỈ XEM) & quét trực tiếp.
class HrDailyAttendanceTab extends StatefulWidget {
  const HrDailyAttendanceTab({super.key, required this.state});

  final HrAttendanceState state;

  @override
  State<HrDailyAttendanceTab> createState() => _HrDailyAttendanceTabState();
}

class _HrDailyAttendanceTabState extends State<HrDailyAttendanceTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _statusFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _statusFilter = 'all';
    });
  }

  bool _matchesStatus(DailyTimekeepingRow r) => switch (_statusFilter) {
    'complete' => r.isComplete,
    'missing' => r.missing,
    'late' => r.isLate,
    'no_punch' => r.hasNoPunch,
    _ => true,
  };

  DailyTimekeepingRow? _matchRowForCorrection(PendingCorrectionItem c, List<DailyTimekeepingRow> allRows) {
    final lowerName = c.employeeName.trim().toLowerCase();
    for (final row in allRows) {
      if (row.employeeName.trim().toLowerCase() == lowerName) return row;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final report = state.dailyReport;
    final dateKey = (report?.date ?? '').isNotEmpty ? report!.date : SchoolTime.dateKey(state.date);
    final allRows = report?.rows ?? const <DailyTimekeepingRow>[];
    final q = _query.trim().toLowerCase();
    final hasQuery = q.isNotEmpty;
    final hasActiveFilter = hasQuery || _statusFilter != 'all';

    final rows = allRows
        .where(_matchesStatus)
        .where(
          (r) =>
              !hasQuery ||
              r.employeeName.toLowerCase().contains(q) ||
              r.employeeCode.toLowerCase().contains(q) ||
              (r.shiftName?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);

    final corrections = hasQuery
        ? state.pendingCorrections
              .where(
                (c) =>
                    c.employeeName.toLowerCase().contains(q) ||
                    c.reason.toLowerCase().contains(q) ||
                    HrStatusDisplay.adjustmentTypeLabel(c.adjustmentType).toLowerCase().contains(q),
              )
              .toList(growable: false)
        : state.pendingCorrections;

    final liveEvents = hasQuery
        ? state.liveEvents
              .where(
                (ev) =>
                    ev.title.toLowerCase().contains(q) ||
                    ev.fullName.toLowerCase().contains(q) ||
                    ev.message.toLowerCase().contains(q) ||
                    ev.deviceName.toLowerCase().contains(q),
              )
              .toList(growable: false)
        : state.liveEvents;

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final missingCount = report?.missingCount ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.hrOpsAttStatRecords,
              value: '${allRows.length}',
              accentColor: theme.colorScheme.primary,
            ),
            HnStatItem(
              label: l10n.hrOpsAttStatCheckedIn,
              value: '${report?.checkedInCount ?? 0}',
              accentColor: sem.success,
            ),
            HnStatItem(
              label: l10n.hrOpsMissingPunch,
              value: '$missingCount',
              accentColor: missingCount > 0 ? sem.warning : sem.success,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.hrOpsAttSearchHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            for (final opt in [
              ('all', l10n.hrOpsAll),
              ('complete', l10n.hrOpsCompletePunch),
              ('missing', l10n.hrOpsMissingPunch),
              ('late', l10n.hrOpsLateLabel),
              ('no_punch', l10n.hrOpsNoPunch),
            ])
              AppFilterChip(
                label: opt.$2,
                selected: _statusFilter == opt.$1,
                onSelected: (_) => setState(() => _statusFilter = opt.$1),
              ),
          ],
        ),
        if (hasQuery && rows.isEmpty && corrections.isEmpty && liveEvents.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AppFilterEmptyState(
            title: l10n.hrOpsAttFilterEmptyTitle,
            message: l10n.hrOpsAttFilterEmptyMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: _clearFilters,
          ),
        ] else ...[
          AppSectionHeader(title: l10n.hrOpsAttSectionDaily, topPadding: AppSpacing.md),
          if (rows.isEmpty && hasActiveFilter)
            AppFilterEmptyState(
              title: l10n.hrOpsAttStatusEmptyTitle,
              message: l10n.hrOpsAttStatusEmptyMsg,
              clearLabel: l10n.commonClearFilter,
              onClearFilter: _clearFilters,
            )
          else if (rows.isEmpty)
            AppEmptyState(
              title: l10n.hrOpsAttDayEmptyTitle,
              message: l10n.hrOpsAttDayEmptyMsg,
              icon: Icons.access_time_rounded,
            )
          else
            for (final row in rows) ...[
              _DailyRowCard(
                row: row,
                onTap: () => showHrTimekeepingDetailSheet(context, row: row, dateKey: dateKey),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          AppSectionHeader(title: l10n.hrOpsAttSectionCorrections(corrections.length), topPadding: AppSpacing.md),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            title: l10n.hrOpsAttMonitorTitle,
            message: l10n.hrOpsAttMonitorMsg,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.hrOpsAttApprovalHistoryBtn,
            icon: Icons.fact_check_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: () => showHrApprovalHistorySheet(context, initialCategory: 'timekeeping'),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (corrections.isEmpty)
            AppCard(child: Text(l10n.hrOpsAttNoCorrections))
          else
            for (final c in corrections) ...[
              AppCard(
                onTap: () =>
                    showHrCorrectionDetailSheet(context, item: c, matchedDailyRow: _matchRowForCorrection(c, allRows)),
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCardHeader(
                      title: Text(
                        c.employeeName,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        l10n.hrOpsAttCorrectionSubtitle(
                          Formatters.date(c.workDate),
                          HrStatusDisplay.adjustmentTypeLabel(c.adjustmentType),
                          c.requestedTime,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      trailing: AppStatusChip(
                        label: l10n.hrOpsPendingPrincipalShort,
                        tone: StatusTone.warning,
                        dense: true,
                      ),
                    ),
                    if (c.reason.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(l10n.hrOpsReasonPrefix(c.reason), style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          AppSectionHeader(title: l10n.hrOpsAttSectionLive, topPadding: AppSpacing.md),
          if (liveEvents.isEmpty)
            AppCard(child: Text(l10n.hrOpsAttNoLiveEvents))
          else
            for (final ev in liveEvents) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: AppCardHeader(
                  title: Text(ev.title.isNotEmpty ? ev.title : ev.fullName, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    '${ev.message}\n${ev.deviceName.isNotEmpty ? '${ev.deviceName} · ' : ''}${Formatters.dateTime(ev.occurredAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: ev.subjectType == 'STUDENT' ? l10n.hrOpsStudentLabel : l10n.hrOpsStaffLabel,
                    tone: ev.tone == 'warning' ? StatusTone.warning : StatusTone.info,
                    dense: true,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
      ],
    );
  }
}

class _DailyRowCard extends StatelessWidget {
  const _DailyRowCard({required this.row, required this.onTap});

  final DailyTimekeepingRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (chipLabel, chipTone) = row.hasNoPunch
        ? (l10n.hrOpsNoPunch, StatusTone.neutral)
        : row.missing
        ? (l10n.hrOpsMissingPunch, StatusTone.warning)
        : (row.finalized ? l10n.hrOpsFinalizedShort : l10n.hrOpsCompletePunch, StatusTone.success);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(row.employeeName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${row.employeeCode}${row.shiftName != null ? ' · ${row.shiftName} (${row.shiftStart}–${row.shiftEnd})' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: chipLabel, tone: chipTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${l10n.hrOpsCheckInOutLine(Formatters.time(row.checkInTime), Formatters.time(row.checkOutTime))}'
            '${(row.lateMinutes ?? 0) > 0 ? l10n.hrOpsAttLateShort(row.lateMinutes!) : ''}'
            '${(row.earlyLeaveMinutes ?? 0) > 0 ? l10n.hrOpsAttEarlyShort(row.earlyLeaveMinutes!) : ''}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
