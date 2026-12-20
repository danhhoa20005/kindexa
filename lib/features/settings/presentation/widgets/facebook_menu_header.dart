import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import 'facebook_menu_catalog.dart';

/// Thanh đầu trang chuẩn **Facebook Menu**:
/// tiêu đề đậm bên trái, cụm nút tròn đạt chuẩn chạm `48×48dp` (Cài đặt & Tìm kiếm) bên phải.
class FacebookMenuTopBar extends StatelessWidget {
  const FacebookMenuTopBar({
    super.key,
    required this.title,
    required this.searchOpen,
    required this.searchController,
    required this.onToggleSearch,
    required this.onQueryChanged,
    required this.onOpenQuickMenu,
  });

  final String title;
  final bool searchOpen;
  final TextEditingController searchController;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback? onOpenQuickMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tactile = context.tactile;
    final isDark = theme.brightness == Brightness.dark;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final circleBg = isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: tactile.outlineSubtle, width: 1.5)),
      ),
      child: SafeArea(
        bottom: false,
        child: AppResponsiveFrame(
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 0),
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.headerMinHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: AppReadableText(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ),
                        ),
                        if (onOpenQuickMenu != null) ...[
                          HnTopBarIconButton(
                            icon: Icons.settings_outlined,
                            tooltip: l10n.settingsMenuQuickSettings,
                            onTap: onOpenQuickMenu!,
                          ),
                          const SizedBox(width: 2),
                        ],
                        HnTopBarIconButton(
                          icon: searchOpen ? Icons.close_rounded : Icons.search_rounded,
                          tooltip: searchOpen ? l10n.settingsMenuSearchClose : l10n.settingsMenuSearchOpen,
                          active: searchOpen,
                          onTap: onToggleSearch,
                        ),
                      ],
                    ),
                  ),
                ),
                AppExpandableBar(
                  expanded: searchOpen,
                  padding: const EdgeInsets.only(top: AppSpacing.xxs, bottom: AppSpacing.xs),
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: searchController,
                    builder: (_, value, _) {
                      final hasQuery = value.text.isNotEmpty;
                      return Semantics(
                        textField: true,
                        label: l10n.commonSearch,
                        child: TextField(
                          controller: searchController,
                          autofocus: true,
                          onChanged: onQueryChanged,
                          textInputAction: TextInputAction.search,
                          textAlignVertical: TextAlignVertical.center,
                          style: theme.textTheme.bodyLarge?.copyWith(height: 1.25),
                          decoration: InputDecoration(
                            hintText: l10n.settingsMenuSearchHint,
                            hintStyle: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.25,
                            ),
                            isDense: true,
                            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                            prefixIcon: ExcludeSemantics(
                              child: Icon(Icons.search_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: AppSizes.minTouch,
                              minHeight: AppSizes.minTouch,
                            ),
                            suffixIconConstraints: hasQuery
                                ? const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch)
                                : const BoxConstraints.tightFor(width: 0, height: 0),
                            suffixIcon: hasQuery
                                ? IconButton(
                                    tooltip: l10n.settingsMenuClearQuery,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: AppSizes.minTouch,
                                      minHeight: AppSizes.minTouch,
                                    ),
                                    onPressed: () {
                                      searchController.clear();
                                      onQueryChanged('');
                                    },
                                    icon: const Icon(Icons.cancel_rounded, size: 18),
                                  )
                                : null,
                            filled: true,
                            fillColor: circleBg,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpacing.sm),
                            border: OutlineInputBorder(
                              borderRadius: AppRadius.chip,
                              borderSide: BorderSide(color: tactile.outlineSubtle, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppRadius.chip,
                              borderSide: BorderSide(color: tactile.outlineSubtle, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppRadius.chip,
                              borderSide: BorderSide(
                                color: isDark ? AppPalette.darkFocusRing : AppPalette.focusRing,
                                width: AppSizes.borderWidth,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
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

/// Dải lối tắt 1 chạm "Lối tắt của bạn" chuẩn Facebook Menu trên [HnCardGrid]:
/// dàn 4 ô đều nhau trên điện thoại và tự gập 2×2 ở màn hẹp/chữ 200%, không tạo `Scrollable` lồng nhau.
class FacebookQuickShortcutRail extends StatelessWidget {
  const FacebookQuickShortcutRail({super.key, required this.items});

  final List<FacebookMenuShortcut> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final visible = items.take(4).toList(growable: false);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return HnCardGrid(
      columns: visible.length.clamp(2, 4),
      compactColumns: 2,
      compactWidth: 310,
      compactTextScale: 1.55,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final item in visible)
          _QuickRailTile(
            item: item,
            bg: isDark
                ? Color.alphaBlend(item.accentColor.withValues(alpha: 0.24), scheme.surfaceContainerHigh)
                : Color.alphaBlend(item.accentColor.withValues(alpha: 0.12), scheme.surface),
            iconFg: isDark
                ? Color.lerp(item.accentColor, Colors.white, 0.38)!
                : Color.lerp(item.accentColor, AppPalette.ink, 0.42)!,
            badgeFill: isDark
                ? Color.lerp(item.accentColor, AppPalette.darkBackground, 0.25)!
                : Color.lerp(item.accentColor, AppPalette.ink, 0.42)!,
            outlineColor: item.accentColor.withValues(alpha: isDark ? 0.55 : 0.45),
            shadowColor: item.accentColor.withValues(alpha: isDark ? 0.35 : 0.30),
          ),
      ],
    );
  }
}

class _QuickRailTile extends StatelessWidget {
  const _QuickRailTile({
    required this.item,
    required this.bg,
    required this.iconFg,
    required this.badgeFill,
    required this.outlineColor,
    required this.shadowColor,
  });

  final FacebookMenuShortcut item;
  final Color bg;
  final Color iconFg;
  final Color badgeFill;
  final Color outlineColor;
  final Color shadowColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: item.title,
      child: AppPressScale(
        onTap: item.onTap,
        pressedScale: 0.95,
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.input,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              AppHaptics.selection();
              item.onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs, horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: outlineColor, width: AppSizes.borderWidth),
                            boxShadow: [BoxShadow(color: shadowColor, offset: const Offset(0, 3))],
                          ),
                          child: Icon(item.icon, size: 24, color: iconFg),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: ExcludeSemantics(
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: badgeFill,
                                shape: BoxShape.circle,
                                border: Border.all(color: scheme.surface, width: 2),
                              ),
                              child: const Icon(Icons.arrow_forward_rounded, size: 10, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    AppReadableText(
                      item.title,
                      style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
                      textAlign: TextAlign.center,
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
