# ALL_SCREENS_INVENTORY.md — Danh Mục Đầy Đủ 69 Màn Hình & 28 Phân Hệ Kindexa Mobile

- **Tổng số màn hình (`*_page.dart`):** `69` màn hình (kiểm chứng tự động qua `tools/verify_doc_inventory.py`).
- **Tổng số phân hệ (`lib/features/*`):** `28` phân hệ (`27` phân hệ có màn hình riêng + `students` cung cấp `ChildSelectorBloc` & kho học sinh dùng chung toàn phiên).
- **Trạng thái kiểm tra & nâng cấp:** **`69/69` màn hình đã hoàn tất (`100%`)** — không bỏ sót bất kỳ vai trò hay luồng chức năng nào.

---

## 1. Luồng Xác Thực, Khởi Động & Dùng Chung Trước/Sau Đăng Nhập (`13` Màn Hình)

| # | Màn hình (`Class`) | Đường dẫn mã nguồn (`lib/features/...`) | Route (`AppPaths`) | Vai trò | Cải tiến UI/UX, Responsive & Motion đã áp dụng |
|---|---|---|---|---|---|
| 1 | `SplashPage` | `auth/presentation/pages/splash_page.dart` | `/` | Tất cả | `LucianSectionSwitcher` cho trạng thái khôi phục ngoại tuyến, thẻ `AppCard(elevated3d: true)`, khung `maxWidth: 460`. |
| 2 | `OnboardingPage` | `auth/presentation/pages/onboarding_page.dart` | `/onboarding` | Tất cả | Hiệu ứng thị sai/tỷ lệ theo `PageController` (tự tắt khi `shouldReduceMotion`), lớp phủ tối dịu mắt, nút Bỏ qua/Tiếp tục chuẩn, `maxWidth: 520`. |
| 3 | `LoginPage` | `auth/presentation/pages/login_page.dart` | `/login` | Tất cả | Bố cục tinh gọn (tự dò trường, ẩn ô mã trường mặc định), chuỗi `HnStaggerReveal(0..2)` + `AnimatedSize` cho biểu ngữ phiên hết hạn. |
| 4 | `ChangePasswordPage` | `auth/presentation/pages/change_password_page.dart` | `/account/password` | 7 vai trò | Khung biểu mẫu `maxFormWidth (560dp)`, `FormGuardScope`, đối soát `AppUnknownWriteState` khi rớt mạng. |
| 5 | `UnsupportedRolePage` | `auth/presentation/pages/unsupported_role_page.dart` | `/unsupported` | Vai trò ngoài phạm vi | Minh họa trung tính, giải thích rõ và nút Đăng xuất an toàn (`maxFormWidth`). |
| 6 | `AccountPage` | `settings/presentation/pages/account_page.dart` | `/<role>/account` | 7 vai trò | `FacebookMenuTopBar` nền `colorScheme.surface`, `AppExpandableBar` tìm kiếm, các nhóm cài đặt/bảo mật/pháp lý mặc định thu gọn gọn gàng, ghim Widget màn hình chính. |
| 7 | `PrivacyPage` | `settings/presentation/pages/privacy_page.dart` | `/privacy`, `/<role>/privacy` | Công khai & 7 vai trò | Chuẩn Apple App Store & Google Play (bảo vệ dữ liệu trẻ em, xóa/khóa tài khoản), căn đỉnh `maxContentWidth (640dp)` + `screenGutter`. |
| 8 | `TermsPage` | `settings/presentation/pages/terms_page.dart` | `/terms`, `/<role>/terms` | Công khai & 7 vai trò | Quy tắc an toàn đón trả, kiểm duyệt tin nhắn & miễn trừ y tế, căn đỉnh `640dp` + `screenGutter`. |
| 9 | `SupportPage` | `settings/presentation/pages/support_page.dart` | `/support`, `/<role>/support` | Công khai & 7 vai trò | Kênh hỗ trợ nhà trường, chẩn đoán kỹ thuật đã ẩn PII (`RedactedErrorReporter`), `maxContentWidth`. |
| 10 | `BrandKitPage` | `settings/presentation/pages/brand_kit_page.dart` | `/brand-kit` | Tất cả | Trình diễn trọn bộ tài nguyên Kindexa, chuyển tab mượt với `LucianSectionSwitcher` + `640dp`. |
| 11 | `PersonalProfilePage` | `personal_profile/presentation/pages/personal_profile_page.dart` | `/account/profile` | 7 vai trò | Mặc định che CCCD/STK nhạy cảm, khung `AppResponsiveFrame (640dp)`. |
| 12 | `PersonalProfileEditPage` | `personal_profile/presentation/pages/personal_profile_edit_page.dart` | `/account/profile/edit` | 7 vai trò | Căn đỉnh `maxFormWidth (560dp)` + lề thích ứng `screenGutter`, `FormGuardScope` + `AppUnknownWriteState`. |
| 13 | `NotificationsPage` | `notifications/presentation/pages/notifications_page.dart` | `/<role>/notifications` | 7 vai trò | `AppResponsiveFrame`, thay spinner tải thêm bằng `AppLoadMoreFooter` đồng bộ `AppSkeleton`. |

