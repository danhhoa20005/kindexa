# FULL_UI_UX_AUDIT.md — Kiểm Toán Toàn Diện Kiến Trúc & UI/UX 69 Màn Hình Kindexa Mobile

- **Dự án:** Kindexa Mobile (`school_mobile` `0.3.4+12`)
- **Quy mô kiểm toán:** **28 features** · **69 màn hình (`*_page.dart`)** · **83 BLoCs / 0 Cubits** · **7 vai trò** (`parent`, `teacher`, `principal`, `chef`, `accountant`, `hr`, `guard`) · **4,726 khóa L10n song ngữ `vi`/`en`**.

---

## 1. Bức Tranh Kiến Trúc Hiện Hữu (Repository Baseline)

1. **Kiến trúc phần mềm:** Clean Architecture 3 tầng nghiêm ngặt (`domain/` thuần Dart không phụ thuộc Flutter/Dio/BLoC; `data/` quản lý DTO + Dio `/api/v1`; `presentation/` dùng 100% `Bloc<Event, State>`, `0` `Cubit`, kiểm chứng tự động qua `tools/check_architecture.dart` với Tarjan SCC `0` chu trình).
2. **Điều hướng & Phân quyền (RBAC & Module Gate):**
   - `GoRouter` định tuyến tách biệt 7 nhánh shell theo vai trò (`/parent/*`, `/teacher/*`, `/principal/*`, `/chef/*`, `/accountant/*`, `/hr/*`, `/guard/*`), kèm `TenantModuleGate` khóa/ẩn tính năng theo gói trường và chặn vai trò không hợp lệ tại `UnsupportedRolePage`.
   - Thích ứng khung vỏ: `LucianNotchedNavBar` (thanh giọt nước dưới cùng) cho màn hình `< 840dp` và tự động chuyển sang `NavigationRail` bên trái cho máy tính bảng `>= 840dp`.
3. **An toàn ghi dữ liệu (Mutation Safety):** Toàn bộ biểu mẫu quan trọng (điểm danh, đón trả, học phí, chi phí, bảng công, đổi mật khẩu, sửa hồ sơ) đều có `FormGuardScope` chống mất dữ liệu nháp và `AppUnknownWriteState` chống gửi trùng khi rớt mạng giữa chừng (`TimeoutFailure` / `NetworkFailure`).

---

## 2. Phát Hiện Kiểm Toán UI/UX Trước Khi Nâng Cấp & Giải Pháp Đã Xử Lý

### 2.1. Hạng mục 1 — Bố cục Máy tính bảng & Màn hình rộng (`>= 600dp` / `>= 840dp`)
- **Vấn đề phát hiện:** Dù khung shell đã có `NavigationRail` ở `>= 840dp`, hơn `45` màn hình danh sách, tab vận hành và biểu mẫu nhập liệu bên trong chưa giới hạn bề rộng nội dung (`maxContentWidth` / `maxFormWidth`), khiến thẻ học sinh, bong bóng chat và ô nhập liệu bị kéo giãn tràn toàn chiều ngang trên iPad / Android Tablet.
- **Giải pháp đã triển khai:**
  - Tạo `AppResponsiveFrame` (`640dp`) và `AppResponsiveFrame.form` (`560dp`) tại `lib/core/widgets/app_responsive_frame.dart`.
  - Bọc đồng bộ toàn bộ `69/69` màn hình (bao gồm cả thanh lưu đáy của `TeacherAttendancePage`, luồng chat `ChatThreadPage`, 6 biểu mẫu tạo mới, 15 màn vận hành phân đoạn và tất cả trang chi tiết/lịch sử), đồng thời bổ sung `maxContentWidth` trực tiếp vào trạng thái loading/empty/error của `AsyncContent`.

