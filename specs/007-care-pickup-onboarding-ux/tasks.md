---

description: "Task list for Preschool Daily Care, Pickup Handover Readability & Onboarding UX Upgrade (007-care-pickup-onboarding-ux)"
---

# Tasks: Preschool Daily Care, Pickup Handover Readability & Onboarding UX Upgrade

**Input**: Design documents from `/specs/007-care-pickup-onboarding-ux/`

**Prerequisites**: [plan.md](plan.md) (required), [spec.md](spec.md) (required), [research.md](research.md), [data-model.md](data-model.md), [contracts/ui-ux-and-api-contracts.md](contracts/ui-ux-and-api-contracts.md), [quickstart.md](quickstart.md)

**Tests**: Falsifiable unit, widget, accessibility (`320dp @ 200%`), and `0.00%`-diff golden visual regression tests are REQUIRED per Constitution Principle V (`FR-015`, `FR-016`, `SC-001..SC-005`).

**Organization**: Tasks are grouped by user story (`US1`–`US4`) in priority order so each increment is independently verifiable. All task IDs below belong to `specs/007-care-pickup-onboarding-ux/tasks.md`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Parallelizable (distinct files, no incomplete task dependencies)
- **[Story]**: `[US1]`, `[US2]`, `[US3]`, `[US4]` (omitted for Setup, Foundational, and Polish phases)

---

## Phase 1: Setup (Version Provenance & Localization Sync)

**Purpose**: Align build version metadata (`0.3.4+12`) and bilingual localization generation pipeline before feature work.

- [X] T001 Synchronize release version provenance `0.3.4+12` across `mobile/pubspec.yaml`, `mobile/lib/core/config/app_build_info.dart`, `mobile/docs/operations/MOBILE_PERFORMANCE_BASELINE.md`, `mobile/docs/release_readiness/11_EXTERNAL_BLOCKERS.md`, and QA provenance assertions in `mobile/test/qa/kindexa_kx09_kx19_release_and_installer_test.dart`, `mobile/test/qa/ops_wave2_core_reliability_test.dart`, and `mobile/test/qa/ops_wave5_diagnostics_support_test.dart`
- [X] T002 [P] Update bilingual localization keys (`vi` & `en`) for daily care, concise pickup/OTP verification, relationship titles (`grandmother`, `grandfather`, `grandparent`), and staff tasks across `mobile/lib/l10n/arb/fragments/daily_care_vi.arb`, `mobile/lib/l10n/arb/fragments/daily_care_en.arb`, `mobile/lib/l10n/arb/fragments/pickups_vi.arb`, `mobile/lib/l10n/arb/fragments/pickups_en.arb`, `mobile/lib/l10n/arb/fragments/guard_ops_vi.arb`, `mobile/lib/l10n/arb/fragments/guard_ops_en.arb`, `mobile/lib/l10n/arb/fragments/students_vi.arb`, `mobile/lib/l10n/arb/fragments/students_en.arb`, `mobile/lib/l10n/arb/fragments/staff_tasks_vi.arb`, and `mobile/lib/l10n/arb/fragments/staff_tasks_en.arb`, then regenerate `mobile/lib/l10n/gen/`

---

## Phase 2: Foundational (Shared Root-Navigator Modal Chrome)

**Purpose**: Ensure shared modal bottom sheets overlay root navigation bars cleanly across all user stories (`FR-007`, `SC-004`).

**⚠️ CRITICAL**: Shared across Daily Care (`US1`), Child Pickup & Guard Handover (`US2`), and Staff Tasks (`US3`).

- [X] T003 Default `showLucianModalBottomSheet` to `useRootNavigator: true` in `mobile/lib/core/widgets/lucian_bottom_sheet.dart` so active modal sheets cover `LucianNotchedNavBar` across iOS and Android (`FR-007`)

**Checkpoint**: Shared localization and modal presentation foundation ready.

---

## Phase 3: User Story 1 - Fast, Allergy-Safe Teacher Daily Care Logging (Priority: P1) 🎯 MVP

