import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import 'facebook_menu_catalog.dart';

/// Đồng nhất màu biểu tượng trên màn hình Menu theo tông Kindexa xanh dịu (chỉ giữ sắc đỏ cho thao tác cảnh báo/đăng xuất).
ActivityTone _shortcutTone(BuildContext context, Color accent) {
  if (accent == AppPalette.cardinalRed) {
    final sem = context.semantic;
    return ActivityTone(container: sem.dangerContainer, foreground: sem.danger);
  }
  final scheme = Theme.of(context).colorScheme;
  return ActivityTone(container: scheme.primaryContainer, foreground: scheme.onPrimaryContainer);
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
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Danh sách theo nhóm công việc. Chỉ chia cột khi còn đủ chỗ cho tên chức năng.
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
        LayoutBuilder(
          builder: (context, constraints) {
            // Bề rộng còn lại sau lề hai bên của danh sách trên máy tính bảng.
            final split =
                constraints.maxWidth >= AppBreakpoints.mediumMin - AppSpacing.xl * 2 &&
                MediaQuery.textScalerOf(context).scale(1) < 1.35 &&
                visibleItems.length > 1;
            final rows = [for (final item in visibleItems) _ShortcutRow(item: item)];
            if (!split) return HnGroupedCard(children: rows);
            return HnCardGrid(
              columns: 2,
              spacing: AppSpacing.gridGap,
              runSpacing: AppSpacing.xs,
              children: [
                for (final row in rows) HnGroupedCard(children: [row]),
              ],
            );
          },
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
        border: Border.all(color: tactile.outlineSubtle, width: 1.2),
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

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.item});

  final FacebookMenuShortcut item;

  @override
  Widget build(BuildContext context) {
    final tone = _shortcutTone(context, item.accentColor);
    return Semantics(
      button: true,
      child: HnGroupedRow(
        title: item.title,
        icon: item.icon,
        imageAsset: item.imageAsset,
        tintContainer: tone.container,
        tintForeground: tone.foreground,
        showChevron: true,
        onTap: () {
          AppHaptics.selection();
          item.onTap();
        },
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
