# TEST_RESULTS.md — Báo Cáo Kết Quả Kiểm Thử Tự Động, Golden, Coverage & Thiết Bị Thực Tế

- **Dự án:** Kindexa Mobile (`school_mobile` `0.3.4+12`, nhánh `developer`)
- **Ngày chạy kiểm chứng:** `2026-12-19`
- **Môi trường:** macOS `darwin-arm64`, Flutter `3.47.9` / Dart `3.13.7`, iOS Simulator `iPhone 17e` (`iOS 26.5`), Android USB Physical Device `OPPO CPH2001` (`AATSFI85TK79W8DM`, Android 11 API 30).

---

## 1. Bảng Tổng Hợp Trạng Thái Các Cổng Chất Lượng Thực Chạy

| Cổng kiểm chứng | Lệnh thực thi | Trạng thái | Bằng chứng đo lường thực tế |
|---|---|---|---|
| **1. Quét bí mật & thông tin nhạy cảm (`OPS-01`)** | `python3 tools/scan_secrets.py` | **`PASS`** | Quét `2,004` tệp tracked/working-tree — **`0` lộ lọt credential/PII** (`7/7` self-test dương tính & `5/5` âm tính sạch). |
| **2. Nguồn gốc phiên bản & Chuỗi cung ứng (`OPS-05 / OPS-08`)** | `python3 tools/verify_version_provenance.py` & `verify_supply_chain.py` | **`PASS`** | Đồng bộ `0.3.4+12` trên `pubspec.yaml`, `AppBuildInfo`, Android & iOS (`IPHONEOS_DEPLOYMENT_TARGET=15.0`), SHA-pinned workflows & lockfiles hợp lệ. |
| **3. Đồng bộ Kiểm kê Tài liệu & Ngân sách Asset (`HN9-017`)** | `python3 tools/verify_doc_inventory.py` | **`PASS`** | `28` features, `83` BLoCs / `0` Cubits, `69` pages, `4,726` khóa `vi`/`en` ARB, `quality_baseline = 0`, `assets = 230` tệp (`6,187,232 / 6,500,000 B`). |
| **4. Kiểm thử Đột biến Bảo vệ Cổng (`Mutation Testing`)** | `python3 tools/verify_guard_mutations.py` | **`PASS`** | **`8/8` đột biến bị tiêu diệt (`KILLED MUT-01..MUT-08`)**, `0` bỏ lọt (`secret`, `sdk-floor`, `supply-chain`, `coverage`, `structural-debt`, `elf-alignment`, `architecture`, `allergy-runtime`). |
| **5. Định dạng mã nguồn & Đồng bộ L10n (`120 cols`)** | `dart format --output=none --set-exit-if-changed -l 120` & `flutter gen-l10n` | **`PASS`** | `1,295` tệp Dart chuẩn định dạng (`0` lệch), `4,726` khóa song ngữ `vi`/`en` + `818` khóa thuần Dart khớp `1:1`. |
| **6. Phân tích tĩnh nghiêm ngặt (`Strict Analyzer + VGA 10.3.0`)** | `flutter analyze --fatal-infos --fatal-warnings` | **`PASS`** | **`No issues found!`** (`0` errors, `0` warnings, `0` infos). |
| **7. Kiến trúc Clean Architecture, Zero-Cubit & Chỉ số Cấu trúc** | `dart run tools/check_architecture.dart` & `check_quality_metrics.dart` | **`PASS`** | Quét `997` tệp `lib/` & `289` tệp `test/`: **`0` vi phạm kiến trúc/BLoC/bảo mật, `0` chu trình file/feature (Tarjan SCC), `0` `// ignore:`, `0` skipped test**. |
| **8. Bộ kiểm thử Unit, Widget, Accessibility, Motion & Golden** | `TZ=UTC bash tools/run_quality_gates.sh --full` | **`PASS`** | **`1,858 / 1,858` ca kiểm thử đạt `100%`** (`1,853` ca suite chính + `5` ca kiểm thử biên múi giờ non-UTC `Asia/Ho_Chi_Minh`, bao gồm `8` ca mới trong `test/qa/goat_design_system_motion_responsive_test.dart` và toàn bộ Golden tests). |
| **9. Kiểm thử E2E Tích hợp trên iOS Simulator** | `flutter test integration_test/app_test.dart -d 4B83E6C6-7137-474F-9692-66B7B11261E0` | **`PASS`** | Luồng đăng nhập Phụ huynh → chuyển các tab giọt nước → xem học phí/chăm sóc → đăng xuất → đăng nhập Giáo viên hoàn tất xanh (`00:41 +1: All tests passed!`). |
| **10. Build Release APK, Chuẩn `16 KB` ELF & Cài Máy Thật Android** | `bash tools/build_internal_apk.sh` + `adb -s AATSFI85TK79W8DM install -r ...` | **`PASS`** | `app-release.apk` đã ký release, `8/8` thư viện 64-bit đạt `16 KB ELF + FULL_RELRO`, cài đặt `Success` và khởi chạy `vn.kindexa.app` trên máy thật `OPPO CPH2001` (màn hình máy thật đang ở khóa OS khi chụp `screencap`). |
| **11. Build & Cài Đặt iOS Simulator Live Backend** | `flutter build ios --simulator ...` + `xcrun simctl install & launch` | **`PASS`** | Cài đặt và khởi chạy mượt `vn.kindexa.app` trên `iPhone 17e` (`iOS 26.5`) kết nối API thật `https://chaosin3d.io.vn/api/v1`. |

