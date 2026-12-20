import 'package:flutter/material.dart';

import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/pure_l10n.dart';

/// Các hàm ánh xạ nhãn bản địa hóa, icon và tông màu chuẩn cho trạng thái tài chính & bảng lương.
abstract final class AccountingStatusHelpers {
  static (String, StatusTone, IconData) payrollStatus(String status) => switch (status) {
    'draft' => (PureL10n.pAcctStatusDraft(), StatusTone.neutral, Icons.edit_note_rounded),
    'reviewed' => (PureL10n.pAcctStatusReviewed(), StatusTone.warning, Icons.hourglass_top_rounded),
    'confirmed' => (PureL10n.pAcctStatusConfirmed(), StatusTone.info, Icons.verified_outlined),
    'paid' => (PureL10n.pAcctStatusPaid(), StatusTone.success, Icons.check_circle_outline_rounded),
    _ => (PureL10n.pAcctStatusUnknown(), StatusTone.neutral, Icons.help_outline_rounded),
  };

  static (String, StatusTone, IconData) requestStatus(String status) => switch (status) {
    'pending' => (PureL10n.pAcctStatusPending(), StatusTone.warning, Icons.hourglass_top_rounded),
    'approved' => (PureL10n.pAcctStatusApprovedWaiting(), StatusTone.info, Icons.verified_outlined),
    'paid' => (PureL10n.pAcctStatusPaid(), StatusTone.success, Icons.check_circle_outline_rounded),
    'rejected' => (PureL10n.pAcctStatusRejected(), StatusTone.danger, Icons.block_rounded),
    _ => (PureL10n.pAcctStatusUnknown(), StatusTone.neutral, Icons.help_outline_rounded),
  };

  static (String, StatusTone, IconData) reconciliationStatus(String status) => switch (status) {
    'matched' => (PureL10n.pAcctReconMatched(), StatusTone.success, Icons.check_circle_outline_rounded),
    'difference' => (PureL10n.pAcctReconDifference(), StatusTone.danger, Icons.warning_amber_rounded),
    'stale' => (PureL10n.pAcctReconStale(), StatusTone.warning, Icons.sync_problem_rounded),
    'needs_review' => (PureL10n.pAcctReconNeedsReview(), StatusTone.warning, Icons.fact_check_outlined),
    _ => (PureL10n.pAcctReconNotRecorded(), StatusTone.neutral, Icons.radio_button_unchecked_rounded),
  };

  static String paymentMethodLabel(String method) => switch (method) {
    'cash' => PureL10n.pAcctMethodCash(),
    'bank_transfer' => PureL10n.pAcctMethodBankTransfer(),
    'ewallet' => PureL10n.pAcctMethodEwallet(),
    _ => PureL10n.pAcctMethodOther(),
  };

  static String operatingCategoryLabel(String category) => switch (category) {
    'utilities' => PureL10n.pAcctOpCatUtilities(),
    'rent' => PureL10n.pAcctOpCatRent(),
    'maintenance' => PureL10n.pAcctOpCatMaintenance(),
    'services' => PureL10n.pAcctOpCatServices(),
    _ => PureL10n.pAcctOpCatOther(),
  };

  static String cashbookSourceLabel(String source) => switch (source) {
    'tuition' => PureL10n.pAcctCashSourceTuition(),
    'tuition_refund' => PureL10n.pAcctSourceRefund(),
    'purchase' => PureL10n.pAcctCashSourcePurchase(),
    'operating' => PureL10n.pAcctCashSourceOperating(),
    'payroll' => PureL10n.pAcctCashSourcePayroll(),
    _ => PureL10n.pAcctCashSourceOther(),
  };

  static (String, StatusTone, IconData) adjustmentType(String type) => switch (type) {
    'discount' => (PureL10n.pAcctAdjDiscount(), StatusTone.success, Icons.discount_outlined),
    'surcharge' => (PureL10n.pAcctAdjSurcharge(), StatusTone.warning, Icons.add_circle_outline_rounded),
    'refund' => (PureL10n.pAcctAdjRefund(), StatusTone.danger, Icons.currency_exchange_rounded),
    _ => (PureL10n.pAcctAdjOther(), StatusTone.info, Icons.tune_rounded),
  };

