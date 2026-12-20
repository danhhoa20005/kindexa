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
import '../../domain/entities/hr_internal_audit_entities.dart';
import '../bloc/hr_audit_detail_bloc.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem chi tiết diff `before`/`after` của một bản ghi kiểm toán (`GET /hr/audit/:source/:id`, `HR13`).
Future<void> showHrAuditDetailSheet(BuildContext context, {required HrAuditEntry entry, HrAuditDetailBloc? bloc}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider<HrAuditDetailBloc>.value(
            value: bloc..add(HrAuditDetailRequested(source: entry.source, id: entry.id)),
            child: _HrAuditDetailSheet(entry: entry),
          )
        : BlocProvider<HrAuditDetailBloc>(
            create: (_) => sl<HrAuditDetailBloc>()..add(HrAuditDetailRequested(source: entry.source, id: entry.id)),
            child: _HrAuditDetailSheet(entry: entry),
          ),
  );
}

/// Mở bottom sheet tra cứu nhanh lịch sử duyệt Nghỉ phép & Chấm công (`HR13`) từ màn Chấm công / Nghỉ phép.
Future<void> showHrApprovalHistorySheet(BuildContext context, {String? initialCategory, HrAuditDetailBloc? bloc}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider<HrAuditDetailBloc>.value(
            value: bloc..add(HrAuditHistoryRequested(category: initialCategory)),
            child: const _HrApprovalHistorySheet(),
          )
        : BlocProvider<HrAuditDetailBloc>(
            create: (_) => sl<HrAuditDetailBloc>()..add(HrAuditHistoryRequested(category: initialCategory)),
            child: const _HrApprovalHistorySheet(),
          ),
  );
}

class _HrAuditDetailSheet extends StatelessWidget {
  const _HrAuditDetailSheet({required this.entry});

  final HrAuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<HrAuditDetailBloc>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: BlocBuilder<HrAuditDetailBloc, HrAuditDetailState>(
        builder: (context, state) {
          final detail = state.detail;
          final action = detail?.action ?? entry.action;
          final actorName = detail?.actorName ?? entry.actorName;
          final actorRole = detail?.actorRole ?? entry.actorRole;
          final occurredAt = detail?.occurredAt ?? entry.occurredAt;
          final category = detail?.category ?? entry.category;
          final operation = detail?.operation ?? entry.operation;
          final reason = detail?.reason ?? entry.reason;
          final target = (detail?.targetLabel ?? entry.targetLabel).isNotEmpty
              ? (detail?.targetLabel ?? entry.targetLabel)
              : (detail?.targetType ?? entry.targetType);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCardHeader(
                title: Text(action, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                subtitle: Text(
                  '$actorName (${HrHierarchyGuard.roleLabel(actorRole)}) · ${Formatters.dateTime(occurredAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(
                  label: HrStatusDisplay.auditCategoryLabel(category),
                  tone: operation == 'blocked' ? StatusTone.danger : StatusTone.info,
                  dense: true,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              LucianInlineAlert(
                tone: LucianAlertTone.info,
                icon: Icons.verified_outlined,
                title: l10n.hrOpsAuditImmutableTitle,
                message: l10n.hrOpsAuditImmutableMsg,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HrInfoLine(label: l10n.hrOpsAuditOpLabel, value: HrStatusDisplay.auditOperationLabel(operation)),
                    HrInfoLine(
                      label: l10n.hrOpsAuditSourceLabel,
                      value: HrStatusDisplay.auditSourceLabel(detail?.source ?? entry.source),
                    ),
                    if (target.isNotEmpty) HrInfoLine(label: l10n.hrOpsAuditTargetLabel, value: target),
                    if (reason.isNotEmpty) HrInfoLine(label: l10n.hrOpsReasonLabel, value: reason),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.detailStatus == LoadStatus.loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: AppSkeleton(itemCount: 2, showAvatar: false),
                )
              else if (state.detailStatus == LoadStatus.failure)
                AppErrorState(
                  failure: state.detailFailure ?? const UnknownFailure(),
                  onRetry: () => bloc.add(HrAuditDetailRequested(source: entry.source, id: entry.id)),
                )
              else if (detail != null)
                _AuditDiffSection(detail: detail),
            ],
          );
        },
      ),
    );
  }
}

class _AuditDiffSection extends StatelessWidget {
  const _AuditDiffSection({required this.detail});

  final HrAuditDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    if (detail.changes.isEmpty) {
      return AppEmptyState(
        icon: Icons.fact_check_outlined,
        title: l10n.hrOpsAuditNoDiffTitle,
        message: l10n.hrOpsAuditNoDiffMsg,
      );
    }

    final stackDiffVertically =
        MediaQuery.sizeOf(context).width < AppBreakpoints.compactMax ||
        MediaQuery.textScalerOf(context).scale(1) >= 1.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.hrOpsAuditDiffHeader(detail.changes.length), topPadding: AppSpacing.xxs),
        for (final diff in detail.changes) ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(diff.field, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.xxs),
                if (stackDiffVertically) ...[
                  _DiffValueBox(label: l10n.hrOpsAuditBefore, value: diff.beforeValue, accent: sem.danger),
                  const SizedBox(height: AppSpacing.xxs),
                  _DiffValueBox(label: l10n.hrOpsAuditAfter, value: diff.afterValue, accent: sem.success),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _DiffValueBox(label: l10n.hrOpsAuditBefore, value: diff.beforeValue, accent: sem.danger),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.sm),
                        child: Icon(Icons.arrow_forward_rounded, size: 16),
                      ),
                      Expanded(
                        child: _DiffValueBox(label: l10n.hrOpsAuditAfter, value: diff.afterValue, accent: sem.success),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

class _DiffValueBox extends StatelessWidget {
  const _DiffValueBox({required this.label, required this.value, required this.accent});

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: AppRadius.input,
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: accent, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(value, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _HrApprovalHistorySheet extends StatelessWidget {
  const _HrApprovalHistorySheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<HrAuditDetailBloc>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: BlocBuilder<HrAuditDetailBloc, HrAuditDetailState>(
        builder: (context, state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.hrOpsAuditApprovalSheetTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final opt in [
                      (null, l10n.hrOpsApprovalsFilter),
                      ('leave', l10n.hrOpsLeaveTab),
                      ('timekeeping', l10n.hrOpsAttendanceTab),
                    ]) ...[
                      AppFilterChip(
                        label: opt.$2,
                        selected: state.historyCategory == opt.$1,
                        onSelected: (_) => bloc.add(HrAuditHistoryRequested(category: opt.$1)),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.historyStatus == LoadStatus.loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: AppSkeleton(itemCount: 3, showAvatar: false),
                )
              else if (state.historyStatus == LoadStatus.failure)
                AppErrorState(
                  failure: state.historyFailure ?? const UnknownFailure(),
                  onRetry: () => bloc.add(HrAuditHistoryRequested(category: state.historyCategory)),
                )
              else if (state.historyRows.isEmpty)
                AppEmptyState(icon: Icons.history_rounded, title: l10n.hrOpsAuditApprovalEmpty)
              else
                for (final row in state.historyRows) ...[
                  AppCard(
                    onTap: () => showHrAuditDetailSheet(context, entry: row, bloc: bloc),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: AppCardHeader(
                      title: Text(row.action, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${row.actorName} · ${Formatters.dateTime(row.occurredAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      trailing: AppStatusChip(
                        label: HrStatusDisplay.auditCategoryLabel(row.category),
                        tone: StatusTone.info,
                        dense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
            ],
          );
        },
      ),
    );
  }
}