**Goal**: Deliver rapid, allergy-safe classroom daily care logging with 1-tap preschool nap presets, complete student allergy names, private student notes, history domain badges, and Vietnam timezone (`UTC+7`) web/mobile parity (`FR-001`–`FR-005`, `FR-015`, `FR-016`, `SC-001`).

**Independent Test**: Run `flutter test test/features/nutrition/data/nutrition_mapper_test.dart test/features/daily_care/presentation/pages/teacher_care_page_test.dart` and `cd frontend && npm run lint && npm run build`.

### Tests for User Story 1

- [X] T004 [P] [US1] Add fail-closed allergy `studentName` / `fullName` fallback unit tests in `mobile/test/features/nutrition/data/nutrition_mapper_test.dart` (`FR-002`)
- [X] T005 [P] [US1] Add widget & `320dp @ 200%` accessibility tests for nap presets, duration validation, allergy preview student name resolution without dangling commas, private note isolation, and unknown-write locks in `mobile/test/features/daily_care/presentation/pages/teacher_care_page_test.dart` (`FR-001`–`FR-005`, `FR-015`, `FR-016`)

### Implementation for User Story 1

- [X] T006 [P] [US1] Implement fail-closed allergy student name resolution with `studentName` → `fullName` fallback in `mobile/lib/features/nutrition/data/mappers/nutrition_mapper.dart` (per `data-model.md`: `ClassroomAllergyAlertItem.studentId`, `data-model.md`: `ClassroomAllergyAlertItem.studentName`, `data-model.md`: `ClassroomAllergyAlertItem.allergens`)
- [X] T007 [US1] Implement preschool nap preset chips, live nap duration helper, and reverse-range validation in `mobile/lib/features/daily_care/presentation/widgets/sleep_time_helper.dart` and `mobile/lib/features/daily_care/presentation/widgets/teacher_care_fields_section.dart` (per `data-model.md`: `ClassroomDailyCareLog.napStart`, `data-model.md`: `ClassroomDailyCareLog.napEnd`)
- [X] T008 [US1] Implement single-line student care cards (`isCompact < 295`), accent-insensitive search (`> 6` students), allergy/private-note badge rows, and complete allergy student name lookup in `mobile/lib/features/daily_care/presentation/widgets/care_allergy_callout.dart`, `mobile/lib/features/daily_care/presentation/widgets/teacher_care_students_section.dart`, `mobile/lib/features/daily_care/presentation/widgets/care_preview_sheet.dart`, `mobile/lib/features/daily_care/presentation/widgets/student_note_sheet.dart`, and `mobile/lib/features/daily_care/presentation/widgets/student_daily_report_sheet.dart` (per `data-model.md`: `ClassroomDailyCareLog.studentNotes`, `data-model.md`: `ClassroomAllergyAlertItem.studentName`)
- [X] T009 [US1] Integrate classroom/date scope loading, unknown-write lock protection, and recorded-domain history badges in `mobile/lib/features/daily_care/presentation/pages/teacher_care_page.dart` and `mobile/lib/features/daily_care/presentation/pages/teacher_care_history_page.dart` (per `data-model.md`: `ClassroomDailyCareLog.classroomId`, `data-model.md`: `ClassroomDailyCareLog.dateKey`)
- [X] T010 [P] [US1] Synchronize Web Teacher Daily Care workspace (`Asia/Ho_Chi_Minh` school date, nap presets, non-destructive saved log hydration, and allergy callouts) in `frontend/src/pages/DailyCare.jsx` and `frontend/src/index.css` (per `data-model.md`: `ClassroomDailyCareLog.dateKey`)

**Checkpoint**: User Story 1 (Mobile + Web Daily Care) is independently functional and verified.

---

## Phase 4: User Story 2 - Single-Line Name & Verification Readability in Child Pickup Handover (Priority: P1)

