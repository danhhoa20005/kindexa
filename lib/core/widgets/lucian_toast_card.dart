// Lucian UX/UI Prompt #435 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#435

import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_scale.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';
import 'lucian_toast_badge.dart';

/// Sắc độ thông báo popup toast chuẩn Lucian #435 đồng bộ Green & Sunshine v3.0.0.
enum LucianToastTone { success, info, warning, error }

const kLucianToastHeight = AppSizes.rowOneLineMinHeight;
const kLucianToastEnterCurve = Cubic(0.3, 1.42, 0.52, 1.0);
const kLucianToastEnterDuration = AppDurations.morph;
const kLucianToastExitDuration = AppDurations.navigation;

/// Dữ liệu nội bộ cho từng thẻ toast trong ngăn xếp deck Lucian #435.
class LucianToastEntry {
  LucianToastEntry({
    required this.id,
    required this.message,
    required this.tone,
    required this.duration,
    this.actionLabel,
    this.onAction,
    this.undoneMessage,
  });

  final int id;
  final String message;
  final LucianToastTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? undoneMessage;
  final Duration duration;
  bool undone = false;
}

/// Thẻ toast đơn chuẩn Lucian #435: dấu kiểm tự vẽ nét, thanh thời gian mảnh chạy cạn,
/// vuốt ngang để đóng, hỗ trợ nút Hoàn tác, tôn trọng Reduced Motion và giữ mở khi có focus trợ năng
/// hoặc `accessibleNavigation` trên toast có hành động / cảnh báo / lỗi (`KX-08` / `AT-23, AT-24`).
class LucianToastCard extends StatefulWidget {
  const LucianToastCard({
    super.key,
    required this.item,
    required this.depthFromFront,
    required this.expanded,
    required this.canExpand,
    required this.onToggleExpand,
    required this.onUndo,
    required this.onDismiss,
  });

  final LucianToastEntry item;
  final int depthFromFront;
  final bool expanded;
  final bool canExpand;
  final VoidCallback onToggleExpand;
  final VoidCallback onUndo;
  final VoidCallback onDismiss;

  @override
  State<LucianToastCard> createState() => _LucianToastCardState();
}

class _LucianToastCardState extends State<LucianToastCard> with TickerProviderStateMixin {
  static const Duration _minFocusResumeDuration = Duration(seconds: 3);

  late final AnimationController _enter;
  late final AnimationController _check;
  late final AnimationController _timerBar;
  Timer? _autoDismiss;
  double _dragX = 0;
  bool _dragging = false;
  bool _closing = false;
  bool _hasFocus = false;
  bool _accessibleNavigation = false;
  bool _timerArmedOnce = false;

  bool get _requiresAccessiblePersistence =>
      !widget.item.undone &&
      ((widget.item.actionLabel != null && widget.item.actionLabel!.isNotEmpty) ||
          widget.item.tone == LucianToastTone.error ||
          widget.item.tone == LucianToastTone.warning);

  bool get _shouldHoldOpen => widget.expanded || _hasFocus || (_accessibleNavigation && _requiresAccessiblePersistence);

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(vsync: this, duration: kLucianToastEnterDuration)..forward();
    _check = AnimationController(vsync: this, duration: AppDurations.morph)..forward();
    _timerBar = AnimationController(vsync: this, duration: widget.item.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _accessibleNavigation = MediaQuery.accessibleNavigationOf(context);
    _syncTimerHoldState(resumedFromFocus: false);
  }

