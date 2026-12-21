# 05_UI_UX_REDESIGN_PLAN.md — Kế Hoạch Nâng Cấp UI/UX, Accessibility, Form & Hiệu Năng Có Kiểm Chứng

- **Mục tiêu:** Nâng điểm chất lượng thực chứng từ **`93.1/100`** lên **`>= 96.5/100`** (`> 9.5/10`) trên toàn bộ 69 màn hình và 7 vai trò mà không phá vỡ bất kỳ hợp đồng API, quy tắc nghiệp vụ mầm non, hay ảnh chuẩn Golden hiện có (`0.00%` sai lệch pixel ngoài ý muốn).

---

## 1. Thứ Tự Ưu Tiên Triển Khai (`PHẦN X — Giai Đoạn 3`)

1. **Ưu tiên 1 — Authentication & Reduce-Motion Safety (`SCR-01..SCR-03`):**
   - Khắc phục triệt để lỗi `AnimatedSize` với `Duration.zero` trên `LoginPage` khi người dùng bật Reduce Motion trên iOS/Android.
2. **Ưu tiên 2 — Navigation Framework & Top-Bar Heading Rotor (`7` Vai Trò / `69` Màn Hình):**
   - Bổ sung `Semantics(header: true)` cho `HnManagementTopBar` (`lib/core/widgets/hn_management_layout.dart`) để trình đọc màn hình VoiceOver/TalkBack nhảy nhanh tới tiêu đề trang ở mọi không gian vai trò.
   - Bọc `RepaintBoundary` quanh lớp vẽ giọt nước `_WaterDropNotchedBarPainter` của `LucianNotchedNavBar` (`lib/core/widgets/lucian_notched_nav_bar.dart`).
3. **Ưu tiên 3 — Các Tác Vụ Tần Suất Cao Của Giáo Viên & Phụ Huynh (`Điểm Danh`, `Sổ Chăm Sóc`, `Đón Trả`, `Tin Nhắn`):**
   - **`LucianLiveCapsule`** (`TeacherAttendancePage`): Sửa nhánh `if (reducedMotion)` tránh lỗi `RenderAnimatedSize`, bổ sung `Semantics(button: canExpand, expanded: ...)` cho cả chế độ ngang và xếp chồng `320dp @ 200%`, cô lập `RepaintBoundary` cho vòng tiến độ `_LiveRingPainter`.
   - **`TeacherCareFieldsSection` & `CareFieldComposerCard`**: Gắn `Semantics(header: true)` cho tiêu đề mục chung, bổ sung `TextInputType.multiline` + `TextInputAction.newline` cho cả 4 ô nhập chăm sóc.
   - **`ChatComposer`, `_EditMessageDialog`, `LucianSlidingPillShelf` & `LucianSendButton`**: Gắn `Semantics(label: l10n.chatInputHint)` + `TextInputType.multiline` cho ô chat, khóa cứng vùng chạm `>= 48×48dp` & fallback `closeButtonTooltip` cho nút thu gọn kệ mẫu câu nhanh, bọc `RepaintBoundary` cho hiệu ứng máy bay cất cánh `LucianSendButton`.
4. **Ưu tiên 4 — Thành Phần Xác Nhận Hệ Trọng, Thông Báo & Biểu Đồ (`Kế Toán`, `Bảo Vệ`, `Hiệu Trưởng`, `Sức Khỏe`):**
   - **`LucianSlideConfirm`**: Đưa `ExcludeSemantics` ra ngoài `GestureDetector` phụ trợ để xóa sạch node chạm ẩn `358×36dp` không nhãn, đảm bảo đạt 100% `androidTapTargetGuideline` (`>= 48×48dp`), `iOSTapTargetGuideline` (`>= 44×44pt`), `labeledTapTargetGuideline` và WCAG 2.2 `2.5.7` (chạm đúp 1 ngón).
   - **`LucianToastCard`**: Gắn `Semantics(liveRegion: !isBack)` cho thông báo toast phía trước theo WCAG 2.2 `4.1.3`.
   - **`LucianChecklistCard`, `LucianMorphBarChart`, `GrowthChartCard`**: Bổ sung `Semantics(header: true)` cho tiêu đề thẻ/bảng dữ liệu và cô lập `RepaintBoundary` quanh `CustomPaint`.
5. **Ưu tiên 5 — Chuẩn Hóa Input Intent & Autofill Trên Biểu Mẫu (`SCR-12`, `SCR-16`, `SCR-27`):**
   - **`PersonalProfileEditPage`**: Bọc `AutofillGroup`, khai báo đầy đủ `AutofillHints` (`name`, `telephoneNumber`, `email`, `fullStreetAddress`, `addressCityAndState`), `TextInputType.streetAddress` / `number`, chuỗi `TextInputAction.next` -> `done`, và `Semantics(button: !locked)` + đệm dọc cho dòng chọn Ngày sinh.
   - **`QuickAddAuthorizedPickerSheet`**: Gắn `Semantics(header: true)`, `AutofillHints.name`, `AutofillHints.telephoneNumber`, và chuỗi `TextInputAction.next` -> `done` (`onSubmitted: _submit`).
   - **`FeedbackFormPage`**: Bổ sung `TextInputType.multiline` + `TextInputAction.newline` cho ô nội dung góp ý.

---

## 2. Cổng Kiểm Chứng Bắt Buộc Sau Triển Khai

1. **Accessibility Guidelines tự động (`flutter_test`):** Vượt qua cả 4 chuẩn `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` ở cả **Light Mode** và **Dark Mode**.
2. **Ma trận Responsive 7 độ rộng (`320`, `360`, `390`, `412`, `480`, `600`, `840dp`):** Kết hợp `100%` và `200%` cỡ chữ, `vi` & `en`, bàn phím mở (`viewInsets.bottom = 320dp`) và `disableAnimations: true` với `0` lỗi tràn khung.
3. **Visual Golden Regression:** `15/15` bài kiểm thử Golden (`14` tệp ảnh PNG chuẩn Sáng/Tối) khớp tuyệt đối.
4. **Simulator E2E (`iPhone 17e`, iOS 26.5):** Chạy `integration_test/app_test.dart` xác minh điều hướng thực tế đủ **7 vai trò** + `UnsupportedRolePage`.
5. **Trọn bộ cổng chất lượng dự án:** `FLUTTER_TEST_CONCURRENCY=6 TZ=UTC bash tools/run_quality_gates.sh --full` đạt `PASS` 100%.
