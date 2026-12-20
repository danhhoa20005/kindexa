import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';
import 'app_readable_text.dart';
import 'lucian_rolling_metric.dart';

/// Tông màu dịu cho thẻ tóm tắt trạng thái chính ([HnStatusHeroCard]).
enum HnHeroTone { mint, warm, danger, info }

/// Thẻ trạng thái/tóm tắt chính tông pastel dịu chuẩn bố cục quản lý (`.hero` / `.summary`):
/// tương phản cao Light & Dark, chữ rõ ràng, hỗ trợ linh vật minh họa bên phải tự ẩn ở màn nhỏ.
class HnStatusHeroCard extends StatelessWidget {
  const HnStatusHeroCard({
    super.key,
    required this.eyebrow,
    required this.headline,
    this.headlineWidget,
    this.progress,
    this.subtitle,
    this.badge,
    this.mascotAsset,
    this.trailingSummary,
    this.tone = HnHeroTone.mint,
    this.onTap,
    this.footer,
  });

  final String eyebrow;
  final String headline;
  final Widget? headlineWidget;

  /// Chỉ vẽ khi có mẫu số hợp lệ và phần chữ đã mô tả cùng chỉ số.
  final double? progress;
  final String? subtitle;
  final Widget? badge;
  final String? mascotAsset;
  final Widget? trailingSummary;
  final HnHeroTone tone;
  final VoidCallback? onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sem = context.semantic;
    final (container, ink) = switch (tone) {
      HnHeroTone.mint => (sem.successContainer, sem.success),
      HnHeroTone.warm => (sem.warningContainer, sem.warning),
      HnHeroTone.danger => (sem.dangerContainer, sem.danger),
      HnHeroTone.info => (sem.infoContainer, sem.info),
    };
    final bg = tone == HnHeroTone.danger ? container : Color.lerp(theme.colorScheme.surface, container, 0.78)!;
    final border = Color.lerp(bg, ink, 0.22)!;
    final lip = Color.lerp(bg, ink, 0.25)!;
    final showMascot =
        mascotAsset != null &&
        context.showMascots &&
        MediaQuery.sizeOf(context).width >= 340 &&
        MediaQuery.textScalerOf(context).scale(1) < 1.5;

    final inner = Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.dialog,
        border: Border.all(color: border, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: lip, offset: const Offset(0, AppSizes.borderWidth))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.dialog,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              AppReadableText(
                                eyebrow.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                  fontSize: 12,
                                ),
                              ),
                              ?badge,
                            ],
                          ),
                          const SizedBox(height: 6),
                          headlineWidget ??
                              AppReadableText(
                                headline,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 22,
                                  height: 1.18,
                                  fontWeight: FontWeight.w800,
                                  color: ink,
                                  letterSpacing: -0.45,
                                ),
                                preferSingleLine: true,
                              ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            AppReadableText(
                              subtitle!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                              preferSingleLine: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailingSummary != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: trailingSummary!),
                    ] else if (showMascot) ...[
                      const SizedBox(width: AppSpacing.sm),
                      ExcludeSemantics(
                        child: AppKitImage(asset: mascotAsset!, size: AppSizes.avatarLg + AppSpacing.sm),
                      ),
                    ],
                  ],
                ),
                if (progress case final value?) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: value.clamp(0.0, 1.0),
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(AppSpacing.xs),
                      color: ink,
                      backgroundColor: ink.withValues(alpha: 0.14),
                    ),
                  ),
                ],
                if (footer != null) ...[Divider(height: AppSpacing.xl, color: border), footer!],
              ],
            ),
          ),
        ),
      ),
    );

    return onTap == null ? inner : AppPressScale(onTap: onTap, pressedScale: 0.985, child: inner);
  }
}

/// Dữ liệu một ô chỉ số trong [HnStatStrip].
class HnStatItem {
  const HnStatItem({required this.label, required this.value, this.accentColor, this.onTap});

  final String label;
  final String value;
  final Color? accentColor;
  final VoidCallback? onTap;
}

/// Dải 3 cột chỉ số bằng nhau chuẩn quản lý (`.stats`) dùng **Lucian #098** cuộn số mượt.
class HnStatStrip extends StatelessWidget {
  const HnStatStrip({super.key, required this.items, this.fitPair = false});
  final bool fitPair;

  final List<HnStatItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final hasLongValue = items.any((i) => i.value.length >= 11);
        final fitsPair =
            fitPair &&
            items.length == 2 &&
            items.every((item) {
              final painter = TextPainter(
                text: TextSpan(
                  text: item.value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout();
              final fits =
                  painter.width <=
                  (constraints.maxWidth - AppSpacing.xs) / 2 - 2 * (AppSpacing.xs + AppSizes.borderWidth);
              painter.dispose();
              return fits;
            });
        final compact =
            constraints.maxWidth < 330 ||
            textScale >= 1.35 ||
            (hasLongValue && !fitsPair && constraints.maxWidth < 480);
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.xs),
                _StatTile(item: items[i], theme: theme, scheme: scheme, horizontal: true),
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _StatTile(item: items[i], theme: theme, scheme: scheme, horizontal: false),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item, required this.theme, required this.scheme, required this.horizontal});

  final HnStatItem item;
  final ThemeData theme;
  final ColorScheme scheme;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final valueStyle = theme.textTheme.titleLarge?.copyWith(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      color: item.accentColor ?? scheme.onSurface,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final labelWidget = AppReadableText(
      item.label,
      style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
      preferSingleLine: !horizontal,
    );
    final metric = LucianRollingMetric(value: item.value, maxLines: 2, style: valueStyle);
    final stackCompactVertically =
        horizontal && (MediaQuery.textScalerOf(context).scale(1) >= 1.55 || item.value.length >= 11);

    final accent = item.accentColor;
    final tinted = accent != null && accent != scheme.onSurface;
    return AppCard(
      onTap: item.onTap,
      color: tinted ? Color.lerp(scheme.surface, accent, 0.07) : null,
      borderColor: tinted ? Color.lerp(scheme.surface, accent, 0.18) : null,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      child: stackCompactVertically
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [labelWidget, const SizedBox(height: 2), metric],
            )
          : horizontal
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: labelWidget),
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: metric),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                metric,
                const SizedBox(height: AppSpacing.xxs),
                labelWidget,
              ],
            ),
    );
  }
}
