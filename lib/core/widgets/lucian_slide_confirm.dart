// Lucian UX/UI Prompt #462 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#462

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Thanh trượt xác nhận thao tác quan trọng chuẩn **Lucian #462**:
/// kéo nút tròn sang phải để xác nhận (khóa kỳ, thu/chi tiền, kích hoạt khẩn cấp);
/// đồng thời hỗ trợ chạm 2 lần liên tiếp (WCAG 2.2 SC 2.5.7) kèm hướng dẫn hiển thị rõ (`S-23`),
/// trình đọc màn hình TalkBack/VoiceOver (`Semantics.onTap`), bàn phím (`Enter`/`Space`) và giảm chuyển động.
class LucianSlideConfirm extends StatefulWidget {
  const LucianSlideConfirm({
    super.key,
    required this.label,
    required this.confirmedLabel,
    required this.onConfirmed,
    this.destructive = false,
    this.enabled = true,
  });

  final String label;
  final String confirmedLabel;
  final VoidCallback onConfirmed;
  final bool destructive;
  final bool enabled;

  @override
  State<LucianSlideConfirm> createState() => _LucianSlideConfirmState();
}

class _LucianSlideConfirmState extends State<LucianSlideConfirm> with SingleTickerProviderStateMixin {
  static const double _trackHeight = 58;
  static const double _thumbSize = 50;
  static const double _pad = AppSpacing.xxs;
  static const double _confirmProgressThreshold = 0.72;
  static const double _flingVelocityThreshold = 600;

