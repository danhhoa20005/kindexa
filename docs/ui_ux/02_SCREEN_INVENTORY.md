# 02_SCREEN_INVENTORY.md — Kiểm Kê Toàn Bộ 69 Màn Hình, 28 Phân Hệ, 7 Vai Trò & Hành Trình Người Dùng

- **Tổng số màn hình (`*_page.dart`):** **`69` màn hình** (đồng bộ tự động qua `tools/verify_doc_inventory.py`).
- **Tổng số phân hệ (`lib/features/*`):** **`28` phân hệ** (`83 BLoCs / 0 Cubits`).
- **Tổng số vai trò nghiệp vụ:** **`7` vai trò chính thức** (`parent`, `teacher`, `principal`, `chef`, `accountant`, `hr`, `guard`) + màn bảo vệ vai trò ngoài phạm vi (`UnsupportedRolePage`).
- **Ranh giới đa trường (Multi-tenant):** Mọi phiên đăng nhập khóa chặt theo `session.tenant.id`; đổi trường hoặc đăng xuất xóa sạch bộ nhớ chọn con/lớp, RAM draft và snapshot Home Widget.

---

## 1. Phân Tích Độc Lập Hành Trình Người Dùng Theo Vai Trò (`PHẦN III §8–9`)

1. **Phụ huynh (`parent` — Thao tác 1 tay, lướt nhanh sáng/chiều):**
   - **Mục tiêu cốt lõi:** Xem ngay bé đã đến lớp chưa, ai đón bé chiều nay, hôm nay bé ăn/ngủ/sức khỏe thế nào, xin nghỉ phép hoặc đăng ký người đón ủy quyền dưới 20 giây, nhắn tin với cô giáo và theo dõi học phí minh bạch.
   - **Luồng tối ưu:** Mở app -> `ParentHomePage` đặt thẻ Điểm danh & Đón trả ngay đầu màn hình (không có lời chào dài dòng) -> 1 chạm sang `ParentPickupPage` (kèm bottom sheet thêm nhanh người đón có `AutofillHints` + chuyển ô `Next`/`Done`) hoặc `ParentCareBookPage` (`LucianJellyTabs` lọc theo Ăn uống / Giấc ngủ / Sức khỏe & đồng bộ cảnh báo mức độ Nghiêm trọng).
2. **Giáo viên mầm non (`teacher` — Tốc độ tức thời khi đang trông trẻ):**
   - **Mục tiêu cốt lõi:** Điểm danh cả lớp bằng 1 ngón cái, thấy ngay cảnh báo dị ứng nghiêm trọng trước giờ ăn, ghi sổ chăm sóc 4 mục bằng mẫu câu gợi ý nhanh (`LucianSlidingFramePicker`), và đối soát ảnh/CCCD người đón tại cửa lớp không nhầm lẫn.
   - **Luồng tối ưu:** `TeacherHomePage` (0 linh vật trang trí gây rối, nổi bật hộp cảnh báo đỏ Dị ứng nghiêm trọng nếu lớp có bé dị ứng nặng) -> `TeacherAttendancePage` (`LucianLiveCapsule` báo sĩ số/suất ăn trực tiếp + danh sách bé Chưa đến viền Đỏ xếp trên, Đã đến viền Xanh lá xếp dưới) -> `TeacherPickupPage` (kiểm tra phạm vi ủy quyền & chặn người đón đã thu hồi trước khi mở sheet xác nhận).
3. **5 Vai trò Vận hành & Quản trị (`principal`, `chef`, `accountant`, `hr`, `guard`):**
   - Mỗi vai trò sở hữu `RoleTheme`, thanh điều hướng đáy `LucianNotchedNavBar` và `HnManagementTopBar` riêng biệt: Hiệu trưởng duyệt nhanh & xem báo cáo toàn trường; Bếp trưởng kiểm soát dị ứng, kho FEFO & lưu mẫu 24h; Kế toán đối soát học phí/sổ quỹ với khóa chống ghi trùng `AppUnknownWriteState`; Nhân sự che mặc định CCCD/STK/lương; Bảo vệ trực cổng OTP, khách ra vào & sự cố khẩn cấp.

---

## 2. Danh Mục Chi Tiết 69 Màn Hình Thực Tế (`SCR-01` .. `SCR-69`)

