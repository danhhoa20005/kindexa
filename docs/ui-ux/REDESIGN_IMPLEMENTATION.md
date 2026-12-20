# REDESIGN_IMPLEMENTATION.md — Chi Tiết Triển Khai Thiết Kế Lại UI/UX Vào Mã Nguồn Flutter

- **Dự án:** Kindexa Mobile (`school_mobile` `0.3.4+12`, nhánh `developer`)
- **Nguyên tắc cốt lõi:** Triển khai trực tiếp vào mã nguồn sản xuất (`mobile/lib/`), giữ nguyên `100%` business logic, hợp đồng API `/api/v1`, kiến trúc Clean Architecture + Full `Bloc<Event, State>` (`0` `Cubit`) và toàn bộ khóa kiểm thử tự động.

---

## 1. Mười Trụ Cột Cải Tiến UI/UX Đã Triển Khai Thực Tế

### 1.1. Cấu Trúc Thông Tin (Information Architecture)
- **Ưu tiên trạng thái hành động ngay đầu trang:** Trên `ParentHomePage` và `TeacherHomePage`, thông tin sống còn trong ngày (trạng thái bé vào lớp/đón trả của Phụ huynh; sĩ số có mặt/vắng và tiến độ nhiệm vụ lớp của Giáo viên) nằm ngay nửa trên màn hình đầu tiên, loại bỏ lời chào hỏi theo buổi gây tốn diện tích dọc.
- **Thu gọn cài đặt bậc hai:** Trên `AccountPage` (`/account`), các nhóm Cài đặt ứng dụng, Tài khoản & Bảo mật, Pháp lý & Hỗ trợ mặc định ở trạng thái đóng gọn, chỉ mở xuống khi người dùng chạm vào.

### 1.2. Bố Cục & Phân Cấp Thị Giác (Visual Hierarchy & Selective 3D)
- Áp dụng nghiêm ngặt quy tắc **Selective Tactile 3D**:
  - Dùng `AppCard(elevated3d: true)` cho các điểm tựa thị giác cấp trang (`PrincipalHomeHeroCard`, thẻ khôi phục ngoại tuyến `SplashPage`, thẻ tiêu điểm).
  - Giữ các thẻ danh sách lặp lại (`AppCard` mặc định `elevated3d: false`) ở dạng phẳng 2D với viền `1.5dp` sắc nét (`outlineSubtle`), xen kẽ hài hòa để giao diện sạch, hiện đại và không lòe loẹt.
- Chuẩn hóa nền thanh đầu trang `FacebookMenuTopBar` (`lib/features/settings/presentation/widgets/facebook_menu_header.dart`) sang `theme.colorScheme.surface`, tạo ranh giới rõ với nền cuộn `scaffoldBackgroundColor`.

### 1.3. Thứ Tự Thao Tác Thực Địa Mầm Non (Operational Flow Ordering)
- Tại `TeacherAttendancePage` và `TeacherPickupPage`, danh sách học sinh tự động xếp nhóm **Chưa đến (viền Đỏ ngữ nghĩa)** lên trên cùng và **Đã đến (viền Xanh lá ngữ nghĩa)** xuống dưới, loại bỏ các thanh chia rườm rà và bỏ trạng thái đi muộn không cần thiết ở bậc mầm non để giáo viên điểm danh & xác nhận người đón chỉ bằng 1 thao tác lướt-chạm.

### 1.4. Khả Năng Sử Dụng Một Tay (One-Handed Reachability)
- Thanh điều hướng dưới cùng hiệu ứng giọt nước (`LucianNotchedNavBar`) đặt 5 điểm đến chính vừa tầm ngón cái; thanh lưu điểm danh của giáo viên và nút gửi biểu mẫu ghim cố định ở vùng đáy an toàn (`SafeArea`).
- Bổ sung `HnRoleAccountButton` (`48×48dp`) đồng nhất ở góc phải `HnManagementTopBar` trên cả 5 vai trò quản trị/vận hành (`principal`, `chef`, `accountant`, `hr`, `guard`).

### 1.5. Khả Năng Đọc Nội Dung & Ngôn Từ Cô Đọng (Readability & Copy Discipline)
- Rút gọn nhãn tiếng Việt và tiếng Anh trên toàn bộ 7 vai trò, dùng `AppReadableText` chống rớt từng chữ lẻ xuống dòng (như tên người đón hoặc số đo chiều cao/cân nặng tách rời đơn vị `cm`/`kg`).
- Ẩn bộ đếm ký tự (`counterOnFocus: true`) trên các ô nhập liệu cho đến khi người dùng thực sự đặt con trỏ nhập.

### 1.6. Hệ Thống Điều Hướng Thích Ứng & Widget Ngoài Màn Hình Chính
- Bảo toàn và đồng bộ `LucianNotchedNavBar` (hiệu ứng giọt nước mượt mà dưới `< 840dp`) với `NavigationRail` bên trái ở `>= 840dp`.
- Duy trì 2 tiện ích ngoài màn hình chính (OS Home Screen Widgets: `4×2` Trung tâm hôm nay & `2×2` Trạng thái nhanh) cho cả Android (`KindexaHomeWidgets.kt`) và iOS (`KindexaWidget`), đồng bộ dữ liệu thực qua `HomeWidgetSync` và ghim nhanh từ `AccountPage`.

