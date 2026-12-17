import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/hoa_nang_kit_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_readable_text.dart';
import 'hn_icon_pod.dart';

/// Thẻ tiêu đề minh họa Kindexa nhỏ gọn dùng cho các màn nghiệp vụ hằng ngày
/// (Sổ bé, Đón trẻ, Thực đơn, Tin nhắn, Thông báo).
///
/// Tự động ẩn linh vật ở bên phải khi màn hình quá hẹp (`< 340dp`) hoặc bật phóng chữ lớn
/// (`>= 1.55x`) để bảo đảm reflow sạch ở mốc `320dp + 200%` và tương phản chữ WCAG AA Light/Dark.
class HnFeatureBanner extends StatelessWidget {
  const HnFeatureBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.mascotAsset,
    this.patternAsset = HoaNangKitAssets.patternFlower,
    this.accentColor = AppPalette.brandGreen,
    this.padding = const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final String mascotAsset;
  final String patternAsset;
  final Color accentColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final outline = Color.lerp(scheme.outlineVariant, accentColor, 0.24)!;
    final showMascot =
        context.showMascots &&
        MediaQuery.sizeOf(context).width >= 340 &&
        MediaQuery.textScalerOf(context).scale(1) < 1.55;

    final startColor = isDark
        ? Color.alphaBlend(accentColor.withValues(alpha: 0.18), scheme.surfaceContainerLow)
        : Color.alphaBlend(accentColor.withValues(alpha: 0.14), scheme.surface);
    final endColor = isDark
        ? Color.alphaBlend(accentColor.withValues(alpha: 0.08), scheme.surfaceContainer)
        : Color.alphaBlend(accentColor.withValues(alpha: 0.05), scheme.surface);
    final podTint = scheme.surface;

    return Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [startColor, endColor],
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: outline, width: AppSizes.borderWidth),
          boxShadow: [BoxShadow(color: outline, offset: const Offset(0, 3))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg - 1),
          child: AppPatternOverlay(
            patternAsset: patternAsset,
            opacity: 0.10,
            scale: 3.4,
            child: Stack(
              children: [
                Positioned(
                  right: -6,
                  bottom: -14,
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: isDark ? 0.14 : 0.24,
                      child: const AppKitImage(
                        asset: HoaNangKitAssets.stickerHills,
                        width: 124,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Row(
                    children: [
                      HnIconPod(
                        asset: iconAsset,
                        tintContainer: podTint,
                        tintForeground: accentColor,
                        size: 40,
                        iconSize: 26,
                        borderRadius: 13,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppReadableText(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                              preferSingleLine: true,
                            ),
                            const SizedBox(height: 2),
                            AppReadableText(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.25),
                              preferSingleLine: false,
                            ),
                          ],
                        ),
                      ),
                      if (showMascot) ...[
                        const SizedBox(width: AppSpacing.xs),
                        ExcludeSemantics(child: AppKitImage(asset: mascotAsset, size: 48)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
