# 06 — SẴN SÀNG CI/CD & PIPELINE PHÁT HÀNH ANDROID / iOS (CI & RELEASE READINESS)

Báo cáo này ghi nhận kết quả sửa chữa và kiểm chứng thực tế toàn bộ 3 workflow GitHub Actions (`mobile-quality-gates.yml`, `mobile-asset-pipeline-ci.yml`, `mobile-release.yml`) cùng hai pipeline biên dịch native **Android (`P0-03`)** và **iOS (`P0-04`)** cho **Kindexa Mobile `v1.0.0` (`1.0.0+13`)**.

---

## 1. Trạng Thái Từng Workflow & Job Sau Khắc Phục

| Workflow | Job | Lý do lỗi tại `v1.0.0` gốc | Giải pháp khắc phục đã triển khai | Kết quả kiểm chứng thực tế |
|---|---|---|---|---|
| `mobile-quality-gates.yml` | `standards-and-static-gates` | Đạt sẵn tại baseline | Bổ sung kiểm chứng 4,901 khóa ARB song ngữ, `8/8` guard mutations, `0` lỗi lint/kiến trúc/metrics. | **`PASS`** (`run_quality_gates.sh --full` Exit `0`) |
| `mobile-quality-gates.yml` | `tests-and-coverage` | Đạt sẵn tại baseline | Mở rộng lên **`1,926`** bài kiểm thử non-golden; LCOV đạt `total 80.26%`, `handwritten 85.31%`, `domain_data_bloc 87.95%`, `critical_paths 90.13%`, `28/28` features vượt sàn. | **`PASS`** (`1,926 / 1,926` PASS) |
| `mobile-quality-gates.yml` & `mobile-asset-pipeline-ci.yml` | `golden-tests-linux` | **FAIL (`P0-01`)** tại Run `50735102651` & `50735102624`: `teacher_home_light.png` lệch `22.36%`, `teacher_home_dark.png` lệch `22.25%`. | Chuẩn hóa `AppSpacing.xs` trong `teacher_today_bento_grid.dart:41`, cập nhật đồng bộ ảnh golden macOS & Linux, thêm cổng `golden_cross_platform_sync_test.dart` (`0.000000%` sai lệch khối dòng). | **`PASS`** (`14 / 14` Golden tests PASS ở `0.00%` tolerance) |
| `mobile-asset-pipeline-ci.yml` | `android-build-smoke` & `ios-simulator-smoke` | Đạt tại baseline, thiếu `-keep` ProGuard cho Android Widget providers | Bổ sung luật `-keep` cho `Kindexa*WidgetProvider` & `KindexaHomeWidgetStore` trong `android/app/proguard-rules.pro`. | **`PASS`** (APK build + `7/7` lib 64-bit đạt `16 KB ELF + FULL_RELRO` + fail-closed `bundleRelease`) |
| `mobile-release.yml` | `verify-ios-compile-smoke` (`--no-codesign`) | **FAIL liên đới (`P0-02` / `P0-04`)**: phụ thuộc biến Store URLs của môi trường ký và chưa kiểm tra `PrivacyInfo.xcprivacy` của `KindexaWidgetExtension.appex`. | Tách hoàn toàn `verify-ios-compile-smoke` khỏi `production-mobile-release` & `--require-store-urls`; kiểm định `plutil -lint` cho cả `Runner.app` và `PlugIns/KindexaWidgetExtension.appex`. | **`PASS`** (`Xcode 26.6` build `Runner.app` `39.3 MB` trong `40.1s`, cả 4 tệp `Info.plist` & `PrivacyInfo.xcprivacy` `OK`) |
| `mobile-release.yml` | `verify-and-build-android-aab` (Signed Store AAB) | **FAIL (`P0-02`)** tại Run `50735102669`: `Missing required Store production URL 'PRIVACY_POLICY_URL'`. | Cho phép truyền URL qua `workflow_dispatch.inputs` hoặc `vars.*`; giữ nghiêm ngặt cơ chế **fail-closed** kèm chẩn đoán `BLOCKED_EXTERNAL (P0-02)` khi thiếu URL được chủ dự án phê duyệt hoặc thiếu Android Upload Keystore. | **Code `PASS` / Chạy ký thật: `BLOCKED_EXTERNAL`** |
| `mobile-release.yml` | `build-signed-ios-ipa` (Signed Store IPA) | Thiếu nạp provisioning profile riêng cho target `vn.kindexa.app.KindexaWidget` (`P0-04`) và biến Store URLs (`P0-02`). | Nạp & xác thực đồng thời 2 profile (`vn.kindexa.app` + `vn.kindexa.app.KindexaWidget`), ghi `ExportOptions.plist` cho cả 2 bundle ID và kiểm định cấu trúc `.appex` trong `verify_version_provenance.py`. | **Code `PASS` / Chạy ký thật: `BLOCKED_EXTERNAL`** |

---

## 2. Bằng Chứng Kiểm Chứng Thực Chạy Pipeline Android (`P0-03`) & iOS (`P0-04`)

1. **Đồng bộ Phiên bản & Định danh (`verify_version_provenance.py`):**
   - `1.0.0+13` (`versionName = 1.0.0`, `versionCode = 13`, `applicationId` / `PRODUCT_BUNDLE_IDENTIFIER` = `vn.kindexa.app`, WidgetKit = `vn.kindexa.app.KindexaWidget`) đồng nhất tuyệt đối trên `pubspec.yaml`, `AppBuildInfo`, `build.gradle.kts`, `Runner/Info.plist` và `KindexaWidget/Info.plist`.