**Goal**: Eliminate 1-word-per-line child name wrapping on `360dp–393dp` pickup rosters, keep picker names and mandatory custody verification checkboxes on single lines at standard text scale, preserve `320dp @ 200%` stacking reflow, and localize `grandmother`/`grandparent` accurately (`FR-006`, `FR-008`, `FR-009`, `FR-015`, `FR-016`, `SC-002`, `SC-003`).

**Independent Test**: Run `flutter test test/features/pickups/presentation/pages/teacher_pickup_page_test.dart test/features/students/`.

### Tests for User Story 2

- [X] T011 [P] [US2] Add regression tests for 2-tier `TeacherRosterTile` single-line 4-word Vietnamese child names at `360dp`/`390dp`, `btnRect.left > nameRect.left` alignment, `320dp @ 200%` overflow-free stacking, concise photo-fallback copy, and distinct `grandmother`/`grandparent` relationship rendering in `mobile/test/features/pickups/presentation/pages/teacher_pickup_page_test.dart` (`FR-006`, `FR-008`, `FR-009`, `FR-015`)

### Implementation for User Story 2

- [X] T012 [US2] Implement 2-tier `TeacherRosterTile` layout (full-width `Avatar + Student Full Name + Chat/OTP` top row, `Picker · Time` + inline `Bàn giao` secondary row, `200%` full-width stack) and single-row horizontal filter chips in `mobile/lib/features/pickups/presentation/widgets/teacher_roster_tile.dart` and `mobile/lib/features/pickups/presentation/pages/teacher_pickup_page.dart` (`FR-006`, `FR-015`)
- [X] T013 [US2] Compact radio/checkbox `ListTileThemeData` gaps, single-row `[Ghi chú]` + `[Xác minh mã OTP đón bé]` footer, concise delegate/ID labels (`counterOnFocus: true`), and distinct `grandmother`/`grandfather`/`grandparent` relationship localization in `mobile/lib/features/pickups/presentation/widgets/handover_verification_sheet.dart`, `mobile/lib/features/pickups/presentation/widgets/handover_verification_widgets.dart`, and `mobile/lib/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart` (per `data-model.md`: `PickupAuthorizedPerson.relationship`, `data-model.md`: `HandoverVerificationFormState.idCardLast4`, `data-model.md`: `HandoverVerificationFormState.verifiedIdentity`, `data-model.md`: `HandoverVerificationFormState.verifiedVehicle`)
- [X] T014 [P] [US2] Apply matching compact single-line mandatory verification checkbox layout to Guard pickup sheets in `mobile/lib/features/guard_ops/presentation/widgets/guard_confirm_pickup_sheet.dart` and `mobile/lib/features/guard_ops/presentation/widgets/guard_direct_handover_sheet.dart` (per `data-model.md`: `HandoverVerificationFormState.verifiedIdentity`, `data-model.md`: `HandoverVerificationFormState.verifiedVehicle`)

**Checkpoint**: User Story 2 (Teacher & Guard Pickup Handover readability + safety verification) is independently functional and verified.

---

## Phase 5: User Story 3 - Scannable Operational Headers & Truthful Parent/Teacher Status Cards (Priority: P2)

**Goal**: Keep Attendance headers, Staff Task filter bars, Account Profile 4-word names, and Parent Home Today Attendance subtitles crisp, single-line on `360dp–393dp` smartphones, non-duplicated, and truthful (`FR-010`–`FR-013`, `FR-015`, `SC-002`, `SC-003`).

**Independent Test**: Run `flutter test test/features/attendance/presentation/attendance_pages_widget_test.dart test/features/staff_tasks/staff_tasks_detail_and_filter_test.dart test/features/parent_home/data/parent_home_mapper_safety_test.dart test/features/parent_home/presentation/parent_home_page_test.dart`.

### Tests for User Story 3

