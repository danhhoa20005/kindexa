# 01 — KIỂM TOÁN HIỆN TRẠNG NỀN (BASELINE AUDIT) — KINDEXA MOBILE `v1.0.0`

- **Kho mã nguồn:** `https://github.com/danhhoa20005/kindexa` (`mobile/` trong monorepo `school-management-mobile`)
- **Định danh ứng dụng:** `vn.kindexa.app` (`Kindexa`)
- **Mốc kiểm tra (Baseline):** Tag `v1.0.0` (`6896b687`) / HEAD nhánh làm việc gốc (`566f1077`, phiên bản `1.0.0+13`)
- **Nhánh khắc phục độc lập:** `fix/v1.0.0-remediation` (bảo toàn nguyên vẹn 3 tệp chưa theo dõi của người dùng tại thư mục gốc)
- **Toolchain khóa cứng (`pubspec.lock` & `.fvmrc`):** Flutter `3.47.9` (stable, đã vá `GHSA-frr6-h895-5pxp`) · Dart `3.13.7` · Android `compileSdk=36 / targetSdk=36 / minSdk=24 / NDK 28.2.13676358` · iOS `IPHONEOS_DEPLOYMENT_TARGET=15.0` (Xcode `26.6` / SDK `26.5`)
- **Ngày kiểm toán:** `2026-12-22`

---

## 1. Quy mô & Kiến trúc Hệ thống tại Baseline

| Hạng mục | Hiện trạng tại `v1.0.0` (`1.0.0+13`) | Tệp / Công cụ đối chứng | Kết luận Baseline |
|---|---|---|---|
| Kiến trúc phân tầng | Feature-first Clean Architecture (`presentation → domain ← data`) | `tools/check_architecture.dart` | **ĐẠT** (`0` vi phạm chiều phụ thuộc, `0` chu trình tệp/feature) |
| Quản lý trạng thái | **83 `Bloc<Event, State>` / `0` `Cubit`** | `lib/features/**/bloc/*.dart`, `tools/verify_doc_inventory.py` | **ĐẠT** (`0` `Cubit`, sử dụng `bloc_concurrency`) |
| Phân hệ & Màn hình | **28 features**, **69 `*_page.dart`**, **7 role shells** (`parent`, `teacher`, `principal`, `chef`, `accountant`, `hr`, `guard`) | `lib/features/`, `lib/app/shell/`, `lib/app/router/` | **ĐẠT** |
| Song ngữ & Bản địa hóa | Tiếng Việt (mặc định) & Tiếng Anh (`4,898` khóa đối xứng tại baseline → nâng lên `4,901` khóa sau khắc phục) | `lib/l10n/arb/fragments/`, `tools/merge_arb.dart` | **ĐẠT** (`0` chuỗi giao diện Việt ngữ hardcode ngoài `lib/l10n/`) |
| Quét lộ thông tin nhạy cảm | `2,039` tệp tại baseline (`2,041` tệp sau bổ sung test/module) | `tools/scan_secrets.py` | **ĐẠT** (`0` lộ khóa/JWT/thông tin xác thực) |
| Chuỗi cung ứng & Provenance | GitHub Actions ghim SHA-256 commit, Gradle wrapper ghim checksum, font Nunito OFL | `tools/verify_supply_chain.py`, `tools/verify_version_provenance.py` | **ĐẠT** |

---

## 2. Tái hiện & Phân tích Nguyên nhân Gốc các Lỗi P0 trên GitHub Actions CI

### 2.1. `P0-01` — Thất bại Golden Test trên Linux CI (`mobile-quality-gates.yml` & `mobile-asset-pipeline-ci.yml`)
- **Bằng chứng CI:**
  - Run `50735102651` (`Mobile Engineering Quality Gates`) và Run `50735102624` (`Mobile Production Hardening & Asset Pipeline CI`) tại tag `v1.0.0`.
  - Hai ảnh chuẩn Linux FreeType bị lệch vượt ngưỡng `0.00%` tolerance:
    - `test/app/goldens/linux/teacher_home_light.png`: **`22.36%` pixel diff**.
    - `test/app/goldens/linux/teacher_home_dark.png`: **`22.25%` pixel diff**.
