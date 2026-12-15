import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_readable_text.dart';
import 'hn_tactile_button.dart';

enum AppButtonVariant { primary, tonal, outlined, text, danger }

/// Nút bấm chuẩn của Kindexa Green & Sunshine v3.0.0.
///
/// Các biến thể chính (`primary`, `tonal`, `outlined`, `danger`) dùng cơ chế nút tactile
/// đáy cứng 4dp (`HnTactileButton`); biến thể `text` dùng `TextButton` chuẩn với vùng chạm ≥ 48dp.
/// Khi [loading] = true nút tự khóa chống bấm đúp (kết hợp `droppable()` trong BLoC).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (variant == AppButtonVariant.text) {
      final child = loading
          ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2, semanticsLabel: label))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: AppSizes.iconSm), const SizedBox(width: AppSpacing.xs)],
                Flexible(
                  child: AppReadableText(
                    label,
                    textAlign: TextAlign.center,
                    preferSingleLine: true,
                    minSingleLineScale: 0.88,
                  ),
                ),
              ],
            );
      final btn = TextButton(onPressed: loading ? null : onPressed, child: child);
      return expand ? SizedBox(width: double.infinity, child: btn) : btn;
    }

    final kind = switch (variant) {
      AppButtonVariant.primary => HnButtonKind.primary,
      AppButtonVariant.tonal => HnButtonKind.strong,
      AppButtonVariant.outlined => HnButtonKind.secondary,
      AppButtonVariant.danger => HnButtonKind.danger,
      AppButtonVariant.text => HnButtonKind.secondary,
    };

    return HnTactileButton(
      label: label,
      onPressed: onPressed,
      icon: icon,
      kind: kind,
      loading: loading,
      expand: expand,
    );
  }
}

/// Nút FAB mở rộng thích ứng: tự thu gọn thành nút icon 56×56dp có `tooltip`
/// trên màn hẹp (`< 360dp`) hoặc phóng chữ lớn (`>= 150%`) để không bao giờ tràn ngang.
class AppExtendedFab extends StatelessWidget {
  const AppExtendedFab({super.key, required this.label, required this.icon, required this.onPressed});

  final String label;
  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final showExtended = width >= 360 && textScale < 1.5;
    return FloatingActionButton.extended(
      tooltip: label,
      isExtended: showExtended,
      onPressed: onPressed,
      icon: icon,
      label: Text(label),
    );
  }
}
