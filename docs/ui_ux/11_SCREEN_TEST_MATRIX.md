# 11_SCREEN_TEST_MATRIX.md — Ma Trận Kiểm Thử Toàn Diện 69 Màn Hình & 7 Vai Trò

Chú giải trạng thái nghiệm thu trung thực:
- **`PASS`**: Đã chạy thực tế và vượt qua bài kiểm thử tự động (`Widget` / `Golden` / `A11y` / `Responsive` / `Simulator E2E`).
- **`SIM_PASS`**: Đã chạy thực tế trên máy ảo **`iPhone 17e` (iOS 26.5 Simulator)**.
- **`DEVICE_ONLY`**: Hạng mục phụ thuộc phần cứng vật lý (đo nhiệt/pin `--profile`, nghe loa TalkBack/VoiceOver ngoài thực địa).

---

## 1. Ma Trận Kiểm Thử Theo Nhóm Màn Hình (`SCR-01` .. `SCR-69`)

| Mã màn hình | Tên màn hình / Nhóm màn hình | Vai trò | Unit & BLoC | Widget & UI States | Light / Dark Theme | Responsive `320..840dp` & `200%` Chữ | Accessibility (`48dp`, Contrast, Semantics) | Simulator E2E (`iPhone 17e`) | Kết luận |
|---|---|---|---|---|---|---|---|---|---|
| `SCR-01` | `SplashPage` | Tất cả | `PASS` | `PASS` | `PASS` (Golden Sáng/Tối) | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-02` | `OnboardingPage` | Tất cả | `PASS` | `PASS` | `PASS` (3 Golden PNG) | `PASS` | `PASS` (Reduce Motion) | `SIM_PASS` | **`PASS`** |
| `SCR-03` | `LoginPage` | Tất cả | `PASS` | `PASS` | `PASS` (Golden Sáng/Tối) | `PASS` | `PASS` (Autofill + Reduce Motion fix) | `SIM_PASS` | **`PASS`** |
| `SCR-04` | `ChangePasswordPage` | 7 vai trò | `PASS` | `PASS` | `PASS` | `PASS` (`560dp` form) | `PASS` | `PASS` (Widget) | **`PASS`** |
| `SCR-05` | `UnsupportedRolePage` | Ngoài phạm vi | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-06` | `AccountPage` (Menu & Cài đặt) | 7 vai trò | `PASS` | `PASS` | `PASS` (Golden Sáng/Tối) | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-07..09` | `PrivacyPage`, `TermsPage`, `SupportPage` | Công khai & 7 vai trò | `PASS` | `PASS` | `PASS` | `PASS` (`640dp`) | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-10` | `BrandKitPage` | Tất cả | `PASS` | `PASS` | `PASS` (Gallery Golden) | `PASS` | `PASS` | `PASS` (Widget) | **`PASS`** |
| `SCR-11..12` | `PersonalProfilePage`, `PersonalProfileEditPage` | 7 vai trò | `PASS` | `PASS` | `PASS` | `PASS` (`560dp` form) | `PASS` (`AutofillGroup` + `Next`/`Done`) | `SIM_PASS` | **`PASS`** |
| `SCR-13` | `NotificationsPage` | 7 vai trò | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-14` | `ParentHomePage` | `parent` | `PASS` | `PASS` | `PASS` (Golden Sáng/Tối) | `PASS` | `PASS` (`header: true`) | `SIM_PASS` | **`PASS`** |
| `SCR-15` | `ParentCareBookPage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` (`320dp @ 200%`) | `PASS` (`LucianJellyTabs`) | `SIM_PASS` | **`PASS`** |
| `SCR-16..17` | `ParentPickupPage`, `CreatePickupPage` (+ QuickAdd Sheet) | `parent` | `PASS` | `PASS` | `PASS` | `PASS` (+ Keyboard `320dp`) | `PASS` (`AutofillHints` + `header`) | `SIM_PASS` | **`PASS`** |
| `SCR-18` | `ParentAttendancePage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-19` | `NutritionMenuPage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-20..21` | `StudentHealthPage` (`GrowthChartCard`), `StudentProfilePage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` (Bảng chữ `200%`) | `PASS` (`RepaintBoundary` + `header`) | `SIM_PASS` | **`PASS`** |
| `SCR-22..23` | `ParentLeaveRequestsPage`, `LeaveRequestFormPage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-24..25` | `TuitionListPage`, `TuitionDetailPage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` (`tabularFigures`) | `SIM_PASS` | **`PASS`** |
| `SCR-26..27` | `FeedbackListPage`, `FeedbackFormPage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` (`multiline` + `newline`) | `SIM_PASS` | **`PASS`** |
| `SCR-28..29` | `ProfileRequestsPage`, `ProfileRequestFormPage` | `parent` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-30` | `TeacherHomePage` | `teacher` | `PASS` | `PASS` | `PASS` (Golden Sáng/Tối) | `PASS` | `PASS` (`meetsGuideline`) | `SIM_PASS` | **`PASS`** |
| `SCR-31` | `TeacherAttendancePage` (`LucianLiveCapsule`) | `teacher` | `PASS` | `PASS` | `PASS` | `PASS` (`320..840dp`) | `PASS` (`expanded` + Reduce Motion fix) | `SIM_PASS` | **`PASS`** |
| `SCR-32` | `TeacherPickupPage` | `teacher` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-33..34` | `TeacherCarePage`, `TeacherCareHistoryPage` | `teacher` | `PASS` | `PASS` | `PASS` | `PASS` (+ Keyboard `320dp`) | `PASS` (`multiline` + `header`) | `SIM_PASS` | **`PASS`** |
| `SCR-35..36` | `ClassStudentsPage`, `StudentDetailPage` | `teacher` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-37` | `TeacherLeaveRequestsPage` | `teacher` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-38..40` | `ConversationsPage`, `ChatThreadPage`, `ChatContactsPage` | 7 vai trò | `PASS` | `PASS` | `PASS` | `PASS` (`320..840dp`) | `PASS` (`ChatComposer` label + `48dp` close) | `SIM_PASS` | **`PASS`** |
| `SCR-41..42` | `AnnouncementsPage`, `AnnouncementFormPage` | 7 vai trò / GV | `PASS` | `PASS` | `PASS` | `PASS` (`800×600` fold) | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-43` | `StaffTasksPage` | 6 vai trò NS | `PASS` | `PASS` | `PASS` | `PASS` (Cuộn ngang `200%`) | `PASS` (`LucianChecklistCard`) | `SIM_PASS` | **`PASS`** |
| `SCR-44..47` | `TimekeepingPage`, `SchedulePage`, `TimesheetsPage`, `InternalNoticesPage` | 6 vai trò NS | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` (Widget) | **`PASS`** |
| `SCR-48..50` | `PayrollPage`, `StaffLeaveListPage`, `StaffLeaveFormPage` | 6 vai trò NS | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` (Che `***` mặc định) | `PASS` (Widget) | **`PASS`** |
| `SCR-51..54` | `PrincipalHomePage`, `Approvals`, `Operations`, `Reports` | `principal` | `PASS` | `PASS` | `PASS` | `PASS` (`320..840dp`) | `PASS` (`LucianMorphBarChart`) | `SIM_PASS` | **`PASS`** |
| `SCR-55..57` | `ChefHomePage`, `ChefMenusPage`, `ChefInventorySafetyPage` | `chef` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-58..61` | `AccountantHomePage`, `Tuition`, `Expenses`, `Cashbook` | `accountant` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` (`LucianSlideConfirm` `48dp`) | `SIM_PASS` | **`PASS`** |
| `SCR-62..65` | `HrHomePage`, `Staffing`, `AttendanceBiometrics`, `PayrollComms` | `hr` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` | `SIM_PASS` | **`PASS`** |
| `SCR-66..69` | `GuardHomePage`, `GatePickup`, `VisitorsDeliveries`, `IncidentsHandover` | `guard` | `PASS` | `PASS` | `PASS` | `PASS` | `PASS` (`LucianSlideConfirm` WCAG `2.5.7`) | `SIM_PASS` | **`PASS`** |

---

## 2. Tổng Hợp Phạm Vi Bao Phủ Màn Hình

- **Tổng số màn hình kiểm kê:** `69 / 69` (`100%`)
- **Màn hình đạt kiểm thử tự động (Unit + Widget + Static Gates + Coverage Ratchets 28 Features):** `69 / 69` (`100%`)
- **Màn hình bị chặn không thể sửa code:** `0`
