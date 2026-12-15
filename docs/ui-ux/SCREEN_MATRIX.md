# SCREEN MATRIX — 69 Màn Hình Chuẩn Kindexa (Manifesto §14)

- **Ngày đối chiếu:** 01/12/2026
- **Baseline trước triển khai Manifesto:** `8368f7a` (nhánh `feature/khoa-mobile-complete`, đồng bộ backend `Khoa` `74ca36e`)
- **Nguyên tắc trung thực (§14 & §19.1):** Ánh xạ chính xác toàn bộ **69 ID màn hình** vào route, feature, BLoC, API thực tế của HEAD hiện tại. Không tạo màn giả hay endpoint giả; màn hình thiếu vai trò/API phía backend được ghi rõ `BLOCKED_EXTERNAL` hoặc `NOT_APPLICABLE`.

---

## 1. Authentication & Account (`A01–A06`)

| SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER |
|---|---|---|---|---|---|---|---|---|
| **A01** | all | `/` (`SplashPage`) | `GET /auth/me` | Sunny Garden warm cream ground, Nunito, Mascot Sun SVG | UI-T01, UI-T08 | **VERIFIED** | `test/app/tenant_module_gate_test.dart` | — |
| **A02** | all | `/login` (`LoginPage`) | `POST /auth/login` | Sunny Garden Light/Dark, Nunito, zero demo sandbox, fail-closed HTTPS | UI-T01, UI-T04, UI-T26 | **VERIFIED** | `test/app/golden_screens_test.dart` (`login_light.png`, `login_dark.png`), `test/features/auth/` | — |
| **A03** | all | Dialog trên `/login` (`Quên mật khẩu?`) | Backend `Khoa` không có endpoint reset OTP tự phục vụ | Hiển thị hướng dẫn liên hệ nhà trường thật, không giả gửi OTP | UI-T01 | **VERIFIED** | `lib/features/auth/presentation/pages/login_page.dart` | `BLOCKED_EXTERNAL`: Backend chưa có API quên mật khẩu tự động |
| **A04** | parent, teacher | `/account/password` (`ChangePasswordPage`) | `PUT /auth/change-password` | Sunny Garden input `outlineInteractive`, validation, show/hide | UI-T06 | **VERIFIED** | `test/features/auth/` | — |
| **A05** | parent, teacher | `/parent/account`, `/teacher/account` (`AccountPage`) | `GET/PUT /auth/me/profile` | Vai trò xác thực, hồ sơ cá nhân che mặc định (`PrivacyMask`), settings, logout | UI-T01, UI-T24 | **VERIFIED** | `test/features/personal_profile/`, `test/features/settings/` | — |
| **A06** | all | Redirect `/login` + `_PrivacyShieldOverlay` | `401` / `403 TENANT_AUTH_REVOKED` | Hủy request cũ + tăng `sessionGeneration` (HN-008), che màn hình đa nhiệm | UI-T08, UI-T20 | **VERIFIED** | `test/core/network/api_client_test.dart`, `test/features/auth/` | — |

## 2. Parent Experience (`P01–P18`)

| SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER |
|---|---|---|---|---|---|---|---|---|
| **P01** | parent | `/parent/home` (`ParentHomePage`) | Multi-slice Home APIs | Sunny Garden hero, ChildSwitcher, ribbon UX-05/06 không fake tick xanh, 8 shortcut SVG | UI-T01..T06, UI-T09 | **VERIFIED** | `test/features/parent_home/`, `test/core/assets/asset_responsive_a11y_test.dart`, `test/core/widgets/manifesto_ui_states_test.dart` | — |
| **P02** | parent | Bottom sheet `ChildSwitcher` | `GET /students/my-children` | Đổi bé + reset scope + hủy request cũ | UI-T09 | **VERIFIED** | `test/features/students/` | — |
| **P03** | parent | `/parent/health` & `/parent/profile` (`StudentProfilePage`, `StudentHealthPage`) | `GET /students/:id`, `GET /health/*` | Tách chỉ đọc hồ sơ + biểu đồ tăng trưởng + cảnh báo dị ứng | UI-T16 | **VERIFIED** | `test/features/health/` | — |
| **P04** | parent | `/parent/attendance` (`ParentAttendancePage`) | `GET /attendance/student/:id` | Lọc tháng, múi giờ `Asia/Ho_Chi_Minh`, phân biệt chưa ghi nhận | UI-T01, UI-T11 | **VERIFIED** | `test/features/attendance/` | — |
| **P05** | parent | `/parent/leave-requests` (`ParentLeaveRequestsPage`) | `GET /leave-requests` | Trạng thái duyệt thật (`pending/approved/rejected/cancelled`) | UI-T01 | **VERIFIED** | `test/features/leave_requests/` | — |
| **P06** | parent | `/parent/leave-requests/new` (`LeaveRequestFormPage`) | `POST /leave-requests` | Validate date range, `FormGuardScope` giữ draft, `droppable()` chống gửi trùng | UI-T06, UI-T25 | **VERIFIED** | `test/features/leave_requests/`, `test/core/widgets/phase2_responsive_and_guard_test.dart` | — |
| **P07** | parent | `/parent/care` (`ParentCareBookPage`) | `GET /daily-care/student/:id` | 4 nhóm `care_*` SVG, timeline, phân biệt chưa cập nhật ≠ ổn định | UI-T07, UI-T16 | **VERIFIED** | `test/features/daily_care/`, `test/core/assets/app_assets_and_svg_test.dart` | — |
| **P08** | parent | `/parent/menu` (`NutritionMenuPage`) | `GET /nutrition/menus` | Thực đơn ngày/tuần, cảnh báo dị ứng nếu có, lỗi ≠ trống | UI-T07, UI-T16 | **VERIFIED** | `test/features/nutrition/` | — |
| **P09** | parent | `/parent/pickup` (`ParentPickupPage`) | `GET /pickups/student/:id` | Lịch sắp tới/lịch sử, hủy có xác nhận, chỉ hiện đã đón sau server xác nhận | UI-T13..T15 | **VERIFIED** | `test/features/pickups/presentation/pages/parent_pickup_page_test.dart` | — |
| **P10** | parent | `/parent/pickup/new` (`CreatePickupPage`) | `POST /pickups`, `GET /pickups/authorized` | Chỉ chọn người đã ủy quyền, `droppable()` chống gửi trùng | UI-T13, UI-T15 | **VERIFIED** | `test/features/pickups/` | — |
| **P11** | parent | Chi tiết card/sheet trong `/parent/pickup` | `GET /pickups/:id`, `PATCH /pickups/:id/cancel` | Điều kiện hủy chỉ khi `scheduled`, không hiển thị QR/OTP giả | UI-T13 | **VERIFIED** | `test/features/pickups/presentation/pages/parent_pickup_page_test.dart` | — |
| **P12** | parent | Danh sách người được ủy quyền trong `/parent/pickup/new` & hồ sơ | `GET /pickups/authorized` | Chỉ đọc người được nhà trường duyệt; yêu cầu sửa đi qua `P16` | UI-T13 | **VERIFIED** | `test/features/pickups/` | — |
| **P13** | parent | `/parent/tuition` (`ParentTuitionPage`) | `GET /finance/invoices/student/:id` | Tổng còn phải đóng theo bé, parse tài chính nghiêm ngặt (HN-014), 0 nút thanh toán giả | UI-T17 | **VERIFIED** | `test/features/tuition/data/tuition_data_test.dart`, `test/features/tuition/presentation/` | — |
| **P14** | parent | `/parent/tuition/:invoiceId` (`TuitionDetailPage`) | `GET /finance/invoices/:id/payments`, `adjustments` | Khoản thu, giảm trừ, đã đóng, còn nợ, không dựng QR giả | UI-T17 | **VERIFIED** | `test/features/tuition/` | — |
| **P15** | parent | Receipt sheet trong `/parent/tuition/:invoiceId` | `GET /finance/receipts/:paymentId` | Mã phiếu thu, kỳ, số tiền kiểm tra nghiêm ngặt, không cache lộ phiên | UI-T17 | **VERIFIED** | `test/features/tuition/` | — |
| **P16** | parent | `/parent/profile-requests`, `/new` (`ProfileRequestsPage`, `ProfileRequestFormPage`) | `GET/POST /profile-requests` | Yêu cầu chỉnh sửa hồ sơ riêng biệt, rõ chưa cập nhật chính thức | UI-T06, UI-T25 | **VERIFIED** | `test/features/profile_requests/` | — |
| **P17** | parent | `/parent/feedback`, `/new` (`FeedbackListPage`, `FeedbackFormPage`) | `GET/POST /feedback` | Chủ đề, nội dung, giữ draft, xác nhận đúng phạm vi | UI-T06, UI-T25 | **VERIFIED** | `test/features/feedback/` | — |
| **P18** | parent | — | Không có endpoint đánh giá giáo viên trên nhánh `Khoa` | Không tạo màn giả | — | **NOT_APPLICABLE** | Kiểm chứng routes `backend/src/routes/` | Backend `Khoa` không có tính năng đánh giá giáo viên |

