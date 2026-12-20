/// Đường dẫn API tương đối dưới `/api/v1`, đã đối chiếu 100% SaaS router (`backend/src/saas/routes/school*.js`, nhánh `origin/Khoa`).
///
/// NOTE: Không thêm các route đã bị khóa 501/410 ở bản SaaS (`/hr/recruitment*`,
/// `/hr/personal-requests*`, `/timekeeping/overtime*`, `/finance/export/payroll`).
abstract final class ApiEndpoints {
  // ── Auth & personal profile ─────────────────────────────────────────────────
  static const login = '/auth/login';
  static const me = '/auth/me';
  static const meProfile = '/auth/me/profile';
  static const changePassword = '/auth/me/password';
  static const logout = '/auth/logout';
  static const publicMeta = '/multi-school/public-meta';
  static const systemCampuses = '/system/campuses';

  // ── Students & classrooms ───────────────────────────────────────────────────
  static const students = '/students';
  static String student(String id) => '/students/$id';
  static String studentStatus(String id) => '/students/$id/status';
  static String studentTransfer(String id) => '/students/$id/transfer';
  static String studentDailyReports(String id) => '/students/$id/daily-reports';
  static String studentTransferHistory(String id) => '/students/$id/transfer-history';
  static String studentGrowthRecords(String id) => '/students/$id/growth-records';
  static String studentGrowthRecordById(String id, String recordId) => '/students/$id/growth-records/$recordId';
  static String studentVaccinations(String id) => '/students/$id/vaccinations';
  static String studentVaccinationById(String id, String vaxId) => '/students/$id/vaccinations/$vaxId';
  static const classrooms = '/classrooms';
  static String classroom(String id) => '/classrooms/$id';
  static const classroomTeacherCandidates = '/classrooms/teacher-candidates';
  static String classroomHomeroomTeacher(String id) => '/classrooms/$id/homeroom-teacher';
  static const teacherContinuityOverview = '/teacher-continuity/overview';
  static const teacherContinuityReconcile = '/teacher-continuity/reconcile';

  // ── Attendance & leave ──────────────────────────────────────────────────────
  static const attendanceCheckIn = '/attendance/check-in';
  static String attendanceByStudent(String id) => '/attendance/student/$id';
  static String attendanceByClass(String id) => '/attendance/class/$id';
  static const attendanceBulk = '/attendance/bulk';
  static String attendance(String id) => '/attendance/$id';
  static const leaveRequests = '/attendance/leave-requests';
  static String leaveRequestReview(String id) => '/attendance/leave-requests/$id/review';
  static String leaveRequestCancel(String id) => '/attendance/leave-requests/$id/cancel';
  static const attendanceAbsenceReport = '/attendance/reports/absence';

  // ── Class communication ─────────────────────────────────────────────────────
  static const careReports = '/class-communication/care-reports';
  static const announcements = '/class-communication/announcements';

  // ── Pickups ─────────────────────────────────────────────────────────────────
  static const pickups = '/pickups';
  static const pickupClassrooms = '/pickups/classrooms';
  static const pickupStudentsSearch = '/pickups/students-search';
  static const pickupOtp = '/pickups/pickup-otp';
  static String pickupOtpVerify(String id) => '/pickups/pickup-otp/$id/verify';
  static String pickupRoster(String classroomId) => '/pickups/class-roster/$classroomId';
  static const directHandover = '/pickups/direct-handover';
  static String pickupConfirm(String id) => '/pickups/$id/confirm';
  static String pickupCancel(String id) => '/pickups/$id/cancel';
  static String pickupUndo(String id) => '/pickups/$id/undo-handover';

