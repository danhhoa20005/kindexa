import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';
import 'app_readable_text.dart';
import 'hn_card_grid.dart';
import 'hn_icon_pod.dart';

/// Mục hành động nhanh trong lưới 3 cột ([HnQuickTileGrid]).
class HnQuickTileItem {
  const HnQuickTileItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.imageAsset,
    this.tintContainer,
    this.tintForeground,
    this.badge,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? imageAsset;
  final Color? tintContainer;
  final Color? tintForeground;
  final String? badge;
}

/// Lối tắt dùng chung cho các vai trò. Khi chữ lớn, mỗi tác vụ nằm trên
/// một hàng để đủ chỗ cho cả tên chức năng và số lượng cần xử lý.
class HnQuickTileGrid extends StatelessWidget {
  const HnQuickTileGrid({super.key, required this.items, this.columns = 3});

  final List<HnQuickTileItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.55;
    final visibleColumns = columns.clamp(1, items.length);
    return HnCardGrid(
      columns: visibleColumns,
      compactColumns: largeText ? 1 : visibleColumns.clamp(1, 2),
      compactWidth: 310,
      compactTextScale: 1.55,
      spacing: AppSpacing.gridGap,
      runSpacing: AppSpacing.gridGap,
      children: [for (final item in items) _QuickTileCard(item: item, horizontal: largeText)],
    );
  }
}

class _QuickTileCard extends StatelessWidget {
  const _QuickTileCard({required this.item, required this.horizontal});

  final HnQuickTileItem item;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bg = item.tintContainer ?? scheme.primaryContainer;
    final fg = item.tintForeground ?? scheme.onPrimaryContainer;

    final iconWidget = item.imageAsset != null
        ? HnIconPod(
            asset: item.imageAsset!,
            tintContainer: bg,
            tintForeground: fg,
            size: 40,
            iconSize: 25,
            borderRadius: 13,
            elevated: false,
            fallbackIcon: item.icon,
          )
        : Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? Color.alphaBlend(fg.withValues(alpha: 0.22), scheme.surfaceContainerHigh) : bg,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: fg.withValues(alpha: isDark ? 0.36 : 0.22), width: 1.5),
            ),
            child: Icon(item.icon, size: 22, color: fg),
          );

    final face = Color.lerp(scheme.surface, bg, isDark ? 0.38 : 0.20)!;
    final count = item.badge;
    final hasCount = count != null && count.isNotEmpty;
    final label = AppReadableText(
      item.label,
      style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
    );
    // Để số đếm tham gia bố cục thật, kể cả khi tăng cỡ chữ hoặc có hàng trăm đơn.
    final symbol = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xxs,
      runSpacing: AppSpacing.xxs,
      children: [
        iconWidget,
        if (hasCount)
          DecoratedBox(
            decoration: BoxDecoration(color: scheme.error, borderRadius: AppRadius.chip),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
              child: Text(
                count,
                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onError, fontWeight: FontWeight.w800),
              ),
            ),
          ),
      ],
    );

    return AppCard(
      onTap: item.onTap,
      color: face,
      borderColor: Color.lerp(scheme.outlineVariant, bg, 0.35),
      semanticLabel: hasCount ? '${item.label}, $count' : item.label,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.sm),
      child: ExcludeSemantics(
        child: horizontal
            ? Row(
                children: [
                  Expanded(child: symbol),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(flex: 2, child: label),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  symbol,
                  const SizedBox(height: AppSpacing.xxs),
                  label,
                ],
              ),
      ),
    );
  }
}

/// Khung nhóm danh sách dạng thẻ trắng chuẩn Facebook với đường kẻ thụt đầu dòng tinh tế.
class HnGroupedCard extends StatelessWidget {
  const HnGroupedCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    this.dividerIndent = 50,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final dividerColor = context.tactile.outlineSubtle.withValues(alpha: 0.72);
    return AppCard(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: dividerIndent, color: dividerColor),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Dòng mục chuẩn trong [HnGroupedCard] (min-height 56dp, icon/avatar trái, tiêu đề + phụ giữa, thẻ/mũi tên phải).
class HnGroupedRow extends StatelessWidget {
  const HnGroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.icon,
    this.imageAsset,
    this.tintContainer,
    this.tintForeground,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final IconData? icon;
  final String? imageAsset;
  final Color? tintContainer;
  final Color? tintForeground;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = tintContainer ?? scheme.primaryContainer;
    final fg = tintForeground ?? scheme.onPrimaryContainer;
    final isDark = theme.brightness == Brightness.dark;

    // Nhãn trạng thái dài cần hàng riêng khi phóng chữ để không lấn tên chức năng.
    final stackTrailing = trailing != null && MediaQuery.textScalerOf(context).scale(16) >= 22;
    final resolvedLeading =
        leading ??
        (imageAsset != null
            ? HnIconPod(
                asset: imageAsset!,
                tintContainer: bg,
                tintForeground: fg,
                size: 38,
                iconSize: 23,
                borderRadius: 12,
                elevated: false,
                fallbackIcon: icon,
              )
            : icon != null
            ? Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark ? Color.alphaBlend(fg.withValues(alpha: 0.22), scheme.surfaceContainerHigh) : bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: fg),
              )
            : null);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Row(
              children: [
                if (resolvedLeading != null) ...[resolvedLeading, const SizedBox(width: 11)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppReadableText(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.28),
                        preferSingleLine: true,
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        AppReadableText(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.3),
                          preferSingleLine: false,
                        ),
                      ],
                      if (stackTrailing) ...[const SizedBox(height: AppSpacing.xxs), trailing!],
                    ],
                  ),
                ),
                if (!stackTrailing && trailing != null) ...[const SizedBox(width: AppSpacing.xs), trailing!],
                if (showChevron) ...[
                  const SizedBox(width: AppSpacing.xxs),
                  Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