## 3. Teacher Experience (`T01–T18`)

| SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER |
|---|---|---|---|---|---|---|---|---|
| **T01** | teacher | `/teacher/home` (`TeacherHomePage`) | Multi-slice Teacher Home APIs | Sunny Garden Sage theme, ClassSwitcher, tiến độ sĩ số, 6 shortcut SVG | UI-T01..T06 | **VERIFIED** | `test/features/teacher_home/`, `test/core/assets/asset_responsive_a11y_test.dart` | — |
| **T02** | teacher | Bottom sheet `ClassSwitcher` | `GET /classrooms/my` | Danh sách lớp phụ trách đúng quyền | UI-T10 | **VERIFIED** | `test/features/classrooms/` | — |
| **T03** | teacher | `/teacher/class` (`TeacherClassroomPage`) | `GET /classrooms/:id` | Tổng quan lớp, điều hướng điểm danh/học sinh/thực đơn | UI-T01 | **VERIFIED** | `test/features/classrooms/` | — |
| **T04** | teacher | Tab danh sách học sinh trong `/teacher/class` | `GET /students?classroomId=&page=` | Tải đủ các trang, search/filter không bỏ sót roster | UI-T11 | **VERIFIED** | `test/features/classrooms/` | — |
| **T05** | teacher | `/teacher/students/:studentId` (`StudentDetailPage`) | `GET /students/:id` | Hồ sơ trẻ đúng quyền, cảnh báo dị ứng, người đón | UI-T16 | **VERIFIED** | `test/features/classrooms/` | — |
| **T06** | teacher | `/teacher/attendance` (`TeacherAttendancePage`) | `GET /attendance/classroom/:id` | Mặc định `draftStatus == null` (HN-003), lọc chưa kiểm tra, khóa scope lớp/ngày | UI-T10, UI-T11 | **VERIFIED** | `test/features/attendance/` | — |
| **T07** | teacher | Xác nhận lưu trên `/teacher/attendance` | `POST /attendance/bulk`, `PUT /attendance/:id` | Lưu tuần tự, partial success giữ draft đúng bé lỗi, timeout = `RowSaveStatus.unknown` | UI-T11, UI-T12 | **VERIFIED** | `test/features/attendance/domain/save_class_attendance_test.dart` | — |
| **T08** | teacher | `/teacher/care` (`TeacherCarePage`) | `GET /daily-care/classroom/:id` | Chọn ngày/lớp, danh sách ghi nhận lớp và lưu ý riêng từng bé | UI-T07, UI-T25 | **VERIFIED** | `test/features/daily_care/` | — |
| **T09** | teacher | Form + `CarePreviewSheet` trên `/teacher/care` | `PUT /daily-care/classroom`, `POST /daily-care/student-note` | Bản nháp, preview trước gửi, không tự điền "ổn định" | UI-T25 | **VERIFIED** | `test/features/daily_care/` | — |
| **T10** | teacher | `/teacher/announcements` (`AnnouncementsListPage`) | `GET /announcements` | Danh sách phân trang theo lớp/trường | UI-T01 | **VERIFIED** | `test/features/announcements/` | — |
| **T11** | teacher | `/teacher/announcements/new` (`AnnouncementFormPage`) | `POST /announcements` | Phạm vi người nhận rõ, chống gửi trùng (`droppable()`) | UI-T06 | **VERIFIED** | `test/features/announcements/` | — |
| **T12** | teacher | `/teacher/pickups` (`TeacherPickupPage`) | `GET /pickups/class-roster/:classroomId` | Lọc chờ/đã về, tìm học sinh, đổi lớp hủy request cũ | UI-T13..T15 | **VERIFIED** | `test/features/pickups/` | — |
| **T13** | teacher | `HandoverVerificationSheet` & `TeacherPickupOtpSheet` | `POST /pickups/direct-handover`, `POST /pickups/pickup-otp/:id/verify` | Checkbox `_identityVerified` & `_photoCompared` độc lập mặc định `false`, OTP xác minh | UI-T13, UI-T14 | **VERIFIED** | `test/features/pickups/` | — |
| **T14** | teacher | Xác nhận bàn giao / hoàn tác (`HandoverVerificationSheet`) | `POST /pickups/:id/undo-handover` | Khóa xác nhận nếu thiếu kiểm tra/lý do hoàn tác, không optimistic update | UI-T14, UI-T15 | **VERIFIED** | `test/features/pickups/` | — |
| **T15** | teacher | Thẻ cảnh báo dị ứng trên `/teacher/home` & `/teacher/class` | `GET /nutrition/dietary-alerts/:classroomId` | Hiển thị dị ứng thật; lỗi tải báo lỗi riêng, không báo "không có dị ứng" | UI-T16 | **VERIFIED** | `test/features/teacher_home/`, `test/features/nutrition/` | — |
| **T16** | teacher | `/teacher/timekeeping` (`StaffTimekeepingPage`) | `GET/POST /staff/timekeeping/*` | Chấm công cá nhân + lịch sử + đơn điều chỉnh | UI-T01 | **VERIFIED** | `test/features/staff_timekeeping/` | — |
| **T17** | teacher | `/teacher/staff-leave`, `/new` (`StaffLeavePage`, `StaffLeaveFormPage`) | `GET/POST /staff/leave-requests` | Tạo và theo dõi đơn nghỉ cá nhân | UI-T06, UI-T25 | **VERIFIED** | `test/features/staff_payroll/` | — |
| **T18** | teacher | `/teacher/payroll` (`StaffPayrollPage`) | `GET /staff/payroll` | Che lương mặc định (`***`), nút mắt bật/tắt cục bộ (`PrivacyMask`) | UI-T24 | **VERIFIED** | `test/features/staff_payroll/` | — |

