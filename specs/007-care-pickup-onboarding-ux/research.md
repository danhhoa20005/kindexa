# Phase 0 Research: Preschool Daily Care, Pickup Handover Readability & Onboarding UX (`007-care-pickup-onboarding-ux`)

## 1. Teacher Daily Care Mobile & Web Ergonomics + Allergy Name Resolution

- **Decision**: Organize the 4 preschool care domains (Meals, Nap, Hygiene, Health & Emotion) into color-coded activity cards (`ActivityCardTone`) with 1-tap preschool nap presets (`11:30–14:00`, `12:00–14:00`, `12:00–14:30`), live nap duration validation (`SleepTimeHelper`), accent-insensitive student search above 6 students, and fail-closed allergy name resolution (`NutritionMapper` falling back from `studentName` to `fullName`, plus roster name lookup in `CarePreviewSheet`). Synchronize Web `frontend/src/pages/DailyCare.jsx` to use `Asia/Ho_Chi_Minh` (`UTC+7`) default dates and non-destructive draft hydration.
- **Rationale**: Teachers supervise active toddlers while logging care. Preset chips eliminate repetitive time-picker scrolling, while `studentName -> fullName` fallback prevents dangling `,` strings in allergy banners/previews when backend endpoints return `fullName` on student-embedded allergy records without relaxing fail-closed validation when both names are missing/malformed.
- **Alternatives considered**:
  - *Single monochrome form without presets*: Rejected due to slow scrolling and visual fatigue during nap-time logging.
  - *Client-side local draft persistence to disk*: Rejected under Constitution Principle I (no child care notes or medical/allergy data persisted to disk).

## 2. Single-Line Name & Verification Readability on `360dp`–`393dp` Phones and `320dp @ 200%` Reflow

- **Decision**: Restructure `TeacherRosterTile` into a responsive 2-tier layout at standard text scale (`< 1.35x`, width `>= 285dp`): Row 1 gives full card width (`210–245dp` usable text width on `360–393dp` phones) to `Avatar + Student Full Name + quick Chat/OTP icon`; Row 2 places `Scheduled/Authorized Picker · Time` on the left and the `Bàn giao` action button inline on the right (`btnRect.left > nameRect.left`), stacking full-width at `>= 1.35x` text scale or `< 285dp` width. Apply compact `ListTileThemeData(horizontalTitleGap: AppSpacing.xxs/xs, minLeadingWidth: 20)` inside `HandoverVerificationSheet`, `GuardConfirmPickupSheet`, and `GuardDirectHandoverSheet`, and tighten verbose bilingual ARB copy (`4 số cuối CCCD`, `SĐT người đón hộ`, `Quan hệ`, `Đổi bé`).
- **Rationale**: Putting avatar, 4-to-5-word Vietnamese child name, chat button, AND `Bàn giao` button on a single horizontal row leaves `< 110dp` for the child's name on a `360dp` Android phone (`OPPO CPH2001`), forcing 1-word-per-line vertical wrapping. The 2-tier split gives full width to the child's name while keeping the card compact and preserving `200%` accessibility stacking without shrinking font sizes.
- **Alternatives considered**:
  - *Truncating child or picker names with `TextOverflow.ellipsis`*: Rejected under Constitution Principle IV and child-custody safety (truncating distinguishing given names risks handing over the wrong child).
  - *Reducing font size below `12sp` or clamping `TextScaler`*: Rejected under Constitution Principle IV.

## 3. Root-Navigator Modal Bottom Sheets & Relationship Localization Accuracy

- **Decision**: Default `showLucianModalBottomSheet` (`lib/core/widgets/lucian_bottom_sheet.dart`) to `useRootNavigator: true` (callers remain able to override if ever needed) so sheets cover `LucianNotchedNavBar` across iOS and Android. Map and localize `grandmother`, `grandfather`, and `grandparent` distinctly across `students`, `pickups`, and `guard_ops` ARB fragments and mappers.
- **Rationale**: Nested tab-shell navigators render modal bottom sheets underneath the persistent bottom navigation bar, visually colliding with bottom sheet action buttons (`Ghi chú`, `Xác minh mã OTP đón bé`). Distinct `grandmother`/`grandparent` localization prevents misrecording custody handovers to grandmothers as `"Ông"`.
- **Alternatives considered**:
  - *Manually passing `useRootNavigator: true` at individual call sites*: Error-prone; setting the canonical wrapper default fixes all 28 features uniformly.

## 4. Operational Header Layout, Staff Tasks Deduplication & Truthful Parent Attendance Subtitles

- **Decision**: Render `ClassSwitcher` in a dedicated bar beneath `AppBar` on `TeacherAttendancePage` when viewport width `< 430dp`; use a single-row horizontal `SingleChildScrollView` for status filter chips on `TeacherPickupPage` and `StaffTasksPage` (with non-duplicated teacher task cards and conditional hiding of blank `department` rows in `StaffTaskDetailCard`); parse plain `HH:mm` clock strings in `ParentHomeMapper` against Vietnam `todayKey` (`UTC+7`) and display truthful status-aligned subtitles in `ParentTodayStatusHero` when `present`/`absent` has no `checkInTime`.
- **Rationale**: Eliminates 2-line cramped titles in `AppBar`, prevents multi-row filter chips from consuming vertical viewport height, and resolves contradictory `"Có mặt"` + `"Hôm nay chưa có điểm danh."` messaging on Parent Home.
- **Alternatives considered**:
  - *Abbreviating classroom names in `AppBar`*: Rejected because full classroom titles (`Lớp Mầm 1`, `Lớp Chồi 2`) are operationally significant.

## 5. Onboarding Intro Tactile Pill Controls (`Bỏ qua` & `Tiếp tục` / `Bắt đầu`)

- **Decision**: Implement `OnboardingSkipPillButton` as a `36dp` frosted-glass capsule centered inside a `>= 48x48dp` interactive hit box (`AnimatedOpacity` + `IgnorePointer` + `ExcludeSemantics` on final slide 3), replace the dark bottom gradient overlay with a compact frosted 3-dot indicator pill, and style `OnboardingGreenPillButton` with a `2.5dp` crisp white sticker border, 3D emerald tactile press shadow (`#2E7D32`), and circular trailing `Icons.arrow_forward_rounded` badge.
- **Rationale**: Matches the `StickerText` white-rimmed preschool illustration art direction on slides 1–3, protects the bottom floral illustration from muddy dark shading, satisfies `>= 48dp` touch target accessibility, and removes the redundant `"Bỏ qua"` choice on the final `"Bắt đầu"` slide.
- **Alternatives considered**:
  - *Plain text `"Bỏ qua"` button without frosted backing*: Poor contrast over bright cloud/sky illustrations.