### 1.7. Biểu Mẫu Nhập Liệu An Toàn (Stale-Safe & Guarded Forms)
- Toàn bộ trang biểu mẫu (`LoginPage`, `ChangePasswordPage`, `PersonalProfileEditPage`, `CreatePickupPage`, `LeaveRequestFormPage`, `FeedbackFormPage`, `AnnouncementFormPage`, `StaffLeaveFormPage`, `ProfileRequestFormPage`) được chuẩn hóa bề rộng đọc tối ưu `560dp` (`AppResponsiveFrame.form`), tích hợp `FormGuardScope` cảnh báo khi thoát chưa lưu và khóa nút gửi chống double-submit.

### 1.8. Phản Hồi Hệ Thống Không Giật Khung (Zero-Jank System Feedback)
- Xóa bỏ hoàn toàn `23` vòng xoay `Center(child: CircularProgressIndicator())` rời rạc trong các sheet tra cứu và chân danh sách phân trang, thay bằng `AppSkeleton` và `AppLoadMoreFooter` (`lib/core/widgets/app_responsive_frame.dart`).
- Phản hồi xúc giác tinh tế (`AppHaptics.selection()`) kết hợp lò xo vật lý `HnSpringScale` trên các nút điều hướng, chuông thông báo và nút cuộn nhanh tin nhắn mới.

### 1.9. Thống Nhất Thành Phần Giao Diện (Component Unification)
- Xóa bỏ các `Card` Material thô còn sót trong `tuition_payment_sheets.dart` (`PendingTuitionPaymentCard`) và `accounting_disburse_sheets.dart` (`PendingExpenseWriteCard`), chuyển hoàn toàn về `AppCard` chuẩn token mà vẫn giữ nguyên `ValueKey` phục vụ kiểm thử tự động.
- Thay thế `Material(elevation: 3)` bóng mờ của `_JumpToLatestButton` trong `ChatThreadPage` bằng mặt nút `TactileTheme` có gờ đáy sắc nét + `HnSpringScale`.

### 1.10. Thích Ứng Đa Thiết Bị Từ `320dp @ 200%` Đến Máy Tính Bảng `1024dp+`
- Bọc toàn bộ `69/69` màn hình và `AsyncContent` bằng khung giới hạn bề rộng đọc `640dp` (`AppResponsiveFrame`) / `560dp` (`AppResponsiveFrame.form`) cùng lề động `AppSpacing.screenGutter(width)` (`12dp` / `16dp` / `24dp`).

---

## 2. Danh Sách Tệp Mã Nguồn Trọng Tâm Đã Tạo Mới & Nâng Cấp

1. **Hạt nhân Design System & Shared Widgets:**
   - `lib/core/theme/app_motion_tokens.dart` *(mới)* — `AppCurves`, `AppSprings`, `MotionAccessibilityX`, `HnSpringScale`.
   - `lib/core/theme/app_tokens.dart` — xuất `app_motion_tokens.dart` và bổ sung `AppDurations.page`.
   - `design-system/tokens.json` — bổ sung `motionPhysics` & `surfaceHierarchy` (giữ nguyên `version: "7.1.0"`).
   - `lib/core/widgets/app_responsive_frame.dart` *(mới)* — `AppResponsiveFrame`, `AppResponsiveFrame.form`, `AppExpandableBar`, `AppLoadMoreFooter`.
   - `lib/core/widgets/hn_role_account_button.dart` *(mới)* & `lib/app/shell/role_account_button.dart` *(mới)* — `HnTopBarAccountButton` & `HnRoleAccountButton` tuân thủ ranh giới Clean Architecture (`0` `CORE_UPWARD`).
   - `lib/core/widgets/async_content.dart` & `lib/core/widgets/lucian_section_switcher.dart` — giới hạn `maxContentWidth` cho skeleton/empty/error và bổ sung `sectionKey` cho `LucianSectionSwitcher`.
   - `lib/core/assets/app_svg.dart` — đồng bộ `AppPressScale` với token chuyển động và `Reduced Motion`.
2. **69 Màn Hình & Bottom Sheets Nghiệp Vụ Across 28 Features:**
   - Đã cập nhật đồng bộ trên toàn bộ `auth`, `parent_home`, `teacher_home`, `attendance`, `pickups`, `daily_care`, `chat`, `classrooms`, `notifications`, `nutrition`, `tuition`, `health`, `leave_requests`, `feedback`, `profile_requests`, `announcements`, `personal_profile`, `settings`, `staff_tasks`, `staff_timekeeping`, `staff_payroll`, `principal_ops`, `kitchen_ops`, `accounting_ops`, `hr_ops`, `guard_ops`.
