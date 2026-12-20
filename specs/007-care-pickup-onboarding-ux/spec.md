# Feature Specification: Preschool Daily Care, Pickup Handover Readability & Onboarding UX Upgrade

**Feature Branch**: `developer` (`007-care-pickup-onboarding-ux`)

**Created**: 2026-12-19

**Status**: Approved

**Input**: User description: "Thiết kế chuẩn lại phần chăm sóc hằng ngày của giáo viên (mobile & web), kiểm tra ngôn từ và bố cục để hạn chế xuống dòng vụn (tên học sinh, người đón, các bước đối chiếu trong xác nhận đón trả, hồ sơ, điểm danh, nhiệm vụ, trang chủ phụ huynh), sửa nút Bỏ qua / Tiếp tục / Bắt đầu ở màn giới thiệu đầu tiên, và hoàn thiện theo đúng quy trình Spec Kit."

## Clarifications

### Session 2026-12-19

- No blocking user questions required: all business, safety, role-access, school-timezone, and viewport readability rules were deterministically verified against the active project constitution (`v2.0.0`), existing domain workflows, and direct user instructions during live device review.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Fast, Allergy-Safe Teacher Daily Care Logging (Priority: P1)

Preschool teachers caring for an active classroom need to record and publish the class's daily care log (meals, nap time, hygiene, health & emotions) plus private individual child notes in seconds without visual clutter, missed allergy alerts, or timezone mismatches between mobile and web workspaces.

**Why this priority**: Daily care logging happens during peak classroom supervision hours and directly touches child dietary/allergy safety and parent trust. Any hidden allergy name, confusing time input, or unsaved/duplicate submission creates immediate operational and child-safety risk.

**Independent Test**: Log in as a classroom teacher with enrolled children (including children with registered food allergies), select a class and date, apply a one-tap nap schedule preset, fill care summaries and an individual child note, preview the publication summary, and publish the log; verify both mobile and web workspaces show matching school-day records and complete allergy warnings.

**Acceptance Scenarios**:

1. **Given** a classroom has children with registered food allergies, **When** the teacher opens the Daily Care screen or the publication preview sheet, **Then** every affected child's full name and allergen detail is displayed completely without blank or dangling separators, even if the child record supplies only a primary full-name field.
2. **Given** a teacher is recording nap time for a preschool class, **When** the teacher taps a standard preschool nap preset (such as `11:30 – 14:00`, `12:00 – 14:00`, or `12:00 – 14:30`) or enters custom start and end times, **Then** the fields populate immediately, total nap duration is shown in hours and minutes, and invalid reverse ranges (wake time earlier than sleep time) are flagged before saving.
3. **Given** a classroom has more than 6 students, **When** the teacher searches for a child with or without Vietnamese diacritics in the student care section, **Then** matching children appear immediately with full single-line name readability, visible allergy badges, and one-tap access to private parent-only notes and individual daily reports.
4. **Given** a teacher opens past care history or reloads an already-recorded school day on mobile or web, **When** the saved log loads, **Then** existing domain entries and private student notes hydrate automatically using Vietnam school time (`UTC+7`) without overwriting unsaved edits in progress, and history cards indicate which of the four care domains were recorded.

---

### User Story 2 - Single-Line Name & Verification Readability in Child Pickup Handover (Priority: P1)

Teachers and security guards handing over young children at dismissal time need to read full Vietnamese child names, authorized picker identities, relationship labels, and mandatory safety verification checkboxes at a glance on standard smartphones without awkward word-by-word line breaks or exposed background navigation bars.

**Why this priority**: Dismissal handover is a safety-critical physical custody check performed while watching children at the classroom door or school gate. Broken multi-line names, truncated verification items, or mistranslated family relationships slow down verification and increase human-error risk.

**Independent Test**: Open the Teacher Child Pickup screen and Guard Pickup Confirmation dialogs on a compact `360dp`-wide phone and a `390–393dp` phone (as well as `320dp` width at `200%` text magnification), inspect roster cards with 4-to-5-word Vietnamese names, open the Handover Verification sheet and OTP Verification sheet, and complete a verified handover.

**Acceptance Scenarios**:

