// <!-- Lucian UX/UI Prompt #416 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#416 -->

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Một phân đoạn trong thanh chọn [LucianJellyTabs] (#416).
class LucianJellyTabItem {
  const LucianJellyTabItem({
    required this.label,
    this.itemKey,
    this.icon,
    this.activeThumbColor,
    this.activeForegroundColor,
    this.activeBorderColor,
  });

  final String label;
  final Key? itemKey;
  final IconData? icon;
  final Color? activeThumbColor;
  final Color? activeForegroundColor;
  final Color? activeBorderColor;
}

/// Thanh phân đoạn đàn hồi chuẩn **Lucian #416 (Tabs)**:
/// khi chuyển tab, cạnh dẫn hướng của viên chọn phóng đi trước (`380ms`) còn cạnh
/// đuôi thu theo sau như thạch (`620ms`, `Cubic(0.30, 1.25, 0.45, 1.0)`), kèm khung
/// mô tả bên dưới trượt mượt theo chiều di chuyển (`600ms`).
///
/// Khi màn hình hẹp hoặc cỡ chữ phóng đại (`>= 1.30x`), tự động chuyển sang dải
/// cuộn ngang hoặc chồng dọc để đảm bảo vùng chạm `>= 48dp` và không tràn khung.
class LucianJellyTabs extends StatefulWidget {
  const LucianJellyTabs({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.panelChild,
    this.enabled = true,
  });

  final List<LucianJellyTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? panelChild;
  final bool enabled;

  @override
  State<LucianJellyTabs> createState() => _LucianJellyTabsState();
}

class _LucianJellyTabsState extends State<LucianJellyTabs> {
  static const Curve _jellyThumbCurve = Cubic(0.30, 1.25, 0.45, 1.0);
  static const Curve _panelSlideCurve = Cubic(0.30, 1.30, 0.45, 1.0);
  static const Duration _leadDuration = AppDurations.emphasis;
  static const Duration _trailDuration = AppDurations.morph;
  static const Duration _panelDuration = AppDurations.spring;

  int _direction = 1;

  @override
  void didUpdateWidget(covariant LucianJellyTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _direction = widget.selectedIndex > oldWidget.selectedIndex ? 1 : -1;
    }
  }

  void _selectIndex(int next) {
    if (!widget.enabled || widget.items.isEmpty) return;
    final clamped = (next % widget.items.length + widget.items.length) % widget.items.length;
    if (clamped != widget.selectedIndex) {
      setState(() => _direction = clamped > widget.selectedIndex ? 1 : -1);
    }
    AppHaptics.selection();
    widget.onSelected(clamped);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final safeIndex = widget.selectedIndex.clamp(0, widget.items.length - 1);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _selectIndex(safeIndex + 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _selectIndex(safeIndex - 1),
        const SingleActivator(LogicalKeyboardKey.home): () => _selectIndex(0),
        const SingleActivator(LogicalKeyboardKey.end): () => _selectIndex(widget.items.length - 1),
      },
      child: Focus(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final perSlotWidth = constraints.maxWidth / widget.items.length;
                final needsScrollableRail = textScale >= 1.28 || perSlotWidth < 82;
                if (needsScrollableRail) {
                  return _ScrollableJellyRail(
                    items: widget.items,
                    selectedIndex: safeIndex,
                    enabled: widget.enabled,
                    onTap: _selectIndex,
                  );
                }
                return _EqualWidthJellyTrack(
                  items: widget.items,
                  selectedIndex: safeIndex,
                  direction: _direction,
                  enabled: widget.enabled,
                  leadDuration: context.motionDuration(_leadDuration),
                  trailDuration: context.motionDuration(_trailDuration),
                  thumbCurve: _jellyThumbCurve,
                  onTap: _selectIndex,
                );
              },
            ),
            if (widget.panelChild != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _DirectionalGlidePanel(
                activeIndex: safeIndex,
                direction: _direction,
                duration: context.motionDuration(_panelDuration),
                curve: _panelSlideCurve,
                child: widget.panelChild!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EqualWidthJellyTrack extends StatelessWidget {
  const _EqualWidthJellyTrack({
    required this.items,
    required this.selectedIndex,
    required this.direction,
    required this.enabled,
    required this.leadDuration,
    required this.trailDuration,
    required this.thumbCurve,
    required this.onTap,
  });

  final List<LucianJellyTabItem> items;
  final int selectedIndex;
  final int direction;
  final bool enabled;
  final Duration leadDuration;
  final Duration trailDuration;
  final Curve thumbCurve;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final activeItem = items[selectedIndex];
    final thumbBg = activeItem.activeThumbColor ?? scheme.surface;
    final thumbBorder = activeItem.activeBorderColor ?? scheme.outlineVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth / items.length;
            final leftTarget = slotWidth * selectedIndex;
            final rightTarget = constraints.maxWidth - leftTarget - slotWidth;
            final leftDur = direction >= 0 ? trailDuration : leadDuration;
            final rightDur = direction >= 0 ? leadDuration : trailDuration;

            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned.fill(
                  child: _JellyAnimatedThumb(
                    left: leftTarget,
                    right: rightTarget,
                    leftDuration: leftDur,
                    rightDuration: rightDur,
                    curve: thumbCurve,
                    color: thumbBg,
                    borderColor: thumbBorder,
                    shadowColor: AppPalette.ink.withValues(alpha: isDark ? 0.36 : 0.12),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _JellySegmentButton(
                          item: items[i],
                          selected: i == selectedIndex,
                          enabled: enabled,
                          onTap: () => onTap(i),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _JellyAnimatedThumb extends StatefulWidget {
  const _JellyAnimatedThumb({
    required this.left,
    required this.right,
    required this.leftDuration,
    required this.rightDuration,
    required this.curve,
    required this.color,
    required this.borderColor,
    required this.shadowColor,
  });

  final double left;
  final double right;
  final Duration leftDuration;
  final Duration rightDuration;
  final Curve curve;
  final Color color;
  final Color borderColor;
  final Color shadowColor;

  @override
  State<_JellyAnimatedThumb> createState() => _JellyAnimatedThumbState();
}

class _JellyAnimatedThumbState extends State<_JellyAnimatedThumb> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: widget.left),
          duration: widget.leftDuration,
          curve: widget.curve,
          builder: (context, animLeft, _) {
            return TweenAnimationBuilder<double>(
              tween: Tween<double>(end: widget.right),
              duration: widget.rightDuration,
              curve: widget.curve,
              builder: (context, animRight, _) {
                final clampedLeft = animLeft.clamp(0.0, double.infinity);
                final clampedRight = animRight.clamp(0.0, double.infinity);
                return Positioned(
                  top: 0,
                  bottom: 0,
                  left: clampedLeft,
                  right: clampedRight,
                  child: AnimatedContainer(
                    duration: context.motionDuration(AppDurations.settled),
                    curve: AppCurves.effectsStandard,
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: widget.borderColor),
                      boxShadow: [BoxShadow(color: widget.shadowColor, blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _JellySegmentButton extends StatelessWidget {
  const _JellySegmentButton({required this.item, required this.selected, required this.enabled, required this.onTap});

  final LucianJellyTabItem item;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = selected ? (item.activeForegroundColor ?? scheme.onSurface) : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: item.itemKey,
          borderRadius: BorderRadius.circular(10),
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.xxs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (item.icon != null) ...[Icon(item.icon, size: 14, color: fg), const SizedBox(width: 3)],
                  Flexible(
                    child: Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: fg,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollableJellyRail extends StatelessWidget {
  const _ScrollableJellyRail({
    required this.items,
    required this.selectedIndex,
    required this.enabled,
    required this.onTap,
  });

  final List<LucianJellyTabItem> items;
  final int selectedIndex;
  final bool enabled;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        child: Wrap(
          spacing: AppSpacing.xxs,
          runSpacing: AppSpacing.xxs,
          children: [
            for (var i = 0; i < items.length; i++)
              _ScrollableJellyChip(
                item: items[i],
                selected: i == selectedIndex,
                enabled: enabled,
                isDark: isDark,
                onTap: () => onTap(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScrollableJellyChip extends StatelessWidget {
  const _ScrollableJellyChip({
    required this.item,
    required this.selected,
    required this.enabled,
    required this.isDark,
    required this.onTap,
  });

  final LucianJellyTabItem item;
  final bool selected;
  final bool enabled;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = selected ? (item.activeThumbColor ?? scheme.surface) : Colors.transparent;
    final border = selected ? (item.activeBorderColor ?? scheme.outlineVariant) : Colors.transparent;
    final fg = selected ? (item.activeForegroundColor ?? scheme.onSurface) : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: item.label,
      child: AnimatedContainer(
        duration: context.motionDuration(AppDurations.sheet),
        curve: AppCurves.effectsStandard,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppPalette.ink.withValues(alpha: isDark ? 0.34 : 0.10),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: item.itemKey,
            borderRadius: BorderRadius.circular(10),
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.icon != null) ...[
                      Icon(item.icon, size: 16, color: fg),
                      const SizedBox(width: AppSpacing.xxs),
                    ],
                    Flexible(
                      child: Text(
                        item.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: fg,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        ),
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

class _DirectionalGlidePanel extends StatelessWidget {
  const _DirectionalGlidePanel({
    required this.activeIndex,
    required this.direction,
    required this.duration,
    required this.curve,
    required this.child,
  });

  final int activeIndex;
  final int direction;
  final Duration duration;
  final Curve curve;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (duration == Duration.zero) return child;
    return AnimatedSwitcher(
      duration: duration,
      switchOutCurve: AppCurves.effectsExit,
      transitionBuilder: (widgetChild, animation) {
        final offsetTween = Tween<Offset>(begin: Offset(direction * 0.08, 0), end: Offset.zero);
        final slideAnimation = CurvedAnimation(parent: animation, curve: curve);
        final fadeAnimation = CurvedAnimation(parent: animation, curve: AppCurves.effectsStandard);
        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(position: offsetTween.animate(slideAnimation), child: widgetChild),
        );
      },
      child: KeyedSubtree(key: ValueKey<int>(activeIndex), child: child),
    );
  }
}
