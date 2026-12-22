// Lucian UX/UI Prompt #436 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#436

import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';
import 'app_text_field.dart';
import 'lucian_trash_painter.dart';

/// Đường cong lò xo vào/ra chuẩn Lucian #436 (`cubic-bezier(.3, 1.45, .5, 1)` & `cubic-bezier(.5, 0, .75, 0)`).
const _kEnterCurve = Cubic(0.3, 1.45, 0.5, 1.0);
const _kExitCurve = Cubic(0.5, 0.0, 0.75, 0.0);
const _kEnterDuration = AppDurations.morph;
const _kTrashDuration = AppDurations.pulseHold;

/// Mở popup hộp thoại chuẩn Lucian #436 với chuyển động lò xo mượt, tự tắt dưới Reduced Motion.
Future<T?> showLucianDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: reducedMotion ? Duration.zero : _kEnterDuration,
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (dialogContext, animation, _, child) {
      if (reducedMotion || MediaQuery.disableAnimationsOf(dialogContext)) return child;
      final isReversing = animation.status == AnimationStatus.reverse;
      final curved = CurvedAnimation(parent: animation, curve: isReversing ? _kExitCurve : _kEnterCurve);
      final fade = CurvedAnimation(
        parent: animation,
        curve: Interval(0.0, isReversing ? 0.8 : 0.55, curve: Curves.easeOut),
      );
      final t = curved.value;
      final dy = isReversing ? 10.0 * (1.0 - t) : 14.0 * (1.0 - t);
      final scale = isReversing ? (0.92 + 0.08 * t) : (0.9 + 0.1 * t);
      return Opacity(
        opacity: fade.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(scale: scale, child: child),
        ),
      );
    },
  );
}

/// Popup xác nhận & thông tin chuẩn Lucian #436 đồng bộ Green & Sunshine v3.0.0:
/// khung phẳng bo 20dp viền 2dp (0 bóng mờ), huy hiệu icon 60×60 bo 18dp (hoạt ảnh nắp thùng rác
/// khi [destructive] = true), 2 nút ngang cân đối đạt chuẩn chạm ≥ 48dp & WCAG 2.2 AA.
class LucianConfirmDialog extends StatefulWidget {
  const LucianConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.subtitle,
    this.confirmLabel,
    this.cancelLabel,
    this.destructive = false,
    this.showCancel = true,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final String message;
  final String? confirmLabel;
  final String? cancelLabel;
  final bool destructive;
  final bool showCancel;
  final IconData? icon;

  @override
  State<LucianConfirmDialog> createState() => _LucianConfirmDialogState();
}

