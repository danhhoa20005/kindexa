// Lucian UX/UI Prompt #414 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#414

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Thanh viên thuốc thông báo nổi có thể gấp gọn thành nút ánh sao theo Lucian #414:
/// huy hiệu sao lấp lánh bên trái, dòng tin mới kèm mũi tên hành động và nút × thu gọn mượt
/// (`600ms cubic-bezier(.3,1.25,.45,1)`). Nhấn lại huy hiệu sao để mở rộng.
class LucianAnnouncementPill extends StatefulWidget {
  const LucianAnnouncementPill({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onTap,
    this.dismissTooltip,
    this.expandTooltip,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onTap;
  final String? dismissTooltip;
  final String? expandTooltip;

  @override
  State<LucianAnnouncementPill> createState() => _LucianAnnouncementPillState();
}

class _LucianAnnouncementPillState extends State<LucianAnnouncementPill> {
  bool _minimized = false;

  void _setMinimized(bool value) {
    if (_minimized == value) return;
    AppHaptics.selection();
    setState(() => _minimized = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final starBadge = Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tactile.brandFace, tactile.actionStrong],
        ),
        boxShadow: [
          BoxShadow(color: tactile.brandFace.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Icon(Icons.auto_awesome_rounded, size: 16, color: tactile.onBrandFace),
    );

    final pill = Container(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
      padding: EdgeInsets.fromLTRB(
        _minimized ? 0 : 7,
        _minimized ? 0 : AppSpacing.xs,
        _minimized ? 0 : AppSpacing.xs,
        _minimized ? 0 : AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.chip,
        border: Border.all(color: tactile.outlineSubtle, width: 1.15),
        boxShadow: [BoxShadow(color: tactile.cardShadow, blurRadius: 16, offset: const Offset(0, 6), spreadRadius: -4)],
      ),
      child: Row(
        mainAxisSize: _minimized ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (_minimized)
            Semantics(
              button: true,
              label: widget.expandTooltip ?? widget.title,
              child: InkWell(
                borderRadius: AppRadius.chip,
                onTap: () => _setMinimized(false),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                  child: Center(child: starBadge),
                ),
              ),
            )
          else ...[
            Expanded(
              child: Semantics(
                button: true,
                label: '${widget.title} — ${widget.actionLabel}',
                child: InkWell(
                  borderRadius: AppRadius.input,
                  onTap: widget.onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSizes.minTouch - AppSpacing.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                      child: Row(
                        children: [
                          ExcludeSemantics(child: starBadge),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppReadableText(
                              widget.title,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                              preferSingleLine: true,
                              minSingleLineScale: 0.88,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '${widget.actionLabel} →',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: tactile.linkText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xxs),
            Semantics(
              button: true,
              label:
                  widget.dismissTooltip ??
                  Localizations.of<AppLocalizations>(context, AppLocalizations)?.commonCollapse ??
                  PureL10n.pCoreCollapse(),
              child: InkWell(
                borderRadius: AppRadius.chip,
                onTap: () => _setMinimized(true),
                child: const SizedBox(
                  width: AppSizes.minTouch,
                  height: AppSizes.minTouch,
                  child: Icon(Icons.close_rounded, size: 16),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: reducedMotion
          ? pill
          : AnimatedSize(
              duration: AppDurations.spring,
              curve: const Cubic(0.3, 1.18, 0.45, 1.0),
              alignment: Alignment.centerLeft,
              child: pill,
            ),
    );
  }
}
