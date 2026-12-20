# ANIMATION_SYSTEM.md — Hệ Thống Chuyển Động Vật Lý & Vi Tương Tác Kindexa Mobile

- **Tệp hạt nhân:**
  - `mobile/lib/core/theme/app_motion_tokens.dart` (`AppCurves`, `AppSprings`, `MotionAccessibilityX`, `HnSpringScale`)
  - `mobile/lib/core/theme/app_tokens.dart` (`AppDurations`)
  - `mobile/lib/core/widgets/app_responsive_frame.dart` (`AppExpandableBar`, `AppLoadMoreFooter`)
  - `mobile/lib/core/widgets/async_content.dart` (`LucianSectionSwitcher`, `AsyncContent`)
  - `mobile/lib/core/widgets/lucian_notched_nav_bar.dart` (Thanh điều hướng giọt nước)
  - `mobile/lib/core/widgets/lucian_push_transition.dart`, `hn_stagger_reveal.dart`, `lucian_rolling_metric.dart`, `app_skeleton.dart`

---

## 1. Kiến Trúc Tách Bạch `Spatial` vs `Effects`

Áp dụng nguyên lý vật lý từ **Material Design 3 Expressive** và **Apple HIG**:

1. **Chuyển động Không gian (`Spatial` — vị trí, tỷ lệ thu phóng, chiều cao ngăn mở rộng, rãnh giọt nước):**
   - Được phép đàn hồi nhẹ (*underdamped spring* $\zeta < 1.0$ hoặc đường cong Bezier có điểm kiểm soát $y_1 > 1.0$ như `AppCurves.spatialFast = Cubic(0.22, 1.16, 0.36, 1.0)`).
   - Khi chạy bằng `SpringSimulation` trong `HnSpringScale`, bộ điều khiển dùng `AnimationController.unbounded` để tiếp nhận vận tốc tức thời khi người dùng nhấn-nhả liên tục (*interruptible velocity retargeting*), không bao giờ bị giật về `1.0`.
2. **Chuyển động Thị giác (`Effects` — độ mờ `opacity`, màu nền, màu viền):**
   - Bắt buộc đơn điệu trong đoạn $[0.0, 1.0]$ (`AppCurves.effectsStandard = Cubic(0.20, 0.80, 0.20, 1.0)`, `AppCurves.effectsExit = Curves.easeOut`, hoặc lò xo tắt dần tới hạn `AppSprings.effectsCriticallyDamped` với $\zeta \ge 1.00$).
   - Đảm bảo không bao giờ xảy ra lỗi tràn kênh alpha hoặc nhấp nháy sáng trên Impeller.

---

## 2. Danh Mục Áp Dụng Chuyển Động Theo Từng Khu Vực Giao Diện

