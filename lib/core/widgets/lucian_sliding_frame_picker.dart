// <!-- Lucian UX/UI Prompt #015 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#015 -->

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Một lựa chọn trong bộ thẻ chọn khung trượt [LucianSlidingFramePicker] (#015).
class LucianFrameOption {
  const LucianFrameOption({
    required this.title,
    this.subtitle,
    this.badge,
    required this.icon,
    required this.accentColor,
    required this.accentContainerColor,
    this.optionKey,
  });

  final String title;
  final String? subtitle;
  final String? badge;
  final IconData icon;
  final Color accentColor;
  final Color accentContainerColor;
  final Key? optionKey;
}

/// Bộ thẻ lựa chọn có khung sáng trượt dọc & chấm chọn nảy lò xo chuẩn **Lucian #015 (Plan radio cards)**:
/// - Khung viền nhấn `2px` kèm ánh sáng nền `9%` (`u015-frame`) trượt mượt đến thẻ đang chọn (`550ms`, `--ux-spring`).
/// - Chấm tròn bên trong vòng radio (`24×24`) nảy từ `scale(0)` lên `scale(1)` (`450ms`).
/// - Phù hợp cho khay chọn mẫu câu Sổ chăm sóc & Mẫu thông báo lớp bằng một tay trên điện thoại.
class LucianSlidingFramePicker extends StatefulWidget {
  const LucianSlidingFramePicker({super.key, required this.options, required this.onSelected, this.initialIndex = 0});

  final List<LucianFrameOption> options;
  final ValueChanged<int> onSelected;
  final int initialIndex;

  @override
  State<LucianSlidingFramePicker> createState() => _LucianSlidingFramePickerState();
}

class _LucianSlidingFramePickerState extends State<LucianSlidingFramePicker> {
  static const Curve _lucianSpring = Cubic(0.34, 1.45, 0.64, 1.0);
  static const Duration _frameDuration = AppDurations.springSlow;
  static const Duration _dotDuration = AppDurations.emphasis;

  late int _activeIndex = widget.initialIndex.clamp(0, widget.options.isEmpty ? 0 : widget.options.length - 1);
  late List<GlobalKey> _cardKeys = List<GlobalKey>.generate(widget.options.length, (_) => GlobalKey());
  final GlobalKey _stackKey = GlobalKey();
  double? _frameTop;
  double? _frameHeight;
  Timer? _commitTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureActiveCard());
  }

  @override
  void didUpdateWidget(covariant LucianSlidingFramePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.options.length != oldWidget.options.length) {
      _cardKeys = List<GlobalKey>.generate(widget.options.length, (_) => GlobalKey());
      _activeIndex = _activeIndex.clamp(0, widget.options.isEmpty ? 0 : widget.options.length - 1);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureActiveCard());
  }

  @override
  void dispose() {
    _commitTimer?.cancel();
    super.dispose();
  }

  void _measureActiveCard() {
    if (!mounted || widget.options.isEmpty) return;
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final cardBox = _cardKeys[_activeIndex].currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || cardBox == null || !stackBox.hasSize || !cardBox.hasSize) return;
    final offset = cardBox.localToGlobal(Offset.zero, ancestor: stackBox);
    if (_frameTop != offset.dy || _frameHeight != cardBox.size.height) {
      setState(() {
        _frameTop = offset.dy;
        _frameHeight = cardBox.size.height;
      });
    }
  }

  void _moveFocusOnly(int delta) {
    if (widget.options.isEmpty) return;
    final next = (_activeIndex + delta + widget.options.length) % widget.options.length;
    setState(() => _activeIndex = next);
    AppHaptics.selection();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureActiveCard());
  }

  void _handleTap(int index) {
    _commitTimer?.cancel();
    final changed = _activeIndex != index;
    setState(() => _activeIndex = index);
    AppHaptics.selection();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureActiveCard());
    if (!changed || context.shouldReduceMotion) {
      widget.onSelected(index);
      return;
    }
    _commitTimer = Timer(AppDurations.release, () {
      if (mounted) widget.onSelected(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.options.isEmpty) return const SizedBox.shrink();
    final activeOpt = widget.options[_activeIndex];
    final frameDur = context.motionDuration(_frameDuration);
    final dotDur = context.motionDuration(_dotDuration);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _moveFocusOnly(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _moveFocusOnly(-1),
      },
      child: Focus(
        child: NotificationListener<SizeChangedLayoutNotification>(
          onNotification: (_) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _measureActiveCard());
            return false;
          },
          child: Stack(
            key: _stackKey,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < widget.options.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.xs),
                    SizeChangedLayoutNotifier(
                      child: _FrameOptionCard(
                        key: _cardKeys[i],
                        option: widget.options[i],
                        selected: i == _activeIndex,
                        dotDuration: dotDur,
                        springCurve: _lucianSpring,
                        onTap: () => _handleTap(i),
                      ),
                    ),
                  ],
                ],
              ),
              if (_frameTop != null && _frameHeight != null)
                AnimatedPositioned(
                  duration: frameDur,
                  curve: _lucianSpring,
                  left: 0,
                  right: 0,
                  top: _frameTop,
                  height: _frameHeight,
                  child: IgnorePointer(
                    child: AnimatedContainer(
                      duration: context.motionDuration(AppDurations.medium),
                      curve: AppCurves.effectsStandard,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: activeOpt.accentColor, width: 2),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            activeOpt.accentColor.withValues(alpha: 0.09),
                            activeOpt.accentColor.withValues(alpha: 0.0),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: activeOpt.accentColor.withValues(alpha: 0.18),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FrameOptionCard extends StatelessWidget {
  const _FrameOptionCard({
    super.key,
    required this.option,
    required this.selected,
    required this.dotDuration,
    required this.springCurve,
    required this.onTap,
  });

  final LucianFrameOption option;
  final bool selected;
  final Duration dotDuration;
  final Curve springCurve;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: option.title,
      child: HnSpringScale(
        pressedScale: 0.98,
        child: Material(
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: option.optionKey,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compactChrome = textScale >= 1.45 || constraints.maxWidth < 300;
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compactChrome ? AppSpacing.sm : AppSpacing.md,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        _RadioPopDot(
                          selected: selected,
                          accentColor: option.accentColor,
                          outlineColor: scheme.outline,
                          duration: dotDuration,
                          curve: springCurve,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        if (!compactChrome) ...[
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: option.accentContainerColor,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(option.icon, size: 20, color: option.accentColor),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: AppSpacing.xxs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    option.title,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  if (option.badge != null && option.badge!.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: option.accentContainerColor,
                                        borderRadius: AppRadius.chip,
                                      ),
                                      child: Text(
                                        option.badge!,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: option.accentColor,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (option.subtitle != null && option.subtitle!.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  option.subtitle!,
                                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioPopDot extends StatelessWidget {
  const _RadioPopDot({
    required this.selected,
    required this.accentColor,
    required this.outlineColor,
    required this.duration,
    required this.curve,
  });

  final bool selected;
  final Color accentColor;
  final Color outlineColor;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: context.motionDuration(AppDurations.settled),
      curve: AppCurves.effectsStandard,
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? accentColor : outlineColor, width: 2),
      ),
      child: AnimatedScale(
        scale: selected ? 1.0 : 0.0,
        duration: duration,
        curve: curve,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: accentColor),
        ),
      ),
    );
  }
}
