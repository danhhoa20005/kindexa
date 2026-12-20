import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_alert_entities.dart';

/// Bộ ánh xạ nhãn chuẩn hóa (VI/EN theo `AppLocale`) dùng chung cho phân hệ Hiệu trưởng / Phó Hiệu trưởng.
///
/// Đảm bảo không rò rỉ enum thô từ API ra giao diện và đồng bộ từ vựng với Bảo vệ, HR & Kế toán.
abstract final class PrincipalApprovalLabels {
  /// Dịch loại đơn nghỉ phép nhân sự (`annual`, `sick`, `unpaid`, `maternity`, `personal`...).
  static String staffLeaveType(String raw) => switch (raw.toLowerCase().trim()) {
    'annual' => PureL10n.pPrinLeaveAnnual(),
    'sick' => PureL10n.pPrinLeaveSick(),
    'unpaid' => PureL10n.pPrinLeaveUnpaid(),
    'maternity' => PureL10n.pPrinLeaveMaternity(),
    'personal' => PureL10n.pPrinLeavePersonal(),
    'compensatory' => PureL10n.pPrinLeaveCompensatory(),
    _ => PureL10n.pPrinOther(),
  };

  /// Dịch nhóm chi vận hành (`utilities`, `rent`, `maintenance`, `supplies`, `marketing`, `other`...).
  static String operatingExpenseCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'utilities' => PureL10n.pPrinExpenseUtilities(),
    'rent' => PureL10n.pPrinExpenseRent(),
    'maintenance' => PureL10n.pPrinExpenseMaintenance(),
    'supplies' => PureL10n.pPrinExpenseSupplies(),
    'marketing' => PureL10n.pPrinExpenseMarketing(),
    'services' => PureL10n.pPrinExpenseServices(),
    'equipment' => PureL10n.pPrinCategoryEquipment(),
    'other' => PureL10n.pPrinExpenseOther(),
    _ => PureL10n.pPrinExpenseOther(),
  };

  /// Dịch nhóm đề xuất mua sắm (`food`/`ingredients`, `equipment`, `supplies`, `cleaning`, `other`...).
  static String procurementCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'food' || 'ingredients' => PureL10n.pPrinProcFood(),
    'equipment' => PureL10n.pPrinCategoryEquipment(),
    'supplies' => PureL10n.pPrinProcSupplies(),
    'cleaning' => PureL10n.pPrinProcCleaning(),
    'stationery' => PureL10n.pPrinProcStationery(),
    'toy' => PureL10n.pPrinProcToy(),
    'furniture' => PureL10n.pPrinProcFurniture(),
    'it' => PureL10n.pPrinProcIt(),
    'other' => PureL10n.pPrinOther(),
    _ => PureL10n.pPrinOther(),
  };

  /// Dịch loại đề xuất nhà bếp.
  static String kitchenRequestType(String raw) => switch (raw.toLowerCase().trim()) {
    'ingredient_purchase' => PureL10n.pPrinKitchenIngredientPurchase(),
    'equipment_repair' => PureL10n.pPrinKitchenEquipmentRepair(),
    'equipment_new' => PureL10n.pPrinKitchenEquipmentNew(),
    'special_diet' => PureL10n.pPrinKitchenSpecialDiet(),
    'cleaning_supplies' => PureL10n.pPrinKitchenCleaningSupplies(),
    _ => PureL10n.pPrinKitchenOther(),
  };

  /// Dịch danh mục sự cố an ninh khớp 100% với phân hệ Bảo vệ (`guard_ops`).
  static String securityIncidentCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'unauthorized_person' => PureL10n.pPrinIncidentUnauthorized(),
    'invalid_picker' => PureL10n.pPrinIncidentInvalidPicker(),
    'child_safety' => PureL10n.pPrinIncidentChildSafety(),
    'accident' => PureL10n.pPrinIncidentAccident(),
    'lost_property' => PureL10n.pPrinIncidentLostProperty(),
    'equipment' => PureL10n.pPrinIncidentEquipment(),
    'fire' => PureL10n.pPrinIncidentFire(),
    'traffic' => PureL10n.pPrinIncidentTraffic(),
    'other' => PureL10n.pPrinIncidentOther(),
    _ => PureL10n.pPrinIncidentOther(),
  };

  /// Dịch trạng thái sự cố an ninh (`open`, `in_progress`, `handed_over`, `closed`).
  static (String, StatusTone) securityIncidentStatus(String raw) => switch (raw.toLowerCase().trim()) {
    'open' => (PureL10n.pPrinIncidentStatusOpen(), StatusTone.warning),
    'in_progress' => (PureL10n.pPrinIncidentStatusInProgress(), StatusTone.info),
    'handed_over' => (PureL10n.pPrinIncidentStatusHandedOver(), StatusTone.primary),
    'closed' => (PureL10n.pPrinIncidentStatusClosed(), StatusTone.success),
    _ => (PureL10n.pPrinStatusUnknown(), StatusTone.neutral),
  };

  /// Nhãn trạng thái bảng lương đồng bộ giữa HR, Kế toán và Hiệu trưởng.
  static String payrollStatus(String raw) => switch (raw.toLowerCase().trim()) {
    'draft' => PureL10n.pPrinPayrollDraft(),
    'reviewed' => PureL10n.pPrinPayrollReviewed(),
    'confirmed' => PureL10n.pPrinPayrollConfirmed(),
    'paid' => PureL10n.pPrinPayrollPaid(),
    _ => PureL10n.pPrinStatusUnknown(),
  };

  /// Dịch loại đơn điều chỉnh / bổ sung chấm công.
  static String adjustmentType(String raw) => switch (raw.toUpperCase().trim()) {
    'MISSING_CHECK_IN' => PureL10n.pPrinAdjMissingCheckIn(),
    'MISSING_CHECK_OUT' => PureL10n.pPrinAdjMissingCheckOut(),
    'LATE_CHECK_IN' => PureL10n.pPrinAdjLateCheckIn(),
    'EARLY_CHECK_OUT' => PureL10n.pPrinAdjEarlyCheckOut(),
    'MANUAL_ADJUSTMENT' => PureL10n.pPrinAdjManual(),
    _ => PureL10n.pPrinAdjManual(),
  };

  /// Dịch mức ưu tiên / độ khẩn (`low`, `normal`, `medium`, `high`, `urgent`, `critical`).
  static (String, StatusTone) priorityBadge(String raw) => switch (raw.toLowerCase().trim()) {
    'critical' || 'urgent' => (PureL10n.pPrinPriorityUrgent(), StatusTone.danger),
    'high' => (PureL10n.pPrinPriorityHigh(), StatusTone.warning),
    'low' => (PureL10n.pPrinPriorityLow(), StatusTone.neutral),
    _ => (PureL10n.pPrinPriorityNormal(), StatusTone.info),
  };

  /// Dịch thứ trong tuần cho thực đơn.
  static String dayOfWeek(String raw) => switch (raw.toLowerCase().trim()) {
    'monday' => PureL10n.pPrinDayMon(),
    'tuesday' => PureL10n.pPrinDayTue(),
    'wednesday' => PureL10n.pPrinDayWed(),
    'thursday' => PureL10n.pPrinDayThu(),
    'friday' => PureL10n.pPrinDayFri(),
    'saturday' => PureL10n.pPrinDaySat(),
    'sunday' => PureL10n.pPrinDaySun(),
    _ => raw,
  };

  /// Dịch buổi ăn / loại bữa.
  static String mealType(String raw) => switch (raw.toLowerCase().trim()) {
    'breakfast' => PureL10n.pPrinMealBreakfast(),
    'morning_snack' || 'morningsnack' => PureL10n.pPrinMealMorningSnack(),
    'lunch' => PureL10n.pPrinMealLunch(),
    'afternoon_snack' || 'afternoonsnack' => PureL10n.pPrinMealAfternoonSnack(),
    _ => raw,
  };

  /// Dịch tên vai trò hiển thị trong chỉ đạo nội bộ và nhật ký.
  static String roleLabel(String raw) => switch (raw.toLowerCase().trim()) {
    'principal' => PureL10n.pPrinRolePrincipal(),
    'vice_principal' => PureL10n.pPrinRoleVicePrincipal(),
    'teacher' => PureL10n.pPrinRoleTeacher(),
    'chef' || 'kitchen' => PureL10n.pPrinRoleKitchen(),
    'accountant' => PureL10n.pPrinRoleAccountant(),
    'hr' => PureL10n.pPrinRoleHr(),
    'guard' || 'security' => PureL10n.pPrinRoleGuard(),
    'admin' => PureL10n.pPrinRoleAdmin(),
    'system' => PureL10n.pPrinRoleSystem(),
    _ => raw,
  };

  /// Dịch phân loại nhật ký kiểm toán HR.
  static String auditCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'leave' || 'requests' => PureL10n.pPrinAuditLeave(),
    'payroll' => PureL10n.pPrinAuditPayroll(),
    'timekeeping' || 'attendance' => PureL10n.pPrinAuditTimekeeping(),
    'profile' => PureL10n.pHrAuditCatProfile(),
    'staffing' || 'handover' => PureL10n.pHrAuditCatStaffing(),
    'accounts' || 'credentials' => PureL10n.pHrAuditCatAccounts(),
    'internal' || 'announcement' => PureL10n.pHrAuditCatInternal(),
    'employee' || 'staff' || 'hr' || 'recruitment' || 'development' => PureL10n.pPrinRoleHr(),
    'contract' => PureL10n.pPrinAuditContract(),
    'shift' => PureL10n.pPrinAuditShift(),
    'security' => PureL10n.pPrinAuditSecurity(),
    'system' || 'audit' || 'reports' => PureL10n.pHrAuditCatAudit(),
    '' => PureL10n.pPrinOther(),
    _ => raw,
  };

  /// Dịch nguồn thao tác nhật ký kiểm toán HR.
  static String auditSource(String raw) => switch (raw.toLowerCase().trim()) {
    '' || 'system' => PureL10n.pPrinRoleSystem(),
    'access' || 'accounts' => PureL10n.pHrAuditSrcAccounts(),
    'security' => PureL10n.pHrAuditSrcSecurity(),
    'payroll' => PureL10n.pHrAuditSrcPayroll(),
    'timekeeping' => PureL10n.pPrinAuditTimekeeping(),
    'employee_history' => PureL10n.pHrAuditSrcEmpHistory(),
    'staffing' => PureL10n.pHrAuditSrcStaffing(),
    'internal' => PureL10n.pHrAuditSrcInternal(),
    'leave' => PureL10n.pPrinAuditLeave(),
    'mobile' => PureL10n.pPrinAuditSrcMobile(),
    'web' => PureL10n.pPrinAuditSrcWeb(),
    'api' => PureL10n.pPrinAuditSrcApi(),
    'cron' || 'scheduler' => PureL10n.pPrinAuditSrcCron(),
    'device' => PureL10n.pPrinAuditSrcDevice(),
    _ => raw,
  };

  /// Dịch mã hành động kiểm toán HR sang nhãn bản địa hóa gọn rõ.
  static String auditAction(String raw) {
    final normalized = raw.trim();
    return switch (normalized.toUpperCase()) {
      'EMPLOYEE_CREATED' => PureL10n.pHrHistCreatedTitle(),
      'EMPLOYEE_UPDATED' => PureL10n.pHrHistUpdatedTitle(),
      'EMPLOYEE_RESIGNED' => PureL10n.pHrHistResignedTitle(),
      'READ' => PureL10n.pHrAuditOpRead(),
      'CHANGE' => PureL10n.pHrAuditOpChange(),
      'EXPORT' => PureL10n.pHrAuditOpExport(),
      'BLOCKED' => PureL10n.pHrAuditOpBlocked(),
      _ =>
        RegExp(r'^[A-Z0-9_]+$').hasMatch(normalized) && normalized.contains('_')
            ? normalized
                  .toLowerCase()
                  .split('_')
                  .where((w) => w.isNotEmpty)
                  .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
                  .join(' ')
            : (normalized.isEmpty ? PureL10n.pHrHistDefaultTitle() : normalized),
    };
  }

  /// Dịch loại quyết định trong lịch sử phê duyệt (`PR12`).
  static String decisionType(String raw) => switch (raw.toLowerCase().trim()) {
    'payroll' => PureL10n.pPrinDecisionPayroll(),
    'leave' => PureL10n.pPrinAuditLeave(),
    'expense' => PureL10n.pPrinDecisionExpense(),
    'refund' => PureL10n.pPrinDecisionRefund(),
    'profile' => PureL10n.pPrinDecisionProfile(),
    'recruitment' => PureL10n.pPrinRoleHr(),
    _ => PureL10n.pPrinOther(),
  };

  /// Dịch tên trường hồ sơ học sinh khi phụ huynh đề nghị cập nhật.
  static String profileField(String raw) => switch (raw.trim()) {
    'fullName' => PureL10n.pPrinFieldFullName(),
    'birthDate' => PureL10n.pPrinFieldBirthDate(),
    'gender' => PureL10n.pPrinFieldGender(),
    'address' => PureL10n.pPrinFieldAddress(),
    'allergies' => PureL10n.pPrinFieldAllergies(),
    'disease' => PureL10n.pPrinFieldDisease(),
    'bloodType' => PureL10n.pPrinFieldBloodType(),
    'parentName' => PureL10n.pPrinFieldParentName(),
    'parentPhone' => PureL10n.pPrinFieldParentPhone(),
    'emergencyContact' => PureL10n.pPrinFieldEmergencyContact(),
    'authorizedPickups' => PureL10n.pPrinFieldAuthorizedPickups(),
    _ => raw,
  };

  /// Dịch loại báo cáo lưu trữ (`PR13`).
  static String reportType(String raw) => switch (raw.toLowerCase().trim()) {
    'finance' => PureL10n.pPrinReportFinance(),
    'attendance' => PureL10n.pPrinReportAttendance(),
    'academic' => PureL10n.pPrinReportAcademic(),
    'student' => PureL10n.pPrinReportStudent(),
    'hr' => PureL10n.pPrinRoleHr(),
    'class' => PureL10n.pPrinReportClass(),
    _ => PureL10n.pPrinReportGeneral(),
  };

  /// Dịch loại thông báo nội bộ (`PR15`).
  static String directiveCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'directive' => PureL10n.pPrinDirDirective(),
    'meeting' => PureL10n.pPrinDirMeeting(),
    'shift' => PureL10n.pPrinAuditShift(),
    _ => PureL10n.pPrinDirGeneral(),
  };

  static final RegExp _rawParenRolePattern = RegExp(
    r'\(\s*(ACCOUNTANT|CHIEF_ACCOUNTANT|CHEF|HEAD_CHEF|KITCHEN_HELPER|GUARD|SECURITY|TEACHER|HEAD_TEACHER|ASSISTANT_TEACHER|HR|OFFICE_ADMIN|PRINCIPAL|VICE_PRINCIPAL|GENERAL_SUPERVISOR|ADMIN|CAMPUS_ADMIN|NURSE|DRIVER|CLEANER|MAINTENANCE)\s*\)',
    caseSensitive: false,
  );

  static final RegExp _bareAgeRangePattern = RegExp(r'^\d+\s*[-–]\s*\d+$');

  /// Chuẩn hóa dòng tiêu đề cảnh báo quá hạn: dịch mã vai trò tiếng Anh trong ngoặc `(ACCOUNTANT)` -> `(Kế toán)`
  /// và khử tiền tố lặp kiểu `"Nghỉ phép: Đơn nghỉ phép: ..."`.
  static String overdueHeadline(OverdueAlertItem item) {
    final labels = PreschoolEnums.staffPositionLabels;
    String localizeRoles(String input) => input.replaceAllMapped(_rawParenRolePattern, (match) {
      final code = match.group(1)!.toLowerCase().trim();
      final localized = labels[code];
      return localized != null ? '($localized)' : match.group(0)!;
    });

    final cleanType = localizeRoles(item.typeLabel.trim());
    final cleanTitle = localizeRoles(item.title.trim());
    if (cleanType.isEmpty) return cleanTitle;
    if (cleanTitle.isEmpty) return cleanType;
    final lowerType = cleanType.toLowerCase();
    final lowerTitle = cleanTitle.toLowerCase();
    final colonIndex = lowerTitle.indexOf(':');
    if (colonIndex > 0 && lowerTitle.substring(0, colonIndex).contains(lowerType)) {
      return cleanTitle;
    }
    return '$cleanType: $cleanTitle';
  }

  /// Định dạng nhóm tuổi lớp học: tự gắn hậu tố `"tuổi"` / `"yrs"` khi API trả dải số trần (`"3-4"`).
  static String ageGroupDisplay(String raw, String Function(String range) formatYears) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (_bareAgeRangePattern.hasMatch(trimmed)) {
      return formatYears(trimmed);
    }
    return trimmed;
  }

  /// Dịch trạng thái điểm danh chi tiết của học sinh (`PR08`).
  static (String, StatusTone) attendanceStatus(String raw) => switch (raw.toLowerCase().trim()) {
    'present' => (PureL10n.pPrinAttPresent(), StatusTone.success),
    'late' => (PureL10n.pPrinAttLate(), StatusTone.info),
    'absent_permission' => (PureL10n.pPrinAttExcused(), StatusTone.warning),
    'absent' => (PureL10n.pPrinAttUnexcused(), StatusTone.danger),
    _ => (PureL10n.pPrinAttUnmarked(), StatusTone.neutral),
  };
}
