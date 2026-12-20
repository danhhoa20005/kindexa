import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Biến thể nút tactile chuẩn Sunlit Meadow v4.0.
enum HnButtonKind { primary, strong, secondary, danger }

/// Nút tactile đáy cứng 4dp bóng sáng nhẹ kiểu hiện đại:
/// hạ mặt +4dp khi nhấn trong 80/120ms với gradient lục bảo mượt và bóng nén nhẹ,
/// cố định vùng chạm & layout xung quanh, hỗ trợ bàn phím Space/Enter và Reduced Motion.
class HnTactileButton extends StatefulWidget {
  const HnTactileButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = HnButtonKind.primary,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final HnButtonKind kind;
  final bool loading;
  final bool expand;

  @override
  State<HnTactileButton> createState() => _HnTactileButtonState();
}

class _HnTactileButtonState extends State<HnTactileButton> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _activate() {
    if (!_enabled) return;
    AppHaptics.selection();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final active = _enabled;
    final depth = active ? AppSizes.buttonDepth : 0.0;
    final pressedOffset = (_pressed && active) ? depth : 0.0;

    final (Color faceColor, Color? faceTop, Color fgColor, Color lipColor, Color? borderColor) = switch ((
      widget.kind,
      active,
    )) {
      (_, false) => (tactile.disabledFace, null, tactile.onDisabledFace, tactile.disabledFace, null),
      (HnButtonKind.primary, true) => (tactile.brandFace, null, tactile.onBrandFace, tactile.brandDepth, null),
      (HnButtonKind.strong, true) => (
        tactile.actionStrong,
        null,
        tactile.onActionStrong,
        theme.brightness == Brightness.dark ? AppPalette.macawDepth : const Color(0xFF005687),
        null,
      ),
      (HnButtonKind.secondary, true) => (
        scheme.surface,
        null,
        tactile.linkText,
        tactile.secondaryDepth,
        tactile.outlineSubtle,
      ),
      (HnButtonKind.danger, true) => (tactile.dangerFace, null, tactile.onDangerFace, tactile.dangerDepth, null),
    };

    final focusRingColor = theme.brightness == Brightness.dark ? AppPalette.darkFocusRing : AppPalette.focusRing;
    final duration = reducedMotion
        ? AppDurations.reducedMotion
        : (_pressed ? AppDurations.press : AppDurations.release);

    final content = AnimatedSwitcher(
      duration: reducedMotion ? AppDurations.reducedMotion : const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOut,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: Tween<double>(begin: 0.82, end: 1.0).animate(anim), child: child),
      ),
      child: widget.loading
          ? SizedBox.square(
              key: const ValueKey('loading'),
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: fgColor, semanticsLabel: widget.label),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: AppSizes.iconSm + 2, color: fgColor),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Flexible(
                  child: AppReadableText(
                    widget.label,
                    textAlign: TextAlign.center,
                    preferSingleLine: true,
                    minSingleLineScale: 0.88,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.25,
                    ),
                  ),
                ),
              ],
            ),
    );

    final resolvedTop = faceTop == null
        ? null
        : (_hovered && active ? Color.alphaBlend(fgColor.withValues(alpha: 0.06), faceTop) : faceTop);
    final resolvedFace = _hovered && active ? Color.alphaBlend(fgColor.withValues(alpha: 0.05), faceColor) : faceColor;

    final buttonBody = FocusableActionDetector(
      enabled: active,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _activate())},
      child: Semantics(
        button: true,
        enabled: active,
        liveRegion: widget.loading,
        label: widget.label,
        child: MouseRegion(
          cursor: active ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: DecoratedBox(
            // Dùng BoxShadow ngoài cho focus ring để tuyệt đối không làm xê dịch layout (0px layout shift).
            decoration: _focused
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.button + 2),
                    boxShadow: [BoxShadow(color: focusRingColor, spreadRadius: 2.5)],
                  )
                : const BoxDecoration(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: active ? (_) => _setPressed(true) : null,
              onTapUp: active
                  ? (_) {
                      _setPressed(false);
                      _activate();
                    }
                  : null,
              onTapCancel: () => _setPressed(false),
              child: IntrinsicHeight(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Đáy cứng 4dp đặc trưng Duolingo (0-blur tactile lip, không bóng mờ đục)
                    if (depth > 0)
                      Positioned.fill(
                        top: depth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: lipColor, borderRadius: AppRadius.buttonRadius),
                        ),
                      ),
                    // Mặt nút dịch chuyển theo trục Y (+4dp khi nhấn) mà không thay đổi hit box ngoài.
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.buttonDepth),
                      child: AnimatedContainer(
                        duration: duration,
                        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
                        transform: Matrix4.translationValues(0, pressedOffset, 0),
                        constraints: const BoxConstraints(
                          minWidth: AppSizes.minTouch,
                          minHeight: AppSizes.buttonFaceMinHeight,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: resolvedTop == null ? resolvedFace : null,
                          gradient: resolvedTop == null
                              ? null
                              : LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [resolvedTop, resolvedFace],
                                ),
                          borderRadius: AppRadius.buttonRadius,
                          border: borderColor == null
                              ? null
                              : Border.all(color: borderColor, width: AppSizes.borderWidth),
                        ),
                        alignment: widget.expand ? Alignment.center : null,
                        child: widget.expand ? content : Align(widthFactor: 1.0, heightFactor: 1.0, child: content),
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

    return widget.expand ? SizedBox(width: double.infinity, child: buttonBody) : buttonBody;
  }
}