  // ── Nutrition / Kitchen ─────────────────────────────────────────────────────
  static const nutritionClassrooms = '/nutrition/classrooms';
  static const menus = '/nutrition/menus';
  static String menu(String id) => '/nutrition/menus/$id';
  static String menuSubmit(String id) => '/nutrition/menus/$id/submit';
  static String menuApprove(String id) => '/nutrition/menus/$id/approve';
  static String menuReturn(String id) => '/nutrition/menus/$id/return';
  static String menuArchive(String id) => '/nutrition/menus/$id/archive';
  static const menusClone = '/nutrition/menus/clone';
  static const menusCheckAllergies = '/nutrition/menus/check-allergies';
  static String dietaryAlerts(String classroomId) => '/nutrition/classrooms/$classroomId/dietary-alerts';
  static const nutritionDishes = '/nutrition/dishes';
  static String nutritionDish(String id) => '/nutrition/dishes/$id';
  static const nutritionIngredients = '/nutrition/ingredients';
  static String nutritionIngredient(String id) => '/nutrition/ingredients/$id';
  static const nutritionInventory = '/nutrition/inventory';
  static const nutritionInventoryImport = '/nutrition/inventory/import';
  static const nutritionInventoryExport = '/nutrition/inventory/export';
  static const nutritionInventoryDisposeExpired = '/nutrition/inventory/dispose-expired';
  static String nutritionInventoryDispose(String id) => '/nutrition/inventory/$id/dispose';
  static String nutritionInventoryReturn(String id) => '/nutrition/inventory/$id/return';
  static const nutritionInventoryAlerts = '/nutrition/inventory/alerts';
  static const nutritionInventoryTransactions = '/nutrition/inventory/transactions';
  static const nutritionProcurementDailyPlan = '/nutrition/procurement/daily-plan';
  static const nutritionProcurementReceiveBatch = '/nutrition/procurement/receive-batch';
  static const nutritionSuppliers = '/nutrition/suppliers';
  static String nutritionSupplier(String id) => '/nutrition/suppliers/$id';
  static const nutritionEquipment = '/nutrition/equipment';
  static String nutritionEquipmentMaintenance(String id) => '/nutrition/equipment/$id/maintenance';
  static const nutritionStaff = '/nutrition/staff';
  static const nutritionStaffSyncFromHr = '/nutrition/staff/sync-from-hr';
  static const nutritionFoodSamples = '/nutrition/food-samples';
  static const nutritionFoodSamplesBulkCreate = '/nutrition/food-samples/bulk-create';
  static const nutritionFoodSamplesBulkDispose = '/nutrition/food-samples/bulk-dispose';
  static String nutritionFoodSampleDispose(String id) => '/nutrition/food-samples/$id/dispose';
  static const nutritionFoodInspections = '/nutrition/food-inspections';
  static const nutritionSafetyDay = '/nutrition/safety/day';
  static String nutritionSafetyStep(String mealType, int step) => '/nutrition/safety/$mealType/steps/$step';
  static const nutritionMealCancellations = '/nutrition/meal-cancellations';
  static String nutritionMealCancellationById(String id) => '/nutrition/meal-cancellations/$id';
  static String nutritionMealCancellationReview(String id) => '/nutrition/meal-cancellations/$id/review';
  static const mealServingsDaily = '/nutrition/servings/daily';
  static const mealServingsOperations = '/nutrition/servings/operations';
  static String mealServingReportMorning(String classroomId) =>
      '/nutrition/servings/operations/$classroomId/report-morning';
  static String mealServingCooked(String classroomId) => '/nutrition/servings/operations/$classroomId/cooked';
  static String mealServingDelivered(String classroomId) => '/nutrition/servings/operations/$classroomId/delivered';
  static String mealServingReceived(String classroomId) => '/nutrition/servings/operations/$classroomId/received';
  static const mealServingsReconciliation = '/nutrition/servings/reconciliation';
  static const mealServingsReconciliationClose = '/nutrition/servings/reconciliation/close';
  static const nutritionFinancialsDaily = '/nutrition/financials/daily';
  static const nutritionRequests = '/nutrition/requests';
  static String nutritionRequestApprove(String id) => '/nutrition/requests/$id/approve';