class _LucianConfirmDialogState extends State<LucianConfirmDialog> with SingleTickerProviderStateMixin {
  late final AnimationController _trashController;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _trashController = AnimationController(vsync: this, duration: _kTrashDuration);
  }

  @override
  void dispose() {
    _trashController.dispose();
    super.dispose();
  }

  Future<void> _onConfirm() async {
    if (_busy) return;
    AppHaptics.selection();
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (!widget.destructive || reducedMotion) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _busy = true);
    await _trashController.forward(from: 0);
    if (mounted) Navigator.of(context).pop(true);
  }

  void _onCancel() {
    if (_busy) return;
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final tactile = context.tactile;

    final badgeBg = widget.destructive ? semantic.dangerContainer : scheme.primaryContainer;
    final badgeFg = widget.destructive ? semantic.danger : scheme.onPrimaryContainer;
    final confirmBg = widget.destructive ? tactile.dangerFace : tactile.brandFace;
    final confirmFg = widget.destructive ? tactile.onDangerFace : tactile.onBrandFace;

    return AlertDialog(
      elevation: 0,
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
      ),
      titlePadding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, 0),
      contentPadding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xs, AppSpacing.xl, AppSpacing.lg),
      actionsPadding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LucianDialogBadge(
            backgroundColor: badgeBg,
            foregroundColor: badgeFg,
            surfaceColor: scheme.surface,
            destructive: widget.destructive,
            icon: widget.icon ?? (widget.showCancel ? Icons.help_outline_rounded : Icons.info_outline_rounded),
            animation: _trashController,
          ),
          const SizedBox(height: AppSpacing.md),
          AppReadableText(widget.title, style: theme.textTheme.titleMedium, preferSingleLine: true),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.subtitle != null) ...[
              Text(widget.subtitle!, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(widget.message, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            if (widget.showCancel) ...[
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.minTouch),
                    shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
                    side: BorderSide(color: tactile.outlineInteractive, width: AppSizes.borderWidth),
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: _busy ? null : _onCancel,
                  child: AppReadableText(
                    widget.cancelLabel ?? l10n.commonCancel,
                    textAlign: TextAlign.center,
                    preferSingleLine: true,
                    minSingleLineScale: 0.88,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  elevation: 0,
                  minimumSize: const Size(0, AppSizes.minTouch),
                  shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
                  backgroundColor: confirmBg,
                  foregroundColor: confirmFg,
                  disabledBackgroundColor: confirmBg.withValues(alpha: 0.65),
                  disabledForegroundColor: confirmFg,
                ),
                onPressed: _busy ? null : _onConfirm,
                child: AppReadableText(
                  widget.confirmLabel ?? (widget.showCancel ? l10n.commonConfirm : l10n.commonClose),
                  textAlign: TextAlign.center,
                  preferSingleLine: true,
                  minSingleLineScale: 0.88,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Popup nhập lý do chuẩn Lucian #436 (hoàn tác bàn giao, hủy lịch đón, từ chối bảng công).
class LucianReasonDialog extends StatefulWidget {
  const LucianReasonDialog({
    super.key,
    required this.title,
    required this.label,
    required this.required,
    required this.maxLength,
    this.message,
    this.confirmLabel,
    this.initialValue,
  });

  final String title;
  final String label;
  final String? message;
  final String? confirmLabel;
  final String? initialValue;
  final bool required;
  final int maxLength;

  @override
  State<LucianReasonDialog> createState() => _LucianReasonDialogState();
}

class _LucianReasonDialogState extends State<LucianReasonDialog> {
  late final _controller = TextEditingController(text: widget.initialValue ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final tactile = context.tactile;
    final canSubmit = !widget.required || _controller.text.trim().isNotEmpty;
    final availableHeight = MediaQuery.sizeOf(context).height - MediaQuery.viewInsetsOf(context).bottom;
    final compactVertical = availableHeight < 340;

    return AlertDialog(
      scrollable: true,
      elevation: 0,
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
      ),
      titlePadding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        compactVertical ? AppSpacing.md : AppSpacing.xl,
        AppSpacing.xl,
        0,
      ),
      contentPadding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.lg),
      actionsPadding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!compactVertical) ...[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: BorderRadius.circular(18)),
              alignment: Alignment.center,
              child: Icon(Icons.edit_note_rounded, size: 30, color: semantic.warning),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppReadableText(widget.title, style: theme.textTheme.titleMedium, preferSingleLine: true),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppTextField(
            label: widget.label,
            controller: _controller,
            autofocus: true,
            maxLength: widget.maxLength,
            maxLines: 3,
            minLines: 1,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.minTouch),
                  shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
                  side: BorderSide(color: tactile.outlineInteractive, width: AppSizes.borderWidth),
                  foregroundColor: scheme.onSurface,
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: AppReadableText(
                  l10n.commonCancel,
                  textAlign: TextAlign.center,
                  preferSingleLine: true,
                  minSingleLineScale: 0.88,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  elevation: 0,
                  minimumSize: const Size(0, AppSizes.minTouch),
                  shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
                  backgroundColor: tactile.brandFace,
                  foregroundColor: tactile.onBrandFace,
                  disabledBackgroundColor: tactile.disabledFace,
                  disabledForegroundColor: tactile.onDisabledFace,
                ),
                onPressed: canSubmit ? () => Navigator.of(context).pop(_controller.text.trim()) : null,
                child: AppReadableText(
                  widget.confirmLabel ?? l10n.commonConfirm,
                  textAlign: TextAlign.center,
                  preferSingleLine: true,
                  minSingleLineScale: 0.88,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
