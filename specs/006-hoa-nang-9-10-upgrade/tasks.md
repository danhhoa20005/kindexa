---
description: "Dependency-ordered Spec Kit task list for Kindexa 9-10/10 upgrade (006-hoa-nang-9-10-upgrade)"
---

# Tasks: Kindexa (Hoa Nắng Mobile) — Chương trình Nâng cấp & Nghiệm thu Toàn diện 9–10/10 (`006-hoa-nang-9-10-upgrade`)

**Input**: Design documents from `/specs/006-hoa-nang-9-10-upgrade/` (`spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/mobile_safety_and_platform_contracts.md`, `quickstart.md`)

**Prerequisites**: `plan.md` (required), `spec.md` (required for user stories `US1..US6`), `research.md`, `data-model.md`, `contracts/`

**Tests**: Mandatory failing-first behavioral regression tests are included for every bug fix and safety invariant (`Constitution Principle V`), alongside operational BLoC/sheet and 7-role E2E test suites (`FR-015`, `FR-016`).

**Organization & Traceability Convention**:
- Spec Kit task IDs use zero-padded `T001..T047` scoped to `006-hoa-nang-9-10-upgrade` (referenced externally as `006-hoa-nang-9-10-upgrade/T001..T047`), while preserving the evaluation report's 48 backlog IDs explicitly as `[Backlog T01]`..`[Backlog T48]`, findings `[HN9-001]`..`[HN9-020]`, and rubric criteria `[C01]`..`[C20]`.
- All file paths below are relative to `/Users/MAC/Developer/school-management-mobile/mobile` unless prefixed with `../.github/`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (disjoint files, no unmet task dependencies)
- **[Story]**: User story label (`[US1]`..`[US6]`) on User Story phases only

---

## Phase 1: Setup (Patched SDK Toolchain & Tracking Structure)

**Purpose**: Upgrade local & CI toolchain to patched `Flutter 3.47.9` (`Dart >= 3.13.7` for `GHSA-frr6-h895-5pxp`) and initialize the `docs/quality/hoa-nang-9-10/` tracking scaffold.

- [X] T001 Upgrade local Flutter checkout `/opt/homebrew/share/flutter` to stable tag `3.47.9`, update Dart SDK floor in `pubspec.yaml` (`sdk: ^3.13.7`), refresh `pubspec.lock`, and pin `flutter-version: '3.47.9'` across `../.github/workflows/mobile-quality-gates.yml`, `../.github/workflows/mobile-asset-pipeline-ci.yml`, and `../.github/workflows/mobile-release.yml` (`FR-001`, `[HN9-001]`, `[Backlog T01]`, `[C09]`, `[C19]`)
- [X] T002 [P] Initialize program tracking directory and baseline snapshot ledger in `docs/quality/hoa-nang-9-10/status.md` and `docs/quality/hoa-nang-9-10/blockers.md` recording `HEAD`, toolchain, and missing companion CSV/MD/JSON accounting (`FR-020`, `[HN9-020]`, `[Backlog T20]`, `[C20]`)

---

## Phase 2: Foundational (Shared Safety Parsers, Native Channels & Diagnostic Primitives)

**Purpose**: Shared core primitives in `lib/core/`, native `android/` + `ios/` bridges, and `lib/app/config/` required by downstream user stories.

**⚠️ CRITICAL**: Complete before User Story phases that consume these shared contracts.

- [X] T003 [P] Create fail-closed allergy, medical, and dietary student-ID parser `lib/core/network/allergy_safety_parser.dart` and update `lib/features/students/domain/entities/student.dart` enforcing `data-model.md` constraints for `AllergyItem.allergen`, `AllergyItem.severity`, and `DietaryStudentIdentifiable.studentId` (`FR-004`, `[HN9-004]`, `[Backlog T04]`, `[C03]`, `[C08]`)
- [X] T004 [P] Implement bounded RAM-only zero-PII fault ring buffer `lib/core/diagnostics/redacted_error_reporter.dart` enforcing `data-model.md` constraints for `SanitizedFaultRecord.code` and `SanitizedFaultRecord.routePattern`, and wire release-mode error capture in `lib/core/logging/redacted_logger.dart` and `lib/core/network/api_client.dart` (`FR-019`, `[HN9-019]`, `[Backlog T19]`, `[C09]`, `[C10]`, `[C20]`)
- [X] T005 [P] Implement `MethodChannel('vn.kindexa.app/external_links')` wrapper `lib/core/platform/external_link_launcher.dart` and native `https://`-only external browser handlers in `android/app/src/main/kotlin/vn/kindexa/app/MainActivity.kt` and `ios/Runner/AppDelegate.swift` (`FR-014`, `[HN9-014]`, `[Backlog T14]`, `[C10]`, `[C20]`)
- [X] T006 Harden `lib/app/config/app_config.dart` enforcing `data-model.md` constraints for `AppConfig.enableChat`, `AppConfig.privacyPolicyUrl`, `AppConfig.termsUrl`, `AppConfig.supportUrl`, and `AppConfig.accountDeletionUrl` (rejecting placeholder/reserved hosts and failing closed on missing Store release URLs including `accountDeletionUrl` when `requireAccountDeletionUrl` is enabled, aligned with `verify_version_provenance.py`) (`FR-013`, `FR-014`, `[HN9-013]`, `[HN9-014]`, `[Backlog T13]`, `[Backlog T14]`, `[C15]`, `[C19]`, `[C20]`)

**Checkpoint**: Patched `Flutter 3.47.9` toolchain and shared core primitives are ready.

---

## Phase 3: User Story 1 - Bảo mật Kết nối, Lưu trữ Phiên & Chuỗi Phân phối Đáng tin cậy (Priority: P1) 🎯 MVP

**Goal**: Lock patched SDK provenance against downgrades, verify fail-closed session storage, enable direct legal/support URL launching + lock-vs-deletion guidance, surface sanitized release diagnostics, and add iOS release verification in CI.

**Independent Test**: Run `python3 tools/verify_version_provenance.py --self-test`, `TZ=UTC flutter test test/core/storage/token_storage_test.dart test/app/config/app_config_test.dart test/core/diagnostics/ test/features/settings/ test/features/auth/ -r compact`.

### Tests for User Story 1

- [X] T007 [P] [US1] Add SDK floor downgrade-rejection self-tests (`Flutter < 3.47.8` / `Dart < 3.13.7`) and Store URL validation tests in `tools/verify_version_provenance.py` and `test/app/config/app_config_test.dart` (`FR-001`, `FR-014`, `[HN9-001]`, `[HN9-014]`, `[Backlog T01]`, `[Backlog T14]`, `[C09]`, `[C19]`)
- [X] T008 [P] [US1] Verify and expand fail-closed `TypeError`/`PlatformException` session-marker regression tests and auth/app-update boundary tests in `test/core/storage/token_storage_test.dart`, `test/features/auth/`, and `test/features/app_update/` (`FR-008`, `[HN9-008]`, `[Backlog T08]`, `[Backlog T21]`, `[Backlog T48]`, `[C09]`)
- [X] T009 [P] [US1] Write failing tests for direct external HTTPS link launching, clipboard fallback, Data Rights entry, and release-mode `RedactedErrorReporter` fault display in `test/core/platform/external_link_launcher_test.dart`, `test/core/diagnostics/redacted_error_reporter_test.dart`, and `test/features/settings/presentation/legal_links_and_diagnostics_test.dart` (`FR-014`, `FR-019`, `[HN9-014]`, `[HN9-019]`, `[Backlog T14]`, `[Backlog T19]`, `[Backlog T39]`, `[C10]`, `[C20]`)

