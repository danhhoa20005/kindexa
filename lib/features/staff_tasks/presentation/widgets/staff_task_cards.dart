import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/principal_task.dart';

/// Khối chỉ số 3 cột (`HnStatStrip` · **Lucian #098**) và thanh phân bổ tiến độ (**Lucian #472**) cho nhiệm vụ nội bộ.
class StaffTasksSummarySection extends StatelessWidget {
  const StaffTasksSummarySection({super.key, required this.tasks, this.showTotals = true});
  final bool showTotals;

  final List<PrincipalTask> tasks;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final sem = context.semantic;
    final pendingCount = tasks.where((t) => t.status == PrincipalTaskStatus.pendingAcceptance).length;
    final activeCount = tasks
        .where((t) => t.status == PrincipalTaskStatus.inProgress || t.status == PrincipalTaskStatus.needsReview)
        .length;
    final completedCount = tasks.where((t) => t.status == PrincipalTaskStatus.completed).length;
    final needsReviewCount = tasks.where((t) => t.status == PrincipalTaskStatus.needsReview).length;
    final inProgressCount = tasks.where((t) => t.status == PrincipalTaskStatus.inProgress).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTotals)
          HnStatStrip(
            items: [
              HnStatItem(
                label: l10n.staffTasksStatPending,
                value: '$pendingCount',
                accentColor: pendingCount > 0 ? sem.warning : scheme.onSurface,
              ),
              HnStatItem(label: l10n.staffTasksStatActive, value: '$activeCount', accentColor: sem.info),
              HnStatItem(label: l10n.staffTasksStatCompleted, value: '$completedCount', accentColor: sem.success),
            ],
          ),
        if (tasks.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianSegmentedMeter(
            title: l10n.staffTasksProgressTitle,
            summaryText: l10n.staffTasksProgressSummary(completedCount, tasks.length),
            segments: [
              LucianMeterSegment(
                label: l10n.staffTasksStatCompleted,
                value: completedCount.toDouble(),
                valueText: '$completedCount',
                color: sem.success,
              ),
              LucianMeterSegment(
                label: l10n.staffTasksStatActive,
                value: inProgressCount.toDouble(),
                valueText: '$inProgressCount',
                color: sem.info,
              ),
              LucianMeterSegment(
                label: l10n.staffTasksMeterReview,
                value: needsReviewCount.toDouble(),
                valueText: '$needsReviewCount',
                color: sem.danger,
              ),
              LucianMeterSegment(
                label: l10n.staffTasksMeterPending,
                value: pendingCount.toDouble(),
                valueText: '$pendingCount',
                color: scheme.surfaceContainerHighest,
                isRemainder: true,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Khối tóm tắt nhanh đầu việc theo dạng **Lucian #014** checklist có vòng tròn tiến độ.
class StaffTasksChecklistCard extends StatelessWidget {
  const StaffTasksChecklistCard({
    super.key,
    required this.tasks,
    required this.isExecutive,
    required this.busy,
    required this.onAccept,
    required this.onComplete,
    this.onOpenDetail,
  });

  final List<PrincipalTask> tasks;
  final bool isExecutive;
  final bool busy;
  final ValueChanged<PrincipalTask> onAccept;
  final ValueChanged<PrincipalTask> onComplete;
  final ValueChanged<PrincipalTask>? onOpenDetail;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final sem = context.semantic;
    final preview = tasks.take(5).toList(growable: false);

    return LucianChecklistCard(
      title: l10n.staffTasksChecklistTitle,
      subtitle: onOpenDetail != null
          ? l10n.staffTasksChecklistDetailSubtitle
          : (isExecutive ? l10n.staffTasksChecklistExecutiveSubtitle : l10n.staffTasksChecklistStaffSubtitle),
      allDoneSubtitle: l10n.staffTasksChecklistAllDone,
      items: [
        for (final task in preview)
          LucianChecklistItem(
            id: task.id,
            title: task.title,
            subtitle: [
              if (PrincipalTask.departmentLabel(task.department).trim().isNotEmpty)
                PrincipalTask.departmentLabel(task.department).trim(),
              if (task.assignedToName.isNotEmpty) task.assignedToName,
              if (task.dueDate != null) l10n.staffTasksDueShort(Formatters.date(task.dueDate)),
            ].join(' · '),
            completed: task.status == PrincipalTaskStatus.completed,
            tag: task.status.label,
            tagColor: switch (task.status) {
              PrincipalTaskStatus.completed => sem.success,
              PrincipalTaskStatus.inProgress => sem.info,
              PrincipalTaskStatus.needsReview => sem.danger,
              PrincipalTaskStatus.pendingAcceptance => sem.warning,
              PrincipalTaskStatus.unknown => Theme.of(context).colorScheme.outline,
            },
            onTap: onOpenDetail != null
                ? () => onOpenDetail!(task)
                : ((busy || isExecutive)
                      ? null
                      : () {
                          if (task.status == PrincipalTaskStatus.pendingAcceptance) {
                            onAccept(task);
                          } else if (task.status == PrincipalTaskStatus.inProgress ||
                              task.status == PrincipalTaskStatus.needsReview) {
                            onComplete(task);
                          }
                        }),
          ),
      ],
    );
  }
}

/// Thẻ chi tiết một nhiệm vụ nội bộ kèm hành động theo vai trò (Ban Giám hiệu vs Nhân sự bộ phận).
class StaffTaskDetailCard extends StatelessWidget {
  const StaffTaskDetailCard({
    super.key,
    required this.task,
    required this.isExecutive,
    required this.busy,
    required this.onAccept,
    required this.onComplete,
    required this.onRequestReview,
    this.onTap,
  });

  final PrincipalTask task;
  final bool isExecutive;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onComplete;
  final VoidCallback onRequestReview;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final statusTone = switch (task.status) {
      PrincipalTaskStatus.completed => StatusTone.success,
      PrincipalTaskStatus.inProgress => StatusTone.info,
      PrincipalTaskStatus.needsReview => StatusTone.danger,
      PrincipalTaskStatus.pendingAcceptance => StatusTone.warning,
      PrincipalTaskStatus.unknown => StatusTone.neutral,
    };
    final priorityTone = switch (task.priority) {
      PrincipalTaskPriority.urgent => StatusTone.danger,
      PrincipalTaskPriority.high => StatusTone.warning,
      PrincipalTaskPriority.normal => StatusTone.neutral,
    };

    final deptLabel = PrincipalTask.departmentLabel(task.department).trim();
    final metaParts = <String>[
      if (deptLabel.isNotEmpty) l10n.staffTasksDepartmentMeta(deptLabel),
      if (task.assignedToName.isNotEmpty) task.assignedToName,
      if (task.assignedByName.isNotEmpty) l10n.staffTasksAssignedByMeta(task.assignedByName),
    ];

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(task.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: metaParts.isEmpty
                ? null
                : Text(
                    metaParts.join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
            trailing: AppStatusChip(label: task.status.label, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppStatusChip(label: task.priority.label, tone: priorityTone, dense: true),
              if (task.dueDate != null)
                AppStatusChip(
                  label: l10n.staffTasksDueColon(Formatters.date(task.dueDate)),
                  tone: task.isOverdue ? StatusTone.danger : StatusTone.neutral,
                  icon: Icons.schedule_rounded,
                  dense: true,
                ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(task.description, style: theme.textTheme.bodyMedium),
          ],
          if (task.resultNote.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            Text(
              l10n.staffTasksResultReportMeta(task.resultNote),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (!isExecutive && task.status == PrincipalTaskStatus.pendingAcceptance)
                AppButton(
                  label: l10n.staffTasksActionAccept,
                  icon: Icons.play_arrow_rounded,
                  expand: false,
                  onPressed: busy ? null : onAccept,
                ),
              if (!isExecutive &&
                  (task.status == PrincipalTaskStatus.inProgress || task.status == PrincipalTaskStatus.needsReview))
                AppButton(
                  label: l10n.staffTasksActionReportComplete,
                  icon: Icons.check_circle_outline,
                  expand: false,
                  onPressed: busy ? null : onComplete,
                ),
              if (isExecutive && task.status == PrincipalTaskStatus.completed)
                AppButton(
                  label: l10n.staffTasksActionRequestReview,
                  icon: Icons.replay_rounded,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: busy ? null : onRequestReview,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