---

## 2. Không Gian Gia Đình — Phụ Huynh (`parent` — `16` Màn Hình Chuyên Biệt & Liên Kết)

| # | Màn hình (`Class`) | Đường dẫn mã nguồn (`lib/features/...`) | Route chính | Cải tiến UI/UX, Responsive & Motion đã áp dụng |
|---|---|---|---|---|
| 14 | `ParentHomePage` | `parent_home/presentation/pages/parent_home_page.dart` | `/parent/home` | Đặt trạng thái điểm danh & đón trả lên đầu trang, bỏ lời chào rườm rà, nhịp dọc đồng nhất + `HnStaggerReveal(0..4)`. |
| 15 | `ParentCareBookPage` | `daily_care/presentation/pages/parent_care_book_page.dart` | `/parent/care` | `AppResponsiveFrame`, lề thích ứng `screenGutter`, chuyển ngày/phân mục mượt với `LucianSectionSwitcher`. |
| 16 | `ParentPickupPage` | `pickups/presentation/pages/parent_pickup_page.dart` | `/parent/pickup` | `AppResponsiveFrame`, `LucianSectionSwitcher` giữa danh sách người đón ủy quyền và nhật ký đón trả. |
| 17 | `CreatePickupPage` | `pickups/presentation/pages/create_pickup_page.dart` | `/parent/pickup/new` | Khung `AppResponsiveFrame.form (560dp)`, chuẩn hóa nhãn quan hệ Ông/Bà, chống gửi trùng. |
| 18 | `ParentAttendancePage` | `attendance/presentation/pages/parent_attendance_page.dart` | `/parent/attendance` | `AppResponsiveFrame` cho bộ chọn tháng và lịch sử chuyên cần của bé. |
| 19 | `NutritionMenuPage` | `nutrition/presentation/pages/nutrition_menu_page.dart` | `/parent/nutrition` | `AppResponsiveFrame` cho thực đơn ngày/tuần, năng lượng Kcal và cảnh báo dị ứng cá nhân hóa. |
| 20 | `StudentHealthPage` | `health/presentation/pages/student_health_page.dart` | `/parent/health` | `AppResponsiveFrame`, giữ số đo chiều cao/cân nặng gắn liền đơn vị không bị rớt dòng lẻ. |
| 21 | `StudentProfilePage` | `health/presentation/pages/student_profile_page.dart` | `/parent/student-profile` | `AppResponsiveFrame`, loại bỏ lặp tên/lớp ở đầu hồ sơ bé. |
| 22 | `ParentLeaveRequestsPage` | `leave_requests/presentation/pages/parent_leave_requests_page.dart` | `/parent/leave-requests` | `AppResponsiveFrame` + thanh nút tạo đơn tách riêng không che phản hồi của trường. |
| 23 | `LeaveRequestFormPage` | `leave_requests/presentation/pages/leave_request_form_page.dart` | `/parent/leave-requests/new` | `AppResponsiveFrame.form (560dp)`, chọn ngày nghỉ và lý do tối giản 1 tay. |
| 24 | `TuitionListPage` | `tuition/presentation/pages/tuition_list_page.dart` | `/parent/tuition` | `AppResponsiveFrame`, thẻ tổng hợp công nợ & trạng thái hóa đơn rõ ràng. |
| 25 | `TuitionDetailPage` | `tuition/presentation/pages/tuition_detail_page.dart` | `/parent/tuition/:id` | `AppResponsiveFrame`, chi tiết khoản thu, lịch sử thanh toán & hoàn phí tiền ăn. |
| 26 | `FeedbackListPage` | `feedback/presentation/pages/feedback_list_page.dart` | `/parent/feedback` | `AppResponsiveFrame` cho hộp thư góp ý với Ban Giám hiệu. |
| 27 | `FeedbackFormPage` | `feedback/presentation/pages/feedback_form_page.dart` | `/parent/feedback/new` | `AppResponsiveFrame.form (560dp)`, bộ đếm ký tự chỉ hiện khi đang nhập. |
| 28 | `ProfileRequestsPage` | `profile_requests/presentation/pages/profile_requests_page.dart` | `/parent/profile-requests` | `AppResponsiveFrame` cho danh sách yêu cầu cập nhật hồ sơ bé. |
| 29 | `ProfileRequestFormPage` | `profile_requests/presentation/pages/profile_request_form_page.dart` | `/parent/profile-requests/new` | `AppResponsiveFrame.form (560dp)`, bảo vệ dữ liệu nháp `FormGuardScope`. |

