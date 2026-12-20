import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Thẻ trạng thái đến trường vs bàn giao đã xác minh trên Hero phụ huynh (`P-02`).
///
/// SECURITY / HONESTY:
/// - Chỉ hiển thị `"Đã đón về"` (`ptUpHandoverConfirmedTitle`) khi `todayPickup.data?.status == 'confirmed'`
///   HOẶC `attendance.data?.checkOutTime != null`.
/// - TUYỆT ĐỐI không suy diễn `"Đã đón về"` từ lịch đón dự kiến (`status == 'scheduled'`).
class ParentTodayStatusHero extends StatelessWidget {
  const ParentTodayStatusHero({
    super.key,
    required this.attendance,
    required this.onTap,
    this.todayPickup,
    this.showPickup = false,
    this.onRetry,
    this.onRetryPickup,
  });

  final HomeSectionState<TodayAttendance>? attendance;
  final HomeSectionState<TodayPickupStatus>? todayPickup;
  final bool showPickup;
  final VoidCallback onTap;
  final VoidCallback? onRetry;
  final VoidCallback? onRetryPickup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final status = attendance?.status ?? LoadStatus.initial;

    final Widget child;
    if (status == LoadStatus.loading || status == LoadStatus.initial) {
      child = const KeyedSubtree(
        key: ValueKey('loading'),
        child: AppCard(child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 1)),
      );
    } else if (status == LoadStatus.failure && attendance?.data == null) {
      final failure = attendance?.failure;
      child = KeyedSubtree(
        key: const ValueKey('error'),
        child: Semantics(
          liveRegion: true,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.parentHomeAttendanceTitle,
                        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    AppStatusChip(
                      label: l10n.parentHomeUnverifiedBadge,
                      tone: StatusTone.danger,
                      icon: Icons.error_outline_rounded,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.parentHomeUnverifiedAttendanceTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (failure != null)
                  AppErrorState(failure: failure, onRetry: onRetry ?? onTap, compact: true)
                else ...[
                  Text(
                    l10n.parentHomeUnverifiedAttendanceBody,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    label: l10n.commonRetry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.tonal,
                    expand: false,
                    onPressed: onRetry ?? onTap,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    } else {
      final data = attendance?.data;
      final pickupData = showPickup ? todayPickup?.data : null;
      final pickupFailed = showPickup && todayPickup?.failure != null;
      final attStaleFailed = attendance?.failure != null;

      final isConfirmedHandover = pickupData?.status == 'confirmed' || data?.checkOutTime != null;
      final pres = StatusPresentation.attendance(context, data?.status);
      final checkIn = data?.checkInTime != null ? Formatters.time(data!.checkInTime, locale) : null;
      final checkOut = data?.checkOutTime != null ? Formatters.time(data!.checkOutTime, locale) : null;

      final String headline;
      final String? subtitle;
      final HnHeroTone heroTone;

      if (isConfirmedHandover) {
        headline = l10n.ptUpHandoverConfirmedTitle;
        heroTone = HnHeroTone.mint;
        // Giờ ra về không xác nhận danh tính người trong lịch dự kiến hoặc đã hủy.
        final confirmed = pickupData?.isConfirmed == true ? pickupData : null;
        final picker = confirmed?.pickerName.trim() ?? '';
        final time = confirmed?.confirmedAt;
        final confirmedTime = time == null ? checkOut : Formatters.time(time, locale);
        final handoverLine = picker.isNotEmpty
            ? l10n.ptUpHandoverConfirmedSub(picker, confirmedTime ?? '—')
            : l10n.parentHomeCheckOut(confirmedTime ?? '—');
        subtitle = checkIn != null ? '$handoverLine · ${l10n.parentHomeCheckIn(checkIn)}' : handoverLine;
      } else {
        headline = pres.label;
        subtitle = switch (checkIn) {
          final String ci => l10n.parentHomeCheckIn(ci),
          null =>
            data == null || (data.status?.trim().isEmpty ?? true)
                ? l10n.parentHomeAttendanceEmpty
                : (data.note.isNotEmpty
                      ? data.note
                      : (data.recordedByName.isNotEmpty ? l10n.dailyCareRecordedBy(data.recordedByName) : null)),
        };
        // Mầm non tối giản: Đã đến lớp -> Xanh (mint); Vắng -> Đỏ (danger); Chưa điểm danh -> Trung tính (info).
        heroTone = switch (data?.status) {
          'present' || 'late' => HnHeroTone.mint,
          'absent' || 'absent_permission' || 'absent_no_permission' => HnHeroTone.danger,
          _ => HnHeroTone.info,
        };
      }

      final showScheduledLine =
          !isConfirmedHandover &&
          (data?.status == 'present' || data?.status == 'late') &&
          pickupData?.status == 'scheduled';
      final scheduledPicker = (pickupData?.pickerName.trim().isNotEmpty ?? false)
          ? pickupData!.pickerName.trim()
          : l10n.statusScheduled;
      final scheduledTime = (pickupData?.expectedPickupTime.trim().isNotEmpty ?? false)
          ? pickupData!.expectedPickupTime.trim()
          : '—';

      final sideBySide =
          showScheduledLine &&
          MediaQuery.sizeOf(context).width >= 370 &&
          MediaQuery.textScalerOf(context).scale(16) <= 18 &&
          scheduledPicker.length <= 20;
      final scheduledLabel = l10n.ptUpScheduledPickupSub(scheduledPicker, scheduledTime);
      final methodChips = <Widget>[
        if (data != null && data.isRfidCheckIn)
          AppStatusChip(
            label: l10n.ptUpRfidCheckInBadge,
            tone: StatusTone.info,
            icon: Icons.contactless_rounded,
            dense: true,
          )
        else if (data != null && data.isDeviceCheckIn)
          AppStatusChip(
            label: l10n.ptUpDeviceCheckInBadge,
            tone: StatusTone.info,
            icon: Icons.sensors_rounded,
            dense: true,
          ),
        if (data != null && data.skipAfternoonSnack)
          AppStatusChip(
            label: l10n.ptUpSkipAfternoonSnackBadge,
            tone: StatusTone.warning,
            icon: Icons.no_meals_outlined,
            dense: true,
          ),
      ];
      final footerItems = <Widget>[
        if (methodChips.isNotEmpty) Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xxs, children: methodChips),
        if (showScheduledLine && !sideBySide)
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppReadableText(
                  scheduledLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  preferSingleLine: false,
                ),
              ),
            ],
          ),
        if (data != null && data.note.isNotEmpty && (checkIn != null || isConfirmedHandover))
          AppReadableText(
            data.note,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            preferSingleLine: false,
          ),
        if (pickupFailed) _SubtleHeroWarningRow(message: l10n.ptUpPickupStatusUnverified, onRetry: onRetryPickup),
        if (attStaleFailed) _SubtleHeroWarningRow(message: l10n.ptUpSectionRefreshFailed, onRetry: onRetry),
      ];

      child = KeyedSubtree(
        key: const ValueKey('content'),
        child: HnStatusHeroCard(
          eyebrow: l10n.parentHomeAttendanceTitle,
          badge: sideBySide
              ? null
              : AppSvg(
                  asset: isConfirmedHandover ? AppAssets.featurePickup : AppAssets.featureAttendance,
                  size: 16,
                  fallbackIcon: isConfirmedHandover ? Icons.verified_outlined : pres.icon,
                ),
          trailingSummary: !sideBySide
              ? null
              : Container(
                  padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
                  decoration: BoxDecoration(
                    border: BorderDirectional(start: BorderSide(color: theme.colorScheme.outlineVariant)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.schedule_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(height: AppSpacing.xxs),
                      AppReadableText(
                        scheduledLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                        preferSingleLine: false,
                      ),
                    ],
                  ),
                ),
          headline: headline,
          subtitle: subtitle,
          tone: heroTone,
          mascotAsset: heroTone == HnHeroTone.mint ? HoaNangKitAssets.mascotWave : null,
          onTap: onTap,
          footer: footerItems.isEmpty
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < footerItems.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.xxs),
                      footerItems[i],
                    ],
                  ],
                ),
        ),
      );
    }
    return LucianSectionSwitcher(child: child);
  }
}

class _SubtleHeroWarningRow extends StatelessWidget {
  const _SubtleHeroWarningRow({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sem = context.semantic;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: sem.warning),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (onRetry != null)
            InkWell(
              onTap: onRetry,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      context.l10n.commonRetry,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
