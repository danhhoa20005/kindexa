import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import 'facebook_menu_catalog.dart';

/// Dùng một cặp màu nền và chữ cho từng nhóm để icon và nhãn luôn đủ tương phản.
ActivityTone _shortcutTone(BuildContext context, Color accent) {
  final tones = context.activityColors;
  return switch (accent) {
    AppPalette.orange => tones.meal,
    AppPalette.purple => tones.sleep,
    AppPalette.beeDepth => tones.attendance,
    AppPalette.macawBlue || AppPalette.actionStrong => tones.learning,
    AppPalette.cardinalRed => tones.emotion,
    _ => tones.care,
  };
}

/// Tiêu đề nhóm công việc trên màn hình Menu: huy hiệu icon 2D theo mảng nghiệp vụ + tên nhóm + số lượng mục.
class FacebookWorkSectionHeader extends StatelessWidget {
  const FacebookWorkSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.count,
    this.imageAsset,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final int count;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tone = _shortcutTone(context, accentColor);
    final badgeBg = isDark ? AppPalette.darkSurfaceSubtle : tone.container;
    final badgeBorder = Color.lerp(badgeBg, tone.foreground, 0.15)!;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs + 2),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            if (imageAsset != null)
              HnIconPod(
                asset: imageAsset!,
                tintContainer: tone.container,
                tintForeground: tone.foreground,
                size: 30,
                iconSize: 19,
                borderRadius: 9,
                elevated: false,
                fallbackIcon: icon,
              )
            else
              ExcludeSemantics(
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: badgeBorder),
                  ),
                  child: Icon(icon, size: 16, color: isDark ? tone.foreground : AppPalette.ink),
                ),
              ),
            const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: AppReadableText(
                title,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.15),
              ),
            ),
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
                decoration: BoxDecoration(color: tone.container, borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: tone.foreground),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lưới thẻ lối tắt công việc trên [HnCardGrid]:
/// - Khi nhóm có 1 mục duy nhất (ví dụ `Tài chính -> Học phí`): tự dàn thẻ ngang toàn chiều rộng, không để khoảng trống nửa hàng.
/// - Khi nhóm có từ 2 mục trở lên: dàn lưới 2 cột đồng đều chiều cao, tự thu gọn 1 cột ở màn hẹp/chữ 200%.
class FacebookShortcutCardGrid extends StatelessWidget {
  const FacebookShortcutCardGrid({
    super.key,
    required this.items,
    this.initialVisibleCount = 8,
    this.showAll = true,
    this.onToggleShowAll,
  });

  final List<FacebookMenuShortcut> items;
  final int initialVisibleCount;
  final bool showAll;
  final VoidCallback? onToggleShowAll;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final hasOverflow = onToggleShowAll != null && items.length > initialVisibleCount;
    final visibleItems = (hasOverflow && !showAll) ? items.take(initialVisibleCount).toList(growable: false) : items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (visibleItems.length == 1)
          _FacebookShortcutHorizontalCard(item: visibleItems.first)
        else
          HnCardGrid(
            columns: 2,
            compactColumns: 1,
            compactWidth: 290,
            compactTextScale: 1.75,
            spacing: 10,
            runSpacing: 10,
            children: [for (final item in visibleItems) _FacebookShortcutCard(item: item)],
          ),
        if (hasOverflow) ...[
          const SizedBox(height: AppSpacing.xs),
          FacebookMoreButton(
            expanded: showAll,
            hiddenCount: items.length - initialVisibleCount,
            onTap: onToggleShowAll!,
          ),
        ],
      ],
    );
  }
}

class FacebookMoreButton extends StatelessWidget {
  const FacebookMoreButton({super.key, required this.expanded, required this.hiddenCount, required this.onTap});

