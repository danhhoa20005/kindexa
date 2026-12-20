import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Hàng thao tác dùng chung, tự chuyển sang danh sách khi nhãn cần thêm chiều rộng.
class HomeActionRow extends StatelessWidget {
  const HomeActionRow({super.key, required this.actions});
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    if (actions.length == 1) return actions.single;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (box.maxWidth < 280 || scale > (actions.length > 2 ? 1.25 : 1.5)) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpacing.xs, children: actions);
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [for (final action in actions) Expanded(child: action)],
          ),
        );
      },
    );
  }
}

class HomeQuickAction extends StatelessWidget {
  const HomeQuickAction({
    super.key,
    required this.label,
    this.vertical = false,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.onTap,
    this.iconColor,
    this.iconBg,
    this.borderColor,
    this.lipColor,
    this.elevated3d = false,
  });

  final String label;
  final bool vertical;
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? iconBg;
  final Color? borderColor;
  final Color? lipColor;
  final bool elevated3d;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.textScalerOf(context).scale(16) <= 20 && vertical;
    final resolvedBorder = borderColor ?? Color.lerp(bg, fg, 0.16)!;
    final resolvedIconFg = iconColor ?? fg;
    final text = AppReadableText(
      label,
      textAlign: TextAlign.center,
      preferSingleLine: false,
      style: (compact ? Theme.of(context).textTheme.labelMedium : Theme.of(context).textTheme.labelLarge)?.copyWith(
        color: fg,
        fontWeight: FontWeight.w800,
      ),
    );
    final rawIcon = Icon(icon, size: compact ? 20 : 20, color: resolvedIconFg);
    final symbol = iconBg == null
        ? rawIcon
        : Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
            child: rawIcon,
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: resolvedBorder, width: elevated3d ? AppSizes.borderWidth : 1.2),
        boxShadow: elevated3d ? [BoxShadow(color: lipColor ?? resolvedBorder, offset: const Offset(0, 2.5))] : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.buttonRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.xs),
              child: compact
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AppSpacing.xxs,
                      children: [symbol, text],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AppSpacing.xxs,
                      children: [
                        symbol,
                        Flexible(child: text),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
