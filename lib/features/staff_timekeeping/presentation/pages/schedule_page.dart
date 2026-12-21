import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_staffing_bloc.dart';
import '../widgets/schedule_shift_detail_sheet.dart';

/// Màn hình lịch phân công cá nhân theo tuần (`/<role>/schedule` — STT 80, 81).
class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyStaffingBloc>()..add(MyStaffingLoaded(SchoolTime.now())),
      child: const ScheduleView(),
    );
  }
}

/// Nội dung lịch phân công (tách riêng cho widget test).
class ScheduleView extends StatelessWidget {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<MyStaffingBloc, MyStaffingState>(
      listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingScheduleTitle)),
        body: SafeArea(
          child: BlocBuilder<MyStaffingBloc, MyStaffingState>(
            builder: (context, state) {
              final showEmptyWithNotices =
                  state.status == LoadStatus.empty && (state.notices.isNotEmpty || state.noticesFailure != null);
              final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
              return Column(
                children: [
                  AppResponsiveFrame(
                    child: _ScheduleWeekHeader(
                      selectedDate: state.selectedDate,
                      onDateSelected: (d) => context.read<MyStaffingBloc>().add(MyStaffingLoaded(d)),
                    ),
                  ),
                  Expanded(
                    child: showEmptyWithNotices
                        ? RefreshIndicator(
                            onRefresh: () async {
                              final bloc = context.read<MyStaffingBloc>()..add(const MyStaffingRefreshed());
                              await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                            },
                            child: AppResponsiveFrame(
                              child: ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.md),
                                children: [
                                  AppEmptyState(
                                    title: l10n.timekeepingScheduleEmpty,
                                    icon: Icons.calendar_month_outlined,
                                  ),
                                  _SchoolNoticesSection(
                                    notices: state.notices,
                                    failure: state.noticesFailure,
                                    onRetry: () => context.read<MyStaffingBloc>().add(const MyStaffingRefreshed()),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : AsyncContent(
                            status: state.status,
                            failure: state.failure,
                            lastUpdated: state.lastUpdated,
                            emptyTitle: l10n.timekeepingScheduleEmpty,
                            emptyIcon: Icons.calendar_month_outlined,
                            onRetry: () => context.read<MyStaffingBloc>().add(MyStaffingLoaded(state.selectedDate)),
                            onRefresh: () async {
                              final bloc = context.read<MyStaffingBloc>()..add(const MyStaffingRefreshed());
                              await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                            },
                            builder: (context) => AppResponsiveFrame(
                              child: _ScheduleBody(
                                selectedDate: state.selectedDate,
                                data: state.data!,
                                notices: state.notices,
                                noticesFailure: state.noticesFailure,
                                onRetryNotices: () => context.read<MyStaffingBloc>().add(const MyStaffingRefreshed()),
                                lastUpdated: state.lastUpdated,
                              ),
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

class _ScheduleWeekHeader extends StatelessWidget {
  const _ScheduleWeekHeader({required this.selectedDate, required this.onDateSelected});

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final normalized = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
    final monday = DateTime(normalized.year, normalized.month, normalized.day - (normalized.weekday - DateTime.monday));
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final selectedKey = SchoolTime.dateKey(normalized);
    final shortDayFmt = DateFormat('EEE', locale);

    final isCompactHeader = MediaQuery.sizeOf(context).width < 520 || MediaQuery.textScalerOf(context).scale(1) >= 1.3;
    final prevBtn = TextButton.icon(
      style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
      onPressed: () => onDateSelected(DateTime(normalized.year, normalized.month, normalized.day - 7)),
      icon: const Icon(Icons.chevron_left_rounded, size: AppSizes.iconSm),
      label: Text(l10n.rdTkScheduleWeekPrev),
    );
    final rangeBtn = TextButton(
      style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
      onPressed: () async {
        final picked = await pickAppDate(context, initial: normalized);
        if (picked != null) onDateSelected(picked);
      },
      child: Text(
        '${Formatters.date(monday, locale)} – ${Formatters.date(sunday, locale)}',
        textAlign: TextAlign.center,
      ),
    );
    final nextBtn = TextButton.icon(
      style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
      onPressed: () => onDateSelected(DateTime(normalized.year, normalized.month, normalized.day + 7)),
      icon: const Icon(Icons.chevron_right_rounded, size: AppSizes.iconSm),
      label: Text(l10n.rdTkScheduleWeekNext),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xxs, AppSpacing.sm, AppSpacing.xs),
      child: Column(
        children: [
          if (isCompactHeader) ...[
            rangeBtn,
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [prevBtn, nextBtn],
            ),
          ] else
            Row(
              children: [
                prevBtn,
                Expanded(child: rangeBtn),
                nextBtn,
              ],
            ),
          Builder(
            builder: (context) {
              final dayChips = <Widget>[
                for (var offset = 0; offset < 7; offset++)
                  Builder(
                    builder: (context) {
                      final day = DateTime(monday.year, monday.month, monday.day + offset);
                      final dayKey = SchoolTime.dateKey(day);
                      final dayLabel = '${shortDayFmt.format(day)} ${day.day}';
                      return AppFilterChip(
                        compact: true,
                        label: dayLabel,
                        selected: dayKey == selectedKey,
                        onSelected: (_) => onDateSelected(day),
                      );
                    },
                  ),
              ];
              final useCompactHorizontal =
                  MediaQuery.sizeOf(context).height < 580 || MediaQuery.textScalerOf(context).scale(1) >= 1.6;
              if (useCompactHorizontal) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < dayChips.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.xs),
                        dayChips[i],
                      ],
                    ],
                  ),
                );
              }
              return Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xxs, children: dayChips);
            },
          ),
        ],
      ),
    );
  }
}

class _ScheduleBody extends StatelessWidget {
  const _ScheduleBody({
    required this.selectedDate,
    required this.data,
    required this.notices,
    required this.noticesFailure,
    required this.onRetryNotices,
    required this.lastUpdated,
  });

  final DateTime selectedDate;
  final MyStaffingData data;
  final List<InternalNotice> notices;
  final Failure? noticesFailure;
  final VoidCallback onRetryNotices;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final weekdayCode = selectedDate.weekday % 7;
    final activeShifts = data.shifts
        .where((shift) => shift.weekdays.isEmpty || shift.weekdays.contains(weekdayCode))
        .toList(growable: false);
    final hasAnyAssignment =
        data.classrooms.isNotEmpty || activeShifts.isNotEmpty || data.replacements.isNotEmpty || data.duties.isNotEmpty;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (lastUpdated != null) LastUpdatedLabel(time: lastUpdated),
        if (!hasAnyAssignment) AppEmptyState(title: l10n.timekeepingScheduleEmpty, icon: Icons.calendar_month_outlined),
        if (data.classrooms.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingClassroomsSection),
          for (final item in data.classrooms)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _ClassroomCard(
                item: item,
                onTap: () => showScheduleShiftDetailSheet(context, date: selectedDate, classroom: item),
              ),
            ),
        ],
        if (activeShifts.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingShiftsSection),
          for (final shift in activeShifts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () => showScheduleShiftDetailSheet(context, date: selectedDate, shift: shift),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, color: theme.colorScheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(shift.name, style: theme.textTheme.titleSmall),
                              Text('${shift.startTime} – ${shift.endTime}', style: theme.textTheme.bodyMedium),
                              if (shift.validFrom.isNotEmpty && shift.validUntil.isNotEmpty)
                                Text(
                                  '${Formatters.dateKeyDisplay(shift.validFrom)} → ${Formatters.dateKeyDisplay(shift.validUntil)}',
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppStatusChip(label: l10n.rdTkScheduleMainBadge, tone: StatusTone.primary, dense: true),
                  ],
                ),
              ),
            ),
        ],
        if (data.replacements.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingReplacementsSection),
          for (final rep in data.replacements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () => showScheduleShiftDetailSheet(context, date: selectedDate, replacement: rep),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          rep.targetName.isEmpty ? Formatters.dateKeyDisplay(rep.date) : rep.targetName,
                          style: theme.textTheme.titleSmall,
                        ),
                        AppStatusChip(
                          label: l10n.rdTkScheduleSubBadge,
                          tone: StatusTone.info,
                          icon: Icons.swap_horiz_rounded,
                          dense: true,
                        ),
                      ],
                    ),
                    if (rep.absentEmployeeName.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.timekeepingReplacingLabel(rep.absentEmployeeName),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                    if (rep.note.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(rep.note, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
        ],
        if (data.duties.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingDutiesSection),
          for (final duty in data.duties)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () => showScheduleShiftDetailSheet(context, date: selectedDate, duty: duty),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${duty.name} (${duty.startTime}–${duty.endTime})', style: theme.textTheme.titleSmall),
                    if (duty.replacementName.isNotEmpty) ...[
                      Text(
                        duty.replacementName,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      if (duty.employeeName.isNotEmpty)
                        Text(l10n.timekeepingReplacingLabel(duty.employeeName), style: theme.textTheme.bodySmall),
                    ] else if (duty.employeeName.isNotEmpty)
                      Text(
                        duty.employeeName,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ),
        ],
        _SchoolNoticesSection(notices: notices, failure: noticesFailure, onRetry: onRetryNotices),
      ],
    );
  }
}

