import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';

/// Khung bọc icon PNG màu chuẩn **UI/UX Pro Max — Kindexa**:
/// đồng nhất bo góc, viền, đổ bóng 3D nhẹ ở Light Mode và dùng nền sáng dịu ánh trăng
/// (`>= 8:1` tương phản) ở Dark Mode để các nét mực tối trong icon minh họa (như dao/nĩa của
/// `moduleMeal`, gáy sách `stickerBook`, lịch `moduleCalendar`) không bao giờ bị chìm nền.
class HnIconPod extends StatelessWidget {
  const HnIconPod({
    super.key,
    required this.asset,
    required this.tintContainer,
    required this.tintForeground,
    this.size = 48,
    this.iconSize = 31,
    this.borderRadius = 15,
    this.elevated = false,
    this.fallbackIcon,
  });

  /// Tạo nhanh từ cặp màu [ActivityTone].
  factory HnIconPod.fromTone({
    Key? key,
    required String asset,
    required ActivityTone tone,
    double size = 48,
    double iconSize = 31,
    double borderRadius = 15,
    bool elevated = false,
    IconData? fallbackIcon,
  }) {
    return HnIconPod(
      key: key,
      asset: asset,
      tintContainer: tone.container,
      tintForeground: tone.foreground,
      size: size,
      iconSize: iconSize,
      borderRadius: borderRadius,
      elevated: elevated,
      fallbackIcon: fallbackIcon,
    );
  }

  final String asset;
  final Color tintContainer;
  final Color tintForeground;
  final double size;
  final double iconSize;
  final double borderRadius;
  final bool elevated;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Icon có nét mực tối cần nền sáng ngay cả khi thẻ chuyển sang chế độ tối.
    final bgColor = isDark ? Color.lerp(AppPalette.surface, tintForeground, 0.28)! : tintContainer;
    final borderColor = Color.lerp(bgColor, isDark ? AppPalette.ink : tintForeground, 0.16)!;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor, width: 1.0),
          boxShadow: elevated ? [BoxShadow(color: borderColor, offset: const Offset(0, 2))] : null,
        ),
        child: asset.endsWith('.svg')
            ? AppSvg(asset: asset, size: iconSize, fallbackIcon: fallbackIcon)
            : AppKitImage(asset: asset, size: iconSize, fallbackIcon: fallbackIcon),
      ),
    );
  }
}
