# 09_ANIMATION_GUIDELINES.md — Hệ Thống Chuyển Động, Micro-interaction & Hiệu Năng Khung Hình 60/120Hz

- **Triết lý chuyển động Kindexa:** Mỗi chuyển động phải phục vụ ít nhất **1 trong 4 mục đích nghiệp vụ** (Phản hồi chạm tức thời · Định hướng không gian giữa các phân mục · Nhấn mạnh thay đổi trạng thái quan trọng · Làm dịu quá trình chờ tải). Tuyệt đối không dùng hiệu ứng lặp vô tận gây rối mắt hoặc làm chậm thao tác điểm danh/đón trả của giáo viên.
- **Tối giản dependency (`PHẦN VII §24`):** Sử dụng trực tiếp `SpringSimulation` vật lý của Flutter SDK, Implicit Animations, `CustomPainter` và gói chính thức `animations: ^3.0.0` đã có sẵn — không cài thêm package nặng bên ngoài.

---

## 1. Bảng Motion Tokens Chuẩn Hóa (`lib/core/theme/app_tokens.dart` & `app_motion_tokens.dart`)

Quy tắc kiểm định tĩnh **`XUI-17`** cấm viết `Duration(milliseconds: ...)` thô bên trong toàn bộ `lib/core/widgets/lucian_*.dart`.

| Token (`AppDurations`) | Thời lượng | Đường cong đi kèm (`AppCurves` / Spring) | Mục đích & Khu vực áp dụng | Tần suất (`Frequency Gate`) |
|---|---:|---|---|---|
| `AppDurations.micro` | `90–110ms` | `Curves.easeOut` | Đổi độ mờ nhãn thanh trượt, phản hồi chạm tức thời ngay khi đặt ngón tay | Rất cao (hàng trăm lần/ngày) |
| `AppDurations.release` / `settled` | `140–180ms` | `Cubic(0.34, 1.45, 0.64, 1.0)` | Nhả nút bấm (`HnSpringScale`, `LucianSendButton`), ổn định độ mờ thẻ | Cao |
| `AppDurations.navigation` / `medium` | `220–260ms` | `AppCurves.effectsStandard` (đơn điệu, không vọt lố) | Chuyển trạng thái màu nền, đóng thông báo toast, băng rôn ngoại tuyến | Trung bình |
| `AppDurations.sheet` / `emphasis` | `280–340ms` | `AppCurves.spatialStandard` | Mở ngăn kéo đáy, đổi thông điệp hoàn tất checklist, mở biểu ngữ | Trung bình |
| `AppDurations.spring` / `springSlow` | `420–500ms` | `Curves.easeOutBack` / `Cubic(0.34, 1.45, 0.64, 1.0)` | Trượt giọt nước `LucianNotchedNavBar`, trượt viên nang `LucianSlidingPillShelf`, kéo trả `LucianSlideConfirm` | Vừa phải (chuyển tab / chốt thao tác) |
| `AppDurations.morph` / `success` | `550–680ms` | `Cubic(0.30, 1.32, 0.50, 1.0)` | Bung chi tiết `LucianLiveCapsule`, máy bay gửi tin `LucianSendButton`, vòng tròn hoàn tất 100% đầu việc | Thấp – Điểm nhấn có thưởng |

---

## 2. Hai Quy Tắc Kỹ Thuật Sống Còn Cho Độ Ổn Định Flutter 3.47

1. **Tách tuyệt đối Spatial Spring khỏi Opacity/Color Curve:**
   - Lò xo không gian có độ vọt lố (`overshoot > 1.0`, ví dụ `Cubic(0.34, 1.45, 0.64, 1.0)`) **chỉ được phép** điều khiển vị trí (`Transform.translate`), tỷ lệ (`Transform.scale`) hoặc kích thước.
   - Độ mờ (`Opacity` / `FadeTransition`) và màu sắc **bắt buộc** dùng đường cong đơn điệu trong `[0.0, 1.0]` (`AppCurves.effectsStandard` / `Curves.easeOutCubic`), ngăn triệt để lỗi assertion `CurvedAnimation` vượt ngưỡng `1.0` (đã chuẩn hóa trong `LucianJellyTabs`).
2. **Không bao giờ truyền `Duration.zero` vào `AnimatedSize` khi bật Reduce Motion:**
   - Khi `MediaQuery.disableAnimationsOf(context) == true`, mọi widget co giãn kích thước (`HnCollapsibleSection`, `LucianApprovalCard`, `LucianInlineAlert`, `LucianRollingBanner`, `LucianLiveCapsule`, `LoginPage`) đều rẽ nhánh trả trực tiếp widget con (`if (reducedMotion) return child;`), vừa phản hồi tức thì `0ms` đúng chuẩn trợ năng vừa tránh lỗi `RenderAnimatedSize` tự đánh dấu dirty trong `performLayout()`.

---

## 3. Cô Lập Lớp Vẽ 60/120Hz (`RepaintBoundary`) & Haptics Có Nguyên Nhân

- **Cô lập `RepaintBoundary` trên 7 lớp đồ họa/chuyển động:**
  1. `HnSunlitBackdrop` (`hn_motion.dart:175`) — cô lập lớp nền minh họa đầu trang.
  2. `LucianNotchedNavBar` (`lucian_notched_nav_bar.dart:259`) — cô lập canvas giọt nước `_WaterDropNotchedBarPainter` khỏi hàng nhãn tab.
  3. `LucianLiveCapsule` (`lucian_live_capsule.dart:198 & 290`) — cô lập vòng tiến độ `_LiveRingPainter`.
  4. `LucianSendButton` (`lucian_send_button.dart:94`) — cô lập toàn bộ hoạt cảnh máy bay cất cánh khỏi ô nhập tin nhắn `ChatComposer`.
  5. `LucianChecklistCard` (`lucian_checklist_card.dart:177`) — cô lập vòng tiến độ `LucianProgressRingPainter`.
  6. `LucianMorphBarChart` (`lucian_morph_bar_chart.dart:184`) — cô lập đường trung bình nét đứt `_DashedLinePainter`.
  7. `GrowthChartCard` (`growth_chart_card.dart:87`) — cô lập biểu đồ đường `GrowthChartPainter`.
- **Phản hồi xúc giác (`AppHaptics`):** Chỉ kích hoạt đúng sự kiện nhân quả (`selection` khi đổi tab/chọn mẫu câu, `light` khi bung viên nang/gửi tin, `medium` khi chốt `LucianSlideConfirm`), không bao giờ rung khi cuộn danh sách thụ động.
