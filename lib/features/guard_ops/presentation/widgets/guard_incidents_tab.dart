import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_safety_bloc.dart';
import 'guard_safety_sheets.dart';

/// Phân đoạn 1 của Tab 4 (**G07** + **G08** + **G09**): Sự cố an ninh sắp xếp theo mức độ
/// (`emergency` → `serious` → `normal`, mới nhất trước), lọc mức độ/trạng thái và chạm thẻ mở **G08**.
///
/// SECURITY (`guardController.js:526-532`):
/// - CHỈ hiển thị nút chuyển sang `in_progress` hoặc `handed_over` — TUYỆT ĐỐI KHÔNG có `'closed'`.
/// - Khi sự cố đã `handed_over` hoặc `closed`, vô hiệu hóa hoàn toàn chỉnh sửa.
class GuardIncidentsTab extends StatefulWidget {
  const GuardIncidentsTab({super.key, required this.state});

  final GuardSafetyState state;

  @override
  State<GuardIncidentsTab> createState() => _GuardIncidentsTabState();
}

class _GuardIncidentsTabState extends State<GuardIncidentsTab> {
  String _filter = 'all';

  List<GuardIncident> _sortedAndFiltered(List<GuardIncident> source) {
    final sorted = [...source]
      ..sort((a, b) {
        final sevDiff = a.severityRank.compareTo(b.severityRank);
        if (sevDiff != 0) return sevDiff;
        final ta = a.effectiveReportedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final tb = b.effectiveReportedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return tb.compareTo(ta);
      });
    return sorted
        .where(
          (i) => switch (_filter) {
            'emergency' => i.severity == 'emergency',
            'serious' => i.severity == 'serious',
            'normal' => i.severity == 'normal',
            'open' => i.isOpen || i.isInProgress,
            _ => true,
          },
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardSafetyBloc>();
    final state = widget.state;
    final sem = context.semantic;
    final openCount = state.incidents.where((i) => i.isOpen || i.isInProgress).length;
    final handedOverCount = state.incidents.where((i) => i.isHandedOver).length;
    final emergencyCount = state.incidents.where((i) => i.severity == 'emergency').length;
    final seriousCount = state.incidents.where((i) => i.severity == 'serious').length;
    final normalCount = state.incidents.where((i) => i.severity == 'normal').length;
    final visible = _sortedAndFiltered(state.incidents);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.guardIncidentStatTotal,
              value: '${state.incidents.length}',
              accentColor: Theme.of(context).colorScheme.primary,
            ),
            HnStatItem(
              label: l10n.guardStatusOpen,
              value: '$openCount',
              accentColor: openCount > 0 ? sem.danger : sem.success,
            ),
            HnStatItem(label: l10n.guardStatusHandedOver, value: '$handedOverCount', accentColor: sem.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.guardIncidentCreateNewBtn,
          icon: Icons.add_alert_rounded,
          loading: state.isSubmitting,
          onPressed: (state.isSubmitting || state.unknownOutcome)
              ? null
              : () => showGuardCreateIncidentSheet(context, bloc: bloc),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: l10n.guardFilterAll,
                count: state.incidents.length,
                selected: _filter == 'all',
                onSelected: (_) => setState(() => _filter = 'all'),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.guardSeverityEmergency,
                count: emergencyCount,
                selected: _filter == 'emergency',
                onSelected: (_) => setState(() => _filter = 'emergency'),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.guardSeveritySerious,
                count: seriousCount,
                selected: _filter == 'serious',
                onSelected: (_) => setState(() => _filter = 'serious'),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.guardSeverityNormal,
                count: normalCount,
                selected: _filter == 'normal',
                onSelected: (_) => setState(() => _filter = 'normal'),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.guardStatusOpen,
                count: openCount,
                selected: _filter == 'open',
                onSelected: (_) => setState(() => _filter = 'open'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.incidents.isEmpty)
          AppCard(child: Text(l10n.guardIncidentEmpty))
        else if (visible.isEmpty)
          AppFilterEmptyState(
            title: l10n.guardIncidentFilterEmptyTitle,
            message: l10n.guardIncidentFilterEmptyMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: () => setState(() => _filter = 'all'),
          )
        else
          for (final incident in visible) ...[
            _IncidentCard(incident: incident, busy: state.isSubmitting || state.unknownOutcome, bloc: bloc),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _IncidentCard extends StatelessWidget {
  const _IncidentCard({required this.incident, required this.busy, required this.bloc});

  final GuardIncident incident;
  final bool busy;
  final GuardSafetyBloc bloc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categoryLabel = guardIncidentCategories[incident.category] ?? incident.category;
    final (statusLabel, statusTone) = switch (incident.status) {
      'open' => (l10n.guardStatusNew, StatusTone.warning),
      'in_progress' => (l10n.guardStatusInProgress, StatusTone.info),
      'handed_over' => (l10n.guardStatusHandedOver, StatusTone.primary),
      'closed' => (l10n.guardStatusClosed, StatusTone.success),
      _ => (incident.status, StatusTone.neutral),
    };
    final (sevLabel, sevTone) = switch (incident.severity) {
      'emergency' => (l10n.guardSeverityEmergency, StatusTone.danger),
      'serious' => (l10n.guardSeveritySerious, StatusTone.warning),
      _ => (l10n.guardSeverityNormal, StatusTone.neutral),
    };

    return AppCard(
      onTap: () => showGuardIncidentDetailSheet(
        context,
        incident: incident,
        busy: busy,
        onUpdateStatus: (nextStatus, note) => bloc.add(
          GuardIncidentStatusUpdated(
            incidentId: incident.id,
            currentStatus: incident.status,
            nextStatus: nextStatus,
            resolutionNote: note,
          ),
        ),
      ),
      semanticLabel: l10n.guardIncidentDetailSemantic(categoryLabel, incident.location),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('$categoryLabel · ${incident.location}', style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (incident.effectiveReportedAt != null) Formatters.dateTime(incident.effectiveReportedAt),
                if (incident.reportedByName.isNotEmpty) incident.reportedByName,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppStatusChip(label: sevLabel, tone: sevTone, dense: true),
          const SizedBox(height: AppSpacing.xs),
          Text(incident.description, style: theme.textTheme.bodyMedium),
          if (incident.actionTaken.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.guardIncidentActionTakenPrefix(incident.actionTaken),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (incident.resolutionNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.guardResolutionNotePrefix(incident.resolutionNote), style: theme.textTheme.bodySmall),
          ],
          if (incident.managementNotes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: context.semantic.infoContainer.withValues(alpha: 0.55),
                borderRadius: AppRadius.input,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.guardBoardDirectivesHeading,
                    style: theme.textTheme.labelMedium?.copyWith(color: context.semantic.info),
                  ),
                  for (final m in incident.managementNotes)
                    Text('• ${m.authorName}: ${m.note}', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (incident.canGuardUpdate)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (incident.isOpen)
                  AppButton(
                    label: l10n.guardStatusInProgress,
                    icon: Icons.play_arrow_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: busy,
                    onPressed: busy ? null : () => _promptAndUpdate(context, GuardIncidentUpdateStatus.inProgress),
                  ),
                AppButton(
                  label: l10n.guardIncidentActionHandOver,
                  icon: Icons.forward_to_inbox_rounded,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  loading: busy,
                  onPressed: busy ? null : () => _promptAndUpdate(context, GuardIncidentUpdateStatus.handedOver),
                ),
              ],
            )
          else
            Text(
              incident.isHandedOver ? l10n.guardIncidentLockedHandedOver : l10n.guardIncidentLockedClosed,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }

  Future<void> _promptAndUpdate(BuildContext context, GuardIncidentUpdateStatus nextStatus) async {
    final l10n = context.l10n;
    final note = await showAppReasonDialog(
      context,
      title: l10n.guardIncidentUpdateTitle(nextStatus.label),
      label: l10n.guardIncidentResolutionNoteLabel,
      confirmLabel: l10n.guardUpdateBtn,
      required: false,
    );
    if (note == null || !context.mounted) return;
    bloc.add(
      GuardIncidentStatusUpdated(
        incidentId: incident.id,
        currentStatus: incident.status,
        nextStatus: nextStatus,
        resolutionNote: note,
      ),
    );
  }
}