  // ── Procurement ─────────────────────────────────────────────────────────────
  static const procurementItems = '/procurement/items';
  static const procurementRequests = '/procurement/requests';
  static String procurementRequestApprove(String id) => '/procurement/requests/$id/approve';
  static const procurementSuppliers = '/procurement/suppliers';
  static const procurementOrders = '/procurement/orders';
  static String procurementOrderStatus(String id) => '/procurement/orders/$id/status';

  // ── Finance & Accounting ────────────────────────────────────────────────────
  static const financeClassrooms = '/finance/classrooms';
  static const financeProcurementOverview = '/finance/procurement-overview';
  static const feeSchedules = '/finance/fee-schedules';
  static String feeSchedule(String id) => '/finance/fee-schedules/$id';
  static const financeTuition = '/finance/tuition';
  static const financeTuitionBulk = '/finance/tuition/bulk';
  static const financeTuitionBulkPreview = '/finance/tuition/bulk/preview';
  static String tuitionByStudent(String studentId) => '/finance/tuition/student/$studentId';
  static String tuitionByClass(String classroomId) => '/finance/tuition/class/$classroomId';
  static String tuitionCancel(String id) => '/finance/tuition/cancel/$id';
  static String invoiceAdjustments(String invoiceId) => '/finance/tuition/$invoiceId/adjustments';
  static const financeInvoices = '/finance/invoices';
  static const financeDebts = '/finance/debts';
  static const financeDebtsRemind = '/finance/debts/remind';
  static const financePayment = '/finance/payment';
  static String paymentsByInvoice(String invoiceId) => '/finance/payment/invoice/$invoiceId';
  static String receipt(String paymentId) => '/finance/receipt/$paymentId';
  static const financeExpenseOrders = '/finance/expense-orders';
  static const financeExpenses = '/finance/expenses';
  static const operatingExpenseRequests = '/finance/operating-expense-requests';
  static String operatingExpenseRequestReview(String id) => '/finance/operating-expense-requests/$id/review';
  static const operatingExpenses = '/finance/operating-expenses';
  static const financeCashbook = '/finance/cashbook';
  static const financeCashbookReconciliation = '/finance/cashbook/reconciliation';
  static String accountingPeriod(String month) => '/finance/accounting-period/$month';
  static String accountingPeriodClose(String month) => '/finance/accounting-period/$month/close';
  static String accountingPeriodReopen(String month) => '/finance/accounting-period/$month/reopen';
  static const refundRequests = '/finance/refund-requests';
  static String refundRequestReview(String id) => '/finance/refund-requests/$id/review';
  static String refundRequestPay(String id) => '/finance/refund-requests/$id/pay';

  // ── Chat (parent & teacher ONLY) ────────────────────────────────────────────
  static const chatContacts = '/chat/contacts';
  static const chatUnread = '/chat/unread';
  static const conversations = '/chat/conversations';
  static String conversation(String id) => '/chat/conversations/$id';
  static String conversationMessages(String id) => '/chat/conversations/$id/messages';
  static String conversationMessage(String id, String messageId) => '/chat/conversations/$id/messages/$messageId';
  static String conversationRead(String id) => '/chat/conversations/$id/read';
  static String conversationArchive(String id) => '/chat/conversations/$id/archive';
  static const chatReports = '/chat/reports';
  static const chatBlocks = '/chat/blocks';
  static String chatBlockByUser(String userId) => '/chat/blocks/${Uri.encodeComponent(userId.trim())}';