### Implementation for User Story 1

- [X] T010 [US1] Enforce minimum patched SDK floor (`Flutter >= 3.47.8`, `Dart >= 3.13.7`) and iOS `15.0` deployment target provenance in `tools/verify_version_provenance.py` (runs sequentially after `T007` on `tools/verify_version_provenance.py`) (`FR-001`, `[HN9-001]`, `[Backlog T01]`, `[C09]`, `[C19]`)
- [X] T011 [US1] Add bilingual L10n keys separating temporary account lock vs personal data deletion vs statutory school-record retention and direct link-open actions in `lib/l10n/arb/fragments/settings_vi.arb` and `lib/l10n/arb/fragments/settings_en.arb`, then regenerate L10n (`FR-014`, `[HN9-014]`, `[Backlog T14]`, `[Backlog T39]`, `[C10]`, `[C13]`, `[C20]`)
- [X] T012 [US1] Wire direct `ExternalLinkLauncher` open buttons (with copy fallback), Data Rights navigation row, and latest `RedactedErrorReporter` fault summary across `lib/features/settings/presentation/pages/privacy_page.dart`, `lib/features/settings/presentation/pages/terms_page.dart`, `lib/features/settings/presentation/pages/account_page.dart`, `lib/features/auth/presentation/widgets/login_legal_footer.dart`, `lib/core/widgets/safe_diagnostics_sheet.dart`, and `lib/app/shell/session_scope.dart` (purging fault buffer on session end) (`FR-014`, `FR-019`, `[HN9-014]`, `[HN9-019]`, `[Backlog T14]`, `[Backlog T19]`, `[Backlog T21]`, `[Backlog T36]`, `[Backlog T39]`, `[C10]`, `[C20]`)
- [X] T013 [P] [US1] Add `verify-ios-release-archive` job (`macos-26`, `flutter build ios --release --no-codesign`, `Info.plist`/`PrivacyInfo.xcprivacy`/`IPHONEOS_DEPLOYMENT_TARGET=15.0` & Personal Team `8PH76Z79P7` Store guard) to `../.github/workflows/mobile-release.yml` (`FR-018`, `[HN9-018]`, `[Backlog T18]`, `[Backlog T48]`, `[C19]`)

**Checkpoint**: User Story 1 (`HN9-001`, `HN9-008`, `HN9-014`, `HN9-018`, `HN9-019`) verified and passing.

---

## Phase 4: User Story 2 - An toàn Bàn giao Trẻ, Hồ sơ Sức khỏe/Dị ứng & Toàn vẹn Giao dịch Ghi (Priority: P1)

**Goal**: Eliminate duplicate/unverified mutations after timeout or midnight rollover, enforce strict scope & student-ID checks on pickup rosters and health updates, and make every allergy/dietary parser fail-closed.

**Independent Test**: Run `TZ=UTC flutter test test/features/pickups/ test/features/classrooms/ test/features/students/ test/features/health/ test/features/nutrition/ test/features/teacher_home/ test/features/daily_care/ -r compact`.

### Tests for User Story 2

- [X] T014 [P] [US2] Write failing tests for pickup roster scope/date/duplicate-ID/scheduled-pickup linkage validation, `canMutate` unknown-write lock across confirm/direct/undo/failed-GET, and `23:59 -> 00:01 UTC+7` cross-midnight stale-roster lock in `test/features/pickups/data/pickup_roster_strict_contract_test.dart` and `test/features/pickups/presentation/teacher_pickup_safety_lock_test.dart` (`FR-002`, `FR-005`, `FR-006`, `[HN9-002]`, `[HN9-005]`, `[HN9-006]`, `[Backlog T02]`, `[Backlog T05]`, `[Backlog T06]`, `[Backlog T30]`, `[C03]`, `[C05]`, `[C07]`, `[C08]`, `[C13]`, `[C14]`)
- [X] T015 [P] [US2] Write failing tests for real `GET` reconciliation (`GetStudentDetail` on edit, `GetClassStudents` + `studentCode`/homonym candidate confirmation on create) and Back/edit/preview lock enforcement in `test/features/classrooms/presentation/teacher_student_form_reconcile_test.dart` (`FR-003`, `[HN9-003]`, `[Backlog T03]`, `[Backlog T25]`, `[C03]`, `[C07]`, `[C14]`)
- [X] T016 [P] [US2] Write failing tests for non-list, mixed `[valid, 999]`, wrong-type `allergen`/`disease`, missing `studentId`, and unknown `severity` across all 6 allergy/dietary mappers in `test/core/network/allergy_safety_parser_test.dart` (`FR-004`, `[HN9-004]`, `[Backlog T04]`, `[Backlog T22]`, `[Backlog T23]`, `[Backlog T25]`, `[Backlog T27]`, `[Backlog T28]`, `[Backlog T29]`, `[Backlog T45]`, `[C03]`, `[C08]`)
- [X] T017 [P] [US2] Write failing tests for post-mutation `studentId` mismatch, post-write `MalformedResponseFailure` unknown-mutation lock, sheet open/close lock preservation, and child-switch stale-response discard in `test/features/students/data/student_repository_mutation_identity_test.dart` and `test/features/classrooms/presentation/student_detail_mutation_guard_test.dart` (`FR-007`, `[HN9-007]`, `[Backlog T07]`, `[Backlog T24]`, `[Backlog T25]`, `[Backlog T28]`, `[Backlog T37]`, `[Backlog T38]`, `[C05]`, `[C07]`, `[C08]`)

### Implementation for User Story 2