### 2.1. Nhóm Xác Thực, Khởi Động, Cài Đặt & Tiện Ích Chung (`13` Màn Hình)

| ID | Tên màn hình (`Class`) | Feature (`lib/features/...`) | Vai trò | Route (`AppPaths`) | API / BLoC & Dữ liệu | Các trạng thái UI hỗ trợ | Thành phần UI & Cải tiến trọng tâm | Ưu tiên | Kiểm thử |
|---|---|---|---|---|---|---|---|---|---|
| `SCR-01` | `SplashPage` | `auth` | Tất cả | `/` | `AuthBloc` (`GET /auth/me`, khôi phục phiên) | Loading, Offline Retry, Authenticated Redirect | `LucianSectionSwitcher`, `AppCard(elevated3d: true)`, khung `460dp` | P0 | `PASS` (Golden + Widget) |
| `SCR-02` | `OnboardingPage` | `auth` | Tất cả | `/onboarding` | Lưu cờ hoàn tất cục bộ | 3 slide, Reduce Motion | Parallax/scale tắt khi `shouldReduceMotion`, nút Bỏ qua / Tiếp tục `>= 48dp` | P1 | `PASS` (Golden + Widget) |
| `SCR-03` | `LoginPage` | `auth` | Tất cả | `/login` | `LoginBloc` (`POST /auth/login`, tự dò mã trường) | Idle, Submitting, Error, Ambiguous Tenant, Logout Banner | Ẩn mã trường mặc định, `AutofillGroup`, sửa `AnimatedSize` an toàn khi bật Reduce Motion | P0 | `PASS` (Golden + E2E) |
| `SCR-04` | `ChangePasswordPage` | `auth` | 7 vai trò | `/account/password` | `ChangePasswordBloc` (`POST /auth/change-password`) | Form, Validation, Submitting, UnknownWrite, Success | `AppTextField` (`LucianBlinkingEye`), `FormGuardScope`, `maxFormWidth (560dp)` | P1 | `PASS` |
| `SCR-05` | `UnsupportedRolePage` | `auth` | Ngoài 7 vai trò | `/unsupported` | `AuthBloc` (Sign out an toàn) | Info + Safe Logout | Giải thích rõ phạm vi hỗ trợ và nút Đăng xuất sạch phiên | P1 | `PASS` (Simulator E2E) |
| `SCR-06` | `AccountPage` | `settings` | 7 vai trò | `/<role>/account` | `AuthBloc`, `ThemeMode`, `Locale`, `HomeWidgetSync` | Content, Search Filter, Collapsible Groups | Các nhóm Cài đặt / Bảo mật / Pháp lý mặc định thu gọn, ghim Home Widget đã ẩn PII | P1 | `PASS` (Golden + E2E) |
| `SCR-07` | `PrivacyPage` | `settings` | Công khai & 7 vai trò | `/privacy`, `/<role>/privacy` | Chính sách bảo vệ dữ liệu trẻ em | Static Readable Content | Chuẩn App Store / Google Play, `AppResponsiveFrame (640dp)` | P1 | `PASS` |
| `SCR-08` | `TermsPage` | `settings` | Công khai & 7 vai trò | `/terms`, `/<role>/terms` | Điều khoản sử dụng & miễn trừ y tế | Static Readable Content | Chuẩn nhà phát hành, bố cục phân mục dễ đọc `640dp` | P1 | `PASS` |
| `SCR-09` | `SupportPage` | `settings` | Công khai & 7 vai trò | `/support`, `/<role>/support` | `RedactedErrorReporter` | Content, Copy Diagnostic | Kênh liên hệ nhà trường & mã chẩn đoán không lộ token/PII | P2 | `PASS` |
| `SCR-10` | `BrandKitPage` | `settings` | Tất cả | `/brand-kit` | Bộ nhận diện & token trưng bày | Tabs Content | `LucianSectionSwitcher`, kiểm chứng trực quan Light/Dark | P3 | `PASS` |
| `SCR-11` | `PersonalProfilePage` | `personal_profile` | 7 vai trò | `/account/profile` | `PersonalProfileBloc` (`GET /auth/me/profile`) | Loading, Content, Masked PII, Error | Mặc định che CCCD/STK nhạy cảm, nút mở xem có kiểm soát | P1 | `PASS` |
| `SCR-12` | `PersonalProfileEditPage` | `personal_profile` | 7 vai trò | `/account/profile/edit` | `PersonalProfileBloc` (`PUT /auth/me/profile`) | Form, Dirty Guard, Submitting, UnknownWrite, Error | **Nâng cấp mới:** `AutofillGroup` + `AutofillHints` (tên, SĐT, email, địa chỉ), chuỗi `TextInputAction.next/done`, `Semantics(button: true)` cho ngày sinh | P1 | `PASS` |
| `SCR-13` | `NotificationsPage` | `notifications` | 7 vai trò | `/<role>/notifications` | `NotificationsBloc` (`GET /notifications`, mark read) | Loading (`AppSkeleton`), Empty, Content, LoadMore, Error | `AppResponsiveFrame`, `AppLoadMoreFooter`, điều hướng deep-link đúng ngữ cảnh | P1 | `PASS` |

