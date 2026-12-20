import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_skeleton.dart';

/// Khung căn giữa thích ứng cho màn hình rộng / máy tính bảng (`>= 600dp` & `NavigationRail >= 840dp`):
/// giới hạn bề rộng đọc tối ưu (`640dp` cho danh sách/bảng điều khiển, `560dp` cho biểu mẫu nhập liệu)
/// để thẻ, nút bấm và bong bóng hội thoại không bị kéo giãn tràn mép trên iPad / Android Tablet.
class AppResponsiveFrame extends StatelessWidget {
  const AppResponsiveFrame({
    super.key,
    required this.child,
    this.maxWidth = AppSizes.maxContentWidth,
    this.alignment = Alignment.topCenter,
    this.padding,
  });

  /// Khung chuẩn `560dp` dành riêng cho các trang biểu mẫu nhập liệu.
  const AppResponsiveFrame.form({super.key, required this.child, this.alignment = Alignment.topCenter, this.padding})
    : maxWidth = AppSizes.maxFormWidth;

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final inner = padding == null ? child : Padding(padding: padding!, child: child);
    return Align(
      alignment: alignment,
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: inner,
      ),
    );
  }
}

/// Ngăn mở rộng / thu gọn mượt mà cho thanh tìm kiếm và dải bộ lọc nội tuyến:
/// - Kết hợp `ClipRect` + `AnimatedAlign(heightFactor)` (`Spatial`) và `AnimatedOpacity` (`Effects`).
/// - Gỡ hoàn toàn cây con khỏi cây widget khi đã đóng xong (`!expanded && !_keepMounted`) để ô tìm kiếm ẩn
///   không giữ focus bàn phím hoặc lọt vào cây đọc màn hình TalkBack / VoiceOver.
/// - Tự chuyển tức thì (`0ms`) khi người dùng bật `Reduced Motion`.
class AppExpandableBar extends StatefulWidget {
  const AppExpandableBar({
    super.key,
    required this.expanded,
    required this.child,
    this.axisAlignment = -1.0,
    this.padding,
  });

  final bool expanded;
  final Widget child;
  final double axisAlignment;
  final EdgeInsetsGeometry? padding;

  @override
  State<AppExpandableBar> createState() => _AppExpandableBarState();
}

class _AppExpandableBarState extends State<AppExpandableBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeFactor;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.settled,
      reverseDuration: AppDurations.fast,
      value: widget.expanded ? 1.0 : 0.0,
    );
    _sizeFactor = CurvedAnimation(
      parent: _controller,
      curve: AppCurves.spatialStandard,
      reverseCurve: AppCurves.effectsExit,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: AppCurves.effectsStandard,
      reverseCurve: AppCurves.effectsExit,
    );
  }

  @override
  void didUpdateWidget(covariant AppExpandableBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded == oldWidget.expanded) return;
    if (context.shouldReduceMotion) {
      _controller.value = widget.expanded ? 1.0 : 0.0;
    } else if (widget.expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.padding == null ? widget.child : Padding(padding: widget.padding!, child: widget.child);
    if (context.shouldReduceMotion) {
      return widget.expanded ? content : const SizedBox.shrink();
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.isDismissed && !widget.expanded) {
          return const SizedBox.shrink();
        }
        if (_controller.isCompleted && widget.expanded) {
          return child!;
        }
        return ClipRect(
          child: Align(
            alignment: Alignment(0.0, widget.axisAlignment),
            heightFactor: _sizeFactor.value,
            child: FadeTransition(opacity: _opacity, child: child),
          ),
        );
      },
      child: content,
    );
  }
}

/// Chân trang tải thêm phân trang (pagination shimmer footer) đồng bộ nhịp quét với [AppSkeleton],
/// thay thế hoàn toàn `CircularProgressIndicator` xoay thô ở cuối danh sách dài.
class AppLoadMoreFooter extends StatelessWidget {
  const AppLoadMoreFooter({super.key, this.showAvatar = true, this.compact = false});

  final bool showAvatar;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? AppSpacing.xs : AppSpacing.sm),
      child: AppSkeleton(itemCount: 1, lines: compact ? 1 : 2, showAvatar: showAvatar),
    );
  }
}
