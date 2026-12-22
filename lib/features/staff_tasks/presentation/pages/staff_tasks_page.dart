import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/principal_task.dart';
import '../bloc/staff_tasks_bloc.dart';
import '../widgets/create_task_sheet.dart';
import '../widgets/staff_task_cards.dart';
import '../widgets/staff_task_detail_sheet.dart';

/// Màn hình danh sách nhiệm vụ giao việc từ Ban Giám hiệu (`/<role>/tasks`).
class StaffTasksPage extends StatelessWidget {
  const StaffTasksPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.unsupported);
    final effectiveRole = role == UserRole.unsupported ? UserRole.teacher : role;
    return BlocProvider(
      create: (_) => sl<StaffTasksBloc>()..add(const StaffTasksLoaded()),
      child: StaffTasksView(isExecutive: role == UserRole.principal, role: effectiveRole, embedded: embedded),
    );
  }
}

class StaffTasksView extends StatefulWidget {
  const StaffTasksView({super.key, required this.isExecutive, this.role = UserRole.teacher, this.embedded = false});

  final bool isExecutive;
  final UserRole role;
  final bool embedded;

  @override
  State<StaffTasksView> createState() => _StaffTasksViewState();
}

enum _TaskQuickFilter { all, today, overdue }

class _StaffTasksViewState extends State<StaffTasksView> {
  PrincipalTaskStatus? _filter;
  String? _priorityFilter;
  _TaskQuickFilter _quickFilter = _TaskQuickFilter.all;
  final Map<String, String> _completeDrafts = {};
  final Map<String, String> _reviewDrafts = {};

  void _selectFilter(PrincipalTaskStatus? next) {
    setState(() => _filter = next);
    context.read<StaffTasksBloc>().add(StaffTasksLoaded(statusFilter: next, priorityFilter: _priorityFilter));
  }

  void _selectPriority(String? next) {
    setState(() => _priorityFilter = next);
    context.read<StaffTasksBloc>().add(StaffTasksLoaded(statusFilter: _filter, priorityFilter: next));
  }

  void _openInternalNotices(BuildContext context) {
    final targetPath = widget.role == UserRole.teacher
        ? '/teacher/internal-notices'
        : StaffTimekeepingPaths.internalNoticesFor(widget.role);
    context.push(targetPath);
  }

  List<PrincipalTask> _applyQuickFilter(List<PrincipalTask> tasks) {
    final todayKey = SchoolTime.todayKey();
    return switch (_quickFilter) {
      _TaskQuickFilter.all => tasks,
      _TaskQuickFilter.today =>
        tasks.where((t) => t.dueDate != null && SchoolTime.dateKey(t.dueDate!) == todayKey).toList(growable: false),
      _TaskQuickFilter.overdue => tasks.where((t) => t.isOverdue).toList(growable: false),
    };
  }

  void _openTaskDetail(BuildContext context, PrincipalTask task, bool busy) {
    showStaffTaskDetailSheet(
      context,
      task: task,
      isExecutive: widget.isExecutive,
      busy: busy,
      onAccept: () => context.read<StaffTasksBloc>().add(
        StaffTaskStatusUpdated(taskId: task.id, status: PrincipalTaskStatus.inProgress),
      ),
      onComplete: () => _completeTask(context, task),
      onRequestReview: () => _requestReview(context, task),
    );
  }

  Future<void> _completeTask(BuildContext context, PrincipalTask task) async {
    final current = context.read<StaffTasksBloc>().state;
    if (current.submitStatus == SubmitStatus.submitting || current.hasUnknownWrite) return;
    final l10n = context.l10n;
    final result = await showAppReasonDialog(
      context,
      title: l10n.staffTasksCompleteDialogTitle,
      label: l10n.staffTasksCompleteResultLabel,
      message: task.title,
      confirmLabel: l10n.staffTasksCompleteConfirmAction,
      initialValue: _completeDrafts[task.id],
      required: true,
    );
    if (result != null && result.trim().isNotEmpty && context.mounted) {
      final trimmed = result.trim();
      _completeDrafts[task.id] = trimmed;
      context.read<StaffTasksBloc>().add(
        StaffTaskStatusUpdated(taskId: task.id, status: PrincipalTaskStatus.completed, resultNote: trimmed),
      );
    }
  }

