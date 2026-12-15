// Lucian UX/UI Prompt #250 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#250

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_readable_text.dart';
import 'lucian_auth_motion.dart';

/// Thanh nổi cảnh báo "Có thay đổi chưa lưu" trượt xuống theo Lucian #250:
/// trượt mượt từ đỉnh (`450ms cubic-bezier(.3,1.3,.5,1)`), lắc đỏ cảnh báo khi người dùng
/// định rời màn hình chưa lưu, và cung cấp nút Hủy / Lưu nhanh gọn.
class LucianUnsavedBar extends StatelessWidget {
  const LucianUnsavedBar({
    super.key,
    required this.visible,
    required this.label,
    this.warned = false,
    this.shakeTrigger = 0,
    this.discardLabel,
    this.saveLabel,
    this.onDiscard,
    this.onSave,
    this.saving = false,
  });

  final bool visible;
  final String label;
  final bool warned;
  final int shakeTrigger;
  final String? discardLabel;
  final String? saveLabel;
  final VoidCallback? onDiscard;
  final VoidCallback? onSave;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final semantic = context.semantic;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final bg = warned
        ? (isDark ? AppPalette.darkDangerAction : AppPalette.dangerAction)
        : (isDark ? AppPalette.darkSurface : semantic.warningContainer);
    final fg = warned
        ? (isDark ? AppPalette.darkOnDangerAction : Colors.white)
        : (isDark ? Colors.white : semantic.warning);
    final lip = warned
        ? (isDark ? AppPalette.darkDangerDepth : AppPalette.dangerDepth)
        : (isDark ? AppPalette.darkOutlineSubtle : Color.lerp(bg, fg, 0.28)!);
    final saveBg = warned ? Colors.white : (isDark ? AppPalette.darkBrandGreen : AppPalette.brandGreen);
    final saveFg = warned ? AppPalette.textPrimary : (isDark ? AppPalette.darkOnBrand : AppPalette.onBrand);
    final hasDiscard = onDiscard != null && discardLabel != null;
    final hasSave = onSave != null && saveLabel != null;
    final hasActions = hasDiscard || hasSave;

    final actionButtons = <Widget>[
      if (hasDiscard)
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: fg,
            backgroundColor: fg.withValues(alpha: 0.10),
            minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
            tapTargetSize: MaterialTapTargetSize.padded,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: saving ? null : onDiscard,
          child: Text(
            discardLabel!,
            style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w800),
          ),
        ),
      if (hasSave)
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: saveBg,
            foregroundColor: saveFg,
            minimumSize: const Size(56, AppSizes.minTouch),
            tapTargetSize: MaterialTapTargetSize.padded,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: saving ? null : onSave,
          child: saving
              ? SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2, color: saveFg))
              : Text(
                  saveLabel!,
                  style: theme.textTheme.labelMedium?.copyWith(color: saveFg, fontWeight: FontWeight.w800),
                ),
        ),
    ];

    return ExcludeSemantics(
      excluding: !visible,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, -1.4),
          duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.spring,
          curve: const Cubic(0.3, 1.2, 0.5, 1.0),
          child: AnimatedOpacity(
            opacity: visible ? 1.0 : 0.0,
            duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.standard,
            child: LucianErrorShake(
              shakeTrigger: shakeTrigger,
              child: Semantics(
                liveRegion: visible,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: AppRadius.buttonRadius,
                    border: Border.all(color: lip, width: 1.5),
                    boxShadow: [BoxShadow(color: lip, offset: const Offset(0, 3))],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stackActions =
                          hasActions &&
                          (textScale >= 1.35 || (constraints.hasBoundedWidth && constraints.maxWidth < 340));
                      if (stackActions) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  warned ? Icons.warning_amber_rounded : Icons.edit_notifications_outlined,
                                  color: fg,
                                  size: 18,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: AppReadableText(
                                    label,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: fg,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    preferSingleLine: false,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              alignment: WrapAlignment.end,
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xxs,
                              children: actionButtons,
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Icon(
                            warned ? Icons.warning_amber_rounded : Icons.edit_notifications_outlined,
                            color: fg,
                            size: 18,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: AppReadableText(
                              label,
                              style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w800),
                              singleLineOnly: true,
                            ),
                          ),
                          for (final btn in actionButtons) ...[const SizedBox(width: AppSpacing.xs), btn],
                        ],
                      );
                    },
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