---

### 2.2. Nhóm Không Gian Phụ Huynh (`parent` — `16` Màn Hình)

| ID | Tên màn hình (`Class`) | Feature | Route chính | API / BLoC & Dữ liệu | Các trạng thái UI hỗ trợ | Thành phần UI & Cải tiến trọng tâm | Ưu tiên | Kiểm thử |
|---|---|---|---|---|---|---|---|---|
| `SCR-14` | `ParentHomePage` | `parent_home` | `/parent/home` | `ParentHomeBloc`, `ChildSelectorBloc` | Loading, Multi-section Partial/Error, Content, Refresh | Đưa Điểm danh & Đón trả lên đầu, bỏ lời chào thừa, `HnSunlitBackdrop` (`ExcludeSemantics`) | P0 | `PASS` (Golden + Sim E2E) |
| `SCR-15` | `ParentCareBookPage` | `daily_care` | `/parent/care` | `ParentCareBloc` (`GET /daily-care`) | Loading, Empty, Content, Date Switch, Error | `LucianJellyTabs` lọc 4 mục chăm sóc, đồng bộ hộp cảnh báo theo mức độ `[Mức độ: Nghiêm trọng]` | P0 | `PASS` (Widget + Sim E2E) |
| `SCR-16` | `ParentPickupPage` | `pickups` | `/parent/pickup` | `ParentPickupBloc` (`GET/POST /pickups`) | Loading, Empty, Pickers Tab, History Tab, Error | `LucianSectionSwitcher`, mở `QuickAddAuthorizedPickerSheet` có `Semantics(header: true)` & `AutofillHints` | P0 | `PASS` (Widget + Sim E2E) |
| `SCR-17` | `CreatePickupPage` | `pickups` | `/parent/pickup/new` | `PickupFormBloc` (`POST /pickups`) | Form, Validation, Submitting, UnknownWrite | Chuẩn hóa quan hệ Ông/Bà (`grandfather`/`grandmother`), chống gửi trùng | P0 | `PASS` |
| `SCR-18` | `ParentAttendancePage` | `attendance` | `/parent/attendance` | `ParentAttendanceBloc` (`GET /attendance`) | Loading, Empty, 30-Day Rolling / Month Summary, Error | Lịch sử chuyên cần 30 ngày gần nhất + thống kê theo tháng | P1 | `PASS` |
| `SCR-19` | `NutritionMenuPage` | `nutrition` | `/parent/nutrition` | `NutritionBloc` (`GET /menus`, khẩu phần) | Loading, Empty, Day/Week Content, Allergy Banner | Cảnh báo dị ứng cá nhân hóa nổi bật, thực đơn ngày/tuần | P1 | `PASS` |
| `SCR-20` | `StudentHealthPage` | `health` | `/parent/health` | `HealthBloc` (`GET /health`, tăng trưởng) | Loading, Empty, Chart + Data Table, Error | **Nâng cấp mới:** `GrowthChartCard` bọc `RepaintBoundary` + `Semantics(header: true)` cho bảng số liệu co giãn chữ `200%` | P1 | `PASS` |
| `SCR-21` | `StudentProfilePage` | `health` | `/parent/student-profile` | `StudentProfileBloc` | Loading, Content, Error | Hồ sơ bé gọn gàng không lặp tên/lớp, liên kết gửi yêu cầu chỉnh sửa | P1 | `PASS` |
| `SCR-22` | `ParentLeaveRequestsPage` | `leave_requests` | `/parent/leave-requests` | `LeaveRequestListBloc` (`GET /leave-requests`) | Loading, Empty, Content, Cancel Action, Error | Thanh nút tạo đơn cố định đáy không che phản hồi của trường | P1 | `PASS` |
| `SCR-23` | `LeaveRequestFormPage` | `leave_requests` | `/parent/leave-requests/new` | `LeaveRequestFormBloc` (`POST /leave-requests`) | Form, Cutoff Warning (`>= 08:00`), Review Sheet, UnknownWrite | Bảng xem lại đơn trước khi gửi + cảnh báo quá giờ chốt suất ăn sáng | P1 | `PASS` |
| `SCR-24` | `TuitionListPage` | `tuition` | `/parent/tuition` | `TuitionListBloc` (`GET /tuition/invoices`) | Loading, Empty, Summary + Invoices, Error | Thẻ tổng hợp công nợ dùng `tabularFigures`, phân biệt rõ chưa đóng/đã tất toán | P1 | `PASS` |
| `SCR-25` | `TuitionDetailPage` | `tuition` | `/parent/tuition/:id` | `TuitionDetailBloc` | Loading, Content, Payment History, Error | Chi tiết từng khoản thu, khấu trừ tiền ăn ngày nghỉ có phép | P1 | `PASS` |
| `SCR-26` | `FeedbackListPage` | `feedback` | `/parent/feedback` | `FeedbackListBloc` (`GET /feedback`) | Loading, Empty, Content, Error | Hộp thư góp ý theo từng bé với trạng thái phản hồi rõ ràng | P2 | `PASS` |
| `SCR-27` | `FeedbackFormPage` | `feedback` | `/parent/feedback/new` | `FeedbackFormBloc` (`POST /feedback`) | Form, Dirty Guard, Validation, UnknownWrite | **Nâng cấp mới:** `TextInputType.multiline` + `TextInputAction.newline` trên ô nội dung góp ý | P2 | `PASS` |
| `SCR-28` | `ProfileRequestsPage` | `profile_requests` | `/parent/profile-requests` | `ProfileRequestsBloc` | Loading, Empty, Content, Error | Theo dõi tiến độ duyệt yêu cầu cập nhật thông tin học sinh | P2 | `PASS` |
| `SCR-29` | `ProfileRequestFormPage` | `profile_requests` | `/parent/profile-requests/new` | `ProfileRequestFormBloc` | Form, Dirty Guard, Submitting, UnknownWrite | Biểu mẫu đề xuất sửa hồ sơ có `FormGuardScope` chống mất dữ liệu | P2 | `PASS` |