1. **Given** a classroom pickup roster contains children with 4-to-5-word Vietnamese names (e.g., 18–24 characters), **When** the teacher views the roster on a `360dp` or `393dp` smartphone at standard text size, **Then** each child's full name renders cleanly on a single full-width top row alongside quick communication/OTP actions, while the scheduled picker and primary handover button align cleanly on the secondary action row without orphan single-word line wraps.
2. **Given** a teacher or guard opens the handover verification sheet or OTP verification sheet, **When** the modal sheet appears, **Then** it overlays the entire screen including the bottom navigation bar, displays concise bilingual labels (such as 4-digit ID suffix, delegate phone number, and relationship), and keeps picker names and mandatory identity/vehicle verification checkboxes readable on a single line at standard phone widths.
3. **Given** an authorized pickup person has a specific family relationship record (including grandmother, grandfather, or general grandparent), **When** the relationship is displayed in student profiles or selected during child handover, **Then** the exact localized relationship title is preserved without mislabeling a grandmother or unspecified grandparent as grandfather.
4. **Given** a user sets OS text magnification up to `200%` on a `320dp`-wide screen, **When** viewing pickup roster tiles and verification sheets, **Then** action buttons and labels reflow cleanly into stacked full-width rows without clipping, overlapping, or shrinking text below the requested accessibility scale.

---

### User Story 3 - Scannable Operational Headers & Truthful Parent/Teacher Status Cards (Priority: P2)

Teachers switching classes or filtering daily tasks, staff viewing their account profile, and parents checking their child's morning attendance status need concise headers, single-row filter controls, and non-contradictory attendance timestamps across mobile screens.

**Why this priority**: Cramped two-line navigation bars, multi-row filter chips pushing content off-screen, empty metadata labels, or contradictory attendance messages ("Present" paired with "No attendance recorded today") erode daily usability and parent confidence.

**Independent Test**: Open Teacher Attendance, Teacher Tasks, Account Menu, and Parent Home on a `360dp–393dp` phone; verify single-line headers, single-row horizontal status filters, omitted blank department rows, single-line 4-word profile names, and accurate check-in time subtitles on Parent Home.

**Acceptance Scenarios**:

1. **Given** a teacher opens Class Attendance on a phone narrower than `430dp`, **When** a multi-classroom switcher is available, **Then** the page title remains on a single line in the top bar and the classroom selector renders in its own dedicated bar directly beneath the header without wrapping either title or class name into cramped vertical stacks.
2. **Given** a teacher views the Staff Tasks screen or opens a task detail sheet, **When** task status filters and task metadata render, **Then** status filters stay in a single horizontal scrollable row, each task appears only once without duplicate summary lists, and blank optional metadata (such as an unassigned department) is omitted rather than rendered with an empty value.
3. **Given** a child's attendance for today is recorded as Present or Absent—either with a full timestamp, a short `HH:mm` clock value, or without a check-in timestamp—**When** the parent views the Today Status card on Parent Home, **Then** the card displays the formatted check-in time when present or a consistent status confirmation when absent/untimed, and never displays "No attendance recorded today" alongside an active Present or Absent badge.
4. **Given** a parent or teacher with a 4-word Vietnamese display name opens the Account/Menu screen, **When** the profile summary card renders on a `360dp–393dp` smartphone, **Then** the full name fits on one clean line at standard text scaling while still wrapping gracefully at `200%` text scaling.

---

### User Story 4 - Cohesive, Accessible Onboarding Intro Controls (Priority: P2)

First-time users opening the app's 3-slide illustrated onboarding flow need visually cohesive, easy-to-tap "Skip", "Continue", and "Start" controls that harmonize with the artwork instead of darkening the bottom illustration or floating as disconnected plain text.

**Why this priority**: The onboarding slides are the very first visual impression of the school platform for parents and staff; awkward button proportions, low-contrast skip links, or redundant "Skip" controls on the final slide make the app feel unfinished.

**Independent Test**: Launch the app into the 3-slide onboarding flow, inspect slides 1, 2, and 3 on a smartphone, verify the top-right Skip pill and bottom Continue/Start pill touch targets (`>= 48dp`), press states, page indicator legibility, and verify Skip automatically hides on the final slide.

**Acceptance Scenarios**:

