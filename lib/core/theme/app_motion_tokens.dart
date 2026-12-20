import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Đường cong chuyển động ngữ nghĩa tách bạch **Spatial** (vị trí, kích thước, tỷ lệ — cho phép
/// đàn hồi nhẹ) và **Effects** (độ mờ `opacity`, màu sắc — đơn điệu `0..1`, tuyệt đối không overshoot)
/// theo chuẩn **Material Design 3 Expressive × Apple HIG**.
abstract final class AppCurves {
  /// Spatial nhanh cho tương tác chạm/nhả vi mô (`scale`, `translate`, icon nảy nhẹ).
  static const Curve spatialFast = Cubic(0.22, 1.16, 0.36, 1.0);

  /// Spatial chuẩn cho mở ngăn tìm kiếm, chuyển tab, trượt thẻ và bottom sheet.
  static const Curve spatialStandard = Cubic(0.20, 0.90, 0.25, 1.0);

  /// Spatial đẩy ngăn xếp điều hướng (`Push navigation stack`).
  static const Curve spatialPush = Cubic(0.30, 0.90, 0.30, 1.0);

  /// Effects chuẩn cho biến thiên `opacity`, `color`, `border` (không bao giờ vượt `[0, 1]`).
  static const Curve effectsStandard = Cubic(0.20, 0.80, 0.20, 1.0);

  /// Effects thoát nhanh (`150ms`) khi đóng lớp phủ hoặc ẩn skeleton.
  static const Curve effectsExit = Curves.easeOut;
}

/// Hệ hằng số lò xo vật lý thực (`SpringDescription`) cho `SpringSimulation` trên Impeller 60/120Hz.
abstract final class AppSprings {
  /// Lò xo phản hồi tức thì khi chạm/nhả nút, thẻ và chip (`stiffness: 520, damping: 28`).
  static const SpringDescription spatialSnappy = SpringDescription(mass: 1.0, stiffness: 520.0, damping: 28.0);

  /// Lò xo biểu cảm cho điểm nhấn Hero, thanh điều hướng giọt nước & onboarding (`stiffness: 380, damping: 22`).
  static const SpringDescription spatialExpressive = SpringDescription(mass: 1.0, stiffness: 380.0, damping: 22.0);

  /// Lò xo êm dịu cho mở rộng khung nội dung và thẻ danh sách (`stiffness: 280, damping: 26`).
  static const SpringDescription spatialGentle = SpringDescription(mass: 1.0, stiffness: 280.0, damping: 26.0);

  /// Lò xo tắt dần tới hạn (`zeta >= 1.0`, không dao động thừa) cho hiệu ứng thị giác nhạy cảm.
  static const SpringDescription effectsCriticallyDamped = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 41.0,
  );
}

/// Tiện ích kiểm tra cài đặt giảm chuyển động toàn cục (`Reduced Motion` & `Accessible Navigation`).
extension MotionAccessibilityX on BuildContext {
  /// `true` khi hệ điều hành bật Giảm chuyển động hoặc Điều hướng trợ năng.
  bool get shouldReduceMotion => MediaQuery.disableAnimationsOf(this) || MediaQuery.accessibleNavigationOf(this);

  /// Trả về `Duration.zero` khi [shouldReduceMotion] bật, ngược lại giữ nguyên [normal].
  Duration motionDuration(Duration normal) => shouldReduceMotion ? Duration.zero : normal;
}

/// Phản hồi nhấn đàn hồi vật lý dùng `SpringSimulation` thật trên `AnimationController.unbounded`:
/// - Cho phép đổi hướng mượt giữa chừng (interruptible velocity retargeting) mà không bị khựng khung hình.
/// - Tự động tắt hoàn toàn khi bật `Reduced Motion` và dừng ticker hữu hạn ngay khi đạt trạng thái cân bằng.
class HnSpringScale extends StatefulWidget {
  const HnSpringScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.965,
    this.spring = AppSprings.spatialSnappy,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;
  final SpringDescription spring;

  @override
  State<HnSpringScale> createState() => _HnSpringScaleState();
}

class _HnSpringScaleState extends State<HnSpringScale> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  void _springTo(double target, {double velocity = 0.0}) {
    if (!mounted) return;
    if (context.shouldReduceMotion) {
      _controller.value = 1.0;
      return;
    }
    final simulation = SpringSimulation(widget.spring, _controller.value, target, velocity);
    _controller.animateWith(simulation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || context.shouldReduceMotion) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _springTo(widget.pressedScale),
      onPointerUp: (_) => _springTo(1.0, velocity: 1.8),
      onPointerCancel: (_) => _springTo(1.0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final s = _controller.value.clamp(0.85, 1.08);
          if ((s - 1.0).abs() < 0.0005 && !_controller.isAnimating) return child!;
          return Transform.scale(scale: s, child: child);
        },
        child: widget.child,
      ),
    );
  }
}
