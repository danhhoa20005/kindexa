import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/parent_attendance_bloc.dart';
import '../widgets/attendance_calendar.dart';

/// `/parent/attendance` (P03) — lịch điểm danh tháng của con đang chọn (chỉ đọc):
/// tiêu đề quản lý, dải chỉ số **Lucian #098**, thanh đo tỷ lệ chuyên cần **Lucian #472**, lịch và danh sách nhóm.
class ParentAttendancePage extends StatelessWidget {
  const ParentAttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final childId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<ParentAttendanceBloc>();
        if (childId != null) bloc.add(ParentAttendanceStarted(childId));
        return bloc;
      },
      child: const ParentAttendanceView(),
    );
  }
}

class ParentAttendanceView extends StatelessWidget {
  const ParentAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return BlocListener<ChildSelectorBloc, ChildSelectorState>(
      listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId == null,
      listener: (context, _) => context.read<ParentAttendanceBloc>().add(const ParentAttendanceCleared()),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.attendanceParentTitle)),
        body: ChildScope(
          onChanged: (child) => context.read<ParentAttendanceBloc>().add(ParentAttendanceStarted(child.id)),
          builder: (context, selectedChild) => BlocConsumer<ParentAttendanceBloc, ParentAttendanceState>(
            listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
            listener: (context, s) =>
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
            builder: (context, state) {
              if (state.studentId == null) {
                return AppEmptyState(title: l10n.attendanceNoChild, icon: Icons.child_care_outlined);
              }
              final bloc = context.read<ParentAttendanceBloc>();
              final now = SchoolTime.now();
              final month = state.month ?? DateTime(now.year, now.month);
              final synced = state.studentId == selectedChild.id;
              return Column(
                children: [
                  AppResponsiveFrame(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                      child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                        buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
                        builder: (ctx, childState) {
                          final child = childState.selected;
                          if (child == null) return const SizedBox.shrink();
                          return HnContextSelectorCard(
                            leading: AppAvatar(name: child.fullName, size: 38),
                            title: child.fullName,
                            subtitle: child.className.isNotEmpty ? child.className : null,
                            semanticLabel: childState.hasMultiple ? l10n.studentsSwitchChild : child.fullName,
                            onTap: childState.hasMultiple ? () => showChildPicker(ctx) : null,
                          );
                        },
                      ),
                    ),
                  ),
                  AppResponsiveFrame(child: _MonthBar(month: month)),
                  Expanded(
                    child: AsyncContent(
                      status: !synced
                          ? LoadStatus.loading
                          : (state.status == LoadStatus.empty ? LoadStatus.success : state.status),
                      failure: synced ? state.failure : null,
                      lastUpdated: synced ? state.lastUpdated : null,
                      onRetry: () => bloc.add(
                        synced ? const ParentAttendanceRefreshed() : ParentAttendanceStarted(selectedChild.id),
                      ),
                      onRefresh: () async {
                        bloc.add(const ParentAttendanceRefreshed());
                        await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                      },
                      builder: (_) => AppResponsiveFrame(
                        child: _Body(state: state, month: month),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final now = SchoolTime.now();
    final canNext = DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month + 1));
    final bloc = context.read<ParentAttendanceBloc>();
    return Row(
      children: [
        IconButton(
          tooltip: l10n.attendancePrevMonth,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => bloc.add(ParentAttendanceMonthChanged(DateTime(month.year, month.month - 1))),
        ),
        Expanded(
          child: Text(
            toBeginningOfSentenceCase(DateFormat.yMMMM(locale).format(month)),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          tooltip: l10n.attendanceNextMonth,
          icon: const Icon(Icons.chevron_right),
          onPressed: canNext
              ? () => bloc.add(ParentAttendanceMonthChanged(DateTime(month.year, month.month + 1)))
              : null,
        ),
      ],
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({required this.state, required this.month});

  final ParentAttendanceState state;
  final DateTime month;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  String? _selectedDateKey;

  Future<void> _onDayTap(DateTime day) async {
    final key = SchoolTime.dateKey(day);
    final todayKey = SchoolTime.todayKey();
    final canOpenCare = key.compareTo(todayKey) <= 0 && readTenantModuleEnabled(context, TenantModules.dailyCare);
    setState(() => _selectedDateKey = key);
    await showAttendanceDayDetailSheet(
      context,
      day: day,
      record: widget.state.byDateKey[key],
      todayKey: todayKey,
      onOpenSameDayCare: canOpenCare
          ? () {
              if (GoRouter.maybeOf(context) != null) {
                context.go('${AppPaths.parentCare}?date=$key');
              }
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final locale = Localizations.localeOf(context).languageCode;
    final state = widget.state;
    final month = widget.month;
    final tally = state.tally;
    final total = tally.present + tally.late + tally.absent + tally.absentPermission;
    final attended = tally.present + tally.late;
    final absentAll = tally.absent + tally.absentPermission;
    final rate = total == 0 ? 0 : ((attended / total) * 100).round();

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
      children: [
        HnPageHeading(
          title: l10n.attendanceSummaryTitle,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        LastUpdatedLabel(time: state.lastUpdated),
        const SizedBox(height: AppSpacing.xs),
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.statusPresent, value: '$attended', accentColor: sem.success),
            HnStatItem(
              label: l10n.statusAbsent,
              value: '$absentAll',
              accentColor: absentAll > 0 ? sem.danger : sem.neutral,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LucianSegmentedMeter(
          title: l10n.attendanceMonthlyRateTitle,
          summaryText: total == 0 ? l10n.commonEmptyTitle : l10n.attendanceRateSummary(rate, attended, total),
          segments: [
            LucianMeterSegment(
              label: l10n.statusPresent,
              value: attended.toDouble(),
              valueText: l10n.attendanceDaysCount(attended),
              color: sem.success,
            ),
            if (absentAll > 0)
              LucianMeterSegment(
                label: l10n.statusAbsent,
                value: absentAll.toDouble(),
                valueText: l10n.attendanceDaysCount(absentAll),
                color: sem.danger,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppSectionHeader(title: l10n.attendanceCalendarTitle, topPadding: 0),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AttendanceCalendar(
                month: month,
                byDateKey: state.byDateKey,
                todayKey: SchoolTime.todayKey(),
                selectedDateKey: _selectedDateKey,
                onDayTap: _onDayTap,
              ),
              const SizedBox(height: AppSpacing.sm),
              const AttendanceLegend(),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppSectionHeader(title: l10n.attendanceDetailsTitle, topPadding: 0),
        if (state.records.isEmpty)
          AppEmptyState(title: l10n.attendanceEmptyMonth, icon: Icons.event_note_outlined)
        else
          HnGroupedCard(
            children: [for (final record in state.records) _AttendanceHistoryRow(record: record, locale: locale)],
          ),
      ],
    );
  }
}

class _AttendanceHistoryRow extends StatelessWidget {
  const _AttendanceHistoryRow({required this.record, required this.locale});

  final AttendanceRecord record;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final date = SchoolTime.parseDateKey(record.dateKey);
    final pres = StatusPresentation.attendance(context, record.rawStatus);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(
                date == null ? record.dateKey : Formatters.weekdayDate(date, locale),
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              pres.chip(dense: true),
            ],
          ),
          if (record.checkInTime != null)
            InfoRow(
              icon: Icons.login_rounded,
              label: l10n.attendanceCheckIn,
              value: Formatters.time(record.checkInTime),
            ),
          if (record.checkOutTime != null)
            InfoRow(
              icon: Icons.logout_rounded,
              label: l10n.attendanceCheckOut,
              value: Formatters.time(record.checkOutTime),
            ),
          if (record.pickerName.isNotEmpty)
            InfoRow(icon: Icons.person_pin_outlined, label: l10n.attendancePicker, value: record.pickerName),
          if (record.note.isNotEmpty)
            InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: record.note),
          if (record.recordedByName.isNotEmpty)
            InfoRow(icon: Icons.badge_outlined, label: l10n.attendanceRecordedBy, value: record.recordedByName),
        ],
      ),
    );
  }
}
