# Quickstart & Verification Guide (`007-care-pickup-onboarding-ux`)

## Prerequisites

- Flutter `3.47.9` / Dart `3.13.7` (workspace root: `mobile/`)
- Node.js / Vite toolchain (for web `frontend/` parity verification)
- Optional live targets: iOS Simulator (`iPhone 17e`) and USB Android device (`360x800dp` viewport)

## 1. Localize & Static Analysis Check

```bash
cd mobile
dart run tools/merge_arb.dart && flutter gen-l10n
bash tools/run_quality_gates.sh --fast
```

Expected: `0` formatting issues, `0` analyzer warnings/infos, `0` architecture/Cubit violations, `0` structural metric regressions, and `4,680` VI/EN ARB keys in sync.

## 2. Targeted Feature & Accessibility Verification (`360dp`, `393dp`, `320dp @ 200%`)

```bash
cd mobile
flutter test \
  test/features/daily_care/presentation/pages/teacher_care_page_test.dart \
  test/features/nutrition/data/nutrition_mapper_test.dart \
  test/features/pickups/presentation/pages/teacher_pickup_page_test.dart \
  test/features/attendance/presentation/attendance_pages_widget_test.dart \
  test/features/staff_tasks/staff_tasks_detail_and_filter_test.dart \
  test/features/parent_home/data/parent_home_mapper_safety_test.dart \
  test/features/parent_home/presentation/parent_home_page_test.dart \
  test/features/auth/presentation/onboarding_and_login_validation_test.dart \
  test/app/golden_onboarding_test.dart \
  test/app/golden_home_screens_test.dart \
  test/app/golden_menu_screen_test.dart
```

Expected: All functional, `320dp @ 200%` text-scale overflow, relationship localization, single-line name layout, and `0.00%`-diff golden visual regression assertions pass (`onboarding_1..3`, `teacher_home`, `parent_home`, `menu_teacher`).

## 3. Web Daily Care Parity Build

```bash
cd ../frontend
npm run lint && npm run build
```

Expected: ESLint and production Vite bundle complete with `exit 0`.

## 4. Full Repository Quality Gate & Coverage Ratchet

```bash
cd ../mobile
TZ=UTC bash tools/run_quality_gates.sh --full
```

Expected: All 6 stages (`0` through `5`, including secret scan, version provenance `0.3.4+12`, multi-timezone suite, golden suite, and LCOV coverage ratchet across all 28 features) exit `0`.