---

## 2. Báo Cáo Độ Phủ Mã Nguồn (LCOV Coverage Ratchet — 4 Tầng & 28 Phân Hệ)

### 2.1. Bốn Tầng Coverage Toàn Dự Án
- **`total`:** `74,728 / 93,173` dòng = **`80.20%`** *(ngưỡng sàn `>= 78.50%` — **PASS**)*
- **`handwritten`:** `68,916 / 80,870` dòng = **`85.22%`** *(ngưỡng sàn `>= 84.00%` — **PASS**)*
- **`domain_data_bloc`:** `24,936 / 28,400` dòng = **`87.80%`** *(ngưỡng sàn `>= 85.50%` — **PASS**)*
- **`critical_paths`:** `13,525 / 15,008` dòng = **`90.12%`** *(ngưỡng sàn `>= 90.00%` — **PASS**)*

### 2.2. Độ Phủ Chi Tiết Đủ 28/28 Phân Hệ (`100% >= 80%`)

| Phân hệ | Dòng phủ | Tỷ lệ | Sàn | Phân hệ | Dòng phủ | Tỷ lệ | Sàn |
|---|---|---|---|---|---|---|---|
| `accounting_ops` | `6374/7393` | **`86.22%`** | `85.00%` | `notifications` | `1295/1446` | **`89.56%`** | `84.00%` |
| `announcements` | `527/629` | **`83.78%`** | `82.00%` | `nutrition` | `1545/1910` | **`80.89%`** | `80.00%` |
| `app_update` | `707/833` | **`84.87%`** | `84.00%` | `parent_home` | `1429/1651` | **`86.55%`** | `84.00%` |
| `attendance` | `1581/1820` | **`86.87%`** | `85.00%` | `personal_profile` | `782/939` | **`83.28%`** | `81.00%` |
| `auth` | `1437/1569` | **`91.59%`** | `90.00%` | `pickups` | `3145/3587` | **`87.68%`** | `85.00%` |
| `chat` | `2077/2562` | **`81.07%`** | `80.00%` | `principal_ops` | `7258/8494` | **`85.45%`** | `84.00%` |
| `classrooms` | `2345/2911` | **`80.56%`** | `80.00%` | `profile_requests` | `1230/1483` | **`82.94%`** | `82.00%` |
| `daily_care` | `2240/2687` | **`83.36%`** | `81.00%` | `settings` | `1875/2300` | **`81.52%`** | `80.00%` |
| `feedback` | `316/389` | **`81.23%`** | `80.00%` | `staff_payroll` | `698/861` | **`81.07%`** | `80.00%` |
| `guard_ops` | `5180/6087` | **`85.10%`** | `84.00%` | `staff_tasks` | `815/981` | **`83.08%`** | `81.00%` |
| `health` | `822/914` | **`89.93%`** | `87.00%` | `staff_timekeeping` | `1566/1941` | **`80.68%`** | `80.00%` |
| `hr_ops` | `5442/6761` | **`80.49%`** | `80.00%` | `students` | `578/632` | **`91.46%`** | `90.00%` |
| `kitchen_ops` | `5434/6445` | **`84.31%`** | `80.00%` | `teacher_home` | `1037/1196` | **`86.71%`** | `85.00%` |
| `leave_requests` | `889/1019` | **`87.24%`** | `86.00%` | `tuition` | `905/1080` | **`83.80%`** | `80.00%` |