  final bool expanded;
  final int hiddenCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.buttonRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        expanded ? context.l10n.commonCollapse : context.l10n.settingsMenuSeeMore(hiddenCount),
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: tactile.linkText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Icon(
                      expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: tactile.linkText,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildShortcutPod(ActivityTone tone, FacebookMenuShortcut item) {
  if (item.imageAsset != null) {
    return HnIconPod(
      asset: item.imageAsset!,
      tintContainer: tone.container,
      tintForeground: tone.foreground,
      size: 40,
      iconSize: 25,
      borderRadius: 11,
      elevated: false,
      fallbackIcon: item.icon,
    );
  }
  return ExcludeSemantics(
    child: Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.container,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Color.lerp(tone.container, tone.foreground, 0.18)!),
      ),
      child: Icon(item.icon, size: 21, color: tone.foreground),
    ),
  );
}

class _FacebookShortcutCard extends StatelessWidget {
  const _FacebookShortcutCard({required this.item});

  final FacebookMenuShortcut item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = _shortcutTone(context, item.accentColor);
    final border = Color.lerp(tone.container, tone.foreground, 0.16)!;

    return Semantics(
      button: true,
      label: item.title,
      child: AppPressScale(
        onTap: item.onTap,
        pressedScale: 0.97,
        child: Container(
          constraints: const BoxConstraints(minHeight: 78),
          decoration: BoxDecoration(
            color: Color.lerp(scheme.surface, tone.container, 0.48),
            borderRadius: AppRadius.card,
            border: Border.all(color: border, width: AppSizes.borderWidth),
            boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.card,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                AppHaptics.selection();
                item.onTap();
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildShortcutPod(tone, item),
                        Icon(Icons.chevron_right_rounded, size: AppSizes.iconSm, color: tone.foreground),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppReadableText(
                      item.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                        color: tone.foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FacebookShortcutHorizontalCard extends StatelessWidget {
  const _FacebookShortcutHorizontalCard({required this.item});

  final FacebookMenuShortcut item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = _shortcutTone(context, item.accentColor);
    final border = Color.lerp(tone.container, tone.foreground, 0.16)!;

    return Semantics(
      button: true,
      label: item.title,
      child: AppPressScale(
        onTap: item.onTap,
        pressedScale: 0.98,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          decoration: BoxDecoration(
            color: Color.lerp(scheme.surface, tone.container, 0.48),
            borderRadius: AppRadius.card,
            border: Border.all(color: border, width: AppSizes.borderWidth),
            boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.card,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                AppHaptics.selection();
                item.onTap();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpacing.xs + 2),
                child: Row(
                  children: [
                    _buildShortcutPod(tone, item),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: AppReadableText(
                        item.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                          color: tone.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ExcludeSemantics(
                      child: Icon(Icons.chevron_right_rounded, size: 22, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khối cài đặt / tài khoản / hỗ trợ đóng mở mượt bên dưới các nhóm công việc.
class FacebookExpandableSection extends StatelessWidget {
  const FacebookExpandableSection({
    super.key,
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.imageAsset,
  });

  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reducedMotion ? Duration.zero : const Duration(milliseconds: 240);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        Semantics(
          button: true,
          expanded: expanded,
          label: title,
          child: InkWell(
            onTap: () {
              AppHaptics.selection();
              onToggle();
            },
            borderRadius: AppRadius.input,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xxs),
                child: Row(
                  children: [
                    if (imageAsset != null)
                      HnIconPod(
                        asset: imageAsset!,
                        tintContainer: scheme.surfaceContainerHighest,
                        tintForeground: scheme.onSurfaceVariant,
                        size: 32,
                        iconSize: 20,
                        borderRadius: 10,
                        elevated: false,
                        fallbackIcon: icon,
                      )
                    else
                      ExcludeSemantics(child: Icon(icon, size: 22, color: scheme.onSurfaceVariant)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppReadableText(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0.0,
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      child: Icon(Icons.keyboard_arrow_down_rounded, size: 24, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (reducedMotion)
          (expanded
              ? Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: child,
                )
              : const SizedBox.shrink())
        else
          AnimatedSize(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: child,
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}
