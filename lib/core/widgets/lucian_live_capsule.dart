// <!-- Lucian UX/UI Prompt #459 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#459 -->

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Viên nang trạng thái vận hành trực tiếp chuẩn **Lucian #459 (Dynamic Island)** dành riêng cho Mobile:
/// - Giữ nền mực tối tương phản cao (`AppPalette.darkBackground`) ở cả Light và Dark mode kèm viền sáng mảnh `1px`,
///   vòng tiến độ tròn thời gian thực (`u459-ring`), phản hồi nhấn `scale(0.965)` và lò xo bung mở chi tiết
///   `580ms` (`Cubic(0.30, 1.32, 0.50, 1.0)`).
/// - Cho phép vừa chạm vào thân viên nang để bung nhanh thống kê trực tiếp, vừa bấm 1 chạm vào nút hành động
///   chính (`>= 48dp`) mà không cần chiếm diện tích như thanh bảng ngang trên Web.
class LucianLiveCapsule extends StatefulWidget {
  const LucianLiveCapsule({
    super.key,
    required this.progress,
    required this.primaryMetric,
    required this.actionLabel,
    required this.onActionPressed,
    this.actionKey,
    this.actionIcon = Icons.restaurant_menu_rounded,
    this.expandedDetail,
  });

  final double progress;
  final String primaryMetric;
  final String actionLabel;
  final VoidCallback? onActionPressed;
  final Key? actionKey;
  final IconData actionIcon;
  final String? expandedDetail;

  @override
  State<LucianLiveCapsule> createState() => _LucianLiveCapsuleState();
}

class _LucianLiveCapsuleState extends State<LucianLiveCapsule> {
  static const Curve _islandSpring = Cubic(0.30, 1.32, 0.50, 1.0);
  static const Duration _expandDuration = AppDurations.morph;
  static const Color _capsuleAccentAmber = Color(0xFFFF9F0A);
  static const Color _capsuleAccentGreen = Color(0xFF30D158);

  bool _expanded = false;