---

## 3. Không Gian Lớp Học & Tiện Ích Nhân Sự Chung (`teacher` + Staff — `19` Màn Hình)

| # | Màn hình (`Class`) | Đường dẫn mã nguồn (`lib/features/...`) | Route chính | Cải tiến UI/UX, Responsive & Motion đã áp dụng |
|---|---|---|---|---|
| 30 | `TeacherHomePage` | `teacher_home/presentation/pages/teacher_home_page.dart` | `/teacher/home` | Ẩn hoàn toàn linh vật trang trí, tập trung sĩ số & tiến độ công việc lớp, `HnStaggerReveal(1..4)`. |
| 31 | `TeacherAttendancePage` | `attendance/presentation/pages/teacher_attendance_page.dart` | `/teacher/attendance` | Thẻ viền Đỏ (Chưa đến ở trên) / Xanh lá (Đã đến ở dưới), bỏ trạng thái đi muộn rườm rà, `AppExpandableBar` tìm kiếm, khung `640dp` cho cả danh sách và thanh lưu đáy. |
| 32 | `TeacherPickupPage` | `pickups/presentation/pages/teacher_pickup_page.dart` | `/teacher/pickup` | Xác nhận bàn giao người đón tốc độ cao, `AppExpandableBar` tìm kiếm, bỏ thanh tiến độ trùng lặp, `AppResponsiveFrame`. |
| 33 | `TeacherCarePage` | `daily_care/presentation/pages/teacher_care_page.dart` | `/teacher/care` | Ghi sổ chăm sóc cả lớp & ghi chú riêng từng bé trực quan, `AppResponsiveFrame` + `LucianSectionSwitcher`. |
| 34 | `TeacherCareHistoryPage` | `daily_care/presentation/pages/teacher_care_history_page.dart` | `/teacher/care/history` | `AppResponsiveFrame` + lề thích ứng `screenGutter` cho bộ lọc ngày và danh sách báo cáo đã gửi. |
| 35 | `ClassStudentsPage` | `classrooms/presentation/pages/class_students_page.dart` | `/teacher/class` | Gộp 3 nút điều hướng gọn trên 1 hàng, `AppExpandableBar` tìm kiếm, `AppSkeleton` + `AppLoadMoreFooter`. |
| 36 | `StudentDetailPage` | `classrooms/presentation/pages/student_detail_page.dart` | `/teacher/students/:id` | `AppResponsiveFrame`, nổi bật cảnh báo dị ứng/y tế và danh sách người đón hợp lệ. |
| 37 | `TeacherLeaveRequestsPage` | `leave_requests/presentation/pages/teacher_leave_requests_page.dart` | `/teacher/leave-requests` | `AppResponsiveFrame`, xem và xác nhận nhanh đơn xin nghỉ phép từ phụ huynh. |
| 38 | `ConversationsPage` | `chat/presentation/pages/conversations_page.dart` | `/<role>/messages` | `AppResponsiveFrame`, `AppExpandableBar` tìm kiếm hội thoại, `AppLoadMoreFooter` thay spinner. |
| 39 | `ChatThreadPage` | `chat/presentation/pages/chat_thread_page.dart` | `/<role>/messages/:id` | `AppResponsiveFrame`, `AppLoadMoreFooter` khi cuộn tải tin cũ, `LucianSectionSwitcher`, nút `_JumpToLatestButton` chuẩn `TactileTheme` + `HnSpringScale`. |
| 40 | `ChatContactsPage` | `chat/presentation/pages/chat_contacts_page.dart` | `/<role>/messages/contacts` | `AppResponsiveFrame` cho danh bạ phụ huynh / giáo viên theo lớp. |
| 41 | `AnnouncementsPage` | `announcements/presentation/pages/announcements_page.dart` | `/<role>/announcements` | `AppResponsiveFrame` cho bảng tin thông báo trường & lớp. |
| 42 | `AnnouncementFormPage` | `announcements/presentation/pages/announcement_form_page.dart` | `/teacher/announcements/new` | `AppResponsiveFrame.form (560dp)` cho đăng thông báo lớp. |
| 43 | `StaffTasksPage` | `staff_tasks/presentation/pages/staff_tasks_page.dart` | `/<role>/tasks` | Bỏ danh sách nhiệm vụ trùng đầu trang, cuộn ngang bộ lọc ở `320dp @ 200%`, `AppExpandableBar` + `AppLoadMoreFooter`. |
| 44 | `TimekeepingPage` | `staff_timekeeping/presentation/pages/timekeeping_page.dart` | `/<role>/timekeeping` | `AppResponsiveFrame`, `LucianSectionSwitcher` giữa Nhật ký chấm công & Đơn bổ sung công, ẩn FAB với `guard` theo đúng RBAC backend. |
| 45 | `SchedulePage` | `staff_timekeeping/presentation/pages/schedule_page.dart` | `/<role>/schedule` | `AppResponsiveFrame` + `screenGutter`, lịch ca trực/dạy thay theo tuần co giãn gọn trên `320dp`. |
| 46 | `TimesheetsPage` | `staff_timekeeping/presentation/pages/timesheets_page.dart` | `/<role>/timesheets` | `AppResponsiveFrame` + `screenGutter`, xác nhận/khiếu nại bảng công tháng an toàn (`AppUnknownWriteState`). |
| 47 | `InternalNoticesPage` | `staff_timekeeping/presentation/pages/internal_notices_page.dart` | `/<role>/internal-notices` | `AppResponsiveFrame` + `screenGutter` cho thông báo điều hành nội bộ. |
| 48 | `PayrollPage` | `staff_payroll/presentation/pages/payroll_page.dart` | `/<role>/payroll` | `AppResponsiveFrame`, mặc định ẩn số tiền lương nhạy cảm bằng `***` (`PrivacyRevealButton` tự khóa lại). |
| 49 | `StaffLeaveListPage` | `staff_payroll/presentation/pages/staff_leave_list_page.dart` | `/<role>/staff-leave` | `AppResponsiveFrame` + `screenGutter`, ẩn FAB tạo đơn với `principal` theo đúng RBAC backend. |
| 50 | `StaffLeaveFormPage` | `staff_payroll/presentation/pages/staff_leave_form_page.dart` | `/<role>/staff-leave/new` | `AppResponsiveFrame.form (560dp)` cho tạo đơn nghỉ phép nhân sự. |

