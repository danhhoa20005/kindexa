import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/theme/app_colors.dart';

/// Nút pill chính màu xanh lá nổi 3D đồng bộ phong cách nhãn dán viền trắng của màn giới thiệu
/// (`Tiếp tục` / `Bắt đầu`), vùng chạm >= 56dp, có phản hồi nhấn thực và hỗ trợ Light/Dark & 200% font.
class OnboardingGreenPillButton extends StatefulWidget {
  const OnboardingGreenPillButton({super.key, required this.label, required this.onPressed, this.isFinal = false});

  final String label;
  final VoidCallback onPressed;
  final bool isFinal;

  @override
  State<OnboardingGreenPillButton> createState() => _OnboardingGreenPillButtonState();
}

class _OnboardingGreenPillButtonState extends State<OnboardingGreenPillButton> {
  bool _pressed = false;

  static const Color _faceTop = Color(0xFF219E53);
  static const Color _faceBottom = Color(0xFF157F3E);
  static const Color _depthColor = Color(0xFF0D5628);

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final showArrowBadge = textScale < 1.45;
    final lipOffset = _pressed ? 1.0 : AppSpacing.xxs;
    final topShift = _pressed ? 3.0 : 0.0;
    final ringColor = isDark ? Colors.white.withValues(alpha: 0.90) : Colors.white;

    return Semantics(
      button: true,
      label: widget.label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, minHeight: 58),
        child: SizedBox(
          width: double.infinity,
          child: AnimatedPadding(
            duration: reducedMotion ? AppDurations.reducedMotion : const Duration(milliseconds: 90),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(top: topShift),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ringColor,
                borderRadius: AppRadius.chip,
                boxShadow: [
                  BoxShadow(
                    color: AppPalette.ink.withValues(alpha: isDark ? 0.36 : 0.20),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(2.5),
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: _depthColor, borderRadius: AppRadius.chip),
                  child: AnimatedPadding(
                    duration: reducedMotion ? AppDurations.reducedMotion : const Duration(milliseconds: 90),
                    curve: Curves.easeOut,
                    padding: EdgeInsets.only(bottom: lipOffset),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        borderRadius: AppRadius.chip,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_faceTop, _faceBottom],
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: AppRadius.chip,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: widget.onPressed,
                          onHighlightChanged: _setPressed,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                            child: Row(
                              children: [
                                if (showArrowBadge) const SizedBox(width: 34),
                                Expanded(
                                  child: Text(
                                    widget.label,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                                if (showArrowBadge)
                                  ExcludeSemantics(
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.22),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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

/// Nút phụ `Bỏ qua` tinh gọn dạng viên nang kính mờ góc trên phải:
/// giữ vùng chạm chuẩn trợ năng >= 48×48dp nhưng thân nút thanh thoát (cao 36dp), không che nặng nền trời.
class OnboardingSkipPillButton extends StatelessWidget {
  const OnboardingSkipPillButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fgColor = isDark ? Colors.white : const Color(0xFF14532D);
    final bgColor = isDark ? AppPalette.darkSurface.withValues(alpha: 0.82) : Colors.white.withValues(alpha: 0.90);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.26) : Colors.white;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: AppRadius.chip,
                border: Border.all(color: borderColor, width: 1.5),
                boxShadow: [
                  BoxShadow(color: AppPalette.ink.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 3)),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: AppRadius.chip,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPressed,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: fgColor, fontWeight: FontWeight.w800, letterSpacing: 0.1),
                        ),
                        const SizedBox(width: 2),
                        ExcludeSemantics(
                          child: Icon(Icons.chevron_right_rounded, size: 18, color: fgColor.withValues(alpha: 0.82)),
                        ),
                      ],
                    ),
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
