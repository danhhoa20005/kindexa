# 07_ACCESSIBILITY_AUDIT.md — Báo Cáo Kiểm Định Accessibility (WCAG 2.2 AA, Apple HIG & Android TalkBack/VoiceOver)

- **Phạm vi kiểm định:** Toàn bộ thành phần dùng chung (`lib/core/widgets/`), luồng Phụ huynh, Giáo viên và 5 vai trò Vận hành trên cả **Light Mode** và **Dark Mode**.
- **Bài kiểm thử tự động mới bổ sung:** `test/qa/goat_master_ui_ux_verification_test.dart` kết hợp bộ test trợ năng hiện hữu trong `test/` (`app_readable_text_and_scale_test.dart`, `accessibility_*`).

---

## 1. Kết Quả Kiểm Định 4 Guideline Chính Thức Của Flutter (`flutter_test`)

Đã chạy trực tiếp với `tester.ensureSemantics()` trên cả **Light Mode** và **Dark Mode**:

| Guideline chính thức của `flutter_test` | Tiêu chuẩn kiểm tra | Kết quả trước khi sửa | Kết quả sau khi sửa | Bằng chứng khắc phục |
|---|---|---|---|---|
| `androidTapTargetGuideline` | Mọi node tương tác có kích thước `>= 48.0 × 48.0 dp` | **FAIL** (`Size(358.0, 36.0)` tại node gợi ý dưới `LucianSlideConfirm`) | **`PASS` (Light & Dark)** | Đưa `ExcludeSemantics` bọc ra ngoài `GestureDetector` phụ trợ trong `lib/core/widgets/lucian_slide_confirm.dart:317` (giữ nguyên chạm vật lý, xóa node mồ côi `36dp`). |
| `iOSTapTargetGuideline` | Mọi node tương tác có kích thước `>= 44.0 × 44.0 pt` | **FAIL** (`36.0 < 44.0` tại cùng vị trí) | **`PASS` (Light & Dark)** | Toàn bộ nút, chip, tab, ô nhập đạt `AppSizes.minTouch = 48.0`. |
| `labeledTapTargetGuideline` | Mọi vùng chạm có nhãn ngữ nghĩa không rỗng cho TalkBack/VoiceOver | `1` nguy cơ rỗng nếu `LucianSlidingPillShelf.closeTooltip == null` + node `LucianSlideConfirm` | **`PASS` (Light & Dark)** | Thêm fallback `MaterialLocalizations.of(context).closeButtonTooltip` và khóa cứng `48×48dp` trong `lib/core/widgets/lucian_sliding_pill_shelf.dart:131`. |
| `textContrastGuideline` | Độ tương phản văn bản tối thiểu `4.5:1` (chữ thường) / `3.0:1` (chữ lớn) trên nền thực tế | `PASS` | **`PASS` (Light & Dark)** | Đã xác minh trên cả nền kem `#FFFDF7`/`#FAF4E4` và nền tối `#17242B`/`#101A1F`, kể cả viên nang mực tối `LucianLiveCapsule`. |

---

## 2. Đối Chiếu Chi Tiết Theo Từng Tiêu Chí WCAG 2.2 AA & Quy Chuẩn Nền Tảng

