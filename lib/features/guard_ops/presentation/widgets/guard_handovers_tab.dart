import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../bloc/guard_safety_bloc.dart';
import 'guard_safety_sheets.dart';

/// Phân đoạn 2 của Tab 4: Bàn giao ca trực (`GET /guard/handovers`, `POST /guard/handovers`,
/// `PATCH /guard/handovers/:id/accept`) xử lý an toàn DTO rút gọn không có `childrenSnapshot`.
class GuardHandoversTab extends StatelessWidget {
  const GuardHandoversTab({super.key, required this.state, required this.currentUserId});

  final GuardSafetyState state;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardSafetyBloc>();
    final sem = context.semantic;
    final pendingCount = state.handovers.where((h) => !h.isAccepted).length;
    final acceptedCount = state.handovers.where((h) => h.isAccepted).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.guardHandoverStatTotal,
              value: '${state.handovers.length}',
              accentColor: Theme.of(context).colorScheme.primary,
            ),
            HnStatItem(
              label: l10n.guardHandoverStatPending,
              value: '$pendingCount',
              accentColor: pendingCount > 0 ? sem.warning : sem.success,
            ),
            HnStatItem(label: l10n.guardHandoverStatAccepted, value: '$acceptedCount', accentColor: sem.success),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: l10n.guardHandoverSafeProcessTitle,
          message: l10n.guardHandoverSafeProcessMsg,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.guardCreateHandoverBtn,
          icon: Icons.swap_horiz_rounded,
          loading: state.isSubmitting,
          onPressed: (state.isSubmitting || state.unknownOutcome)
              ? null
              : () => showGuardCreateHandoverSheet(context, bloc: bloc, receivers: state.receivers),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.handovers.isEmpty)
          AppCard(child: Text(l10n.guardHandoverEmptyDay))
        else
          for (final handover in state.handovers) ...[
            _HandoverCard(
              handover: handover,
              canAccept: handover.canAcceptBy(currentUserId),
              busy: state.isSubmitting || state.unknownOutcome,
              onAccept: () => showGuardAcceptHandoverSheet(context, bloc: bloc, handover: handover),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _HandoverCard extends StatelessWidget {
  const _HandoverCard({required this.handover, required this.canAccept, required this.busy, required this.onAccept});

  final GuardShiftHandover handover;
  final bool canAccept;
  final bool busy;
  final VoidCallback onAccept;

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
              '${handover.shiftName.label} · ${Formatters.dateKeyDisplay(handover.handoverDate)}',
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Text(
              l10n.guardHandoverFromToLine(handover.handedOverByName, handover.receiverName),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: handover.isAccepted ? l10n.guardHandoverAcceptedChip : l10n.guardHandoverPendingChip,
              tone: handover.isAccepted ? StatusTone.success : StatusTone.warning,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(
                label: l10n.guardHandoverVisitorsRemainingChip(handover.visitorsRemaining),
                tone: handover.visitorsRemaining > 0 ? StatusTone.info : StatusTone.neutral,
                dense: true,
              ),
              AppStatusChip(
                label: l10n.guardHandoverOpenIncidentsChip(handover.openIncidents),
                tone: handover.openIncidents > 0 ? StatusTone.danger : StatusTone.neutral,
                dense: true,
              ),
            ],
          ),
          if (handover.keysAndEquipment.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.guardHandoverEquipmentPrefix(handover.keysAndEquipment), style: theme.textTheme.bodySmall),
          ],
          if (handover.notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.guardNotePrefix(handover.notes), style: theme.textTheme.bodyMedium),
          ],
          if (handover.acceptanceNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.guardHandoverAcceptNotePrefix(handover.acceptanceNote),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (handover.handedOverAt != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              '${l10n.guardHandoverCreatedAt(Formatters.time(handover.handedOverAt))}'
              '${handover.acceptedAt == null ? '' : l10n.guardHandoverAcceptedAtSuffix(Formatters.time(handover.acceptedAt))}',
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (canAccept) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.guardAcceptHandoverBtn,
              icon: Icons.check_circle_outline_rounded,
              loading: busy,
              onPressed: busy ? null : onAccept,
            ),
          ],
        ],
      ),
    );
  }
}
