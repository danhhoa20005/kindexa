import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_timetable_bloc.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem lịch làm việc 7 ngày (`GET /hr/staffing/timetable`, `HR10` — CHỈ XEM).
Future<void> showHrTimetableSheet(BuildContext context, {DateTime? initialDate, HrTimetableBloc? bloc}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider<HrTimetableBloc>.value(value: bloc, child: const _HrTimetableSheet())
        : BlocProvider<HrTimetableBloc>(
            create: (_) => sl<HrTimetableBloc>()..add(HrTimetableStarted(startDate: initialDate)),
            child: const _HrTimetableSheet(),
          ),
  );
}

class _HrTimetableSheet extends StatelessWidget {
  const _HrTimetableSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<HrTimetableBloc>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: BlocBuilder<HrTimetableBloc, HrTimetableState>(
        builder: (context, state) {
          final report = state.report;
          final endDate = state.startDate.add(Duration(days: state.days - 1));
          final selectedDay = state.selectedDay;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCardHeader(
                title: Text(
                  l10n.hrOpsTimetableTitle(state.days),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${Formatters.date(state.startDate)} → ${Formatters.date(endDate)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: report != null
                    ? AppStatusChip(
                        label: report.totalShortages > 0
                            ? l10n.hrOpsTimetableShortagesChip(report.totalShortages)
                            : l10n.hrOpsTimetableFullChip,
                        tone: report.totalShortages > 0 ? StatusTone.warning : StatusTone.success,
                        dense: true,
                      )
                    : null,
              ),
              const SizedBox(height: AppSpacing.xs),
              LucianInlineAlert(
                tone: LucianAlertTone.info,
                icon: Icons.calendar_month_outlined,
                title: l10n.hrOpsTimetableReadOnlyTitle,
                message: l10n.hrOpsTimetableReadOnlyMsg,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.hrOpsTimetablePrev7d,
                      onPressed: () => bloc.add(HrTimetableRangeShifted(-state.days)),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Text(
                        '${Formatters.date(state.startDate)} – ${Formatters.date(endDate)}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.hrOpsTimetableNext7d,
                      onPressed: () => bloc.add(HrTimetableRangeShifted(state.days)),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.status == LoadStatus.loading && report == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: AppSkeleton(itemCount: 3, showAvatar: false),
                )
              else if (state.status == LoadStatus.failure && report == null)
                AppErrorState(
                  failure: state.failure ?? const UnknownFailure(),
                  onRetry: () => bloc.add(const HrTimetableRefreshed()),
                )
              else if (report == null || report.days.isEmpty)
                AppEmptyState(
                  icon: Icons.event_available_outlined,
                  title: l10n.hrOpsTimetableEmptyTitle,
                  message: l10n.hrOpsTimetableEmptyMsg,
                )
              else ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final day in report.days) ...[
                        _DayPill(
                          day: day,
                          selected: day.date == selectedDay?.date,
                          onTap: () => bloc.add(HrTimetableDaySelected(day.date)),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (selectedDay != null) _TimetableDayDetails(day: selectedDay),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({required this.day, required this.selected, required this.onTap});

  final HrTimetableDay day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final shortDate = day.date.length >= 10 ? '${day.date.substring(8, 10)}/${day.date.substring(5, 7)}' : day.date;
    final bg = selected ? theme.colorScheme.primaryContainer : theme.colorScheme.surface;
    final border = selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: '${HrStatusDisplay.weekdayShortLabel(day.weekday)} $shortDate',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.input,
        child: Container(
          constraints: const BoxConstraints(minWidth: 64, minHeight: AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.input,
            border: Border.all(color: border, width: selected ? 2 : 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                HrStatusDisplay.weekdayShortLabel(day.weekday),
                style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(shortDate, style: theme.textTheme.bodySmall),
              if (day.hasShortage) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.hrOpsTriageShortageChip(day.shortages),
                  style: theme.textTheme.labelSmall?.copyWith(color: sem.danger, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TimetableDayDetails extends StatelessWidget {
  const _TimetableDayDetails({required this.day});

  final HrTimetableDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sortedClasses = [...day.classrooms]..sort((a, b) => (b.hasShortage ? 1 : 0).compareTo(a.hasShortage ? 1 : 0));
    final sortedDuties = [...day.duties]..sort((a, b) => (b.uncovered ? 1 : 0).compareTo(a.uncovered ? 1 : 0));

    if (sortedClasses.isEmpty && sortedDuties.isEmpty) {
      return AppEmptyState(icon: Icons.event_note_outlined, title: l10n.hrOpsTimetableDayEmpty);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sortedClasses.isNotEmpty) ...[
          AppSectionHeader(title: l10n.hrOpsTimetableClassesHeader(sortedClasses.length), topPadding: AppSpacing.xxs),
          for (final cls in sortedClasses) ...[_TimetableClassRow(cls: cls), const SizedBox(height: AppSpacing.xs)],
        ],
        if (sortedDuties.isNotEmpty) ...[
          AppSectionHeader(title: l10n.hrOpsTimetableDutiesHeader(sortedDuties.length), topPadding: AppSpacing.xs),
          for (final duty in sortedDuties) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppCardHeader(
                title: Text(
                  '${duty.name} (${duty.startTime}–${duty.endTime})',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${duty.employeeName} · ${HrHierarchyGuard.roleLabel(duty.role)}'
                  '${duty.replacementName != null ? ' · ${l10n.hrOpsReplacedByShort(duty.replacementName!)}' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(
                  label: duty.uncovered ? l10n.hrOpsUncovered : l10n.hrOpsTimetableShiftCovered,
                  tone: duty.uncovered ? StatusTone.danger : StatusTone.success,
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

class _TimetableClassRow extends StatelessWidget {
  const _TimetableClassRow({required this.cls});

  final ClassroomStaffingItem cls;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (label, tone) = switch (cls.quotaStatus) {
      'shortage' => (l10n.hrOpsMissingTeachersChip(cls.missingTeachers), StatusTone.danger),
      'off' => (l10n.hrOpsTimetableClassOff, StatusTone.neutral),
      'surplus' => (l10n.hrOpsQuotaSurplus, StatusTone.info),
      _ => (l10n.hrOpsTimetableClassOk, StatusTone.success),
    };
    final staffText = cls.assigned.map((a) => a.absent ? l10n.hrOpsAbsentSuffix(a.name) : a.name).join(', ');
    final replText = cls.replacements.map((r) => r.name).join(', ');

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(cls.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            subtitle: Text(
              l10n.hrOpsPresentTeachersRatio(cls.presentTeachers, cls.requiredTeachers),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: label, tone: tone, dense: true),
          ),
          HrInfoLine(label: l10n.hrOpsTeachersLabel, value: staffText.isEmpty ? l10n.hrOpsUnassigned : staffText),
          if (replText.isNotEmpty) HrInfoLine(label: l10n.hrOpsSubKindClassroom, value: replText),
        ],
      ),
    );
  }
}
