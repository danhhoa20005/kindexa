# 04_BASELINE_AUDIT.md — Báo Cáo Kiểm Toán Nền Tảng Trước Khi Nâng Cấp (`/goat` Baseline)

- **Ngày thực hiện Baseline Audit:** `2026-12-21`
- **Nhánh Git làm việc:** `fix/parent-teacher-quality-2026-12-20` (bảo toàn 100% tệp chưa commit của người dùng).
- **Thông số kỹ thuật dự án thực tế:**
  - Phiên bản ứng dụng: `0.3.4+12`
  - Toolchain: Flutter `3.47.9` · Dart SDK `^3.13.7`
  - Nền tảng mục tiêu: iOS `IPHONEOS_DEPLOYMENT_TARGET = 15.0` · Android `compileSdk = 36` / `targetSdk = 36` / `minSdk = 24`
  - Quy mô mã nguồn: **`28` phân hệ**, **`83` BLoCs / `0` Cubits**, **`69` màn hình (`*_page.dart`)**, **`4,898` khóa ARB `vi`/`en`** (+ `845` khóa `PureL10n`), ngân sách tài nguyên `230` tệp (`6,187,232 / 6,500,000 B`).

---

## 1. Kết Quả Chạy Bộ Quét Tĩnh & Phân Tách Báo Giả (`False Positives` vs `True Findings`)

Chúng tôi đã chạy trực tiếp `scripts/mobile_ux_static_scan.py` (từ `AjnasNB/mobile-app-ux-auditor-skill`) trên `mobile/lib/` và đối chiếu bằng trình phân tích cú pháp Dart đa dòng + bộ kiểm định `meetsGuideline` của `flutter_test`:

| Hạng mục quét từ `mobile_ux_static_scan.py` | Số tín hiệu thô | Kết quả đối chiếu AST Dart thực tế | Nguyên nhân kỹ thuật |
|---|---:|---|---|
| `Icon(` thiếu `contentDescription=` | `540` | **`540` báo giả (`0` lỗi thật)** | Script dùng regex của Jetpack Compose (`contentDescription=`) quét nhầm lên widget `Icon` của Flutter (vốn đi kèm `Text` trong `Row`/`AppButton` hoặc nằm trong `Tooltip`/`Semantics`). |
| `notifications` permission keyword | `284` | **`284` báo giả (`0` lỗi thật)** | Regex `\bnotifications?\b` bắt mọi tên thư mục/lớp `notifications_page.dart`, `NotificationsBloc`. Quyền thông báo thực tế chỉ xin theo ngữ cảnh sau khi đăng nhập thành công. |
| `IconButton(` thiếu nhãn 1 dòng | `92` | **`91` đã có `tooltip:` ở dòng dưới · `1` điểm cần gia cố fallback** | `LucianSlidingPillShelf` nhận `tooltip: widget.closeTooltip` có thể `null` nếu nơi gọi bỏ trống và chưa khóa cứng `BoxConstraints(minWidth: 48, minHeight: 48)`. |
| `TextField(` thô ngoài `AppTextField` | `20` | **`5` điểm cần nâng cấp Input Intent thật sự** | Các ô nhập đa dòng/biểu mẫu trong `ChatComposer`, `_EditMessageDialog`, `CareFieldComposerCard`, `PersonalProfileEditPage`, `QuickAddAuthorizedPickerSheet` và `FeedbackFormPage` còn thiếu `TextInputType.multiline`, `AutofillGroup`/`AutofillHints` hoặc chuỗi `TextInputAction.next/done`. |
| `Image.asset(` trang trí | `6` | **`0` lỗi lộ ảnh nền** (`HnSunlitBackdrop`, `LoginPage`, `SplashPage`, `OnboardingPage` đã bọc `ExcludeSemantics`) | Đã kiểm tra trực tiếp `hn_motion.dart:174` xác nhận `HnSunlitBackdrop` bọc `ExcludeSemantics` + `RepaintBoundary`. |

