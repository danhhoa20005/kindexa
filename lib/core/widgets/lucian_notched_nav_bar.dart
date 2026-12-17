// Bespoke Facebook × Duolingo notched bar styled with Lucian UX/UI motion & tokens

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Một mục điều hướng cho thanh đáy chuẩn Facebook × Duolingo [LucianNotchedNavBar].
class LucianNotchedNavItem {
  const LucianNotchedNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Nền tab trượt theo lựa chọn. Khi nhãn dài phải xuống nhiều hàng,
/// đặt nền trực tiếp trên ô được chọn để không vẽ lệch hàng.
class LucianNotchedNavBar extends StatefulWidget {
  const LucianNotchedNavBar({super.key, required this.items, required this.selectedIndex, required this.onSelected});

  final List<LucianNotchedNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<LucianNotchedNavBar> createState() => _LucianNotchedNavBarState();
}

class _LucianNotchedNavBarState extends State<LucianNotchedNavBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _pos;

  int _safeIndex(int raw, int count) => count <= 0 ? 0 : raw.clamp(0, count - 1);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.medium);
    _pos = AlwaysStoppedAnimation<double>(_safeIndex(widget.selectedIndex, widget.items.length).toDouble());
  }

  @override
  void didUpdateWidget(covariant LucianNotchedNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final count = widget.items.length;
    if (count <= 0) return;
    final target = _safeIndex(widget.selectedIndex, count).toDouble();
    final lengthChanged = count != oldWidget.items.length;
    if (lengthChanged) {
      // HN-019: Khi số tab đổi động theo `enabledModules`, neo lại vị trí chỉ báo trong phạm vi hợp lệ.
      _pos = AlwaysStoppedAnimation<double>(target);
      _controller.value = 1.0;
      return;
    }
    if (widget.selectedIndex == oldWidget.selectedIndex) return;
    final currentPos = _pos.value.clamp(0.0, (count - 1).toDouble());
    if (MediaQuery.disableAnimationsOf(context)) {
      _pos = AlwaysStoppedAnimation<double>(target);
      _controller.value = 1.0;
    } else {
      _pos = Tween<double>(
        begin: currentPos,
        end: target,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index < 0 || index >= widget.items.length) return;
    AppHaptics.selection();
    widget.onSelected(index);
  }

  void _step(int delta) {
    if (widget.items.isEmpty) return;
    _select((widget.selectedIndex + delta + widget.items.length) % widget.items.length);
  }

  int _columnsFor(BuildContext context, double availableWidth) {
    final style = _navLabelStyle(Theme.of(context), selected: true);
    var minimumWidth = AppSizes.minTouch;
    for (final item in widget.items) {
      final painter = TextPainter(
        text: TextSpan(text: item.label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      )..layout();
      // Đo theo font thật ở weight đang chọn để tab không đổi hàng khi chọn.
      minimumWidth = math.max(minimumWidth, painter.minIntrinsicWidth.ceilToDouble() + AppSpacing.xxs);
      painter.dispose();
    }
    return (availableWidth / minimumWidth).floor().clamp(1, widget.items.length);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final count = widget.items.length;
    final safeSelectedIndex = _safeIndex(widget.selectedIndex, count);

    final activeIconColor = theme.colorScheme.onPrimaryContainer;
    final activeLabelColor = theme.colorScheme.onPrimaryContainer;
    final activePillBg = theme.colorScheme.primaryContainer;
    final capsuleIndicator = BoxDecoration(
      color: activePillBg,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Color.lerp(activePillBg, activeIconColor, isDark ? 0.42 : 0.16)!, width: 1.2),
    );
    final wrappedSlotIndicator = BoxDecoration(
      color: activePillBg.withValues(alpha: isDark ? 0.72 : 0.82),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Color.lerp(activePillBg, activeIconColor, 0.18)!, width: 1.2),
    );
    final idleColor = theme.colorScheme.onSurfaceVariant;

    return FocusableActionDetector(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): _PrevNavIntent(),
        SingleActivator(LogicalKeyboardKey.arrowRight): _NextNavIntent(),
      },
      actions: <Type, Action<Intent>>{
        _PrevNavIntent: CallbackAction<_PrevNavIntent>(onInvoke: (_) => _step(-1)),
        _NextNavIntent: CallbackAction<_NextNavIntent>(onInvoke: (_) => _step(1)),
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isDark ? AppPalette.darkSurface : AppPalette.surface,
          border: Border(top: BorderSide(color: context.tactile.outlineSubtle, width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tabBarMinHeight),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final hPad = width < 340 ? 2.0 : 6.0;
                final availableWidth = width - hPad * 2;
                final columns = _columnsFor(context, availableWidth);
                final slotWidth = availableWidth / columns;
                final capsuleWidth = math.min(math.max(slotWidth - 14.0, 36.0), 54.0);
                final tabs = [
                  for (var i = 0; i < count; i++)
                    SizedBox(
                      width: slotWidth,
                      child: _NavTabSlot(
                        item: widget.items[i],
                        selected: i == safeSelectedIndex,
                        reducedMotion: reducedMotion,
                        activeIconColor: activeIconColor,
                        activeLabelColor: activeLabelColor,
                        idleColor: idleColor,
                        onTap: () => _select(i),
                      ),
                    ),
                ];

                if (columns < count) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 2),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        for (var i = 0; i < count; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                if (i == safeSelectedIndex)
                                  Positioned.fill(
                                    left: 2,
                                    right: 2,
                                    child: DecoratedBox(decoration: wrappedSlotIndicator),
                                  ),
                                tabs[i],
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                }

                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final clampedPos = _pos.value.clamp(0.0, (count - 1).toDouble());
                        final centerX = hPad + slotWidth * (clampedPos + 0.5);
                        final left = (centerX - capsuleWidth / 2)
                            .clamp(hPad, math.max(hPad, width - hPad - capsuleWidth))
                            .toDouble();
                        return PositionedDirectional(
                          top: 6,
                          height: 30,
                          start: left,
                          width: capsuleWidth,
                          child: DecoratedBox(decoration: capsuleIndicator),
                        );
                      },
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: tabs),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _navLabelStyle(ThemeData theme, {required bool selected}) => (theme.textTheme.labelSmall ?? const TextStyle())
    .copyWith(fontSize: 12, height: 1.15, fontWeight: selected ? FontWeight.w800 : FontWeight.w600);