2. **Tách Bạch Kênh Phân Phối Store vs Internal (`verify_distribution_channel.py --run-gradle-checks`):**
   - `A01-T01`: Merged Release Manifest kênh `store` có **`0`** quyền `REQUEST_INSTALL_PACKAGES` và **`0`** `apk_installer_paths`.
   - `A01-T02`: Cả 3 tổ hợp cấu hình xung đột (`bundleRelease + internal`, `store + enableSelfUpdateInstaller=true`, `store + ENABLE_GITHUB_SELF_UPDATE=true`) đều bị Gradle chặn fail-closed.
   - `A01-T03`: Merged Release Manifest kênh `internal` giữ đầy đủ `REQUEST_INSTALL_PACKAGES` và `FileProvider` cho tính năng tự cập nhật nội bộ qua SHA-256.
3. **Căn Chỉnh Trang Nhớ 16 KB ELF & Bảo Mật Nhị Phân Android 15/16 (`check_16kb_elf.py`):**
   - Kiểm tra thực tế `build/app/outputs/flutter-apk/app-debug.apk`: **`7 / 7`** thư viện `.so` 64-bit (`arm64-v8a` & `x86_64`: `libflutter.so`, `libdartjni.so`, `libdatastore_shared_counter.so`, `libVkLayer_khronos_validation.so`) đạt `PT_LOAD >= 16 KB`, lưu `ZIP_STORED` căn chỉnh offset `16 KB` và bật **`FULL_RELRO`** (`0 failed`).
4. **Fail-Closed Android Release Signing:**
   - Chạy `flutter build appbundle --release` khi không gắn keystore thật chủ động từ chối đóng gói (`PASS: Android release build failed closed without production keystore`), tuyệt đối không tạo khóa giả.
5. **Biên Dịch iOS Release `--no-codesign` trên Xcode `26.6` (`Build 17F113`):**
   - `flutter build ios --release --no-codesign` xuất thành công `build/ios/iphoneos/Runner.app` (`39.3 MB`).
   - `plutil -lint` xác nhận hợp lệ cả 4 tệp trong gói biên dịch: `Runner.app/Info.plist` (có `ITSAppUsesNonExemptEncryption`), `Runner.app/PrivacyInfo.xcprivacy`, `Runner.app/PlugIns/KindexaWidgetExtension.appex/Info.plist`, `Runner.app/PlugIns/KindexaWidgetExtension.appex/PrivacyInfo.xcprivacy`.

---

## 3. Danh Mục Phụ Thuộc Hạ Tầng Bên Ngoài (`BLOCKED_EXTERNAL`)

Các hạng mục dưới đây nằm ngoài mã nguồn repository và cần Chủ dự án / DevOps cấu hình trên GitHub Protected Environment `production-mobile-release` trước khi phát hành gói ký chính thức lên Google Play & App Store:

| Mã hạng mục | Hạng mục bị chặn ngoài môi trường mã nguồn | Bằng chứng hiện trạng | Hành động mở chặn cần Chủ dự án thực hiện |
|---|---|---|---|
| **`EXT-01` (`P0-02`)** | Khai báo 5 biến URL sản xuất trong GitHub Environment `production-mobile-release` (`PROD_API_BASE_URL`, `PRIVACY_POLICY_URL`, `TERMS_URL`, `SUPPORT_URL`, `ACCOUNT_DELETION_URL`). | Các trang `https://chaosin3d.io.vn/{privacy,terms,support,account-deletion}` đã trả `HTTP 200`, nhưng biến môi trường GitHub chưa được điền nên Run `50735102669` dừng fail-closed. | Phê duyệt chính thức các URL pháp lý dành cho ứng dụng mầm non và lưu vào `Settings → Environments → production-mobile-release` (hoặc nhập trực tiếp qua `workflow_dispatch` inputs vừa bổ sung). |
| **`EXT-02` (`P0-03`)** | Khóa ký phát hành Android Organization (`ANDROID_KEYSTORE_BASE64`, cùng 3 biến thông tin mở khóa keystore) trên `production-mobile-release`. | Cổng `bundleRelease` từ chối đóng gói khi thiếu keystore thật (đúng thiết kế an toàn `HN-005`). | Khởi tạo Upload Keystore chính thức, đăng ký Google Play App Signing và nạp vào GitHub Environment `production-mobile-release`. |
| **`EXT-03` (`P0-04`)** | Chứng chỉ Apple Distribution Tổ chức & bộ đôi Provisioning Profiles (`APPLE_DISTRIBUTION_TEAM_ID` khác Personal Team `8PH76Z79P7`, `.p12`, profile `vn.kindexa.app` và profile `vn.kindexa.app.KindexaWidget`). | Dự án Xcode hiện gắn Team phát triển cá nhân `8PH76Z79P7`; `verify-ios-compile-smoke` đã `PASS`, còn `build-signed-ios-ipa` chặn Personal Team đúng quy chuẩn App Store. | Nạp chứng chỉ Apple Developer Program (Organization) kèm 2 App Store Provisioning Profiles có cùng App Group cho `Runner` và `KindexaWidgetExtension`. |
| **`EXT-04` (`DEVICE_ONLY`)** | Đo hiệu năng `profile`/`release` trực tiếp trên dàn máy Android/iPhone vật lý đa phân khúc (`HN-016` / `HN-033`). | Phiên kiểm toán hiện tại không có điện thoại Android/iPhone cắm cáp USB trực tiếp (`adb devices` trống; `devicectl` báo các iPhone ngoại tuyến). | Cắm thiết bị Android & iPhone vật lý chạy `integration_test/` ở chế độ `--profile` để điền bảng đo cold-start/frame-timing thực tế trước khi mở rộng rollout. |