## 4. Guard Experience (`G01–G08`)

| SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER |
|---|---|---|---|---|---|---|---|---|
| **G01–G08** | guard | Redirect `/unsupported` (`UnsupportedRolePage`) | Backend `Khoa` không hỗ trợ vai trò bảo vệ (`guard`) hoặc API cổng/khách/sự cố cổng | Chặn an toàn tại router, không dựng UI giả hoặc quyền bàn giao giả cho bảo vệ | UI-T20 | **BLOCKED_EXTERNAL** | `lib/features/auth/presentation/pages/unsupported_role_page.dart`, `test/app/router_guard_test.dart` | `BLOCKED_EXTERNAL`: Phạm vi mobile hiện duyệt chỉ gồm `parent` và `teacher`; backend chưa có contract `guard` / cổng trường |

## 5. Communication (`M01–M06`)

| SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER |
|---|---|---|---|---|---|---|---|---|
| **M01** | parent, teacher | `/parent/messages`, `/teacher/messages` (`ConversationsPage`) | `GET /chat/conversations?page=` | Tìm kiếm, phân trang, unread từ server, empty state SVG | UI-T01, UI-T18 | **VERIFIED** | `test/features/chat/` | — |
| **M02** | parent, teacher | `/:role/messages/:conversationId` (`ChatThreadPage`) | `GET/POST /chat/conversations/:id/messages` | Cursor `before`, polling foreground backoff mũ, giữ bản nháp | UI-T18 | **VERIFIED** | `test/features/chat/` | — |
| **M03** | parent, teacher | `/:role/contacts` (`ChatContactsPage`) | `GET /chat/contacts` | Chỉ hiển thị liên hệ có quyền nhắn | UI-T18 | **VERIFIED** | `test/features/chat/` | — |
| **M04** | parent, teacher | Trạng thái tin nhắn gửi lỗi trong `ChatThreadPage` | `DeliveryState.failed` | Giữ nguyên nội dung lỗi + nút `Gửi lại` / `Hủy`, không tự retry mù | UI-T18 | **VERIFIED** | `test/features/chat/` | — |
| **M05** | parent, teacher | `/:role/notifications` (`NotificationsPage`) | `GET /notifications?page=`, `PATCH /notifications/:id/read` | Phân trang, lọc chưa đọc (`showCheckmark: true`), mark-read idempotent | UI-T19 | **VERIFIED** | `test/features/notifications/` | — |
| **M06** | parent, teacher | Chi tiết & điều hướng thông báo trong `NotificationsPage` | `PATCH /notifications/:id/read` + route guard | Đánh dấu đã đọc, kiểm tra quyền trước khi mở đích | UI-T19, UI-T20 | **VERIFIED** | `test/features/notifications/` | `BLOCKED_EXTERNAL`: Push FCM/APNs chờ backend bổ sung device token API |