---

## 4. Năm Không Gian Quản Trị & Vận Hành Trường (`principal`, `chef`, `accountant`, `hr`, `guard` — `19` Màn Hình)

| # | Màn hình (`Class`) | Đường dẫn mã nguồn (`lib/features/...`) | Vai trò & Route | Cải tiến UI/UX, Responsive & Motion đã áp dụng |
|---|---|---|---|---|
| 51 | `PrincipalHomePage` | `principal_ops/presentation/pages/principal_home_page.dart` | `principal` (`/principal/home`) | Thêm `HnRoleAccountButton`, nâng `PrincipalHomeHeroCard` lên `elevated3d: true`, drill-down 4 mảng toàn trường. |
| 52 | `PrincipalApprovalsPage` | `principal_ops/presentation/pages/principal_approvals_page.dart` | `principal` (`/principal/approvals`) | `AppResponsiveFrame`, `LucianSectionSwitcher` chuyển mượt giữa các tab phê duyệt, giữ chuẩn `HnPageHeading`. |
| 53 | `PrincipalOperationsPage` | `principal_ops/presentation/pages/principal_operations_page.dart` | `principal` (`/principal/operations`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho giám sát vận hành lớp/bếp/cổng. |
| 54 | `PrincipalReportsPage` | `principal_ops/presentation/pages/principal_reports_page.dart` | `principal` (`/principal/reports`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho báo cáo chuyên cần, tài chính & nhân sự. |
| 55 | `ChefHomePage` | `kitchen_ops/presentation/pages/chef_home_page.dart` | `chef` (`/chef/home`) | Thêm `HnRoleAccountButton`, nút cảnh báo dị ứng trên top bar, quản lý suất nấu & chia ăn theo lớp. |
| 56 | `ChefMenusPage` | `kitchen_ops/presentation/pages/chef_menus_page.dart` | `chef` (`/chef/menus`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho thực đơn tuần & định lượng đi chợ. |
| 57 | `ChefInventorySafetyPage` | `kitchen_ops/presentation/pages/chef_inventory_safety_page.dart` | `chef` (`/chef/inventory`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho Kho FEFO, NCC VSATTP & Lưu mẫu 24h (QĐ 1246/BYT), `AppSkeleton` trong các view lịch sử kho. |
| 58 | `AccountantHomePage` | `accounting_ops/presentation/pages/accountant_home_page.dart` | `accountant` (`/accountant/home`) | Thêm `HnRoleAccountButton`, thẻ KPI tách bạch `% thực thu` / số phiếu tất toán & hoàn phí, `LucianRollingMetric`. |
| 59 | `AccountantTuitionPage` | `accounting_ops/presentation/pages/accountant_tuition_page.dart` | `accountant` (`/accountant/tuition`) | `AppResponsiveFrame` + `LucianSectionSwitcher`, chuyển `PendingTuitionPaymentCard` sang `AppCard`, `AppSkeleton` cho chi tiết hóa đơn/biên lai. |
| 60 | `AccountantExpensesPayrollPage` | `accounting_ops/presentation/pages/accountant_expenses_payroll_page.dart` | `accountant` (`/accountant/expenses`) | `AppResponsiveFrame` + `LucianSectionSwitcher`, `HnTopBarIconButton`, chuyển `PendingExpenseWriteCard` sang `AppCard`. |
| 61 | `AccountantCashbookPage` | `accounting_ops/presentation/pages/accountant_cashbook_page.dart` | `accountant` (`/accountant/cashbook`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho sổ quỹ, đối soát & khóa kỳ kế toán. |
| 62 | `HrHomePage` | `hr_ops/presentation/pages/hr_home_page.dart` | `hr` (`/hr/home`) | Thêm `HnRoleAccountButton`, `AppResponsiveFrame` + `LucianSectionSwitcher` giữa Tổng quan, Hồ sơ nhân sự & Tài khoản bàn giao, `AppSkeleton` trong các sheet hồ sơ/kiểm toán. |
| 63 | `HrStaffingPage` | `hr_ops/presentation/pages/hr_staffing_page.dart` | `hr` (`/hr/staffing`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho phân công lớp, ca trực & điều chuyển học sinh (`AppSkeleton`). |
| 64 | `HrAttendanceBiometricsPage` | `hr_ops/presentation/pages/hr_attendance_biometrics_page.dart` | `hr` (`/hr/attendance`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho chấm công toàn trường & ánh xạ máy sinh trắc học (`AppSkeleton`). |
| 65 | `HrPayrollCommsPage` | `hr_ops/presentation/pages/hr_payroll_comms_page.dart` | `hr` (`/hr/payroll`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho dự chi lương nhân sự & thông báo nội bộ. |
| 66 | `GuardHomePage` | `guard_ops/presentation/pages/guard_home_page.dart` | `guard` (`/guard/home`) | Thêm `HnRoleAccountButton` trên cả chế độ Bảo vệ trực cổng lẫn chế độ Nhân viên hỗ trợ (`GuardSupportHomeView`). |
| 67 | `GuardGatePickupPage` | `guard_ops/presentation/pages/guard_gate_pickup_page.dart` | `guard` (`/guard/gate`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho trực đón/trả cổng & xác thực OTP, `AppSkeleton` cho danh sách đón/điểm danh cổng. |
| 68 | `GuardVisitorsDeliveriesPage` | `guard_ops/presentation/pages/guard_visitors_deliveries_page.dart` | `guard` (`/guard/logs`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho sổ khách ra vào & giao nhận hàng hóa. |
| 69 | `GuardIncidentsHandoverPage` | `guard_ops/presentation/pages/guard_incidents_handover_page.dart` | `guard` (`/guard/safety`) | `AppResponsiveFrame` + `LucianSectionSwitcher` cho báo cáo sự cố an ninh, chế độ khẩn cấp & biên bản bàn giao ca. |
