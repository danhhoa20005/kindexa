// GENERATED CODE - DO NOT MODIFY BY HAND.
// Sinh tự động bởi `dart run tools/merge_arb.dart` từ `lib/l10n/arb/fragments/pure_*_{vi,en}.arb`.
// ignore_for_file: type=lint
import '../../core/localization/app_locale.dart';

/// Chuỗi bản địa hóa thuần Dart (không phụ thuộc Flutter) cho tầng domain, data, BLoC và enum.
abstract final class PureL10n {
  static bool _isEn(String? locale) => (locale ?? AppLocale.languageCode).toLowerCase().startsWith('en');

  static String pAcctAdjDiscount([String? locale]) => _isEn(locale) ? 'Discount' : 'Miễn giảm';
  static String pAcctAdjOther([String? locale]) => _isEn(locale) ? 'Adjustment' : 'Điều chỉnh';
  static String pAcctAdjRefund([String? locale]) => _isEn(locale) ? 'Refund' : 'Hoàn phí';
  static String pAcctAdjSurcharge([String? locale]) => _isEn(locale) ? 'Surcharge' : 'Phụ thu';
  static String pAcctAlertCashbookCategory([String? locale]) => _isEn(locale) ? 'Cashbook vouchers' : 'Chứng từ sổ quỹ';
  static String pAcctAlertCashbookDetail(Object issue, [String? locale]) => _isEn(locale)
      ? 'Some transactions lack complete vouchers/reference codes (${issue}). Please update for reconciliation.'
      : 'Một số giao dịch chưa đủ chứng từ/mã đối soát (${issue}). Cần bổ sung đối chiếu.';
  static String pAcctAlertCashbookTitle(Object count, [String? locale]) => _isEn(locale)
      ? '${count} entries missing vouchers or transaction references'
      : '${count} bút toán thiếu chứng từ hoặc mã giao dịch';
  static String pAcctAlertDaysMetric(Object count, [String? locale]) =>
      _isEn(locale) ? '${count} days' : '${count} ngày';
  static String pAcctAlertDefaultCategory([String? locale]) => _isEn(locale) ? 'Financial alert' : 'Cảnh báo tài chính';
  static String pAcctAlertEntriesMetric(Object count, [String? locale]) =>
      _isEn(locale) ? '${count} entries' : '${count} bút toán';
  static String pAcctAlertExpensesCategory([String? locale]) =>
      _isEn(locale) ? 'Expenses & Procurement' : 'Chi phí & Mua sắm';
  static String pAcctAlertItemsMetric(Object count, [String? locale]) =>
      _isEn(locale) ? '${count} items' : '${count} mục';
  static String pAcctAlertNeedsReview([String? locale]) => _isEn(locale) ? 'Review needed' : 'Cần rà soát';
  static String pAcctAlertOverdueDetail(Object amount, [String? locale]) => _isEn(locale)
      ? 'Total overdue balance ${amount}. Please review and send payment reminders.'
      : 'Tổng nợ quá hạn ${amount}. Cần rà soát và gửi nhắc đóng.';
  static String pAcctAlertOverdueDetailWithCount(Object amount, Object count, [String? locale]) => _isEn(locale)
      ? 'Total overdue balance ${amount} (${count} invoices on current page). Please review and send payment reminders.'
      : 'Tổng nợ quá hạn ${amount} (${count} hóa đơn trong trang hiện tại). Cần rà soát và gửi nhắc đóng.';
  static String pAcctAlertOverdueTitle([String? locale]) =>
      _isEn(locale) ? 'Overdue tuition payments detected' : 'Có khoản học phí quá hạn thanh toán';
  static String pAcctAlertPayrollCategory([String? locale]) => _isEn(locale) ? 'Monthly payroll' : 'Bảng lương tháng';
  static String pAcctAlertPayrollDetail(
    Object reviewCount,
    Object shortfallCount,
    Object unconfirmedCount, [
    String? locale,
  ]) => _isEn(locale)
      ? '${reviewCount} salary items to review, ${shortfallCount} payslips with deduction shortfalls, ${unconfirmedCount} draft payslips without social insurance confirmation.'
      : '${reviewCount} mục cần xem lại mức lương, ${shortfallCount} phiếu thiếu hụt khấu trừ, ${unconfirmedCount} phiếu nháp chưa xác nhận BHXH.';
  static String pAcctAlertPayrollTitle([String? locale]) =>
      _isEn(locale) ? 'Payslips need review before disbursement' : 'Có phiếu lương cần rà soát trước khi chi trả';
  static String pAcctAlertPeriodChangedDetail([String? locale]) => _isEn(locale)
      ? 'Source data changes were detected for this period. Please review and coordinate with the Board of Directors.'
      : 'Hệ thống phát hiện biến động dữ liệu nguồn của kỳ này. Cần rà soát và phối hợp Ban Giám hiệu kiểm tra.';
  static String pAcctAlertPeriodChangedTitle([String? locale]) =>
      _isEn(locale) ? 'Source data changed after period closing' : 'Dữ liệu nguồn thay đổi sau thời điểm chốt kỳ';
  static String pAcctAlertReconCategory([String? locale]) =>
      _isEn(locale) ? 'End-of-day cash reconciliation' : 'Đối soát quỹ cuối ngày';
  static String pAcctAlertReconDetail(Object diffDays, Object staleDays, Object notRecDays, [String? locale]) =>
      _isEn(locale)
      ? 'Found ${diffDays} days with variance, ${staleDays} days modified after reconciliation, and ${notRecDays} unreconciled days.'
      : 'Ghi nhận ${diffDays} ngày chênh lệch, ${staleDays} ngày thay đổi sau đối soát và ${notRecDays} ngày chưa kiểm quỹ.';
  static String pAcctAlertReconDiffTitle([String? locale]) =>
      _isEn(locale) ? 'Days with variance or requiring re-reconciliation' : 'Có ngày chênh lệch hoặc cần đối soát lại';
  static String pAcctAlertReconMissingTitle([String? locale]) =>
      _isEn(locale) ? 'Days with unrecorded cash reconciliation' : 'Còn ngày chưa ghi nhận đối soát quỹ';
  static String pAcctAuditBlocked([String? locale]) => _isEn(locale) ? 'Access blocked' : 'Bị chặn quyền';
  static String pAcctAuditChange([String? locale]) => _isEn(locale) ? 'Data change' : 'Thay đổi dữ liệu';
  static String pAcctAuditExport([String? locale]) => _isEn(locale) ? 'Data export' : 'Xuất dữ liệu';
  static String pAcctAuditPayrollDefault([String? locale]) => _isEn(locale) ? 'Payroll' : 'Lương';
  static String pAcctAuditRead([String? locale]) => _isEn(locale) ? 'View access' : 'Truy cập xem';
  static String pAcctBulkCreatedFallback([String? locale]) =>
      _isEn(locale) ? 'Bulk invoices created successfully' : 'Đã lập hóa đơn hàng loạt thành công';
  static String pAcctCashSourceOperating([String? locale]) => _isEn(locale) ? 'Operating expense' : 'Chi vận hành';
  static String pAcctCashSourceOther([String? locale]) => _isEn(locale) ? 'Other transaction' : 'Giao dịch khác';
  static String pAcctCashSourcePayroll([String? locale]) => _isEn(locale) ? 'Payroll disbursement' : 'Chi trả lương';
  static String pAcctCashSourcePurchase([String? locale]) => _isEn(locale) ? 'Purchase expense' : 'Chi mua sắm';
  static String pAcctCashSourceTuition([String? locale]) => _isEn(locale) ? 'Tuition collection' : 'Thu học phí';
  static String pAcctDebtRemindFallback([String? locale]) =>
      _isEn(locale) ? 'Tuition payment reminders sent' : 'Đã gửi thông báo nhắc đóng học phí';
  static String pAcctFeeScheduleDeletedSuccess([String? locale]) =>
      _isEn(locale) ? 'Fee schedule template deleted' : 'Đã xóa biểu phí mẫu';
  static String pAcctFeeScheduleSavedSuccess([String? locale]) =>
      _isEn(locale) ? 'Fee schedule saved' : 'Đã lưu mức thu biểu phí';
  static String pAcctInvoiceAdjustedSuccess([String? locale]) =>
      _isEn(locale) ? 'Invoice adjusted and balance updated' : 'Đã điều chỉnh hóa đơn và cập nhật công nợ';
  static String pAcctMethodBankTransfer([String? locale]) => _isEn(locale) ? 'Bank transfer / QR' : 'Chuyển khoản / QR';
  static String pAcctMethodCash([String? locale]) => _isEn(locale) ? 'Cash' : 'Tiền mặt';
  static String pAcctMethodEwallet([String? locale]) => _isEn(locale) ? 'E-wallet' : 'Ví điện tử';
  static String pAcctMethodOther([String? locale]) => _isEn(locale) ? 'Other' : 'Khác';
  static String pAcctOpCatMaintenance([String? locale]) =>
      _isEn(locale) ? 'Repairs · Maintenance' : 'Sửa chữa · Bảo trì';
  static String pAcctOpCatOther([String? locale]) => _isEn(locale) ? 'Other operating expenses' : 'Chi vận hành khác';
  static String pAcctOpCatRent([String? locale]) => _isEn(locale) ? 'Premises rent' : 'Thuê mặt bằng';
  static String pAcctOpCatServices([String? locale]) => _isEn(locale) ? 'Outsourced services' : 'Dịch vụ thuê ngoài';
  static String pAcctOpCatUtilities([String? locale]) =>
      _isEn(locale) ? 'Electricity · Water · Internet' : 'Điện · Nước · Internet';
  static String pAcctOperatingExpenseRecordedSuccess([String? locale]) =>
      _isEn(locale) ? 'Operating expense recorded' : 'Đã ghi sổ chi vận hành';
  static String pAcctOperatingRequestCreatedSuccess([String? locale]) =>
      _isEn(locale) ? 'Operating expense request submitted' : 'Đã gửi đề xuất chi vận hành';
  static String pAcctPaymentRecordedSuccess([String? locale]) =>
      _isEn(locale) ? 'Tuition payment recorded' : 'Đã ghi nhận thanh toán học phí';
  static String pAcctPayrollAdjustedSuccess([String? locale]) =>
      _isEn(locale) ? 'Payroll adjustments updated' : 'Đã cập nhật điều chỉnh bảng lương';
  static String pAcctPayrollGeneratedSuccess([String? locale]) =>
      _isEn(locale) ? 'Calculated and updated monthly draft payroll.' : 'Đã tính và cập nhật bảng lương nháp tháng.';
  static String pAcctPayrollPaidSuccess([String? locale]) =>
      _isEn(locale) ? 'Payroll disbursement confirmed' : 'Đã xác nhận chi trả bảng lương';
  static String pAcctPayrollReviewedSuccess([String? locale]) =>
      _isEn(locale) ? 'Payslip sent for Principal confirmation' : 'Đã chuyển phiếu lương chờ Hiệu trưởng xác nhận';
  static String pAcctPeriodClose([String? locale]) => _isEn(locale) ? 'Close period' : 'Chốt khóa kỳ';
  static String pAcctPeriodLabel(Object month, Object year, [String? locale]) =>
      _isEn(locale) ? 'Month ${month}/${year}' : 'Tháng ${month}/${year}';
  static String pAcctPeriodReopen([String? locale]) => _isEn(locale) ? 'Reopen period' : 'Mở lại kỳ';
  static String pAcctPeriodUpdate([String? locale]) => _isEn(locale) ? 'Period update' : 'Cập nhật kỳ';
  static String pAcctPurchaseRecordedSuccess([String? locale]) =>
      _isEn(locale) ? 'Purchase expense recorded' : 'Đã ghi nhận khoản chi mua sắm';
  static String pAcctReconDifference([String? locale]) => _isEn(locale) ? 'Variance' : 'Chênh lệch';
  static String pAcctReconMatched([String? locale]) => _isEn(locale) ? 'Matched' : 'Khớp sổ';
  static String pAcctReconNeedsReview([String? locale]) => _isEn(locale) ? 'Review vouchers' : 'Cần rà chứng từ';
  static String pAcctReconNotRecorded([String? locale]) => _isEn(locale) ? 'Unreconciled' : 'Chưa đối soát';
  static String pAcctReconSavedFallback([String? locale]) =>
      _isEn(locale) ? 'End-of-day cash reconciliation saved' : 'Đã lưu số đối soát quỹ cuối ngày';
  static String pAcctReconStale([String? locale]) => _isEn(locale) ? 'Re-reconcile' : 'Cần đối soát lại';
  static String pAcctRefundCreatedSuccess([String? locale]) =>
      _isEn(locale) ? 'Tuition refund request submitted for approval' : 'Đã gửi yêu cầu hoàn học phí chờ duyệt';
  static String pAcctRefundPaidSuccess([String? locale]) =>
      _isEn(locale) ? 'Tuition refund disbursement recorded' : 'Đã ghi chi hoàn học phí vào sổ';
  static String pAcctRefundRequestTitle([String? locale]) =>
      _isEn(locale) ? 'Tuition refund request' : 'Yêu cầu hoàn học phí';
  static String pAcctReportAttendance([String? locale]) => _isEn(locale) ? 'Attendance' : 'Chuyên cần';
  static String pAcctReportClass([String? locale]) => _isEn(locale) ? 'Classrooms' : 'Lớp học';
  static String pAcctReportDaily([String? locale]) => _isEn(locale) ? 'Daily' : 'Theo ngày';
  static String pAcctReportFinance([String? locale]) => _isEn(locale) ? 'Finance' : 'Tài chính';
  static String pAcctReportHr([String? locale]) => _isEn(locale) ? 'HR & Payroll' : 'Nhân sự & Lương';
  static String pAcctReportMonthly([String? locale]) => _isEn(locale) ? 'Monthly' : 'Theo tháng';
  static String pAcctReportQuarterly([String? locale]) => _isEn(locale) ? 'Quarterly' : 'Theo quý';
  static String pAcctReportStudent([String? locale]) => _isEn(locale) ? 'Students' : 'Học sinh';
  static String pAcctReportWeekly([String? locale]) => _isEn(locale) ? 'Weekly' : 'Theo tuần';
  static String pAcctReportYearly([String? locale]) => _isEn(locale) ? 'Yearly' : 'Theo năm';
  static String pAcctRoleAccountant([String? locale]) => _isEn(locale) ? 'Accountant' : 'Kế toán';
  static String pAcctRoleAdmin([String? locale]) => _isEn(locale) ? 'School admin' : 'Quản trị trường';
  static String pAcctRoleChef([String? locale]) => _isEn(locale) ? 'Kitchen / Nutrition' : 'Bếp / Dinh dưỡng';
  static String pAcctRoleGuard([String? locale]) => _isEn(locale) ? 'Security / Support' : 'Bảo vệ / Hỗ trợ';
  static String pAcctRoleHr([String? locale]) => _isEn(locale) ? 'Human Resources (HR)' : 'Nhân sự (HR)';
  static String pAcctRolePrincipal([String? locale]) => _isEn(locale) ? 'Board of Directors' : 'Ban Giám hiệu';
  static String pAcctRoleSystem([String? locale]) => _isEn(locale) ? 'System' : 'Hệ thống';
  static String pAcctRoleTeacher([String? locale]) => _isEn(locale) ? 'Teacher' : 'Giáo viên';
  static String pAcctRoleVicePrincipal([String? locale]) => _isEn(locale) ? 'Vice Principal' : 'Phó Hiệu trưởng';
  static String pAcctSalaryConfigUpdatedSuccess([String? locale]) =>
      _isEn(locale) ? 'Updated contract salary configuration.' : 'Đã cập nhật định mức lương hợp đồng.';
  static String pAcctScopeSchoolDefault([String? locale]) =>
      _isEn(locale) ? 'School-wide default' : 'Mặc định toàn trường';
  static String pAcctSourceCashbook([String? locale]) => _isEn(locale) ? 'Cashbook' : 'Sổ quỹ';
  static String pAcctSourceFinanceReport([String? locale]) => _isEn(locale) ? 'Tuition report' : 'Báo cáo học phí';
  static String pAcctSourceOperatingRequest([String? locale]) =>
      _isEn(locale) ? 'Operating expense request' : 'Đề xuất chi vận hành';
  static String pAcctSourcePayroll([String? locale]) => _isEn(locale) ? 'Payroll' : 'Bảng lương';
  static String pAcctSourcePeriod([String? locale]) => _isEn(locale) ? 'Accounting period' : 'Kỳ kế toán';
  static String pAcctSourceProcurement([String? locale]) => _isEn(locale) ? 'Procurement' : 'Mua sắm';
  static String pAcctSourcePurchaseOrder([String? locale]) => _isEn(locale) ? 'Purchase order' : 'Đơn mua sắm';
  static String pAcctSourceRefund([String? locale]) => _isEn(locale) ? 'Tuition refund' : 'Hoàn học phí';
  static String pAcctSourceSummary([String? locale]) => _isEn(locale) ? 'Accounting summary' : 'Tổng hợp kế toán';
  static String pAcctSourceTuitionDebt([String? locale]) => _isEn(locale) ? 'Tuition receivables' : 'Công nợ học phí';
  static String pAcctStatusApprovedWaiting([String? locale]) =>
      _isEn(locale) ? 'Approved · Awaiting payment' : 'Đã duyệt · Chờ chi';
  static String pAcctStatusConfirmed([String? locale]) => _isEn(locale) ? 'Confirmed' : 'Đã xác nhận';
  static String pAcctStatusDraft([String? locale]) => _isEn(locale) ? 'Draft' : 'Bản nháp';
  static String pAcctStatusPaid([String? locale]) => _isEn(locale) ? 'Paid' : 'Đã chi trả';
  static String pAcctStatusPending([String? locale]) => _isEn(locale) ? 'Pending' : 'Chờ duyệt';
  static String pAcctStatusRejected([String? locale]) => _isEn(locale) ? 'Rejected' : 'Từ chối';
  static String pAcctStatusReviewed([String? locale]) => _isEn(locale) ? 'Reviewed' : 'Đã đối soát';
  static String pAcctStatusUnknown([String? locale]) => _isEn(locale) ? 'Unknown' : 'Không xác định';
  static String pAcctTxCashbookReview([String? locale]) =>
      _isEn(locale) ? 'Cashbook entry requiring voucher review' : 'Bút toán sổ quỹ cần rà chứng từ';
  static String pAcctTxInvoiceNumber(Object id, [String? locale]) =>
      _isEn(locale) ? 'Invoice #${id}' : 'Hóa đơn #${id}';
  static String pAcctTxOperatingApproved([String? locale]) =>
      _isEn(locale) ? 'Approved operating expense awaiting disbursement' : 'Chi vận hành đã duyệt chờ giải ngân';
  static String pAcctTxPayrollConfirmed([String? locale]) =>
      _isEn(locale) ? 'Confirmed payslip awaiting disbursement' : 'Phiếu lương đã xác nhận chờ chi';
  static String pAcctTxPurchaseDelivered([String? locale]) =>
      _isEn(locale) ? 'Delivered purchase order awaiting payment' : 'Đơn mua sắm đã giao chờ chi';
  static String pAcctTxRefundApproved([String? locale]) =>
      _isEn(locale) ? 'Approved tuition refund' : 'Hoàn học phí đã duyệt';
  static String pAuthRoleAccountant([String? locale]) => _isEn(locale) ? 'Tuition Accountant' : 'Kế toán học phí';
  static String pAuthRoleChef([String? locale]) => _isEn(locale) ? 'Chef / Nutrition' : 'Đầu bếp / Dinh dưỡng';
  static String pAuthRoleGuard([String? locale]) => _isEn(locale) ? 'Gate Security' : 'Bảo vệ cổng';
  static String pAuthRoleHr([String? locale]) => _isEn(locale) ? 'Human Resources (HR)' : 'Nhân sự (HR)';
  static String pAuthRoleParent([String? locale]) => _isEn(locale) ? 'Parent' : 'Phụ huynh';
  static String pAuthRolePrincipal([String? locale]) =>
      _isEn(locale) ? 'Board of Directors / Principal' : 'Ban Giám đốc / Hiệu trưởng';
  static String pAuthRoleTeacher([String? locale]) => _isEn(locale) ? 'Homeroom Teacher' : 'Giáo viên đứng lớp';
  static String pAuthRoleUnsupported([String? locale]) => _isEn(locale) ? 'Unsupported' : 'Không hỗ trợ';
  static String pCoreAllergyPrefix(String allergens, [String? locale]) =>
      _isEn(locale) ? 'Allergy: ${allergens}' : 'Dị ứng: ${allergens}';
  static String pCoreAppName([String? locale]) => _isEn(locale) ? 'Kindexa' : 'Kindexa';
  static String pCoreApprove([String? locale]) => _isEn(locale) ? 'Approve' : 'Phê duyệt';
  static String pCoreApproved([String? locale]) => _isEn(locale) ? 'Approved' : 'Đã phê duyệt';
  static String pCoreAverageShort([String? locale]) => _isEn(locale) ? 'AVG' : 'TB';
  static String pCoreBannerClose([String? locale]) => _isEn(locale) ? 'Close banner' : 'Đóng dải tin';
  static String pCoreBannerNext([String? locale]) => _isEn(locale) ? 'Next announcement' : 'Tin tiếp theo';
  static String pCoreBannerPause([String? locale]) => _isEn(locale) ? 'Pause ticker' : 'Tạm dừng tin chạy';
  static String pCoreBannerResume([String? locale]) => _isEn(locale) ? 'Resume ticker' : 'Tiếp tục tin chạy';
  static String pCoreBrandPillPreschool([String? locale]) => _isEn(locale) ? 'Preschool' : 'Mầm Non';
  static String pCoreChecklistAllDone([String? locale]) =>
      _isEn(locale) ? 'All tasks completed today' : 'Đã hoàn thành hết hôm nay';
  static String pCoreChecklistProgress(int done, int total, [String? locale]) =>
      _isEn(locale) ? 'Completed ${done} of ${total} items' : 'Hoàn thành ${done} trên ${total} việc';
  static String pCoreCollapse([String? locale]) => _isEn(locale) ? 'Collapse' : 'Thu gọn';
  static String pCoreCopied([String? locale]) => _isEn(locale) ? 'Copied' : 'Đã sao chép';
  static String pCoreCopy([String? locale]) => _isEn(locale) ? 'Copy' : 'Sao chép';
  static String pCoreDetails([String? locale]) => _isEn(locale) ? 'Details' : 'Chi tiết';
  static String pCoreDismissAlert([String? locale]) => _isEn(locale) ? 'Dismiss alert' : 'Ẩn thông báo';
  static String pCoreHoursMinutes(int hours, int mins, [String? locale]) =>
      _isEn(locale) ? '${hours}h ${mins}m' : '${hours} giờ ${mins} phút';
  static String pCoreInsufficientTrendData([String? locale]) =>
      _isEn(locale) ? 'Not enough data points to plot a trend line' : 'Chưa đủ điểm dữ liệu để vẽ đường biểu diễn';
  static String pCoreLeavePastCutoffHint([String? locale]) => _isEn(locale)
      ? 'Same-day leave requests submitted after 08:00 AM are still accepted for review, but morning attendance and meal counts may already be finalized. Please also message the class teacher directly.'
      : 'Đơn xin nghỉ trong ngày gửi sau 08:00 vẫn được tiếp nhận chờ duyệt, nhưng cô giáo và nhà bếp có thể đã chốt điểm danh/suất ăn sáng nay. Phụ huynh nên nhắn thêm cho giáo viên lớp sau khi gửi.';
  static String pCoreLeavePastCutoffTitle([String? locale]) =>
      _isEn(locale) ? 'Past 08:00 AM daily cutoff' : 'Đã qua giờ chốt 08:00 sáng';
  static String pCoreMedicalNote([String? locale]) => _isEn(locale) ? 'Medical note' : 'Lưu ý y tế';
  static String pCoreMedicalReviewNeeded([String? locale]) =>
      _isEn(locale) ? 'Medical attention needed' : 'Cần lưu ý y tế';
  static String pCoreMessageOptions([String? locale]) => _isEn(locale) ? 'Message options' : 'Tùy chọn tin nhắn';
  static String pCoreNavTabBadge(String label, String count, [String? locale]) =>
      _isEn(locale) ? '${label}, ${count} unread' : '${label}, ${count} mới';
  static String pCoreNewTag([String? locale]) => _isEn(locale) ? 'NEW' : 'MỚI';
  static String pCoreOtpHint([String? locale]) => _isEn(locale) ? 'Enter 6-digit OTP code' : 'Nhập mã OTP 6 chữ số';
  static String pCoreProcessing([String? locale]) => _isEn(locale) ? 'Processing…' : 'Đang xử lý…';
  static String pCoreReject([String? locale]) => _isEn(locale) ? 'Reject' : 'Từ chối';
  static String pCoreRejected([String? locale]) => _isEn(locale) ? 'Rejected' : 'Đã từ chối';
  static String pCoreRoleSupportTeacher([String? locale]) =>
      _isEn(locale) ? 'Class teacher' : 'Giáo viên phụ trách lớp';
  static String pCoreSheetCollapse([String? locale]) => _isEn(locale) ? 'Collapse sheet' : 'Thu gọn bảng';
  static String pCoreSheetExpand([String? locale]) => _isEn(locale) ? 'Expand sheet' : 'Mở rộng bảng';
  static String pCoreSinglePointTrendNote([String? locale]) =>
      _isEn(locale) ? '1 actual data point (0 baseline)' : '1 điểm dữ liệu thực tế (gốc 0)';
  static String pCoreSlideConfirmArmedPrompt([String? locale]) =>
      _isEn(locale) ? 'Tap again to confirm' : 'Chạm lần nữa để xác nhận';
  static String pCoreSlideConfirmDualHint([String? locale]) =>
      _isEn(locale) ? 'Slide right or double-tap to confirm' : 'Kéo sang phải hoặc chạm 2 lần liên tiếp để xác nhận';
  static String pCoreStaleShort([String? locale]) => _isEn(locale) ? 'May be outdated' : 'Có thể đã cũ';
  static String pCoreTimesheetConflict([String? locale]) => _isEn(locale)
      ? 'The timesheet was just updated to a newer version. Data has been reloaded — please review again before responding.'
      : 'Bảng công vừa được cập nhật phiên bản mới. Dữ liệu đã được tải lại — vui lòng kiểm tra lại trước khi phản hồi.';
  static String pCoreUnread([String? locale]) => _isEn(locale) ? 'Unread' : 'Chưa đọc';
  static String pCoreUpdatedAt(String time, [String? locale]) =>
      _isEn(locale) ? 'Updated at ${time}' : 'Cập nhật lúc ${time}';
  static String pEnumAllergenBeef([String? locale]) => _isEn(locale) ? 'Beef' : 'Thịt bò';
  static String pEnumAllergenChicken([String? locale]) => _isEn(locale) ? 'Chicken' : 'Thịt gà';
  static String pEnumAllergenCrustacean([String? locale]) =>
      _isEn(locale) ? 'Crustaceans (Shrimp, Crab)' : 'Tôm, cua, giáp xác';
  static String pEnumAllergenEgg([String? locale]) => _isEn(locale) ? 'Egg' : 'Trứng';
  static String pEnumAllergenFish([String? locale]) => _isEn(locale) ? 'Fish' : 'Cá';
  static String pEnumAllergenMilk([String? locale]) => _isEn(locale) ? 'Cow\'s milk & dairy' : 'Sữa bò & chế phẩm sữa';
  static String pEnumAllergenPeanut([String? locale]) => _isEn(locale) ? 'Peanut' : 'Đậu phộng (Lạc)';
  static String pEnumAllergenPork([String? locale]) => _isEn(locale) ? 'Pork' : 'Thịt heo';
  static String pEnumAllergenSeafood([String? locale]) => _isEn(locale) ? 'Seafood' : 'Hải sản';
  static String pEnumAllergenSesame([String? locale]) => _isEn(locale) ? 'Sesame' : 'Mè (Vừng)';
  static String pEnumAllergenSoy([String? locale]) => _isEn(locale) ? 'Soy' : 'Đậu nành';
  static String pEnumAllergenTreeNut([String? locale]) => _isEn(locale) ? 'Tree nuts' : 'Hạt cây (Óc chó, Hạnh nhân)';
  static String pEnumAllergenWheatGluten([String? locale]) => _isEn(locale) ? 'Wheat / Gluten' : 'Lúa mì / Gluten';
  static String pEnumBankOther([String? locale]) => _isEn(locale) ? 'Other bank' : 'Ngân hàng khác';
  static String pEnumContractFixed1Year([String? locale]) => _isEn(locale) ? '1-Year Fixed-Term' : 'HĐ xác định 1 năm';
  static String pEnumContractFixed3Year([String? locale]) => _isEn(locale) ? '3-Year Fixed-Term' : 'HĐ xác định 3 năm';
  static String pEnumContractIndefinite([String? locale]) =>
      _isEn(locale) ? 'Indefinite-Term' : 'HĐ không xác định thời hạn';
  static String pEnumContractProbation([String? locale]) => _isEn(locale) ? 'Probation' : 'Thử việc';
  static String pEnumDegreeBachelor([String? locale]) => _isEn(locale) ? 'Bachelor\'s' : 'Đại học';
  static String pEnumDegreeCollege([String? locale]) => _isEn(locale) ? 'Associate / College' : 'Cao đẳng';
  static String pEnumDegreeHighSchool([String? locale]) => _isEn(locale) ? 'High School' : 'THPT';
  static String pEnumDegreeIntermediate([String? locale]) => _isEn(locale) ? 'Intermediate' : 'Trung cấp';
  static String pEnumDegreePostgraduate([String? locale]) => _isEn(locale) ? 'Postgraduate' : 'Sau đại học';
  static String pEnumDegreeVocational([String? locale]) => _isEn(locale) ? 'Vocational' : 'Sơ cấp / Nghề';
  static String pEnumFamilyChild([String? locale]) => _isEn(locale) ? 'Child' : 'Con';
  static String pEnumFamilyGrandparent([String? locale]) => _isEn(locale) ? 'Grandparent' : 'Ông / Bà';
  static String pEnumFamilySibling([String? locale]) => _isEn(locale) ? 'Sibling' : 'Anh / Chị / Em';
  static String pEnumFamilySpouse([String? locale]) => _isEn(locale) ? 'Spouse' : 'Vợ / Chồng';
  static String pEnumIdPlaceBoCongAn([String? locale]) => _isEn(locale) ? 'Ministry of Public Security' : 'Bộ Công an';
  static String pEnumIdPlaceCucCs([String? locale]) =>
      _isEn(locale) ? 'Police Dept. for Admin. Mgmt. of Social Order' : 'Cục CS QLHC về TTXH';
  static String pEnumIdPlaceOther([String? locale]) => _isEn(locale) ? 'Other issuing authority' : 'Nơi cấp khác';
  static String pEnumIdPlaceProvincial([String? locale]) =>
      _isEn(locale) ? 'Provincial / Municipal Police' : 'Công an tỉnh / thành phố';
  static String pEnumMaritalMarried([String? locale]) => _isEn(locale) ? 'Married' : 'Đã kết hôn';
  static String pEnumMaritalSingle([String? locale]) => _isEn(locale) ? 'Single' : 'Độc thân';
  static String pEnumOther([String? locale]) => _isEn(locale) ? 'Other' : 'Khác';
  static String pEnumPickerAuntUncle([String? locale]) => _isEn(locale) ? 'Aunt / Uncle' : 'Cô/Dì/Chú/Bác';
  static String pEnumPickerFather([String? locale]) => _isEn(locale) ? 'Father' : 'Bố';
  static String pEnumPickerGrandfather([String? locale]) => _isEn(locale) ? 'Grandfather' : 'Ông';
  static String pEnumPickerGrandmother([String? locale]) => _isEn(locale) ? 'Grandmother' : 'Bà';
  static String pEnumPickerGuardian([String? locale]) => _isEn(locale) ? 'Guardian' : 'Người giám hộ';
  static String pEnumPickerMaternalGrandfather([String? locale]) =>
      _isEn(locale) ? 'Maternal Grandfather' : 'Ông ngoại';
  static String pEnumPickerMaternalGrandmother([String? locale]) => _isEn(locale) ? 'Maternal Grandmother' : 'Bà ngoại';
  static String pEnumPickerMother([String? locale]) => _isEn(locale) ? 'Mother' : 'Mẹ';
  static String pEnumPickerParent([String? locale]) => _isEn(locale) ? 'Parent' : 'Phụ huynh';
  static String pEnumPickerPaternalGrandfather([String? locale]) => _isEn(locale) ? 'Paternal Grandfather' : 'Ông nội';
  static String pEnumPickerPaternalGrandmother([String? locale]) => _isEn(locale) ? 'Paternal Grandmother' : 'Bà nội';
  static String pEnumPickerRelative([String? locale]) => _isEn(locale) ? 'Relative' : 'Người thân';
  static String pEnumPickerSibling([String? locale]) => _isEn(locale) ? 'Older Sibling' : 'Anh/Chị ruột';
  static String pEnumPosAccountant([String? locale]) => _isEn(locale) ? 'Accountant' : 'Kế toán';
  static String pEnumPosAdmin([String? locale]) => _isEn(locale) ? 'System Administrator' : 'Quản trị hệ thống';
  static String pEnumPosAssistantTeacher([String? locale]) =>
      _isEn(locale) ? 'Assistant Teacher / Caregiver' : 'Giáo viên hỗ trợ / Bảo mẫu';
  static String pEnumPosCampusAdmin([String? locale]) => _isEn(locale) ? 'Campus Administrator' : 'Quản trị cơ sở';
  static String pEnumPosChef([String? locale]) => _isEn(locale) ? 'Kitchen Staff' : 'Nhân viên cấp dưỡng';
  static String pEnumPosChiefAccountant([String? locale]) => _isEn(locale) ? 'Chief Accountant' : 'Kế toán trưởng';
  static String pEnumPosCleaner([String? locale]) => _isEn(locale) ? 'Housekeeper' : 'Tạp vụ';
  static String pEnumPosDriver([String? locale]) => _isEn(locale) ? 'Driver' : 'Tài xế';
  static String pEnumPosGeneralSupervisor([String? locale]) =>
      _isEn(locale) ? 'General Academic Supervisor' : 'Tổng phụ trách chuyên môn';
  static String pEnumPosGuard([String? locale]) => _isEn(locale) ? 'Security Guard' : 'Bảo vệ';
  static String pEnumPosHeadChef([String? locale]) => _isEn(locale) ? 'Head Chef' : 'Bếp trưởng';
  static String pEnumPosHeadTeacher([String? locale]) => _isEn(locale) ? 'Lead Teacher' : 'Tổ trưởng chuyên môn';
  static String pEnumPosHr([String? locale]) => _isEn(locale) ? 'HR' : 'Nhân sự';
  static String pEnumPosKitchenHelper([String? locale]) => _isEn(locale) ? 'Kitchen Helper' : 'Phụ bếp';
  static String pEnumPosMaintenance([String? locale]) =>
      _isEn(locale) ? 'Maintenance Technician' : 'Kỹ thuật / Bảo trì';
  static String pEnumPosNurse([String? locale]) => _isEn(locale) ? 'School Nurse' : 'Y tế học đường';
  static String pEnumPosOfficeAdmin([String? locale]) =>
      _isEn(locale) ? 'Office Administration' : 'Hành chính văn phòng';
  static String pEnumPosPrincipal([String? locale]) => _isEn(locale) ? 'Principal' : 'Hiệu trưởng';
  static String pEnumPosTeacher([String? locale]) => _isEn(locale) ? 'Preschool Teacher' : 'Giáo viên mầm non';
  static String pEnumPosVicePrincipal([String? locale]) => _isEn(locale) ? 'Vice Principal' : 'Phó hiệu trưởng';
  static String pEnumPosYouthLeader([String? locale]) => _isEn(locale) ? 'Activities Coordinator' : 'Tổng phụ trách';
  static String pEnumTextureMinced([String? locale]) => _isEn(locale) ? 'Minced' : 'Băm nhỏ';
  static String pEnumTexturePorridge([String? locale]) => _isEn(locale) ? 'Porridge' : 'Cháo';
  static String pEnumTexturePureed([String? locale]) => _isEn(locale) ? 'Pureed' : 'Xay nhuyễn';
  static String pEnumTextureSoft([String? locale]) => _isEn(locale) ? 'Soft rice' : 'Cơm mềm';
  static String pEnumVehicleBikeElectric([String? locale]) => _isEn(locale) ? 'Bicycle / E-bike' : 'Xe đạp / Xe điện';
  static String pEnumVehicleCar([String? locale]) => _isEn(locale) ? 'Car' : 'Ô tô';
  static String pEnumVehicleMotorbike([String? locale]) => _isEn(locale) ? 'Motorbike' : 'Xe máy';
  static String pEnumVehicleWalking([String? locale]) => _isEn(locale) ? 'Walking' : 'Đi bộ';
  static String pGuardActionConfirmHandover([String? locale]) =>
      _isEn(locale) ? 'confirming student handover' : 'xác nhận bàn giao trẻ';
  static String pGuardActionDirectHandover(Object studentName, [String? locale]) =>
      _isEn(locale) ? 'direct handover for ${studentName}' : 'bàn giao trực tiếp bé ${studentName}';
  static String pGuardActionRecordArrival(Object studentName, [String? locale]) =>
      _isEn(locale) ? 'recording gate arrival for ${studentName}' : 'ghi nhận bé ${studentName} đến cổng';
  static String pGuardActionRequestOtp([String? locale]) =>
      _isEn(locale) ? 'sending proxy pickup OTP' : 'gửi mã OTP đón hộ';
  static String pGuardActionUndoHandover([String? locale]) =>
      _isEn(locale) ? 'undoing student handover' : 'hoàn tác bàn giao trẻ';
  static String pGuardActionVerifyOtp([String? locale]) =>
      _isEn(locale) ? 'verifying proxy pickup OTP' : 'xác thực mã OTP đón hộ';
  static String pGuardDefaultDeliveryArea([String? locale]) => _isEn(locale) ? 'Delivery zone' : 'Khu vực giao nhận';
  static String pGuardDefaultIncidentLocation([String? locale]) => _isEn(locale) ? 'Main gate' : 'Cổng chính';
  static String pGuardEmergencyLevelEvacuation([String? locale]) => _isEn(locale) ? 'Evacuation' : 'Sơ tán';
  static String pGuardEmergencyLevelFire([String? locale]) => _isEn(locale) ? 'Fire / Smoke' : 'Cháy / khói';
  static String pGuardEmergencyLevelLockdown([String? locale]) => _isEn(locale) ? 'Gate lockdown' : 'Phong tỏa cổng';
  static String pGuardEmergencyLevelMedical([String? locale]) => _isEn(locale) ? 'Medical' : 'Y tế';
  static String pGuardEmergencyLevelSecurity([String? locale]) => _isEn(locale) ? 'Security' : 'An ninh';
  static String pGuardErrIncidentLocked([String? locale]) => _isEn(locale)
      ? 'This incident has already been handed over or closed and cannot be edited.'
      : 'Sự cố đã bàn giao quản lý hoặc đã đóng, không thể chỉnh sửa.';
  static String pGuardErrLoadClassrooms([String? locale]) =>
      _isEn(locale) ? 'Unable to load classroom list' : 'Không thể tải danh sách lớp';
  static String pGuardErrLoadDashboard([String? locale]) =>
      _isEn(locale) ? 'Unable to load gate duty overview' : 'Không thể tải tổng quan trực cổng';
  static String pGuardErrLoadLogs([String? locale]) =>
      _isEn(locale) ? 'Unable to load visitor and delivery logs' : 'Không thể tải sổ khách và giao nhận hàng';
  static String pGuardErrLoadSafety([String? locale]) =>
      _isEn(locale) ? 'Unable to load incidents and shift handovers' : 'Không thể tải dữ liệu sự cố và bàn giao ca';
  static String pGuardFeedbackArrivalRecorded(Object studentName, [String? locale]) =>
      _isEn(locale) ? 'Recorded gate arrival for ${studentName}.' : 'Đã ghi nhận bé ${studentName} đến cổng trường.';
  static String pGuardFeedbackDeliveryCheckedIn(Object supplierName, [String? locale]) => _isEn(locale)
      ? 'Checked in delivery vehicle from ${supplierName}.'
      : 'Đã ghi nhận xe giao hàng từ ${supplierName}.';
  static String pGuardFeedbackDeliveryCheckedOut(Object supplierName, [String? locale]) => _isEn(locale)
      ? 'Checked out delivery vehicle from ${supplierName}.'
      : 'Đã ghi nhận xe giao hàng ${supplierName} rời trường.';
  static String pGuardFeedbackDirectHandover(Object studentName, Object pickerName, [String? locale]) => _isEn(locale)
      ? 'Completed direct handover of ${studentName} to ${pickerName}.'
      : 'Đã bàn giao trực tiếp bé ${studentName} cho ${pickerName}.';
  static String pGuardFeedbackEmergencyActivated([String? locale]) =>
      _isEn(locale) ? 'School-wide emergency mode activated.' : 'Đã kích hoạt chế độ khẩn cấp toàn trường.';
  static String pGuardFeedbackEmergencyResolved([String? locale]) =>
      _isEn(locale) ? 'Emergency mode resolved.' : 'Đã kết thúc chế độ khẩn cấp.';
  static String pGuardFeedbackHandoverAccepted([String? locale]) =>
      _isEn(locale) ? 'Shift handover accepted.' : 'Đã xác nhận tiếp nhận ca trực.';
  static String pGuardFeedbackHandoverCreated([String? locale]) =>
      _isEn(locale) ? 'Shift handover log saved.' : 'Đã lưu biên bản bàn giao ca trực.';
  static String pGuardFeedbackHandoverReverted(Object studentName, [String? locale]) =>
      _isEn(locale) ? 'Reverted handover for ${studentName}.' : 'Đã hoàn tác bàn giao của bé ${studentName}.';
  static String pGuardFeedbackIncidentCreated([String? locale]) => _isEn(locale)
      ? 'Security incident logged and relevant alerts sent.'
      : 'Đã ghi nhận sự cố an ninh và gửi cảnh báo phù hợp.';
  static String pGuardFeedbackIncidentUpdated(Object status, [String? locale]) =>
      _isEn(locale) ? 'Incident status updated to "${status}".' : 'Đã cập nhật sự cố sang trạng thái "${status}".';
  static String pGuardFeedbackOtpSentFallback([String? locale]) => _isEn(locale)
      ? 'A 6-digit OTP code has been sent to the parent account.'
      : 'Đã gửi mã OTP 6 chữ số tới tài khoản phụ huynh.';
  static String pGuardFeedbackOtpVerified(Object studentName, [String? locale]) => _isEn(locale)
      ? 'Valid OTP — ready to verify and hand over ${studentName}.'
      : 'OTP hợp lệ — sẵn sàng đối chiếu & bàn giao bé ${studentName}.';
  static String pGuardFeedbackPickupConfirmed(Object studentName, Object pickerName, [String? locale]) => _isEn(locale)
      ? 'Confirmed handover of ${studentName} to ${pickerName}.'
      : 'Đã xác nhận bàn giao bé ${studentName} cho ${pickerName}.';
  static String pGuardFeedbackQrValidPickup(Object studentName, [String? locale]) => _isEn(locale)
      ? 'Valid QR code — pickup schedule for ${studentName}.'
      : 'Mã QR hợp lệ — lịch đón bé ${studentName}.';
  static String pGuardFeedbackQrValidStudent(Object studentName, [String? locale]) =>
      _isEn(locale) ? 'Valid QR code — student profile for ${studentName}.' : 'Mã QR hợp lệ — hồ sơ bé ${studentName}.';
  static String pGuardFeedbackVisitorCheckedIn(Object name, [String? locale]) =>
      _isEn(locale) ? 'Checked in visitor ${name}.' : 'Đã ghi nhận khách ${name} vào trường.';
  static String pGuardFeedbackVisitorCheckedOut(Object name, [String? locale]) =>
      _isEn(locale) ? 'Checked out visitor ${name}.' : 'Đã ghi nhận khách ${name} rời trường.';
  static String pGuardFeedbackVisitorCheckedOutShort(Object name, [String? locale]) =>
      _isEn(locale) ? 'Checked out ${name} from campus.' : 'Đã ghi nhận ${name} rời trường.';
  static String pGuardIncidentCatAccident([String? locale]) =>
      _isEn(locale) ? 'Accident / collision' : 'Tai nạn / va chạm';
  static String pGuardIncidentCatChildSafety([String? locale]) => _isEn(locale) ? 'Child safety' : 'An toàn trẻ';
  static String pGuardIncidentCatEquipment([String? locale]) => _isEn(locale) ? 'Equipment issue' : 'Sự cố thiết bị';
  static String pGuardIncidentCatFire([String? locale]) => _isEn(locale) ? 'Fire / smoke' : 'Cháy / khói';
  static String pGuardIncidentCatInvalidPicker([String? locale]) =>
      _isEn(locale) ? 'Unauthorized picker' : 'Người đón không hợp lệ';
  static String pGuardIncidentCatLostProperty([String? locale]) => _isEn(locale) ? 'Lost property' : 'Thất lạc tài sản';
  static String pGuardIncidentCatOther([String? locale]) => _isEn(locale) ? 'Other incident' : 'Sự cố khác';
  static String pGuardIncidentCatTraffic([String? locale]) =>
      _isEn(locale) ? 'School gate traffic' : 'Giao thông cổng trường';
  static String pGuardIncidentCatUnauthorized([String? locale]) =>
      _isEn(locale) ? 'Unauthorized intruder' : 'Người lạ xâm nhập';
  static String pGuardIncidentStatusHandedOver([String? locale]) =>
      _isEn(locale) ? 'Handed over to management' : 'Bàn giao quản lý';
  static String pGuardIncidentStatusInProgress([String? locale]) => _isEn(locale) ? 'In progress' : 'Đang xử lý';
  static String pGuardLiveScanDefaultTitle([String? locale]) => _isEn(locale) ? 'Gate event' : 'Sự kiện tại cổng';
  static String pGuardOnSiteEmergencyNotice([String? locale]) => _isEn(locale)
      ? 'In an emergency, immediately follow on-site safety protocols (contact the Principal / emergency services) — this app is not the sole emergency response channel.'
      : 'Khẩn cấp hãy thực hiện ngay quy trình an toàn tại chỗ (liên hệ Ban giám hiệu / 114 / 115) — ứng dụng không phải kênh ứng cứu duy nhất.';
  static String pGuardShiftAfternoon([String? locale]) => _isEn(locale) ? 'Afternoon shift' : 'Ca chiều';
  static String pGuardShiftEvening([String? locale]) => _isEn(locale) ? 'Evening shift' : 'Ca tối';
  static String pGuardShiftMorning([String? locale]) => _isEn(locale) ? 'Morning shift' : 'Ca sáng';
  static String pGuardSupportCleanerBadge([String? locale]) => _isEn(locale) ? 'Housekeeping' : 'Tạp vụ';
  static String pGuardSupportCleanerCheck1([String? locale]) => _isEn(locale)
      ? 'Clean and sanitize hallways, play areas, and restrooms before drop-off.'
      : 'Vệ sinh khử khuẩn hành lang, khu vui chơi và nhà vệ sinh trước giờ đón trẻ.';
  static String pGuardSupportCleanerCheck2([String? locale]) => _isEn(locale)
      ? 'Collect waste and clean up thoroughly after classroom lunches.'
      : 'Thu gom rác và lau dọn sạch sẽ sau giờ ăn trưa của các lớp.';
  static String pGuardSupportCleanerCheck3([String? locale]) => _isEn(locale)
      ? 'Verify shift check-in/out or scan face at the gate terminal.'
      : 'Kiểm tra chấm công đầu ca / cuối ca hoặc quét mặt tại thiết bị cổng.';
  static String pGuardSupportCleanerChecklistTitle([String? locale]) =>
      _isEn(locale) ? 'Daily cleaning & sanitation checklist' : 'Nhắc việc vệ sinh khu vực trong ngày';
  static String pGuardSupportCleanerSub([String? locale]) => _isEn(locale)
      ? 'Log shifts, view area assignments, request leave, and check payslips.'
      : 'Chấm công ca làm, xem lịch trực khu vực, xin nghỉ phép và tra cứu phiếu lương.';
  static String pGuardSupportDriverBadge([String? locale]) => _isEn(locale) ? 'Driver' : 'Tài xế';
  static String pGuardSupportDriverCheck1([String? locale]) => _isEn(locale)
      ? 'Inspect vehicle condition, seats, and seatbelts before departure.'
      : 'Kiểm tra kỹ thuật xe, ghế ngồi và dây an toàn trước giờ xuất phát.';
  static String pGuardSupportDriverCheck2([String? locale]) => _isEn(locale)
      ? 'Inspect every row to the back of the vehicle to ensure no child is left behind.'
      : 'Đối chiếu kỹ toàn bộ hàng ghế cuối xe tuyệt đối không để sót trẻ sau mỗi lượt.';
  static String pGuardSupportDriverCheck3([String? locale]) => _isEn(locale)
      ? 'Clock your shift completely and review new Board announcements.'
      : 'Chấm công đầy đủ và cập nhật thông báo mới từ Ban Giám hiệu.';
  static String pGuardSupportDriverChecklistTitle([String? locale]) =>
      _isEn(locale) ? 'Pre- & post-trip vehicle safety rules' : 'Quy tắc an toàn trước & sau mỗi chuyến xe';
  static String pGuardSupportDriverSub([String? locale]) => _isEn(locale)
      ? 'View daily route schedules, dispatch updates, attendance, and payslips.'
      : 'Xem lịch ca chạy trong ngày, thông báo điều hành, chấm công và phiếu lương.';
  static String pGuardSupportMaintBadge([String? locale]) =>
      _isEn(locale) ? 'Technical / Maintenance' : 'Kỹ thuật / Bảo trì';
  static String pGuardSupportMaintCheck1([String? locale]) => _isEn(locale)
      ? 'Inspect power, lighting, AC, and water supply at the start of the day.'
      : 'Kiểm tra hệ thống điện, chiếu sáng, điều hòa và nguồn nước đầu ngày.';
  static String pGuardSupportMaintCheck2([String? locale]) => _isEn(locale)
      ? 'Check internal notices from the Board to handle classroom repair requests.'
      : 'Theo dõi thông báo nội bộ từ Ban Giám hiệu để xử lý yêu cầu bảo trì tại lớp.';
  static String pGuardSupportMaintCheck3([String? locale]) => _isEn(locale)
      ? 'Clock your shift and hand over tools/equipment at end of day.'
      : 'Chấm công ca trực và bàn giao thiết bị cuối ngày.';
  static String pGuardSupportMaintChecklistTitle([String? locale]) =>
      _isEn(locale) ? 'Daily safety & maintenance checklist' : 'Nhắc việc kiểm tra an toàn kỹ thuật';
  static String pGuardSupportMaintSub([String? locale]) => _isEn(locale)
      ? 'Track utilities & equipment shifts, repair requests, attendance, and payroll.'
      : 'Theo dõi lịch trực điện nước - thiết bị, thông báo sửa chữa, chấm công và lương.';
  static String pGuardSupportNurseBadge([String? locale]) => _isEn(locale) ? 'School Nurse' : 'Y tế học đường';
  static String pGuardSupportNurseCheck1([String? locale]) => _isEn(locale)
      ? 'Check first-aid kit, thermometers, and medical supplies at morning shift start.'
      : 'Kiểm tra tủ thuốc sơ cứu, nhiệt kế và vật tư y tế đầu ca sáng.';
  static String pGuardSupportNurseCheck2([String? locale]) => _isEn(locale)
      ? 'Coordinate with teachers if a child shows fever or food allergy symptoms.'
      : 'Phối hợp giáo viên khi trẻ có biểu hiện sốt hoặc dị ứng thực phẩm.';
  static String pGuardSupportNurseCheck3([String? locale]) => _isEn(locale)
      ? 'Clock in and out on time for accurate automated attendance tracking.'
      : 'Chấm công đầu giờ và cuối giờ đầy đủ để hệ thống tính công tự động.';
  static String pGuardSupportNurseChecklistTitle([String? locale]) =>
      _isEn(locale) ? 'Daily infirmary checklist' : 'Nhắc việc phòng Y tế hằng ngày';
  static String pGuardSupportNurseSub([String? locale]) => _isEn(locale)
      ? 'Track infirmary shifts, health alerts, attendance, and payroll.'
      : 'Theo dõi ca trực phòng y tế, thông báo sức khỏe, chấm công và bảng lương.';
  static String pGuardSupportShortcutInternalNoticeSub([String? locale]) =>
      _isEn(locale) ? 'Read school announcements and guidelines' : 'Cập nhật bảng tin và hướng dẫn từ nhà trường';
  static String pGuardSupportShortcutInternalNoticeTitle([String? locale]) =>
      _isEn(locale) ? 'Internal notices' : 'Thông báo nội bộ';
  static String pGuardSupportShortcutLeaveSub([String? locale]) =>
      _isEn(locale) ? 'Submit leave requests and track approval' : 'Gửi đơn nghỉ phép và theo dõi kết quả duyệt';
  static String pGuardSupportShortcutLeaveTitle([String? locale]) => _isEn(locale) ? 'Leave request' : 'Xin nghỉ phép';
  static String pGuardSupportShortcutNotifsSub([String? locale]) =>
      _isEn(locale) ? 'View all alerts and account updates' : 'Xem toàn bộ cảnh báo và tin mới của tài khoản';
  static String pGuardSupportShortcutNotifsTitle([String? locale]) => _isEn(locale) ? 'Notifications' : 'Thông báo';
  static String pGuardSupportShortcutPayrollSub([String? locale]) =>
      _isEn(locale) ? 'View workdays, allowances, and net pay' : 'Tra cứu chi tiết ngày công, phụ cấp và thực lĩnh';
  static String pGuardSupportShortcutPayrollTitle([String? locale]) => _isEn(locale) ? 'Payroll' : 'Bảng lương';
  static String pGuardSupportShortcutScheduleSub([String? locale]) =>
      _isEn(locale) ? 'View today\'s shift and assigned area' : 'Xem ca trực và khu vực phụ trách hôm nay';
  static String pGuardSupportShortcutScheduleTitle([String? locale]) =>
      _isEn(locale) ? 'Duty schedule' : 'Lịch phân công';
  static String pGuardSupportShortcutTasksSub([String? locale]) =>
      _isEn(locale) ? 'Track and update assigned tasks' : 'Theo dõi và cập nhật đầu việc được giao';
  static String pGuardSupportShortcutTasksTitle([String? locale]) =>
      _isEn(locale) ? 'Board tasks' : 'Nhiệm vụ Ban Giám hiệu';
  static String pGuardSupportShortcutTimekeepingSub([String? locale]) =>
      _isEn(locale) ? 'Log daily shift check-in and check-out' : 'Ghi nhận giờ vào ca / ra ca hằng ngày';
  static String pGuardSupportShortcutTimekeepingTitle([String? locale]) =>
      _isEn(locale) ? 'Personal timekeeping' : 'Chấm công cá nhân';
  static String pGuardSupportShortcutTimesheetSub([String? locale]) =>
      _isEn(locale) ? 'Review and confirm monthly workdays' : 'Kiểm tra và xác nhận ngày công hằng tháng';
  static String pGuardSupportShortcutTimesheetTitle([String? locale]) =>
      _isEn(locale) ? 'Monthly timesheet' : 'Bảng công tháng';
  static String pGuardUnknownOutcomeMsg(Object action, [String? locale]) => _isEn(locale)
      ? 'The result of ${action} is uncertain due to a connection drop or timeout. Please reload status from the server before retrying to avoid duplicate entries.'
      : 'Chưa rõ kết quả ${action} do mất kết nối hoặc quá thời gian chờ. Hãy tải lại trạng thái từ máy chủ trước khi thao tác lại để tránh ghi trùng.';
  static String pGuardValIdentityRequired([String? locale]) => _isEn(locale)
      ? 'Please confirm the picker identity has been verified before handover.'
      : 'Vui lòng xác nhận đã đối chiếu danh tính người đón trước khi bàn giao.';
  static String pGuardValOtpSixDigits([String? locale]) =>
      _isEn(locale) ? 'OTP code must be exactly 6 digits.' : 'Mã OTP phải gồm đúng 6 chữ số.';
  static String pGuardValPhotoRequired([String? locale]) => _isEn(locale)
      ? 'Please compare the picker photo before handover.'
      : 'Vui lòng đối chiếu ảnh người đón trước khi bàn giao.';
  static String pGuardValQrRequired([String? locale]) => _isEn(locale)
      ? 'Please enter or paste a QR code before checking.'
      : 'Vui lòng nhập hoặc dán mã QR trước khi kiểm tra.';
  static String pGuardValUndoReasonRequired([String? locale]) =>
      _isEn(locale) ? 'Please enter a reason to undo this handover.' : 'Vui lòng nhập lý do hoàn tác bàn giao.';
  static String pGuardValVehicleRequired([String? locale]) => _isEn(locale)
      ? 'Please verify the vehicle and license plate before handover.'
      : 'Vui lòng đối chiếu phương tiện và biển số trước khi bàn giao.';
  static String pHrAccStatusActive([String? locale]) => _isEn(locale) ? 'Active' : 'Hoạt động';
  static String pHrAccStatusInactive([String? locale]) => _isEn(locale) ? 'Deactivated' : 'Đã vô hiệu hóa';
  static String pHrAccStatusSuspended([String? locale]) => _isEn(locale) ? 'Suspended' : 'Tạm ngưng';
  static String pHrAccountCreated(Object username, [String? locale]) =>
      _isEn(locale) ? 'Created account @${username}' : 'Đã tạo tài khoản @${username}';
  static String pHrAccountDeactivated(Object username, [String? locale]) =>
      _isEn(locale) ? 'Deactivated @${username}' : 'Đã vô hiệu hóa @${username}';
  static String pHrAccountRoleChanged(Object username, [String? locale]) =>
      _isEn(locale) ? 'Updated role for @${username}' : 'Đã đổi vai trò @${username}';
  static String pHrAccountUpdated(Object username, [String? locale]) =>
      _isEn(locale) ? 'Updated @${username}' : 'Đã cập nhật @${username}';
  static String pHrAccountsSyncedFallback([String? locale]) =>
      _isEn(locale) ? 'Staff accounts synced' : 'Đã đồng bộ tài khoản nhân sự';
  static String pHrAdjAttendanceCorrection([String? locale]) =>
      _isEn(locale) ? 'Attendance correction' : 'Điều chỉnh chấm công';
  static String pHrAdjCompensation([String? locale]) => _isEn(locale) ? 'Compensatory punch' : 'Chấm công bù';
  static String pHrAdjDeviceFailure([String? locale]) => _isEn(locale) ? 'Time clock error' : 'Lỗi máy chấm công';
  static String pHrAdjEarlyCheckOut([String? locale]) => _isEn(locale) ? 'Early check-out' : 'Về sớm';
  static String pHrAdjLateCheckIn([String? locale]) => _isEn(locale) ? 'Late check-in' : 'Đi muộn';
  static String pHrAdjLateJustification([String? locale]) =>
      _isEn(locale) ? 'Late justification' : 'Giải trình đi muộn';
  static String pHrAdjManualAdjustment([String? locale]) => _isEn(locale) ? 'Time adjustment' : 'Điều chỉnh công';
  static String pHrAdjMissingCheckIn([String? locale]) => _isEn(locale) ? 'Missing check-in' : 'Thiếu giờ vào';
  static String pHrAdjMissingCheckOut([String? locale]) => _isEn(locale) ? 'Missing check-out' : 'Thiếu giờ ra';
  static String pHrAnnCatDirective([String? locale]) => _isEn(locale) ? 'Directive (Board)' : 'Chỉ đạo (BGH)';
  static String pHrAnnCatGeneral([String? locale]) => _isEn(locale) ? 'General announcement' : 'Thông báo chung';
  static String pHrAnnCatMeeting([String? locale]) => _isEn(locale) ? 'Internal meeting' : 'Lịch họp nội bộ';
  static String pHrAnnCatShift([String? locale]) => _isEn(locale) ? 'Shift notice' : 'Thông báo ca làm';
  static String pHrAnnPrioHigh([String? locale]) => _isEn(locale) ? 'Important' : 'Quan trọng';
  static String pHrAnnPrioNormal([String? locale]) => _isEn(locale) ? 'Normal' : 'Bình thường';
  static String pHrAnnPrioUrgent([String? locale]) => _isEn(locale) ? 'Urgent' : 'Khẩn cấp';
  static String pHrAnnouncementSentFallback([String? locale]) =>
      _isEn(locale) ? 'Internal announcement sent' : 'Đã gửi thông báo nội bộ';
  static String pHrAuditCatAccounts([String? locale]) => _isEn(locale) ? 'Accounts' : 'Tài khoản';
  static String pHrAuditCatAudit([String? locale]) => _isEn(locale) ? 'Audit log' : 'Nhật ký';
  static String pHrAuditCatInternal([String? locale]) => _isEn(locale) ? 'Internal notices' : 'Thông báo nội bộ';
  static String pHrAuditCatPayroll([String? locale]) => _isEn(locale) ? 'Payroll' : 'Lương';
  static String pHrAuditCatProfile([String? locale]) => _isEn(locale) ? 'Staff profile' : 'Hồ sơ nhân sự';
  static String pHrAuditCatStaffing([String? locale]) => _isEn(locale) ? 'Staffing' : 'Phân công';
  static String pHrAuditCatTimekeeping([String? locale]) => _isEn(locale) ? 'Attendance' : 'Chấm công';
  static String pHrAuditOpBlocked([String? locale]) => _isEn(locale) ? 'Access blocked' : 'Bị chặn quyền';
  static String pHrAuditOpChange([String? locale]) => _isEn(locale) ? 'Data change' : 'Thay đổi dữ liệu';
  static String pHrAuditOpExport([String? locale]) => _isEn(locale) ? 'Data export' : 'Xuất dữ liệu';
  static String pHrAuditOpRead([String? locale]) => _isEn(locale) ? 'View access' : 'Truy cập xem';
  static String pHrAuditSrcAccounts([String? locale]) => _isEn(locale) ? 'Internal accounts' : 'Tài khoản nội bộ';
  static String pHrAuditSrcEmpHistory([String? locale]) => _isEn(locale) ? 'Profile history' : 'Biến động hồ sơ';
  static String pHrAuditSrcHrSystem([String? locale]) => _isEn(locale) ? 'HR system' : 'Hệ thống HR';
  static String pHrAuditSrcInternal([String? locale]) =>
      _isEn(locale) ? 'Internal communications' : 'Truyền thông nội bộ';
  static String pHrAuditSrcPayroll([String? locale]) => _isEn(locale) ? 'Payroll' : 'Bảng lương';
  static String pHrAuditSrcSecurity([String? locale]) =>
      _isEn(locale) ? 'Security & permissions' : 'Bảo mật & phân quyền';
  static String pHrAuditSrcStaffing([String? locale]) =>
      _isEn(locale) ? 'Class & shift staffing' : 'Phân công lớp & ca';
  static String pHrAuditValueEmpty([String? locale]) => _isEn(locale) ? 'Empty' : 'Trống';
  static String pHrBoolNo([String? locale]) => _isEn(locale) ? 'No' : 'Không';
  static String pHrBoolYes([String? locale]) => _isEn(locale) ? 'Yes' : 'Có';
  static String pHrClassroomStaffSaved([String? locale]) =>
      _isEn(locale) ? 'Classroom teacher assignments saved' : 'Đã lưu phân công giáo viên lớp';
  static String pHrContinuityReconciledFallback([String? locale]) =>
      _isEn(locale) ? 'Classroom teacher continuity synchronized.' : 'Đã đồng bộ dữ liệu giáo viên đứng lớp.';
  static String pHrDefaultMorningShift([String? locale]) => _isEn(locale) ? 'Morning shift' : 'Ca sáng';
  static String pHrDefaultStaffName([String? locale]) => _isEn(locale) ? 'Staff member' : 'Nhân viên';
  static String pHrDeviceAuthFailed([String? locale]) => _isEn(locale) ? 'Auth error' : 'Lỗi xác thực';
  static String pHrDeviceError([String? locale]) => _isEn(locale) ? 'Connection error' : 'Lỗi kết nối';
  static String pHrDeviceOffline([String? locale]) => _isEn(locale) ? 'Offline' : 'Ngoại tuyến';
  static String pHrDeviceOnline([String? locale]) => _isEn(locale) ? 'Online' : 'Trực tuyến';
  static String pHrDeviceUnchecked([String? locale]) => _isEn(locale) ? 'Not checked' : 'Chưa kiểm tra';
  static String pHrDraftPayrollGeneratedFallback([String? locale]) =>
      _isEn(locale) ? 'Draft payroll generated' : 'Đã tạo bảng lương nháp';
  static String pHrEmpStatusActive([String? locale]) => _isEn(locale) ? 'Active' : 'Đang làm việc';
  static String pHrEmpStatusOnLeave([String? locale]) => _isEn(locale) ? 'On leave' : 'Tạm nghỉ';
  static String pHrEmpStatusResigned([String? locale]) => _isEn(locale) ? 'Resigned' : 'Đã nghỉ việc';
  static String pHrEmployeeCreated([String? locale]) =>
      _isEn(locale) ? 'New staff profile added' : 'Đã thêm hồ sơ nhân sự mới';
  static String pHrEmployeeResigned(Object fullName, [String? locale]) =>
      _isEn(locale) ? 'Marked ${fullName} as resigned' : 'Đã chuyển trạng thái nghỉ việc cho ${fullName}';
  static String pHrEmployeeUpdated([String? locale]) =>
      _isEn(locale) ? 'Staff profile updated' : 'Đã cập nhật hồ sơ nhân sự';
  static String pHrGuardAdminAccount([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to edit System Admin accounts'
      : 'HR không có quyền chỉnh sửa tài khoản Quản trị hệ thống';
  static String pHrGuardAdminProfile([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to modify School Admin profiles'
      : 'HR không có quyền thay đổi hồ sơ Quản trị trường';
  static String pHrGuardBlocAnnouncementForbidden([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to send Directives or Important/Urgent announcements.'
      : 'HR không có quyền gửi thông báo Chỉ đạo hoặc mức Quan trọng/Khẩn cấp.';
  static String pHrGuardBlocAssignRoleForbidden([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to assign Admin or Principal roles.'
      : 'HR không có quyền gán vai trò Admin hoặc Hiệu trưởng.';
  static String pHrGuardBlocCreateAccountForbidden([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to create Admin or Principal accounts.'
      : 'HR không có quyền tạo tài khoản Admin hoặc Hiệu trưởng.';
  static String pHrGuardBlocPositionForbidden([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to assign Principal or Admin positions.'
      : 'HR không có quyền bổ nhiệm chức vụ Hiệu trưởng / Admin.';
  static String pHrGuardPrincipalAccount([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to edit Principal accounts'
      : 'HR không có quyền chỉnh sửa tài khoản Hiệu trưởng';
  static String pHrGuardPrincipalProfile([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to modify Principal profiles'
      : 'HR không có quyền thay đổi hồ sơ Hiệu trưởng';
  static String pHrGuardRemoteAnnouncementForbidden([String? locale]) => _isEn(locale)
      ? 'HR can only send Normal-priority announcements and cannot send Directives.'
      : 'Nhân sự (HR) chỉ được gửi thông báo mức Bình thường và không gửi Chỉ đạo.';
  static String pHrGuardRemoteAssignRoleForbidden([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to assign Admin or Principal roles.'
      : 'Nhân sự (HR) không có quyền gán vai trò Admin hoặc Hiệu trưởng.';
  static String pHrGuardRemoteCreateAccountForbidden([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to create Admin or Principal accounts.'
      : 'Nhân sự (HR) không có quyền tạo tài khoản Admin hoặc Hiệu trưởng.';
  static String pHrGuardRemotePositionForbidden([String? locale]) => _isEn(locale)
      ? 'HR does not have permission to assign Principal or School Admin positions.'
      : 'Nhân sự (HR) không có quyền bổ nhiệm chức vụ Hiệu trưởng hoặc Quản trị trường.';
  static String pHrGuardSelfAccount([String? locale]) => _isEn(locale)
      ? 'Cannot edit or revoke your own account'
      : 'Không thể tự sửa hoặc thu hồi tài khoản của chính mình';
  static String pHrGuardSelfResign([String? locale]) =>
      _isEn(locale) ? 'Cannot mark yourself as resigned' : 'Không thể tự đánh dấu nghỉ việc cho chính mình';
  static String pHrHistCreatedBadge([String? locale]) => _isEn(locale) ? 'Created' : 'Tạo mới';
  static String pHrHistCreatedTitle([String? locale]) => _isEn(locale) ? 'Profile created' : 'Khởi tạo hồ sơ';
  static String pHrHistDefaultTitle([String? locale]) => _isEn(locale) ? 'Profile change' : 'Biến động hồ sơ';
  static String pHrHistResignedBadge([String? locale]) => _isEn(locale) ? 'Resigned' : 'Nghỉ việc';
  static String pHrHistResignedTitle([String? locale]) => _isEn(locale) ? 'Marked as resigned' : 'Đánh dấu nghỉ việc';
  static String pHrHistUpdatedBadge([String? locale]) => _isEn(locale) ? 'Updated' : 'Cập nhật';
  static String pHrHistUpdatedTitle([String? locale]) => _isEn(locale) ? 'Profile updated' : 'Cập nhật hồ sơ';
  static String pHrHomeroomAssigned([String? locale]) =>
      _isEn(locale) ? 'Homeroom teacher assigned' : 'Đã gán giáo viên chủ nhiệm';
  static String pHrHomeroomUnassigned([String? locale]) =>
      _isEn(locale) ? 'Homeroom teacher unassigned' : 'Đã bỏ phân công GV chủ nhiệm';
  static String pHrHoursMinutes(Object hours, Object minutes, [String? locale]) =>
      _isEn(locale) ? '${hours}h ${minutes}m' : '${hours}g ${minutes}p';
  static String pHrHoursOnly(Object hours, [String? locale]) => _isEn(locale) ? '${hours}h' : '${hours}g';
  static String pHrLeaveStatusApproved([String? locale]) => _isEn(locale) ? 'Approved' : 'Đã duyệt';
  static String pHrLeaveStatusCancelled([String? locale]) => _isEn(locale) ? 'Cancelled' : 'Đã hủy';
  static String pHrLeaveStatusPending([String? locale]) => _isEn(locale) ? 'Pending Principal' : 'Chờ HT duyệt';
  static String pHrLeaveStatusRejected([String? locale]) => _isEn(locale) ? 'Rejected' : 'Từ chối';
  static String pHrLeaveTypeAnnual([String? locale]) => _isEn(locale) ? 'Annual leave' : 'Nghỉ phép năm';
  static String pHrLeaveTypeCompensatory([String? locale]) => _isEn(locale) ? 'Compensatory leave' : 'Nghỉ bù';
  static String pHrLeaveTypeMaternity([String? locale]) => _isEn(locale) ? 'Maternity leave' : 'Nghỉ thai sản';
  static String pHrLeaveTypeOther([String? locale]) => _isEn(locale) ? 'Other' : 'Khác';
  static String pHrLeaveTypePersonal([String? locale]) => _isEn(locale) ? 'Personal leave' : 'Việc riêng';
  static String pHrLeaveTypeSick([String? locale]) => _isEn(locale) ? 'Sick leave' : 'Nghỉ ốm';
  static String pHrLeaveTypeUnpaid([String? locale]) => _isEn(locale) ? 'Unpaid leave' : 'Nghỉ không lương';
  static String pHrMappingDeleted([String? locale]) =>
      _isEn(locale) ? 'Device mapping deleted' : 'Đã xóa bản ghi ánh xạ';
  static String pHrMappingSaved([String? locale]) =>
      _isEn(locale) ? 'Biometric device ID mapping saved' : 'Đã lưu ánh xạ ID máy chấm công';
  static String pHrMinutesOnly(Object minutes, [String? locale]) =>
      _isEn(locale) ? '${minutes} min' : '${minutes} phút';
  static String pHrPayrollMonthLabel(Object month, Object year, [String? locale]) =>
      _isEn(locale) ? 'Month ${month}/${year}' : 'Tháng ${month}/${year}';
  static String pHrPayrollStatusDraft([String? locale]) => _isEn(locale) ? 'Draft' : 'Bản nháp';
  static String pHrPayrollStatusPaid([String? locale]) => _isEn(locale) ? 'Paid' : 'Đã chi trả';
  static String pHrPayrollStatusReviewed([String? locale]) => _isEn(locale) ? 'Reviewed' : 'Đã đối soát';
  static String pHrReplacementAssigned([String? locale]) =>
      _isEn(locale) ? 'Replacement assigned' : 'Đã phân công người thay thế';
  static String pHrReplacementCancelled([String? locale]) =>
      _isEn(locale) ? 'Replacement assignment cancelled' : 'Đã hủy phân công thay thế';
  static String pHrRoleAccountant([String? locale]) => _isEn(locale) ? 'Accountant' : 'Kế toán';
  static String pHrRoleAdmin([String? locale]) => _isEn(locale) ? 'School Admin' : 'Quản trị trường';
  static String pHrRoleChef([String? locale]) => _isEn(locale) ? 'Kitchen / Nutrition' : 'Bếp / Dinh dưỡng';
  static String pHrRoleGuard([String? locale]) => _isEn(locale) ? 'Security / Support' : 'Bảo vệ / Hỗ trợ';
  static String pHrRoleHr([String? locale]) => _isEn(locale) ? 'Human Resources (HR)' : 'Nhân sự (HR)';
  static String pHrRolePrincipal([String? locale]) => _isEn(locale) ? 'Board of Directors' : 'Ban Giám hiệu';
  static String pHrRoleTeacher([String? locale]) => _isEn(locale) ? 'Teacher' : 'Giáo viên';
  static String pHrShiftCancelled([String? locale]) => _isEn(locale) ? 'Duty shift ended' : 'Đã kết thúc ca trực';
  static String pHrShiftCreated([String? locale]) => _isEn(locale) ? 'New duty shift created' : 'Đã tạo ca trực mới';
  static String pHrSourceBiometric([String? locale]) => _isEn(locale) ? 'Time clock' : 'Máy chấm công';
  static String pHrSourceClassroomStaffing([String? locale]) => _isEn(locale) ? 'Class assignments' : 'Phân công lớp';
  static String pHrSourceCorrection([String? locale]) => _isEn(locale) ? 'Correction' : 'Điều chỉnh';
  static String pHrSourceCorrections([String? locale]) => _isEn(locale) ? 'Attendance corrections' : 'Đơn bổ sung công';
  static String pHrSourceDailyAttendance([String? locale]) => _isEn(locale) ? 'Daily attendance' : 'Chấm công ngày';
  static String pHrSourceLeave([String? locale]) => _isEn(locale) ? 'Leave requests' : 'Nghỉ phép';
  static String pHrSourceManual([String? locale]) => _isEn(locale) ? 'Manual' : 'Thủ công';
  static String pHrSourceMerged([String? locale]) => _isEn(locale) ? 'Merged' : 'Tổng hợp';
  static String pHrSourceMonthlyPayroll([String? locale]) => _isEn(locale) ? 'Monthly payroll' : 'Bảng lương tháng';
  static String pHrSourceUndetermined([String? locale]) => _isEn(locale) ? 'Undetermined' : 'Chưa xác định';
  static String pHrStatusConfirmed([String? locale]) => _isEn(locale) ? 'Confirmed' : 'Đã xác nhận';
  static String pHrStatusUnknown([String? locale]) => _isEn(locale) ? 'Unknown' : 'Không xác định';
  static String pHrStudentRfidUpdatedFallback([String? locale]) =>
      _isEn(locale) ? 'Updated student RFID attendance card.' : 'Đã cập nhật mã thẻ từ điểm danh học sinh.';
  static String pHrStudentTransferred([String? locale]) =>
      _isEn(locale) ? 'Student transferred to new class' : 'Đã chuyển lớp học sinh thành công';
  static String pHrSubjectEmployee([String? locale]) => _isEn(locale) ? 'Staff' : 'Nhân sự';
  static String pHrSubjectStudent([String? locale]) => _isEn(locale) ? 'Student' : 'Học sinh';
  static String pHrSystemActor([String? locale]) => _isEn(locale) ? 'System' : 'Hệ thống';
  static String pHrSystemTask([String? locale]) => _isEn(locale) ? 'System task' : 'Tác vụ hệ thống';
  static String pHrTimesheetDisputed([String? locale]) => _isEn(locale) ? 'Needs adjustment' : 'Cần điều chỉnh';
  static String pHrTimesheetPending([String? locale]) =>
      _isEn(locale) ? 'Pending staff confirmation' : 'Chờ NV xác nhận';
  static String pHrTimesheetPublishedFallback([String? locale]) =>
      _isEn(locale) ? 'Monthly timesheet published' : 'Đã phát hành bảng công tháng';
  static String pHrWeekdayFri([String? locale]) => _isEn(locale) ? 'Fri' : 'T6';
  static String pHrWeekdayMon([String? locale]) => _isEn(locale) ? 'Mon' : 'T2';
  static String pHrWeekdaySat([String? locale]) => _isEn(locale) ? 'Sat' : 'T7';
  static String pHrWeekdaySun([String? locale]) => _isEn(locale) ? 'Sun' : 'CN';
  static String pHrWeekdayThu([String? locale]) => _isEn(locale) ? 'Thu' : 'T5';
  static String pHrWeekdayTue([String? locale]) => _isEn(locale) ? 'Tue' : 'T3';
  static String pHrWeekdayWed([String? locale]) => _isEn(locale) ? 'Wed' : 'T4';
  static String pKitchActionCooked([String? locale]) => _isEn(locale) ? 'Cook portions' : 'Nấu suất';
  static String pKitchActionDelivered([String? locale]) => _isEn(locale) ? 'Class delivery' : 'Giao lớp';
  static String pKitchActionReceived([String? locale]) => _isEn(locale) ? 'Class received' : 'Lớp nhận';
  static String pKitchAge1To2([String? locale]) => _isEn(locale) ? '1–2 years' : '1–2 tuổi';
  static String pKitchAge2To3([String? locale]) => _isEn(locale) ? '2–3 years' : '2–3 tuổi';
  static String pKitchAge3To4([String? locale]) => _isEn(locale) ? '3–4 years' : '3–4 tuổi';
  static String pKitchAge4To5([String? locale]) => _isEn(locale) ? '4–5 years' : '4–5 tuổi';
  static String pKitchAge5To6([String? locale]) => _isEn(locale) ? '5–6 years' : '5–6 tuổi';
  static String pKitchAge6To12m([String? locale]) => _isEn(locale) ? '6–12 months' : '6–12 tháng';
  static String pKitchAgeAll([String? locale]) => _isEn(locale) ? 'All ages' : 'Mọi độ tuổi';
  static String pKitchAllergenCrustacean([String? locale]) =>
      _isEn(locale) ? 'Shellfish / Crustaceans' : 'Tôm / Cua / Giáp xác';
  static String pKitchAllergenEgg([String? locale]) => _isEn(locale) ? 'Egg' : 'Trứng';
  static String pKitchAllergenFish([String? locale]) => _isEn(locale) ? 'Fish' : 'Cá';
  static String pKitchAllergenGluten([String? locale]) => _isEn(locale) ? 'Gluten / Wheat' : 'Gluten / Lúa mì';
  static String pKitchAllergenMilk([String? locale]) => _isEn(locale) ? 'Cow\'s milk / Lactose' : 'Sữa bò / Lactose';
  static String pKitchAllergenMollusc([String? locale]) =>
      _isEn(locale) ? 'Molluscs (clams/oysters/squid)' : 'Nhuyễn thể (nghêu/sò/mực)';
  static String pKitchAllergenPeanut([String? locale]) => _isEn(locale) ? 'Peanut' : 'Đậu phộng / Lạc';
  static String pKitchAllergenSesame([String? locale]) => _isEn(locale) ? 'Sesame' : 'Mè / Vừng';
  static String pKitchAllergenSoy([String? locale]) => _isEn(locale) ? 'Soy' : 'Đậu nành';
  static String pKitchAllergenTreeNut([String? locale]) => _isEn(locale) ? 'Tree nuts' : 'Hạt cây';
  static String pKitchDayFri([String? locale]) => _isEn(locale) ? 'Friday' : 'Thứ Sáu';
  static String pKitchDayMon([String? locale]) => _isEn(locale) ? 'Monday' : 'Thứ Hai';
  static String pKitchDaySat([String? locale]) => _isEn(locale) ? 'Saturday' : 'Thứ Bảy';
  static String pKitchDayThu([String? locale]) => _isEn(locale) ? 'Thursday' : 'Thứ Năm';
  static String pKitchDayTue([String? locale]) => _isEn(locale) ? 'Tuesday' : 'Thứ Ba';
  static String pKitchDayWed([String? locale]) => _isEn(locale) ? 'Wednesday' : 'Thứ Tư';
  static String pKitchDefaultColdStorage([String? locale]) => _isEn(locale) ? 'Cold Storage 01' : 'Kho mát 01';
  static String pKitchDefaultDepartmentKitchen([String? locale]) => _isEn(locale) ? 'Kitchen' : 'Bếp ăn';
  static String pKitchDefaultExportReason([String? locale]) =>
      _isEn(locale) ? 'Issue for student meal preparation' : 'Xuất chế biến bữa ăn học sinh';
  static String pKitchDefaultMainDish([String? locale]) => _isEn(locale) ? 'Main dish' : 'Món chính';
  static String pKitchDefaultMainKitchen([String? locale]) => _isEn(locale) ? 'Main kitchen' : 'Bếp ăn chính';
  static String pKitchDefaultReturnReason([String? locale]) =>
      _isEn(locale) ? 'Return unused ingredients to stock' : 'Hoàn trả nguyên liệu chưa sử dụng';
  static String pKitchDefaultSampleFridge([String? locale]) => _isEn(locale) ? 'Sample Fridge 01' : 'Tủ lưu mẫu 01';
  static String pKitchDefaultUnitPiece([String? locale]) => _isEn(locale) ? 'pcs' : 'cái';
  static String pKitchDietAllergyFree([String? locale]) => _isEn(locale) ? 'Allergy-free' : 'Loại trừ dị ứng';
  static String pKitchDietCustom([String? locale]) => _isEn(locale) ? 'Custom diet' : 'Thực đơn riêng';
  static String pKitchDietMedical([String? locale]) => _isEn(locale) ? 'Medical diet' : 'Chế độ bệnh lý';
  static String pKitchDietStandard([String? locale]) => _isEn(locale) ? 'Standard' : 'Tiêu chuẩn';
  static String pKitchDietVegetarian([String? locale]) => _isEn(locale) ? 'Vegetarian' : 'Ăn chay';
  static String pKitchDishCatBeverage([String? locale]) => _isEn(locale) ? 'Beverage / Milk' : 'Đồ uống / Sữa';
  static String pKitchDishCatDessert([String? locale]) => _isEn(locale) ? 'Dessert' : 'Tráng miệng';
  static String pKitchDishCatMain([String? locale]) => _isEn(locale) ? 'Main dish' : 'Món mặn chính';
  static String pKitchDishCatSide([String? locale]) => _isEn(locale) ? 'Side dish' : 'Món ăn kèm';
  static String pKitchDishCatSnack([String? locale]) =>
      _isEn(locale) ? 'Snack / Porridge / Soup' : 'Bữa phụ / Cháo / Súp';
  static String pKitchDishCatSoup([String? locale]) => _isEn(locale) ? 'Soup' : 'Món canh';
  static String pKitchDishCatStirFry([String? locale]) => _isEn(locale) ? 'Stir-fry / Vegetables' : 'Món xào / Rau';
  static String pKitchEqCatCooking([String? locale]) => _isEn(locale) ? 'Cooking' : 'Bếp nấu';
  static String pKitchEqCatCooling([String? locale]) => _isEn(locale) ? 'Chiller / Freezer' : 'Tủ mát / Đông';
  static String pKitchEqCatProcessing([String? locale]) => _isEn(locale) ? 'Prep equipment' : 'Sơ chế';
  static String pKitchEqCatSanitization([String? locale]) =>
      _isEn(locale) ? 'Drying / Sterilization' : 'Sấy / Khử khuẩn';
  static String pKitchEqCatStorage([String? locale]) => _isEn(locale) ? 'Storage / Shelving' : 'Lưu trữ / Giá kệ';
  static String pKitchEqCatWaterFilter([String? locale]) => _isEn(locale) ? 'Water filtration' : 'Lọc nước';
  static String pKitchEqCondBroken([String? locale]) => _isEn(locale) ? 'Broken' : 'Hư hỏng';
  static String pKitchEqCondGood([String? locale]) => _isEn(locale) ? 'Good' : 'Hoạt động tốt';
  static String pKitchEqCondMaintenance([String? locale]) => _isEn(locale) ? 'Needs maintenance' : 'Cần bảo dưỡng';
  static String pKitchEqCondRepairing([String? locale]) => _isEn(locale) ? 'Under repair' : 'Đang sửa chữa';
  static String pKitchErrLoadDaily([String? locale]) =>
      _isEn(locale) ? 'Could not load today\'s kitchen data' : 'Không thể tải dữ liệu bếp hôm nay';
  static String pKitchHistoryTabInspections([String? locale]) =>
      _isEn(locale) ? '3-Step Inspection' : 'Kiểm thực 3 bước';
  static String pKitchHistoryTabReconciliation([String? locale]) =>
      _isEn(locale) ? 'Daily Reconciliation' : 'Đối soát ngày';
  static String pKitchHistoryTabSamples([String? locale]) => _isEn(locale) ? '24h Food Samples' : 'Mẫu lưu 24h';
  static String pKitchHistoryTabTx([String? locale]) => _isEn(locale) ? 'Stock Movements' : 'Xuất/Nhập kho';
  static String pKitchIngCatDairy([String? locale]) => _isEn(locale) ? 'Dairy' : 'Sữa & chế phẩm';
  static String pKitchIngCatDryGrain([String? locale]) => _isEn(locale) ? 'Dry grains' : 'Lương thực khô';
  static String pKitchIngCatEquipment([String? locale]) => _isEn(locale) ? 'Equipment' : 'Thiết bị';
  static String pKitchIngCatFruit([String? locale]) => _isEn(locale) ? 'Fruit' : 'Trái cây';
  static String pKitchIngCatMeat([String? locale]) => _isEn(locale) ? 'Meat' : 'Thịt';
  static String pKitchIngCatSeafood([String? locale]) => _isEn(locale) ? 'Seafood' : 'Thủy hải sản';
  static String pKitchIngCatSpice([String? locale]) => _isEn(locale) ? 'Seasonings & spices' : 'Gia vị';
  static String pKitchIngCatVegetable([String? locale]) => _isEn(locale) ? 'Vegetables' : 'Rau củ';
  static String pKitchLotAvailable([String? locale]) => _isEn(locale) ? 'Available' : 'Khả dụng';
  static String pKitchLotDepleted([String? locale]) => _isEn(locale) ? 'Depleted' : 'Đã xuất hết';
  static String pKitchLotDisposed([String? locale]) => _isEn(locale) ? 'Disposed' : 'Đã hủy lô';
  static String pKitchLotExpired([String? locale]) => _isEn(locale) ? 'Expired' : 'Đã hết hạn';
  static String pKitchLotNearExpiry([String? locale]) =>
      _isEn(locale) ? 'Near expiry (≤ 3 days)' : 'Cận hạn (≤ 3 ngày)';
  static String pKitchMealAfternoonSnack([String? locale]) => _isEn(locale) ? 'Afternoon snack' : 'Xế chiều';
  static String pKitchMealBreakfast([String? locale]) => _isEn(locale) ? 'Breakfast' : 'Bữa sáng';
  static String pKitchMealDinner([String? locale]) => _isEn(locale) ? 'Dinner' : 'Bữa tối';
  static String pKitchMealLunch([String? locale]) => _isEn(locale) ? 'Lunch' : 'Bữa trưa';
  static String pKitchMealMorningSnack([String? locale]) => _isEn(locale) ? 'Morning snack' : 'Phụ sáng';
  static String pKitchMenuArchived([String? locale]) => _isEn(locale) ? 'Archived' : 'Đã lưu trữ';
  static String pKitchMenuDraft([String? locale]) => _isEn(locale) ? 'Draft' : 'Bản nháp';
  static String pKitchMenuPending([String? locale]) => _isEn(locale) ? 'Pending approval' : 'Chờ BGH duyệt';
  static String pKitchMenuPublished([String? locale]) => _isEn(locale) ? 'Published' : 'Đã công bố';
  static String pKitchMsgCookedRecorded(Object count, [String? locale]) =>
      _isEn(locale) ? 'Recorded ${count} cooked portions.' : 'Đã ghi nhận nấu xong ${count} suất.';
  static String pKitchMsgDeliveredRecorded(Object count, [String? locale]) =>
      _isEn(locale) ? 'Recorded ${count} portions delivered to class.' : 'Đã ghi nhận giao lớp ${count} suất.';
  static String pKitchMsgDishCreated([String? locale]) => _isEn(locale) ? 'New dish added.' : 'Đã thêm món ăn mới.';
  static String pKitchMsgDishDeleteProcessed([String? locale]) =>
      _isEn(locale) ? 'Dish removal processed.' : 'Đã xử lý xóa món ăn.';
  static String pKitchMsgDishDeleted([String? locale]) => _isEn(locale) ? 'Dish deleted.' : 'Đã xóa món ăn.';
  static String pKitchMsgDishUpdated([String? locale]) => _isEn(locale) ? 'Dish updated.' : 'Đã cập nhật món ăn.';
  static String pKitchMsgEquipmentCreated(Object name, [String? locale]) =>
      _isEn(locale) ? 'Added kitchen equipment ${name}.' : 'Đã thêm thiết bị bếp ${name}.';
  static String pKitchMsgIngredientCreated(Object name, [String? locale]) =>
      _isEn(locale) ? 'Added ingredient ${name}.' : 'Đã thêm nguyên liệu ${name}.';
  static String pKitchMsgInventoryExported([String? locale]) =>
      _isEn(locale) ? 'Stock issued to kitchen via FEFO.' : 'Đã xuất bếp theo nguyên tắc FEFO.';
  static String pKitchMsgInventoryImported([String? locale]) =>
      _isEn(locale) ? 'New stock lot imported.' : 'Đã nhập kho lô hàng mới.';
  static String pKitchMsgInventoryReturned([String? locale]) =>
      _isEn(locale) ? 'Unused ingredients returned to stock.' : 'Đã hoàn trả nguyên liệu chưa dùng về kho.';
  static String pKitchMsgKitchenRequestSent([String? locale]) =>
      _isEn(locale) ? 'Kitchen request submitted.' : 'Đã gửi phiếu đề xuất nhà bếp.';
  static String pKitchMsgLotDisposed([String? locale]) =>
      _isEn(locale) ? 'Stock lot disposal recorded.' : 'Đã lập biên bản hủy lô hàng.';
  static String pKitchMsgMaintenanceLogged([String? locale]) =>
      _isEn(locale) ? 'Equipment maintenance log recorded.' : 'Đã ghi nhận nhật ký bảo dưỡng thiết bị.';
  static String pKitchMsgMenuAllergyFound(Object count, [String? locale]) => _isEn(locale)
      ? 'Detected ${count} allergy warning(s) in the menu!'
      : 'Phát hiện ${count} cảnh báo dị ứng trong thực đơn!';
  static String pKitchMsgMenuAllergySafe([String? locale]) => _isEn(locale)
      ? 'Menu is safe — no allergy conflicts detected.'
      : 'Thực đơn an toàn, không phát hiện xung đột dị ứng.';
  static String pKitchMsgMenuCloned([String? locale]) =>
      _isEn(locale) ? 'Menu cloned into a new draft.' : 'Đã sao chép thực đơn sang bản nháp mới.';
  static String pKitchMsgMenuCreated([String? locale]) =>
      _isEn(locale) ? 'Weekly menu created.' : 'Đã tạo thực đơn tuần mới.';
  static String pKitchMsgMenuSubmitted([String? locale]) =>
      _isEn(locale) ? 'Menu submitted to school leadership for approval.' : 'Đã gửi Ban Giám hiệu duyệt thực đơn.';
  static String pKitchMsgMenuUpdated([String? locale]) =>
      _isEn(locale) ? 'Weekly menu updated.' : 'Đã cập nhật thực đơn tuần.';
  static String pKitchMsgProcurementSent([String? locale]) =>
      _isEn(locale) ? 'Procurement request submitted.' : 'Đã gửi đề xuất mua sắm.';
  static String pKitchMsgReconciliationClosed([String? locale]) =>
      _isEn(locale) ? 'Daily meal reconciliation finalized.' : 'Đã chốt đối soát suất ăn cuối ngày.';
  static String pKitchMsgSafetyStepSaved(Object step, Object mealLabel, [String? locale]) => _isEn(locale)
      ? 'Saved Step ${step} food safety check (${mealLabel}).'
      : 'Đã lưu kiểm thực Bước ${step} (${mealLabel}).';
  static String pKitchMsgSampleCreated(Object dishName, [String? locale]) =>
      _isEn(locale) ? 'Saved 24h food sample for ${dishName}.' : 'Đã lưu mẫu thức ăn ${dishName} (24h).';
  static String pKitchMsgSampleDisposedNormal([String? locale]) =>
      _isEn(locale) ? 'Food sample safely disposed after 24h.' : 'Đã hủy mẫu lưu an toàn sau 24h.';
  static String pKitchMsgSampleStatusUpdated([String? locale]) => _isEn(locale)
      ? 'Updated sample sealing/lab testing status.'
      : 'Đã cập nhật trạng thái niêm phong/xét nghiệm mẫu.';
  static String pKitchMsgSupplierCreated(Object name, [String? locale]) =>
      _isEn(locale) ? 'Added supplier ${name}.' : 'Đã thêm nhà cung cấp ${name}.';
  static String pKitchNoPublishedMenuHint([String? locale]) => _isEn(locale)
      ? 'No Principal-approved and published menu is available for this date. Please submit the weekly menu and ask the Principal to approve & publish it before recording 3-step inspections or 24h food samples.'
      : 'Các bữa ăn ngày này chưa có thực đơn được Ban Giám hiệu phê duyệt và công bố. Vui lòng hoàn tất thực đơn tuần và đề nghị BGH duyệt trước khi ghi kiểm thực 3 bước hoặc lưu mẫu 24h.';
  static String pKitchNoPublishedMenuTitle([String? locale]) =>
      _isEn(locale) ? 'No published weekly menu yet' : 'Chưa có thực đơn tuần đã công bố';
  static String pKitchOther([String? locale]) => _isEn(locale) ? 'Other' : 'Khác';
  static String pKitchPartialAlerts([String? locale]) => _isEn(locale) ? 'FEFO stock alerts' : 'Cảnh báo kho FEFO';
  static String pKitchPartialEquipments([String? locale]) => _isEn(locale) ? 'Kitchen equipment' : 'Thiết bị bếp';
  static String pKitchPartialIngredients([String? locale]) =>
      _isEn(locale) ? 'Ingredient catalog' : 'Danh mục nguyên liệu';
  static String pKitchPartialLots([String? locale]) => _isEn(locale) ? 'Stock lot list' : 'Danh sách lô kho';
  static String pKitchPartialRequests([String? locale]) => _isEn(locale) ? 'Kitchen requests' : 'Đề xuất bếp';
  static String pKitchPartialSafety([String? locale]) => _isEn(locale) ? '3-step inspection' : 'Kiểm thực 3 bước';
  static String pKitchPartialSamples([String? locale]) => _isEn(locale) ? '24h food sample log' : 'Sổ lưu mẫu 24h';
  static String pKitchPartialSuppliers([String? locale]) => _isEn(locale) ? 'Suppliers' : 'Nhà cung cấp';
  static String pKitchPartialTx([String? locale]) => _isEn(locale) ? 'Stock transactions' : 'Giao dịch kho';
  static String pKitchProcApprovedL1([String? locale]) => _isEn(locale) ? 'Level 1 approved' : 'Đã duyệt cấp 1';
  static String pKitchProcApprovedL2([String? locale]) => _isEn(locale) ? 'Level 2 approved' : 'Đã duyệt cấp 2';
  static String pKitchProcPurchased([String? locale]) => _isEn(locale) ? 'Ordered' : 'Đã đặt hàng';
  static String pKitchReqTypeCleaning([String? locale]) => _isEn(locale) ? 'Cleaning supplies' : 'Vật tư vệ sinh';
  static String pKitchReqTypeEqNew([String? locale]) => _isEn(locale) ? 'New equipment' : 'Mua thiết bị mới';
  static String pKitchReqTypeEqRepair([String? locale]) => _isEn(locale) ? 'Equipment repair' : 'Sửa thiết bị';
  static String pKitchReqTypeIngredient([String? locale]) => _isEn(locale) ? 'Ingredient purchase' : 'Mua thực phẩm';
  static String pKitchReqTypeSpecialDiet([String? locale]) => _isEn(locale) ? 'Special diet' : 'Chế độ ăn đặc biệt';
  static String pKitchSample24hReady([String? locale]) =>
      _isEn(locale) ? '24h complete · Ready for disposal' : 'Đã đủ 24h · Có thể hủy thường';
  static String pKitchSample24hRemaining(Object hours, Object minutes, [String? locale]) =>
      _isEn(locale) ? '${hours}h ${minutes}m left until 24h' : 'Còn ${hours}g ${minutes}p mới đủ 24h';
  static String pKitchSampleDisposed([String? locale]) => _isEn(locale) ? 'Disposed after 24h' : 'Đã hủy sau 24h';
  static String pKitchSampleInvestigating([String? locale]) =>
      _isEn(locale) ? 'Sealed for inspection' : 'Niêm phong kiểm tra';
  static String pKitchSampleSentToLab([String? locale]) => _isEn(locale) ? 'Sent to lab' : 'Đã gửi xét nghiệm';
  static String pKitchSampleStored([String? locale]) => _isEn(locale) ? 'Stored' : 'Đang lưu mẫu';
  static String pKitchSeverityAnaphylaxis([String? locale]) => _isEn(locale) ? 'Anaphylaxis' : 'Sốc phản vệ';
  static String pKitchSeverityMild([String? locale]) => _isEn(locale) ? 'Mild' : 'Nhẹ';
  static String pKitchSeverityModerate([String? locale]) => _isEn(locale) ? 'Moderate' : 'Trung bình';
  static String pKitchSeveritySevere([String? locale]) => _isEn(locale) ? 'Severe' : 'Nghiêm trọng';
  static String pKitchStageHeld([String? locale]) => _isEn(locale) ? 'On hold for review' : 'Đang tạm giữ xử lý';
  static String pKitchStageProcessingChecked([String? locale]) =>
      _isEn(locale) ? 'Pass S2 · Cooking' : 'Đạt B2 · Chế biến';
  static String pKitchStageRawChecked([String? locale]) =>
      _isEn(locale) ? 'Pass S1 · Raw ingredients' : 'Đạt B1 · Nguyên liệu';
  static String pKitchStageReady([String? locale]) => _isEn(locale) ? 'All 3 steps passed' : 'Hoàn tất 3 bước';
  static String pKitchStageUnchecked([String? locale]) => _isEn(locale) ? 'Not inspected' : 'Chưa kiểm thực';
  static String pKitchStatusApproved([String? locale]) => _isEn(locale) ? 'Approved' : 'Đã duyệt';
  static String pKitchStatusCompleted([String? locale]) => _isEn(locale) ? 'Completed' : 'Hoàn tất';
  static String pKitchStatusPending([String? locale]) => _isEn(locale) ? 'Pending' : 'Chờ duyệt';
  static String pKitchStatusRejected([String? locale]) => _isEn(locale) ? 'Rejected' : 'Từ chối';
  static String pKitchSupActive([String? locale]) => _isEn(locale) ? 'Active' : 'Đang hợp tác';
  static String pKitchSupBlacklisted([String? locale]) => _isEn(locale) ? 'Flagged' : 'Cảnh báo';
  static String pKitchSupInactive([String? locale]) => _isEn(locale) ? 'Inactive' : 'Ngừng hợp tác';
  static String pKitchSupSuspended([String? locale]) => _isEn(locale) ? 'Suspended' : 'Tạm ngưng';
  static String pKitchTxAdjustment([String? locale]) => _isEn(locale) ? 'Stocktake adjustment' : 'Điều chỉnh kiểm kê';
  static String pKitchTxExport([String? locale]) => _isEn(locale) ? 'FEFO issue' : 'Xuất bếp FEFO';
  static String pKitchTxImport([String? locale]) => _isEn(locale) ? 'Stock in' : 'Nhập kho';
  static String pKitchTxReturn([String? locale]) => _isEn(locale) ? 'Return to stock' : 'Hoàn trả kho';
  static String pKitchTxSpoilage([String? locale]) =>
      _isEn(locale) ? 'Spoilage / expired disposal' : 'Hủy lô hỏng/hết hạn';
  static String pKitchUnitBox([String? locale]) => _isEn(locale) ? 'box' : 'hộp';
  static String pKitchUnitCan([String? locale]) => _isEn(locale) ? 'can' : 'lon';
  static String pKitchUnitPack([String? locale]) => _isEn(locale) ? 'pack' : 'gói';
  static String pKitchUnitPiece([String? locale]) => _isEn(locale) ? 'pc/item' : 'cái/quả';
  static String pKitchUnknown([String? locale]) => _isEn(locale) ? 'Unknown' : 'Chưa rõ';
  static String pPrinAdjEarlyCheckOut([String? locale]) => _isEn(locale) ? 'Early Check-Out' : 'Về sớm';
  static String pPrinAdjLateCheckIn([String? locale]) => _isEn(locale) ? 'Late Check-In' : 'Đi muộn';
  static String pPrinAdjManual([String? locale]) => _isEn(locale) ? 'Attendance Adjustment' : 'Điều chỉnh công';
  static String pPrinAdjMissingCheckIn([String? locale]) => _isEn(locale) ? 'Missing Check-In' : 'Thiếu giờ vào';
  static String pPrinAdjMissingCheckOut([String? locale]) => _isEn(locale) ? 'Missing Check-Out' : 'Thiếu giờ ra';
  static String pPrinAttExcused([String? locale]) => _isEn(locale) ? 'Excused Absence' : 'Nghỉ có phép';
  static String pPrinAttLate([String? locale]) => _isEn(locale) ? 'Late' : 'Đi muộn';
  static String pPrinAttPresent([String? locale]) => _isEn(locale) ? 'Present' : 'Có mặt';
  static String pPrinAttUnexcused([String? locale]) => _isEn(locale) ? 'Unexcused Absence' : 'Vắng không phép';
  static String pPrinAttUnmarked([String? locale]) => _isEn(locale) ? 'Not Marked' : 'Chưa điểm danh';
  static String pPrinAuditAnnouncement([String? locale]) => _isEn(locale) ? 'Announcement' : 'Thông báo';
  static String pPrinAuditContract([String? locale]) => _isEn(locale) ? 'Contract' : 'Hợp đồng';
  static String pPrinAuditLeave([String? locale]) => _isEn(locale) ? 'Leave' : 'Nghỉ phép';
  static String pPrinAuditPayroll([String? locale]) => _isEn(locale) ? 'Payroll' : 'Bảng lương';
  static String pPrinAuditSecurity([String? locale]) => _isEn(locale) ? 'Security' : 'An ninh';
  static String pPrinAuditShift([String? locale]) => _isEn(locale) ? 'Duty Shift' : 'Ca trực';
  static String pPrinAuditSrcApi([String? locale]) => _isEn(locale) ? 'API Integration' : 'Kết nối API';
  static String pPrinAuditSrcCron([String? locale]) => _isEn(locale) ? 'Scheduled Task' : 'Tác vụ định kỳ';
  static String pPrinAuditSrcDevice([String? locale]) => _isEn(locale) ? 'Attendance Device' : 'Thiết bị chấm công';
  static String pPrinAuditSrcMobile([String? locale]) => _isEn(locale) ? 'Mobile App' : 'Ứng dụng di động';
  static String pPrinAuditSrcWeb([String? locale]) => _isEn(locale) ? 'Web Admin Portal' : 'Cổng quản trị web';
  static String pPrinAuditTimekeeping([String? locale]) => _isEn(locale) ? 'Timekeeping' : 'Chấm công';
  static String pPrinCategoryEquipment([String? locale]) => _isEn(locale) ? 'Equipment' : 'Thiết bị';
  static String pPrinDayFri([String? locale]) => _isEn(locale) ? 'Friday' : 'Thứ 6';
  static String pPrinDayMon([String? locale]) => _isEn(locale) ? 'Monday' : 'Thứ 2';
  static String pPrinDaySat([String? locale]) => _isEn(locale) ? 'Saturday' : 'Thứ 7';
  static String pPrinDaySun([String? locale]) => _isEn(locale) ? 'Sunday' : 'Chủ nhật';
  static String pPrinDayThu([String? locale]) => _isEn(locale) ? 'Thursday' : 'Thứ 5';
  static String pPrinDayTue([String? locale]) => _isEn(locale) ? 'Tuesday' : 'Thứ 3';
  static String pPrinDayWed([String? locale]) => _isEn(locale) ? 'Wednesday' : 'Thứ 4';
  static String pPrinDecisionExpense([String? locale]) => _isEn(locale) ? 'Operating Expense' : 'Chi vận hành';
  static String pPrinDecisionPayroll([String? locale]) => _isEn(locale) ? 'Payroll' : 'Lương';
  static String pPrinDecisionProfile([String? locale]) => _isEn(locale) ? 'Profile' : 'Hồ sơ';
  static String pPrinDecisionRefund([String? locale]) => _isEn(locale) ? 'Refund' : 'Hoàn phí';
  static String pPrinDirDirective([String? locale]) => _isEn(locale) ? 'Directive' : 'Chỉ đạo';
  static String pPrinDirGeneral([String? locale]) => _isEn(locale) ? 'General Announcement' : 'Thông báo chung';
  static String pPrinDirMeeting([String? locale]) => _isEn(locale) ? 'Meeting' : 'Lịch họp';
  static String pPrinEmergencyMode([String? locale]) => _isEn(locale) ? 'Emergency Mode' : 'Chế độ khẩn cấp';
  static String pPrinExpenseMaintenance([String? locale]) =>
      _isEn(locale) ? 'Maintenance & Repairs' : 'Bảo trì & Sửa chữa';
  static String pPrinExpenseMarketing([String? locale]) =>
      _isEn(locale) ? 'Admissions & Marketing' : 'Tuyển sinh & Truyền thông';
  static String pPrinExpenseOther([String? locale]) => _isEn(locale) ? 'Other Expenses' : 'Chi khác';
  static String pPrinExpenseRent([String? locale]) => _isEn(locale) ? 'Rent & Facilities' : 'Mặt bằng';
  static String pPrinExpenseServices([String? locale]) => _isEn(locale) ? 'Outsourced Services' : 'Dịch vụ thuê ngoài';
  static String pPrinExpenseSupplies([String? locale]) =>
      _isEn(locale) ? 'Supplies & Stationery' : 'Vật tư & Văn phòng phẩm';
  static String pPrinExpenseUtilities([String? locale]) => _isEn(locale) ? 'Utilities' : 'Điện nước & Tiện ích';
  static String pPrinFallbackClass([String? locale]) => _isEn(locale) ? 'Class' : 'Lớp';
  static String pPrinFallbackIngredient([String? locale]) => _isEn(locale) ? 'Ingredient' : 'Nguyên liệu';
  static String pPrinFallbackLineItem([String? locale]) => _isEn(locale) ? 'Item' : 'Hạng mục';
  static String pPrinFallbackStaff([String? locale]) => _isEn(locale) ? 'Staff' : 'Nhân sự';
  static String pPrinFallbackStudent([String? locale]) => _isEn(locale) ? 'Student' : 'Học sinh';
  static String pPrinFieldAddress([String? locale]) => _isEn(locale) ? 'Contact Address' : 'Địa chỉ liên hệ';
  static String pPrinFieldAllergies([String? locale]) => _isEn(locale) ? 'Food Allergies' : 'Dị ứng thực phẩm';
  static String pPrinFieldAuthorizedPickups([String? locale]) =>
      _isEn(locale) ? 'Authorized Pickups' : 'Người đón ủy quyền';
  static String pPrinFieldBirthDate([String? locale]) => _isEn(locale) ? 'Date of Birth' : 'Ngày sinh';
  static String pPrinFieldBloodType([String? locale]) => _isEn(locale) ? 'Blood Type' : 'Nhóm máu';
  static String pPrinFieldDisease([String? locale]) => _isEn(locale) ? 'Medical History' : 'Tiền sử bệnh lý';
  static String pPrinFieldEmergencyContact([String? locale]) =>
      _isEn(locale) ? 'Emergency Contact' : 'Liên hệ khẩn cấp';
  static String pPrinFieldFullName([String? locale]) => _isEn(locale) ? 'Student Full Name' : 'Họ tên học sinh';
  static String pPrinFieldGender([String? locale]) => _isEn(locale) ? 'Gender' : 'Giới tính';
  static String pPrinFieldParentName([String? locale]) => _isEn(locale) ? 'Parent Full Name' : 'Họ tên phụ huynh';
  static String pPrinFieldParentPhone([String? locale]) => _isEn(locale) ? 'Parent Phone' : 'SĐT phụ huynh';
  static String pPrinIncidentAccident([String? locale]) => _isEn(locale) ? 'Accident / Collision' : 'Tai nạn / va chạm';
  static String pPrinIncidentChildSafety([String? locale]) => _isEn(locale) ? 'Child Safety' : 'An toàn trẻ';
  static String pPrinIncidentEquipment([String? locale]) => _isEn(locale) ? 'Equipment Issue' : 'Sự cố thiết bị';
  static String pPrinIncidentFire([String? locale]) => _isEn(locale) ? 'Fire / Smoke' : 'Cháy / khói';
  static String pPrinIncidentInvalidPicker([String? locale]) =>
      _isEn(locale) ? 'Invalid Pickup Person' : 'Người đón không hợp lệ';
  static String pPrinIncidentLostProperty([String? locale]) => _isEn(locale) ? 'Lost Property' : 'Thất lạc tài sản';
  static String pPrinIncidentOther([String? locale]) => _isEn(locale) ? 'Other Incident' : 'Sự cố khác';
  static String pPrinIncidentStatusClosed([String? locale]) => _isEn(locale) ? 'Closed' : 'Đã đóng';
  static String pPrinIncidentStatusHandedOver([String? locale]) => _isEn(locale) ? 'Handed Over' : 'Đã bàn giao';
  static String pPrinIncidentStatusInProgress([String? locale]) => _isEn(locale) ? 'In Progress' : 'Đang xử lý';
  static String pPrinIncidentStatusOpen([String? locale]) => _isEn(locale) ? 'Newly Reported' : 'Mới ghi nhận';
  static String pPrinIncidentTraffic([String? locale]) =>
      _isEn(locale) ? 'School Gate Traffic' : 'Giao thông cổng trường';
  static String pPrinIncidentUnauthorized([String? locale]) =>
      _isEn(locale) ? 'Unauthorized Person' : 'Người lạ xâm nhập';
  static String pPrinInsufficientData([String? locale]) => _isEn(locale) ? 'Insufficient data' : 'Chưa đủ dữ liệu';
  static String pPrinItemCount(int count, [String? locale]) => _isEn(locale) ? '${count} items' : '${count} mục';
  static String pPrinKitchenCleaningSupplies([String? locale]) =>
      _isEn(locale) ? 'Cleaning Supplies' : 'Vật tư vệ sinh';
  static String pPrinKitchenEquipmentNew([String? locale]) =>
      _isEn(locale) ? 'New Equipment Purchase' : 'Mua thiết bị mới';
  static String pPrinKitchenEquipmentRepair([String? locale]) =>
      _isEn(locale) ? 'Kitchen Equipment Repair' : 'Sửa thiết bị bếp';
  static String pPrinKitchenIngredientPurchase([String? locale]) =>
      _isEn(locale) ? 'Ingredient Purchase' : 'Mua nguyên liệu';
  static String pPrinKitchenOther([String? locale]) => _isEn(locale) ? 'Kitchen Request' : 'Đề xuất bếp';
  static String pPrinKitchenSpecialDiet([String? locale]) => _isEn(locale) ? 'Special Diet' : 'Chế độ ăn đặc biệt';
  static String pPrinLeaveAnnual([String? locale]) => _isEn(locale) ? 'Annual Leave' : 'Nghỉ phép năm';
  static String pPrinLeaveCompensatory([String? locale]) => _isEn(locale) ? 'Compensatory Leave' : 'Nghỉ bù';
  static String pPrinLeaveMaternity([String? locale]) => _isEn(locale) ? 'Maternity Leave' : 'Nghỉ thai sản';
  static String pPrinLeavePersonal([String? locale]) => _isEn(locale) ? 'Personal Leave' : 'Việc riêng';
  static String pPrinLeaveSick([String? locale]) => _isEn(locale) ? 'Sick Leave' : 'Nghỉ ốm';
  static String pPrinLeaveUnpaid([String? locale]) => _isEn(locale) ? 'Unpaid Leave' : 'Nghỉ không lương';
  static String pPrinMainCampus([String? locale]) => _isEn(locale) ? 'Main Campus' : 'Cơ sở chính';
  static String pPrinMealAfternoonSnack([String? locale]) => _isEn(locale) ? 'Afternoon Snack' : 'Phụ chiều';
  static String pPrinMealBreakfast([String? locale]) => _isEn(locale) ? 'Breakfast' : 'Bữa sáng';
  static String pPrinMealLunch([String? locale]) => _isEn(locale) ? 'Lunch' : 'Bữa trưa';
  static String pPrinMealMorningSnack([String? locale]) => _isEn(locale) ? 'Morning Snack' : 'Phụ sáng';
  static String pPrinMsgClassroomCreated([String? locale]) =>
      _isEn(locale) ? 'New classroom created' : 'Đã tạo lớp học mới';
  static String pPrinMsgDirectiveSent([String? locale]) =>
      _isEn(locale) ? 'Internal announcement sent' : 'Đã gửi thông báo nội bộ';
  static String pPrinMsgEmergencyResolved([String? locale]) =>
      _isEn(locale) ? 'Emergency mode ended' : 'Đã kết thúc chế độ khẩn cấp';
  static String pPrinMsgExpenseApproved([String? locale]) =>
      _isEn(locale) ? 'Expense request approved' : 'Đã duyệt đề nghị chi';
  static String pPrinMsgExpenseRejected([String? locale]) =>
      _isEn(locale) ? 'Expense request rejected' : 'Đã từ chối đề nghị chi';
  static String pPrinMsgFeedbackResponded([String? locale]) =>
      _isEn(locale) ? 'Response sent to parent' : 'Đã gửi phản hồi tới phụ huynh';
  static String pPrinMsgHomeroomAssigned([String? locale]) =>
      _isEn(locale) ? 'Homeroom teacher assigned' : 'Đã phân công giáo viên chủ nhiệm';
  static String pPrinMsgHomeroomUnassigned([String? locale]) =>
      _isEn(locale) ? 'Homeroom teacher unassigned' : 'Đã bỏ phân công GVCN';
  static String pPrinMsgIncidentAcknowledged([String? locale]) =>
      _isEn(locale) ? 'Incident alert acknowledged' : 'Đã tiếp nhận cảnh báo sự cố';
  static String pPrinMsgIncidentClosed([String? locale]) =>
      _isEn(locale) ? 'Security incident closed' : 'Đã đóng sự cố an ninh';
  static String pPrinMsgIncidentInstructionAdded([String? locale]) =>
      _isEn(locale) ? 'Management instruction recorded for incident' : 'Đã ghi chỉ đạo quản lý cho sự cố';
  static String pPrinMsgKitchenReqApproved([String? locale]) =>
      _isEn(locale) ? 'Kitchen request approved' : 'Đã duyệt đề xuất bếp';
  static String pPrinMsgKitchenReqRejected([String? locale]) =>
      _isEn(locale) ? 'Kitchen request rejected' : 'Đã từ chối đề xuất bếp';
  static String pPrinMsgMenuApproved([String? locale]) =>
      _isEn(locale) ? 'Menu approved and published' : 'Đã phê duyệt và công bố thực đơn';
  static String pPrinMsgMenuReturned([String? locale]) =>
      _isEn(locale) ? 'Menu returned to draft' : 'Đã trả thực đơn về bản nháp';
  static String pPrinMsgPayrollConfirmed([String? locale]) =>
      _isEn(locale) ? 'Payroll confirmed' : 'Đã xác nhận bảng lương';
  static String pPrinMsgPayrollReopened([String? locale]) =>
      _isEn(locale) ? 'Payslip reopened' : 'Đã mở lại phiếu lương';
  static String pPrinMsgPeriodClosed([String? locale]) =>
      _isEn(locale) ? 'Accounting period closed' : 'Đã chốt kỳ kế toán';
  static String pPrinMsgPeriodReopened([String? locale]) =>
      _isEn(locale) ? 'Accounting period reopened' : 'Đã mở lại kỳ kế toán';
  static String pPrinMsgProcurementApproved([String? locale]) =>
      _isEn(locale) ? 'Procurement request approved' : 'Đã phê duyệt đề xuất mua sắm';
  static String pPrinMsgProcurementRejected([String? locale]) =>
      _isEn(locale) ? 'Procurement request rejected' : 'Đã từ chối đề xuất mua sắm';
  static String pPrinMsgProfileChangeApproved([String? locale]) =>
      _isEn(locale) ? 'Profile update approved' : 'Đã duyệt cập nhật hồ sơ';
  static String pPrinMsgProfileChangeRejected([String? locale]) =>
      _isEn(locale) ? 'Profile update rejected' : 'Đã từ chối cập nhật hồ sơ';
  static String pPrinMsgRefundApproved([String? locale]) =>
      _isEn(locale) ? 'Tuition refund approved' : 'Đã duyệt yêu cầu hoàn học phí';
  static String pPrinMsgRefundRejected([String? locale]) =>
      _isEn(locale) ? 'Tuition refund rejected' : 'Đã từ chối yêu cầu hoàn học phí';
  static String pPrinMsgStaffLeaveApproved([String? locale]) =>
      _isEn(locale) ? 'Staff leave request approved' : 'Đã duyệt đơn nghỉ phép';
  static String pPrinMsgStaffLeaveRejected([String? locale]) =>
      _isEn(locale) ? 'Staff leave request rejected' : 'Đã từ chối đơn nghỉ phép';
  static String pPrinMsgStudentLeaveApproved([String? locale]) =>
      _isEn(locale) ? 'Student leave request approved' : 'Đã duyệt đơn nghỉ học sinh';
  static String pPrinMsgStudentLeaveRejected([String? locale]) =>
      _isEn(locale) ? 'Student leave request rejected' : 'Đã từ chối đơn nghỉ học sinh';
  static String pPrinMsgStudentStatusUpdated([String? locale]) =>
      _isEn(locale) ? 'Student status updated' : 'Đã cập nhật trạng thái học sinh';
  static String pPrinMsgStudentTransferred([String? locale]) =>
      _isEn(locale) ? 'Student transferred to new class' : 'Đã chuyển lớp học sinh';
  static String pPrinMsgTimekeepingApproved([String? locale]) =>
      _isEn(locale) ? 'Attendance adjustment approved' : 'Đã duyệt bổ sung chấm công';
  static String pPrinMsgTimekeepingRejected([String? locale]) =>
      _isEn(locale) ? 'Attendance adjustment rejected' : 'Đã từ chối bổ sung chấm công';
  static String pPrinNoWeeklyMenuPublished([String? locale]) =>
      _isEn(locale) ? 'No menu published for this week' : 'Chưa công bố thực đơn tuần này';
  static String pPrinOther([String? locale]) => _isEn(locale) ? 'Other' : 'Khác';
  static String pPrinPayrollConfirmed([String? locale]) => _isEn(locale) ? 'Confirmed' : 'Đã xác nhận';
  static String pPrinPayrollDraft([String? locale]) => _isEn(locale) ? 'Draft' : 'Bản nháp';
  static String pPrinPayrollPaid([String? locale]) => _isEn(locale) ? 'Paid' : 'Đã chi trả';
  static String pPrinPayrollReviewed([String? locale]) => _isEn(locale) ? 'Reviewed' : 'Đã đối soát';
  static String pPrinPriorityHigh([String? locale]) => _isEn(locale) ? 'High Priority' : 'Ưu tiên cao';
  static String pPrinPriorityLow([String? locale]) => _isEn(locale) ? 'Low' : 'Thấp';
  static String pPrinPriorityNormal([String? locale]) => _isEn(locale) ? 'Normal' : 'Bình thường';
  static String pPrinPriorityUrgent([String? locale]) => _isEn(locale) ? 'Urgent' : 'Khẩn cấp';
  static String pPrinProcCleaning([String? locale]) => _isEn(locale) ? 'Cleaning' : 'Vệ sinh';
  static String pPrinProcFood([String? locale]) => _isEn(locale) ? 'Food & Ingredients' : 'Thực phẩm';
  static String pPrinProcFurniture([String? locale]) => _isEn(locale) ? 'Classroom Furniture' : 'Nội thất lớp học';
  static String pPrinProcIt([String? locale]) => _isEn(locale) ? 'IT Equipment' : 'Thiết bị CNTT';
  static String pPrinProcStationery([String? locale]) => _isEn(locale) ? 'Stationery' : 'Văn phòng phẩm';
  static String pPrinProcSupplies([String? locale]) => _isEn(locale) ? 'Supplies' : 'Vật tư';
  static String pPrinProcToy([String? locale]) => _isEn(locale) ? 'Educational Toys' : 'Đồ chơi giáo dục';
  static String pPrinReportAcademic([String? locale]) => _isEn(locale) ? 'Academic' : 'Chuyên môn';
  static String pPrinReportAttendance([String? locale]) => _isEn(locale) ? 'Attendance' : 'Điểm danh';
  static String pPrinReportClass([String? locale]) => _isEn(locale) ? 'Classrooms' : 'Lớp học';
  static String pPrinReportFinance([String? locale]) => _isEn(locale) ? 'Finance' : 'Tài chính';
  static String pPrinReportGeneral([String? locale]) => _isEn(locale) ? 'Summary' : 'Tổng hợp';
  static String pPrinReportStudent([String? locale]) => _isEn(locale) ? 'Students' : 'Học sinh';
  static String pPrinRoleAccountant([String? locale]) => _isEn(locale) ? 'Accountant' : 'Kế toán';
  static String pPrinRoleAdmin([String? locale]) => _isEn(locale) ? 'Administrator' : 'Quản trị';
  static String pPrinRoleGuard([String? locale]) => _isEn(locale) ? 'Security' : 'Bảo vệ';
  static String pPrinRoleHr([String? locale]) => _isEn(locale) ? 'HR' : 'Nhân sự';
  static String pPrinRoleKitchen([String? locale]) => _isEn(locale) ? 'Kitchen / Nutrition' : 'Bếp / Dinh dưỡng';
  static String pPrinRolePrincipal([String? locale]) => _isEn(locale) ? 'School Board' : 'Ban Giám hiệu';
  static String pPrinRoleSystem([String? locale]) => _isEn(locale) ? 'System' : 'Hệ thống';
  static String pPrinRoleTeacher([String? locale]) => _isEn(locale) ? 'Teacher' : 'Giáo viên';
  static String pPrinRoleVicePrincipal([String? locale]) => _isEn(locale) ? 'Vice Principal' : 'Phó Hiệu trưởng';
  static String pPrinStatusUnknown([String? locale]) => _isEn(locale) ? 'Unknown' : 'Không xác định';
  static String pPrinUnassigned([String? locale]) => _isEn(locale) ? 'Unassigned' : 'Chưa phân công';
  static String pPrinUnassignedClass([String? locale]) => _isEn(locale) ? 'Unassigned Class' : 'Chưa xếp lớp';
  static String pPrinVpNoFinanceAccess([String? locale]) => _isEn(locale)
      ? 'Vice Principal is not authorized to access consolidated finance.'
      : 'Phó Hiệu trưởng không có quyền truy cập tài chính tổng hợp.';
  static String pPrinVpNoFinanceApproval([String? locale]) => _isEn(locale)
      ? 'Vice Principal is not authorized to approve finance or payroll.'
      : 'Phó Hiệu trưởng không có quyền phê duyệt tài chính/lương.';
  static String pPrinWeekSearchTerm(int week, [String? locale]) => _isEn(locale) ? 'week ${week}' : 'tuần ${week}';
  static String pPushChatBodyGeneric(int count, [String? locale]) =>
      _isEn(locale) ? 'You have ${count} unread messages' : 'Bạn có ${count} tin nhắn chưa đọc';
  static String pPushChatBodyWithStudent(String student, int count, [String? locale]) =>
      _isEn(locale) ? 'Regarding ${student} (${count} unread)' : 'Trao đổi về bé ${student} (${count} tin chưa đọc)';
  static String pPushChatTitle(String sender, [String? locale]) =>
      _isEn(locale) ? 'New message from ${sender}' : 'Tin nhắn mới từ ${sender}';
  static String pPushOtpMaskedNotice([String? locale]) => _isEn(locale)
      ? 'Pickup verification code ready — tap to view securely in the app.'
      : 'Đã có mã xác nhận đón bé — chạm để mở an toàn trong ứng dụng.';
  static String pPushSchoolDefaultTitle([String? locale]) =>
      _isEn(locale) ? 'Update from Kindexa' : 'Thông báo từ Kindexa';
  static String pTaskActionAccepted([String? locale]) => _isEn(locale) ? 'Accepted' : 'Tiếp nhận';
  static String pTaskActionAssigned([String? locale]) => _isEn(locale) ? 'Assigned' : 'Phân công';
  static String pTaskActionCompleted([String? locale]) => _isEn(locale) ? 'Completed' : 'Hoàn tất';
  static String pTaskActionCreated([String? locale]) => _isEn(locale) ? 'Task created' : 'Tạo nhiệm vụ';
  static String pTaskActionProgressUpdated([String? locale]) => _isEn(locale) ? 'Progress updated' : 'Cập nhật tiến độ';
  static String pTaskActionReopened([String? locale]) => _isEn(locale) ? 'Reopened' : 'Mở lại';
  static String pTaskActionReviewed([String? locale]) => _isEn(locale) ? 'Review requested' : 'Yêu cầu xem lại';
  static String pTaskCreatedFeedback([String? locale]) =>
      _isEn(locale) ? 'New task assigned to the department.' : 'Đã giao nhiệm vụ mới cho bộ phận.';
  static String pTaskDeptAccountant([String? locale]) => _isEn(locale) ? 'Accounting' : 'Kế toán';
  static String pTaskDeptChef([String? locale]) => _isEn(locale) ? 'Kitchen / Nutrition' : 'Bếp / Dinh dưỡng';
  static String pTaskDeptGuard([String? locale]) => _isEn(locale) ? 'Gate Security' : 'Bảo vệ cổng';
  static String pTaskDeptHr([String? locale]) => _isEn(locale) ? 'Human Resources (HR)' : 'Nhân sự (HR)';
  static String pTaskDeptTeacher([String? locale]) => _isEn(locale) ? 'Teachers' : 'Giáo viên';
  static String pTaskPriorityHigh([String? locale]) => _isEn(locale) ? 'High priority' : 'Ưu tiên cao';
  static String pTaskPriorityNormal([String? locale]) => _isEn(locale) ? 'Normal' : 'Bình thường';
  static String pTaskPriorityUrgent([String? locale]) => _isEn(locale) ? 'Urgent' : 'Khẩn cấp';
  static String pTaskSourceGeneral([String? locale]) => _isEn(locale) ? 'General task' : 'Nhiệm vụ chung';
  static String pTaskSourceIncident([String? locale]) => _isEn(locale) ? 'Incident' : 'Sự cố';
  static String pTaskSourceLeave([String? locale]) => _isEn(locale) ? 'Leave request' : 'Nghỉ phép';
  static String pTaskSourceOperatingExpense([String? locale]) => _isEn(locale) ? 'Operating expense' : 'Chi vận hành';
  static String pTaskSourcePayroll([String? locale]) => _isEn(locale) ? 'Payroll' : 'Bảng lương';
  static String pTaskSourceProfileChange([String? locale]) => _isEn(locale) ? 'Profile update' : 'Cập nhật hồ sơ';
  static String pTaskSourceRecruitment([String? locale]) => _isEn(locale) ? 'Recruitment' : 'Tuyển dụng';
  static String pTaskSourceRefund([String? locale]) => _isEn(locale) ? 'Tuition refund' : 'Hoàn học phí';
  static String pTaskStatusCompleted([String? locale]) => _isEn(locale) ? 'Completed' : 'Đã hoàn tất';
  static String pTaskStatusInProgress([String? locale]) => _isEn(locale) ? 'In progress' : 'Đang xử lý';
  static String pTaskStatusNeedsReview([String? locale]) => _isEn(locale) ? 'Needs review' : 'Cần xem lại';
  static String pTaskStatusPendingAcceptance([String? locale]) =>
      _isEn(locale) ? 'Pending acceptance' : 'Chờ tiếp nhận';
  static String pTaskUpdatedFeedback([String? locale]) =>
      _isEn(locale) ? 'Task progress updated.' : 'Đã cập nhật tiến độ nhiệm vụ.';
}