### 2.2. Hạng mục 2 — Trạng thái Tải (Loading & Pagination States)
- **Vấn đề phát hiện:** Còn `23` vị trí trong các bottom sheet tra cứu nghiệp vụ (Kế toán, Nhân sự, Bếp, Bảo vệ), danh sách lớp và chân trang tải thêm (pagination footer) sử dụng `Center(child: CircularProgressIndicator())` thô, gây nhấp nháy bố cục khi mở sheet hoặc cuộn cuối danh sách.
- **Giải pháp đã triển khai:**
  - Tạo `AppLoadMoreFooter` đồng bộ với `AppSkeleton`.
  - Thay thế toàn bộ `23` spinner toàn vùng/footer bằng `AppSkeleton` (khớp số dòng thực tế) và `AppLoadMoreFooter` tại `ChatThreadPage`, `ConversationsPage`, `NotificationsPage`, `ClassStudentsPage`, và toàn bộ sheet của `guard_ops`, `kitchen_ops`, `accounting_ops`, `hr_ops`. (Chỉ giữ spinner micro `16–18dp` bên trong nút bấm `AppButton(loading: true)` và FAB đang gửi).

### 2.3. Hạng mục 3 — Tính Nhất Quán Thanh Đầu Trang & Thành Phần Thẻ Giữa 7 Vai Trò
- **Vấn đề phát hiện:**
  - 5 trang chủ vận hành (`PrincipalHomePage`, `ChefHomePage`, `AccountantHomePage`, `HrHomePage`, `GuardHomePage` / `GuardSupportHomeView`) thiếu nút truy cập nhanh hồ sơ/tài khoản đồng bộ trên `HnManagementTopBar`.
  - `FacebookMenuTopBar` ở tab Menu dùng màu nền `scaffoldBackgroundColor` thay vì `colorScheme.surface`, thiếu sự tách lớp tinh tế với thân trang.
  - Còn 2 thẻ cảnh báo giao dịch treo trong `accounting_ops` (`PendingTuitionPaymentCard`, `PendingExpenseWriteCard`) dùng `Card` mặc định của Material thay vì `AppCard`, và `_JumpToLatestButton` trong `ChatThreadPage` dùng `Material(elevation: 3)` bóng mờ thay vì viền nổi `TactileTheme`.
- **Giải pháp đã triển khai:**
  - Bổ sung `HnTopBarAccountButton` (`48×48dp` WCAG) + `HnRoleAccountButton` lên cả 5 trang chủ vận hành.
  - Chuẩn hóa `FacebookMenuTopBar` sang `theme.colorScheme.surface`, chuyển 2 thẻ kế toán sang `AppCard` (giữ nguyên `ValueKey` kiểm thử), nâng `PrincipalHomeHeroCard` lên `elevated3d: true`, và thiết kế lại `_JumpToLatestButton` theo đúng `TactileTheme` + `HnSpringScale`.

### 2.4. Hạng mục 4 — Hệ Thống Chuyển Động (Motion Physics & Section Transitions)
- **Vấn đề phát hiện:**
  - Chuyển đổi giữa các tab phân đoạn (`HnSegmentedTabs`) trên 16 trang vận hành và `BrandKitPage` đổi cây widget đột ngột (instant swap), trong khi thanh tìm kiếm ẩn/hiện trên 6 trang danh sách xuất hiện/biến mất cứng nhắc.
  - Nhịp xuất hiện tuần tự (`HnStaggerReveal`) trên `LoginPage`, `ParentHomePage`, `TeacherHomePage` chưa xếp tầng đều theo luồng đọc từ trên xuống, và `OnboardingPage` chưa có hiệu ứng thị sai nhẹ theo cử chỉ vuốt.
- **Giải pháp đã triển khai:**
  - Xây dựng hệ vật lý `AppCurves`, `AppSprings` và `HnSpringScale` (`SpringSimulation` thật, hỗ trợ đổi hướng giữa chừng và tắt `100%` khi bật `Reduced Motion`).
  - Áp dụng `LucianSectionSwitcher` cho toàn bộ các trang có `HnSegmentedTabs` và trạng thái offline của `SplashPage`.
  - Áp dụng `AppExpandableBar` cho toàn bộ thanh tìm kiếm đóng/mở nội tuyến (tự gỡ khỏi cây widget khi đóng để không kẹt focus bàn phím/screen reader).
  - Tinh chỉnh `HnStaggerReveal` tuần tự trên `LoginPage`, `ParentHomePage`, `TeacherHomePage` và thị sai vuốt mượt trên `OnboardingPage`.