  void _toggleExpanded() {
    if (widget.expandedDetail == null || widget.expandedDetail!.isEmpty) return;
    AppHaptics.light();
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final clampedProgress = widget.progress.clamp(0.0, 1.0);
    final ringColor = clampedProgress >= 1.0 ? _capsuleAccentGreen : _capsuleAccentAmber;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final detailBody = _expanded && widget.expandedDetail != null && widget.expandedDetail!.isNotEmpty
        ? Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: AppRadius.input),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    const Icon(Icons.soup_kitchen_outlined, size: 16, color: _capsuleAccentAmber),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        widget.expandedDetail!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        : const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackControls = textScale >= 1.28 || constraints.maxWidth < 305;
        return HnSpringScale(
          pressedScale: 0.965,
          child: AnimatedContainer(
            duration: context.motionDuration(_expandDuration),
            curve: _islandSpring,
            decoration: BoxDecoration(
              color: AppPalette.darkBackground,
              borderRadius: BorderRadius.circular(_expanded || stackControls ? 22 : 26),
              border: Border.all(color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.06)),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.ink.withValues(alpha: isDark ? 0.55 : 0.24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (stackControls)
                  _StackedCapsuleContent(
                    progress: clampedProgress,
                    ringColor: ringColor,
                    primaryMetric: widget.primaryMetric,
                    actionLabel: widget.actionLabel,
                    actionKey: widget.actionKey,
                    actionIcon: widget.actionIcon,
                    expanded: _expanded,
                    canExpand: widget.expandedDetail != null && widget.expandedDetail!.isNotEmpty,
                    onBodyTap: widget.expandedDetail != null ? _toggleExpanded : null,
                    onActionPressed: widget.onActionPressed,
                  )
                else
                  _HorizontalCapsuleContent(
                    progress: clampedProgress,
                    ringColor: ringColor,
                    primaryMetric: widget.primaryMetric,
                    actionLabel: widget.actionLabel,
                    actionKey: widget.actionKey,
                    actionIcon: widget.actionIcon,
                    expanded: _expanded,
                    canExpand: widget.expandedDetail != null && widget.expandedDetail!.isNotEmpty,
                    onBodyTap: _toggleExpanded,
                    onActionPressed: widget.onActionPressed,
                  ),
                if (reducedMotion)
                  detailBody
                else
                  AnimatedSize(
                    duration: _expandDuration,
                    curve: _islandSpring,
                    alignment: Alignment.topCenter,
                    child: detailBody,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HorizontalCapsuleContent extends StatelessWidget {
  const _HorizontalCapsuleContent({
    required this.progress,
    required this.ringColor,
    required this.primaryMetric,
    required this.actionLabel,
    required this.actionKey,
    required this.actionIcon,
    required this.expanded,
    required this.canExpand,
    required this.onBodyTap,
    required this.onActionPressed,
  });

  final double progress;
  final Color ringColor;
  final String primaryMetric;
  final String actionLabel;
  final Key? actionKey;
  final IconData actionIcon;
  final bool expanded;
  final bool canExpand;
  final VoidCallback onBodyTap;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: canExpand,
              expanded: canExpand ? expanded : null,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: AppRadius.chip,
                  onTap: canExpand ? onBodyTap : null,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      child: Row(
                        children: [
                          RepaintBoundary(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CustomPaint(
                                painter: _LiveRingPainter(progress: progress, color: ringColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              primaryMetric,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          if (canExpand)
                            Icon(
                              expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                              size: 18,
                              color: Colors.white.withValues(alpha: 0.70),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: _CapsuleActionPill(
              actionKey: actionKey,
              label: actionLabel,
              icon: actionIcon,
              accentColor: ringColor,
              onPressed: onActionPressed,
            ),
          ),
        ],
      ),
    );
  }
}

class _StackedCapsuleContent extends StatelessWidget {
  const _StackedCapsuleContent({
    required this.progress,
    required this.ringColor,
    required this.primaryMetric,
    required this.actionLabel,
    required this.actionKey,
    required this.actionIcon,
    required this.expanded,
    required this.canExpand,
    required this.onBodyTap,
    required this.onActionPressed,
  });

  final double progress;
  final Color ringColor;
  final String primaryMetric;
  final String actionLabel;
  final Key? actionKey;
  final IconData actionIcon;
  final bool expanded;
  final bool canExpand;
  final VoidCallback? onBodyTap;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: canExpand,
            expanded: canExpand ? expanded : null,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: AppRadius.input,
                onTap: canExpand ? onBodyTap : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                    child: Row(
                      children: [
                        RepaintBoundary(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CustomPaint(
                              painter: _LiveRingPainter(progress: progress, color: ringColor),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            primaryMetric,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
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
          const SizedBox(height: AppSpacing.xxs),
          _CapsuleActionPill(
            actionKey: actionKey,
            label: actionLabel,
            icon: actionIcon,
            accentColor: ringColor,
            onPressed: onActionPressed,
          ),
        ],
      ),
    );
  }
}

class _CapsuleActionPill extends StatelessWidget {
  const _CapsuleActionPill({
    required this.actionKey,
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.onPressed,
  });

  final Key? actionKey;
  final String label;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: accentColor.withValues(alpha: enabled ? 0.22 : 0.10),
        borderRadius: AppRadius.chip,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: actionKey,
          onTap: enabled
              ? () {
                  AppHaptics.selection();
                  onPressed!();
                }
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpacing.xxs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 17, color: enabled ? accentColor : Colors.white54),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: enabled ? Colors.white : Colors.white54,
                        fontWeight: FontWeight.w800,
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

class _LiveRingPainter extends CustomPainter {
  const _LiveRingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.6;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color.withValues(alpha: 0.28);
    canvas.drawCircle(center, radius, trackPaint);

    final sweep = 2 * math.pi * progress.clamp(0.08, 1.0);
    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, sweep, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _LiveRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
