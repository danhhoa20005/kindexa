import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_timekeeping_bloc.dart';
import '../widgets/correction_request_sheet.dart';
import '../widgets/timekeeping_day_detail_sheet.dart';
import '../widgets/timekeeping_lists.dart';

/// Màn hình chấm công cá nhân nhân sự (`/<role>/timekeeping`).
///
/// SECURITY: Backend (`schoolTimekeepingRoutes.js:76`) chặn vai trò `guard` tạo
/// đơn bổ sung chấm công (403) — ẩn FAB tạo đơn với `guard`.
class TimekeepingPage extends StatelessWidget {
  const TimekeepingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.unsupported);
    return BlocProvider(
      create: (_) => sl<MyTimekeepingBloc>()..add(const MyTimekeepingLoaded()),
      child: TimekeepingView(canSubmitCorrection: role.canSubmitTimekeepingCorrection),
    );
  }
}

/// Nội dung chấm công cá nhân (tách riêng cho widget test).
class TimekeepingView extends StatefulWidget {
  const TimekeepingView({super.key, this.canSubmitCorrection = true});

  final bool canSubmitCorrection;

  @override
  State<TimekeepingView> createState() => _TimekeepingViewState();
}

class _TimekeepingViewState extends State<TimekeepingView> {
  int _tab = 0;
  DateTime _inspectedDate = SchoolTime.now();

  TimekeepingRecord? _findRecordForDate(List<TimekeepingRecord> records, DateTime date) {
    final targetKey = SchoolTime.dateKey(date);
    for (final rec in records) {
      if (rec.workDate != null && SchoolTime.dateKey(rec.workDate!) == targetKey) return rec;
    }
    return null;
  }

  Future<void> _openDayDetail(BuildContext context, DateTime date, List<TimekeepingRecord> records) async {
    setState(() => _inspectedDate = date);
    final bloc = context.read<MyTimekeepingBloc>();
    await showTimekeepingDayDetailSheet(
      context,
      date: date,
      bloc: bloc,
      record: _findRecordForDate(records, date),
      canSubmitCorrection: widget.canSubmitCorrection,
    );
  }

  Future<void> _openCancelDialog(BuildContext context, AttendanceAdjustmentItem item) async {
    final l10n = context.l10n;
    final reason = await showAppReasonDialog(
      context,
      title: l10n.rdTkAdjCancelBtn,
      label: l10n.rdTkAdjCancelReasonLabel,
      confirmLabel: l10n.rdTkAdjCancelBtn,
    );
    if (reason != null && context.mounted) {
      context.read<MyTimekeepingBloc>().add(
        TimekeepingAdjustmentCancelled(id: item.id, version: item.version, cancelReason: reason.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<MyTimekeepingBloc, MyTimekeepingState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus,
          listener: (context, state) {
            if (state.submitStatus == SubmitStatus.success) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.timekeepingCorrectionSubmitted)));
              setState(() => _tab = 1);
            } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
              if (state.hasUnknownWrite) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.submitFailure!))));
            }
          },
        ),
        BlocListener<MyTimekeepingBloc, MyTimekeepingState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingTitle)),
        floatingActionButton: widget.canSubmitCorrection
            ? BlocSelector<MyTimekeepingBloc, MyTimekeepingState, (bool, bool)>(
                selector: (s) => (s.submitStatus == SubmitStatus.submitting, s.hasUnknownWrite),
                builder: (context, flags) {
                  final (submitting, hasUnknown) = flags;
                  final locked = submitting || hasUnknown;
                  return FloatingActionButton.extended(
                    tooltip: l10n.timekeepingAddCorrection,
                    isExtended:
                        MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
                    onPressed: locked ? null : () => _openSheet(context),
                    icon: submitting
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.edit_calendar_outlined),
                    label: Text(l10n.timekeepingAddCorrection),
                  );
                },
              )
            : null,
        body: SafeArea(
          child: BlocBuilder<MyTimekeepingBloc, MyTimekeepingState>(
            builder: (context, state) {
              final isUnknownWrite = state.hasUnknownWrite;
              final busy = state.submitStatus == SubmitStatus.submitting || isUnknownWrite;
              final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
              final controls = AppResponsiveFrame(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                      child: HnSegmentedTabs<int>(
                        options: [
                          HnSegmentOption<int>(value: 0, label: l10n.timekeepingRecordsTab),
                          HnSegmentOption<int>(value: 1, label: l10n.timekeepingCorrectionsTab),
                        ],
                        selected: _tab,
                        onChanged: (next) => setState(() => _tab = next),
                      ),
                    ),
                    if (_tab == 0)
                      Padding(
                        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                        child: AppDateSelector(
                          date: _inspectedDate,
                          last: SchoolTime.now(),
                          onChanged: (d) => _openDayDetail(context, d, state.data.records),
                        ),
                      ),
                  ],
                ),
              );
              final content = AsyncContent(
                status: state.status,
                failure: state.failure,
                lastUpdated: state.lastUpdated,
                emptyTitle: _tab == 0 ? l10n.timekeepingEmptyRecords : l10n.timekeepingEmptyCorrections,
                emptyIcon: Icons.access_time_outlined,
                onRetry: () => context.read<MyTimekeepingBloc>().add(const MyTimekeepingLoaded()),
                onRefresh: () async {
                  final bloc = context.read<MyTimekeepingBloc>()..add(const MyTimekeepingRefreshed());
                  await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                },
                builder: (context) => AppResponsiveFrame(
                  child: LucianSectionSwitcher(
                    child: _tab == 0
                        ? TimekeepingRecordsList(
                            key: const ValueKey('tk-records'),
                            records: state.data.records,
                            lastUpdated: state.lastUpdated,
                            onRecordTap: (rec) {
                              final date = rec.workDate == null
                                  ? _inspectedDate
                                  : (rec.workDate!.isUtc ? SchoolTime.toSchool(rec.workDate!) : rec.workDate!);
                              _openDayDetail(context, date, state.data.records);
                            },
                          )
                        : TimekeepingCorrectionsList(
                            key: const ValueKey('tk-corrections'),
                            corrections: state.data.corrections,
                            adjustments: state.adjustments,
                            records: state.data.records,
                            lastUpdated: state.lastUpdated,
                            canSubmitCorrection: widget.canSubmitCorrection,
                            busy: busy,
                            onEdit: (item) => showCorrectionRequestSheet(
                              context,
                              bloc: context.read<MyTimekeepingBloc>(),
                              editingItem: item,
                            ),
                            onSubmitDraft: (item) => context.read<MyTimekeepingBloc>().add(
                              TimekeepingAdjustmentSubmitted(id: item.id, version: item.version),
                            ),
                            onCancel: (item) => _openCancelDialog(context, item),
                          ),
                  ),
                ),
              );
              if (!isUnknownWrite) {
                return Column(
                  children: [
                    controls,
                    Expanded(child: content),
                  ],
                );
              }
              return NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverToBoxAdapter(
                    child: AppResponsiveFrame(
                      child: AppUnknownWriteState(
                        title: l10n.acctUnknownWriteTitle,
                        message: l10n.acctUnknownWriteFallback,
                        reconcileLabel: l10n.attendanceReloadStatus,
                        onReconcile: () => context.read<MyTimekeepingBloc>().add(const MyTimekeepingRefreshed()),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: controls),
                ],
                body: content,
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final bloc = context.read<MyTimekeepingBloc>();
    await showCorrectionRequestSheet(context, bloc: bloc);
  }
}