## 6. Settings & Accessibility (`S01–S05`)

| SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER |
|---|---|---|---|---|---|---|---|---|
| **S01** | parent, teacher | `/:role/account` (`AccountPage`, `AccountPreferencesCard`) | Local `PreferencesStorage` | Nhóm giao diện, ngôn ngữ, hồ sơ, quyền riêng tư; 0 toggle giả | UI-T01 | **VERIFIED** | `test/features/settings/` | — |
| **S02** | parent, teacher | Thẻ Giao diện trong `AccountPreferencesCard` | `SettingsBloc` (`ThemeMode.light` cố định v0.3.x) | Khóa giao diện Sáng Sunny Garden theo quyết định sản phẩm; giữ kiểm thử tương thích token Light/Dark ở tầng component | UI-T04 | **VERIFIED** | `test/features/settings/`, `test/core/theme/sunny_garden_tokens_test.dart` | — |
| **S03** | parent, teacher | Toàn app (tự động theo OS Accessibility) | `MediaQuery.textScalerOf`, `MediaQuery.disableAnimationsOf` | Không ghi đè text scale toàn cục; hỗ trợ 100%–200% & Reduced Motion | UI-T03, UI-T22 | **VERIFIED** | `test/core/assets/asset_responsive_a11y_test.dart`, `test/core/widgets/manifesto_ui_states_test.dart` | — |
| **S04** | parent, teacher | Thẻ Ngôn ngữ trong `AccountPreferencesCard` | `SettingsBloc` (`vi` / `en`) + 21 ARB fragments (`915/915` khóa) | Đổi ngôn ngữ runtime, giữ đủ dấu tiếng Việt với font Nunito | UI-T03 | **VERIFIED** | `test/features/settings/`, `test/core/assets/asset_responsive_a11y_test.dart` | — |
| **S05** | parent, teacher | `/:role/privacy` (`PrivacyPage`) | Chính sách bảo mật & đăng xuất an toàn | Minh bạch lưu trữ không cache hồ sơ trẻ/học phí, thu hồi phiên sạch | UI-T24 | **VERIFIED** | `lib/features/settings/presentation/pages/privacy_page.dart` | — |

