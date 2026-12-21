// Lucian UX/UI Prompt #019 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#019

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

enum StatusTone { success, warning, danger, info, neutral, primary }

/// Chip trạng thái phẳng chuẩn Green & Sunshine (Spec §6: radius8, padding 8×4, icon 16–18 + chữ).
/// Luôn kết hợp biểu tượng và chữ (WCAG AA — không chỉ dựa vào màu sắc).
class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.label, required this.tone, this.icon, this.dense = false});

  final String label;
  final StatusTone tone;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toneColors(context, tone);
    final resolvedIcon = icon ?? defaultIcon(tone);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: dense ? 9 : 11, vertical: dense ? 4 : 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.chip,
          border: Border.all(color: fg.withValues(alpha: isDark ? 0.42 : 0.28), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(resolvedIcon, size: dense ? 14 : 16, color: fg),
            const SizedBox(width: 5),
            Flexible(
              child: AppReadableText(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w800),
                preferSingleLine: true,
                minSingleLineScale: 0.88,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData defaultIcon(StatusTone tone) => switch (tone) {
    StatusTone.success => Icons.check_circle_outline,
    StatusTone.warning => Icons.schedule,
    StatusTone.danger => Icons.error_outline,
    StatusTone.info => Icons.info_outline,
    StatusTone.neutral => Icons.radio_button_unchecked,
    StatusTone.primary => Icons.bookmark_outline,
  };

  static (Color, Color) toneColors(BuildContext context, StatusTone tone) {
    final s = context.semantic;
    final scheme = Theme.of(context).colorScheme;
    return switch (tone) {
      StatusTone.success => (s.successContainer, s.success),
      StatusTone.warning => (s.warningContainer, s.warning),
      StatusTone.danger => (s.dangerContainer, s.danger),
      StatusTone.info => (s.infoContainer, s.info),
      StatusTone.neutral => (s.neutralContainer, s.neutral),
      StatusTone.primary => (scheme.primaryContainer, scheme.onPrimaryContainer),
    };
  }
}

/// Chip lọc chuẩn Duolingo × **Lucian #019** (`Interest chips multi-select`):
/// giữ `FilterChip(showCheckmark: true)` chuẩn WCAG (`>= 48dp`), bổ sung nhún đàn hồi `0.94` khi chạm
/// và nhịp bật nảy nhẹ (`400ms spring`) mỗi khi chuyển trạng thái chọn.
class AppFilterChip extends StatefulWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.count,
    this.icon,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final int? count;
  final IconData? icon;
  final bool compact;

  @override
  State<AppFilterChip> createState() => _AppFilterChipState();
}

class _AppFilterChipState extends State<AppFilterChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: widget.onSelected == null ? null : (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
        curve: const Cubic(0.34, 1.45, 0.64, 1.0),
        child: FilterChip(
          avatar: (widget.icon != null && !widget.selected) ? Icon(widget.icon, size: 16) : null,
          padding: widget.compact ? EdgeInsets.zero : null,
          labelPadding: widget.compact ? const EdgeInsets.symmetric(horizontal: AppSpacing.xxs) : null,
          label: Text(widget.count == null ? widget.label : '${widget.label} (${widget.count})'),
          selected: widget.selected,
          onSelected: widget.onSelected == null
              ? null
              : (next) {
                  AppHaptics.selection();
                  widget.onSelected!(next);
                },
          showCheckmark: true,
          materialTapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
    );
  }
}