---

## 2. Sáu Vấn Đề Kỹ Thuật & UX/A11y Thực Tế Phát Hiện Trong Baseline Audit

Khi kiểm toán sâu vượt qua giới hạn của regex tĩnh (kết hợp kiểm thử `meetsGuideline` và `MediaQuery(disableAnimations: true)`), chúng tôi phát hiện **6 điểm hở thực tế** cần khắc phục trực tiếp trong mã nguồn:

1. **[A11Y-P1] Nút chạm ẩn `358×36dp` không nhãn dưới mọi thanh `LucianSlideConfirm` (`lib/core/widgets/lucian_slide_confirm.dart:317`):**
   - Dòng gợi ý chạm 2 lần đặt `ExcludeSemantics` **bên trong** `GestureDetector` thay vì bọc **bên ngoài** `GestureDetector`. Hậu quả: cây ngữ nghĩa sinh ra một `SemanticsNode` mồ côi có `actions: [tap]`, kích thước cao chỉ `36.0dp` (`< 48.0dp` chuẩn Android) và nhãn rỗng `""`, làm trượt cả `androidTapTargetGuideline` lẫn `labeledTapTargetGuideline` trên các màn Sổ quỹ Kế toán và Khẩn cấp Bảo vệ.
2. **[MOTION-P0] Lỗi crash assertion `RenderAnimatedSize` khi người dùng bật Reduce Motion (`lib/core/widgets/lucian_live_capsule.dart:111` & `lib/features/auth/presentation/pages/login_page.dart:253`):**
   - Khi hệ điều hành bật **Giảm chuyển động** (`MediaQuery.disableAnimationsOf(context) == true`), `context.motionDuration(...)` trả về `Duration.zero`. Truyền `Duration.zero` vào `AnimatedSize` trên Flutter `3.47.9` khiến `AnimationController.forward()` hoàn tất đồng bộ ngay bên trong `RenderAnimatedSize.performLayout()`, ném ngoại lệ `A RenderAnimatedSize was mutated in its own performLayout implementation` khi bấm mở rộng `LucianLiveCapsule` hoặc khi đổi biểu ngữ đăng xuất trên `LoginPage`.
3. **[A11Y-P1] Thiếu cờ `Semantics(header: true)` trên thanh tiêu đề chính `HnManagementTopBar` và một số tiêu đề thẻ dữ liệu:**
   - Trong khi `HnPageHeading` và `AppSectionHeader` đã có `header: true`, `HnManagementTopBar` (`hn_management_layout.dart:139` — dùng trên toàn bộ 7 vai trò), tiêu đề kệ `LucianSlidingPillShelf`, tiêu đề `LucianChecklistCard`, tiêu đề `LucianMorphBarChart`, mục chung `TeacherCareFieldsSection` và bảng dữ liệu `GrowthChartCard` chưa gắn `Semantics(header: true)` cho VoiceOver/TalkBack Heading Rotor.
4. **[A11Y-P1] Thông báo `LucianToastCard` chưa tự công bố qua `liveRegion` (WCAG 2.2 SC 4.1.3 Status Messages):**
   - `LucianToastCard` đã giữ mở thông minh khi có focus trợ năng, nhưng phần văn bản thông báo của thẻ phía trước (`depthFromFront == 0`) chưa bọc `Semantics(liveRegion: true)`, khiến trình đọc màn hình không tự đọc thông báo lưu thành công / cảnh báo lỗi.
5. **[A11Y/UX-P2] Viên nang trực tiếp `LucianLiveCapsule` chưa công bố trạng thái đóng/mở (`expanded`) cho trình đọc màn hình:**
   - Vùng thân bấm để bung chi tiết suất ăn chưa gắn `Semantics(button: canExpand, expanded: canExpand ? expanded : null)` trên cả bố cục ngang lẫn bố cục xếp chồng (`320dp @ 200%`).
