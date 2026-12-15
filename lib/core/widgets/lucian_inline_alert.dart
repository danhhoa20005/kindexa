// Lucian UX/UI Prompt #072 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#072

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Mức độ ngữ nghĩa của cảnh báo nội tuyến [LucianInlineAlert] (#072).
enum LucianAlertTone { info, warning, danger, success }

/// Cảnh báo nội tuyến có biểu tượng và nhãn cùng tông. Chỉ dùng một lớp
/// AnimatedSize bên ngoài để chế độ giảm chuyển động mở chi tiết ngay.
class LucianInlineAlert extends StatefulWidget {
  const LucianInlineAlert({
    super.key,
    required this.title,
    required this.message,
    this.tone = LucianAlertTone.warning,
    this.icon,
    this.details,
    this.detailsLabel,
    this.progress,
    this.dismissible = false,
    this.onDismissed,
    this.action,
  });

  final String title;
  final String message;
  final LucianAlertTone tone;
  final IconData? icon;
  final String? details;
  final String? detailsLabel;
  final double? progress;
  final bool dismissible;
  final VoidCallback? onDismissed;
  final Widget? action;

  @override
  State<LucianInlineAlert> createState() => _LucianInlineAlertState();
}

class _LucianInlineAlertState extends State<LucianInlineAlert> {
  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  bool _expanded = false;
  bool _dismissed = false;

  void _dismiss() {
    AppHaptics.selection();
    setState(() => _dismissed = true);
    widget.onDismissed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final accent = _accentColor(context);
    final defaultIcon = switch (widget.tone) {
      LucianAlertTone.danger => Icons.error_outline_rounded,
      LucianAlertTone.warning => Icons.warning_amber_rounded,
      LucianAlertTone.success => Icons.check_circle_outline_rounded,
      LucianAlertTone.info => Icons.info_outline_rounded,
    };

    final bg = _containerColor(context);
    final border = Color.lerp(bg, accent, 0.24)!;
    final body = _dismissed
        ? const SizedBox.shrink()
        : AnimatedSlide(
            offset: _dismissed ? const Offset(0.14, 0) : Offset.zero,
            duration: reducedMotion ? Duration.zero : AppDurations.emphasis,
            curve: _ease,
            child: Semantics(
              liveRegion: widget.tone == LucianAlertTone.danger,
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: border, width: AppSizes.borderWidth),
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(9)),
                            child: Icon(
                              widget.icon ?? defaultIcon,
                              size: 16,
                              color: ThemeData.estimateBrightnessForColor(accent) == Brightness.light
                                  ? AppPalette.darkBackground
                                  : Colors.white,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.title,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  widget.message,
                                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface, height: 1.4),
                                ),
                                if (widget.progress != null) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: widget.progress!.clamp(0.0, 1.0),
                                      minHeight: 5,
                                      backgroundColor: accent.withValues(alpha: 0.18),
                                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                                    ),
                                  ),
                                ],
                                if (widget.details != null && widget.details!.isNotEmpty) ...[
                                  InkWell(
                                    onTap: () => setState(() => _expanded = !_expanded),
                                    borderRadius: BorderRadius.circular(8),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: AppSizes.minTouch,
                                        minWidth: AppSizes.minTouch,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: AppReadableText(
                                              _expanded
                                                  ? (Localizations.of<AppLocalizations>(
                                                          context,
                                                          AppLocalizations,
                                                        )?.commonCollapse ??
                                                        PureL10n.pCoreCollapse())
                                                  : (widget.detailsLabel ??
                                                        Localizations.of<AppLocalizations>(
                                                          context,
                                                          AppLocalizations,
                                                        )?.commonDetails ??
                                                        PureL10n.pCoreDetails()),
                                              style: theme.textTheme.labelSmall?.copyWith(
                                                color: accent,
                                                fontWeight: FontWeight.w800,
                                              ),
                                              preferSingleLine: true,
                                              minSingleLineScale: 0.88,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.xxs),
                                          AnimatedRotation(
                                            turns: _expanded ? 0.5 : 0.0,
                                            duration: reducedMotion ? Duration.zero : AppDurations.emphasis,
                                            curve: _spring,
                                            child: Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: accent),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (_expanded)
                                    Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(top: 6),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: scheme.surface,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        widget.details!,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                ],
                                if (widget.action != null) ...[
                                  if (widget.details == null || widget.details!.isEmpty || _expanded)
                                    const SizedBox(height: AppSpacing.xs),
                                  widget.action!,
                                ],
                              ],
                            ),
                          ),
                          if (widget.dismissible)
                            IconButton(
                              tooltip:
                                  Localizations.of<AppLocalizations>(context, AppLocalizations)?.commonDismissAlert ??
                                  PureL10n.pCoreDismissAlert(),
                              constraints: const BoxConstraints(
                                minWidth: AppSizes.minTouch,
                                minHeight: AppSizes.minTouch,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: _dismiss,
                              icon: Icon(Icons.close_rounded, size: 18, color: scheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
    if (reducedMotion) return body;
    return AnimatedSize(duration: AppDurations.spring, curve: _ease, child: body);
  }

  Color _accentColor(BuildContext context) {
    final sem = context.semantic;
    return switch (widget.tone) {
      LucianAlertTone.danger => sem.danger,
      LucianAlertTone.warning => sem.warning,
      LucianAlertTone.success => sem.success,
      LucianAlertTone.info => sem.info,
    };
  }

  Color _containerColor(BuildContext context) {
    final sem = context.semantic;
    return switch (widget.tone) {
      LucianAlertTone.danger => sem.dangerContainer,
      LucianAlertTone.warning => sem.warningContainer,
      LucianAlertTone.success => sem.successContainer,
      LucianAlertTone.info => sem.infoContainer,
    };
  }
}
