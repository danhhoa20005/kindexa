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
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';
import 'chef_reconciliation_review_section.dart';
import 'chef_serving_action_sheets.dart';

/// Khối checklist tiến độ phục vụ suất ăn ngày (**Lucian #014**), tách bạch với kiểm thực ATTP 3 bước.
class ChefHomeChecklistSection extends StatelessWidget {
  const ChefHomeChecklistSection({super.key, required this.state, this.onOpenServingsBreakdown});

  final ChefDailyState state;
  final VoidCallback? onOpenServingsBreakdown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final classes = state.servingPlan?.classBreakdown ?? const <ClassroomServingPlan>[];
    final confirmedClasses = state.servingPlan?.confirmedClassCount ?? 0;
    final attendanceDone = classes.isNotEmpty && (state.servingPlan?.missingAttendanceClasses.isEmpty ?? true);
    final cookedDone = state.totalPlanned > 0 && state.totalCooked >= state.totalPlanned;
    final deliveredDone = state.totalPlanned > 0 && state.totalDelivered >= state.totalPlanned;

    return LucianChecklistCard(
      title: l10n.kitchChecklistTitle,
      subtitle: l10n.kitchChecklistSubtitle,
      allDoneSubtitle: l10n.kitchChecklistAllDone,
      items: [
        LucianChecklistItem(
          id: 'step-1',
          title: l10n.kitchChecklistStep1Title,
          subtitle: attendanceDone
              ? l10n.kitchChecklistStep1Done(classes.length)
              : l10n.kitchChecklistStep1Pending(confirmedClasses, classes.length),
          completed: attendanceDone,
          tag: l10n.kitchChecklistStep1Tag,
          tagColor: sem.info,
          onTap: onOpenServingsBreakdown,
        ),
        LucianChecklistItem(
          id: 'step-2',
          title: l10n.kitchChecklistStep2Title,
          subtitle: l10n.kitchChecklistStep2Sub(state.totalCooked, state.totalPlanned),
          completed: cookedDone,
          tag: l10n.kitchChecklistStep2Tag,
          tagColor: sem.warning,
          onTap: onOpenServingsBreakdown,
        ),
        LucianChecklistItem(
          id: 'step-3',
          title: l10n.kitchChecklistStep3Title,
          subtitle: l10n.kitchChecklistStep3Sub(state.totalDelivered, state.totalPlanned, state.totalReceived),
          completed: deliveredDone || state.isClosed,
          tag: l10n.kitchChecklistStep3Tag,
          tagColor: sem.success,
          onTap: onOpenServingsBreakdown,
        ),
      ],
    );
  }
}

/// Thẻ chốt đối soát suất ăn cuối ngày (kèm bảng rà soát chênh lệch `CH10` thu gọn theo nhu cầu & khóa RBAC cho phụ bếp).
class ChefReconciliationFooterCard extends StatelessWidget {
  const ChefReconciliationFooterCard({
    super.key,
    required this.report,
    required this.isKitchenHelper,
    required this.isToday,
    required this.busy,
  });

  final KitchenReconciliationReport report;
  final bool isKitchenHelper;
  final bool isToday;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final bloc = context.read<ChefDailyBloc>();
    final closing = report.closing;
    final hasReviewTables = report.rows.isNotEmpty || report.safety.isNotEmpty || report.stockMovements.isNotEmpty;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.kitchReconciliationTitle, style: theme.textTheme.titleMedium),
            trailing: AppStatusChip(
              label: report.isClosed
                  ? l10n.kitchReconciliationStatusClosed
                  : (report.canClose ? l10n.kitchReconciliationStatusReady : l10n.kitchReconciliationStatusBlocked),
              tone: report.isClosed ? StatusTone.success : (report.canClose ? StatusTone.info : StatusTone.warning),
              dense: true,
            ),
          ),
          if (!report.isClosed && report.blockers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            for (final b in report.blockers)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 16, color: semantic.warning),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(b, style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning)),
                    ),
                  ],
                ),
              ),
          ],
          if (hasReviewTables) ...[
            const SizedBox(height: AppSpacing.sm),
            HnCollapsibleSection(
              key: const ValueKey('chef_reconciliation_detail_collapsible'),
              icon: Icons.table_chart_outlined,
              title: l10n.mobileReconciliationDetailTitle,
              badgeText: '${report.totalCooked}/${report.totalPlanned}',
              child: ChefReconciliationReviewSection(report: report),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (report.isClosed)
            Text(
              closing?.closedAt != null
                  ? l10n.kitchReconciliationClosedAtMsg(
                      Formatters.dateKeyDisplay(report.dateKey),
                      Formatters.dateTime(closing!.closedAt),
                    )
                  : l10n.kitchReconciliationClosedMsg(Formatters.dateKeyDisplay(report.dateKey)),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.success),
            )
          else if (isKitchenHelper)
            Text(
              l10n.kitchReconciliationHeadChefOnly,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            AppButton(
              label: l10n.kitchReconciliationCloseAction,
              icon: Icons.lock_outline_rounded,
              loading: busy,
              onPressed: (!isToday || !report.canClose || busy)
                  ? null
                  : () => showCloseReconciliationSheet(context, bloc: bloc, report: report),
            ),
        ],
      ),
    );
  }
}