class _ClassroomCard extends StatelessWidget {
  const _ClassroomCard({required this.item, required this.onTap});

  final StaffingClassroom item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 520 || MediaQuery.textScalerOf(context).scale(1) >= 1.3;
    final (quotaLabel, quotaTone) = switch (item.quotaStatus) {
      'shortage' => (l10n.timekeepingQuotaShortage, StatusTone.warning),
      'surplus' => (l10n.timekeepingQuotaSurplus, StatusTone.info),
      'off' => (l10n.timekeepingDayOffBadge, StatusTone.neutral),
      _ => (l10n.timekeepingQuotaSufficient, StatusTone.success),
    };
    final roleChip = AppStatusChip(
      label: item.isCovering ? l10n.rdTkScheduleSubBadge : l10n.rdTkScheduleMainBadge,
      tone: item.isCovering ? StatusTone.info : StatusTone.primary,
      icon: item.isCovering ? Icons.swap_horiz_rounded : Icons.school_outlined,
      dense: true,
    );
    final quotaChip = AppStatusChip(label: quotaLabel, tone: quotaTone, dense: true);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isCompact) ...[
            Text(item.name, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xxs, children: [roleChip, quotaChip]),
          ] else
            Row(
              children: [
                Expanded(child: Text(item.name, style: theme.textTheme.titleSmall)),
                roleChip,
                const SizedBox(width: AppSpacing.xs),
                quotaChip,
              ],
            ),
          if (item.assignedNames.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.assignedNames.join(', '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _SchoolNoticesSection extends StatelessWidget {
  const _SchoolNoticesSection({required this.notices, this.failure, this.onRetry});

  final List<InternalNotice> notices;
  final Failure? failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.rdTkScheduleSchoolNotices),
        if (failure != null && notices.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppNoticeBanner(
              message: failureMessage(l10n, failure!),
              tone: StatusTone.warning,
              actionLabel: onRetry != null ? l10n.commonRetry : null,
              onAction: onRetry,
            ),
          ),
        if (notices.isEmpty && failure != null)
          AppErrorState(failure: failure!, compact: true, onRetry: onRetry)
        else if (notices.isEmpty)
          AppCard(
            child: Text(
              l10n.timekeepingNoticesEmpty,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final notice in notices.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(notice.title, style: theme.textTheme.titleSmall)),
                        if (notice.priority == 'urgent')
                          AppStatusChip(
                            label: l10n.timekeepingNoticePriorityUrgent,
                            tone: StatusTone.danger,
                            dense: true,
                          )
                        else if (notice.priority == 'high')
                          AppStatusChip(
                            label: l10n.timekeepingNoticePriorityHigh,
                            tone: StatusTone.warning,
                            dense: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(notice.message, style: theme.textTheme.bodySmall),
                    if (notice.eventAt != null || notice.location.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        [
                          if (notice.eventAt != null) Formatters.dateTime(notice.eventAt, locale),
                          if (notice.location.isNotEmpty) notice.location,
                        ].join(' · '),
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
