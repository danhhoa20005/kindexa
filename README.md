# Kindexa — Mobile App (Flutter)

Ứng dụng di động đa người thuê (multi-tenant) dành cho **Phụ huynh và Cán bộ, Giáo viên, Nhân viên nhà trường** được cấp tài khoản trên hệ thống quản lý trường mầm non Kindexa (`/api/v1`), hỗ trợ đầy đủ **7 vai trò** (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard` kèm phân loại nhân viên hỗ trợ).

> Hỗ trợ đồng thời cả bố cục **monorepo** (`mobile/`) và **kho độc lập** (`kindexa`, gốc tại `.`). Nếu chạy từ monorepo, thực hiện `cd mobile` trước các lệnh bên dưới; nếu ở kho độc lập, chạy trực tiếp tại thư mục gốc.
>
> **Quy chuẩn nhánh Git (`main` & `developer`):** Kho GitHub `kindexa` có **2 nhánh dài hạn** — `main` (phát hành ổn định) và `developer` (phát triển chính). Đợt hoàn thiện mobile dùng nhánh tạm `codex/kindexa-developer-remediation` và draft PR vào `developer` để review mã, tài liệu và CI trước khi hợp nhất. Việc phát hành từ `main` được thực hiện riêng.

---

## Kiến trúc & Công nghệ

- **Toolchain đã xác minh:** Flutter `3.47.9` (stable, vá `GHSA-frr6-h895-5pxp`), Dart `3.13.7`, Android `compileSdk=36` / `targetSdk=36` / `minSdk=24` / NDK `28.2.13676358` (AGP `9.0.1`, Gradle `9.1.0`, hỗ trợ trang nhớ 16 KB ELF & edge-to-edge Android 15/16), Xcode `26.6` / iOS SDK `26.5` (`IPHONEOS_DEPLOYMENT_TARGET=15.0`, kèm `PrivacyInfo.xcprivacy`).
- **Hệ thiết kế & Bản địa hóa:** Material Design 3, hệ token *Green & Sunshine*, font `Nunito` (5 trọng lượng, OFL), **giao diện Sáng cố định ở runtime (`ThemeMode.light`) theo định hướng sản phẩm v0.3.x** (bảng màu Dark trong design tokens chỉ dùng cho kiểm thử tương thích component/golden, không mở công tắc Dark Mode trong Cài đặt), Tiếng Việt (mặc định) & Tiếng Anh (`4,844` khóa `vi`/`en` đồng bộ qua ARB fragments + `PureL10n`, 0 chuỗi tiếng Việt hardcode người dùng).
- **Feature-first Clean Architecture:** `domain` (Dart thuần) · `data` (DTO / mapper / datasource / repository) · `presentation` (Full BLoC Event/State, pages, widgets).
- **Quy mô hiện tại:** **28 features**, **83 BLoCs / 0 Cubits** (cấm `Cubit` bằng cổng tĩnh), **69 pages**.
- **DI & Điều hướng:** `get_it`, `go_router` (`StatefulShellRoute.indexedStack`), phân quyền & ẩn tab phân hệ tắt tập trung qua `RoleNavRegistry` + `RouteGuard` + `UnreadBadgesBloc` cô lập theo `SessionScope`.
- **Mạng & Bảo mật:** `dio`, `flutter_secure_storage` (JWT và marker đối soát không PII lưu Keychain/Keystore theo hàng đợi tuần tự fail-closed), `connectivity_plus`, bắt buộc HTTPS trên `staging`/`prod`, cấm cleartext & Auto Backup Android, lá chắn riêng tư native (`FLAG_SECURE` Android & blur cover iOS), `RedactedLogger` che PII/secrets (`RAW_DEV_LOG` gate), chỉ tự động retry `GET`; thao tác thu/chi tiền và bàn giao trẻ chưa rõ kết quả giữ nguyên intent/`Idempotency-Key` xuyên đóng modal, đổi lớp/ngày và khôi phục đối soát không PII sau process death. Không lưu cục bộ hồ sơ trẻ em/sức khỏe/tài chính.

---

## Cấu trúc thư mục

```text
<mobile-root>/          # `mobile/` trong monorepo hoặc `.` trong kho độc lập kindexa
├── lib/
│   ├── main.dart / bootstrap.dart
│   ├── app/            # config, di, navigation (RoleNavRegistry), router, 7 role shells, theme
│   ├── core/           # bloc, errors, formatting (SchoolTime UTC+7), l10n, logging (RedactedLogger),
│   │                   # network, platform (NativePrivacyShield), result, session, storage, widgets
│   ├── features/       # 28 features: accounting_ops, announcements, app_update, attendance, auth, chat,
│   │                   # classrooms, daily_care, feedback, guard_ops, health, hr_ops, kitchen_ops,
│   │                   # leave_requests, notifications, nutrition, parent_home, personal_profile,
│   │                   # pickups, principal_ops, profile_requests, settings, staff_payroll,
│   │                   # staff_tasks, staff_timekeeping, students, teacher_home, tuition
│   └── l10n/           # ARB fragments theo feature (`arb/fragments/`) + code gen (`gen/`)
├── android/            # targetSdk 36, 16 KB ELF, edge-to-edge (v35), fail-closed release signing
├── ios/                # iOS 15.0+, Xcode 26 / SDK 26, PrivacyInfo.xcprivacy, SceneDelegate blur cover
├── test/               # Unit, Mapper, Repository, BLoC, Widget, Architecture/Security & Golden tests
├── integration_test/   # E2E 7 vai trò + subtype + benchmark 60Hz/120Hz
├── tools/              # merge_arb.dart, check_file_length.sh, check_architecture.dart,
│                       # check_quality_metrics.dart, verify_coverage_ratchet.py,
│                       # verify_doc_inventory.py, verify_version_provenance.py,
│                       # verify_supply_chain.py, scan_secrets.py, check_16kb_elf.py, asset_pipeline/
├── docs/               # Tài liệu kiến trúc, hợp đồng API, kiểm thử, Release Readiness & hoa-nang-9-10/
├── dart_test.yaml      # Khai báo tag `golden` (Linux FreeType `goldens/linux/` cho CI & macOS CoreText cục bộ)
└── AGENTS.md           # Quy chuẩn kỹ thuật bắt buộc cho Developer & Agent
```

---

## Cài đặt & Chạy phát triển

> **Yêu cầu phiên bản Flutter (`B-01`):** Kho mã nguồn ghim cứng `pubspec.lock` theo **Flutter `3.47.9` / Dart `3.13.7`** (đã khai báo trong `.fvmrc`).
> - Nếu chạy `flutter pub get --enforce-lockfile` (chuẩn CI/reproducible build), cần dùng đúng **Flutter `3.47.9`** (`fvm use 3.47.9` hoặc `git -C "$(dirname "$(which flutter)")/.." checkout 3.47.9`).
> - Nếu đang cài Flutter `stable` mới hơn trên máy cá nhân (ví dụ `3.50.x` kèm bản `intl` / SDK pin mới hơn), `--enforce-lockfile` sẽ từ chối cập nhật `pubspec.lock`; khi đó hãy chuyển về `3.47.9` qua FVM hoặc chạy `flutter pub get` cục bộ và không commit thay đổi `pubspec.lock` ngoài đợt nâng SDK.

```bash
# Nếu đang ở thư mục gốc monorepo, mở thư mục mobile trước:
# cd mobile

# Khuyến nghị dùng FVM để khớp chính xác Flutter 3.47.9 trong .fvmrc:
# fvm flutter pub get --enforce-lockfile
flutter pub get --enforce-lockfile
dart run tools/merge_arb.dart && flutter gen-l10n
```

Truyền cấu hình môi trường qua `--dart-define` (**không hard-code IP LAN, domain production hay secret trong mã nguồn**):

```bash
# Android Emulator kết nối backend cục bộ trên máy host:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1

# iOS Simulator kết nối backend cục bộ:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://127.0.0.1:5001/api/v1

# Môi trường staging (bắt buộc HTTPS; tùy chọn truyền URL pháp lý HTTPS công khai):
flutter run \
  --dart-define=APP_ENV=staging \
  --dart-define=API_BASE_URL=https://staging.invalid/api/v1 \
  --dart-define=PRIVACY_POLICY_URL=https://api.example.edu.vn/privacy \
  --dart-define=TERMS_URL=https://api.example.edu.vn/terms \
  --dart-define=SUPPORT_URL=https://api.example.edu.vn/support \
  --dart-define=ACCOUNT_DELETION_URL=https://api.example.edu.vn/account-deletion
```

> **Lưu ý bảo mật:** Khi `APP_ENV=staging`, `APP_ENV=prod` hoặc bản build `--release`, `AppConfig` bắt buộc `API_BASE_URL` và mọi URL pháp lý phải dùng `https://`.

---

## Kiểm thử & Cổng chất lượng

Chạy trọn bộ cổng kiểm định chuẩn (khớp 100% với GitHub Actions CI):

```bash
# 1. Đồng bộ l10n & định dạng chuẩn (page_width=120)
dart run tools/merge_arb.dart && flutter gen-l10n
dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools

# 2. Phân tích tĩnh nghiêm ngặt, kiến trúc (0 Cubit / 0 cycle / RAW_DEV_LOG) & structural ratchet (LOC advisory)
flutter analyze --fatal-infos --fatal-warnings
dart run tools/check_architecture.dart --graph
dart run tools/check_quality_metrics.dart

# 3. Bộ test Unit / BLoC / Widget (non-golden) dưới TZ=UTC kèm LCOV coverage ratchet 4 tầng + 28 features
TZ=UTC flutter test --exclude-tags=golden --coverage -r compact
python3 tools/verify_coverage_ratchet.py --lcov coverage/lcov.info --baseline tools/coverage_baseline.json

# 4. Bộ test Golden chuẩn (Linux FreeType canonical trên CI `ubuntu-24.04` & macOS arm64 cục bộ, ngưỡng 0.00% pixel diff)
TZ=UTC flutter test --tags=golden -r compact

# 5. Kiểm thử bất biến múi giờ (UTC / Asia/Ho_Chi_Minh / America/Los_Angeles)
TZ=Asia/Ho_Chi_Minh flutter test test/core/formatting/formatters_timezone_test.dart -r compact
TZ=America/Los_Angeles flutter test test/core/formatting/formatters_timezone_test.dart -r compact

# 6. Cổng Bảo mật, Provenance, Supply-Chain, Đồng bộ Tài liệu & Asset Pipeline (offline, 0 API key ngoài)
python3 tools/scan_secrets.py --self-test && python3 tools/scan_secrets.py
python3 tools/verify_version_provenance.py --self-test && python3 tools/verify_version_provenance.py
python3 tools/verify_supply_chain.py --self-test && python3 tools/verify_supply_chain.py
python3 tools/verify_doc_inventory.py --self-test && python3 tools/verify_doc_inventory.py
tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py validate --all
tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py registry --check --strict-unused
```

---

## Build & Kiểm tra Native (Android 16 KB ELF / iOS)

```bash
# Android Debug APK smoke + kiểm tra căn chỉnh 16 KB ELF cho thư viện 64-bit:
flutter build apk --debug \
  --dart-define=APP_ENV=dev \
  --dart-define=API_BASE_URL=https://staging.invalid/api/v1
python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-debug.apk

# Android Release AAB (fail-closed — yêu cầu android/key.properties hoặc biến KEYSTORE_*):
flutter build appbundle --release \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://api.example.edu.vn/api/v1
python3 tools/check_16kb_elf.py build/app/outputs/bundle/release/app-release.aab

# iOS Simulator smoke (không cần chứng chỉ ký):
flutter build ios --simulator --debug --no-codesign \
  --dart-define=APP_ENV=dev \
  --dart-define=API_BASE_URL=https://staging.invalid/api/v1
plutil -lint ios/Runner/PrivacyInfo.xcprivacy ios/Runner/Info.plist
```

> **Fail-closed Release Signing:** Bản build Android `--release` sẽ chủ động thất bại (`SECURITY (HN-005)`) nếu thiếu keystore production thật. Chỉ truyền `-PallowDebugReleaseSigning=true` khi đo kích thước / kiểm tra R8 & 16 KB cục bộ; tuyệt đối không phân phối artifact ký debug.

---

## Tài liệu chi tiết

### Hồ sơ Nâng cấp Chuẩn 9–10/10 theo GitHub Spec Kit (`docs/quality/hoa-nang-9-10/` — Cập nhật `2026-12-09`)

- [`docs/quality/hoa-nang-9-10/status.md`](docs/quality/hoa-nang-9-10/status.md) — Trạng thái chương trình nâng cấp `006-hoa-nang-9-10-upgrade` (`HN9-001`..`HN9-020`, `T01`..`T48`)
- [`docs/quality/hoa-nang-9-10/traceability.csv`](docs/quality/hoa-nang-9-10/traceability.csv) — Ma trận truy vết đầy đủ từ Phát hiện → `C01..C20` → Backlog → `FR` → Task Spec Kit → Code/Test → Evidence
- [`docs/quality/hoa-nang-9-10/scorecard.md`](docs/quality/hoa-nang-9-10/scorecard.md) — Bảng điểm `C01–C20` trước/sau nâng cấp kèm bằng chứng thực tế và ranh giới `BLOCKED_EXTERNAL` / `DEVICE_ONLY`
- [`docs/quality/hoa-nang-9-10/verification.md`](docs/quality/hoa-nang-9-10/verification.md) — Nhật ký lệnh kiểm chứng, SHA snapshot, môi trường, mã thoát và kết quả
- [`docs/quality/hoa-nang-9-10/blockers.md`](docs/quality/hoa-nang-9-10/blockers.md) — Danh mục phụ thuộc hạ tầng ngoài repo và bước mở chặn tối thiểu
- [`docs/quality/hoa-nang-9-10/handoff.md`](docs/quality/hoa-nang-9-10/handoff.md) — Báo cáo bàn giao kỹ thuật tổng hợp

### Hồ sơ Kiểm định & Nâng cấp Chuyên sâu V2 (`docs/advanced_quality/` — Lưu trữ mốc `2026-12-04`)

- [`docs/advanced_quality/ISSUE_REGISTRY.md`](docs/advanced_quality/ISSUE_REGISTRY.md) — Sổ đăng ký toàn bộ 52 hạng mục kiểm định V2 (`CODE-01`, `STATE`, `DATA`, `NET`, `APP`, `UX`, `PERF`, `QA`)
- [`docs/advanced_quality/FEATURE_COVERAGE_MATRIX.md`](docs/advanced_quality/FEATURE_COVERAGE_MATRIX.md) — Ma trận kiểm kê thực tế 27 features, 68 pages, 79 BLoCs, 107 sheets & LCOV từng feature
- [`docs/advanced_quality/IMPLEMENTATION_REPORT.md`](docs/advanced_quality/IMPLEMENTATION_REPORT.md) — Chi tiết từng batch sửa lỗi, call graph before/after (`CODE-02`) & di trú baseline v2
- [`docs/advanced_quality/VERIFICATION_REPORT.md`](docs/advanced_quality/VERIFICATION_REPORT.md) — Bằng chứng thực thi `993/993` test (`979` non-golden + `14` golden `0.00%`), `51/51` `TZ=Asia/Ho_Chi_Minh`, LCOV `66,53%` & cài bản release lên máy thật
- [`docs/advanced_quality/BACKEND_DEPENDENCIES.md`](docs/advanced_quality/BACKEND_DEPENDENCIES.md) — Danh mục 8 phụ thuộc backend/web (không sửa backend, đã có fallback fail-closed phía mobile)

### Hồ sơ Sẵn sàng Phát hành (`docs/release_readiness/` — Cập nhật `2026-12-04`)

- [`docs/release_readiness/00_BASELINE.md`](docs/release_readiness/00_BASELINE.md) — Mốc baseline, cấu trúc mã nguồn & công cụ
- [`docs/release_readiness/01_ISSUE_REGISTRY.md`](docs/release_readiness/01_ISSUE_REGISTRY.md) — Sổ đăng ký đầy đủ 35 issue (`HN-001`–`HN-035`)
- [`docs/release_readiness/02_POLICY_MATRIX.md`](docs/release_readiness/02_POLICY_MATRIX.md) — Ma trận tuân thủ Apple App Store, Google Play & Pháp lý Việt Nam
- [`docs/release_readiness/03_DATA_INVENTORY.md`](docs/release_readiness/03_DATA_INVENTORY.md) — Kiểm kê dữ liệu phục vụ App Privacy / Data Safety / DPIA
- [`docs/release_readiness/04_ROLE_SCREEN_MATRIX.md`](docs/release_readiness/04_ROLE_SCREEN_MATRIX.md) — Ma trận 7 vai trò, 68 màn hình & 92 sheet
- [`docs/release_readiness/05_API_CONTRACT_MATRIX.md`](docs/release_readiness/05_API_CONTRACT_MATRIX.md) — Ma trận đối soát hợp đồng API với SaaS backend
- [`docs/release_readiness/06_SECURITY_REPORT.md`](docs/release_readiness/06_SECURITY_REPORT.md) — Báo cáo bảo mật OWASP MASVS v2 & Supply Chain
- [`docs/release_readiness/07_TEST_REPORT.md`](docs/release_readiness/07_TEST_REPORT.md) — Báo cáo kiểm thử (`884/884` PASS) & độ phủ LCOV thực đo
- [`docs/release_readiness/08_PERFORMANCE_REPORT.md`](docs/release_readiness/08_PERFORMANCE_REPORT.md) — Kích thước per-ABI, 16 KB ELF, tối ưu hóa & khoảng trống đo máy thật
- [`docs/release_readiness/09_STORE_SUBMISSION_PACK.md`](docs/release_readiness/09_STORE_SUBMISSION_PACK.md) — Bản nháp Store Listing VI/EN, Screenshot Checklist, Review Notes & Ledger
- [`docs/release_readiness/10_FINAL_SCORECARD.md`](docs/release_readiness/10_FINAL_SCORECARD.md) — Bảng điểm cuối, 7 Hard Gates & quyết định phát hành (`NO_GO` Production)
- [`docs/release_readiness/11_EXTERNAL_BLOCKERS.md`](docs/release_readiness/11_EXTERNAL_BLOCKERS.md) — Kế hoạch bàn giao chặn ngoài theo từng Owner
- [`docs/release_readiness/evidence/local_gates_log.md`](docs/release_readiness/evidence/local_gates_log.md) — Nhật ký lệnh, SHA-256 & mã thoát các cổng cục bộ

### Tài liệu Kiến trúc & Hệ thiết kế

- Quy chuẩn kỹ thuật: [`AGENTS.md`](AGENTS.md), [`design-system/HOA_NANG_UI_UX_MASTER_SPEC.md`](design-system/HOA_NANG_UI_UX_MASTER_SPEC.md), [`design-system/HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md`](design-system/HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md), [`design-system/tokens.json`](design-system/tokens.json)
- Tài liệu lịch sử (lưu trữ tham khảo, không thay thế `docs/release_readiness/`): [`docs/final_audit/`](docs/final_audit/), [`docs/production_hardening/`](docs/production_hardening/)