---

### 2.3. Nhóm Không Gian Giáo Viên & Tiện Ích Nhân Sự Chung (`teacher` + Staff — `21` Màn Hình)

| ID | Tên màn hình (`Class`) | Feature | Vai trò | Route chính | API / BLoC & Dữ liệu | Thành phần UI & Cải tiến trọng tâm | Ưu tiên | Kiểm thử |
|---|---|---|---|---|---|---|---|---|
| `SCR-30` | `TeacherHomePage` | `teacher_home` | `teacher` | `/teacher/home` | `TeacherHomeBloc`, `ClassSelectorBloc` | Không dùng linh vật trang trí; đặt hộp cảnh báo đỏ Dị ứng nghiêm trọng lên trên thẻ Điểm danh | P0 | `PASS` (Golden + Sim E2E) |
| `SCR-31` | `TeacherAttendancePage` | `attendance` | `teacher` | `/teacher/attendance` | `TeacherAttendanceBloc` (`GET/POST /attendance`) | **Nâng cấp mới:** `LucianLiveCapsule` có `Semantics(button, expanded)`, `RepaintBoundary` và an toàn Reduce Motion; thẻ Đỏ (Chưa đến) xếp trên, Xanh lá (Đã đến) xếp dưới | P0 | `PASS` (Widget + Sim E2E) |
| `SCR-32` | `TeacherPickupPage` | `pickups` | `teacher` | `/teacher/pickup` | `TeacherPickupBloc` (`GET/POST /pickups/handover`) | Chặn trước người đón bị thu hồi / sai phạm vi học sinh; xác nhận bàn giao 1 tay | P0 | `PASS` (Widget + Sim E2E) |
| `SCR-33` | `TeacherCarePage` | `daily_care` | `teacher` | `/teacher/care` | `TeacherCareBloc` (`GET/POST /daily-care`) | **Nâng cấp mới:** `Semantics(header: true)`, `TextInputType.multiline` + `TextInputAction.newline` trên `CareFieldComposerCard`; `LucianSlidingFramePicker` mẫu câu nhanh & `LucianJellyTabs` chọn mức độ ghi chú riêng | P0 | `PASS` (Widget + Sim E2E) |
| `SCR-34` | `TeacherCareHistoryPage` | `daily_care` | `teacher` | `/teacher/care/history` | `TeacherCareHistoryBloc` | Lọc ngày & xem lại sổ chăm sóc đã gửi trong khung `640dp` | P1 | `PASS` |
| `SCR-35` | `ClassStudentsPage` | `classrooms` | `teacher` | `/teacher/class` | `ClassStudentsBloc` | 3 nút điều hướng gọn 1 hàng, `AppExpandableBar` tìm kiếm không dấu | P1 | `PASS` |
| `SCR-36` | `StudentDetailPage` | `classrooms` | `teacher` | `/teacher/students/:id` | `StudentDetailBloc` | Cảnh báo y tế/dị ứng, liên hệ khẩn cấp & danh sách người đón hợp lệ | P1 | `PASS` |
| `SCR-37` | `TeacherLeaveRequestsPage` | `leave_requests` | `teacher` | `/teacher/leave-requests` | `TeacherLeaveRequestsBloc` | Duyệt/ghi nhận nhanh đơn xin nghỉ của học sinh trong lớp | P1 | `PASS` |
| `SCR-38` | `ConversationsPage` | `chat` | 7 vai trò | `/<role>/messages` | `ConversationsBloc` (`GET /chat/conversations`) | Tìm kiếm hội thoại mở rộng `AppExpandableBar`, huy hiệu chưa đọc | P0 | `PASS` |
| `SCR-39` | `ChatThreadPage` | `chat` | 7 vai trò | `/<role>/messages/:id` | `ChatThreadBloc` (tin nhắn, sửa/thu hồi, báo cáo) | **Nâng cấp mới:** `ChatComposer` gắn `Semantics(label)` + `TextInputType.multiline`; `LucianSlidingPillShelf` mẫu câu nhanh (`>= 48dp` nút đóng); `LucianSendButton` bọc `RepaintBoundary`; chốt nhớ `HTTP 501` cho báo cáo tin nhắn | P0 | `PASS` |
| `SCR-40` | `ChatContactsPage` | `chat` | 7 vai trò | `/<role>/messages/contacts` | `ChatContactsBloc` | Danh bạ khởi tạo hội thoại đúng phân quyền lớp/trường | P1 | `PASS` |
| `SCR-41` | `AnnouncementsPage` | `announcements` | 7 vai trò | `/<role>/announcements` | `AnnouncementsBloc` | Bảng tin trường/lớp hỗ trợ ghim, lọc và đọc toàn văn không cắt chữ | P1 | `PASS` |
| `SCR-42` | `AnnouncementFormPage` | `announcements` | `teacher`, `principal` | `/teacher/announcements/new` | `AnnouncementFormBloc` | Biểu mẫu đăng thông báo lớp kèm bottom sheet mẫu nhanh `LucianSlidingFramePicker` | P1 | `PASS` |
| `SCR-43` | `StaffTasksPage` | `staff_tasks` | 6 vai trò nhân sự | `/<role>/tasks` | `StaffTasksBloc` | `LucianChecklistCard` (`Semantics(header: true)` + `RepaintBoundary`), cuộn ngang bộ lọc ở `320dp @ 200%` | P1 | `PASS` |
| `SCR-44` | `TimekeepingPage` | `staff_timekeeping` | 6 vai trò nhân sự | `/<role>/timekeeping` | `TimekeepingBloc` | Nhật ký chấm công & đơn bổ sung công (ẩn FAB với `guard` theo RBAC) | P1 | `PASS` |
| `SCR-45` | `SchedulePage` | `staff_timekeeping` | 6 vai trò nhân sự | `/<role>/schedule` | `ScheduleBloc` | Lịch ca trực / dạy thay theo tuần thích ứng màn nhỏ `320dp` | P2 | `PASS` |
| `SCR-46` | `TimesheetsPage` | `staff_timekeeping` | 6 vai trò nhân sự | `/<role>/timesheets` | `TimesheetsBloc` | Đối soát/xác nhận bảng công tháng có bảo vệ `AppUnknownWriteState` | P1 | `PASS` |
| `SCR-47` | `InternalNoticesPage` | `staff_timekeeping` | 6 vai trò nhân sự | `/<role>/internal-notices` | `InternalNoticesBloc` | Bản tin điều hành nội bộ nhà trường | P2 | `PASS` |
| `SCR-48` | `PayrollPage` | `staff_payroll` | 6 vai trò nhân sự | `/<role>/payroll` | `PayrollBloc` | Phiếu lương cá nhân che số tiền bằng `***` mặc định, tự khóa lại sau khi xem | P1 | `PASS` |
| `SCR-49` | `StaffLeaveListPage` | `staff_payroll` | 6 vai trò nhân sự | `/<role>/staff-leave` | `StaffLeaveListBloc` | Danh sách đơn nghỉ phép nhân sự (ẩn nút tạo đơn với `principal` theo RBAC) | P2 | `PASS` |
| `SCR-50` | `StaffLeaveFormPage` | `staff_payroll` | Nhân sự gửi đơn | `/<role>/staff-leave/new` | `StaffLeaveFormBloc` | Biểu mẫu xin nghỉ phép nhân sự chuẩn ngày `dd/mm/yyyy` + `FormGuardScope` | P2 | `PASS` |

