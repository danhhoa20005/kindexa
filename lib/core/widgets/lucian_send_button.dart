// Lucian UX/UI Prompt #005 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#005

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Nút gửi tin nhắn máy bay giấy cất cánh kèm vòng tiến trình & dấu tích chuẩn **Lucian #005**
/// (`Paper plane send button`): bấm gửi làm máy bay xoay nhẹ cất cánh, vòng tròn quét mượt,
/// chuyển xanh lá xác nhận rồi chiếc máy bay mới lướt nhẹ trở lại (`cubic-bezier(.2,1.2,.4,1)`).
class LucianSendButton extends StatefulWidget {
  const LucianSendButton({
    super.key,
    required this.tooltip,
    required this.enabled,
    required this.sending,
    this.onPressed,
  });

  final String tooltip;
  final bool enabled;
  final bool sending;
  final VoidCallback? onPressed;

  @override
  State<LucianSendButton> createState() => _LucianSendButtonState();
}

class _LucianSendButtonState extends State<LucianSendButton> with SingleTickerProviderStateMixin {
  late final AnimationController _flight;
  bool _pressed = false;

  static const Curve _flyCurve = Cubic(0.45, 0.0, 0.3, 1.0);
  static const Curve _returnCurve = Cubic(0.2, 1.2, 0.4, 1.0);
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  @override
  void initState() {
    super.initState();
    _flight = AnimationController(vsync: this, duration: AppDurations.morph);
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.enabled || widget.sending || widget.onPressed == null) return;
    AppHaptics.light();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _flight
        ..reset()
        ..forward();
    }
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final canTap = widget.enabled && !widget.sending && widget.onPressed != null;

    final activeBg = tactile.actionStrong;
    final activeDepth = isDark ? AppPalette.macawDepth : AppPalette.buttonDepth;
    final activeFg = tactile.onActionStrong;

    return Semantics(
      button: true,
      enabled: canTap,
      label: widget.tooltip,
      onTap: canTap ? _handleTap : null,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.tooltip,
        excludeFromSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: canTap ? (_) => setState(() => _pressed = true) : null,
          onTapUp: canTap ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: canTap ? () => setState(() => _pressed = false) : null,
          onTap: canTap ? _handleTap : null,
          child: SizedBox(
            width: AppSizes.minTouch,
            height: AppSizes.minTouch,
            child: Center(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _flight,
                  builder: (context, _) {
                    final v = _flight.isAnimating ? _flight.value : 0.0;
                    final isFlying = v > 0.0 && v < 0.55;
                    final isReturning = v >= 0.55 && v < 1.0;

                    final bg = !canTap && !widget.sending && v == 0.0 ? tactile.disabledFace : activeBg;
                    final fg = !canTap && !widget.sending && v == 0.0 ? tactile.onDisabledFace : activeFg;
                    final lip = !canTap && !widget.sending && v == 0.0 ? tactile.outlineSubtle : activeDepth;

                    return AnimatedScale(
                      scale: _pressed ? 0.90 : 1.0,
                      duration: reduced ? Duration.zero : AppDurations.settled,
                      curve: _spring,
                      child: SizedBox.square(
                        dimension: 42,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            AnimatedContainer(
                              duration: reduced ? Duration.zero : AppDurations.navigation,
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: bg,
                                shape: BoxShape.circle,
                                boxShadow: canTap || v > 0
                                    ? [BoxShadow(color: lip, offset: Offset(0, _pressed ? 1 : 2.5))]
                                    : null,
                              ),
                            ),
                            if (isFlying)
                              CustomPaint(
                                size: const Size.square(AppSizes.minTouch),
                                painter: _FlightRingPainter(progress: _flyCurve.transform(v / 0.55), color: activeBg),
                              ),
                            if (widget.sending)
                              SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
                              )
                            else
                              _buildPlane(
                                color: fg,
                                isFlying: isFlying,
                                isReturning: isReturning,
                                flyT: isFlying ? _flyCurve.transform(v / 0.55) : 0.0,
                                retT: isReturning ? _returnCurve.transform(((v - 0.55) / 0.45).clamp(0.0, 1.0)) : 1.0,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlane({
    required Color color,
    required bool isFlying,
    required bool isReturning,
    required double flyT,
    required double retT,
  }) {
    if (isFlying) {
      final dx = 18.0 * flyT;
      final dy = -16.0 * flyT - 6.0 * math.sin(flyT * math.pi);
      return Opacity(
        opacity: (1.0 - flyT).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.rotate(
            angle: -0.52 * flyT,
            child: Transform.scale(
              scale: 1.0 - 0.35 * flyT,
              child: Icon(Icons.send_rounded, size: 19, color: color),
            ),
          ),
        ),
      );
    }
    if (isReturning) {
      return Opacity(
        opacity: retT.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(-14.0 * (1.0 - retT), 8.0 * (1.0 - retT)),
          child: Transform.scale(
            scale: 0.7 + 0.3 * retT,
            child: Icon(Icons.send_rounded, size: 19, color: color),
          ),
        ),
      );
    }
    return Icon(Icons.send_rounded, size: 19, color: color);
  }
}

class _FlightRingPainter extends CustomPainter {
  const _FlightRingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(1.5), -math.pi / 2, math.pi * 2 * progress.clamp(0.0, 1.0), false, paint);
  }

  @override
  bool shouldRepaint(covariant _FlightRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Hiệu ứng bong bóng tin nhắn mới bật lò xo từ góc dưới chuẩn **Lucian #005**
/// (`u005-pop`: `500ms cubic-bezier(.3, 1.5, .5, 1)` từ `translate(10px, 18px) scale(.6)`).
class LucianMessagePop extends StatefulWidget {
  const LucianMessagePop({super.key, required this.child, required this.isMine, this.animate = true});

  final Widget child;
  final bool isMine;
  final bool animate;

  @override
  State<LucianMessagePop> createState() => _LucianMessagePopState();
}

class _LucianMessagePopState extends State<LucianMessagePop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.spring);
    _curve = CurvedAnimation(parent: _controller, curve: const Cubic(0.3, 1.35, 0.5, 1.0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.animate || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate || MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.isCompleted) return child!;
        final t = _curve.value;
        final dx = (widget.isMine ? 10.0 : -10.0) * (1.0 - t).clamp(0.0, 1.0);
        final dy = 14.0 * (1.0 - t).clamp(0.0, 1.0);
        final scale = (0.72 + 0.28 * t).clamp(0.72, 1.08);
        return Opacity(
          opacity: (_controller.value * 1.6).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(
              scale: scale,
              alignment: widget.isMine ? Alignment.bottomRight : Alignment.bottomLeft,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