---

## 3. Phân Tích Hành Vi Người Dùng Theo 7 Vai Trò

| Vai trò | Bối cảnh sử dụng thực tế | Thiết kế luồng thao tác tối ưu trên Kindexa Mobile |
|---|---|---|
| **1. Phụ huynh (`parent`)** | Mở app nhanh buổi sáng/chiều trên điện thoại 1 tay để xem con đã vào lớp chưa, ăn ngủ thế nào, báo người đón hoặc xem học phí. | Tab `Hôm nay` đặt trạng thái điểm danh & đón trả lên đầu tiên, tiếp đến là thực đơn/chăm sóc và lối tắt xin nghỉ; ẩn hoàn toàn lời chào rườm rà; hỗ trợ 2 Widget ngoài màn hình chính iOS/Android. |
| **2. Giáo viên (`teacher`)** | Thao tác liên tục tại cửa lớp với áp lực thời gian cao: điểm danh đầu giờ, xác nhận người đón cuối giờ, ghi sổ chăm sóc cả lớp. | Viền màu ngữ nghĩa rõ nét (Đỏ = Chưa đến xếp trên, Xanh lá = Đã đến xếp dưới), không dùng linh vật trang trí gây nhiễu, thanh lưu điểm danh ghim đáy vừa tầm ngón cái. |
| **3. Hiệu trưởng (`principal`)** | Giám sát sĩ số, tài chính, ATTP toàn trường và phê duyệt nhanh tờ trình/nghỉ phép khi di chuyển giữa các cơ sở. | Thẻ Hero tổng hợp nổi 3D (`PrincipalHomeHeroCard`), drill-down sheet tức thì theo 4 mảng (Điểm danh, HR, Tài chính, Bếp), chuyển tab duyệt mượt với `LucianSectionSwitcher`. |
| **4. Bếp trưởng (`chef`)** | Kiểm tra sĩ số suất ăn + danh sách bé dị ứng đầu ngày, ghi nhận chia suất, kiểm kho FEFO và lưu mẫu 24h trong khu vực bếp. | Nút cảnh báo dị ứng nổi bật ngay trên `HnManagementTopBar`, phân tách rõ tab Thực đơn / Kho & Lưu mẫu 24h, skeleton tải lịch sử giao dịch kho mượt không nhảy khung. |
| **5. Kế toán (`accountant`)** | Đối soát công nợ học phí, ghi nhận thu/chi, theo dõi sổ quỹ và giải ngân lương trên cả điện thoại lẫn máy tính bảng. | Khung `AppResponsiveFrame` giữ bảng số liệu cân đối trên tablet, bảo vệ trạng thái ghi lửng bằng `AppCard` cảnh báo nổi bật (`PendingTuitionPaymentCard`, `PendingExpenseWriteCard`). |
| **6. Nhân sự (`hr`)** | Tra cứu hồ sơ nhân viên (mặc định che CCCD/STK), theo dõi quân số ca trực, thiết bị sinh trắc học và kỳ lương. | Bảo mật che thông tin nhạy cảm mặc định (`PrivacyRevealButton`), chuyển đổi 3 phân mục trên `HrHomePage`, `HrStaffingPage`, `HrAttendanceBiometricsPage`, `HrPayrollCommsPage` mượt mà. |
| **7. Bảo vệ / Hỗ trợ (`guard`)** | Trực cổng xác thực mã OTP đón trẻ, ghi sổ khách/giao hàng, báo cáo sự cố an ninh hoặc xem checklist y tế/vệ sinh/bảo trì. | Tự động phân nhánh giao diện Trực cổng an ninh và giao diện Nhân viên hỗ trợ (`GuardSupportHomeView`), thao tác xác thực OTP và nhật ký cổng lớn, dễ bấm ngoài trời. |