---

### 2.4. Nhóm 5 Vai Trò Vận Hành & Quản Trị Trường (`principal`, `chef`, `accountant`, `hr`, `guard` — `19` Màn Hình)

| ID | Tên màn hình (`Class`) | Feature | Vai trò | Route chính | Thành phần UI, A11y & Cải tiến trọng tâm | Ưu tiên | Kiểm thử |
|---|---|---|---|---|---|---|---|
| `SCR-51` | `PrincipalHomePage` | `principal_ops` | `principal` | `/principal/home` | `HnManagementTopBar` (`Semantics(header: true)`), thẻ anh hùng `elevated3d: true`, `LucianMorphBarChart` (`RepaintBoundary`), drill-down 4 mảng | P1 | `PASS` (Widget + Sim E2E) |
| `SCR-52` | `PrincipalApprovalsPage` | `principal_ops` | `principal` | `/principal/approvals` | Phê duyệt tập trung với `LucianApprovalCard` & `LucianSectionSwitcher` | P1 | `PASS` |
| `SCR-53` | `PrincipalOperationsPage` | `principal_ops` | `principal` | `/principal/operations` | Giám sát sĩ số lớp, an toàn bếp và an ninh cổng theo thời gian thực | P1 | `PASS` |
| `SCR-54` | `PrincipalReportsPage` | `principal_ops` | `principal` | `/principal/reports` | Báo cáo điều hành với biểu đồ cột/thanh tự chuyển hướng ngang khi cột `< 48dp` | P1 | `PASS` |
| `SCR-55` | `ChefHomePage` | `kitchen_ops` | `chef` | `/chef/home` | Tổng quan suất ăn theo lớp, nút truy cập nhanh danh sách bé dị ứng trên `HnManagementTopBar` | P1 | `PASS` (Widget + Sim E2E) |
| `SCR-56` | `ChefMenusPage` | `kitchen_ops` | `chef` | `/chef/menus` | Thực đơn tuần, định lượng nguyên liệu & cảnh báo thực phẩm kích ứng | P1 | `PASS` |
| `SCR-57` | `ChefInventorySafetyPage` | `kitchen_ops` | `chef` | `/chef/inventory` | Kho nguyên liệu FEFO, nhà cung cấp VSATTP & sổ lưu mẫu thức ăn 24h (QĐ 1246/BYT) | P1 | `PASS` |
| `SCR-58` | `AccountantHomePage` | `accounting_ops` | `accountant` | `/accountant/home` | KPI thu/chi tách bạch thực thu vs dự thu, `LucianRollingMetric` dùng chữ số đẳng rộng | P1 | `PASS` (Widget + Sim E2E) |
| `SCR-59` | `AccountantTuitionPage` | `accounting_ops` | `accountant` | `/accountant/tuition` | Quản lý hóa đơn, gạch nợ học phí với thẻ chờ đối soát `PendingTuitionPaymentCard` | P1 | `PASS` |
| `SCR-60` | `AccountantExpensesPayrollPage` | `accounting_ops` | `accountant` | `/accountant/expenses` | Phiếu chi vận hành & chi lương nhân sự chống ghi đúp khi mạng chập chờn | P1 | `PASS` |
| `SCR-61` | `AccountantCashbookPage` | `accounting_ops` | `accountant` | `/accountant/cashbook` | Sổ quỹ & khóa kỳ kế toán sử dụng `LucianSlideConfirm` (đã sửa sạch nút ẩn `36dp`, đạt chuẩn `48dp` + chạm đúp WCAG `2.5.7`) | P1 | `PASS` |
| `SCR-62` | `HrHomePage` | `hr_ops` | `hr` | `/hr/home` | Hồ sơ nhân sự (che CCCD/STK mặc định, ghi vết kiểm toán khi mở xem) & phiếu bàn giao tài khoản | P1 | `PASS` (Widget + Sim E2E) |
| `SCR-63` | `HrStaffingPage` | `hr_ops` | `hr` | `/hr/staffing` | Phân công giáo viên đứng lớp, ca trực và điều chuyển học sinh | P1 | `PASS` |
| `SCR-64` | `HrAttendanceBiometricsPage` | `hr_ops` | `hr` | `/hr/attendance` | Quản lý chấm công toàn trường (tách bạch rõ với `/account/profile` cá nhân) & máy chấm công | P1 | `PASS` |
| `SCR-65` | `HrPayrollCommsPage` | `hr_ops` | `hr` | `/hr/payroll` | Bảng lương dự chi (`Dự chi - Chưa chi trả`) và thông báo nhân sự nội bộ | P1 | `PASS` |
| `SCR-66` | `GuardHomePage` | `guard_ops` | `guard` | `/guard/home` | Bảng trực an ninh cổng trường & chế độ nhân viên hỗ trợ theo cấu hình phân quyền | P1 | `PASS` (Widget + Sim E2E) |
| `SCR-67` | `GuardGatePickupPage` | `guard_ops` | `guard` | `/guard/gate` | Đối soát đón/trả tại cổng & nhập mã OTP `LucianOtpInput` | P1 | `PASS` |
| `SCR-68` | `GuardVisitorsDeliveriesPage` | `guard_ops` | `guard` | `/guard/logs` | Sổ đăng ký khách ra vào & nhận giao hàng hóa tại cổng | P2 | `PASS` |
| `SCR-69` | `GuardIncidentsHandoverPage` | `guard_ops` | `guard` | `/guard/safety` | Báo cáo sự cố an ninh, kích hoạt khẩn cấp (`LucianSlideConfirm`) & biên bản bàn giao ca trực | P1 | `PASS` |