- [X] T018 [P] [US2] Enforce strict pickup roster validation in `lib/features/pickups/data/mappers/pickup_mapper.dart` and `lib/features/pickups/data/repositories/pickup_repository_impl.dart` implementing `data-model.md` constraints for `PickupClassRoster.classroomId`, `PickupClassRoster.pickupDate`, `PickupClassRoster.items`, `PickupRosterItem.studentId`, `PickupRosterItem.scheduledPickup`, and `PickupRosterItem.confirmedPickup` (`FR-006`, `[HN9-006]`, `[Backlog T06]`, `[Backlog T30]`, `[Backlog T32]`, `[Backlog T47]`, `[C05]`, `[C08]`)
- [X] T019 [US2] Implement `canMutate` unknown-write and cross-midnight stale-roster locks in `lib/features/pickups/presentation/bloc/teacher_pickup_state.dart`, `lib/features/pickups/presentation/bloc/teacher_pickup_bloc.dart`, and `lib/features/pickups/presentation/pages/teacher_pickup_page.dart` enforcing `data-model.md` constraints for `TeacherPickupState.needsVerificationReload`, `TeacherPickupState.isStaleRosterDate`, and `TeacherPickupState.canMutate` (plus midnight lifecycle refresh notice in `lib/features/attendance/presentation/pages/teacher_attendance_page.dart`) (`FR-002`, `FR-005`, `[HN9-002]`, `[HN9-005]`, `[Backlog T02]`, `[Backlog T05]`, `[Backlog T26]`, `[Backlog T30]`, `[Backlog T41]`, `[C03]`, `[C07]`, `[C13]`, `[C14]`)
- [X] T020 [P] [US2] Apply `AllergySafetyParser` across `lib/features/classrooms/data/repositories/classroom_repository_impl.dart`, `lib/features/students/data/mappers/student_mapper.dart`, `lib/features/teacher_home/data/mappers/teacher_home_mapper.dart`, `lib/features/nutrition/data/mappers/nutrition_mapper.dart`, `lib/features/kitchen_ops/data/mappers/kitchen_daily_mapper.dart`, and `lib/features/principal_ops/data/mappers/principal_dashboard_mapper.dart` (covering `daily_care` allergy reads inherited via `ClassroomRepositoryImpl`/`StudentMapper`/`NutritionMapper`) (`FR-004`, `[HN9-004]`, `[Backlog T04]`, `[Backlog T22]`, `[Backlog T23]`, `[Backlog T25]`, `[Backlog T27]`, `[Backlog T28]`, `[Backlog T29]`, `[Backlog T45]`, `[C02]`, `[C03]`, `[C08]`)
- [X] T021 [P] [US2] Enforce post-mutation `detail.summary.id == targetStudentId` across all 5 student mutations in `lib/features/students/data/repositories/student_repository_impl.dart` and implement `hasUnknownMutation` lock + reconciliation guard in `lib/features/classrooms/presentation/bloc/student_detail_bloc.dart`, `lib/features/classrooms/presentation/pages/student_detail_page.dart`, `lib/features/classrooms/presentation/widgets/student_growth_sheet.dart`, and `lib/features/classrooms/presentation/widgets/student_vaccination_sheet.dart` enforcing `data-model.md` constraints for `StudentDetailState.studentId` and `StudentDetailState.hasUnknownMutation` (`FR-007`, `[HN9-007]`, `[Backlog T07]`, `[Backlog T24]`, `[Backlog T25]`, `[Backlog T28]`, `[Backlog T37]`, `[Backlog T38]`, `[C05]`, `[C07]`, `[C08]`)
- [X] T022 [US2] Implement real server `GET` reconciliation (`TeacherStudentFormReconcileRequested` via `GetStudentDetail` and `GetClassStudents`), candidate confirmation UI, and Back/edit/preview unknown-write locks in `lib/features/classrooms/classrooms_module.dart`, `lib/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart`, `lib/features/classrooms/presentation/widgets/teacher_student_form_sheet.dart`, and `lib/l10n/arb/fragments/classrooms_{vi,en}.arb` enforcing `data-model.md` constraints for `TeacherStudentFormState.hasUnknownWrite`, `TeacherStudentFormState.isReconciling`, and `TeacherStudentFormState.reconcileCandidates` (`FR-003`, `[HN9-003]`, `[Backlog T03]`, `[Backlog T25]`, `[C03]`, `[C07]`, `[C14]`)

**Checkpoint**: User Story 2 (`HN9-002`..`HN9-007`) child-safety and mutation invariants verified and passing.

---

## Phase 5: User Story 3 - Cô lập Đa trường, Phân quyền Chức danh & Thích ứng Phân hệ Động (Priority: P1)

**Goal**: Filter Principal vs Vice-Principal approval segments and sub-requests strictly by enabled `TenantModules`, keep segment tabs accessible outside error bodies, and handle mid-session module revocation + zero-module states cleanly.

**Independent Test**: Run `TZ=UTC flutter test test/features/principal_ops/ test/app/navigation/ -r compact`.

### Tests for User Story 3

- [X] T023 [P] [US3] Write failing BLoC and widget tests for nutrition-only tenant startup (zero finance/procurement calls), error-state segment-tab accessibility, mid-session module revocation with cancellation, and Principal vs Vice-Principal zero-module state in `test/features/principal_ops/presentation/principal_approvals_module_gating_test.dart` (`FR-010`, `[HN9-010]`, `[Backlog T10]`, `[Backlog T43]`, `[C01]`, `[C04]`, `[C05]`, `[C11]`)

### Implementation for User Story 3

- [X] T024 [US3] Implement role×module segment filtering, per-endpoint module gating, and `ApprovalsModulesChanged` cancellation/reselection (keeping `PrincipalApprovalsBloc` `on<...>()` handler count `<= 18` per `quality_baseline.json` ratchet by consolidating shared lifecycle/payroll handler registration) in `lib/features/principal_ops/presentation/bloc/principal_approvals_event_state.dart`, `lib/features/principal_ops/presentation/bloc/principal_approvals_state.dart`, and `lib/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart` enforcing `data-model.md` constraints for `PrincipalApprovalsState.enabledModules`, `PrincipalApprovalsState.moduleGateConfigured`, `PrincipalApprovalsState.allowedPrincipalSegments`, `PrincipalApprovalsState.allowedVpSegments`, and `PrincipalApprovalsState.hasNoEnabledSegments` (`FR-010`, `[HN9-010]`, `[Backlog T10]`, `[Backlog T43]`, `[C04]`, `[C05]`)
- [X] T025 [US3] Lift heading, stat strip, and `HnSegmentedTabs` outside `AsyncContent` error bodies, listen to `AuthBloc` module changes, render `ModuleUnavailableView` when zero segments are enabled, and align Principal vs Vice-Principal module visibility in `lib/features/principal_ops/presentation/pages/principal_approvals_page.dart` and `lib/app/navigation/role_nav_registry.dart` (`FR-010`, `[HN9-010]`, `[Backlog T10]`, `[Backlog T43]`, `[C01]`, `[C04]`, `[C05]`, `[C11]`)

**Checkpoint**: User Story 3 (`HN9-010`) dynamic tenant-module & VP/Principal capability boundaries verified and passing.

---

## Phase 6: User Story 4 - Trợ năng Trình đọc Màn hình, Phóng chữ 200% Thật & Chuẩn hóa Hiển thị (Priority: P1)

**Goal**: Restore `SemanticsAction.tap` across all `excludeSemantics: true` interactive widgets, eliminate OS text-scale paint-shrinking in `AppTextScale` / `AppReadableText`, and standardize routine typography `>= 12sp` with zero overflow at `320dp + 200%` VI/EN Light/Dark.

**Independent Test**: Run `TZ=UTC flutter test test/core/widgets/lucian_suite_test.dart test/core/widgets/app_readable_text_and_scale_test.dart test/core/widgets/app_readable_text_scaling_test.dart test/features/attendance/ test/app/ -r compact`.

### Tests for User Story 4

- [X] T026 [P] [US4] Write failing `SemanticsAction.tap` (`performAction` 1x enabled, 0x disabled/sending, no double-fire) tests for `LucianNotchedNavBar`, `LucianSendButton`, `StatTile`, `AttendanceCalendar`, and `TeacherAttendanceRowCard` in `test/core/widgets/lucian_suite_test.dart` and `test/features/attendance/presentation/attendance_semantics_tap_test.dart` (`FR-009`, `[HN9-009]`, `[Backlog T09]`, `[Backlog T26]`, `[Backlog T34]`, `[Backlog T35]`, `[C12]`)
- [X] T027 [P] [US4] Write failing post-transform effective glyph-size tests (`100%`, `150%`, `200%`, non-linear `TextScaler` on `320dp` VI/EN Light/Dark) and `>= 12sp` routine typography audit tests in `test/core/widgets/app_readable_text_scaling_test.dart` (`FR-011`, `[HN9-011]`, `[Backlog T11]`, `[Backlog T22]`, `[Backlog T23]`, `[Backlog T39]`, `[C11]`, `[C12]`, `[C13]`)

