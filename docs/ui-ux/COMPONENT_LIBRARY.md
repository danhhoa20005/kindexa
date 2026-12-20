# COMPONENT_LIBRARY.md — Thư Viện Thành Phần Dùng Chung Kindexa Mobile

Toàn bộ thành phần giao diện của Kindexa Mobile được xây dựng tập trung trong `mobile/lib/core/widgets/` và `mobile/lib/app/shell/`, tuân thủ chặt chẽ ranh giới Clean Architecture (`lib/core/` tuyệt đối không import ngược lên `lib/app/` hay `lib/features/`).

---

## 1. Nhóm Bố Cục Thích Ứng & Khung Điều Hướng (`Layout & Navigation`)

| Thành phần | Tệp mã nguồn | Công dụng & Quy ước sử dụng |
|---|---|---|
| `AppResponsiveFrame` / `AppResponsiveFrame.form` | `lib/core/widgets/app_responsive_frame.dart` | Căn giữa và giới hạn bề rộng nội dung `640dp` (danh sách/dashboard) hoặc `560dp` (biểu mẫu) trên máy tính bảng và màn hình ngang; co khít `100%` trên điện thoại `< 600dp`. |
| `LucianNotchedNavBar` | `lib/core/widgets/lucian_notched_nav_bar.dart` | Thanh điều hướng dưới cùng có rãnh khoét Bezier và giọt nước nổi cho màn hình `< 840dp` (tự chuyển sang `NavigationRail` ở `>= 840dp`). |
| `HnManagementTopBar` | `lib/core/widgets/hn_management_layout.dart` | Thanh đầu trang chuẩn 56dp+ cho các không gian làm việc, tích hợp thương hiệu trường, chuông thông báo và cụm nút tác vụ nhanh. |
| `HnTopBarIconButton` | `lib/core/widgets/hn_management_layout.dart` | Nút hành động tròn `38×38dp` (vùng chạm `48×48dp` WCAG) có trạng thái `active` nổi bật (ví dụ cảnh báo dị ứng nhà bếp). |
| `HnTopBarAccountButton` & `HnRoleAccountButton` | `lib/core/widgets/hn_role_account_button.dart` & `lib/app/shell/role_account_button.dart` | Nút avatar chữ cái đầu người dùng `36dp` trong vùng chạm `48×48dp` kèm lò xo `HnSpringScale`, mở nhanh trang Menu/Tài khoản của từng vai trò. |
| `FacebookMenuTopBar` | `lib/features/settings/presentation/widgets/facebook_menu_header.dart` | Đầu trang tab Menu nền `colorScheme.surface` kèm nút kính lúp mở ngăn tìm kiếm `AppExpandableBar`. |
| `HnSegmentedTabs<T>` | `lib/core/widgets/hn_segmented_tabs.dart` | Thanh chuyển phân đoạn nội bộ có chỉ báo trượt mượt, hỗ trợ cuộn ngang an toàn khi phóng chữ `200%`. |
| `AppExpandableBar` | `lib/core/widgets/app_responsive_frame.dart` | Ngăn mở rộng/thu gọn thanh tìm kiếm & bộ lọc mượt (`Spatial` + `Effects`), tự gỡ cây con khỏi cây widget khi đóng. |

---

## 2. Nhóm Bề Mặt, Thẻ & Chỉ Báo Trạng Thái (`Surfaces, Cards & Status`)

| Thành phần | Tệp mã nguồn | Công dụng & Quy ước sử dụng |
|---|---|---|
| `AppCard` & `AppCardHeader` | `lib/core/widgets/app_card.dart` | Thẻ chuẩn của toàn dự án: mặc định `elevated3d: false` (2D phẳng, viền `1.5dp` sắc nét) cho danh sách; bật `elevated3d: true` có chọn lọc cho thẻ Hero/tiêu điểm. |
| `AppAvatar` | `lib/core/widgets/app_card.dart` | Ảnh đại diện tròn tự sinh màu chữ cái đầu từ 5 cặp màu `avatarLightTones` / `avatarDarkTones` đạt tương phản `>= 5.7:1`. |
| `HnGroupedCard` & `HnGroupedRow` | `lib/core/widgets/hn_management_layout.dart` | Khối danh sách gộp nhóm kiểu cài đặt/lối tắt vận hành gọn gàng với đường kẻ phân cách tinh tế. |
| `AppStatusChip` & `StatusPresentation` | `lib/core/widgets/app_status_chip.dart` & `status_presentation.dart` | Huy hiệu trạng thái luôn đi kèm cặp `(Màu ngữ nghĩa + Icon + Nhãn chữ)` cho Điểm danh, Đón trả, Đơn từ, Hóa đơn, Bảng công. |
| `LucianChecklistCard` & `LucianInlineAlert` | `lib/core/widgets/lucian_checklist_card.dart` & `lucian_inline_alert.dart` | Thẻ danh sách việc cần làm có thanh tiến độ và băng rôn cảnh báo nội tuyến đặt ngay sát vùng thao tác. |
| `PrivacyRevealButton` | `lib/core/widgets/privacy_mask_widgets.dart` | Nút Hiện/Ẩn thông tin nhạy cảm (CCCD, tài khoản ngân hàng, phiếu lương) có bộ đếm tự động che lại sau thời gian nghỉ. |

