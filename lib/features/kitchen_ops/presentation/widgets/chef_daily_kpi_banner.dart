import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';

/// Khối tổng quan suất ăn ngày dùng bộ thẻ quản lý Kindexa (`HnStatusHeroCard`, `HnStatStrip`)
/// kết hợp **Lucian #098** cuộn số, **Lucian #472** tiến độ chia suất và **Lucian #072** cảnh báo điểm danh/dị ứng.
class ChefDailyKpiBanner extends StatelessWidget {
  const ChefDailyKpiBanner({
    super.key,
    required this.state,
    this.onRetryAllergies,
    this.onRetryDaily,
    this.onOpenAllergyDirectory,
    this.onOpenServingsBreakdown,
  });

  final ChefDailyState state;
  final VoidCallback? onRetryAllergies;
  final VoidCallback? onRetryDaily;
  final VoidCallback? onOpenAllergyDirectory;
  final VoidCallback? onOpenServingsBreakdown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final missingClasses = state.servingPlan?.missingAttendanceClasses ?? const <ClassroomServingPlan>[];
    final closing = state.reconciliation?.closing;

    final heroTitleColor = sem.warning;
    final planned = state.totalPlanned;
    final cooked = state.totalCooked;
    final delivered = state.totalDelivered;
    final received = state.totalReceived;
    final inTransit = (delivered - received).clamp(0, planned);
    final waitingDeliver = (cooked - delivered).clamp(0, planned);
    final remainingCook = (planned - cooked).clamp(0, planned);
    final headlineText = l10n.kitchPortionsRatio(cooked, planned);
    final allergyHeroText = state.allergyLoadFailed
        ? l10n.kitchHeroAllergyMissing(state.failedAllergyClassroomNames.length)
        : l10n.kitchAllergyStudentsBadge(state.totalAllergyStudents);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatusHeroCard(
          tone: HnHeroTone.warm,
          eyebrow: l10n.kitchHeroEyebrow,
          headline: headlineText,
          headlineWidget: LucianRollingMetric(
            value: headlineText,
            maxLines: 3,
            style: theme.textTheme.titleLarge?.copyWith(color: heroTitleColor),
          ),
          subtitle: l10n.kitchHeroSubtitle(delivered, received, allergyHeroText),
          badge: AppStatusChip(
            label: state.isClosed ? l10n.kitchStatusClosedBook : l10n.kitchStatusOperating,
            tone: state.isClosed ? StatusTone.success : StatusTone.warning,
            dense: true,
          ),
        ),
        if (state.writeRecoveryFailure != null) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            icon: Icons.help_outline_rounded,
            title: l10n.errorTimeoutMutation,
            message: failureMessage(l10n, state.writeRecoveryFailure!),
            dismissible: false,
            action: onRetryDaily == null
                ? null
                : AppButton(
                    label: l10n.kitchRetry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: onRetryDaily,
                  ),
          ),
        ],
        if (state.operationsFailure != null) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            icon: Icons.sync_problem_rounded,
            title: l10n.commonStaleData,
            message: failureMessage(l10n, state.operationsFailure!),
            action: onRetryDaily == null
                ? null
                : AppButton(
                    label: l10n.kitchRetry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: onRetryDaily,
                  ),
          ),
        ],
        if (state.allergyLoadFailed) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.gpp_maybe_rounded,
            title: l10n.kitchAllergyFailTitle(state.failedAllergyClassroomNames.length),
            message: l10n.kitchAllergyFailMessage(
              state.failedAllergyClassroomNames.length,
              state.failedAllergyClassroomNames.join(', '),
            ),
            action: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (onRetryAllergies != null)
                  AppButton(
                    label: l10n.kitchRetry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.danger,
                    expand: false,
                    onPressed: onRetryAllergies,
                  ),
                if (onOpenAllergyDirectory != null)
                  AppButton(
                    label: l10n.kitchQuickAllergyDirectory,
                    icon: Icons.no_meals_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: onOpenAllergyDirectory,
                  ),
              ],
            ),
          ),
        ],
        if (state.totalAllergyStudents > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.no_meals_rounded,
            title: l10n.kitchAllergyNoticeTitle(state.totalAllergyStudents),
            message: l10n.kitchAllergyNoticeMessage,
            action: onOpenAllergyDirectory == null
                ? null
                : AppButton(
                    label: l10n.kitchOpenAllergyDirectoryBtn,
                    icon: Icons.search_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: onOpenAllergyDirectory,
                  ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.kitchStatConfirmedAtt,
              value: '${state.confirmedServings}',
              accentColor: sem.success,
            ),
            HnStatItem(label: l10n.kitchStatProjected, value: '${state.projectedServings}', accentColor: sem.warning),
            HnStatItem(label: l10n.kitchStatCooked, value: '$cooked', accentColor: sem.info),
          ],
        ),
        if (onOpenServingsBreakdown != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
              onPressed: onOpenServingsBreakdown,
              icon: const Icon(Icons.table_chart_outlined, size: 18),
              label: Text(l10n.kitchServingsTableBtn),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        LucianSegmentedMeter(
          title: l10n.kitchMeterTitle,
          summaryText: l10n.kitchMeterSummary(received, planned),
          subtitle: _meterSubtitle(l10n, state),
          segments: [
            LucianMeterSegment(
              label: l10n.kitchMeterReceived,
              value: received.toDouble(),
              valueText: '$received',
              color: sem.success,
            ),
            LucianMeterSegment(
              label: l10n.kitchMeterInTransit,
              value: inTransit.toDouble(),
              valueText: '$inTransit',
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: l10n.kitchMeterWaitingDeliver,
              value: waitingDeliver.toDouble(),
              valueText: '$waitingDeliver',
              color: sem.info,
            ),
            LucianMeterSegment(
              label: l10n.kitchFilterNotCooked,
              value: remainingCook.toDouble(),
              valueText: '$remainingCook',
              color: scheme.surfaceContainerHighest,
              isRemainder: true,
            ),
          ],
        ),
        if (closing != null) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.success,
            title: l10n.kitchClosedBannerTitle,
            message:
                '${closing.closedAt != null ? l10n.kitchClosedAtPrefix(Formatters.dateTime(closing.closedAt)) : ''}'
                '${l10n.kitchClosedCounts(closing.leftoverCookedCount, closing.disposedCookedCount)}'
                '${closing.note.isNotEmpty ? ' · ${closing.note}' : ''}',
          ),
        ],
        if (missingClasses.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: l10n.kitchMissingAttTitle(missingClasses.length, state.servingPlan?.totalUnmarkedStudents ?? 0),
            message: missingClasses.map((c) => l10n.kitchMissingAttClassItem(c.className, c.unmarkedCount)).join(' · '),
            details: l10n.kitchMissingAttDetails,
            detailsLabel: l10n.kitchMissingAttDetailsLabel,
          ),
        ],
      ],
    );
  }

  static String _meterSubtitle(AppLocalizations l10n, ChefDailyState state) {
    if (state.allergyLoadFailed) {
      return l10n.kitchMeterAllergyFailed(state.failedAllergyClassroomNames.length);
    }
    if (state.totalAllergyStudents > 0) {
      return l10n.kitchMeterAllergyPresent(state.totalAllergyStudents);
    }
    return l10n.kitchMeterAllergyNone;
  }
}
