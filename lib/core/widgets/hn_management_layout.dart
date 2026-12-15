import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/app_svg.dart';
import '../assets/hoa_nang_kit_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_card.dart';
import 'app_readable_text.dart';

export 'hn_status_cards.dart';

/// Nút biểu tượng tròn `38×38` chuẩn top bar Facebook × Duolingo (vùng chạm `48×48dp` chuẩn WCAG):
/// đồng bộ kích thước, nền `surfaceSubtle` và viền `1.5dp` với `LucianBellButton` trên mọi vai trò.
class HnTopBarIconButton extends StatelessWidget {
  const HnTopBarIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.semanticLabel,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final isDark = theme.brightness == Brightness.dark;
    final bg = active ? scheme.secondaryContainer : (isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle);
    final fg = active ? scheme.onSecondaryContainer : scheme.onSurface;
    final border = active ? (isDark ? AppPalette.darkActionStrong : AppPalette.macawBlue) : tactile.outlineSubtle;

    return Semantics(
      button: true,
      label: semanticLabel ?? tooltip,
      child: AppPressScale(
        onTap: onTap,
        pressedScale: 0.92,
        child: Tooltip(
          message: tooltip,
          child: InkResponse(
            onTap: () {
              AppHaptics.selection();
              onTap();
            },
            radius: 24,
            child: SizedBox(
              width: AppSizes.minTouch,
              height: AppSizes.minTouch,
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: Icon(icon, size: 20, color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Thanh đầu trang ghim cố định chuẩn **Facebook × Duolingo** (`50dp` gọn gàng, tối ưu không gian):
/// nền Snow/Night phẳng có viền đáy mảnh `1.5dp`, logo thương hiệu (hoặc tiêu đề trang) bên trái
/// và cụm nút hành động tròn gọn bên phải luôn cố định khi cuộn nội dung.
class HnManagementTopBar extends StatelessWidget {
  const HnManagementTopBar({
    super.key,
    this.title = 'Kindexa',
    this.showBrandLogo = true,
    this.leading,
    this.actions = const [],
    this.padding,
  });

  final String title;
  final bool showBrandLogo;
  final Widget? leading;
  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: tactile.outlineSubtle, width: 1.5)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: gutter),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.headerMinHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.xs)],
                  if (showBrandLogo) ...[
                    ExcludeSemantics(
                      child: ClipOval(
                        child: SizedBox.square(
                          dimension: 28,
                          child: Transform.scale(
                            scale: 1.38,
                            child: const AppKitImage(asset: HoaNangKitAssets.glassAppIconTransparent, size: 28),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Expanded(
                    child: AppReadableText(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: showBrandLogo ? 20 : 19,
                        fontWeight: FontWeight.w800,
                        color: showBrandLogo ? scheme.primary : scheme.onSurface,
                        letterSpacing: -0.45,
                      ),
                      preferSingleLine: true,
                    ),
                  ),
                  for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(width: 2), actions[i]],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khối tiêu đề trang tối ưu chiều cao di động (`.greet` / `.page-heading`):
/// giữ đủ ngữ cảnh ngày/vai trò/trường học trong 1 khối gọn gàng để nhường tối đa không gian cho thẻ nội dung.
class HnPageHeading extends StatelessWidget {
  const HnPageHeading({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final titleCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null && eyebrow!.trim().isNotEmpty)
          AppReadableText(
            eyebrow!.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              fontSize: 12,
              height: 1.2,
            ),
            preferSingleLine: true,
          ),
        if (eyebrow != null && eyebrow!.trim().isNotEmpty) const SizedBox(height: 2),
        Semantics(
          header: true,
          child: AppReadableText(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 20,
              height: 1.18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
            preferSingleLine: true,
          ),
        ),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          AppReadableText(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5, color: scheme.onSurfaceVariant, height: 1.28),
            preferSingleLine: false,
          ),
        ],
      ],
    );

    return Padding(
      padding: padding,
      child: trailing == null
          ? titleCol
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: titleCol),
                const SizedBox(width: AppSpacing.xs),
                trailing!,
              ],
            ),
    );
  }
}

/// Thẻ chọn ngữ cảnh gọn gàng ngay dưới tiêu đề (`.context-card`):
/// chọn bé, chọn lớp, chọn kỳ hoặc vai trò với avatar/icon trái và mũi tên chuyển đổi bên phải.
class HnContextSelectorCard extends StatelessWidget {
  const HnContextSelectorCard({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      semanticLabel: semanticLabel ?? title,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.sm),
      child: Row(
        children: [
          leading,
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppReadableText(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  preferSingleLine: true,
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  AppReadableText(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    preferSingleLine: false,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.xs),
            trailing!,
          ] else if (onTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.keyboard_arrow_down_rounded, color: scheme.onSurfaceVariant, size: 22),
          ],
        ],
      ),
    );
  }
}