- **Nguyên nhân gốc trong mã nguồn:**
  1. Commit trước khi cắt tag `v1.0.0` đã tinh chỉnh bố cục lưới Bento hôm nay của Giáo viên tại `lib/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart` và chỉ cập nhật 2 ảnh golden macOS (`test/app/goldens/teacher_home_{light,dark}.png`) mà **bỏ sót** 2 ảnh golden canonical Linux (`test/app/goldens/linux/teacher_home_{light,dark}.png`), làm chiều cao tổng thể của dải thẻ Bento trên ảnh Linux cũ lệch dọc so với cây widget mới.
  2. Dòng `41` của `teacher_today_bento_grid.dart` dùng hằng số lệch hệ token `const SizedBox(height: AppSpacing.xs + 2)` (`6px` thay vì `AppSpacing.xs = 4px` của hệ nhịp 4pt).

### 2.2. `P0-02` — Lỗi Thiếu URL Pháp lý Store trên Release Workflow (`mobile-release.yml`)
- **Bằng chứng CI:**
  - Run `50735102669` (`Mobile Signed Release Build`): thất bại sớm với thông báo `Missing required Store production URL 'PRIVACY_POLICY_URL'`.
- **Nguyên nhân gốc & Kiểm chứng thực tế:**
  1. Các trang pháp lý công khai của hệ thống trên tên miền HTTPS thực tế đã hoạt động (`HTTP 200 OK`):
     - `https://chaosin3d.io.vn/privacy`
     - `https://chaosin3d.io.vn/terms`
     - `https://chaosin3d.io.vn/support`
     - `https://chaosin3d.io.vn/account-deletion`
  2. Tuy nhiên, trên GitHub Protected Environment `production-mobile-release`, quản trị viên kho chưa khai báo 4 biến `vars.PRIVACY_POLICY_URL`, `vars.TERMS_URL`, `vars.SUPPORT_URL`, `vars.ACCOUNT_DELETION_URL`, đồng thời `.github/workflows/mobile-release.yml` chưa cho phép truyền override qua `workflow_dispatch.inputs` và chưa tách bước kiểm tra biên dịch iOS không ký (`verify-ios-compile-smoke`) khỏi biến môi trường Store.

### 2.3. `P0-03` & `P0-04` — Rà soát Pipeline Phát hành Android & iOS
- **Android (`P0-03`):**
  - Đã có tách nguồn `src/main` (`store`, `0` quyền `REQUEST_INSTALL_PACKAGES`) và `src/selfupdate` (`internal`), NDK 16 KB ELF + `FULL_RELRO` và fail-closed release signing.
  - **Lỗ hổng phát hiện khi kiểm toán sâu:**
    1. `android/app/proguard-rules.pro` thiếu luật `-keep` cho `KindexaTodayWidgetProvider`, `KindexaQuickStatusWidgetProvider`, `KindexaBaseWidgetProvider`, `KindexaHomeWidgetStore` (nguy cơ R8 rút gọn/đổi tên `AppWidgetProvider` khi build `release` nếu rút gọn lớp mở rộng).
    2. `MainActivity.kt` gỡ `FLAG_SECURE` khi `onResume()` trên mọi kênh build thay vì giữ `FLAG_SECURE` liên tục cho bản `store` khi phiên đã đăng nhập và bật `setRecentsScreenshotEnabled(false)` trên Android 13+.
- **iOS (`P0-04`):**
  - Đã có `vn.kindexa.app` (`Runner`) và `vn.kindexa.app.KindexaWidget` (`KindexaWidgetExtension`), mỗi target đều có `PrivacyInfo.xcprivacy`.
  - **Lỗ hổng phát hiện khi kiểm toán sâu:**
    1. Job `verify-ios-compile-smoke` (`--no-codesign`) bị chặn bởi `--require-store-urls` và chưa kiểm tra `plutil -lint` cho `PlugIns/KindexaWidgetExtension.appex/PrivacyInfo.xcprivacy`.
    2. Job `build-signed-ios-ipa` chỉ nạp 1 provisioning profile cho `Runner` mà thiếu `APPLE_WIDGET_PROVISIONING_PROFILE_BASE64`, mapping `vn.kindexa.app.KindexaWidget` trong `ExportOptions.plist` và kiểm định cấu trúc `KindexaWidgetExtension.appex` bên trong gói `.ipa`.

