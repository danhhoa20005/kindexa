import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_tokens.dart';
import 'app_kit_image.dart';
import 'hoa_nang_kit_assets.dart';

/// Widget hiển thị biểu tượng/minh họa theo chuẩn Clean Architecture.
///
/// Ưu tiên hiển thị bản **PNG sắc nét** từ `Hoa_Nang_App_Asset_Kit` (qua [HoaNangKitAssets.resolvePng])
/// thay cho SVG khi có sẵn hoặc khi truyền trực tiếp tệp `.png`/`.webp`; vẫn hỗ trợ SVG nguyên bản
/// khi bật [forceSvg] hoặc không có bản PNG tương ứng.
class AppSvg extends StatelessWidget {
  const AppSvg({
    super.key,
    required this.asset,
    this.size = 24,
    this.width,
    this.height,
    this.tint,
    this.label,
    this.fit = BoxFit.contain,
    this.fallbackIcon,
    this.forceSvg = false,
  });

  final String asset;
  final double size;
  final double? width;
  final double? height;
  final Color? tint;
  final String? label;
  final BoxFit fit;
  final IconData? fallbackIcon;
  final bool forceSvg;

  @override
  Widget build(BuildContext context) {
    final w = width ?? size;
    final h = height ?? size;
    final resolved = forceSvg ? asset : HoaNangKitAssets.resolvePng(asset);

    if (!resolved.endsWith('.svg')) {
      return AppKitImage(
        asset: resolved,
        width: w,
        height: h,
        fit: fit,
        color: tint,
        label: label,
        fallbackIcon: fallbackIcon,
      );
    }

    return SvgPicture.asset(
      resolved,
      width: w,
      height: h,
      fit: fit,
      colorFilter: tint == null ? null : ColorFilter.mode(tint!, BlendMode.srcIn),
      semanticsLabel: label,
      excludeFromSemantics: label == null,
      placeholderBuilder: (_) => SizedBox(width: w, height: h),
      errorBuilder: (_, _, _) => Icon(
        fallbackIcon ?? Icons.broken_image_outlined,
        size: size,
        color: tint ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Phản hồi nhấn co nhẹ (100ms, scale 0.98) tôn trọng Reduced Motion (Manifesto §12).
///
/// NOTE: Tuyệt đối không chạy ticker vô hạn; khi `disableAnimationsOf(context)`
/// bật thì giữ nguyên tỷ lệ 1.0 không gây chóng mặt.
class AppPressScale extends StatefulWidget {
  const AppPressScale({super.key, required this.child, this.onTap, this.pressedScale = 0.98});

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<AppPressScale> createState() => _AppPressScaleState();
}

class _AppPressScaleState extends State<AppPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;
    final scale = (!reduceMotion && _pressed) ? widget.pressedScale : 1.0;

    return Listener(
      onPointerDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onPointerUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onPointerCancel: widget.onTap == null ? null : (_) => _setPressed(false),
      child: AnimatedScale(
        scale: scale,
        duration: reduceMotion ? Duration.zero : (_pressed ? AppDurations.press : AppDurations.release),
        curve: _pressed ? Curves.easeOutCubic : AppCurves.spatialFast,
        child: widget.child,
      ),
    );
  }
}

/// Khung minh họa trạng thái rỗng/mất mạng đặt kích thước tối ưu và tự co trên màn nhỏ.
class AppStateIllustration extends StatelessWidget {
  const AppStateIllustration({super.key, required this.asset, this.width = 160, this.height = 120, this.fallbackIcon});

  final String asset;
  final double width;
  final double height;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppSvg(asset: asset, width: width, height: height, fallbackIcon: fallbackIcon),
    );
  }
}