  @override
  void didUpdateWidget(covariant LucianToastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.undone && !oldWidget.item.undone) {
      if (!_shouldHoldOpen) {
        _armTimer(AppDurations.copyReset);
      }
      return;
    }
    if (widget.expanded != oldWidget.expanded) {
      _syncTimerHoldState(resumedFromFocus: false);
    }
  }

  void _handleFocusChange(bool focused) {
    if (_hasFocus == focused) return;
    setState(() => _hasFocus = focused);
    _syncTimerHoldState(resumedFromFocus: !focused);
  }

  void _syncTimerHoldState({required bool resumedFromFocus}) {
    if (_closing) return;
    if (_shouldHoldOpen) {
      _pauseTimer();
      return;
    }
    if (_autoDismiss != null) return;
    if (!_timerArmedOnce) {
      _timerArmedOnce = true;
      _armTimer(widget.item.duration);
      return;
    }
    final leftMs = ((1.0 - _timerBar.value) * widget.item.duration.inMilliseconds).round();
    final minMs = resumedFromFocus ? _minFocusResumeDuration.inMilliseconds : 500;
    _armTimer(Duration(milliseconds: leftMs < minMs ? minMs : leftMs));
  }

  void _pauseTimer() {
    _autoDismiss?.cancel();
    _autoDismiss = null;
    _timerBar.stop();
  }

  void _armTimer(Duration duration) {
    _autoDismiss?.cancel();
    _timerBar
      ..duration = duration
      ..forward(from: 0);
    _autoDismiss = Timer(duration, _closeAnimated);
  }

  Future<void> _closeAnimated() async {
    if (_closing || !mounted) return;
    _closing = true;
    _autoDismiss?.cancel();
    _autoDismiss = null;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (!reducedMotion) {
      _enter.duration = kLucianToastExitDuration;
      await _enter.reverse();
    }
    if (mounted) widget.onDismiss();
  }

  @override
  void dispose() {
    _autoDismiss?.cancel();
    _enter.dispose();
    _check.dispose();
    _timerBar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final tactile = context.tactile;
    final l10n = context.l10n;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final holdOpen = _shouldHoldOpen;
    final i = widget.depthFromFront;
    final isBack = !widget.expanded && i > 0;
    final stackScale = widget.expanded ? 1.0 : (1.0 - i * 0.04).clamp(AppTextScale.minAllowedFactor, 1.0);

    final (Color accentColor, IconData? staticIcon) = switch (widget.item.tone) {
      LucianToastTone.success => (tactile.actionStrong, null),
      LucianToastTone.info => (semantic.info, Icons.info_outline_rounded),
      LucianToastTone.warning => (semantic.warning, Icons.warning_amber_rounded),
      LucianToastTone.error => (semantic.danger, Icons.error_outline_rounded),
    };
    final displayMessage = widget.item.undone ? (widget.item.undoneMessage ?? l10n.commonConfirm) : widget.item.message;

    return AnimatedBuilder(
      animation: _enter,
      builder: (context, child) {
        final t = reducedMotion ? 1.0 : kLucianToastEnterCurve.transform(_enter.value);
        final enterX = reducedMotion ? 0.0 : 56.0 * (1.0 - t);
        final enterY = reducedMotion ? 0.0 : -14.0 * (1.0 - t);
        final enterScale = reducedMotion ? 1.0 : 0.92 + 0.08 * t;
        final dragOpacity = (1.0 - (_dragX.abs() / 320.0)).clamp(0.35, 1.0);
        final enterOpacity = reducedMotion ? 1.0 : (_enter.value * 2.0).clamp(0.0, 1.0);
        final rot = _dragging ? (_dragX / 380.0) * 0.08 : 0.0;

        return Opacity(
          opacity: (enterOpacity * dragOpacity).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(_dragX + enterX, enterY),
            child: Transform.rotate(
              angle: rot,
              child: Transform.scale(scale: stackScale * enterScale, alignment: Alignment.topRight, child: child),
            ),
          ),
        );
      },
      child: Focus(
        onFocusChange: _handleFocusChange,
        child: GestureDetector(
          onTap: widget.canExpand ? widget.onToggleExpand : null,
          onHorizontalDragStart: (_) => setState(() => _dragging = true),
          onHorizontalDragUpdate: (d) => setState(() => _dragX += d.delta.dx),
          onHorizontalDragEnd: (d) {
            final vx = d.primaryVelocity ?? 0;
            if (_dragX.abs() > 80 || vx.abs() > 600) {
              _closeAnimated();
              return;
            }
            setState(() {
              _dragging = false;
              _dragX = 0;
            });
          },
          onHorizontalDragCancel: () => setState(() {
            _dragging = false;
            _dragX = 0;
          }),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: tactile.cardShadow, blurRadius: 16, offset: const Offset(0, 6), spreadRadius: -2),
              ],
            ),
            child: Material(
              color: scheme.surface,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: _hasFocus ? tactile.outlineInteractive : tactile.outlineSubtle,
                  width: AppSizes.borderWidth,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kLucianToastHeight),
                child: Stack(
                  children: [
                    AnimatedOpacity(
                      duration: reducedMotion ? Duration.zero : AppDurations.settled,
                      opacity: isBack ? 0.0 : 1.0,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.xxs, AppSpacing.sm),
                        child: Row(
                          children: [
                            LucianToastBadge(
                              accentColor: widget.item.undone ? scheme.onSurfaceVariant : accentColor,
                              surfaceColor: scheme.surface,
                              staticIcon: widget.item.undone ? Icons.undo_rounded : staticIcon,
                              animation: _check,
                              reducedMotion: reducedMotion,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Semantics(
                                liveRegion: !isBack,
                                child: AppReadableText(
                                  displayMessage,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                  preferSingleLine: false,
                                ),
                              ),
                            ),
                            if (widget.item.actionLabel != null && !widget.item.undone) ...[
                              const SizedBox(width: AppSpacing.xxs),
                              TextButton(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                                  tapTargetSize: MaterialTapTargetSize.padded,
                                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                                  backgroundColor: scheme.surfaceContainerLow,
                                  foregroundColor: scheme.onSurface,
                                  textStyle: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () {
                                  AppHaptics.selection();
                                  widget.onUndo();
                                },
                                child: Text(widget.item.actionLabel!),
                              ),
                            ],
                            IconButton(
                              tooltip: l10n.commonClose,
                              constraints: const BoxConstraints(
                                minWidth: AppSizes.minTouch,
                                minHeight: AppSizes.minTouch,
                              ),
                              icon: Icon(Icons.close_rounded, size: 18, color: scheme.onSurfaceVariant),
                              onPressed: _closeAnimated,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!reducedMotion && !holdOpen)
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: 0,
                        child: AnimatedBuilder(
                          animation: _timerBar,
                          builder: (context, _) => Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: (1.0 - _timerBar.value).clamp(0.0, 1.0),
                              child: Container(
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: (widget.item.undone ? scheme.onSurfaceVariant : accentColor).withValues(
                                    alpha: 0.78,
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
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