  // ── Notifications, Push Device Binding, Feedback & Profile Requests ─────────
  static const notifications = '/notifications';
  static const notificationsReadAll = '/notifications/read-all';
  static String notificationRead(String id) => '/notifications/$id/read';
  static const pushDeviceCurrent = '/push/devices/current';
  static String pushDeviceById(String bindingId) => '/push/devices/${Uri.encodeComponent(bindingId.trim())}';
  static const parentFeedback = '/parent-feedback';
  static String parentFeedbackRespond(String id) => '/parent-feedback/$id/respond';
  static const profileChangeRequests = '/student-profile-change-requests';
  static String profileChangeRequestReview(String id) => '/student-profile-change-requests/$id/review';

  // ── Reports & Principal Operations ──────────────────────────────────────────
  static const dashboard = '/reports/dashboard';
  static const executiveSummary = '/reports/executive-summary';
  static const principalWork = '/reports/principal-work';
  static const principalDecisions = '/reports/principal-decisions';
  static const principalAlerts = '/reports/principal-alerts';
  static const classQualityReport = '/reports/class-quality';
  static const principalTasks = '/reports/principal-tasks';
  static const principalTasksStaff = '/reports/principal-tasks/staff';
  static String principalTaskStatus(String id) => '/reports/principal-tasks/$id/status';
  static const accountingSummary = '/reports/accounting-summary';
  static const financeReport = '/reports/finance';
  static const reports = '/reports';
  static String report(String id) => '/reports/$id';
  static String reportPublish(String id) => '/reports/publish/$id';
  static String classReport(String classroomId) => '/reports/class/$classroomId';

  // ── Timekeeping & Biometrics ────────────────────────────────────────────────
  static const myTimekeeping = '/timekeeping/me';
  static const myTimesheetCalendar = '/timekeeping/timesheet/me';
  static const monthlyTimesheet = '/timekeeping/timesheet/monthly';
  static const payrollSalaryConfigs = '/timekeeping/payroll-salary-configs';
  static String payrollSalaryConfigByEmployee(String employeeId) => '/timekeeping/payroll-salary-configs/$employeeId';
  static String studentAttendanceCard(String studentId) => '/timekeeping/student-cards/$studentId';
  static const timekeepingCheckIn = '/timekeeping/check-in';
  static const timekeepingDaily = '/timekeeping/daily';
  static const timekeepingCorrections = '/timekeeping/corrections';
  static const timekeepingCorrectionsPending = '/timekeeping/corrections/pending';
  static String timekeepingCorrectionApprove(String id) => '/timekeeping/corrections/$id/approve';
  static String timekeepingCorrectionReject(String id) => '/timekeeping/corrections/$id/reject';
  static const timekeepingAdjustments = '/timekeeping/adjustments';
  static String timekeepingAdjustmentById(String id) => '/timekeeping/adjustments/$id';
  static String timekeepingAdjustmentSubmit(String id) => '/timekeeping/adjustments/$id/submit';
  static String timekeepingAdjustmentCancel(String id) => '/timekeeping/adjustments/$id/cancel';
  static String timekeepingRecalculate(String date) => '/timekeeping/recalculate/$date';
  static const timekeepingLiveEvents = '/timekeeping/live-events';
  static const biometricOverview = '/timekeeping/biometric-overview';
  static const timekeepingDevices = '/timekeeping/devices';
  static const timekeepingDevicesUnmapped = '/timekeeping/devices-unmapped';
  static String devicePersonMappings(String deviceId) => '/timekeeping/devices/$deviceId/person-mappings';
  static String devicePersonMapping(String deviceId, String mappingId) =>
      '/timekeeping/devices/$deviceId/person-mappings/$mappingId';