  Future<void> _requestReview(BuildContext context, PrincipalTask task) async {
    final current = context.read<StaffTasksBloc>().state;
    if (current.submitStatus == SubmitStatus.submitting || current.hasUnknownWrite) return;
    final l10n = context.l10n;
    final note = await showAppReasonDialog(
      context,
      title: l10n.staffTasksReviewDialogTitle,
      label: l10n.staffTasksReviewNoteLabel,
      message: task.title,
      confirmLabel: l10n.staffTasksReviewSendAction,
      initialValue: _reviewDrafts[task.id],
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      final trimmed = note.trim();
      _reviewDrafts[task.id] = trimmed;
      context.read<StaffTasksBloc>().add(
        StaffTaskStatusUpdated(taskId: task.id, status: PrincipalTaskStatus.needsReview, note: trimmed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final teacherView = widget.role == UserRole.teacher && !widget.isExecutive;
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final canPop = !widget.embedded && Navigator.of(context).canPop();
    final priorityOptions = <(String?, String)>[
      (null, l10n.rdTaskAllPriorities),
      ('normal', l10n.rdTaskPriorityNormal),
      ('high', l10n.rdTaskPriorityHigh),
      ('urgent', l10n.rdTaskPriorityUrgent),
    ];

    final useCompactHorizontal =
        MediaQuery.sizeOf(context).height < 580 || MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    final scrollStatuses = useCompactHorizontal;
    final statuses = Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        AppFilterChip(
          label: l10n.staffTasksFilterAllStatuses,
          selected: _filter == null,
          onSelected: (_) => _selectFilter(null),
        ),
        for (final s in PrincipalTaskStatus.filterableValues)
          AppFilterChip(label: s.label, selected: _filter == s, onSelected: (_) => _selectFilter(s)),
      ],
    );

    final fabLocked = context.select<StaffTasksBloc, bool>(
      (b) => b.state.submitStatus == SubmitStatus.submitting || b.state.hasUnknownWrite,
    );
    final showInternalNotices = isAnyTenantModuleEnabled(context, TenantModules.hrInternalAnyOf);

    return MultiBlocListener(
      listeners: [
        BlocListener<StaffTasksBloc, StaffTasksState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus,
          listener: (context, state) {
            if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
              _completeDrafts.clear();
              _reviewDrafts.clear();
              showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
            } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
              if (state.hasUnknownWrite) return;
              showLucianPopupToast(
                context,
                message: failureMessage(l10n, state.submitFailure!),
                tone: LucianToastTone.error,
              );
            }
          },
        ),
        BlocListener<StaffTasksBloc, StaffTasksState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
          listener: (context, state) =>
              showLucianPopupToast(context, message: failureMessage(l10n, state.failure!), tone: LucianToastTone.error),
        ),
      ],
      child: Scaffold(
        floatingActionButton: widget.isExecutive
            ? FloatingActionButton.extended(
                onPressed: fabLocked
                    ? null
                    : () => showCreatePrincipalTaskSheet(context, bloc: context.read<StaffTasksBloc>()),
                isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
                tooltip: l10n.staffTasksAssignFab,
                icon: const Icon(Icons.add_task_rounded),
                label: Text(l10n.staffTasksAssignFab),
              )
            : null,
        body: Column(
          children: [
            HnManagementTopBar(
              title: widget.isExecutive ? l10n.staffTasksExecutiveTopBar : l10n.staffTasksStaffTopBar,
              showBrandLogo: false,
              leading: canPop ? const BackButton() : null,
            ),
            AppResponsiveFrame(
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: scrollStatuses
                      ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: statuses)
                      : statuses,
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<StaffTasksBloc, StaffTasksState>(
                builder: (context, state) => LayoutBuilder(
                  builder: (context, constraints) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppResponsiveFrame(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                          child: useCompactHorizontal
                              ? SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      if (showInternalNotices)
                                        Padding(
                                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                                            ),
                                            onPressed: () => _openInternalNotices(context),
                                            icon: const Icon(Icons.campaign_outlined, size: AppSizes.iconSm),
                                            label: Text(l10n.rdTaskOpenInternalNotices),
                                          ),
                                        ),
                                      for (final (code, label) in priorityOptions)
                                        Padding(
                                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                                          child: AppFilterChip(
                                            label: label,
                                            selected: _priorityFilter == code,
                                            onSelected: (_) => _selectPriority(code),
                                          ),
                                        ),
                                    ],
                                  ),
                                )
                              : Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xxs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (showInternalNotices)
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                                        ),
                                        onPressed: () => _openInternalNotices(context),
                                        icon: const Icon(Icons.campaign_outlined, size: AppSizes.iconSm),
                                        label: Text(l10n.rdTaskOpenInternalNotices),
                                      ),
                                    for (final (code, label) in priorityOptions)
                                      AppFilterChip(
                                        label: label,
                                        selected: _priorityFilter == code,
                                        onSelected: (_) => _selectPriority(code),
                                      ),
                                  ],
                                ),
                        ),
                      ),
                      if (state.hasUnknownWrite)
                        AppResponsiveFrame(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxHeight: (constraints.maxHeight * 0.6).clamp(80.0, 360.0)),
                            child: SingleChildScrollView(
                              child: AppUnknownWriteState(
                                title: l10n.acctUnknownWriteTitle,
                                message: l10n.acctUnknownWriteFallback,
                                reconcileLabel: l10n.attendanceReloadStatus,
                                onReconcile: () => context.read<StaffTasksBloc>().add(const StaffTasksRefreshed()),
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: AsyncContent(
                          status: state.status,
                          failure: state.failure,
                          lastUpdated: state.lastUpdated,
                          showLastUpdated: true,
                          emptyTitle: l10n.staffTasksEmptyTitle,
                          emptyMessage: widget.isExecutive
                              ? l10n.staffTasksEmptyExecutiveMessage
                              : l10n.staffTasksEmptyStaffMessage,
                          emptyIcon: Icons.task_alt_rounded,
                          onRetry: () => context.read<StaffTasksBloc>().add(
                            StaffTasksLoaded(statusFilter: _filter, priorityFilter: _priorityFilter),
                          ),
                          onRefresh: () async {
                            final bloc = context.read<StaffTasksBloc>()..add(const StaffTasksRefreshed());
                            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                          },
                          builder: (_) {
                            final busy = state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite;
                            final visibleTasks = _applyQuickFilter(state.tasks);
                            final todayKey = SchoolTime.todayKey();
                            final todayCount = state.tasks
                                .where((t) => t.dueDate != null && SchoolTime.dateKey(t.dueDate!) == todayKey)
                                .length;
                            final overdueCount = state.tasks.where((t) => t.isOverdue).length;
                            return Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                                child: SingleChildScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    gutter,
                                    AppSpacing.xxs,
                                    gutter,
                                    widget.isExecutive ? 96 : AppSpacing.xl,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      if (!teacherView || widget.embedded)
                                        HnPageHeading(
                                          eyebrow: l10n.staffTasksHeroEyebrow,
                                          title: widget.isExecutive
                                              ? l10n.staffTasksHeroExecutiveTitle
                                              : l10n.staffTasksHeroStaffTitle,
                                          subtitle: widget.isExecutive
                                              ? l10n.staffTasksHeroExecutiveSubtitle
                                              : l10n.staffTasksHeroStaffSubtitle,
                                        ),
                                      StaffTasksSummarySection(tasks: state.tasks, showTotals: !teacherView),
                                      const SizedBox(height: AppSpacing.sm),
                                      Wrap(
                                        spacing: AppSpacing.xs,
                                        runSpacing: AppSpacing.xxs,
                                        children: [
                                          for (final (qf, label) in [
                                            (_TaskQuickFilter.all, l10n.staffTasksFilterAllCount(state.tasks.length)),
                                            (_TaskQuickFilter.today, l10n.staffTasksFilterTodayCount(todayCount)),
                                            (_TaskQuickFilter.overdue, l10n.staffTasksFilterOverdueCount(overdueCount)),
                                          ])
                                            AppFilterChip(
                                              label: label,
                                              selected: _quickFilter == qf,
                                              onSelected: (_) => setState(() => _quickFilter = qf),
                                            ),
                                        ],
                                      ),
                                      if (visibleTasks.isEmpty) ...[
                                        const SizedBox(height: AppSpacing.sm),
                                        AppFilterEmptyState(
                                          title: l10n.staffTasksFilterEmptyTitle,
                                          message: l10n.staffTasksFilterEmptyMessage,
                                          clearLabel: l10n.commonClearFilter,
                                          onClearFilter: () => setState(() => _quickFilter = _TaskQuickFilter.all),
                                        ),
                                      ] else ...[
                                        const SizedBox(height: AppSpacing.sm),
                                        if (!teacherView)
                                          StaffTasksChecklistCard(
                                            tasks: visibleTasks,
                                            isExecutive: widget.isExecutive,
                                            busy: busy,
                                            onOpenDetail: (t) => _openTaskDetail(context, t, busy),
                                            onAccept: (t) => context.read<StaffTasksBloc>().add(
                                              StaffTaskStatusUpdated(
                                                taskId: t.id,
                                                status: PrincipalTaskStatus.inProgress,
                                              ),
                                            ),
                                            onComplete: (t) => _completeTask(context, t),
                                          ),
                                        AppSectionHeader(
                                          title: l10n.staffTasksDetailListHeader(visibleTasks.length),
                                          topPadding: AppSpacing.md,
                                        ),
                                        for (final task in visibleTasks) ...[
                                          StaffTaskDetailCard(
                                            task: task,
                                            isExecutive: widget.isExecutive,
                                            busy: busy,
                                            onTap: () => _openTaskDetail(context, task, busy),
                                            onAccept: () => context.read<StaffTasksBloc>().add(
                                              StaffTaskStatusUpdated(
                                                taskId: task.id,
                                                status: PrincipalTaskStatus.inProgress,
                                              ),
                                            ),
                                            onComplete: () => _completeTask(context, task),
                                            onRequestReview: () => _requestReview(context, task),
                                          ),
                                          const SizedBox(height: AppSpacing.sm),
                                        ],
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