---

## 3. Các Lỗi Nghiệp vụ, An toàn Dữ liệu & UX Phát hiện Qua Kiểm toán 28 Phân hệ

Bên cạnh 4 hạng mục `P0-01..P0-04`, kiểm toán toàn diện 28 phân hệ và 7 vai trò đã phát hiện **12 nhóm khiếm khuyết (`P1` / `P2`)** cần khắc phục triệt để trong phạm vi Mobile:

1. **Rò thông báo cục bộ & deep-link khi hết phiên / đổi tài khoản (`REM-05` — P1 Security):** Cold-start gặp `401` (`PushNotificationSessionUpdated(null)` khi `prev == null`) chưa gọi `_service.cancelAll()`, và luồng chạm thông báo cục bộ (`_LocalNotificationTapped`) chưa đi qua bộ kiểm định quyền module + `PushConversationAccessVerifier`.
2. **Rơi `Idempotency-Key` khi hoàn tiền học phí gặp timeout (`REM-06` — P1 Financial Integrity):** `AccountantTuitionBloc` chưa ghim `pendingRefund` tương tự `pendingPayment`, khiến đóng sheet sau timeout làm mất `Idempotency-Key` đã gửi.
3. **Mất dữ liệu nháp trong hộp thoại nhập lý do & bottom sheet khi lỗi mạng/server (`REM-07`, `REM-08`, `REM-09` — P1 Teacher/Parent UX):**
   - `showAppReasonDialog` trên `StaffTasksPage`, `TimesheetsPage`, `ParentPickupPage` đóng hộp thoại trước khi API trả kết quả, làm mất đoạn lý do vừa gõ nếu API lỗi.
   - `ClassMealCancellationSheet` và `QuickAddAuthorizedPickerSheet` gọi `Navigator.pop` trước khi BLoC xác nhận lưu thành công; thiếu ánh xạ thông báo tiếng Việt rõ nghĩa cho 3 mã lỗi người đón (`PICKERS_NOT_VERIFIED`, `PICKER_LIMIT_EXCEEDED`, `DUPLICATE_AUTHORIZED_PICKER`).
   - Nút "Tải lại trạng thái" sau `TimeoutFailure` trên `LeaveRequestFormPage`, `AnnouncementFormPage`, `FeedbackFormPage`, `PersonalProfileEditPage` và `TeacherPickupOtpSheet` chưa đối soát server không phá hủy hoặc chưa mở khóa lại biểu mẫu tại chỗ.
4. **An toàn hiển thị dị ứng trẻ em & bảo toàn danh sách người đón (`REM-10`, `REM-16b` — P1 Child Safety):**
   - Một số mã dị nguyên tiếng Anh từ backend (`crustacean`, `peanut`, `tree_nut`...) chưa qua bộ từ điển Việt hóa đồng nhất hoặc chưa làm nổi bật nhãn `Sốc phản vệ` (`anaphylaxis`).
   - `ChatThreadBloc` làm rơi `studentAllergies` khi cập nhật trạng thái lưu trữ / gửi tin nhắn.
   - `buildProfileChangesDiff` chỉ gửi các `authorizedPickers` đang `isActive == true`, làm backend ghi đè mất lịch sử người đón `isActive == false`.
