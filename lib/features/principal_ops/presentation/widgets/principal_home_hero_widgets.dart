import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_status_chip.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final st = summary.students;
    final boarding = summary.boarding;
    final headlineText = l10n.prinHeroAttendanceHeadline(st.todayAttendanceRate, st.attendedToday, st.totalEnrolled);
    final heroTitleColor = isDark ? AppPalette.darkOnBrandContainer : AppPalette.onBrandContainer;

    return HnStatusHeroCard(
      tone: HnHeroTone.mint,
      eyebrow: isVicePrincipal ? l10n.prinHeroVpEyebrow : l10n.prinHeroExecEyebrow,
      headline: headlineText,
      headlineWidget: LucianRollingMetric(
        value: headlineText,
        maxLines: 3,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: heroTitleColor),
      ),
      subtitle: isVicePrincipal
          ? l10n.prinHeroVpSubtitle(st.classesCompletedAttendance, st.totalClassrooms, boarding.activeMenuName)
          : l10n.prinHeroExecSubtitle(st.atSchoolWaitingPickup, st.classesCompletedAttendance, st.totalClassrooms),
      badge: AppStatusChip(dense: true, label: l10n.prinCountClasses(st.totalClassrooms), tone: StatusTone.success),
      onTap: onTap,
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
          label: l10n.prinStatAttendanceRate,
          value: '${st.todayAttendanceRate}%',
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
