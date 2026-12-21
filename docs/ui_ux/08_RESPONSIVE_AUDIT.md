# 08_RESPONSIVE_AUDIT.md — Báo Cáo Kiểm Định Responsive, Đa Cỡ Màn Hình (`320..840dp`), Bàn Phím & Cỡ Chữ `200%`

- **Nguyên tắc cốt lõi:** Không hardcode kích thước theo bất kỳ mẫu điện thoại cụ thể nào; mọi quyết định bố cục dựa trên `LayoutBuilder` (`constraints.maxWidth`), `MediaQuery.sizeOf(context)`, `MediaQuery.paddingOf(context)`, `MediaQuery.viewInsetsOf(context)` và `MediaQuery.textScalerOf(context)`.

---

## 1. Ma Trận 7 Độ Rộng Logic Đã Kiểm Thử Tự Động (`PHẦN VI §21`)

Đã kiểm chứng tự động trong `test/qa/goat_master_ui_ux_verification_test.dart` trên cả **Light Mode (`vi`, `100%`)** và **Dark Mode (`en`, `200%` cỡ chữ)**:

| Độ rộng logic (`dp`) | Phân lớp thiết bị đại diện | Lề ngang `screenGutter` | Kiểu điều hướng chính (`RoleShellScaffold`) | Hành vi thích ứng của Component & Trang | Kết quả (`100%` & `200%` chữ) |
|---:|---|---:|---|---|---|
| **`320dp`** | Điện thoại rất nhỏ / màn hình chia đôi hẹp (iPhone SE 1st / WCAG Reflow) | `12dp` | `LucianNotchedNavBar` (tự chuyển sang lưới `Wrap` đa hàng khi chữ `200%`) | `LucianLiveCapsule` tự chuyển sang `_StackedCapsuleContent` khi bề rộng thẻ `< 305dp` hoặc `textScale >= 1.28`; `LucianMorphBarChart` tự chuyển từ cột dọc sang thanh ngang khi mỗi cột `< 48dp`; bộ lọc nhiệm vụ/tab cuộn ngang mượt. | **`PASS` (`0` overflow)** |
| **`360dp`** | Điện thoại Android phổ thông tầm trung | `16dp` | `LucianNotchedNavBar` nổi đáy (`48dp` + `10dp` giọt nước) | Kiểm thử kèm **bàn phím ảo mở (`viewInsets.bottom = 320dp`)** trên `QuickAddAuthorizedPickerSheet`, `CareFieldComposerCard` và `ChatComposer` không che khuất ô đang gõ. | **`PASS` (`0` overflow)** |
| **`390dp`** | Chuẩn iPhone hiện đại (`390×844` — `iPhone 17e` Simulator & bộ 14 ảnh Golden) | `16dp` | `LucianNotchedNavBar` nổi đáy | Hiển thị trọn thẻ anh hùng Điểm danh + Lịch đón + 3 nút tác vụ nhanh + nhóm `Hôm nay của bé` ngay trên màn đầu tiên. | **`PASS` (`15/15` Goldens + Sim E2E)** |
| **`412dp`** | Điện thoại Android màn lớn (Pixel / Samsung Galaxy chuẩn) | `16dp` | `LucianNotchedNavBar` nổi đáy | Nhịp thẻ 2 cột (`Ăn uống / Giấc ngủ`, `Hoạt động / Sức khỏe`) cân đối, vùng chạm ngón cái thoải mái. | **`PASS` (`0` overflow)** |
| **`480dp`** | Điện thoại ngang nhỏ / phablet cỡ lớn | `16dp` | `LucianNotchedNavBar` nổi đáy | Nội dung tự co giãn mượt; biểu mẫu bắt đầu tiếp cận giới hạn đọc tối ưu `560dp`. | **`PASS` (`0` overflow)** |
| **`600dp`** | Máy tính bảng 7–8 inch dọc / điện thoại màn hình gập mở trong | `24dp` | Tự động chuyển sang **`NavigationRail`** bên trái | `AppResponsiveFrame.form` khóa chiều rộng biểu mẫu tại `560dp` căn giữa đỉnh; trang nội dung khóa tại `640dp` để dòng chữ không kéo dài khó đọc. | **`PASS` (`0` overflow)** |
| **`840dp`** | Máy tính bảng 10–12 inch ngang / iPad / macOS window | `32dp` | **`NavigationRail`** bên trái mở rộng thoáng | Giữ vững hệ khung `AppResponsiveFrame` (`640dp` / `560dp`), không kéo giãn méo tỷ lệ thẻ điện thoại trên màn rộng. | **`PASS` (`0` overflow)** |

---

## 2. Kiểm Soát Safe Area, Notch, Home Indicator & Bàn Phím Ảo

1. **Đỉnh màn hình (Status Bar, Notch, Dynamic Island):**
   - `HnManagementTopBar` và `FacebookMenuTopBar` bọc `SafeArea(bottom: false)` bên trong lớp nền `scheme.surface` tràn cạnh (`edge-to-edge`), giúp màu nền tiệp lên đỉnh tai thỏ trong khi tiêu đề và nút bấm luôn nằm dưới vùng an toàn.
2. **Đáy màn hình (Home Indicator & System Gesture Bar):**
   - `LucianNotchedNavBar` tính toán `compactBottomPad` thông minh từ `MediaQuery.paddingOf(context).bottom` (`lucian_notched_nav_bar.dart:179–182`): tiết kiệm chiều cao dư thừa trên iPhone có Home Indicator (giải quyết dứt điểm phản hồi thanh bar dưới quá cao) nhưng vẫn tránh hoàn toàn vùng vuốt hệ thống.
3. **Khi mở bàn phím ảo (`Keyboard Insets`):**
   - Toàn bộ ngăn kéo đáy nhập liệu (`QuickAddAuthorizedPickerSheet`, `StudentNoteSheet`, `LeaveReviewSheet`) cộng `MediaQuery.viewInsetsOf(context).bottom` vào đệm dưới và bọc `SingleChildScrollView`, đảm bảo nút Lưu / Xác nhận luôn cuộn lên trên bàn phím.
   - `AlertDialog` chỉnh sửa tin nhắn (`_EditMessageDialog`) bật `scrollable: true` để không tràn dọc khi xoay ngang hoặc phóng chữ `200%`.

---

## 3. Đa Ngôn Ngữ (`vi` / `en`) & Chống Rớt Dòng Lẻ

- **Đồng bộ tuyệt đối `4,898` khóa ARB `vi` = `4,898` khóa `en`** (+ `845` khóa `PureL10n`), `0` chuỗi tiếng Việt hardcode ngoài `lib/l10n/` (được gác bởi `localization_purity_test.dart`).
- **Xử lý giãn nở văn bản tiếng Anh & tiếng Việt dấu dài:**
  - Bộ lọc nhiệm vụ `StaffTasksPage` và thanh tab `LucianSlidingPillShelf` / `LucianJellyTabs` tự chuyển sang `SingleChildScrollView(scrollDirection: Axis.horizontal)` khi bản dịch tiếng Anh ở `200%` chữ vượt chiều rộng khung.
  - Số đo sức khỏe (`cm`, `kg`), học phí (`₫`) và tỷ lệ sĩ số (`21/24`) giữ đơn vị gắn liền số đo, không bị rớt chữ đơn lẻ xuống dòng.