### Implementation for User Story 4

- [X] T028 [P] [US4] Expose conditional `onTap` on outer `Semantics(..., excludeSemantics: true)` nodes in `lib/core/widgets/lucian_notched_nav_bar.dart`, `lib/core/widgets/lucian_send_button.dart`, `lib/core/widgets/status_presentation.dart`, `lib/features/attendance/presentation/widgets/attendance_calendar.dart`, and `lib/features/attendance/presentation/widgets/teacher_attendance_row_card.dart` (`FR-009`, `[HN9-009]`, `[Backlog T09]`, `[Backlog T26]`, `[Backlog T34]`, `[Backlog T35]`, `[C12]`)
- [X] T029 [US4] Remove `1 / textScaler` division in `lib/core/theme/app_text_scale.dart` and `lib/core/widgets/app_readable_text.dart`, raise `< 0.88` `minSingleLineScale` call sites to wrap/reflow cleanly at `320dp + 200%`, and standardize `< 12sp` routine labels/eyebrows/nav labels to `>= 12sp` in `lib/core/widgets/hn_management_layout.dart`, `lib/core/widgets/hn_status_cards.dart`, `lib/core/widgets/hn_quick_tile_grid.dart`, `lib/core/widgets/lucian_rolling_banner.dart`, `lib/core/widgets/lucian_notched_nav_bar.dart`, `lib/features/auth/presentation/widgets/brand_mark.dart`, and `lib/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart` (`FR-011`, `[HN9-011]`, `[Backlog T11]`, `[Backlog T22]`, `[Backlog T23]`, `[Backlog T39]`, `[C11]`, `[C12]`, `[C13]`)
- [X] T030 [US4] Verify and refresh Golden UI baselines if typography standardization (`>= 12sp` nav/eyebrow tokens) alters rendered pixels in `test/app/goldens/` (`FR-011`, `[HN9-011]`, `[Backlog T11]`, `[C11]`, `[C16]`)

**Checkpoint**: User Story 4 (`HN9-009`, `HN9-011`) screen-reader actions and `200%` OS text scaling verified and passing.

---

## Phase 7: User Story 5 - Minh bạch Trạng thái Nhắn tin, Thông báo Đẩy & Kênh An toàn Người dùng (Priority: P2)

**Goal**: Provide a contract-verified REST `HttpPushDeviceBindingGateway` (honestly surfacing `unavailable` when backend endpoints return `404`/`501` or `AppConfig.fcmEnabled == false`), add incoming chat-message safety/report actions with direct support URL opening, and enforce `AppConfig.enableChat` across tabs, shortcuts, and routes.

**Independent Test**: Run `TZ=UTC flutter test test/features/notifications/ test/features/chat/ test/app/router/ -r compact`.

### Tests for User Story 5

- [X] T031 [P] [US5] Write contract tests for `HttpPushDeviceBindingGateway` (`PUT /push/devices/current`, `DELETE /push/devices/:id`, `404`/`501` unavailable mapping, tenant/session isolation) in `test/features/notifications/data/http_push_device_binding_gateway_test.dart` (`FR-012`, `[HN9-012]`, `[Backlog T12]`, `[Backlog T34]`, `[C15]`)
- [X] T032 [P] [US5] Write widget and router tests for `AppConfig.enableChat == false` (hiding Messages tab/shortcuts and blocking `/parent/chat*` & `/teacher/chat*`) and incoming-message report/safety escalation in `test/features/chat/presentation/chat_safety_and_feature_gate_test.dart` (`FR-013`, `[HN9-013]`, `[Backlog T13]`, `[Backlog T33]`, `[Backlog T35]`, `[C15]`)

### Implementation for User Story 5

- [X] T033 [P] [US5] Implement `HttpPushDeviceBindingGateway` in `lib/features/notifications/data/datasources/http_push_device_binding_gateway.dart` (preserving `MTEST-07` live-route parity on `lib/core/network/api_endpoints.dart`) and wire conditional registration in `lib/features/notifications/notifications_module.dart` (`FR-012`, `[HN9-012]`, `[Backlog T12]`, `[Backlog T34]`, `[C15]`)
- [X] T034 [US5] Enforce `AppConfig.enableChat` across `lib/app/navigation/role_nav_registry.dart`, `lib/app/router/route_guard.dart`, `lib/app/shell/parent_shell.dart`, `lib/app/shell/teacher_shell.dart`, and `lib/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart`, and add incoming-message report/safety action + direct `ExternalLinkLauncher` + redacted report-template copy in `lib/features/chat/presentation/widgets/chat_message_actions.dart`, `lib/features/chat/presentation/widgets/chat_safety_dialog.dart`, `lib/features/chat/presentation/pages/chat_thread_page.dart`, and `lib/l10n/arb/fragments/chat_{vi,en}.arb` (`FR-013`, `[HN9-013]`, `[Backlog T13]`, `[Backlog T35]`, `[C15]`, `[C20]`)

**Checkpoint**: User Story 5 (`HN9-012`, `HN9-013`) push contract gateway and chat safety/kill-switch verified and passing.

---

## Phase 8: User Story 6 - Cổng Độ phủ Kiểm thử, Hành trình Đa vai trò, Giảm nợ Cấu trúc & Hồ sơ Nghiệm thu Đồng nhất (Priority: P2)

**Goal**: Build and wire the 4-tier + 28-feature LCOV coverage ratchet gate, raise behavioral coverage across operational features (`T21..T48`), expand 7-role + subtype + negative E2E tests, add `60Hz`/`120Hz` + asset-budget & doc-inventory verifiers, tighten `quality_baseline.json` downward, and publish `docs/quality/hoa-nang-9-10/`.

**Independent Test**: Run `TZ=UTC bash tools/run_quality_gates.sh --full`, `python3 tools/verify_coverage_ratchet.py --self-test`, and `python3 tools/verify_doc_inventory.py --self-test`.

### Tests & Verification Gates for User Story 6