  static String reportTypeLabel(String type) => switch (type) {
    'finance' => PureL10n.pAcctReportFinance(),
    'hr' => PureL10n.pAcctReportHr(),
    'attendance' => PureL10n.pAcctReportAttendance(),
    'student' => PureL10n.pAcctReportStudent(),
    'class' => PureL10n.pAcctReportClass(),
    _ => type,
  };

  static String reportPeriodLabel(String period) => switch (period) {
    'daily' => PureL10n.pAcctReportDaily(),
    'weekly' => PureL10n.pAcctReportWeekly(),
    'monthly' => PureL10n.pAcctReportMonthly(),
    'quarterly' => PureL10n.pAcctReportQuarterly(),
    'yearly' => PureL10n.pAcctReportYearly(),
    _ => period,
  };

  static (String, StatusTone) periodActionLabel(String action) => switch (action.trim().toLowerCase()) {
    'close' || 'closed' => (PureL10n.pAcctPeriodClose(), StatusTone.danger),
    'reopen' || 'reopened' => (PureL10n.pAcctPeriodReopen(), StatusTone.warning),
    _ => (action.isEmpty ? PureL10n.pAcctPeriodUpdate() : action, StatusTone.info),
  };

  /// Đảm bảo danh mục cảnh báo tài chính luôn hiển thị bản địa hóa, kể cả khi nhận mã enum tiếng Anh.
  static String alertCategoryLabel(String category) => switch (category.toLowerCase().trim()) {
    'overdue_debt' || 'debt' || 'tuition' => PureL10n.pAcctSourceTuitionDebt(),
    'cashbook' || 'cashbook_issues' || 'voucher' => PureL10n.pAcctAlertCashbookCategory(),
    'reconciliation' || 'cashbook_reconciliation' => PureL10n.pAcctAlertReconCategory(),
    'period' || 'period_source_changed' => PureL10n.pAcctSourcePeriod(),
    'payroll' || 'payroll_review' => PureL10n.pAcctAlertPayrollCategory(),
    'expenses' || 'procurement' => PureL10n.pAcctAlertExpensesCategory(),
    '' => PureL10n.pAcctAlertDefaultCategory(),
    _ => category,
  };

  /// Dịch loại thao tác kiểm toán (`read` / `change` / `export` / `blocked`).
  static String auditOperationLabel(String operation) => switch (operation.toLowerCase().trim()) {
    'read' => PureL10n.pAcctAuditRead(),
    'change' => PureL10n.pAcctAuditChange(),
    'export' => PureL10n.pAcctAuditExport(),
    'blocked' => PureL10n.pAcctAuditBlocked(),
    '' => PureL10n.pAcctAuditPayrollDefault(),
    _ => PureL10n.pAcctAuditPayrollDefault(),
  };

  /// Dịch mã vai trò người thực hiện trong nhật ký kiểm toán.
  static String actorRoleLabel(String role) => switch (role.toLowerCase().trim()) {
    'admin' => PureL10n.pAcctRoleAdmin(),
    'principal' => PureL10n.pAcctRolePrincipal(),
    'vice_principal' => PureL10n.pAcctRoleVicePrincipal(),
    'accountant' || 'chief_accountant' => PureL10n.pAcctRoleAccountant(),
    'hr' => PureL10n.pAcctRoleHr(),
    'teacher' => PureL10n.pAcctRoleTeacher(),
    'chef' => PureL10n.pAcctRoleChef(),
    'guard' => PureL10n.pAcctRoleGuard(),
    '' => PureL10n.pAcctRoleSystem(),
    _ => role,
  };

  /// Parse chuỗi tiền VND (bỏ dấu chấm/phẩy/khoảng trắng) thành số nguyên không âm.
  static int? parseVnd(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 0;
    if (RegExp(r'[^0-9\s.,\u20ab\u0111]').hasMatch(trimmed)) return null;
    final digits = trimmed.replaceAll(RegExp('[\\s.,\u20ab\u0111]'), '');
    if (digits.isEmpty) return 0;
    final value = int.tryParse(digits);
    if (value == null || value < 0) return null;
    return value;
  }
}