- [X] T015 [P] [US3] Add unit and widget regression tests for `HH:mm` `checkInTime` parsing in `mobile/test/features/parent_home/data/parent_home_mapper_safety_test.dart` and non-contradictory untimed `Present`/`Absent` hero subtitles in `mobile/test/features/parent_home/presentation/parent_home_page_test.dart` (`FR-012`)
- [X] T016 [P] [US3] Add widget & `320dp @ 200%` regression tests for single-row horizontal task filters, non-duplicated teacher task list, and omission of blank `department` metadata in `mobile/test/features/staff_tasks/staff_tasks_detail_and_filter_test.dart` (`FR-011`, `FR-015`)

### Implementation for User Story 3

- [X] T017 [P] [US3] Separate `ClassSwitcher` into a dedicated bar below `AppBar` when viewport width `< 430dp` in `mobile/lib/features/attendance/presentation/pages/teacher_attendance_page.dart` (`FR-010`)
- [X] T018 [P] [US3] Implement single-row horizontal status filter chips, non-duplicated teacher task list, and conditional hiding of empty `department` metadata in `mobile/lib/features/staff_tasks/presentation/pages/staff_tasks_page.dart`, `mobile/lib/features/staff_tasks/presentation/widgets/staff_task_cards.dart`, and `mobile/lib/features/staff_tasks/presentation/widgets/staff_task_detail_sheet.dart` (`FR-011`)
- [X] T019 [P] [US3] Parse `HH:mm` and ISO-8601 check-in times in `mobile/lib/features/parent_home/data/mappers/parent_home_mapper.dart` and render truthful status-consistent subtitles when `todayAttendance` is recorded without `checkInTime` in `mobile/lib/features/parent_home/presentation/widgets/parent_home_status_hero.dart` (per `data-model.md`: `ParentTodayAttendanceSummary.todayAttendance`, `data-model.md`: `ParentTodayAttendanceSummary.checkInTime`)
- [X] T020 [P] [US3] Tune avatar (`42dp`) and `16sp` `w800` typography proportions so 4-word Vietnamese display names fit on one line at `100%` scale and wrap cleanly at `200%` scale in `mobile/lib/features/settings/presentation/widgets/account_profile_card.dart` (`FR-013`)

**Checkpoint**: User Story 3 operational screens and Parent Home status cards are independently functional and verified.

---

## Phase 6: User Story 4 - Cohesive, Accessible Onboarding Intro Controls (Priority: P2)

**Goal**: Deliver tactile white-sticker-rimmed `"Tiếp tục"` / `"Bắt đầu"` primary pill, frosted `"Bỏ qua"` pill (`>= 48x48dp` hit target, hidden on final slide 3), and frosted 3-dot page indicator without muddy dark bottom gradient (`FR-014`, `FR-015`, `SC-004`).

**Independent Test**: Run `flutter test test/features/auth/presentation/onboarding_and_login_validation_test.dart test/app/golden_onboarding_test.dart`.

### Tests for User Story 4

- [X] T021 [P] [US4] Add widget & accessibility tests verifying `OnboardingSkipPillButton` `>= 48x48dp` touch target on slides 1–2, automatic hide + pointer/semantics suppression on final slide 3, and primary `"Tiếp tục"` → `"Bắt đầu"` completion flow in `mobile/test/features/auth/presentation/onboarding_and_login_validation_test.dart` (`FR-014`, `FR-015`)

### Implementation for User Story 4

- [X] T022 [US4] Implement `OnboardingSkipPillButton` (`36dp` frosted capsule inside `>= 48x48dp` hit box) and `OnboardingGreenPillButton` (`2.5dp` white sticker border, 3D emerald press state, trailing arrow badge) in `mobile/lib/features/auth/presentation/widgets/onboarding_pill_button.dart` and integrate final-slide skip suppression + frosted 3-dot indicator in `mobile/lib/features/auth/presentation/pages/onboarding_page.dart` (per `data-model.md`: `OnboardingSlideViewState.currentIndex`, `data-model.md`: `OnboardingSlideViewState.isLastSlide`)

**Checkpoint**: User Story 4 Onboarding Intro screen is independently functional and verified.

---

## Phase 7: Polish, Visual Goldens & Full Quality Gates

**Purpose**: Verify `0.00%`-diff golden baselines, full repository quality & coverage gates, and live iOS Simulator / physical USB Android deployment (`SC-001`–`SC-005`).