| Tiêu chí WCAG 2.2 / Nền tảng | Yêu cầu kỹ thuật | Cách triển khai thực tế trong Kindexa Mobile | Trạng thái |
|---|---|---|---|
| **1.1.1 Non-text Content** | Ẩn ảnh trang trí khỏi trình đọc màn hình; gắn nhãn đầy đủ cho biểu đồ & icon có nghĩa | `HnSunlitBackdrop` (`hn_motion.dart:174`), logo top-bar (`hn_management_layout.dart:125`) và ảnh nền `Splash`/`Onboarding`/`Login` bọc `ExcludeSemantics`; `GrowthChartCard` cung cấp tóm tắt ngữ nghĩa + bảng số liệu chữ thật bên dưới. | `PASS` |
| **1.3.1 Info and Relationships (Heading Rotor)** | Khai báo phân cấp tiêu đề để VoiceOver/TalkBack duyệt nhanh theo Heading | `Semantics(header: true)` đồng bộ trên `HnManagementTopBar`, `HnPageHeading`, `AppSectionHeader`, `LucianSlidingPillShelf`, `LucianChecklistCard`, `LucianMorphBarChart`, `TeacherCareFieldsSection`, `GrowthChartCard`, `QuickAddAuthorizedPickerSheet`. | `PASS` |
| **1.3.5 Identify Input Purpose** | Khai báo mục đích ô nhập liệu cho trình quản lý mật khẩu & tự điền hệ điều hành | `LoginForm` (`username`, `password`), `PersonalProfileEditPage` (`AutofillGroup` + `name`, `telephoneNumber`, `email`, `fullStreetAddress`, `addressCityAndState`), `QuickAddAuthorizedPickerSheet` (`name`, `telephoneNumber`). | `PASS` |
| **1.4.1 Use of Color** | Không truyền đạt trạng thái chỉ bằng màu sắc | Thẻ điểm danh Đỏ/Xanh lá luôn đi kèm chữ trạng thái (`Chưa đến` / `Có mặt`) + icon; cảnh báo dị ứng kèm biểu tượng y tế + mức độ bằng chữ; biểu đồ tăng trưởng kèm bảng số liệu. | `PASS` |
| **1.4.4 Resize Text & 1.4.10 Reflow** | Phóng chữ `200%` trên chiều rộng `320dp` không mất nội dung, không cuộn ngang cưỡng bức toàn trang | `AppReadableText` + `0` `TextOverflow.ellipsis` trên văn bản nghiệp vụ; `AppTextField` tự tách nhãn nổi thành nhãn tĩnh phía trên khi chữ phóng lớn (`scale(16) >= 22`); `LucianNotchedNavBar` tự gập sang `Wrap` nhiều hàng. | `PASS` |
| **2.1.1 Keyboard & Switch Access** | Điều hướng được bằng bàn phím ngoài / Switch Access | `LucianNotchedNavBar`, `LucianJellyTabs`, `LucianSlidingPillShelf` hỗ trợ phím mũi tên Trái/Phải; `LucianSlideConfirm` hỗ trợ `Enter`/`Space`; chuỗi biểu mẫu nối `TextInputAction.next` -> `done`. | `PASS` |
| **2.2.1 Timing Adjustable** | Không tự đóng thông báo quan trọng trước khi người dùng trợ năng kịp đọc | `LucianToastCard` (`lucian_toast_card.dart:92`) tự động **tạm dừng bộ đếm đóng** khi đang có focus hoặc khi `MediaQuery.accessibleNavigationOf(context)` bật trên toast có nút Hoàn tác / Cảnh báo / Lỗi. | `PASS` |
| **2.3.3 Animation from Interactions (Reduce Motion)** | Tôn trọng cài đặt Giảm chuyển động của iOS/Android | Mọi chuyển động kiểm tra `MediaQuery.disableAnimationsOf(context)`; đã sửa dứt điểm lỗi `RenderAnimatedSize` khi `disableAnimations: true` trên `LucianLiveCapsule` và `LoginPage`. | `PASS` |
| **2.5.7 Dragging Movements** | Mọi thao tác kéo trượt có phương án chạm đơn tương đương | `LucianSlideConfirm` hỗ trợ chạm đúp 1 ngón (hoặc chạm 1 lần khi `accessibleNavigation` bật) kèm dòng hướng dẫn hiển thị rõ dưới thanh trượt; `LucianToastCard` có nút Đóng `48×48dp` bên cạnh thao tác vuốt ngang. | `PASS` |
| **4.1.2 Name, Role, Value & 4.1.3 Status Messages** | Thành phần tùy biến công bố rõ tên, vai trò, trạng thái đóng/mở, và thông báo trạng thái tự đọc | `LucianLiveCapsule` công bố `isButton` + `Tristate.isFalse/isTrue` cho `isExpanded`; `ChatComposer` gắn `Semantics(label: l10n.chatInputHint)`; `LucianToastCard` gắn `Semantics(liveRegion: !isBack)`. | `PASS` |

---

## 3. Giới Hạn Kiểm Định Trung Thực (`PHẦN VI §22` & `PHẦN XI`)

- **Đã kiểm chứng tự động + Simulator:** Toàn bộ cây ngữ nghĩa (`SemanticsNode`), tỷ lệ tương phản, kích thước vùng chạm `48dp`/`44pt`, cờ `isHeader` / `isLiveRegion` / `isExpanded`, phóng chữ `200%` và Reduce Motion đã được kiểm chứng bằng `flutter_test` và chạy thực tế trên iOS Simulator `iPhone 17e` (iOS 26.5).
- **`DEVICE_ONLY` (Ghi nhận trung thực):** Lượt nghe đọc bằng tai người thật qua loa VoiceOver trên iPhone vật lý và TalkBack trên điện thoại Android vật lý khi đeo găng tay/ngoài sân trường được phân loại rõ là `DEVICE_ONLY` trong `13_REMAINING_ISSUES.md` (không tự giả định đã test thủ công bằng tai trên máy vật lý).
