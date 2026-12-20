import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/principal_task.dart';

/// Mở bottom sheet chi tiết nhiệm vụ kèm dòng thời gian lịch sử xử lý và nút hành động (S08 / CH09).
Future<void> showStaffTaskDetailSheet(
  BuildContext context, {
  required PrincipalTask task,
  required bool isExecutive,
  required bool busy,
  required VoidCallback onAccept,
  required VoidCallback onComplete,
  required VoidCallback onRequestReview,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (ctx) => _StaffTaskDetailSheet(
      task: task,
      isExecutive: isExecutive,
      busy: busy,
      onAccept: () {
        Navigator.of(ctx).pop();
        onAccept();
      },
      onComplete: () {
        Navigator.of(ctx).pop();
        onComplete();
      },
      onRequestReview: () {
        Navigator.of(ctx).pop();
        onRequestReview();
      },
    ),
  );
}

class _StaffTaskDetailSheet extends StatelessWidget {
  const _StaffTaskDetailSheet({
    required this.task,
    required this.isExecutive,
    required this.busy,
    required this.onAccept,
    required this.onComplete,
    required this.onRequestReview,
  });

  final PrincipalTask task;
  final bool isExecutive;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onComplete;
  final VoidCallback onRequestReview;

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

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(task.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                AppStatusChip(label: task.status.label, tone: statusTone, dense: true),
                AppStatusChip(label: task.priority.label, tone: priorityTone, dense: true),
                if (task.isOverdue)
                  AppStatusChip(
                    label: l10n.staffTasksOverdueBadge,
                    tone: StatusTone.danger,
                    icon: Icons.warning_amber_rounded,
                    dense: true,
                  ),
                if (task.sourceType.isNotEmpty)
                  AppStatusChip(
                    label: PrincipalTask.sourceTypeLabel(task.sourceType),
                    tone: StatusTone.primary,
                    dense: true,
                  ),
              ],
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(task.description, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (PrincipalTask.departmentLabel(task.department).trim().isNotEmpty)
                    InfoRow(
                      icon: Icons.apartment_outlined,
                      label: l10n.staffTasksFieldDepartment,
                      value: PrincipalTask.departmentLabel(task.department).trim(),
                    ),
                  if (task.assignedByName.isNotEmpty)
                    InfoRow(
                      icon: Icons.person_outline_rounded,
                      label: l10n.staffTasksFieldAssignedBy,
                      value: task.assignedByName,
                    ),
                  if (task.assignedToName.isNotEmpty)
                    InfoRow(
                      icon: Icons.assignment_ind_outlined,
                      label: l10n.staffTasksFieldAssignee,
                      value: task.assignedToName,
                    ),
                  if (task.createdAt != null)
                    InfoRow(
                      icon: Icons.event_note_outlined,
                      label: l10n.staffTasksFieldCreatedAt,
                      value: Formatters.dateTime(task.createdAt),
                    ),
                  if (task.dueDate != null)
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: l10n.staffTasksFieldDueDate,
                      value: task.isOverdue
                          ? l10n.staffTasksDueDateOverdue(Formatters.date(task.dueDate))
                          : Formatters.date(task.dueDate),
                    ),
                ],
              ),
            ),
            if (task.resultNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.staffTasksResultReportTitle,
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(task.resultNote, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
            if (task.history.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.staffTasksHistoryTitle,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),
              for (var i = 0; i < task.history.length; i++)
                _TaskHistoryRow(item: task.history[i], isLast: i == task.history.length - 1),
            ],
            const SizedBox(height: AppSpacing.md),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final l10n = context.l10n;
    final actions = <Widget>[
      if (!isExecutive && task.status == PrincipalTaskStatus.pendingAcceptance)
        AppButton(
          label: l10n.staffTasksActionAccept,
          icon: Icons.play_arrow_rounded,
          onPressed: busy ? null : onAccept,
        ),
      if (!isExecutive &&
          (task.status == PrincipalTaskStatus.inProgress || task.status == PrincipalTaskStatus.needsReview))
        AppButton(
          label: l10n.staffTasksActionReportComplete,
          icon: Icons.check_circle_outline,
          onPressed: busy ? null : onComplete,
        ),
      if (isExecutive && task.status == PrincipalTaskStatus.completed)
        AppButton(
          label: l10n.staffTasksActionRequestReview,
          icon: Icons.replay_rounded,
          variant: AppButtonVariant.outlined,
          onPressed: busy ? null : onRequestReview,
        ),
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final btn in actions) ...[btn, const SizedBox(height: AppSpacing.xs)],
      ],
    );
  }
}

class _TaskHistoryRow extends StatelessWidget {
  const _TaskHistoryRow({required this.item, required this.isLast});

  final PrincipalTaskHistoryItem item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = UserRole.fromApi(item.actorRole);
    final roleLabel = role == UserRole.unsupported ? item.actorRole : role.defaultRoleLabel;
    final actor = [if (item.actorName.isNotEmpty) item.actorName, if (roleLabel.isNotEmpty) roleLabel].join(' · ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: AppSpacing.xxs),
                  decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
                ),
                if (!isLast) Expanded(child: Container(width: 2, color: theme.colorScheme.outlineVariant)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.actionLabel,
                          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (item.at != null)
                        Text(
                          Formatters.dateTime(item.at),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                  if (actor.isNotEmpty)
                    Text(actor, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(item.note, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