class _NavTabSlot extends StatefulWidget {
  const _NavTabSlot({
    required this.item,
    required this.selected,
    required this.reducedMotion,
    required this.activeIconColor,
    required this.activeLabelColor,
    required this.idleColor,
    required this.onTap,
  });

  final LucianNotchedNavItem item;
  final bool selected;
  final bool reducedMotion;
  final Color activeIconColor;
  final Color activeLabelColor;
  final Color idleColor;
  final VoidCallback onTap;

  @override
  State<_NavTabSlot> createState() => _NavTabSlotState();
}

class _NavTabSlotState extends State<_NavTabSlot> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final duration = widget.reducedMotion ? AppDurations.reducedMotion : AppDurations.standard;
    final badgeText = widget.item.badgeCount > 99 ? '99+' : '${widget.item.badgeCount}';
    final semanticLabel = widget.item.badgeCount > 0
        ? (l10n?.navTabBadgeSemantic(widget.item.label, badgeText) ??
              PureL10n.pCoreNavTabBadge(widget.item.label, badgeText))
        : widget.item.label;

    return Semantics(
      button: true,
      enabled: true,
      selected: widget.selected,
      label: semanticLabel,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (_pressed != v) setState(() => _pressed = v);
            },
            splashColor: widget.activeIconColor.withValues(alpha: 0.10),
            highlightColor: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: AnimatedScale(
              duration: widget.reducedMotion ? AppDurations.reducedMotion : AppDurations.press,
              scale: _pressed ? 0.94 : 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.tabBarMinHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 6, 2, 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 30,
                        child: Center(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              SizedBox(
                                width: AppSizes.avatarSm,
                                height: 22,
                                child: Icon(
                                  widget.selected ? widget.item.selectedIcon : widget.item.icon,
                                  size: 22,
                                  color: widget.selected ? widget.activeIconColor : widget.idleColor,
                                ),
                              ),
                              if (widget.item.badgeCount > 0)
                                PositionedDirectional(
                                  start: 20,
                                  top: -5,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppPalette.dangerAction,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: theme.brightness == Brightness.dark
                                            ? AppPalette.darkSurface
                                            : Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      badgeText,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontSize: 10,
                                        height: 1.05,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      textScaler: TextScaler.noScaling,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: duration,
                        style: _navLabelStyle(
                          theme,
                          selected: widget.selected,
                        ).copyWith(color: widget.selected ? widget.activeLabelColor : widget.idleColor),
                        child: AppReadableText(widget.item.label, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrevNavIntent extends Intent {
  const _PrevNavIntent();
}

class _NextNavIntent extends Intent {
  const _NextNavIntent();
}