6. **[FORM & PERF-P2] Thiếu `AutofillHints` / `TextInputType.multiline` trên 6 biểu mẫu & thiếu `RepaintBoundary` quanh 6 `CustomPaint` động:**
   - `PersonalProfileEditPage` và `QuickAddAuthorizedPickerSheet` chưa khai báo `AutofillGroup` / `AutofillHints` (`name`, `telephoneNumber`, `email`, `fullStreetAddress`) và `TextInputAction.next/done`; `ChatComposer`, `_EditMessageDialog`, `CareFieldComposerCard`, `FeedbackFormPage` thiếu `TextInputType.multiline`.
   - 6 vùng `CustomPaint` (`LucianNotchedNavBar`, `LucianLiveCapsule`, `LucianSendButton`, `LucianChecklistCard`, `LucianMorphBarChart`, `GrowthChartCard`) chưa bọc `RepaintBoundary` riêng để cô lập lớp vẽ 60/120Hz.

---

## 3. Điểm Chất Lượng Baseline Trước Khi Sửa (Thang 100 Trọng Số `PHẦN XI`)

| Hạng mục (`Trọng số`) | Điểm Baseline | Lý do trừ điểm tại thời điểm Baseline |
|---|---:|---|
| 1. Information Architecture & Navigation (`12`) | `11.6 / 12` | Luồng 7 vai trò rõ ràng; thiếu `header: true` trên `HnManagementTopBar`. |
| 2. Visual Hierarchy & Layout (`12`) | `11.6 / 12` | Phân cấp thị giác tốt, đã bỏ lời chào thừa và xếp Đỏ trên / Xanh dưới. |
| 3. Design System Consistency (`10`) | `9.6 / 10` | Token đồng bộ cao; 1 nút đóng trên `LucianSlidingPillShelf` thiếu ràng buộc `48dp` mặc định. |
| 4. Typography & Readability (`8`) | `7.8 / 8` | Font Nunito Việt hóa chuẩn, `0` `TextOverflow.ellipsis`. |
| 5. Color & Contrast Light/Dark (`8`) | `7.8 / 8` | Bảng màu Sáng/Tối đạt AA/AAA. |
| 6. Component Quality & States (`10`) | `9.0 / 10` | Biểu mẫu thiếu `AutofillHints` / `TextInputType.multiline` đồng bộ ở 6 nơi. |
| 7. Accessibility (`10`) | `7.8 / 10` | Lỗi nút ẩn `36dp` không nhãn dưới `LucianSlideConfirm`, thiếu `liveRegion` trên `LucianToastCard` và `expanded` trên `LucianLiveCapsule`. |
| 8. Responsive & Multi-screen (`8`) | `7.7 / 8` | Đạt `320dp @ 200%`; cần thêm ma trận kiểm định tự động đủ 7 mốc rộng `320..840dp` + bàn phím mở. |
| 9. Motion & Interaction (`6`) | `5.1 / 6` | Lỗi `RenderAnimatedSize` khi bật Reduce Motion trên `LucianLiveCapsule` & `LoginPage`. |
| 10. Performance (`6`) | `5.3 / 6` | 6 `CustomPaint` động chưa cô lập `RepaintBoundary`. |
| 11. Code Architecture & Maintainability (`5`) | `4.9 / 5` | Clean Architecture + `83 BLoCs / 0 Cubits`, `0` nợ cấu trúc trong `quality_baseline.json`. |
| 12. Business Integrity & Regression Safety (`5`) | `4.9 / 5` | Bảo toàn trọn vẹn RBAC 7 vai trò, đa trường và an toàn dữ liệu trẻ em. |
| **TỔNG ĐIỂM BASELINE** | **`93.1 / 100`** | **Chưa đạt ngưỡng `>= 95.0/100` (`9.5/10`) do 6 vấn đề A11y / Reduce-Motion / Form / Repaint nêu trên.** |
