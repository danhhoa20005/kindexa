# Phase 1 Data Model: Preschool Daily Care, Pickup Handover Readability & Onboarding UX (`007-care-pickup-onboarding-ux`)

> Note: No backend database schema migrations or new persistent local storage tables are introduced. All child, health/allergy, pickup, and attendance domain records remain strictly in-memory per Constitution Principle I. Constrained fields below define the canonical domain/view-model invariants enforced in code and cited in `tasks.md`.

## 1. `ClassroomDailyCareLog` (`daily_care` Mobile & Web)

Represents the daily classroom care form and published record for a specific classroom and Vietnam school date.

| Field (`Entity.field`) | Type | Constraints & Validation Rules |
|------------------------|------|--------------------------------|
| `ClassroomDailyCareLog.classroomId` | `String` | Required, non-empty assigned classroom identifier; changing classroom cancels in-flight loads (`restartable()`). |
| `ClassroomDailyCareLog.dateKey` | `String` | Required `yyyy-MM-dd` resolved in Vietnam school time (`Asia/Ho_Chi_Minh`, `UTC+7`). |
| `ClassroomDailyCareLog.napStart` | `String?` | Optional `HH:mm` (`00:00`–`23:59`); supports 1-tap presets (`11:30`, `12:00`) or manual picker. |
| `ClassroomDailyCareLog.napEnd` | `String?` | Optional `HH:mm` (`00:00`–`23:59`); when both `napStart` and `napEnd` are present, total nap minutes MUST be `> 0` (`napEnd > napStart`), otherwise validation blocks save/publish. |
| `ClassroomDailyCareLog.studentNotes` | `Map<String, String>` | Child-scoped private notes keyed by `studentId`; isolated per student (`noteFor(studentId)`) so parents only ever receive their own linked child's note, trimmed and bounded by form max length (`<= 500` chars). |

**State Transitions**:
- `loading` → `ready (draft / hydrated)` → `previewing` → `submitting` (`droppable()`, `canMutate == false`) → `published` OR `unknownWriteLocked` (`AppUnknownWriteState` until scoped `GET` reconciliation succeeds).

## 2. `ClassroomAllergyAlertItem` (`nutrition` / `daily_care`)

Represents a student allergy safety entry within `ClassAllergySummary`.

| Field (`Entity.field`) | Type | Constraints & Validation Rules |
|------------------------|------|--------------------------------|
| `ClassroomAllergyAlertItem.studentId` | `String` | Required, non-empty student identifier (fails closed with `MalformedResponseFailure` if missing). |
| `ClassroomAllergyAlertItem.studentName` | `String` | Required non-empty resolved display name: mapped from trimmed `studentName`, falling back to trimmed `fullName` (and classroom roster match in `CarePreviewSheet`), never producing a blank label or leading `,` separator. |
| `ClassroomAllergyAlertItem.allergens` | `List<String>` | Required non-empty list of trimmed allergen labels; malformed payloads fail closed (`MalformedResponseFailure`). |

## 3. `PickupAuthorizedPerson` & `HandoverVerificationFormState` (`pickups` / `guard_ops`)

Represents authorized child pickup contacts and the mandatory custody verification state prior to handover or OTP confirmation.

| Field (`Entity.field`) | Type | Constraints & Validation Rules |
|------------------------|------|--------------------------------|
| `PickupAuthorizedPerson.relationship` | `String` | Normalized relationship code (`mother`, `father`, `grandmother`, `grandfather`, `grandparent`, `guardian`, `other`); localized distinctly in VI/EN so `grandmother` (`Bà`) and `grandparent` (`Ông / Bà`) never collapse to `Ông`. |
| `HandoverVerificationFormState.idCardLast4` | `String` | Optional delegate/picker ID suffix; when provided, MUST match `0` or exactly `4` numeric digits (`^\d{4}$`). |
| `HandoverVerificationFormState.verifiedIdentity` | `bool` | Mandatory boolean check (`true` required before handover/OTP submission is enabled). |
| `HandoverVerificationFormState.verifiedVehicle` | `bool` | Mandatory boolean check when vehicle/plate verification applies or explicit safety confirmation is required (`true` required per sheet contract before submission). |

**State Transitions**:
- Roster loaded for `effectiveDateKey == SchoolTime.todayKey()` → `awaitingPickup` → `verifyingHandover` → `submittingHandover` (no optimistic UI; server confirmation + `expectedStudentId` check) → `pickedUp` (or `unknownWriteLocked` on timeout/network ambiguity; `staleReadOnly` if held across midnight `UTC+7`).

## 4. `ParentTodayAttendanceSummary` (`parent_home`)

Represents the child's current-day attendance hero state on Parent Home.

| Field (`Entity.field`) | Type | Constraints & Validation Rules |
|------------------------|------|--------------------------------|
| `ParentTodayAttendanceSummary.todayAttendance` | `AttendanceStatus?` | Nullable status (`present`, `absent`, etc., or `null` when unmarked). |
| `ParentTodayAttendanceSummary.checkInTime` | `DateTime?` | Optional check-in timestamp parsed from full ISO-8601 date-time OR `HH:mm` clock string anchored to `todayKey` (`UTC+7`); when `todayAttendance != null` and `checkInTime == null`, UI subtitle MUST reflect the recorded status instead of `"Hôm nay chưa có điểm danh."`. |

## 5. `OnboardingSlideViewState` (`auth` Onboarding)

Represents the 3-slide introductory onboarding presentation state.

| Field (`Entity.field`) | Type | Constraints & Validation Rules |
|------------------------|------|--------------------------------|
| `OnboardingSlideViewState.currentIndex` | `int` | Bounded integer `0..2` corresponding to the 3 illustrated onboarding slides. |
| `OnboardingSlideViewState.isLastSlide` | `bool` | Derived boolean (`currentIndex == 2`); when `true`, `OnboardingSkipPillButton` MUST set opacity `0.0`, block pointer hits (`IgnorePointer`), and exclude screen-reader focus (`ExcludeSemantics`), while primary CTA switches from `"Tiếp tục"` to `"Bắt đầu"`. |