1. **Given** a user is on Onboarding Slide 1 or Slide 2, **When** the screen renders, **Then** a frosted-glass "Skip" capsule is clearly legible in the top-right corner with at least a `48x48dp` interactive touch area, a frosted 3-dot indicator capsule sits cleanly above the primary button without a dark gradient muddying the floral artwork, and the primary "Continue" button matches the white-rimmed sticker aesthetic with a balanced directional arrow badge.
2. **Given** a user advances to Onboarding Slide 3 (the final slide), **When** the primary call-to-action changes to "Start", **Then** the top-right "Skip" button smoothly hides and disables pointer/screen-reader focus so only one clear forward action remains.

---

### Edge Cases

- **Missing primary allergy name field**: When an allergy alert record omits a dedicated student-name field and provides only a general full-name field (or requires matching against the loaded classroom roster), the system MUST still display the child's full name and NEVER render a leading comma or blank subject.
- **Unverified or interrupted write operations**: If a network timeout or interrupted connection occurs while publishing a daily care log or confirming a child pickup handover, the system MUST lock further duplicate submissions or edits and prompt the user to reload and reconcile against server state rather than guessing success.
- **Cross-midnight stale pickup roster**: If a teacher leaves the pickup screen open past midnight in Vietnam school time (`UTC+7`), the roster MUST mark itself stale/read-only and block handover mutations until refreshed for the new school day.
- **Short clock strings vs full timestamps**: When attendance records supply check-in time as `HH:mm` (e.g., `07:35`) instead of a full date-time string, the parent home summary MUST parse and display `07:35` accurately relative to the active Vietnam school day.
- **Extreme accessibility magnification (`320dp` width at `200%` text scale)**: All horizontal filter bars, two-column pickup rows, onboarding pills, and care action headers MUST reflow or scroll horizontally without pixel overflow, clipped labels, or touch targets shrinking below `48dp`.
- **Missing picker portrait photo**: When an authorized picker has no uploaded portrait or the image fails to load over cellular data, the handover verification sheet MUST display a concise fallback prompt instructing staff to verify physical ID documents before confirming handover.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST allow classroom teachers to compose, preview, and publish daily classroom care logs covering four distinct care domains (Meals, Nap, Hygiene, Health & Emotion) plus per-student private notes for a selected assigned classroom and school date.
- **FR-002**: The system MUST display prominent, fail-closed dietary and allergy warnings on both the Daily Care workspace and the publication preview, resolving each affected child's full name without blank placeholders or dangling punctuation, and failing closed with an explicit error state if allergy safety data is malformed.
- **FR-003**: The system MUST provide one-tap preschool nap time presets alongside manual start/end time selection, automatically compute nap duration, and block saving when wake time precedes sleep time.
- **FR-004**: The system MUST isolate per-student care notes strictly to the targeted child so only that child's linked parents and authorized school staff can view the private note, and provide accent-insensitive student search when a classroom exceeds 6 students.
- **FR-005**: The web and mobile Daily Care workspaces MUST resolve default school dates strictly in Vietnam school time (`UTC+7`), hydrate previously saved daily care logs and private notes automatically when switching classroom or date without clobbering unsaved drafts, and indicate recorded care domains in history views.
- **FR-006**: On smartphones (`360dp`–`430dp` width at standard text scale), the Teacher Child Pickup roster MUST dedicate full top-row width to the child's avatar, full name, and quick contact/OTP action while placing scheduled picker details and the handover trigger on a structured secondary row so 4-to-5-word Vietnamese child names do not break into one-word lines.
- **FR-007**: All modal bottom sheets across child pickup, daily care preview/notes, guard confirmation, and task details MUST present above the root screen chrome so bottom navigation bars are never left exposed beneath an active modal sheet.
- **FR-008**: The Handover Verification and Guard Pickup Confirmation flows MUST display concise bilingual Vietnamese and English labels and compact control spacing so picker names and mandatory verification checkboxes (identity verified, vehicle/plate verified) remain readable on a single line on `360dp+` phones at standard text scale and block submission until required checks are completed.
- **FR-009**: The system MUST distinguish and accurately localize specific family relationship codes (`grandmother`, `grandfather`, `grandparent`, `mother`, `father`, `guardian`, `other`) across student profiles and pickup handover selection without collapsing distinct relationship records into an inaccurate gendered label.
- **FR-010**: On viewports narrower than `430dp`, the Teacher Class Attendance screen MUST separate the multi-classroom selector below the top navigation bar so both the screen title and classroom name remain legible on single lines.
- **FR-011**: The Teacher Staff Tasks workspace MUST display status filters in a single horizontal scrollable row, render a single non-duplicated task list with completion progress, and omit blank department metadata rows in task detail views.
- **FR-012**: The Parent Home Today Status summary MUST support both full date-time and `HH:mm` check-in time formats and MUST NOT display "no attendance recorded today" messaging when the child's daily attendance status is already recorded as Present or Absent.
- **FR-013**: The Account Profile summary card MUST size avatar and typography proportions so 4-word Vietnamese display names fit on a single line on `360dp+` smartphones at `100%` text scale while wrapping cleanly without ellipsis truncation at `200%` text scale.
- **FR-014**: The Onboarding Intro screen MUST provide a frosted-glass "Skip" pill (`>= 48x48dp` hit area) on non-final slides that automatically hides and disables interaction on the final slide, a clean frosted 3-dot page indicator without dark bottom-gradient overlay, and a white-rimmed tactile primary action pill ("Continue" / "Start").
- **FR-015**: Every interactive control across modified screens MUST maintain at least a `48x48dp` touch target, full screen-reader semantics, complete Vietnamese and English localization parity (`0` hardcoded user-facing strings), and zero layout overflow down to `320dp` width at `200%` OS text scaling.
- **FR-016**: All care publication and pickup handover write operations MUST prevent duplicate concurrent taps and enforce an explicit unknown-outcome reconciliation lock on ambiguous network/timeout failures without auto-retrying mutations or performing optimistic UI updates.