  // ── HR, Payroll, Internal Comms & Staff Accounts ────────────────────────────
  static const systemAccounts = '/system/accounts';
  static String systemAccount(String id) => '/system/accounts/$id';
  static String systemAccountRole(String id) => '/system/accounts/$id/role';
  static const hrDepartments = '/hr/departments';
  static const hrStaffAccounts = '/hr/staff-accounts';
  static const hrStaffAccountsSync = '/hr/staff-accounts/sync';
  static const hrEmployees = '/hr/employees';
  static String hrEmployee(String id) => '/hr/employees/$id';
  static String hrEmployeeHistory(String id) => '/hr/employees/$id/history';
  static const hrEmployeesMergeDuplicates = '/hr/employees/merge-duplicates';
  static const hrStaffing = '/hr/staffing';
  static const hrStaffingTimetable = '/hr/staffing/timetable';
  static String hrStaffingClassroom(String id) => '/hr/staffing/classrooms/$id';
  static const hrStaffingShifts = '/hr/staffing/shifts';
  static String hrStaffingShift(String id) => '/hr/staffing/shifts/$id';
  static const hrStaffingReplacements = '/hr/staffing/replacements';
  static String hrStaffingReplacement(String id) => '/hr/staffing/replacements/$id';
  static const myStaffing = '/hr/my-staffing';
  static const myPayroll = '/hr/my-payroll';
  static const hrPayroll = '/hr/payroll';
  static const hrPayrollExport = '/hr/payroll/export';
  static const hrPayrollGenerate = '/hr/payroll/generate';
  static String hrPayrollAdjustments(String id) => '/hr/payroll/$id/adjustments';
  static String hrPayrollStatus(String id) => '/hr/payroll/$id/status';
  static String hrPayrollReopen(String id) => '/hr/payroll/$id/reopen';
  static const staffLeaveRequests = '/hr/leave-requests';
  static const staffLeaveRequestsOverview = '/hr/leave-requests/overview';
  static String staffLeaveRequestReview(String id) => '/hr/leave-requests/$id/review';
  static const myStaffLeaveRequests = '/hr/my-leave-requests';
  static const hrInternal = '/hr/internal';
  static const hrInternalAnnouncements = '/hr/internal/announcements';
  static String hrInternalAnnouncementReceipts(String id) => '/hr/internal/announcements/$id/receipts';
  static const hrInternalTimesheets = '/hr/internal/timesheets';
  static const myInternalAnnouncements = '/hr/internal/my-announcements';
  static const myTimesheets = '/hr/internal/my-timesheets';
  static String timesheetRespond(String id) => '/hr/internal/timesheets/$id/respond';
  static const hrAudit = '/hr/audit';
  static const hrAuditOptions = '/hr/audit/options';
  static String hrAuditDetail(String source, String id) => '/hr/audit/$source/$id';

  // ── Guard & Gate Operations ─────────────────────────────────────────────────
  static const guardDashboard = '/guard/dashboard';
  static const guardStatus = '/guard/status';
  static const guardStudents = '/guard/students';
  static const guardGateEvents = '/guard/gate-events';
  static const guardVisitors = '/guard/visitors';
  static String guardVisitorCheckOut(String id) => '/guard/visitors/$id/check-out';
  static const guardIncidents = '/guard/incidents';
  static String guardIncident(String id) => '/guard/incidents/$id';
  static String guardIncidentAcknowledge(String id) => '/guard/incidents/$id/acknowledge';
  static String guardIncidentInstruction(String id) => '/guard/incidents/$id/management-instruction';
  static const guardHandovers = '/guard/handovers';
  static const guardReceivers = '/guard/receivers';
  static String guardHandoverAccept(String id) => '/guard/handovers/$id/accept';
  static const guardQrResolve = '/guard/qr/resolve';
  static const guardPickupOtp = '/guard/pickup-otp';
  static String guardPickupOtpVerify(String id) => '/guard/pickup-otp/$id/verify';
  static const guardDeliveries = '/guard/deliveries';
  static const guardDeliveriesExpectedOrders = '/guard/deliveries/expected-orders';
  static String guardDeliveryCheckOut(String id) => '/guard/deliveries/$id/check-out';
  static const guardEmergencyMode = '/guard/emergency-mode';
  static String guardEmergencyModeResolve(String id) => '/guard/emergency-mode/$id/resolve';
  static const guardReports = '/guard/reports';
}
