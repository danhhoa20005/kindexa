import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../domain/entities/principal_dashboard_entities.dart';

/// Thẻ hero tổng quan đầu trang chủ Ban Giám hiệu (`PR01`).
class PrincipalHomeHeroCard extends StatelessWidget {
  const PrincipalHomeHeroCard({super.key, required this.summary, required this.isVicePrincipal, required this.onTap});

  final ExecutiveSummary summary;
  final bool isVicePrincipal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final st = summary.students;
    final colors = context.semantic;
    final ink = colors.success;
    final background = Color.lerp(theme.colorScheme.surface, colors.successContainer, 0.78)!;
    final rate = st.todayAttendanceRate;
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 19;
    final showRate = st.totalEnrolled > 0;
    final percentage = Text(
      '$rate%',
      style: theme.textTheme.titleMedium?.copyWith(color: ink, fontWeight: FontWeight.w900),
    );
    return AppCard(
      onTap: onTap,
      elevated3d: true,
      color: background,
      borderColor: Color.lerp(background, ink, 0.22),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppReadableText(
                      l10n.prinKpiTodayAttendance.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    LucianRollingMetric(
                      value: l10n.prinRatioChildren(st.attendedToday, st.totalEnrolled),
                      maxLines: 3,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (showRate && largeText) percentage,
                  ],
                ),
              ),
              if (showRate && !largeText) ...[
                const SizedBox(width: AppSpacing.xs),
                SizedBox.square(
                  dimension: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: ExcludeSemantics(
                          child: CircularProgressIndicator(
                            value: (rate / 100).clamp(0.0, 1.0),
                            strokeCap: StrokeCap.round,
                            strokeWidth: 6,
                            color: ink,
                            backgroundColor: ink.withValues(alpha: 0.13),
                          ),
                        ),
                      ),
                      percentage,
                    ],
                  ),
                ),
              ],
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.chevron_right_rounded, color: ink),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppReadableText(
            isVicePrincipal
                ? l10n.prinHeroVpSubtitle(
                    st.classesCompletedAttendance,
                    st.totalClassrooms,
                    summary.boarding.activeMenuName,
                  )
                : l10n.prinAttendanceMeterSubtitle(st.classesCompletedAttendance, st.totalClassrooms, st.pickedUpToday),
            style: theme.textTheme.bodyMedium?.copyWith(color: ink, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Dải 3 chỉ số nổi bật ngay dưới thẻ hero trang chủ Ban Giám hiệu.
class PrincipalHomeStatStrip extends StatelessWidget {
  const PrincipalHomeStatStrip({
    super.key,
    required this.summary,
    required this.isVicePrincipal,
    required this.pendingTotal,
    required this.onOpenAttendance,
    required this.onOpenApprovals,
    required this.onOpenFinance,
    required this.onOpenKitchen,
  });

  final ExecutiveSummary summary;
  final bool isVicePrincipal;
  final int pendingTotal;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenFinance;
  final VoidCallback onOpenKitchen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final st = summary.students;
    final fin = summary.finance;
    final boarding = summary.boarding;

    return HnStatStrip(
      items: [
        HnStatItem(
          label: l10n.guardStatusWaitingPickup,
          value: '${st.atSchoolWaitingPickup}',
          accentColor: sem.success,
          onTap: onOpenAttendance,
        ),
        HnStatItem(
          label: l10n.statusPending,
          value: '$pendingTotal',
          accentColor: pendingTotal > 0 ? sem.warning : sem.info,
          onTap: onOpenApprovals,
        ),
        if (!isVicePrincipal && fin != null)
          HnStatItem(
            label: l10n.prinStatCollected,
            value: '${fin.collectionRate}%',
            accentColor: Theme.of(context).colorScheme.primary,
            onTap: onOpenFinance,
          )
        else
          HnStatItem(
            label: l10n.prinReportTabServings,
            value: '${boarding.cookedMealsToday}/${boarding.plannedMealsToday}',
            accentColor: sem.info,
            onTap: onOpenKitchen,
          ),
      ],
    );
  }
}
