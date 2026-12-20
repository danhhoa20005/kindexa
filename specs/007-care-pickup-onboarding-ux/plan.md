# Implementation Plan: Preschool Daily Care, Pickup Handover Readability & Onboarding UX Upgrade

**Branch**: `developer` (`007-care-pickup-onboarding-ux`) | **Date**: 2026-12-19 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/007-care-pickup-onboarding-ux/spec.md`

## Summary

Redesign the Teacher Daily Care workspace (mobile + web parity) for rapid, allergy-safe preschool logging, eliminate awkward multi-line word wrapping across Child Pickup Handover/OTP, Guard Pickup Confirmation, Class Attendance, Staff Tasks, Account Profile, and Parent Home on `360dp–393dp` smartphones while preserving `320dp @ 200%` accessibility reflow, ensure modal bottom sheets cover root navigation chrome (`useRootNavigator: true`), and upgrade Onboarding Splash `"Bỏ qua"` / `"Tiếp tục"` / `"Bắt đầu"` buttons to match the tactile white-sticker art direction (`v0.3.4+12`).

## Technical Context

**Language/Version**: Dart `3.13.7` / Flutter `3.47.9` (Mobile) + JavaScript React/Vite (Web `frontend/src/pages/DailyCare.jsx` parity)

**Primary Dependencies**: `flutter_bloc`, `bloc`, `bloc_concurrency`, `equatable`, `dio`, `go_router`, `get_it`, `flutter_localizations`, `intl`

**Storage**: In-memory domain state only for child/allergy/pickup/care data; `FlutterSecureStorage` for auth tokens; `SharedPreferencesStorage` solely for non-PII device preferences (`onboarding_completed`)

**Testing**: `flutter_test`, `bloc_test`, `mocktail`, `0.00%`-diff macOS golden visual regression tests, multi-timezone (`UTC` / `Asia/Ho_Chi_Minh` / `America/Los_Angeles`) test suite, LCOV coverage ratchet (`tools/verify_coverage_ratchet.py`), and live verification on iPhone 17e Simulator + physical USB Android (`OPPO CPH2001`, `360x800dp`)

**Target Platform**: Android (`minSdk=24`, `targetSdk=36`, `16 KB` ELF page alignment) & iOS (`15.0+`, Xcode `26` SDK), plus Web Teacher Daily Care workspace

**Project Type**: Feature-First Clean Architecture mobile application (`mobile/`) + companion web portal (`frontend/`)

**Performance Goals**: `60 fps` scrolling and tactile button animations; `< 45s` teacher daily care completion workflow; `0` layout jank or overflow from `320dp @ 200%` to tablet widths

**Constraints**: `0` `Cubit`, `0` backend modifications, `0` hardcoded user-facing strings in `lib/`, `0` optimistic mutations on safety-critical writes, `>= 48x48dp` interactive touch targets, strict token consumption (`AppSpacing`, `AppRadius`, `AppTypography`, `AppColors`)

**Scale/Scope**: App version `0.3.4+12` touching 9 mobile features (`daily_care`, `nutrition`, `pickups`, `guard_ops`, `attendance`, `staff_tasks`, `settings`, `parent_home`, `auth`), 1 shared modal primitive (`lucian_bottom_sheet.dart`), 1 web page (`DailyCare.jsx`), `4,680` VI/EN ARB keys, and golden/unit/widget regression suites

## Constitution Check

*GATE: Passed before Phase 0 research and re-verified after Phase 1 design (`0` violations).*

- **I. Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy**: **PASS** — `NutritionMapper` (`studentName` → `fullName` fallback) still fails closed (`MalformedResponseFailure`) when student ID, resolved name, or allergen list is invalid/empty. Student care notes remain strictly child-isolated (`noteFor(studentId)`), `0` child PII is persisted to disk, and `0` secrets/credentials appear in code or docs.
- **II. Feature-First Clean Architecture & 100% Full BLoC (`0` Cubit)**: **PASS** — All presentation layers communicate exclusively via `Bloc<Event, State>`; `domain/` remains pure Dart; `0` `Cubit` or direct `data/` imports in `presentation/`.
- **III. Mutation Safety, Concurrency Discipline & Honest Failure States**: **PASS** — Daily care publish and pickup/guard handover mutations retain `droppable()` concurrency, zero auto-retry, zero optimistic state updates, cross-midnight `SchoolTime.todayKey()` (`UTC+7`) staleness guards, and `AppUnknownWriteState` reconciliation locks.
- **IV. Micro-Token Design System, Bilingual L10n & Universal Accessibility**: **PASS** — Consumes `AppSpacing`, `AppRadius`, `AppTypography`, and `AppColors`; `100%` bilingual ARB parity (`4,680` keys); `>= 48dp` touch targets (including `OnboardingSkipPillButton`); full `100%–200%` OS text scaling without dividing/clamping `TextScaler`; `0` overflow at `320dp @ 200%`.
- **V. Falsifiable Testing, Coverage Ratchet & Honest Verification Gates**: **PASS** — Every behavioral change is guarded by falsifiable unit/widget/golden tests and full `TZ=UTC bash tools/run_quality_gates.sh --full` (`exit 0`) without relaxing any coverage or structural baseline.
- **VI. Simplicity, Deep Modules & Surgical Changes**: **PASS** — Cohesive, top-to-bottom readable widgets and mappers (`SleepTimeHelper`, 2-tier `TeacherRosterTile`, `OnboardingSkipPillButton` / `OnboardingGreenPillButton`) with `0` pass-through wrapper bloat.

## Project Structure

### Documentation (this feature)

```text
specs/007-care-pickup-onboarding-ux/
├── plan.md                                  # Technical implementation plan (/speckit-plan)
├── research.md                              # Phase 0 architectural & UX decisions (/speckit-plan)
├── data-model.md                            # Phase 1 constrained domain/view entities (/speckit-plan)
├── quickstart.md                            # Runnable verification guide (/speckit-plan)
├── contracts/
│   └── ui-ux-and-api-contracts.md           # REST invariance, responsive UI & L10n contracts
├── checklists/
│   ├── requirements.md                      # Spec quality checklist (/speckit-specify & /speckit-clarify)
│   └── ux-safety-a11y.md                    # Reviewer domain requirements checklist (/speckit-checklist)
└── tasks.md                                 # Phased dependency-ordered tasks (/speckit-tasks)
```

### Source Code (repository paths in scope)

```text
mobile/
├── pubspec.yaml
├── lib/
│   ├── core/
│   │   ├── config/app_build_info.dart
│   │   └── widgets/lucian_bottom_sheet.dart
│   ├── features/
│   │   ├── attendance/presentation/pages/teacher_attendance_page.dart
│   │   ├── auth/presentation/
│   │   │   ├── pages/onboarding_page.dart
│   │   │   └── widgets/onboarding_pill_button.dart
│   │   ├── daily_care/presentation/
│   │   │   ├── pages/{teacher_care_page.dart,teacher_care_history_page.dart}
│   │   │   └── widgets/{care_allergy_callout.dart,care_preview_sheet.dart,sleep_time_helper.dart,student_daily_report_sheet.dart,student_note_sheet.dart,teacher_care_fields_section.dart,teacher_care_students_section.dart}
│   │   ├── guard_ops/presentation/widgets/{guard_confirm_pickup_sheet.dart,guard_direct_handover_sheet.dart}
│   │   ├── nutrition/data/mappers/nutrition_mapper.dart
│   │   ├── parent_home/
│   │   │   ├── data/mappers/parent_home_mapper.dart
│   │   │   └── presentation/widgets/parent_home_status_hero.dart
│   │   ├── pickups/presentation/
│   │   │   ├── pages/teacher_pickup_page.dart
│   │   │   └── widgets/{handover_verification_sheet.dart,handover_verification_widgets.dart,teacher_pickup_otp_sheet.dart,teacher_roster_tile.dart}
│   │   ├── settings/presentation/widgets/account_profile_card.dart
│   │   └── staff_tasks/presentation/
│   │       ├── pages/staff_tasks_page.dart
│   │       └── widgets/{staff_task_cards.dart,staff_task_detail_sheet.dart}
│   └── l10n/arb/fragments/{daily_care,guard_ops,pickups,students,staff_tasks}_{vi,en}.arb
└── test/
    ├── app/
    │   ├── golden_home_screens_test.dart
    │   ├── golden_menu_screen_test.dart
    │   ├── golden_onboarding_test.dart
    │   └── goldens/{onboarding_1.png,onboarding_2.png,onboarding_3.png,menu_teacher_light.png,menu_teacher_dark.png,parent_home_light.png,parent_home_dark.png,teacher_home_light.png,teacher_home_dark.png}
    ├── features/
    │   ├── attendance/presentation/attendance_pages_widget_test.dart
    │   ├── auth/presentation/onboarding_and_login_validation_test.dart
    │   ├── daily_care/presentation/pages/teacher_care_page_test.dart
    │   ├── nutrition/data/nutrition_mapper_test.dart
    │   ├── parent_home/{data/parent_home_mapper_safety_test.dart,presentation/parent_home_page_test.dart}
    │   ├── pickups/presentation/pages/teacher_pickup_page_test.dart
    │   └── staff_tasks/staff_tasks_detail_and_filter_test.dart
    └── qa/{kindexa_kx09_kx19_release_and_installer_test.dart,ops_wave2_core_reliability_test.dart,ops_wave5_diagnostics_support_test.dart}

frontend/
└── src/
    ├── index.css
    └── pages/DailyCare.jsx
```

**Structure Decision**: Retain the existing monorepo layout (`mobile/` Feature-First Clean Architecture + `frontend/` React/Vite web workspace) with zero new packages or architectural layers, modifying only the cohesive presentation widgets, mappers, ARB localization fragments, and regression tests directly mapped to `FR-001..FR-016`.

## Complexity Tracking

No Constitution violations exist; complexity justifications are not required.