| Khu vực giao diện | Thành phần / Kỹ thuật | Duration / Spring | Easing / Physics | Hành vi & Mục đích UX |
|---|---|---|---|---|
| **1. Splash & Offline Recovery** | `SplashPage` + `LucianSectionSwitcher` | `240ms` vào / `150ms` ra | `AppCurves.effectsStandard` | Chuyển mượt sang thẻ khôi phục ngoại tuyến nổi 3D khi mất mạng lúc khởi động mà không chớp trắng. |
| **2. Onboarding Swipe Parallax** | `OnboardingPage` (`AnimatedBuilder` trên `PageController`) | Theo ngón tay thời gian thực / `260ms` nút Tiếp tục | Thị sai ngang `-18dp`, dọc `+8dp`, mờ `0.5..1.0` | Tạo chiều sâu không gian khi vuốt 3 trang giới thiệu; đứng yên tuyệt đối ở trang nghỉ `0/1/2`. |
| **3. Login Stagger & Banner** | `LoginPage` (`HnStaggerReveal` `0..2` + `AnimatedSize`) | `220ms–320ms` | `AppCurves.spatialStandard` | Dẫn mắt tuần tự từ Thương hiệu → Thẻ đăng nhập → Liên kết pháp lý; biểu ngữ hết phiên trượt êm. |
| **4. Water-Drop Bottom Navigation** | `LucianNotchedNavBar` (`CustomPainter` rãnh Bezier + giọt nước nổi) | `AppDurations.navigation` (`260ms`) | Đường cong giọt nước đàn hồi | Rãnh khoét và vòng tròn giọt nước trượt mượt sang tab mới, tôn trọng vùng an toàn cạnh dưới. |
| **5. Segmented Tabs & Sections** | `HnSegmentedTabs` + `LucianSectionSwitcher` | `240ms` vào / `150ms` ra | `Cubic(0.2, 0.8, 0.2, 1.0)` | Áp dụng trên `18` trang phân đoạn (BGH, Bếp, Kế toán, HR, Bảo vệ, Sổ chăm sóc, Chấm công, Brand Kit), giữ cố định đỉnh trái không nhảy vị trí cuộn. |
| **6. Button & Avatar Micro-Interactions** | `AppButton`, `HnSpringScale`, `AppPressScale`, `HnTopBarAccountButton` | Lò xo `stiffness: 520, damping: 28` (`80ms/120ms`) | `AppSprings.spatialSnappy` | Lún nhẹ xuống `0.92–0.965` khi chạm và bật êm về `1.0` với vận tốc nhả tay `1.8`, kèm `AppHaptics.selection()`. |
| **7. Expandable Search & Filter Bars** | `AppExpandableBar` (`ClipRect` + `Align(heightFactor)` + `FadeTransition`) | Mở `220ms` / Đóng `150ms` | `spatialStandard` + `effectsStandard` | Mở/đóng thanh tìm kiếm mượt trên Danh sách lớp, Điểm danh, Đón trả, Tin nhắn, Nhiệm vụ, Menu; tự gỡ cây con khỏi widget tree khi đóng xong. |
| **8. Loading, Skeleton & Pagination** | `AsyncContent`, `AppSkeleton`, `AppLoadMoreFooter` | Chu kỳ quét hữu hạn khi hiển thị | `effectsStandard` | Gộp `initial`/`loading` vào 1 khóa chung không nhấp nháy kép; thay thế toàn bộ `23` spinner bảng/sheet/footer. |
| **9. Home Dashboard Choreography** | `ParentHomePage` & `TeacherHomePage` (`HnStaggerReveal` `0..4`) | Lệch pha mỗi khối `45ms` | `spatialStandard` | Các khối thông tin trong ngày xuất hiện nhịp nhàng từ trên xuống trong lần mở đầu tiên, không khóa thao tác chạm. |
| **10. KPI Rolling Counters** | `LucianRollingMetric` (`AccountantHomePage`, `PrincipalHomePage`) | `AppDurations.progress` (`320ms`) | `effectsStandard` | Con số tài chính và sĩ số lăn mượt khi đổi tháng hoặc làm mới dữ liệu. |
| **11. Push Page Transitions & Sheets** | `LucianPushTransitionsBuilder` & `showAppBottomSheet` | `260ms` / `280ms` | `AppCurves.spatialPush` | Chuyển trang ngang tự nhiên trên Android và giữ cử chỉ vuốt cạnh trái chuẩn Cupertino trên iOS. |
| **12. Empty, Error & Toast Feedback** | `AppEmptyState`, `AppErrorState`, `showLucianPopupToast` | `220ms–250ms` | `effectsStandard` | Minh họa phù hợp vai trò (ẩn mascot trên không gian Giáo viên/Nhân sự nhờ `RoleVisualStyle.staff`). |

---

## 3. Quản Lý Vòng Đời (Lifecycle) & Hỗ Trợ `Reduce Motion` 100%

1. **Không rò rỉ Ticker / GPU Layer:**
   - Mọi `AnimationController` trong `HnSpringScale`, `AppExpandableBar`, `AppSkeleton`, `HnStaggerReveal` đều gọi `.dispose()` nghiêm ngặt và không giữ `Transform.scale` hay `Opacity` dư thừa khi đã về trạng thái nghỉ (`(s - 1.0).abs() < 0.0005 && !_controller.isAnimating` trả thẳng `child!`).
2. **Tuân thủ tuyệt đối `Reduced Motion` (`MotionAccessibilityX`):**
   - Khi hệ điều hành bật **Giảm chuyển động** (`MediaQuery.disableAnimationsOf(context)`) hoặc **Điều hướng trợ năng** (`MediaQuery.accessibleNavigationOf(context)`):
     - `context.shouldReduceMotion` trả về `true` và `context.motionDuration(...)` trả về `Duration.zero`.
     - `HnSpringScale` bỏ qua hoàn toàn `Listener` & `AnimatedBuilder`, trả trực tiếp `widget.child`.
     - `AppExpandableBar`, `LucianSectionSwitcher`, `AsyncContent` và `OnboardingPage` chuyển trạng thái tức thì (`0ms`) không có bất kỳ hiệu ứng trượt/nảy nào gây chóng mặt.
   - Đã kiểm chứng tự động bằng kiểm thử widget tại `test/qa/goat_design_system_motion_responsive_test.dart` và `test/core/widgets/lucian_a11y_reduced_motion_test.dart`.