## 7. System States (`E01–E08`)

| SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER |
|---|---|---|---|---|---|---|---|---|
| **E01** | all | Shared `AppSkeleton` | `LoadStatus.loading` | Skeleton ổn định bố cục, `excludeSemantics: true`, dừng khi Reduced Motion | UI-T07, UI-T22 | **VERIFIED** | `lib/core/widgets/app_skeleton.dart`, `test/core/widgets/` | — |
| **E02** | all | Shared `AppEmptyState` & `AppFilterEmptyState` | `LoadStatus.empty` | Phân biệt rõ True empty (minh họa SVG) và Filter empty (nút Xóa bộ lọc) | UI-T07 | **VERIFIED** | `test/core/widgets/manifesto_ui_states_test.dart` | — |
| **E03** | all | Shared `AppOfflineBanner` & `AppErrorState` (`illustrationOffline`) | `NetworkFailure`, `Connectivity` | Banner offline + minh họa offline trung tính, không cho handover offline | UI-T08 | **VERIFIED** | `test/core/assets/app_assets_and_svg_test.dart` | — |
| **E04** | all | Shared `AppErrorState` (`illustrationError`) | `ServerFailure`, `MalformedResponseFailure` | Thông điệp thân thiện + nút Thử lại, không lộ stack/token/PII | UI-T07 | **VERIFIED** | `test/core/assets/app_assets_and_svg_test.dart` | — |
| **E05** | all | Shared `AppErrorState` + `TenantModuleGate` | `ForbiddenFailure`, `ModuleUnavailableFailure` | Biểu tượng khóa riêng biệt, không logout bừa với 403, không lộ dữ liệu | UI-T20 | **VERIFIED** | `test/app/tenant_module_gate_test.dart` | — |
| **E06** | all | Shared `AppConflictState` | `ConflictFailure` (409) | Cảnh báo dữ liệu vừa thay đổi + nút Tải lại đối chiếu, không ghi đè mù | UI-T07 | **VERIFIED** | `test/core/widgets/manifesto_ui_states_test.dart` | — |
| **E07** | all | Shared `AppUnknownWriteState` | `TimeoutFailure` trên mutation | Cảnh báo chưa rõ kết quả lưu + nút Đối soát, không retry tạo trùng | UI-T12, UI-T15 | **VERIFIED** | `test/core/widgets/manifesto_ui_states_test.dart`, `test/features/attendance/domain/save_class_attendance_test.dart` | — |
| **E08** | all | Shared `AppSuccessState` | Server confirmation | Xác nhận điềm tĩnh (không confetti), kèm chi tiết bản ghi & thời điểm | UI-T14 | **VERIFIED** | `test/core/widgets/manifesto_ui_states_test.dart` | — |

---

### Tổng Hợp Trạng Thái 69 Màn Hình

- **`VERIFIED` (đã triển khai, nối API/contract thật & có kiểm thử tự động):** **`60 / 69`** màn hình (`A01–A06`, `P01–P17`, `T01–T18`, `M01–M06`, `S01–S05`, `E01–E08`).
- **`BLOCKED_EXTERNAL`:** **`8 / 69`** (`G01–G08` vai trò Bảo vệ — chưa có contract/role trên backend `Khoa`).
- **`NOT_APPLICABLE`:** **`1 / 69`** (`P18` đánh giá giáo viên — không có trong nghiệp vụ backend `Khoa`).
- **Số màn giả / nút giả / demo sandbox trong production:** **`0`**.