5. **Sai lệch nút Giải trừ khẩn cấp của Bảo vệ so với Controller Backend (`REM-11` — P1 RBAC):** `GuardIncidentsHandoverPage` hiển thị nút kết thúc chế độ khẩn cấp cho vai trò `guard`, trong khi `guardController.js:979` chỉ cho phép `admin` / `principal` (`403 Forbidden`).
6. **Phơi bày PII/lương trên màn Nhân sự (`REM-12` — P1 Privacy):** `HrEmployeeFormSheet` chưa che mặc định CCCD/lương/số tài khoản khi mở sửa hồ sơ; `HrDrilldownMapper` chưa che PII/lương trong bản ghi chi tiết nhật ký kiểm toán (`auditDetailFromJson`).
7. **Cô lập bộ nhớ nháp chỉ đạo Hiệu trưởng theo Tenant (`REM-13` — P1 Multi-Tenant):** Biến tĩnh nháp chỉ đạo trong `InternalDirectiveSheet` cần được gắn khóa `(tenantId, userId)` + đăng ký `SessionEvents.registerCacheClearer` và tách khỏi chu trình import DI.
8. **Chặn miễn giảm vượt tổng thu & khóa cấu hình lương kỳ đã chốt (`REM-14` — P1 Accounting):** `TuitionFeeScheduleSheet` cho phép nhập `discount > grossTotal`; `SalaryConfigSheet` chưa khóa theo trạng thái kỳ kế toán đã đóng.
9. **Fail-closed hủy mẫu thức ăn 24h & khóa ghi trùng Bếp trưởng (`REM-15` — P1 Kitchen Safety):** `KitchenFoodSample.canDisposeNormal` trả `true` khi `storedAt == null` (vi phạm nguyên tắc lưu mẫu tối thiểu 24h QĐ 1246/BYT); `ChefDailyBloc` cần chặn gửi lặp cùng thao tác khi `writeRecoveryFailure != null`.
10. **Đồng bộ cổng `enabledModules` trên Shell Hiệu trưởng, Nhân sự & Menu nhanh (`REM-16a` — P2 Consistency):** Chuẩn hóa ánh xạ `TenantModuleGate` cho `PrincipalShell`, `HrShell` (Tab 4 `HrPayrollCommsPage`) và `FacebookQuickRailCatalog`.

---

## 4. Điểm Đánh Giá Baseline Trước Khắc Phục (`v1.0.0` gốc)

| Hạng mục kiểm toán | Điểm Baseline (/10) | Lý do trừ điểm tại Baseline |
|---|---:|---|
| 1. Build, Golden & CI Readiness | **7.4 / 10** | Đỏ CI trên 2 ảnh Golden Linux (`22.36%` / `22.25%`); `verify-ios-compile-smoke` chưa tách khỏi biến Store URL; thiếu profile WidgetKit trong `build-signed-ios-ipa`; thiếu ProGuard keep cho Android Home Widget. |
| 2. Nghiệp vụ Phụ huynh & Giáo viên | **8.8 / 10** | Đóng sớm sheet cắt suất/thêm người đón và mất nháp khi lỗi mạng; thiếu đối soát không mất nháp trên 4 biểu mẫu tạo mới/sửa hồ sơ; rơi `studentAllergies` trong `ChatThreadBloc`; rơi người đón `inactive` khi gửi yêu cầu sửa hồ sơ. |
| 3. Nghiệp vụ 5 Vai trò Vận hành | **8.7 / 10** | Nút giải trừ khẩn cấp Bảo vệ lệch quyền backend (`403`); hoàn tiền học phí chưa ghim `Idempotency-Key` qua đóng sheet; hủy mẫu thực phẩm thiếu `storedAt` chưa fail-closed; PII/lương hiển thị thô trong nhật ký kiểm toán HR. |
| 4. UI/UX, Responsive & Accessibility | **9.3 / 10** | Lệch token `AppSpacing.xs + 2` trên Bento Giáo viên; một số mã dị nguyên tiếng Anh (`crustacean`) chưa dịch sang tiếng Việt thân thiện ở chip cảnh báo. |
| 5. Bảo mật Mobile & Cô lập Multi-Tenant | **9.0 / 10** | Cold-start `401` chưa dọn khay thông báo OS; chạm thông báo cục bộ chưa thẩm định lại `verifyConversationAccess`; `MainActivity` gỡ `FLAG_SECURE` ở foreground trên kênh `store`. |
| 6. Kiến trúc, Code Quality & Test Coverage | **9.4 / 10** | Kiến trúc `83 BLoCs / 0 Cubits` và độ phủ nền rất tốt (`80.41%`), nhưng thiếu cổng test tự động phát hiện lệch chiều cao Golden macOS ↔ Linux. |
| **Trung bình Baseline có trọng số** | **8.78 / 10** | **Chưa đủ điều kiện `9.5+/10` — yêu cầu thực thi vòng lặp tự sửa lỗi toàn diện.** |