  double _progress = 0;
  double _dragStartProgress = 0;
  double _dragAccumulatedDx = 0;
  bool _confirmed = false;
  bool _armedByTap = false;
  bool _dragging = false;
  Timer? _armResetTimer;
  late final AnimationController _snapController;
  Animation<double>? _snapAnim;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(vsync: this, duration: AppDurations.spring)
      ..addListener(() {
        if (_snapAnim != null && mounted) {
          setState(() => _progress = _snapAnim!.value);
        }
      });
  }

  @override
  void dispose() {
    _armResetTimer?.cancel();
    _snapController.dispose();
    super.dispose();
  }

  void _animateBack() {
    _armResetTimer?.cancel();
    _armedByTap = false;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      setState(() => _progress = 0);
      return;
    }
    _snapAnim = Tween<double>(
      begin: _progress,
      end: 0,
    ).animate(CurvedAnimation(parent: _snapController, curve: const Cubic(0.34, 1.32, 0.5, 1.0)));
    _snapController
      ..reset()
      ..forward();
  }

  void _handleSinglePointerTap() {
    if (_confirmed || !widget.enabled) return;
    if (_armedByTap || MediaQuery.accessibleNavigationOf(context)) {
      _triggerConfirm();
      return;
    }
    AppHaptics.selection();
    _snapController.stop();
    setState(() {
      _armedByTap = true;
      _progress = 0.5;
    });
    _armResetTimer?.cancel();
    _armResetTimer = Timer(AppDurations.bannerAutoAdvance, () {
      if (mounted && !_confirmed && _armedByTap) {
        _animateBack();
      }
    });
  }

  void _triggerConfirm() {
    if (_confirmed || !widget.enabled) return;
    _armResetTimer?.cancel();
    _armedByTap = false;
    AppHaptics.medium();
    setState(() {
      _progress = 1.0;
      _confirmed = true;
    });
    widget.onConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final sem = context.semantic;
    final locale = Localizations.maybeLocaleOf(context)?.languageCode;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final fontScale = MediaQuery.textScalerOf(context).scale(1);
    final effectiveHeight = (_trackHeight + (fontScale > 1.2 ? (fontScale - 1.2) * 26 : 0)).clamp(58.0, 88.0);
    final thumbTop = (effectiveHeight - _thumbSize) / 2;
    final canInteract = widget.enabled && !_confirmed;

    final accent = widget.destructive ? sem.danger : tactile.brandFace;
    final confirmedBg = widget.destructive ? sem.danger : sem.success;
    final accentFg = ThemeData.estimateBrightnessForColor(accent) == Brightness.light
        ? AppPalette.darkBackground
        : Colors.white;
    final confirmedFg = ThemeData.estimateBrightnessForColor(confirmedBg) == Brightness.light
        ? AppPalette.darkBackground
        : Colors.white;
    final activeTrackLabel = _confirmed
        ? widget.confirmedLabel
        : (_armedByTap ? PureL10n.pCoreSlideConfirmArmedPrompt(locale) : widget.label);

    return FocusableActionDetector(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _triggerConfirm()),
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            enabled: canInteract,
            label: activeTrackLabel,
            hint: canInteract ? PureL10n.pCoreSlideConfirmDualHint(locale) : null,
            onTap: canInteract ? _triggerConfirm : null,
            onIncrease: canInteract ? _triggerConfirm : null,
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.hasBoundedWidth ? constraints.maxWidth : 280.0;
                final maxDrag = (maxWidth - _thumbSize - _pad * 2).clamp(1.0, double.infinity);
                final thumbX = _progress * maxDrag;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  dragStartBehavior: DragStartBehavior.down,
                  onTap: canInteract ? _handleSinglePointerTap : null,
                  onHorizontalDragStart: !canInteract
                      ? null
                      : (details) {
                          // Cho phép kéo từ nút tròn hoặc bất kỳ điểm nào thuộc 75% nửa trái thanh trượt
                          // (kể cả thao tác vuốt ngón tay nhanh và `adb shell input swipe` trên máy thật `S-23`).
                          final startX = details.localPosition.dx;
                          if (startX > maxWidth * 0.78 && _progress < 0.25) {
                            _dragging = false;
                            return;
                          }
                          _dragging = true;
                          _armResetTimer?.cancel();
                          _armedByTap = false;
                          _snapController.stop();
                          final pointerProgress = ((startX - _pad - _thumbSize / 2) / maxDrag).clamp(0.0, 1.0);
                          _dragStartProgress = pointerProgress > _progress ? pointerProgress : _progress;
                          _dragAccumulatedDx = 0;
                          setState(() => _progress = _dragStartProgress);
                        },
                  onHorizontalDragUpdate: !canInteract
                      ? null
                      : (details) {
                          if (!_dragging) return;
                          _dragAccumulatedDx += details.delta.dx;
                          final next = (_dragStartProgress + (_dragAccumulatedDx / maxDrag)).clamp(0.0, 1.0);
                          setState(() => _progress = next);
                        },
                  onHorizontalDragEnd: !canInteract
                      ? null
                      : (details) {
                          if (!_dragging) return;
                          _dragging = false;
                          final velocity = details.primaryVelocity ?? 0;
                          if (_progress >= _confirmProgressThreshold ||
                              (velocity >= _flingVelocityThreshold && _progress >= 0.42)) {
                            _triggerConfirm();
                          } else {
                            _animateBack();
                          }
                        },
                  onHorizontalDragCancel: !canInteract
                      ? null
                      : () {
                          if (_dragging) {
                            _dragging = false;
                            _animateBack();
                          }
                        },
                  child: AnimatedContainer(
                    duration: reduced ? Duration.zero : AppDurations.springSlow,
                    curve: const Cubic(0.34, 1.32, 0.5, 1.0),
                    height: effectiveHeight,
                    width: maxWidth,
                    decoration: BoxDecoration(
                      color: _confirmed
                          ? confirmedBg
                          : (theme.brightness == Brightness.dark
                                ? AppPalette.darkSurfaceSubtle
                                : AppPalette.surfaceSubtle),
                      borderRadius: BorderRadius.circular(effectiveHeight / 2),
                      border: Border.all(
                        color: _confirmed ? Colors.transparent : tactile.outlineInteractive,
                        width: AppSizes.borderWidth,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(effectiveHeight / 2),
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          if (!_confirmed)
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              width: (thumbX + _thumbSize + _pad).clamp(_thumbSize, maxWidth),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(effectiveHeight / 2),
                                ),
                              ),
                            ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 58),
                              child: AnimatedOpacity(
                                opacity: _confirmed || _armedByTap ? 1.0 : (1.0 - _progress * 1.1).clamp(0.25, 1.0),
                                duration: reduced ? Duration.zero : AppDurations.micro,
                                child: AppReadableText(
                                  activeTrackLabel,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: _confirmed ? confirmedFg : scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  textAlign: TextAlign.center,
                                  preferSingleLine: fontScale < 1.35,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: _pad + thumbX,
                            top: thumbTop,
                            child: AnimatedContainer(
                              duration: reduced ? Duration.zero : AppDurations.sheet,
                              width: _thumbSize,
                              height: _thumbSize,
                              decoration: BoxDecoration(
                                color: _confirmed
                                    ? confirmedFg.withValues(alpha: 0.18)
                                    : (widget.enabled ? accent : tactile.disabledFace),
                                shape: BoxShape.circle,
                                boxShadow: _confirmed
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: accent.withValues(alpha: 0.34),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                              ),
                              child: Icon(
                                _confirmed
                                    ? Icons.check_rounded
                                    : (_armedByTap ? Icons.touch_app_rounded : Icons.double_arrow_rounded),
                                color: _confirmed ? confirmedFg : (widget.enabled ? accentFg : tactile.onDisabledFace),
                                size: 23,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (canInteract)
            ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _handleSinglePointerTap,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Text(
                    PureL10n.pCoreSlideConfirmDualHint(locale),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