---

## 3. Kiểm Kê Luồng Phụ: Bottom Sheets, Dialogs & Tổ Hợp Đa Bước Trọng Yếu

- `StudentNoteSheet` (`daily_care/presentation/widgets/student_note_sheet.dart`): Ghi chú chăm sóc cá nhân kèm bộ chọn 3 mức độ `LucianJellyTabs` (`Nhẹ`, `Trung bình`, `Nghiêm trọng`).
- `CareQuickPresetSheet` (`daily_care/presentation/widgets/care_quick_preset_sheet.dart`): Mẫu câu chăm sóc nhanh dùng `LucianSlidingFramePicker`.
- `QuickAddAuthorizedPickerSheet` (`pickups/presentation/widgets/quick_add_authorized_picker_sheet.dart`): Đăng ký nhanh người đón ủy quyền cho phụ huynh (có `Semantics(header: true)`, `AutofillHints`, chuyển ô `Next`/`Done`).
- `LeaveReviewSheet` (`leave_requests/presentation/pages/leave_request_form_page.dart`): Bảng đối soát ngày nghỉ thực tế & cảnh báo gửi đơn sau `08:00`.
- `_EditMessageDialog` (`chat/presentation/widgets/chat_message_actions.dart`): Hộp thoại sửa tin nhắn đa dòng (`TextInputType.multiline` + `TextInputAction.newline`).
- `showAppConfirmDialog` & `showLucianBottomSheet` (`core/widgets/app_dialogs.dart`): Hệ thống hộp thoại xác nhận hành động nguy hiểm & ngăn kéo đáy có tay nắm kéo và nút đóng rõ ràng.
