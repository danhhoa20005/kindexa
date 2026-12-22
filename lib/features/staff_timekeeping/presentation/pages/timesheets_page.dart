import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_timesheets_bloc.dart';

/// Màn hình xác nhận/phản hồi bảng công tháng (`/teacher/timesheets`).
class TimesheetsPage extends StatelessWidget {
  const TimesheetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyTimesheetsBloc>()
        ..add(const MyTimesheetsLoaded())
        ..add(const MyTimesheetCalendarLoaded()),
      child: const TimesheetsView(),
    );
  }
}

/// Nội dung bảng công tháng (tách riêng cho widget test).
class TimesheetsView extends StatefulWidget {
  const TimesheetsView({super.key});

  @override
  State<TimesheetsView> createState() => _TimesheetsViewState();
}

class _TimesheetsViewState extends State<TimesheetsView> {
  final Map<String, String> _disputeDrafts = {};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<MyTimesheetsBloc, MyTimesheetsState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
        BlocListener<MyTimesheetsBloc, MyTimesheetsState>(
          listenWhen: (a, b) => a.respondStatus != b.respondStatus,
          listener: (context, state) {
            if (state.respondStatus == SubmitStatus.success) {
              _disputeDrafts.clear();
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.timekeepingTimesheetResponded)));
            } else if (state.respondStatus == SubmitStatus.failure && state.respondFailure != null) {
              if (state.hasUnknownWrite) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.respondFailure!))));
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingTimesheetsTitle)),
        body: SafeArea(
          child: BlocBuilder<MyTimesheetsBloc, MyTimesheetsState>(
            builder: (context, state) {
              final isUnknownWrite = state.hasUnknownWrite;
              final writeLocked = state.respondStatus == SubmitStatus.submitting || isUnknownWrite;
              final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
              final content = AsyncContent(
                status: state.status,
                failure: state.failure,
                lastUpdated: state.lastUpdated,
                emptyTitle: l10n.timekeepingTimesheetsEmpty,
                emptyIcon: Icons.fact_check_outlined,
                onRetry: () => context.read<MyTimesheetsBloc>().add(const MyTimesheetsLoaded()),
                onRefresh: () async {
                  final bloc = context.read<MyTimesheetsBloc>()
                    ..add(const MyTimesheetsRefreshed())
                    ..add(const MyTimesheetCalendarLoaded());
                  await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                },
                builder: (context) => AppResponsiveFrame(
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.md),
                    itemCount:
                        state.items.length +
                        (state.lastUpdated != null ? 1 : 0) +
                        (state.calendarSummary != null ? 1 : 0) +
                        (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      var cursor = index;
                      if (state.lastUpdated != null) {
                        if (cursor == 0) return LastUpdatedLabel(time: state.lastUpdated);
                        cursor -= 1;
                      }
                      if (state.calendarSummary != null) {
                        if (cursor == 0) return _LiveCalendarSummaryCard(summary: state.calendarSummary!);
                        cursor -= 1;
                      }
                      if (cursor >= state.items.length) {
                        return AppButton(
                          label: l10n.timekeepingLoadMore,
                          variant: AppButtonVariant.outlined,
                          loading: state.loadingMore,
                          onPressed: () => context.read<MyTimesheetsBloc>().add(const MyTimesheetsLoadMore()),
                        );
                      }
                      final sheet = state.items[cursor];
                      final busy = state.respondStatus == SubmitStatus.submitting && state.respondingId == sheet.id;
                      return _TimesheetCard(
                        sheet: sheet,
                        busy: busy,
                        locked: writeLocked,
                        initialDisputeDraft: _disputeDrafts[sheet.id],
                        onSaveDisputeDraft: (draft) => _disputeDrafts[sheet.id] = draft,
                      );
                    },
                  ),
                ),
              );
              if (!isUnknownWrite) return content;
              return Column(
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      child: AppResponsiveFrame(
                        child: AppUnknownWriteState(
                          title: l10n.acctUnknownWriteTitle,
                          message: l10n.acctUnknownWriteFallback,
                          reconcileLabel: l10n.attendanceReloadStatus,
                          onReconcile: () => context.read<MyTimesheetsBloc>().add(const MyTimesheetsRefreshed()),
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: content),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TimesheetCard extends StatelessWidget {
  const _TimesheetCard({
    required this.sheet,
    required this.busy,
    this.locked = false,
    this.initialDisputeDraft,
    this.onSaveDisputeDraft,
  });

  final MonthlyTimesheet sheet;
  final bool busy;
  final bool locked;
  final String? initialDisputeDraft;
  final ValueChanged<String>? onSaveDisputeDraft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final totalText = sheet.totalWorkdays == sheet.totalWorkdays.roundToDouble()
        ? sheet.totalWorkdays.toInt().toString()
        : sheet.totalWorkdays.toStringAsFixed(1);
    final statusChip = switch (sheet.status) {
      'confirmed' => AppStatusChip(
        label: l10n.timekeepingTimesheetConfirmed,
        tone: StatusTone.success,
        icon: Icons.verified_outlined,
        dense: true,
      ),
      'disputed' => AppStatusChip(
        label: l10n.timekeepingTimesheetDisputed,
        tone: StatusTone.danger,
        icon: Icons.report_problem_outlined,
        dense: true,
      ),
      _ => StatusPresentation.request(context, sheet.status).chip(dense: true),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              l10n.timekeepingTimesheetPeriod(Formatters.period(sheet.period)),
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Text(
              '${l10n.timekeepingTimesheetTotalDays(totalText)} · ${l10n.timekeepingTimesheetRevision(sheet.revision)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: statusChip,
          ),
          if (sheet.employeeNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('${l10n.timekeepingTimesheetYourNote}: ${sheet.employeeNote}', style: theme.textTheme.bodySmall),
          ],
          if (sheet.days.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l10n.timekeepingTimesheetShowDays(sheet.days.length), style: theme.textTheme.labelLarge),
              children: [
                for (final day in sheet.days)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(Formatters.dateKeyDisplay(day.workDate), style: theme.textTheme.bodySmall),
                        ),
                        Text(
                          '${Formatters.time(day.checkInTime)} – ${Formatters.time(day.checkOutTime)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          if (sheet.status == 'pending') ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.timekeepingTimesheetDisputeAction,
                    variant: AppButtonVariant.outlined,
                    loading: busy,
                    onPressed: locked ? null : () => _dispute(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: l10n.timekeepingTimesheetConfirmAction,
                    loading: busy,
                    onPressed: locked ? null : () => _confirm(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<MyTimesheetsBloc>();
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.timekeepingTimesheetConfirmTitle,
      message: l10n.timekeepingTimesheetConfirmMessage(sheet.period),
    );
    if (ok && context.mounted) {
      bloc.add(TimesheetResponded(id: sheet.id, status: 'confirmed', note: '', version: sheet.version));
    }
  }

  Future<void> _dispute(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<MyTimesheetsBloc>();
    final reason = await showAppReasonDialog(
      context,
      title: l10n.timekeepingTimesheetDisputeTitle,
      label: l10n.timekeepingTimesheetDisputeLabel,
      initialValue: initialDisputeDraft,
      maxLength: 1000,
    );
    if (reason == null || reason.isEmpty || !context.mounted) return;
    onSaveDisputeDraft?.call(reason);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.timekeepingTimesheetDisputeConfirmTitle,
      message: l10n.timekeepingTimesheetDisputeConfirmMessage(sheet.period),
    );
    if (confirmed && context.mounted) {
      bloc.add(TimesheetResponded(id: sheet.id, status: 'disputed', note: reason, version: sheet.version));
    }
  }
}

class _LiveCalendarSummaryCard extends StatelessWidget {
  const _LiveCalendarSummaryCard({required this.summary});

  final PersonalMonthlyTimesheetSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              l10n.tkLiveCalendarTitle(summary.month, summary.year),
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            trailing: AppStatusChip(
              label: '${_fmt(summary.totalCong)}/${summary.standardWorkDays}',
              tone: summary.totalCong >= summary.standardWorkDays ? StatusTone.success : StatusTone.info,
              icon: Icons.calendar_month_outlined,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.tkLiveCalendarSummary(
              _fmt(summary.totalCong),
              summary.standardWorkDays,
              summary.actualPresentDays,
              _fmt(summary.normalHours),
            ),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.tkLiveCalendarLeaves(_fmt(summary.paidLeaveDays), _fmt(summary.unpaidLeaveDays)),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (summary.days.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l10n.ptUpTkLiveDaysSection(summary.days.length), style: theme.textTheme.labelLarge),
              children: [
                for (final day in summary.days)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(Formatters.dateKeyDisplay(day.workDate), style: theme.textTheme.bodySmall),
                        ),
                        Text(
                          '${Formatters.time(day.checkInTime)} – ${Formatters.time(day.checkOutTime)} (${_fmt(day.workday)})',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static String _fmt(double v) => v == v.truncateToDouble() ? '${v.toInt()}' : v.toStringAsFixed(1);
}