- [X] T023 Verify and synchronize approved macOS `0.00%`-diff golden baselines (`mobile/test/app/goldens/onboarding_1.png`, `mobile/test/app/goldens/onboarding_2.png`, `mobile/test/app/goldens/onboarding_3.png`, `mobile/test/app/goldens/menu_teacher_light.png`, `mobile/test/app/goldens/menu_teacher_dark.png`, `mobile/test/app/goldens/parent_home_light.png`, `mobile/test/app/goldens/parent_home_dark.png`, `mobile/test/app/goldens/teacher_home_light.png`, and `mobile/test/app/goldens/teacher_home_dark.png`) via `mobile/test/app/golden_onboarding_test.dart`, `mobile/test/app/golden_home_screens_test.dart`, and `mobile/test/app/golden_menu_screen_test.dart` (`SC-004`)
- [X] T024 Execute full repository verification gates (`TZ=UTC bash tools/run_quality_gates.sh --full` in `mobile/` and `npm run lint && npm run build` in `frontend/`) and verify `0.3.4+12` deployment on booted `iPhone 17e` Simulator and USB Android `OPPO CPH2001` (`SC-001`–`SC-005`)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: Starts immediately (`T001`, `T002`).
- **Phase 2 (Foundational)**: Depends on Phase 1 (`T003`); establishes root-navigator modal bottom sheets before sheet-dependent user stories.
- **Phases 3–6 (User Stories `US1`–`US4`)**: Depend on Phases 1–2; mutually independent across stories (`US1` P1 Daily Care, `US2` P1 Pickup Handover, `US3` P2 Operational & Parent Status, `US4` P2 Onboarding).
- **Phase 7 (Polish & Quality Gates)**: Depends on Phases 3–6 (`T023`, `T024`).

### Within Each User Story

- Regression tests (`T004–T005`, `T011`, `T015–T016`, `T021`) precede or validate their respective mapper/widget implementations (`T006–T010`, `T012–T014`, `T017–T020`, `T022`).

### Parallel Opportunities

- `T004` and `T005` (`[US1]` mapper vs widget tests); `T006` and `T010` (`[US1]` mobile allergy mapper vs web `DailyCare.jsx`).
- `T013` and `T014` (`[US2]` Teacher vs Guard handover verification sheets).
- `T015`, `T016`, `T017`, `T018`, `T019`, and `T020` (`[US3]` independent feature directories: `attendance`, `staff_tasks`, `parent_home`, `settings`).

---

## Parallel Example: User Story 3

```bash
# Execute independent User Story 3 feature tasks concurrently:
Task T017: "Separate ClassSwitcher below AppBar (< 430dp) in mobile/lib/features/attendance/presentation/pages/teacher_attendance_page.dart"
Task T018: "Single-row horizontal filters & hide empty department in mobile/lib/features/staff_tasks/presentation/..."
Task T019: "Parse HH:mm checkInTime & truthful attendance subtitle in mobile/lib/features/parent_home/..."
Task T020: "Single-line 4-word display name tuning in mobile/lib/features/settings/presentation/widgets/account_profile_card.dart"
```

---

## Implementation Strategy

### MVP First (P1 Child-Safety Workflows: `US1` + `US2`)

1. Complete Phase 1 (Version & ARB Sync) + Phase 2 (`useRootNavigator: true` modal foundation).
2. Deliver and verify Phase 3 (`US1` Allergy-Safe Teacher Daily Care on Mobile & Web) and Phase 4 (`US2` Single-Line Child Pickup Handover & Verification).

### Incremental Delivery (`US3` + `US4` + Full Gates)

3. Deliver Phase 5 (`US3` Attendance, Staff Tasks, Parent Home, Account Profile readability).
4. Deliver Phase 6 (`US4` Onboarding Intro tactile pills).
5. Run Phase 7 (`0.00%`-diff goldens, `run_quality_gates.sh --full`, and dual-device live verification).
