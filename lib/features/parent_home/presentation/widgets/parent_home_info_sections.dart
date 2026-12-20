import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_rolling_banner.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';
import 'parent_home_daily_sections.dart';

/// (d) Học phí cần đóng — CHỈ ĐỌC, tuyệt đối không có nút thanh toán hay mascot cạnh tiền nợ (Spec §11.5).
class TuitionHomeSection extends StatelessWidget {
  const TuitionHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<TuitionDueSummary> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return HomeSectionCard<TuitionDueSummary>(
      title: l10n.parentHomeTuitionTitle,
      icon: Icons.receipt_long_rounded,
      imageAsset: HoaNangKitAssets.moduleFees,
      section: section,
      emptyText: l10n.parentHomeTuitionEmpty,
      onTap: onTap,
      onRetry: onRetry,
      builder: (context, data) {
        if (!data.hasDue) {
          return AppStatusChip(
            label: l10n.parentHomeTuitionAllPaid,
            tone: StatusTone.success,
            icon: Icons.check_circle_outline,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Formatters.money(data.totalRemaining, locale),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 25,
                height: 32 / 25,
                fontWeight: FontWeight.w800,
                color: context.tactile.actionStrong,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.parentHomeTuitionUnpaidCount(data.unpaidCount), style: theme.textTheme.bodyMedium),
            if (data.nearestDueDate != null)
              Text(
                l10n.parentHomeTuitionNearestDue(Formatters.date(data.nearestDueDate, locale)),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        );
      },
    );
  }
}

/// (e) Thông báo lớp/trường nổi bật dùng dải cuộn **Lucian #073** (`autoRotate: false`, an toàn `pumpAndSettle`).
class AnnouncementsHomeSection extends StatelessWidget {
  const AnnouncementsHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<List<HomeAnnouncementItem>> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    final width = MediaQuery.sizeOf(context).width.round();
    final textScale = MediaQuery.textScalerOf(context).scale(1).toStringAsFixed(1);
    final layoutKey = '$width-$textScale-${Localizations.localeOf(context).languageCode}';

    final Widget body = switch (section.status) {
      LoadStatus.initial || LoadStatus.loading => const KeyedSubtree(
        key: ValueKey('loading'),
        child: AppCard(child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 1)),
      ),
      LoadStatus.failure when section.failure != null => KeyedSubtree(
        key: const ValueKey('error'),
        child: AppCard(
          child: AppErrorState(failure: section.failure!, onRetry: onRetry, compact: true),
        ),
      ),
      LoadStatus.empty => KeyedSubtree(
        key: const ValueKey('empty'),
        child: AppCard(
          onTap: onTap,
          child: Text(l10n.parentHomeAnnouncementsEmpty, style: muted),
        ),
      ),
      _ when section.data != null && section.data!.isNotEmpty => KeyedSubtree(
        key: const ValueKey('content'),
        child: LucianRollingBanner(
          key: ValueKey('hn-banner-$layoutKey'),
          autoRotate: false,
          dismissible: true,
          onTapAll: onTap,
          messages: [
            for (final item in section.data!)
              LucianBannerMessage(
                title: item.title,
                subtitle: item.content,
                tag: item.className.isNotEmpty ? item.className : l10n.commonNewTag,
                onTap: onTap,
              ),
          ],
        ),
      ),
      _ => KeyedSubtree(
        key: const ValueKey('empty'),
        child: AppCard(
          onTap: onTap,
          child: Text(l10n.parentHomeAnnouncementsEmpty, style: muted),
        ),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: l10n.parentHomeAnnouncementsTitle,
          actionLabel: l10n.commonSeeAll,
          onAction: onTap,
          topPadding: AppSpacing.md,
        ),
        if (section.status != LoadStatus.failure && section.failure != null) ...[
          LucianInlineAlert(
            title: l10n.parentHomeUnverifiedBadge,
            message: l10n.ptUpSectionRefreshFailed,
            tone: LucianAlertTone.warning,
            action: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(l10n.commonRetry),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        LucianSectionSwitcher(child: body),
      ],
    );
  }
}
