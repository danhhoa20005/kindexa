import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../bloc/hr_directory_state.dart';

/// Khối thẻ hero tông mint (`HnStatusHeroCard`) + dải 3 chỉ số (`HnStatStrip` · **Lucian #098**) cho Tab 1 HR.
class HrHomeHeroStrip extends StatelessWidget {
  const HrHomeHeroStrip({super.key, required this.state});

  final HrDirectoryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final total = state.employees.length;
    final active = state.activeCount;
    final activePct = total == 0 ? 0 : ((active / total) * 100).round();
    final heroTitleColor = isDark ? AppPalette.darkOnBrandContainer : AppPalette.onBrandContainer;
    final headlineText = l10n.hrOpsHeroActiveHeadline(active, total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatusHeroCard(
          tone: HnHeroTone.mint,
          eyebrow: l10n.hrOpsHeroEyebrow,
          headline: headlineText,
          headlineWidget: LucianRollingMetric(
            value: headlineText,
            maxLines: 3,
            style: theme.textTheme.titleLarge?.copyWith(color: heroTitleColor),
          ),
          progress: total > 0 ? active / total : null,
          subtitle: l10n.hrOpsHeroSubtitle(state.departments.length, state.accounts.length),
          badge: total > 0 ? AppStatusChip(label: '$activePct%', tone: StatusTone.success, dense: true) : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.hrOpsActiveShort, value: '$active', accentColor: sem.success),
            HnStatItem(label: l10n.hrOpsOnLeave, value: '${state.onLeaveCount}', accentColor: sem.warning),
            HnStatItem(
              label: l10n.hrOpsResignedShort,
              value: '${state.resignedCount}',
              accentColor: theme.colorScheme.onSurface,
            ),
          ],
        ),
      ],
    );
  }
}

/// Khối biểu đồ cơ cấu nhân sự chuyên sâu (**Lucian #472** + **Lucian #095**),
/// hiển thị theo nhu cầu bên trong `HnCollapsibleSection` để giữ màn hình đầu gọn nhanh.
class HrHomeAnalyticsSection extends StatelessWidget {
  const HrHomeAnalyticsSection({super.key, required this.state});

  final HrDirectoryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final total = state.employees.length;
    final roleBars = _buildRoleBars(state, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: l10n.hrOpsMeterTitle,
          summaryText: l10n.hrOpsMeterSummary(state.activeCount, total),
          segments: [
            LucianMeterSegment(
              label: l10n.hrOpsActiveShort,
              value: state.activeCount.toDouble(),
              valueText: '${state.activeCount}',
              color: sem.success,
            ),
            LucianMeterSegment(
              label: l10n.hrOpsOnLeave,
              value: state.onLeaveCount.toDouble(),
              valueText: '${state.onLeaveCount}',
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: l10n.hrOpsResignedShort,
              value: state.resignedCount.toDouble(),
              valueText: '${state.resignedCount}',
              color: scheme.surfaceContainerHighest,
              isRemainder: true,
            ),
          ],
        ),
        if (roleBars.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: l10n.hrOpsRoleChartTitle,
            summaryValueText: l10n.hrOpsRoleChartTotal(total),
            summaryDeltaText: l10n.hrOpsRoleChartActive(state.activeCount),
            bars: roleBars,
          ),
        ],
      ],
    );
  }

  static List<LucianBarDatum> _buildRoleBars(HrDirectoryState state, AppLocalizations l10n) {
    if (state.employees.isEmpty) return const [];
    int teachers = 0;
    int kitchen = 0;
    int support = 0;
    int office = 0;
    for (final emp in state.employees) {
      final role = emp.payrollRole.isNotEmpty ? emp.payrollRole : emp.position;
      if (role == 'teacher' || role == 'assistant_teacher') {
        teachers++;
      } else if (role == 'chef' || role == 'head_chef' || role == 'kitchen_helper') {
        kitchen++;
      } else if (role == 'guard' || role == 'security' || role == 'nurse' || role == 'cleaner') {
        support++;
      } else {
        office++;
      }
    }
    final total = state.employees.length;
    String pct(int count) => total == 0 ? '0%' : '${((count / total) * 100).round()}%';

    return [
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarTeachersShort,
        fullLabel: l10n.hrOpsBarTeachersFull,
        value: teachers.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(teachers),
        deltaText: pct(teachers),
      ),
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarKitchenShort,
        fullLabel: l10n.hrOpsBarKitchenFull,
        value: kitchen.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(kitchen),
        deltaText: pct(kitchen),
      ),
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarSupportShort,
        fullLabel: l10n.hrOpsBarSupportFull,
        value: support.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(support),
        deltaText: pct(support),
      ),
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarOfficeShort,
        fullLabel: l10n.hrOpsBarOfficeFull,
        value: office.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(office),
        deltaText: pct(office),
      ),
    ];
  }
}