- [X] T035 [P] [US6] Build 4-tier + 28-feature LCOV coverage ratchet gate `tools/verify_coverage_ratchet.py` (with `--self-test` verifying failure when any tier or feature drops below floor) and `tools/coverage_baseline.json`, and wire into `tools/run_quality_gates.sh` and `../.github/workflows/mobile-quality-gates.yml` (`FR-015`, `[HN9-015]`, `[Backlog T15]`, `[C16]`)
- [X] T036 [P] [US6] Add behavioral BLoC and sheet/page tests for `hr_ops` (`HrStaffingBloc`, `HrDirectoryBloc`, `HrPayrollCommsBloc`, `HrAttendanceBloc`, `HrQuickActionBloc`, subpages & action sheets) in `test/features/hr_ops/presentation/hr_ops_behavioral_coverage_test.dart` (`FR-015`, `[HN9-015]`, `[Backlog T15]`, `[Backlog T46]`, `[C04]`, `[C16]`)
- [X] T037 [P] [US6] Add behavioral BLoC, repository failure-branch, and sheet tests for `kitchen_ops` (`ChefMenusBloc`, `ChefSafetyInventoryBloc`, safety/inventory/procurement/sample sheets) in `test/features/kitchen_ops/presentation/kitchen_ops_behavioral_coverage_test.dart` (`FR-015`, `[HN9-015]`, `[Backlog T15]`, `[Backlog T45]`, `[C04]`, `[C16]`)
- [X] T038 [P] [US6] Add behavioral BLoC and sheet/dialog tests for `principal_ops` (`PrincipalOperationsBloc`, `PrincipalDecisionHistoryBloc`, approval/ops/period/report widgets) in `test/features/principal_ops/presentation/principal_ops_behavioral_coverage_test.dart` (`FR-015`, `[HN9-015]`, `[Backlog T15]`, `[Backlog T43]`, `[C04]`, `[C16]`)
- [X] T039 [P] [US6] Add behavioral BLoC and sheet tests for `accounting_ops` (`AccountantExpensesBloc`, `AccountantTuitionBloc`, payroll/tuition/reconciliation sheets), `guard_ops`, `personal_profile`, `staff_payroll`, `staff_timekeeping`, `staff_tasks`, `leave_requests`, `tuition`, `announcements`, and `feedback` in `test/features/accounting_ops/presentation/accounting_ops_behavioral_coverage_test.dart` and `test/qa/all_28_features_acceptance_suite_test.dart` (`FR-015`, `[HN9-015]`, `[Backlog T15]`, `[Backlog T31]`, `[Backlog T32]`, `[Backlog T33]`, `[Backlog T36]`, `[Backlog T37]`, `[Backlog T40]`, `[Backlog T41]`, `[Backlog T42]`, `[Backlog T44]`, `[Backlog T47]`, `[C01]`, `[C02]`, `[C04]`, `[C16]`)
- [X] T040 [P] [US6] Expand multi-role E2E journey harness covering all 7 mobile roles (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard`), subtypes (`vice-principal`, support staff), `admin` block, and `401`/`403`/`503`/offline resilience in `integration_test/app_test.dart` and `test/qa/seven_roles_e2e_journey_test.dart`, plus add `60Hz`/`120Hz` + `firstFrameRasterized` budget reporting in `integration_test/phase2_e2e_capture_test.dart` (`FR-016`, `FR-017`, `[HN9-016]`, `[HN9-017]`, `[Backlog T16]`, `[Backlog T17]`, `[C01]`, `[C17]`, `[C18]`)

### Implementation & Debt/Documentation Convergence for User Story 6

- [X] T041 [US6] Refactor all remaining live `positional-params` debt helpers (`_dishBody`, `_reportCard`, `_drawText`, `_buildRosterBody`, `_drawSparkle`, `_buildScroll`, `_buildSegment`, `_act`) into cohesive named-parameter / value-record signatures and purge the 4 already-removed symbols (`_buildRowCard` in `lib/features/attendance/presentation/pages/teacher_attendance_page.dart`, `_isToday` in `lib/features/nutrition/presentation/widgets/menu_content_view.dart`, `_buildHeroCard` & `_buildStatStrip` in `lib/features/principal_ops/presentation/pages/principal_home_page.dart`) across `lib/features/kitchen_ops/data/repositories/kitchen_daily_menu_ops_mixin.dart`, `lib/features/daily_care/presentation/pages/parent_care_book_page.dart`, `lib/features/health/presentation/widgets/growth_chart_card.dart`, `lib/features/pickups/presentation/pages/teacher_pickup_page.dart`, `lib/core/widgets/lucian_day_night_toggle.dart`, `lib/features/daily_care/presentation/pages/teacher_care_page.dart`, `lib/features/principal_ops/presentation/pages/principal_operations_page.dart`, and `lib/features/settings/presentation/pages/account_page.dart`, then tighten `tools/quality_baseline.json` downward (`29 -> <= 17` entries, `0` `positional-params` debt remaining) (`FR-020`, `[HN9-020]`, `[Backlog T20]`, `[C06]`)
- [X] T042 [P] [US6] Create automated doc-facts & asset-size-budget verifier `tools/verify_doc_inventory.py` (with `--self-test`) and synchronize `README.md`, `../README.md`, `AGENTS.md`, `../AGENTS.md`, `docs/operations/MOBILE_PERFORMANCE_BASELINE.md`, and `docs/release_readiness/11_EXTERNAL_BLOCKERS.md` to exact live `HEAD` facts (`Flutter 3.47.9`, `IPHONEOS_DEPLOYMENT_TARGET=15.0`, exact ARB/BLoC/page/test/asset counts, Linux canonical goldens) (`FR-017`, `FR-020`, `[HN9-017]`, `[HN9-020]`, `[Backlog T17]`, `[Backlog T20]`, `[C18]`, `[C20]`)
- [X] T043 [US6] Wire `tools/verify_doc_inventory.py` into `tools/run_quality_gates.sh` and `../.github/workflows/mobile-quality-gates.yml` and tighten `tools/coverage_baseline.json` to the elevated post-test coverage floors (`FR-015`, `FR-020`, `[HN9-015]`, `[HN9-020]`, `[Backlog T15]`, `[Backlog T20]`, `[C16]`, `[C20]`)

**Checkpoint**: User Story 6 (`HN9-015`..`HN9-020`, `T21`..`T48`) coverage ratchet, 7-role journeys, debt reduction, and doc parity verified.

---

## Phase 9: Polish, Full Verification, Native Builds & Traceability Pack (`docs/quality/hoa-nang-9-10/`)

**Purpose**: Run full automated gates (`TZ=UTC bash tools/run_quality_gates.sh --full`), build Android (`16 KB` ELF) & iOS (`iOS 15.0` release `--no-codesign`) artifacts on `Flutter 3.47.9`, finalize the 6 traceability deliverables, and execute `/speckit-converge`.

- [X] T044 Remove temporary `Sync Impact Report` HTML scratch comment from `.specify/memory/constitution.md` prior to final handover per `speckit-constitution` governance rule (`FR-020`, `[C20]`)
- [X] T045 Execute `TZ=UTC bash tools/run_quality_gates.sh --full` (including LCOV coverage ratchet, golden tests, multi-timezone tests, secret scan, provenance, supply-chain, and doc inventory) and `tools/asset_pipeline` checks, verifying exit code `0` (`FR-001`..`FR-020`, `[Backlog T01]`..`[Backlog T48]`, `[C01]`..`[C20]`)
- [X] T046 Execute native Android ARM64 APK build + `python3 tools/check_16kb_elf.py` and iOS `--release --no-codesign` bundle build + `plutil -lint` on `Flutter 3.47.9`, recording artifact SHA-256 digests and cleaning temporary `build/` directories (`FR-001`, `FR-018`, `[HN9-001]`, `[HN9-018]`, `[Backlog T01]`, `[Backlog T18]`, `[C09]`, `[C19]`)
- [X] T047 Author complete traceability & acceptance pack in `docs/quality/hoa-nang-9-10/status.md`, `docs/quality/hoa-nang-9-10/traceability.csv`, `docs/quality/hoa-nang-9-10/scorecard.md`, `docs/quality/hoa-nang-9-10/verification.md`, `docs/quality/hoa-nang-9-10/blockers.md`, and `docs/quality/hoa-nang-9-10/handoff.md` mapping every `HN9-001..020`, `C01..C20`, and `T01..T48` to live SHA evidence (`FR-020`, `[HN9-020]`, `[Backlog T20]`, `[C01]`..`[C20]`)

---

## Phase 10: Full-Stack Backend Closure (`Idempotency-Key`, Push FID Outbox & Chat UGC Moderation)

**Purpose**: Close in-monorepo backend contracts in `../backend/` for student-creation idempotency (`HN9-003`), FID push device binding + zero-PII transactional outbox (`HN9-012`, `BTEST-01..11`), and tenant-scoped chat UGC report/1:1 block/Principal moderation (`HN9-013`).

- [X] T048 [P] [US2] Write failing Jest + Supertest multi-tenant Replica-Set tests for `POST /api/v1/students` `Idempotency-Key` deduplication (post-commit replay `200/201`, mutated-payload `409 IDEMPOTENCY_PAYLOAD_MISMATCH`, cross-tenant/cross-actor isolation) in `../backend/tests/saas/hoaNang910FullStackContracts.test.js` (`FR-021`, `[HN9-003]`, `[Backlog T03]`, `[Backlog T25]`, `[C03]`, `[C07]`, `[C14]`)
- [X] T049 [P] [US5] Expand `../backend/tests/saas/hoaNang910FullStackContracts.test.js` with failing Jest + Supertest suites covering `BTEST-01..11`: `PUT /api/v1/push/devices/current` atomic FID rebind, `DELETE /api/v1/push/devices/:bindingId`, logout/password/lock auto-revocation, zero-PII `PushOutboxEvent` isolation, `POST /api/v1/chat/reports`, `GET/POST/DELETE /api/v1/chat/blocks*` (`403 CHAT_CONVERSATION_BLOCKED` while preserving child-safety alerts), and `GET/PATCH /api/v1/principal/chat-reports*` (`FR-022`, `FR-023`, `[HN9-012]`, `[HN9-013]`, `[Backlog T12]`, `[Backlog T13]`, `[Backlog T34]`, `[Backlog T35]`, `[Backlog T43]`, `[C04]`, `[C05]`, `[C15]`, `[C20]`)
- [X] T050 [US2] Implement tenant- and actor-scoped `Idempotency-Key` deduplication on `POST /api/v1/students` in `../backend/src/controllers/studentController.js` and `../backend/src/services/mutationIdempotencyService.js` (`FR-021`, `[HN9-003]`, `[Backlog T03]`, `[Backlog T25]`, `[C03]`, `[C07]`, `[C14]`)
- [X] T051 [US5] Implement `PushDeviceBinding` & `PushOutboxEvent` models, `pushOutboxService.js`, `pushDeviceController.js`, `schoolPushRoutes.js`, `pushCapability` in `../backend/src/saas/controllers/schoolAuthController.js`, and automatic session/password/account revocation hooks across `../backend/src/` (`FR-022`, `[HN9-012]`, `[Backlog T12]`, `[Backlog T34]`, `[C15]`)
- [X] T052 [US5] Implement `ChatReport` & `ChatBlock` models, `chatModerationController.js`, 1:1 block enforcement in `../backend/src/controllers/chatController.js` (suppressing `chat.*` outbox events while preserving attendance/pickup/care/health notifications and alerting Principal), and Principal moderation endpoints in `../backend/src/saas/routes/schoolChatRoutes.js` & `../backend/src/saas/routes/schoolPrincipalModerationRoutes.js` (`FR-023`, `[HN9-013]`, `[Backlog T13]`, `[Backlog T35]`, `[Backlog T43]`, `[C04]`, `[C05]`, `[C15]`, `[C20]`)

---

## Phase 11: Mobile End-to-End Wiring & Zero Structural Debt (`quality_baseline.json: 10 -> 0`)

**Purpose**: Connect `mobile/` to the newly live student-create `Idempotency-Key`, Push Device Binding, and Chat UGC Report/Block endpoints, and eliminate all 10 remaining `quality_baseline.json` structural debt entries down to `0`.

- [X] T053 [US2] Pin per-draft `Idempotency-Key` on `StudentRepositoryImpl.createStudent` & `TeacherStudentFormBloc` and add contract tests in `lib/features/students/`, `lib/features/classrooms/`, and `test/features/classrooms/presentation/teacher_student_form_reconcile_test.dart` (`FR-021`, `[HN9-003]`, `[Backlog T03]`, `[Backlog T25]`, `[C03]`, `[C07]`, `[C14]`)
- [X] T054 [US5] Wire live `/push/devices/current` & `/push/devices/:id` routes in `lib/core/network/api_endpoints.dart` (updating `MTEST-07` route-parity check against `../backend/src/saas/`) and add real REST `reportMessage` + `blockUser` / `unblockUser` actions across `lib/features/chat/` (`ChatRepository`, `ChatThreadBloc`, `ChatMessageActions`, `ChatSafetyDialog`, `chat_{vi,en}.arb`) with unit/widget tests in `test/features/chat/presentation/chat_safety_and_feature_gate_test.dart` (`FR-022`, `FR-023`, `[HN9-012]`, `[HN9-013]`, `[Backlog T12]`, `[Backlog T13]`, `[Backlog T34]`, `[Backlog T35]`, `[C15]`, `[C20]`)
- [X] T055 [P] [US6] Consolidate cohesive sealed event families in the 7 remaining `bloc-handler-count > 12` BLoCs (`lib/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart`, `lib/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart`, `lib/features/hr_ops/presentation/bloc/hr_directory_bloc.dart`, `lib/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart`, `lib/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart`, `lib/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart`, `lib/features/principal_ops/presentation/bloc/principal_operations_bloc.dart`) to `<= 12` `on<...>()` handlers each without wrapper indirection (`FR-024`, `[HN9-020]`, `[Backlog T20]`, `[C06]`)
- [X] T056 [US6] Split the 3 remaining `god-class-methods > 18` data classes (`lib/features/accounting_ops/data/repositories/accounting_ops_repository_impl.dart`, `lib/features/guard_ops/data/repositories/guard_logs_safety_ops_mixin.dart`, `lib/features/kitchen_ops/data/repositories/kitchen_daily_menu_ops_mixin.dart`) into cohesive domain-aligned mixins (`<= 18` methods each) and ratchet `tools/quality_baseline.json` + `tools/verify_doc_inventory.py` down to **`0` debt entries** (`FR-024`, `[HN9-020]`, `[Backlog T20]`, `[C06]`)

---

## Phase 12: All-28-Features `>= 80%` LCOV Coverage, Seeded Fuzz, Fault-Injection & Guard-Sabotage Gates

**Purpose**: Raise every single one of the 28 features to `>= 80.0%` LCOV line coverage (`handwritten >= 82.0%`, `domain_data_bloc >= 84.0%`, `critical_paths >= 90.0%`), add seeded fuzz + multi-event fault-injection suites, and build `tools/verify_guard_mutations.py`.

- [X] T057 [P] [US6] Add deep behavioral BLoC, repository, and sheet/page tests for `accounting_ops`, `principal_ops`, and `guard_ops` lifting each above `>= 80.0%` LCOV line coverage in `test/features/accounting_ops/`, `test/features/principal_ops/`, and `test/features/guard_ops/` (`FR-024`, `[HN9-015]`, `[Backlog T15]`, `[Backlog T43]`, `[Backlog T44]`, `[Backlog T47]`, `[C04]`, `[C16]`)
- [X] T058 [P] [US6] Add behavioral negative/edge tests for `staff_timekeeping`, `daily_care`, `personal_profile`, `chat`, `staff_payroll`, `hr_ops`, `kitchen_ops`, `staff_tasks`, `pickups`, and `students` lifting all remaining features above `>= 80.0%` LCOV and `critical_paths >= 90.0%`, then lock `tools/coverage_baseline.json` at `>= 80.0%` for all `28/28` features (`FR-024`, `[HN9-015]`, `[Backlog T15]`, `[Backlog T24]`, `[Backlog T27]`, `[Backlog T30]`, `[Backlog T35]`, `[Backlog T37]`, `[Backlog T40]`, `[Backlog T41]`, `[Backlog T42]`, `[Backlog T45]`, `[Backlog T46]`, `[C02]`, `[C03]`, `[C04]`, `[C16]`)
- [X] T059 [P] [US6] Create deterministic seeded contract fuzzing (`>= 500` malformed/mixed/n-1 payloads across all sensitive parsers) and multi-event BLoC fault-injection/rapid-close/revocation stress suite in `test/qa/seeded_contract_fuzz_and_fault_injection_test.dart`, plus guard-sabotage verifier `tools/verify_guard_mutations.py` (wired into `tools/run_quality_gates.sh`) (`FR-024`, `[HN9-004]`, `[HN9-006]`, `[HN9-015]`, `[C07]`, `[C08]`, `[C16]`)

---

## Phase 13: Live 2-Tenant Backend Runtime Verification on `16 KB` Android ARM64 (`PAGE_SIZE=16384`) & iOS 26.5 Simulator

**Purpose**: Execute real full-stack runtime journeys connecting compiled `Flutter 3.47.9` binaries on `Pixel_9` (`page_size_16kb` Android ARM64 emulator) and `iPhone 17 Pro` (`iOS 26.5` Simulator) to a live 2-tenant Express + MongoDB Replica Set server, plus inspect merged `AndroidManifest.xml` and ZIP/ELF `16 KB` alignment.

- [X] T060 [US6] Create deterministic synthetic 2-tenant QA bootstrap script `../backend/src/scripts/seedTwoTenantQaAcceptance.js` (`KINDEXA-QA-A` & `KINDEXA-QA-B`, all 7 mobile roles + `vice_principal` + `nurse` + `admin`, `0` real PII) and run live full-stack 7-role + BOLA + idempotency + push/chat integration verification against `http://127.0.0.1:<port>/api/v1` (`FR-025`, `[HN9-016]`, `[Backlog T16]`, `[C01]`, `[C05]`, `[C15]`, `[C17]`)
- [X] T061 [US6] Boot `Pixel_9` (`google_apis_playstore_ps16k`, verifying `adb shell getconf PAGE_SIZE == 16384`) and `iPhone 17 Pro` (`iOS 26.5` Simulator), execute `integration_test/app_test.dart` against the live 2-tenant Express + MongoDB server on both runtimes, inspect merged `AndroidManifest.xml` & `16 KB` ZIP/ELF alignment, and shut down emulators/simulators cleanly (`FR-025`, `[HN9-016]`, `[HN9-018]`, `[P02]`, `[P03]`, `[P04]`, `[Backlog T16]`, `[Backlog T18]`, `[C17]`, `[C18]`, `[C19]`)

---

## Phase 14: Final Full-Stack Gates, Independent Adversarial Review, `/speckit-converge` & Updated Acceptance Pack

**Purpose**: Run full Backend Jest suite + Mobile `run_quality_gates.sh --full`, perform an independent adversarial audit of code/security/rubric scores, synchronize `docs/quality/hoa-nang-9-10/`, and verify `/speckit-converge` reports `Converged`.

- [X] T062 Execute active Multi-Tenant SaaS & `006-hoa-nang-9-10-upgrade` Backend Jest acceptance suites + 2-tenant verification (`cd ../backend && npx jest tests/saas/hoaNang910FullStackContracts.test.js tests/saas/qaReportFixes.test.js tests/chatScope.test.js tests/saas/phase1b5_integration_acceptance.test.js tests/saas/phase1c5_integration_acceptance.test.js tests/saas/phase1d5_integration.test.js tests/saas/phase1e5_integration.test.js --runInBand && node src/scripts/seedTwoTenantQaAcceptance.js --verify --port=0`, plus full `npm test` regression audit confirming `31/31` active SaaS suites pass with `0` regressions) and full Mobile quality gates (`TZ=UTC bash tools/run_quality_gates.sh --full` including `0`-debt `quality_baseline.json`, `28/28 >= 80%` LCOV ratchet, `verify_guard_mutations.py`, and `verify_doc_inventory.py`), verifying `exit 0` (`FR-001`..`FR-025`, `SC-001`..`SC-008`, `[C01]`..`[C20]`)
- [X] T063 Run independent reviewer audit across all modified `backend/` and `mobile/` code (remediating adversarial findings `DEFECT-01..03` via failing-first tests) and update `docs/quality/hoa-nang-9-10/{status.md,traceability.csv,scorecard.md,verification.md,blockers.md,handoff.md}` + execute final `/speckit-converge` (`FR-020`..`FR-025`, `[C01]`..`[C20]`)

---

## Dependencies & Execution Order

### Phase Dependencies
- **Phase 1 (`T001`–`T002`)**: Immediate start; `T001` upgrades SDK to `Flutter 3.47.9`.
- **Phase 2 (`T003`–`T006`)**: Depends on Phase 1 (`T001`); `T003`, `T004`, `T005` run in parallel `[P]`, followed by `T006`.
- **Phase 3 (`US1`: `T007`–`T013`)**: Depends on Phase 2 (`T004`, `T005`, `T006`).
- **Phase 4 (`US2`: `T014`–`T022`)**: Depends on Phase 2 (`T003`); can run concurrently with Phases 3, 5, 6 on disjoint files.
- **Phase 5 (`US3`: `T023`–`T025`)**: Depends on Phase 2; note `T025` and `T034` both touch `role_nav_registry.dart` so `T025` runs before `T034`.
- **Phase 6 (`US4`: `T026`–`T030`)**: Depends on Phase 2.
- **Phase 7 (`US5`: `T031`–`T034`)**: Depends on Phase 2 (`T005`, `T006`) and `T025`.
- **Phase 8 (`US6`: `T035`–`T043`)**: Depends on Phases 3–7 so coverage baseline & doc inventory lock in all new code and tests.
- **Phase 9 (`T044`–`T047`)**: Final verification, native builds, traceability pack, and `/speckit-converge`.

### Parallel Execution Examples

```bash
# Phase 2 parallel foundational primitives:
T003 (lib/core/network/allergy_safety_parser.dart) || T004 (lib/core/diagnostics/redacted_error_reporter.dart) || T005 (lib/core/platform/external_link_launcher.dart + native bridges)

# Phase 4 (US2) parallel failing-first test creation:
T014 (pickup strict/lock tests) || T015 (student form reconcile tests) || T016 (allergy parser tests) || T017 (student mutation identity tests)

# Phase 8 (US6) parallel operational behavioral test suites:
T036 (hr_ops) || T037 (kitchen_ops) || T038 (principal_ops) || T039 (accounting_ops & remaining features)
```

## Implementation Strategy

1. **Risk-First Delivery (`W1 → W2 → W3 → W4 → W5 → W6`)**: Upgrade `Flutter 3.47.9` (`GHSA-frr6-h895-5pxp`) and shared safety primitives first, close all child-safety/unknown-write/RBAC `P1` defects (`US1`–`US3`), close accessibility/scaling `P1` defects (`US4`), complete push/chat/URL/diagnostic integrations (`US5`), then lock coverage ratchet, 7-role E2E, debt reduction, and `docs/quality/hoa-nang-9-10/` (`US6` + Polish).
2. **Falsifiable TDD**: Write and run the failing regression test (`T007`–`T009`, `T014`–`T017`, `T023`, `T026`–`T027`, `T031`–`T032`) before applying each corresponding behavioral fix, then re-run to confirm green.


## Phase 15: Convergence

Developer audit base `9c9cc7f0deb7463d459aaf276952f933e1131767`; existing checkboxes are preserved as history, not substituted for current verification.

- [X] T064 CRITICAL: Preserve guard unknown-write lock across failed/unrelated GET, OTP/arrival success and undo; add regression tests in guard_ops per Constitution III; FR-002; SC-002 (contradicts)
- [X] T065 CRITICAL: Freeze finance payment intent and idempotency key, block all mutations while unknown, reconcile the exact invoice and preserve lock on failure per Constitution III; FR-002; SC-002 (contradicts)
- [X] T066 CRITICAL: Validate guard roster class/date, required list, unique student IDs and linked pickup identity in mapper and BLoC per Constitution I; FR-006; SC-002 (contradicts)
- [X] T067 CRITICAL: Make guard rosters stale at school midnight and block date-scoped mutation until a current-day reload per Constitution III; FR-006; SC-002 (contradicts)
- [X] T068 CRITICAL: Invalidate linked-child authorization, selection, badges/cache and stale responses on same-identity rights changes per Constitution I/III; FR-020; SC-002 (partial)
- [X] T069 CRITICAL: Replace false mutation kills with positive-control, single-mutation and specific-rule classification; reject tool/setup errors per Constitution V; FR-024; SC-008 (contradicts)
- [X] T070 CRITICAL: Preserve full OS text scaling in adaptive text and actual 3/4/5-tab navigation; test paint bounds at 320dp/200% per Constitution IV; FR-011; SC-004 (contradicts)
- [X] T071 Provide >=48dp selectable attendance days on narrow/large-text layouts including missing and future dates per Constitution IV; FR-009; SC-004 (partial)
- [X] T072 Require explicit valid chat report acknowledgment in repository and BLoC; test false/missing/malformed/timeout per Constitution III/V; FR-013/023 (partial)
- [X] T073 Preserve updater accepted-operation ownership under duplicate install, cancel/retry and session changes per Constitution III; FR-020 (partial)
- [X] T074 Track push backend revocation pending/confirmed/unavailable without blind DELETE replay or cross-account credentials per Constitution I/III; FR-012/022 (partial)
- [X] T075 Align Light-only active docs and 100% OS text-scale contract; record governance amendment and standalone/backend scope per FR-011/020; SC-004/006 (contradicts)
- [X] T076 Normalize CI prepare steps and test seed/timezone; always retain available LCOV and metadata even when coverage gates fail per Constitution V; FR-015/024; SC-006 (partial)
- [X] T077 Add meaningful business/critical-path coverage, keep all existing floors and transparently include safety/money domains in risk reports per FR-015/024; SC-006 (partial)
- [X] T078 Render and visually review canonical Linux golden updates after intentional UI changes; retain zero pixel tolerance per Constitution V; SC-004/006 (partial)
- [X] T079 Verify mobile HTTP method/path/payload/response/error contracts against the existing documented APIs; remove optional backend source-token assertions from mobile tests per FR-020 and user mobile-only scope (partial)
- [X] T080 Preserve previously repaired teacher/student/principal/allergy invariants under the full regression suite per FR-002/003/004/006/010; SC-002/003 (partial)
- [X] T081 Verify mobile student-create idempotency intent and bounded reconciliation behavior through existing APIs; expose ambiguity honestly without adding endpoints per FR-003 and user mobile-only scope (partial)
- [X] T082 Verify the existing bounded mobile staff-task list (`limit: 50`), filters, scope/cancellation and truthful empty/error states; do not invent undocumented pagination or claim completeness beyond the limit per Constitution III and user mobile-only scope (partial)
- [X] T083 Verify mobile chat report/block UI, strict acknowledgment and existing HTTP contracts using real mobile repository boundaries per FR-013 and user mobile-only scope (partial)
- [X] T084 Verify mobile push registration/revocation/account-transfer behavior and unavailable-provider UI through existing adapter/API contracts per FR-012 and user mobile-only scope (partial)
- [X] T085 Run mobile role/tenant isolation, route and stale-response acceptance with synthetic API fixtures for seven mobile roles per FR-016 and user mobile-only scope (partial)
- [X] T086 Verify mobile accessibility layouts and performance budgets available on Linux; document optional physical-device validation separately from code completion per FR-017 and user mobile-only scope (partial)
- [X] T087 Verify mobile release/privacy/support/deletion configuration gates using existing API/URL settings; keep organization signing and publication outside this change per FR-014/018 and user mobile-only scope (partial)
- [X] T088 Run full quality gates at final code SHA, review all diffs independently and record exact command/environment/results per Constitution V; FR-020/024; SC-006 (partial)
- [X] T089 Reassess all previous and new tasks, deliver honest score/evidence/handoff and final converge without self-certifying blocked work per FR-020/025; SC-006/008 (partial)

### Scope amendment from the owner — 2026-12-09

This execution is **mobile only**, as explicitly clarified during implementation. Phase 15 tasks above concern mobile source, UI/UX, existing API integration and mobile tests. Historical backend tasks/claims in prior phases are preserved for traceability and are not acceptance prerequisites or work to implement in this change. No backend runner, backend checkout, schema changes or invented endpoints are included. Live service credentials, signing and physical devices remain optional external validation, never represented as local PASS.

## Phase 16: Convergence

Final read-only Spec Kit reviews found the remaining items below in the mobile implementation. Existing tasks and historical completion records remain unchanged.

- [X] T090 CRITICAL: Remove the new public `GuardGatePickupBloc.todayKey` API; carry the UI date snapshot through state, preserve live clock checks before every mutation and all midnight/unknown-write regressions per Constitution II/III and FR-002/006 (contradicts)
- [X] T091 Align the current remediation README with the documented chat acknowledgment variants (`success: true` or valid `reportId`) and retain explicit false/malformed rejection in evidence per FR-013/020 and T072/T083 (partial)
- [X] T092 Align the root README with the temporary remediation branch/draft PR workflow and BLoC-lifetime finance intent retention; preserve the two long-lived branches and no automatic mutation retry per FR-020 and T065/T089 (contradicts)

### Mobile convergence evidence — 2026-12-09

All 29 new tasks T064–T092 are complete within the owner-approved mobile scope. Implementation `a64c010a11fb232f7ee09de1907b704997e713df` and tested PR merge `fa05583dfbdbf56ed0b4e9cab688ade824a6c3b9` have identical tree `49e8850d0e721aa6dc75bea698b0768bc37341ec`. Local full gate exited 0; canonical Quality CI run 48288541326 and Hardening CI run 48288541310 both completed successfully. [Current handoff](../../docs/quality/mobile-remediation-2026-12-09/README.md) and [structured verification](../../docs/quality/mobile-remediation-2026-12-09/verification.json) record exact coverage, commands, native build results and separate live/device/signing limitations. Historical backend tasks remain outside this execution scope.

## Phase 17: Convergence

- [ ] T093 HIGH: Tạo lại và duyệt trực quan 16 ảnh chuẩn giao diện pastel trong `test/app/goldens/linux/` trên Ubuntu 24.04 với Flutter 3.47.9. Chạy lại `TZ=UTC flutter test --tags=golden test/app/` với sai khác 0 px theo T078 và SC-004/006 (partial).
