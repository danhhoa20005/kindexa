import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Khung chung dạng thẻ quản lý trắng cho từng section độc lập trên trang chủ: skeleton/lỗi/rỗng/dữ liệu.
class HomeSectionCard<T> extends StatelessWidget {
  const HomeSectionCard({
    super.key,
    required this.title,
    required this.icon,
    this.imageAsset,
    required this.section,
    required this.emptyText,
    required this.onRetry,
    required this.builder,
    this.tone,
    this.onTap,
    this.emptyBuilder,
  });

  final String title;
  final IconData icon;
  final String? imageAsset;
  final ActivityTone? tone;
  final HomeSectionState<T> section;
  final String emptyText;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onTap;
  final WidgetBuilder? emptyBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final podBg = tone?.container ?? scheme.primaryContainer;
    final podFg = tone?.foreground ?? scheme.onPrimaryContainer;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);

    final Widget content = switch (section.status) {
      LoadStatus.initial || LoadStatus.loading => const KeyedSubtree(
        key: ValueKey('loading'),
        child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
      ),
      LoadStatus.failure when section.failure != null => KeyedSubtree(
        key: const ValueKey('error'),
        child: AppErrorState(failure: section.failure!, onRetry: onRetry, compact: true),
      ),
      LoadStatus.empty => KeyedSubtree(
        key: const ValueKey('empty'),
        child: emptyBuilder?.call(context) ?? Text(emptyText, style: muted),
      ),
      _ when section.data != null => KeyedSubtree(
        key: const ValueKey('content'),
        child: builder(context, section.data as T),
      ),
      _ => KeyedSubtree(
        key: const ValueKey('empty'),
        child: Text(emptyText, style: muted),
      ),
    };

    return AppCard(
      onTap: section.status == LoadStatus.failure ? null : onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (imageAsset != null)
                HnIconPod(
                  asset: imageAsset!,
                  tintContainer: podBg,
                  tintForeground: podFg,
                  size: 38,
                  iconSize: 23,
                  borderRadius: 12,
                  elevated: false,
                  fallbackIcon: icon,
                )
              else
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: podBg, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, size: 19, color: podFg),
                ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              if (onTap != null) Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant, size: 20),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (section.status != LoadStatus.failure && section.failure != null) ...[
            LucianInlineAlert(
              title: context.l10n.parentHomeUnverifiedBadge,
              message: context.l10n.ptUpSectionRefreshFailed,
              tone: LucianAlertTone.warning,
              action: TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(context.l10n.commonRetry),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          LucianSectionSwitcher(child: content),
        ],
      ),
    );
  }
}

/// Thực đơn hôm nay dạng thẻ nhóm gọn gàng.
class MenuHomeSection extends StatelessWidget {
  const MenuHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<TodayMenuSummary> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = section.data;
    if (section.status.hasContent && data != null && data.hasDishes) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: l10n.parentHomeMenuTitle,
            actionLabel: l10n.commonSeeAll,
            onAction: onTap,
            topPadding: 0,
          ),
          if (section.failure != null) ...[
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
          HnGroupedCard(
            children: [
              if (data.breakfast.isNotEmpty)
                HnGroupedRow(
                  title: l10n.parentHomeMenuBreakfast,
                  subtitle: data.breakfast,
                  imageAsset: HoaNangKitAssets.stickerSun,
                  icon: Icons.wb_sunny_outlined,
                  tintContainer: Theme.of(context).colorScheme.primaryContainer,
                  tintForeground: Theme.of(context).colorScheme.onPrimaryContainer,
                  onTap: onTap,
                ),
              if (data.lunch.isNotEmpty)
                HnGroupedRow(
                  title: l10n.parentHomeMenuLunch,
                  subtitle: data.lunch,
                  imageAsset: HoaNangKitAssets.moduleMeal,
                  icon: Icons.restaurant_rounded,
                  tintContainer: Theme.of(context).colorScheme.primaryContainer,
                  tintForeground: Theme.of(context).colorScheme.onPrimaryContainer,
                  trailing: data.totalCalories > 0
                      ? AppStatusChip(
                          label: l10n.parentHomeMenuCalories(data.totalCalories),
                          tone: StatusTone.primary,
                          dense: true,
                        )
                      : null,
                  onTap: onTap,
                ),
              if (data.afternoonSnack.isNotEmpty)
                HnGroupedRow(
                  title: l10n.parentHomeMenuSnack,
                  subtitle: data.afternoonSnack,
                  imageAsset: HoaNangKitAssets.stickerStar,
                  icon: Icons.bakery_dining_outlined,
                  tintContainer: Theme.of(context).colorScheme.primaryContainer,
                  tintForeground: Theme.of(context).colorScheme.onPrimaryContainer,
                  onTap: onTap,
                ),
              if (data.dinner.isNotEmpty)
                HnGroupedRow(
                  title: l10n.parentHomeMenuDinner,
                  subtitle: data.dinner,
                  icon: Icons.nights_stay_outlined,
                  tintContainer: Theme.of(context).colorScheme.primaryContainer,
                  tintForeground: Theme.of(context).colorScheme.onPrimaryContainer,
                  onTap: onTap,
                ),
            ],
          ),
        ],
      );
    }

    final emptyLabel = (data == null || !data.isWeekPublished)
        ? l10n.rdNutrMenuUnpublishedTitle
        : l10n.parentHomeMenuEmpty;
    final isCleanEmpty =
        section.failure == null &&
        (section.status == LoadStatus.empty || (section.status.hasContent && (data == null || !data.hasDishes)));
    if (isCleanEmpty) {
      final scheme = Theme.of(context).colorScheme;
      return HnGroupedCard(
        children: [
          HnGroupedRow(
            title: l10n.parentHomeMenuTitle,
            subtitle: emptyLabel,
            imageAsset: HoaNangKitAssets.moduleMeal,
            icon: Icons.restaurant_rounded,
            tintContainer: scheme.primaryContainer,
            tintForeground: scheme.onPrimaryContainer,
            onTap: onTap,
          ),
        ],
      );
    }
    return HomeSectionCard<TodayMenuSummary>(
      title: l10n.parentHomeMenuTitle,
      icon: Icons.restaurant_rounded,
      imageAsset: HoaNangKitAssets.moduleMeal,
      section: section,
      emptyText: emptyLabel,
      onTap: onTap,
      onRetry: onRetry,
      builder: (context, menu) {
        if (!menu.hasDishes) {
          final theme = Theme.of(context);
          return Text(
            menu.isWeekPublished ? l10n.parentHomeMenuEmpty : l10n.rdNutrMenuUnpublishedTitle,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (menu.breakfast.isNotEmpty) _SummaryLine(label: l10n.parentHomeMenuBreakfast, value: menu.breakfast),
            if (menu.lunch.isNotEmpty) _SummaryLine(label: l10n.parentHomeMenuLunch, value: menu.lunch),
            if (menu.afternoonSnack.isNotEmpty)
              _SummaryLine(label: l10n.parentHomeMenuSnack, value: menu.afternoonSnack),
          ],
        );
      },
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Text.rich(
        TextSpan(
          style: theme.textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