---

## 3. Nhóm Nút Bấm, Ô Nhập Liệu & Bảo Vệ Biểu Mẫu (`Inputs, Actions & Form Safety`)

| Thành phần | Tệp mã nguồn | Công dụng & Quy ước sử dụng |
|---|---|---|
| `AppButton` | `lib/core/widgets/app_button.dart` | Nút bấm chuẩn `>= 48dp` với 4 biến thể (`primary` có gờ nổi tactile, `tonal`, `outlined`, `danger`), tự khóa chạm và hiển thị trạng thái `loading` chống bấm đúp. |
| `AppTextField` & `AppSearchField` | `lib/core/widgets/app_text_field.dart` & `app_inputs.dart` | Ô nhập liệu bo góc `AppRadius.input`, hỗ trợ `counterOnFocus: true` (ẩn bộ đếm ký tự khi chưa nhập), nút xóa nhanh và thông báo lỗi tiếng Việt/Anh rõ ràng. |
| `AppDateSelector` & `AppFilterChip` | `lib/core/widgets/app_inputs.dart` | Bộ chọn ngày lùi/tiến có giới hạn biên và chip lọc trạng thái đạt chuẩn vùng chạm `48dp`. |
| `FormGuardScope` | `lib/core/widgets/app_dialogs.dart` | Bảo vệ dữ liệu nháp chưa lưu khi người dùng bấm Back/vuốt thoát, kèm thanh nhắc lưu thay đổi tùy chọn. |
| `showAppBottomSheet` / `showAppConfirmDialog` / `showAppReasonDialog` | `lib/core/widgets/app_dialogs.dart` | Hệ thống hộp thoại xác nhận hành động quan trọng và nhập lý do kiểm toán thống nhất trên mọi phân hệ. |

---

## 4. Nhóm Trạng Thái Bất Đồng Bộ, Chuyển Động & Trợ Năng Đọc (`Async, Motion & Readability`)

| Thành phần | Tệp mã nguồn | Công dụng & Quy ước sử dụng |
|---|---|---|
| `AsyncContent` | `lib/core/widgets/async_content.dart` | Quản lý vòng đời `LoadStatus` (`initial/loading` → `AppSkeleton`, `empty` → `AppEmptyState`, `failure` → `AppErrorState`, `success` → `RefreshIndicator` + nội dung), tự giới hạn `maxContentWidth`. |
| `AppSkeleton` & `AppLoadMoreFooter` | `lib/core/widgets/app_skeleton.dart` & `app_responsive_frame.dart` | Khung xương tải dữ liệu đầu trang và chân phân trang đồng bộ, thay thế hoàn toàn spinner xoay rời rạc. |
| `AppEmptyState`, `AppFilterEmptyState`, `AppErrorState`, `AppUnknownWriteState` | `lib/core/widgets/app_states.dart` | Bộ trạng thái rỗng, rỗng do bộ lọc (có nút xóa bộ lọc 1 chạm), lỗi tải lại, và cảnh báo ghi lửng cần đối soát lại trạng thái máy chủ trước khi gửi lại. |
| `LucianSectionSwitcher` | `lib/core/widgets/async_content.dart` (`lucian_section_switcher.dart`) | Khung chuyển pha mượt `240ms/150ms` giữa các tab nội bộ, căn `topStart` giữ nguyên bố cục. |
| `HnSpringScale` & `HnStaggerReveal` | `lib/core/theme/app_motion_tokens.dart` & `lib/core/widgets/hn_stagger_reveal.dart` | Lò xo phản hồi nhấn vật lý thực (`SpringSimulation`) và hiệu ứng xuất hiện tuần tự theo nhịp đọc. |
| `AppReadableText` | `lib/core/widgets/app_readable_text.dart` | Thành phần văn bản thông minh chống ngắt chữ mồ côi và tự co giãn an toàn ở mức phóng chữ `200%`. |