### Key Entities *(include if feature involves data)*

- **Classroom Daily Care Log**: Represents a classroom's daily care record for one Vietnam school date (`yyyy-MM-dd`), containing meal summary, nap start/end window, hygiene summary, health/emotion summary, publication state, and child-scoped private notes.
- **Classroom Allergy Alert Summary**: Represents active student food/medical allergies for a classroom, pairing each child's identifier and resolved full name with specific allergens and severity/dietary notes.
- **Child Pickup Roster Entry & Handover Verification**: Represents a child's daily dismissal state, scheduled pickup person, list of authorized pickup persons (with relationship, masked phone/ID suffix, and optional portrait), OTP verification status, and mandatory handover audit checks.
- **Parent Today Attendance Summary**: Represents a linked child's current-day attendance status (`present`, `absent`, or `unmarked`) and optional check-in clock time in school time (`UTC+7`).
- **Onboarding Slide State**: Represents the 3-step introductory walkthrough state (slide index, final-slide flag, skip availability, and completion persistence marker).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Teachers can select a nap preset, review classroom allergy warnings, preview, and publish a daily classroom care log in under 45 seconds with `100%` of registered allergy child names rendered completely (`0` blank or dangling-comma entries).
- **SC-002**: On standard `360dp` and `393dp` smartphone viewports at `100%` text scaling, `100%` of tested 4-word Vietnamese child names, account profile names, pickup verification checkboxes, attendance titles, and onboarding button labels render cleanly without orphan single-word line wraps or clipped characters.
- **SC-003**: Across extreme accessibility testing at `320dp` screen width with `200%` OS text magnification in both Vietnamese and English, `100%` of modified Daily Care, Pickup Handover, OTP, Attendance, Staff Tasks, Account, Parent Home, and Onboarding screens pass with `0` layout overflows and `>= 48dp` interactive touch targets.
- **SC-004**: `100%` of modal bottom sheets across pickup, care, guard, and task flows overlay the bottom navigation chrome cleanly, and `100%` of onboarding slides pass visual regression verification with `0.00%` unintended pixel drift against approved baselines.
- **SC-005**: `100%` of ambiguous network/timeout write scenarios on daily care publication and child pickup handover engage the reconciliation lock (`0` duplicate writes, `0` optimistic false-success states), and `100%` of repository quality and coverage gates pass without lowering any baseline threshold.

## Assumptions

- Existing server contracts for classroom daily care logs, allergy summaries, child pickup rosters, OTP handover verification, attendance summaries, and staff tasks remain authoritative; no backend schema or endpoint changes are introduced.
- The mobile application continues to serve the 7 supported school operational roles (`parent`, `teacher`, `principal`, `accountant`, `hr`, `chef`, `guard`) under a Light-first runtime theme while preserving dark-theme component compatibility in automated tests.
- Preschool attendance and daily operations resolve all business dates in Vietnam school time (`Asia/Ho_Chi_Minh`, `UTC+7`).
