# UI/UX, Localization & API Integration Contracts (`007-care-pickup-onboarding-ux`)

## 1. Backend REST Contract Invariance (Zero Backend Drift)

All mobile and web interactions consume existing authoritative endpoints without inventing routes or mutating server schemas:

- **Daily Care & Allergy Summary**:
  - `GET /daily-care` / `POST /daily-care` (scoped by `classroomId` and Vietnam school `date` `yyyy-MM-dd`).
  - Allergy summary payloads supporting `studentName` or `fullName` per item (`NutritionMapper` resolves non-empty name and fails closed with `MalformedResponseFailure` on invalid structure).
- **Child Pickup Roster, Handover & OTP Verification**:
  - `GET /pickups/roster`, `POST /pickups/.../handover`, `POST /pickups/.../verify-otp`, `POST /pickups/.../undo`, and Guard confirmation endpoints.
  - Mutations never auto-retry (`POST`/`PUT`/`PATCH`/`DELETE`) and lock via `AppUnknownWriteState` until scoped `GET` reconciliation succeeds.
- **Parent Home Summary**:
  - `GET /parent/home` (or child dashboard summary) supplying `todayAttendance` and `checkInTime` (ISO-8601 or `HH:mm`).

## 2. Mobile Responsive & Accessibility UI Contracts

| Surface | Viewport / Scale Contract | Behavioral & Visual Guarantee |
|---------|---------------------------|-------------------------------|
| `showLucianModalBottomSheet` | All viewports | Defaults to `useRootNavigator: true` so modal sheets overlay `LucianNotchedNavBar` cleanly. |
| `TeacherRosterTile` (`pickups`) | `360dp–430dp @ 100%` & `320dp @ 200%` | 2-tier layout below `1.35x` scale (`>= 285dp`): Row 1 = `Avatar + Full Student Name + quick Chat/OTP`; Row 2 = `Picker · Time` (left) + `Bàn giao` (right, `btnRect.left > nameRect.left`). Stacks full-width at `>= 1.35x` or `< 285dp` with `0` overflow. |
| `HandoverVerificationSheet` & Guard Pickup Sheets | `360dp+ @ 100%` & `320dp @ 200%` | Compact `horizontalTitleGap` (`4–8dp`) keeps picker names and mandatory identity/vehicle checkboxes on 1 line at `100%` scale; `[Ghi chú]` + `[Xác minh mã OTP đón bé]` sit on 1 row at `100%` scale and reflow cleanly at `200%`. |
| `TeacherCarePage` & `CarePreviewSheet` | `360dp+ @ 100%` & `320dp @ 200%` | 4 activity-toned care domains, 1-tap nap presets + live duration helper, complete student names in allergy banner & preview (`0` dangling `,`), single-line 4-word student names + full-width badge row below `295dp` compact threshold. |
| `TeacherAttendancePage` | `< 430dp` width | `ClassSwitcher` moves to a dedicated bar below `AppBar` so title and class name stay on single lines. |
| `StaffTasksPage` & `StaffTaskDetailCard` | `360dp+ @ 100%` & `320dp @ 200%` | Status filter chips render in 1 horizontal scrollable row; single non-duplicated task list; empty `department` metadata row omitted. |
| `AccountProfileCard` | `360dp+ @ 100%` & `320dp @ 200%` | `42dp` avatar + `16sp` `w800` display name keeps 4-word Vietnamese names on 1 line at `100%` scale and wraps without ellipsis at `200%`. |
| `OnboardingPage` (`onboarding_pill_button.dart`) | `360dp+ @ 100%` & `320dp @ 200%` | Frosted `36dp` visual `"Bỏ qua"` pill inside `>= 48x48dp` hit target (hidden + `IgnorePointer` + `ExcludeSemantics` on slide 3), frosted 3-dot indicator pill (no dark bottom gradient), `2.5dp` white-rimmed 3D emerald `"Tiếp tục"` / `"Bắt đầu"` pill. |

## 3. Bilingual Localization Contract (`vi` & `en`)

- `100%` key parity across `lib/l10n/arb/fragments/*_{vi,en}.arb` (`4,680` synchronized keys via `dart run tools/merge_arb.dart && flutter gen-l10n`).
- Distinct relationship localization for `grandmother` (`Bà` / `Grandmother`), `grandfather` (`Ông` / `Grandfather`), and `grandparent` (`Ông / Bà` / `Grandparent`).
- Concise smartphone-friendly pickup/OTP labels (`4 số cuối CCCD`, `SĐT người đón hộ`, `Quan hệ`, `Đổi bé`, `Người đón theo lịch hẹn`, concise photo-error fallback).
