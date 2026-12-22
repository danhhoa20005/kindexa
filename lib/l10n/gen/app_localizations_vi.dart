// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get acctNotifications => 'Thông báo';

  @override
  String get acctFinanceNotificationsSemantic => 'Thông báo tài chính';

  @override
  String get acctPendingTxTitle => 'Giao dịch cần xử lý';

  @override
  String get acctPendingTxSubtitle => 'Hoàn phí, mua sắm, vận hành, lương đã duyệt chờ giải ngân & bút toán cần rà';

  @override
  String get acctAlertsTitle => 'Cảnh báo tài chính';

  @override
  String get acctAlertsSubtitle =>
      'Rà soát nợ quá hạn, chứng từ thiếu, chênh lệch đối soát và phiếu lương cần kiểm tra';

  @override
  String get acctQuickReportTitle => 'Báo cáo nhanh';

  @override
  String get acctQuickReportSubtitle => 'So sánh thu chi 3 tháng gần nhất và xem kho báo cáo định kỳ đã lưu';

  @override
  String get acctStudentTuitionLookupTitle => 'Tra cứu học phí trẻ';

  @override
  String get acctStudentTuitionLookupSubtitle =>
      'Mở danh sách hóa đơn kỳ này để xem hồ sơ học phí nhiều kỳ của từng bé';

  @override
  String get acctFinanceSystemNotifsTitle => 'Thông báo tài chính & hệ thống';

  @override
  String get acctFinanceSystemNotifsSubtitle => 'Xem thông báo duyệt hoàn phí, duyệt chi và nhắc việc';

  @override
  String get acctBoardTasksTitle => 'Nhiệm vụ Ban Giám hiệu';

  @override
  String get acctBoardTasksSubtitle => 'Theo dõi và cập nhật tiến độ đầu việc được giao cho phòng Kế toán';

  @override
  String get acctHomeEyebrow => 'KẾ TOÁN HỌC PHÍ';

  @override
  String get acctHomeTitle => 'Tổng quan tài chính';

  @override
  String get acctHomeSubtitle => 'Theo dõi thu học phí, công nợ, mua sắm & quỹ lương theo từng kỳ.';

  @override
  String get acctHeroCollectedEyebrow => 'TỔNG THỰC THU KỲ NÀY';

  @override
  String get acctNotLoaded => 'Chưa tải được';

  @override
  String acctHeroInvoiceSummary(Object paid, Object total, Object partial) {
    return '$paid/$total hóa đơn thu đủ · $partial thu một phần';
  }

  @override
  String acctHeroFinanceReportFailed(Object period) {
    return 'Chưa tải được báo cáo học phí kỳ $period';
  }

  @override
  String get acctHeroDefaultSubtitle => 'Cân đối thu học phí, công nợ và quỹ chi tiêu tháng';

  @override
  String acctPeriodBadge(Object period) {
    return 'Kỳ $period';
  }

  @override
  String get acctKpiTotalBilled => 'Tổng phải thu';

  @override
  String get acctKpiTuitionCollected => 'Đã thu học phí';

  @override
  String get acctKpiRemainingDebt => 'Công nợ còn lại';

  @override
  String get acctKpiTotalOutflow => 'Tổng chi & Lương';

  @override
  String get acctSectionControlQuick => 'Điều hành & Kiểm soát nhanh';

  @override
  String get acctSectionQuickActions => 'Tác vụ kế toán nhanh';

  @override
  String get acctQuickTileTuition => 'Học phí';

  @override
  String get acctQuickTileExpensesPayroll => 'Chi & Lương';

  @override
  String get acctQuickTileCashbook => 'Sổ quỹ';

  @override
  String get acctQuickTileTimekeeping => 'Chấm công';

  @override
  String get acctQuickTileWorkSchedule => 'Lịch làm việc';

  @override
  String get acctSectionClassCollection => 'Tỷ lệ thu học phí theo lớp';

  @override
  String get acctSectionCommitments => 'Cam kết mua sắm & Chi trả kỳ';

  @override
  String get acctSectionQuickLinks => 'Lối tắt nhanh';

  @override
  String get acctRemindOverdueTitle => 'Nhắc học phí quá hạn';

  @override
  String get acctRemindDebtTitle => 'Nhắc đóng học phí';

  @override
  String acctRemindOverdueMsg(Object period) {
    return 'Gửi thông báo nhắc phụ huynh các hóa đơn đã quá hạn trong kỳ $period?';
  }

  @override
  String acctRemindAllDebtMsg(Object period) {
    return 'Gửi thông báo nhắc phụ huynh tất cả hóa đơn còn nợ trong kỳ $period?';
  }

  @override
  String get acctSendNotification => 'Gửi thông báo';

  @override
  String get acctDeleteFeeScheduleTitle => 'Xóa biểu phí mẫu?';

  @override
  String acctDeleteFeeScheduleMsg(Object scope, Object period) {
    return 'Xóa biểu phí $scope kỳ $period. Hóa đơn đã lập sẽ không bị ảnh hưởng.';
  }

  @override
  String get acctDeleteFeeScheduleConfirm => 'Xóa biểu phí';

  @override
  String get acctTuitionPageTitle => 'Học phí & Thu tiền';

  @override
  String get acctInvoicesLabel => 'Hóa đơn';

  @override
  String get acctUnpaidDebtLabel => 'Còn nợ';

  @override
  String get acctRefundLabel => 'Hoàn phí';

  @override
  String get acctDebtsAndFeesTab => 'Công nợ · Phí';

  @override
  String get acctPayRefundAction => 'Chi trả hoàn phí';

  @override
  String get acctSubmitForPrincipalTitle => 'Chuyển chờ Hiệu trưởng duyệt?';

  @override
  String acctSubmitForPrincipalMsg(Object employee, Object month, Object year) {
    return 'Xác nhận đã đối soát đầy đủ phiếu lương của $employee kỳ $month/$year?';
  }

  @override
  String get acctSubmitForApproval => 'Chuyển duyệt';

  @override
  String get acctPayrollProgressTitle => 'Tiến độ xử lý phiếu lương';

  @override
  String acctPayslipsCount(Object count) {
    return '$count phiếu';
  }

  @override
  String get acctMeterPaid => 'Đã chi';

  @override
  String get acctMeterAwaitingPay => 'Chờ chi';

  @override
  String get acctMeterAwaitingPrincipal => 'Chờ HT';

  @override
  String get acctMeterDraft => 'Nháp';

  @override
  String get acctExpenseBreakdownTitle => 'Phân bổ chi mua sắm & vận hành';

  @override
  String get acctProcurementLabel => 'Mua sắm';

  @override
  String get acctOperatingLabel => 'Vận hành';

  @override
  String get acctExpensesPayrollPageTitle => 'Chi phí & Bảng lương';

  @override
  String get acctPayslipsStatLabel => 'Phiếu lương';

  @override
  String get acctPurchaseOrdersStatLabel => 'Đơn mua';

  @override
  String get acctExpenseRequestsStatLabel => 'Đề xuất chi';

  @override
  String get acctPayrollLabel => 'Bảng lương';

  @override
  String get acctPurchaseExpensesLabel => 'Chi mua sắm';

  @override
  String get acctOperatingExpensesLabel => 'Chi vận hành';

  @override
  String get acctPoDeliveredWaitingTitle => 'Đơn mua sắm đã giao chờ chi';

  @override
  String get acctRecordPurchaseExpense => 'Ghi nhận chi mua sắm';

  @override
  String get acctOperatingRequestTitle => 'Đề xuất chi vận hành';

  @override
  String get acctDisburseApprovedAction => 'Chi khoản đã duyệt';

  @override
  String get acctCashbookPageTitle => 'Sổ quỹ & Đối soát';

  @override
  String get acctEntriesStatLabel => 'Bút toán';

  @override
  String get acctReconciliationStatLabel => 'Đối soát';

  @override
  String get acctAuditLogStatLabel => 'Nhật ký';

  @override
  String get acctPendingTxButton => 'Giao dịch chờ xử lý';

  @override
  String get acctCashbookReconTab => 'Sổ quỹ · Đối soát';

  @override
  String get acctPayrollAuditTab => 'Nhật ký lương';

  @override
  String acctPartialLoadBanner(Object sources) {
    return 'Chưa tải được một phần dữ liệu: $sources. Các chỉ số thiếu không hiển thị 0 đ.';
  }

  @override
  String get acctRetry => 'Thử lại';

  @override
  String get acctActionRequired => 'Cần xử lý';

  @override
  String get acctPeriodPriority => 'Ưu tiên kỳ này';

  @override
  String get acctStatusStable => 'Ổn định';

  @override
  String get acctOverdueNotLoaded => 'Quá hạn: Chưa tải được';

  @override
  String acctOverdueValue(Object amount) {
    return 'Quá hạn: $amount';
  }

  @override
  String get acctProcurementNotLoaded => 'Mua sắm: Chưa tải được';

  @override
  String acctProcurementSummaryChip(Object reqCount, Object orderCount, Object amount) {
    return 'Mua sắm: $reqCount đề xuất · $orderCount đơn ($amount)';
  }

  @override
  String get acctFindTuition => 'Tìm học phí';

  @override
  String get acctOverduePriorityHint => 'Ưu tiên rà soát công nợ quá hạn và gửi nhắc đóng học phí trước khi chốt kỳ.';

  @override
  String get acctCashflowNotLoaded => 'Chưa tải được dữ liệu cơ cấu Thu · Nợ · Chi cho kỳ này.';

  @override
  String get acctCashflowMixTitle => 'Cơ cấu Thu · Nợ · Chi';

  @override
  String get acctPartialData => 'Một phần dữ liệu';

  @override
  String get acctCollectedShort => 'Đã thu';

  @override
  String get acctDebtShort => 'Công nợ';

  @override
  String get acctExpensesShort => 'Chi phí';

  @override
  String get acctCollectionByClassChart => 'Thu học phí theo lớp';

  @override
  String get acctPeriodCashflowChart => 'Dòng tiền thu chi kỳ này';

  @override
  String get acctClassPrefix => 'Lớp ';

  @override
  String acctStudentsPaidDelta(Object paid, Object total) {
    return '$paid/$total bé';
  }

  @override
  String get acctBarTuitionShort => 'Thu HP';

  @override
  String get acctBarTuitionFull => 'Thu học phí';

  @override
  String get acctBarOperatingShort => 'V.Hành';

  @override
  String get acctBarPayrollShort => 'Lương';

  @override
  String get acctBarPayrollFull => 'Chi lương';

  @override
  String acctClassRateSummary(Object percent, Object paid, Object total) {
    return '$percent% · $paid/$total bé';
  }

  @override
  String acctCollectedAmount(Object amount) {
    return 'Đã thu: $amount';
  }

  @override
  String acctRemainingAmount(Object amount) {
    return 'Còn nợ: $amount';
  }

  @override
  String get acctPendingPurchaseReq => 'Đề xuất mua chờ duyệt';

  @override
  String acctPendingPurchaseReqCount(Object count) {
    return 'Đề xuất mua chờ duyệt ($count)';
  }

  @override
  String get acctCommittedPo => 'Đơn đặt mua cam kết';

  @override
  String acctCommittedPoCount(Object count) {
    return 'Đơn đặt mua cam kết ($count)';
  }

  @override
  String get acctPurchaseSpentPeriod => 'Đã chi mua sắm kỳ này';

  @override
  String get acctOperatingSpentPeriod => 'Đã chi vận hành kỳ này';

  @override
  String get acctTotalPayrollFund => 'Tổng quỹ lương';

  @override
  String acctTotalPayrollFundCount(Object count) {
    return 'Tổng quỹ lương ($count NV)';
  }

  @override
  String get acctOpenTuitionTab => 'Mở Học phí & Công nợ';

  @override
  String get acctOpenExpensesTab => 'Mở Chi phí & Bảng lương';

  @override
  String get acctOpenCashbookTab => 'Mở Sổ quỹ & Đối soát';

  @override
  String acctAlertsCountSubtitle(Object period, Object count) {
    return '$period · $count mục cần rà soát';
  }

  @override
  String acctAlertsNotesCount(Object count) {
    return '$count lưu ý';
  }

  @override
  String get acctAlertsInfoBanner =>
      'Tổng hợp các mục cần đối chiếu và bổ sung chứng từ theo số liệu hệ thống hiện tại.';

  @override
  String acctAlertsPartialFail(Object sources) {
    return 'Một số nguồn cảnh báo chưa tải được: $sources.';
  }

  @override
  String get acctAlertsEmptyTitle => 'Không ghi nhận cảnh báo tài chính';

  @override
  String get acctAlertsEmptyMsg =>
      'Các nguồn đã tải trong kỳ này chưa phát sinh công nợ quá hạn hay chênh lệch đối soát.';

  @override
  String get acctNoteBadge => 'Lưu ý';

  @override
  String get acctFilterAll => 'Tất cả';

  @override
  String get acctOpenRefundsAction => 'Mở mục Hoàn học phí';

  @override
  String get acctOpenPurchaseAction => 'Mở Chi mua sắm';

  @override
  String get acctOpenOperatingAction => 'Mở Chi vận hành';

  @override
  String get acctOpenPayrollAction => 'Mở Bảng lương';

  @override
  String acctPendingTxCountSubtitle(Object period, Object count) {
    return '$period · $count khoản chờ giải ngân / rà soát';
  }

  @override
  String get acctPendingTxInfoBanner =>
      'Chỉ tổng hợp các khoản đã được Ban Giám hiệu duyệt chờ chi và bút toán cần rà chứng từ. Không tự động đối chiếu ngân hàng.';

  @override
  String acctPartialSourcesFail(Object sources) {
    return 'Chưa tải được một phần dữ liệu: $sources.';
  }

  @override
  String get acctPendingTxEmptyTitle => 'Không có giao dịch chờ xử lý';

  @override
  String get acctPendingTxEmptyMsg =>
      'Mọi khoản đã duyệt đều đã giải ngân và không có bút toán cần rà chứng từ trong bộ lọc này.';

  @override
  String get acctNeedsReviewShort => 'Cần rà';

  @override
  String get acctTapToViewVoucher => 'Chạm để xem chi tiết chứng từ';

  @override
  String acctQuickReportSubtitleMonth(Object month) {
    return 'So sánh 3 tháng gần nhất đến $month';
  }

  @override
  String get acctQuickReportInfoBanner =>
      'Báo cáo nhanh hỗ trợ theo dõi số liệu trên di động. Xuất Excel và đối chiếu sổ chi tiết được thực hiện trên bản Web.';

  @override
  String get acctCompareLast3Months => 'So sánh 3 tháng gần nhất';

  @override
  String acctSavedReportsHeader(Object count) {
    return 'Báo cáo định kỳ đã lưu ($count)';
  }

  @override
  String acctSavedReportsLoadFail(Object error) {
    return 'Chưa tải được kho báo cáo đã lưu: $error';
  }

  @override
  String get acctSavedReportsEmptyTitle => 'Chưa có báo cáo định kỳ đã lưu';

  @override
  String get acctSavedReportsEmptyMsg => 'Các báo cáo tổng hợp được lưu từ hệ thống sẽ xuất hiện tại đây.';

  @override
  String acctReportDetailLoadFail(Object error) {
    return 'Không tải được chi tiết báo cáo: $error';
  }

  @override
  String get acctNetPositive => 'Ròng dương';

  @override
  String get acctNetNegative => 'Ròng âm';

  @override
  String get acctMonthDataLoadFailed => 'Không thể tải dữ liệu tháng này';

  @override
  String get acctNetDifference => 'Chênh lệch ròng';

  @override
  String get acctOverdueTuitionLabel => 'Học phí quá hạn';

  @override
  String get acctStatusPublished => 'Đã công bố';

  @override
  String get acctStatusDraft => 'Bản nháp';

  @override
  String get acctYes => 'Có';

  @override
  String get acctNo => 'Không';

  @override
  String acctCountItems(Object count) {
    return '$count mục';
  }

  @override
  String acctCountFields(Object count) {
    return '$count trường';
  }

  @override
  String acctReportDetailTitle(Object type, Object period) {
    return 'Chi tiết báo cáo $type ($period)';
  }

  @override
  String get acctCreatedBy => 'Người lập';

  @override
  String get acctSavedAt => 'Thời điểm lưu';

  @override
  String get acctNoteLabel => 'Ghi chú';

  @override
  String get acctPreviousMonth => 'Tháng trước';

  @override
  String get acctNextMonth => 'Tháng sau';

  @override
  String get acctPeriodClosedChip => 'Kỳ kế toán đã khóa';

  @override
  String get acctPeriodOpenChip => 'Kỳ kế toán đang mở';

  @override
  String acctPeriodClosedBannerMsg(Object month) {
    return '$month đã được Ban Giám hiệu chốt sổ. Các thao tác lập hóa đơn, ghi thu/chi, điều chỉnh và đối soát thuộc kỳ này tạm khóa.';
  }

  @override
  String get acctConflictTitle => 'Dữ liệu đã thay đổi trên hệ thống';

  @override
  String get acctConflictFallback =>
      'Chứng từ hoặc kỳ kế toán đã được cập nhật từ phiên khác. Hãy tải lại trạng thái mới nhất trước khi thao tác tiếp.';

  @override
  String get acctReloadStatus => 'Tải lại trạng thái';

  @override
  String get acctUnknownWriteTitle => 'Chưa rõ kết quả thao tác ghi';

  @override
  String acctUnknownWriteWithDetail(Object detail) {
    return '$detail Vui lòng tải lại trạng thái để kiểm tra trước khi gửi lại nhằm tránh ghi trùng.';
  }

  @override
  String get acctUnknownWriteFallback =>
      'Kết nối bị gián đoạn hoặc hết thời gian chờ. Hệ thống có thể đã ghi nhận yêu cầu — hãy tải lại trạng thái trước khi thử lại.';

  @override
  String get acctStudentFallback => 'Học sinh';

  @override
  String get acctStudentTuitionTitle => 'Hồ sơ học phí bé';

  @override
  String get acctTuitionScopeChip => 'Phạm vi học phí';

  @override
  String get acctNoTuitionInvoicesTitle => 'Chưa có hóa đơn học phí';

  @override
  String get acctStudentNoInvoicesMsg => 'Học sinh này chưa phát sinh hóa đơn nào trong hệ thống.';

  @override
  String acctMultiPeriodSummary(Object count) {
    return 'Tổng hợp đa kỳ ($count hóa đơn)';
  }

  @override
  String acctOverdueCountChip(Object count) {
    return '$count quá hạn';
  }

  @override
  String get acctHasBalanceChip => 'Còn công nợ';

  @override
  String get acctFullyPaidChip => 'Đã đóng đủ';

  @override
  String get acctTotalBilledMulti => 'Tổng phải thu nhiều kỳ';

  @override
  String get acctTotalCollected => 'Tổng đã thu';

  @override
  String get acctTotalRemainingDebt => 'Tổng công nợ còn lại';

  @override
  String get acctInvoiceHistoryByPeriod => 'Lịch sử hóa đơn theo kỳ';

  @override
  String acctDueDatePrefix(Object date) {
    return ' · Hạn $date';
  }

  @override
  String get acctOverdueChip => 'Quá hạn';

  @override
  String get acctPaidSlashRemaining => 'Đã thu / Còn nợ';

  @override
  String get acctTapToOpenInvoiceDetail => 'Chạm để mở chi tiết hóa đơn';

  @override
  String get acctPoDeliveredChip => 'Đã giao · Chờ chi';

  @override
  String get acctNeedsVoucherReviewChip => 'Cần rà chứng từ';

  @override
  String get acctRecordedInCashbookChip => 'Đã ghi sổ quỹ';

  @override
  String get acctVoucherWarningTitle => 'Cảnh báo chứng từ / đối soát';

  @override
  String get acctAmountInflow => 'Số tiền thu';

  @override
  String get acctAmountTransaction => 'Số tiền giao dịch';

  @override
  String get acctRevealShow => 'Hiện';

  @override
  String get acctRevealHide => 'Ẩn';

  @override
  String get acctCounterpartyLabel => 'Đối tượng';

  @override
  String get acctReferenceCodeLabel => 'Mã tham chiếu';

  @override
  String get acctPeriodLabel => 'Kỳ';

  @override
  String get acctTimeLabel => 'Thời gian';

  @override
  String get acctMethodLabel => 'Phương thức';

  @override
  String get acctDocumentNumberLabel => 'Số chứng từ';

  @override
  String get acctNotRecorded => 'Chưa ghi nhận';

  @override
  String get acctTransactionRefLabel => 'Mã giao dịch (Ref)';

  @override
  String get acctDescriptionLabel => 'Diễn giải';

  @override
  String get acctApprovedByLabel => 'Người phê duyệt';

  @override
  String acctActionWithClosedPeriod(Object action) {
    return '$action (Kỳ đã khóa)';
  }

  @override
  String get acctFeeBreakdownTitle => 'Chi tiết khoản thu';

  @override
  String get acctTuitionBaseLabel => 'Học phí chính';

  @override
  String get acctMealFeeLabel => 'Tiền ăn';

  @override
  String get acctBusFeeFullLabel => 'Tiền xe đưa đón';

  @override
  String get acctOtherFeeLabel => 'Khoản thu khác';

  @override
  String get acctDiscountLabel => 'Miễn giảm';

  @override
  String get acctRemainingToCollect => 'Còn phải thu';

  @override
  String get acctDueDateLabel => 'Hạn đóng';

  @override
  String acctReasonWithText(Object reason) {
    return 'Lý do: $reason';
  }

  @override
  String acctInvoiceTotalTransition(Object before, Object after) {
    return 'Tổng hóa đơn: $before → $after';
  }

  @override
  String acctClassPeriodSubtitle(Object className, Object period) {
    return '$className · Kỳ $period';
  }

  @override
  String get acctCollectTuitionClosed => 'Thu học phí (Kỳ đã khóa)';

  @override
  String get acctCollectTuition => 'Thu học phí';

  @override
  String get acctAdjustFeeClosed => 'Điều chỉnh khoản phí (Kỳ đã khóa)';

  @override
  String get acctAdjustFee => 'Điều chỉnh khoản phí';

  @override
  String acctAdjustmentLogCount(Object count) {
    return 'Nhật ký điều chỉnh ($count)';
  }

  @override
  String acctAdjustmentLoadFail(Object error) {
    return 'Chưa tải được lịch sử điều chỉnh: $error';
  }

  @override
  String get acctNoAdjustmentsYet => 'Chưa phát sinh điều chỉnh miễn giảm, phụ thu hay hoàn phí.';

  @override
  String acctPaymentsAndReceiptsCount(Object count) {
    return 'Lịch sử thanh toán & Biên lai ($count)';
  }

  @override
  String acctPaymentsLoadFail(Object error) {
    return 'Chưa tải được lịch sử thanh toán: $error';
  }

  @override
  String get acctNoPaymentsYet => 'Chưa có lần thu tiền nào cho hóa đơn này.';

  @override
  String get acctReceiptFallbackTitle => 'Phiếu thu';

  @override
  String acctTxnRefShort(Object ref) {
    return ' · GD $ref';
  }

  @override
  String get acctViewReceipt => 'Xem biên lai';

  @override
  String get acctPurchaseDetailTitle => 'Chi tiết chi mua sắm';

  @override
  String get acctRecordedBadge => 'Đã ghi sổ';

  @override
  String get acctExpenseAmountLabel => 'Số tiền chi';

  @override
  String get acctPurchaseOrderCodeLabel => 'Mã đơn mua';

  @override
  String get acctSupplierLabel => 'Nhà cung cấp';

  @override
  String get acctCategoryTypeLabel => 'Phân loại';

  @override
  String get acctTxnIdLabel => 'Mã giao dịch';

  @override
  String get acctNoneLabel => 'Không có';

  @override
  String get acctRecordedByLabel => 'Người ghi sổ';

  @override
  String get acctPaidDateLabel => 'Ngày chi';

  @override
  String get acctOperatingDetailTitle => 'Chi tiết chi vận hành';

  @override
  String get acctDisbursedBadge => 'Đã giải ngân';

  @override
  String get acctPayeeLabel => 'Đơn vị thụ hưởng';

  @override
  String get acctCategoryLabel => 'Danh mục';

  @override
  String get acctExpenseContentLabel => 'Nội dung chi';

  @override
  String get acctApprovalBasisLabel => 'Căn cứ phê duyệt';

  @override
  String get acctPaidTimeLabel => 'Thời gian chi';

  @override
  String acctPayrollPeriodSuffix(Object month, Object year) {
    return ' · Lương $month/$year';
  }

  @override
  String get acctShowSalary => 'Hiện lương';

  @override
  String get acctHideSalary => 'Ẩn lương';

  @override
  String get acctDeductionShortfallTitle => 'Thiếu hụt khấu trừ';

  @override
  String acctDeductionShortfallDetail(Object amount) {
    return 'Phiếu lương còn thiếu hụt khấu trừ $amount. Cần kiểm tra trước khi chuyển duyệt.';
  }

  @override
  String get acctAdjustAndInsurance => 'Điều chỉnh & BHXH';

  @override
  String get acctSendToPrincipalReview => 'Chuyển chờ HT duyệt';

  @override
  String get acctPeriodClosedShort => 'Kỳ đã khóa';

  @override
  String get acctConfirmPaySalary => 'Xác nhận chi lương';

  @override
  String get acctWorkAndIncomeHeader => 'Công & Thu nhập';

  @override
  String get acctWorkDaysLabel => 'Ngày công';

  @override
  String acctWorkDaysDetail(Object actual, Object standard, Object paidLeave, Object unpaidLeave) {
    return '$actual/$standard (Nghỉ phép: $paidLeave, Không lương: $unpaidLeave)';
  }

  @override
  String get acctBaseSalaryLabel => 'Lương cơ bản';

  @override
  String get acctPositionAllowanceLabel => 'Phụ cấp chức vụ';

  @override
  String get acctLunchAllowanceLabel => 'Phụ cấp ăn trưa';

  @override
  String get acctOtherAllowanceLabel => 'Phụ cấp khác';

  @override
  String acctOvertimeLabel(Object minutes) {
    return 'Tăng ca ($minutes phút)';
  }

  @override
  String get acctGrossSalaryLabel => 'Lương gộp (Gross)';

  @override
  String get acctDeductionsAndInsuranceHeader => 'Khấu trừ & Bảo hiểm';

  @override
  String get acctSocialInsuranceDeduction => 'Khấu trừ BHXH';

  @override
  String get acctSalaryAdvanceLabel => 'Tạm ứng';

  @override
  String get acctOtherDeductionLabel => 'Khấu trừ khác';

  @override
  String get acctInsuranceBasisLabel => 'Căn cứ BHXH';

  @override
  String get acctConfirmedLabel => 'Đã xác nhận';

  @override
  String get acctUnconfirmedLabel => 'Chưa xác nhận';

  @override
  String get acctNetSalaryLabel => 'Thực lĩnh (Net)';

  @override
  String get acctPaidAtLabel => 'Chi trả lúc';

  @override
  String get acctStatusUnpaidFilter => 'Chưa thu';

  @override
  String get acctStatusPartialFilter => 'Thu 1 phần';

  @override
  String get acctStatusPaidFilter => 'Đã thu đủ';

  @override
  String acctInvoiceListCount(Object count) {
    return 'Danh sách hóa đơn ($count)';
  }

  @override
  String get acctBulkCreateBtn => 'Lập hàng loạt';

  @override
  String get acctInvoiceSearchHint => 'Tìm theo tên học sinh hoặc lớp...';

  @override
  String get acctAllClassesFilter => 'Tất cả lớp';

  @override
  String get acctNoMatchingInvoicesTitle => 'Không tìm thấy hóa đơn phù hợp';

  @override
  String get acctNoMatchingInvoicesMsg => 'Thử điều chỉnh từ khóa, lớp hoặc trạng thái lọc hiện tại.';

  @override
  String get acctClearFilters => 'Xóa bộ lọc';

  @override
  String get acctNoInvoicesInPeriodTitle => 'Chưa có hóa đơn trong kỳ này';

  @override
  String get acctNoInvoicesInPeriodMsg => 'Bấm Lập hàng loạt để tạo hóa đơn học phí cho kỳ đang chọn.';

  @override
  String acctShowingInvoicesPage(Object shown, Object total, Object page, Object totalPages) {
    return 'Đang hiển thị $shown/$total hóa đơn (Trang $page/$totalPages)';
  }

  @override
  String get acctLoadMore => 'Tải thêm';

  @override
  String acctDueAndTapHint(Object date) {
    return 'Hạn đóng: $date · Chạm để thu tiền / biên lai';
  }

  @override
  String acctDebtSummaryPeriod(Object period) {
    return 'Tổng hợp công nợ kỳ $period';
  }

  @override
  String acctInvoicesCountChip(Object count) {
    return '$count hóa đơn';
  }

  @override
  String get acctOfWhichOverdue => 'Trong đó quá hạn';

  @override
  String get acctRemindAllDebts => 'Nhắc tất cả nợ';

  @override
  String get acctRemindOverdueOnly => 'Chỉ nhắc quá hạn';

  @override
  String acctDebtListCount(Object count) {
    return 'Danh sách công nợ ($count)';
  }

  @override
  String get acctNoDebtPeriodTitle => 'Không còn công nợ trong kỳ này';

  @override
  String get acctNoDebtPeriodMsg => 'Tất cả hóa đơn hợp lệ đã được thanh toán đủ.';

  @override
  String acctDebtRowSubtitle(Object className, Object dueDate, Object amount) {
    return '$className · Hạn $dueDate · Nợ $amount';
  }

  @override
  String acctFeeSchedulesCount(Object count) {
    return 'Biểu phí mẫu ($count)';
  }

  @override
  String get acctAddFeeScheduleAction => '+ Thêm mức thu';

  @override
  String acctNoFeeSchedulePeriodTitle(Object period) {
    return 'Chưa có biểu phí cho kỳ $period';
  }

  @override
  String get acctNoFeeSchedulePeriodMsg => 'Thiết lập mức thu mẫu theo lớp để lập hóa đơn nhanh và chính xác.';

  @override
  String get acctCreateFeeScheduleBtn => 'Tạo biểu phí mẫu';

  @override
  String get acctFeeScheduleRulesTitle => 'Quy tắc áp dụng biểu phí & miễn giảm';

  @override
  String get acctFeeScheduleRulesSubtitle => 'Hướng dẫn kế toán lập hóa đơn hàng loạt';

  @override
  String get acctFeeScheduleRulesBody =>
      'Biểu phí theo từng lớp được ưu tiên hơn mức chung toàn trường. Khi kỳ kế toán đã chốt sổ, biểu phí không thể sửa hoặc xóa để bảo toàn đối chiếu.';

  @override
  String acctDefaultDueDate(Object date) {
    return 'Hạn đóng mặc định: $date';
  }

  @override
  String get acctBusFeeShortLabel => 'Tiền xe';

  @override
  String get acctExtraFeeShortLabel => 'Khoản khác';

  @override
  String get acctDeductionDiscountLabel => 'Giảm trừ';

  @override
  String get acctEdit => 'Sửa';

  @override
  String get acctDelete => 'Xóa';

  @override
  String acctRefundRequestsCount(Object count) {
    return 'Yêu cầu hoàn học phí ($count)';
  }

  @override
  String get acctCreateRequestBtn => 'Tạo đề nghị';

  @override
  String get acctRefundEligibleHint =>
      'Chỉ có thể lập yêu cầu hoàn học phí cho hóa đơn đã phát sinh thu tiền trong kỳ đang xem.';

  @override
  String get acctNoRefundRequestsTitle => 'Chưa có yêu cầu hoàn học phí';

  @override
  String get acctNoRefundRequestsMsg =>
      'Các yêu cầu chờ duyệt hoặc đã được Ban Giám hiệu phê duyệt sẽ hiển thị tại đây.';

  @override
  String acctInvoiceNumberHash(Object id) {
    return 'Hóa đơn #$id';
  }

  @override
  String acctPeriodPrefixDot(Object period) {
    return ' · Kỳ $period';
  }

  @override
  String get acctRefundAmountLabel => 'Số tiền hoàn';

  @override
  String acctRequestedByPrefix(Object name) {
    return 'Người đề nghị: $name';
  }

  @override
  String acctApprovedBySuffix(Object name) {
    return ' · Duyệt bởi: $name';
  }

  @override
  String acctReviewNoteWithText(Object note) {
    return 'Ghi chú duyệt: $note';
  }

  @override
  String get acctErrAmountsNonNegative => 'Các khoản tiền phải là số nguyên không âm';

  @override
  String get acctErrSelectClassroom => 'Vui lòng chọn lớp áp dụng';

  @override
  String get acctErrDueDateFormat => 'Hạn đóng phải có dạng YYYY-MM-DD';

  @override
  String acctBulkCreateTitle(Object period) {
    return 'Lập hóa đơn hàng loạt · Kỳ $period';
  }

  @override
  String get acctScopeWholeSchool => 'Toàn trường';

  @override
  String get acctScopeByClass => 'Theo lớp';

  @override
  String get acctTuitionBaseVndField => 'Học phí chính (VNĐ)';

  @override
  String get acctMealFeeVndField => 'Tiền ăn (VNĐ)';

  @override
  String get acctBusFeeVndField => 'Tiền xe (VNĐ)';

  @override
  String get acctOtherExtraVndField => 'Phụ thu khác (VNĐ)';

  @override
  String get acctDiscountVndField => 'Giảm trừ (VNĐ)';

  @override
  String get acctDueDateFieldFormat => 'Hạn thanh toán (YYYY-MM-DD)';

  @override
  String get acctDeductPriorMealSwitch => 'Tự khấu trừ tiền ăn nghỉ có phép tháng trước';

  @override
  String get acctGeneralNoteField => 'Ghi chú chung';

  @override
  String get acctPreviewResultHeader => 'Kết quả xem trước';

  @override
  String get acctStudentCountLabel => 'Số học sinh';

  @override
  String acctStudentsCountUnit(Object count) {
    return '$count bé';
  }

  @override
  String get acctAlreadyInvoicedLabel => 'Đã có hóa đơn kỳ này';

  @override
  String get acctStandardPerStudentLabel => 'Mức chuẩn / bé';

  @override
  String acctMealCreditDeductionLabel(Object count) {
    return 'Khấu trừ tiền ăn ($count bé)';
  }

  @override
  String get acctEstimatedTotalLabel => 'Tổng dự thu';

  @override
  String get acctStep1PreviewBtn => 'Bước 1: Xem trước hóa đơn';

  @override
  String acctStep2ConfirmCreateBtn(Object count) {
    return 'Bước 2: Xác nhận lập $count hóa đơn';
  }

  @override
  String get acctCannotCreateDuplicate => 'Không thể lập (đã trùng hóa đơn)';

  @override
  String get acctErrFeesNonNegative => 'Các khoản phí phải là số nguyên không âm';

  @override
  String get acctErrDueDateFormatFull => 'Hạn đóng phải có định dạng YYYY-MM-DD';

  @override
  String acctAddFeeSchedulePeriodTitle(Object period) {
    return 'Thêm biểu phí kỳ $period';
  }

  @override
  String get acctUpdateFeeScheduleTitle => 'Cập nhật biểu phí mẫu';

  @override
  String get acctScopeSchoolDefault => 'Mặc định toàn trường';

  @override
  String get acctExtraFeeVndField => 'Phụ thu (VNĐ)';

  @override
  String get acctDueDateShortFormatField => 'Hạn đóng (YYYY-MM-DD)';

  @override
  String get acctSaveFeeScheduleBtn => 'Lưu biểu phí';

  @override
  String get acctRecordPaymentClosed => 'Ghi nhận thanh toán (Kỳ đã khóa)';

  @override
  String get acctRecordPayment => 'Ghi nhận thanh toán';

  @override
  String get acctAdjustDiscountSurcharge => 'Điều chỉnh miễn giảm / phụ thu';

  @override
  String get acctViewPaymentsAndReceipts => 'Xem lịch sử thu & biên lai';

  @override
  String acctErrPaymentRange(Object max) {
    return 'Số tiền thu phải từ 1 đến $max';
  }

  @override
  String get acctErrNonCashRefRequired => 'Chuyển khoản / ví điện tử bắt buộc nhập mã giao dịch đối soát';

  @override
  String acctStudentRemainingSubtitle(Object student, Object amount) {
    return '$student · Còn nợ $amount';
  }

  @override
  String get acctIdempotentPaymentTitle => 'Ghi thu an toàn có khóa chống trùng';

  @override
  String get acctIdempotentRetryMsg => 'Khóa chống trùng được giữ nguyên khi thử lại trong cùng hộp thoại này.';

  @override
  String get acctAmountPaidVndField => 'Số tiền thu (VNĐ)';

  @override
  String get acctBankQrRefRequiredField => 'Mã giao dịch ngân hàng / QR *';

  @override
  String get acctNoteOptionalField => 'Ghi chú (tùy chọn)';

  @override
  String get acctSlideUnlockPaymentHint => 'Nhập số tiền hợp lệ để mở khóa thanh trượt xác nhận.';

  @override
  String get acctSlideUnlockPaymentRefHint => 'Nhập số tiền hợp lệ và mã giao dịch để mở khóa thanh trượt xác nhận.';

  @override
  String get acctSlideConfirmPayment => 'Trượt để xác nhận ghi thu';

  @override
  String get acctSlideSubmittingPayment => 'Đang gửi ghi nhận thu';

  @override
  String get acctPaymentFailedFallback => 'Không thể ghi nhận thanh toán học phí';

  @override
  String get acctErrAdjustPositive => 'Nhập số tiền điều chỉnh lớn hơn 0';

  @override
  String get acctErrDiscountExceedsRemaining => 'Giảm trừ không được vượt số tiền còn phải thu';

  @override
  String get acctErrAdjustReasonMinLen => 'Lý do điều chỉnh phải từ 5 ký tự trở lên';

  @override
  String get acctAdjustInvoiceTitle => 'Điều chỉnh hóa đơn';

  @override
  String get acctSurchargeLabel => 'Phụ thu';

  @override
  String get acctAmountVndField => 'Số tiền (VNĐ)';

  @override
  String get acctAdjustReasonField => 'Lý do điều chỉnh (tối thiểu 5 ký tự)';

  @override
  String get acctSaveAdjustmentBtn => 'Lưu điều chỉnh';

  @override
  String get acctPaymentsAndReceiptsTitle => 'Lịch sử thu & Biên lai';

  @override
  String acctStudentClassPeriodSubtitle(Object student, Object className, Object period) {
    return '$student · $className · Kỳ $period';
  }

  @override
  String get acctNoPaymentsTitle => 'Chưa có giao dịch thanh toán';

  @override
  String get acctInvoiceNoPaymentsMsg => 'Hóa đơn này chưa phát sinh lần thu tiền nào.';

  @override
  String acctTxnCodeLine(Object ref) {
    return 'Mã GD: $ref';
  }

  @override
  String get acctTapToViewReceiptDetail => 'Chạm để xem chi tiết biên lai';

  @override
  String get acctReceiptHeaderTitle => 'Biên lai thu tiền';

  @override
  String get acctReceiptNumberLabel => 'Số phiếu';

  @override
  String get acctPaymentTypeLabel => 'Hình thức';

  @override
  String get acctThisPaymentAmount => 'Số tiền lần thu này';

  @override
  String get acctCumulativePaidTotal => 'Lũy kế đã thu / Tổng';

  @override
  String acctErrRefundRange(Object max) {
    return 'Số tiền hoàn phải từ 1 đến $max';
  }

  @override
  String get acctErrRefundReasonMinLen => 'Lý do hoàn phí tối thiểu 5 ký tự';

  @override
  String get acctCreateRefundTitle => 'Tạo yêu cầu hoàn học phí';

  @override
  String get acctSelectPaidInvoiceField => 'Chọn hóa đơn đã thu';

  @override
  String acctInvoiceDropdownItem(Object student, Object className, Object paid) {
    return '$student ($className) · Đã thu $paid';
  }

  @override
  String get acctProposedRefundVndField => 'Số tiền đề nghị hoàn (VNĐ)';

  @override
  String get acctRefundReasonField => 'Lý do hoàn phí (tối thiểu 5 ký tự)';

  @override
  String get acctSubmitRefundRequestBtn => 'Gửi đề nghị hoàn phí';

  @override
  String get acctErrPaidDateFormat => 'Ngày chi phải có định dạng YYYY-MM-DD';

  @override
  String get acctErrRefundDocRequired => 'Cần nhập số chứng từ chi hoàn tiền';

  @override
  String get acctErrBankTransferRefRequired => 'Chuyển khoản bắt buộc nhập mã giao dịch';

  @override
  String get acctPayTuitionRefundTitle => 'Chi trả hoàn học phí';

  @override
  String get acctConfirmRefundPayoutTitle => 'Xác nhận chi hoàn tiền';

  @override
  String get acctActualPaidDateField => 'Ngày chi thực tế (YYYY-MM-DD)';

  @override
  String get acctExpenseVoucherRequiredField => 'Số chứng từ chi *';

  @override
  String get acctBankRefRequiredField => 'Mã giao dịch chuyển khoản *';

  @override
  String get acctSlideUnlockRefundHint => 'Nhập đủ ngày chi, số chứng từ để mở khóa thanh trượt.';

  @override
  String get acctSlideUnlockRefundRefHint => 'Nhập đủ ngày chi, số chứng từ và mã giao dịch để mở khóa thanh trượt.';

  @override
  String get acctSlideConfirmRefund => 'Trượt để xác nhận chi hoàn phí';

  @override
  String get acctSlideSubmittingRefund => 'Đang gửi lệnh chi hoàn';

  @override
  String get acctRefundPayFailedFallback => 'Không thể ghi nhận chi hoàn học phí';

  @override
  String acctDeliveredOrdersCount(Object count) {
    return 'Đơn đã giao chờ chi ($count)';
  }

  @override
  String get acctNoPendingOrdersTitle => 'Không có đơn mua sắm chờ thanh toán';

  @override
  String get acctNoPendingOrdersMsg => 'Mọi đơn đã giao đều đã được ghi chi đầy đủ.';

  @override
  String acctOrderDateLine(Object date) {
    return 'Ngày đặt: $date';
  }

  @override
  String get acctDeliveredBadge => 'Đã giao';

  @override
  String get acctOrderTotalLabel => 'Tổng đơn';

  @override
  String get acctRemainingToPayLabel => 'Còn phải chi';

  @override
  String acctPurchaseLedgerHeader(Object period, Object count) {
    return 'Sổ chi mua sắm kỳ $period ($count)';
  }

  @override
  String get acctTotalPaidInPeriod => 'Tổng đã chi trong kỳ';

  @override
  String get acctNoPurchaseVouchersPeriod => 'Chưa có chứng từ chi mua sắm trong kỳ';

  @override
  String acctDocShort(Object doc) {
    return ' · CT $doc';
  }

  @override
  String acctOperatingRequestsCount(Object count) {
    return 'Đề xuất chi vận hành ($count)';
  }

  @override
  String get acctCreateProposalBtn => 'Tạo đề xuất';

  @override
  String get acctNoOperatingRequestsTitle => 'Chưa có đề xuất chi vận hành';

  @override
  String get acctNoOperatingRequestsMsg =>
      'Tạo đề xuất chi điện, nước, bảo trì để Ban Giám hiệu phê duyệt trước khi chi.';

  @override
  String acctOperatingLedgerHeader(Object month, Object count) {
    return 'Sổ chi vận hành $month ($count)';
  }

  @override
  String get acctTotalOperatingMonth => 'Tổng chi vận hành tháng';

  @override
  String get acctNoOperatingExpensesMonth => 'Chưa có khoản chi vận hành trong tháng';

  @override
  String get acctProposedAmountLabel => 'Số tiền đề xuất';

  @override
  String acctReviewCommentLine(Object note) {
    return 'Ý kiến duyệt: $note';
  }

  @override
  String get acctSalaryProtectedTitle => 'Số liệu lương đang được bảo vệ';

  @override
  String get acctSalaryProtectedMsg =>
      'Nhấn \"Hiện lương\" để đối chiếu tạm thời; hệ thống tự ẩn lại sau khi không thao tác.';

  @override
  String acctTotalPayrollMonthHeader(Object month) {
    return 'Tổng quỹ lương $month';
  }

  @override
  String acctPayslipsFullCount(Object count) {
    return '$count phiếu lương';
  }

  @override
  String get acctTotalNetPayLabel => 'Tổng thực lĩnh';

  @override
  String get acctNoPayrollMonthTitle => 'Chưa có bảng lương tháng này';

  @override
  String get acctNoPayrollMonthMsg => 'Bộ phận Nhân sự cần lập bảng lương nháp trước khi Kế toán đối soát và chi trả.';

  @override
  String get acctGrossShortLabel => 'Lương gộp';

  @override
  String get acctNetShortLabel => 'Thực lĩnh';

  @override
  String acctWorkAndInsuranceLine(Object actual, Object standard, Object status) {
    return 'Công: $actual/$standard · BHXH: $status';
  }

  @override
  String get acctInsuranceConfirmHint =>
      'Cần xác nhận BHXH và ghi căn cứ trong mục Điều chỉnh trước khi chuyển chờ HT duyệt.';

  @override
  String acctPaidOnDate(Object date) {
    return 'Đã chi $date';
  }

  @override
  String get acctErrPayeeRequired => 'Nhập tên đơn vị / người nhận tiền';

  @override
  String get acctErrExpenseDescRequired => 'Nhập nội dung khoản chi';

  @override
  String get acctErrProposedAmountPositive => 'Số tiền đề xuất phải là số nguyên dương';

  @override
  String get acctCreateOperatingRequestTitle => 'Tạo đề xuất chi vận hành';

  @override
  String get acctPayeeRequiredField => 'Đơn vị / người nhận tiền *';

  @override
  String get acctExpenseDescRequiredField => 'Nội dung khoản chi *';

  @override
  String get acctProposedAmountVndField => 'Số tiền đề xuất (VNĐ) *';

  @override
  String get acctSubmittingProposal => 'Đang gửi đề xuất...';

  @override
  String get acctSubmitProposalForApproval => 'Gửi đề xuất chờ duyệt';

  @override
  String get acctOperatingRequestFailedFallback => 'Không thể gửi đề xuất chi vận hành';

  @override
  String get acctErrAdjustmentsNonNegative => 'Các khoản điều chỉnh phải là số nguyên không âm';

  @override
  String get acctErrInsuranceBasisRequired => 'Khi xác nhận BHXH, cần nhập căn cứ đối soát bảo hiểm';

  @override
  String get acctAdjustPayslipTitle => 'Điều chỉnh phiếu lương';

  @override
  String get acctBonusAllowanceVndField => 'Thưởng / phụ cấp khác (VNĐ)';

  @override
  String get acctInsuranceDedVndField => 'Khấu trừ BHXH (VNĐ)';

  @override
  String get acctSalaryAdvanceVndField => 'Tạm ứng lương (VNĐ)';

  @override
  String get acctOtherDedVndField => 'Khấu trừ khác (VNĐ)';

  @override
  String get acctConfirmInsuranceSwitch => 'Xác nhận đã đối soát khoản BHXH';

  @override
  String get acctInsuranceBasisField => 'Căn cứ đối soát BHXH';

  @override
  String get acctInsuranceBasisHint => 'VD: Mức đóng 10.5% theo HĐLĐ';

  @override
  String get acctAccountantNoteField => 'Ghi chú kế toán';

  @override
  String get acctSavePayrollAdjustBtn => 'Lưu điều chỉnh lương';

  @override
  String get acctErrPayrollPaidDateFormat => 'Ngày chi trả phải có định dạng YYYY-MM-DD';

  @override
  String get acctErrPayrollRefRequired => 'Bắt buộc nhập số chứng từ / mã giao dịch chi lương';

  @override
  String get acctConfirmPayrollPayTitle => 'Xác nhận chi trả lương';

  @override
  String acctEmployeePeriodSubtitle(Object employee, Object month, Object year) {
    return '$employee · Kỳ $month/$year';
  }

  @override
  String get acctConfirmApprovedPayrollAlertTitle => 'Xác nhận chi trả lương đã duyệt';

  @override
  String get acctConfirmApprovedPayrollAlertMsg =>
      'Sau khi gửi máy chủ xác nhận, trạng thái phiếu lương sẽ chuyển sang Đã chi và ghi sổ quỹ.';

  @override
  String get acctPayrollPaidDateField => 'Ngày chi lương (YYYY-MM-DD)';

  @override
  String get acctVoucherOrRefRequiredField => 'Số chứng từ / Mã giao dịch *';

  @override
  String get acctSlideUnlockPayrollHint =>
      'Nhập ngày chi và số chứng từ / mã giao dịch để mở khóa thanh trượt xác nhận.';

  @override
  String get acctSlideConfirmPayroll => 'Trượt để xác nhận chi lương';

  @override
  String get acctSlideSubmittingPayroll => 'Đang gửi lệnh chi lương';

  @override
  String acctPoDisburseSubtitle(Object code, Object supplier, Object remaining) {
    return '$code · $supplier (Còn $remaining)';
  }

  @override
  String get acctSlideConfirmPurchase => 'Trượt để xác nhận chi mua sắm';

  @override
  String get acctSlideSubmittingPurchase => 'Đang gửi lệnh chi mua sắm';

  @override
  String get acctRecordApprovedOperatingTitle => 'Ghi sổ chi vận hành đã duyệt';

  @override
  String get acctSlideConfirmOperating => 'Trượt để xác nhận chi vận hành';

  @override
  String get acctSlideSubmittingOperating => 'Đang gửi lệnh chi vận hành';

  @override
  String acctErrDisburseRange(Object max) {
    return 'Số tiền chi phải từ 1 đến $max';
  }

  @override
  String get acctErrExpenseDocRequired => 'Bắt buộc nhập số chứng từ chi';

  @override
  String get acctIdempotentDisburseTitle => 'Chi tiền có khóa chống trùng phiên giao dịch';

  @override
  String get acctIdempotentDisburseMsg =>
      'Khóa chống trùng được giữ nguyên khi thử lại trong cùng hộp thoại này. Kiểm tra chứng từ trước khi trượt.';

  @override
  String get acctExpenseAmountVndField => 'Số tiền chi (VNĐ)';

  @override
  String get acctDisburseFailedFallback => 'Không thể ghi nhận khoản chi';

  @override
  String acctCashbookIssuesAlertTitle(Object count) {
    return 'Phát hiện $count bút toán cần kiểm tra chứng từ';
  }

  @override
  String acctUnreconciledDaysAlertTitle(Object count) {
    return 'Còn $count ngày chưa đối soát quỹ cuối ngày';
  }

  @override
  String get acctCashbookVerifyAlertMsg =>
      'Kiểm tra sao kê ngân hàng và biên bản kiểm quỹ để đảm bảo khớp sổ trước khi chốt kỳ.';

  @override
  String get acctCashflowDistributionTitle => 'Phân bổ dòng tiền sổ quỹ';

  @override
  String acctNetDiffColon(Object amount) {
    return 'Chênh lệch ròng: $amount';
  }

  @override
  String get acctTotalInflowLabel => 'Tổng thu';

  @override
  String get acctTotalOutflowLabel => 'Tổng chi';

  @override
  String get acctInOutByChannelTitle => 'Cân đối Thu · Chi theo kênh thanh toán';

  @override
  String get acctPeriodTotalInflow => 'Tổng thu trong kỳ';

  @override
  String get acctPeriodTotalOutflow => 'Tổng chi trong kỳ';

  @override
  String get acctPeriodEndingNet => 'Chênh lệch ròng cuối kỳ';

  @override
  String get acctCashInOutLabel => 'Tiền mặt (Thu / Chi)';

  @override
  String get acctBankInOutLabel => 'Chuyển khoản (Thu / Chi)';

  @override
  String get acctWalletInOutLabel => 'Ví điện tử (Thu / Chi)';

  @override
  String acctDailyReconCountTitle(Object count) {
    return 'Đối soát quỹ cuối ngày ($count ngày)';
  }

  @override
  String acctDaysUnreconciledCount(Object count) {
    return '$count ngày chưa đối soát';
  }

  @override
  String get acctAllActiveDaysReconciled => 'Đã đối soát đủ các ngày phát sinh';

  @override
  String acctPendingCountShort(Object count) {
    return '$count chờ';
  }

  @override
  String get acctCompleteShort => 'Đủ';

  @override
  String acctCashbookEntriesCount(Object count) {
    return 'Bút toán sổ quỹ ($count)';
  }

  @override
  String get acctNoCashbookEntriesTitle => 'Chưa phát sinh bút toán trong tháng';

  @override
  String get acctNoCashbookEntriesMsg =>
      'Các khoản thu học phí, hoàn tiền, chi mua sắm, chi vận hành và chi lương sẽ tự động lên sổ.';

  @override
  String acctShowingCashbookPage(Object shown, Object total, Object page, Object totalPages) {
    return 'Đang hiển thị $shown/$total bút toán (Trang $page/$totalPages)';
  }

  @override
  String acctDayTitle(Object date) {
    return 'Ngày $date';
  }

  @override
  String acctDaySummarySubtitle(Object count, Object inflow, Object outflow) {
    return '$count GD · Thu $inflow · Chi $outflow';
  }

  @override
  String acctReconEvidenceLine(Object ref, Object actor, Object rev) {
    return 'Chứng từ: $ref · Bởi $actor (Lần $rev)';
  }

  @override
  String acctHistoryCountBtn(Object count) {
    return 'Lịch sử ($count)';
  }

  @override
  String get acctReconcileCashBtn => 'Đối soát quỹ';

  @override
  String get acctUpdateReconBtn => 'Cập nhật đối soát';

  @override
  String get acctAuditBannerTitle => 'Nhật ký kiểm toán lương & kỳ kế toán';

  @override
  String get acctAuditBannerMsg =>
      'Mọi thao tác điều chỉnh BHXH, chuyển duyệt, chi trả lương và chốt/mở kỳ đều được lưu vết bất biến.';

  @override
  String get acctAuditMobileScopeMsg =>
      'Trên di động xem nhật ký lương, lịch sử chốt/mở kỳ và nhật ký con (điều chỉnh hóa đơn, đối soát ngày). Nhật ký kiểm toán tài chính toàn trường nằm trên bản Web.';

  @override
  String acctPeriodHistoryCount(Object count) {
    return 'Lịch sử chốt / mở kỳ kế toán ($count)';
  }

  @override
  String acctPayrollAuditCount(Object count) {
    return 'Nhật ký kiểm toán lương ($count)';
  }

  @override
  String get acctNoPayrollAuditTitle => 'Chưa có nhật ký kiểm toán lương';

  @override
  String get acctNoPayrollAuditMsg =>
      'Lịch sử điều chỉnh, đối soát và chi trả bảng lương sẽ được ghi nhận đầy đủ tại đây.';

  @override
  String acctNoteWithText(Object note) {
    return 'Ghi chú: $note';
  }

  @override
  String acctChangedFieldsLine(Object fields) {
    return 'Trường thay đổi: $fields';
  }

  @override
  String acctShowingRecordsCount(Object shown, Object total) {
    return 'Đang hiển thị $shown/$total bản ghi';
  }

  @override
  String acctActionWithRevision(Object action, Object rev) {
    return '$action (Lần $rev)';
  }

  @override
  String get acctNoAdditionalNote => 'Không có ghi chú bổ sung.';

  @override
  String get acctErrReconNonNegative => 'Các số liệu kiểm kê phải là số nguyên không âm';

  @override
  String get acctErrReconEvidenceRequired => 'Bắt buộc nhập mã sao kê ngân hàng hoặc số biên bản kiểm quỹ';

  @override
  String get acctErrReconReasonMinLen => 'Cập nhật đối soát cần ghi lý do thay đổi tối thiểu 5 ký tự';

  @override
  String acctReconSheetTitle(Object date) {
    return 'Đối soát quỹ ngày $date';
  }

  @override
  String acctReconBookSummary(Object cashIn, Object cashOut, Object bankIn, Object bankOut) {
    return 'Sổ sách: TM $cashIn/$cashOut · NH $bankIn/$bankOut';
  }

  @override
  String get acctActualCashInField => 'Thực thu Tiền mặt (VNĐ)';

  @override
  String get acctActualCashOutField => 'Thực chi Tiền mặt (VNĐ)';

  @override
  String get acctActualBankInField => 'Thực thu Ngân hàng (VNĐ)';

  @override
  String get acctActualBankOutField => 'Thực chi Ngân hàng (VNĐ)';

  @override
  String get acctActualWalletInField => 'Thực thu Ví điện tử (VNĐ)';

  @override
  String get acctActualWalletOutField => 'Thực chi Ví điện tử (VNĐ)';

  @override
  String get acctReconEvidenceField => 'Mã sao kê / Chứng từ đối chiếu *';

  @override
  String get acctReconEvidenceHint => 'VD: SK-VCB-20261203';

  @override
  String get acctReconNoteField => 'Ghi chú đối soát';

  @override
  String get acctReconUpdateReasonField => 'Lý do cập nhật lại (tối thiểu 5 ký tự) *';

  @override
  String get acctSaveDailyReconBtn => 'Lưu đối soát cuối ngày';

  @override
  String acctReconHistoryTitle(Object date) {
    return 'Lịch sử đối soát ngày $date';
  }

  @override
  String acctReconHistorySubtitle(Object count) {
    return '$count phiên bản kiểm quỹ đã lưu (đối chiếu thủ công với sao kê)';
  }

  @override
  String acctRevisionNumber(Object rev) {
    return 'Phiên bản #$rev';
  }

  @override
  String get acctActualInOutLabel => 'Thực tế (Thu / Chi)';

  @override
  String get acctBookInOutLabel => 'Sổ sách (Thu / Chi)';

  @override
  String acctEditReasonLine(Object reason) {
    return 'Lý do sửa: $reason';
  }

  @override
  String get acctPendingPaymentFixedIntent =>
      'Khoản thu đang chờ xác minh. Số tiền và nội dung được giữ nguyên. Sau khi tải lại sổ thu, bạn có thể xác nhận lại cùng yêu cầu; ứng dụng không tự gửi lại.';

  @override
  String get acctRetryPendingPayment => 'Xác nhận lại khoản thu đang chờ';

  @override
  String get acctPendingExpenseFixedIntent =>
      'Thao tác chi/lương đang chờ xác minh kết quả từ máy chủ. Nội dung và khóa chống trùng được đóng băng để ngăn chi trùng.';

  @override
  String get acctRetryPendingExpense => 'Xác nhận lại đúng khoản chi đang chờ';

  @override
  String acctRestoredPendingWriteNotice(Object target) {
    return 'Phát hiện một thao tác tài chính trước khi đóng ứng dụng chưa xác minh kết quả (mã tham chiếu: $target). Hãy tải lại sổ để đối soát trước khi thao tác mới.';
  }

  @override
  String get acctConfirmLedgerReconciled => 'Đã kiểm tra sổ thực tế — mở khóa thao tác';

  @override
  String get acctGeneratePayrollBtn => 'Tính bảng lương tháng';

  @override
  String acctGeneratePayrollConfirmTitle(String month) {
    return 'Tính bảng lương nháp $month';
  }

  @override
  String get acctGeneratePayrollConfirmMsg =>
      'Hệ thống sẽ tổng hợp bảng chấm công tháng và định mức lương hợp đồng để sinh hoặc cập nhật các phiếu lương nháp trong kỳ.';

  @override
  String get acctSalaryConfigBtn => 'Định mức lương HĐ';

  @override
  String get acctSalaryConfigSheetTitle => 'Định mức lương hợp đồng';

  @override
  String get acctSalaryConfigEmpty => 'Chưa có hồ sơ nhân sự để cấu hình định mức lương.';

  @override
  String get acctBaseSalaryField => 'Lương cơ bản tháng (₫)';

  @override
  String get acctPositionAllowanceField => 'Phụ cấp chức vụ (₫)';

  @override
  String get acctLunchAllowanceField => 'Phụ cấp ăn trưa (₫)';

  @override
  String get acctStandardWorkDaysField => 'Ngày công chuẩn / tháng';

  @override
  String get acctSaveSalaryConfigBtn => 'Lưu định mức lương';

  @override
  String get announcementsTitle => 'Thông báo lớp';

  @override
  String get announcementsNewTitle => 'Gửi thông báo lớp';

  @override
  String get announcementsNewAction => 'Gửi thông báo';

  @override
  String get announcementsEmptyTitle => 'Chưa có thông báo lớp';

  @override
  String get announcementsEmptyMessage => 'Thông báo mới của lớp sẽ hiện ở đây.';

  @override
  String get announcementsTargetClass => 'Lớp nhận tin';

  @override
  String get announcementsTitleLabel => 'Tiêu đề';

  @override
  String get announcementsTitleError => 'Tiêu đề cần 1–160 ký tự.';

  @override
  String get announcementsContentLabel => 'Nội dung';

  @override
  String get announcementsContentError => 'Nội dung cần 1–2.000 ký tự.';

  @override
  String get announcementsSubmit => 'Gửi tới phụ huynh lớp';

  @override
  String get announcementsConfirmTitle => 'Xác nhận gửi thông báo?';

  @override
  String announcementsConfirmMessage(String className) {
    return 'Gửi cho tất cả phụ huynh lớp $className? Không thể thu hồi.';
  }

  @override
  String get announcementsCreatedSuccess => 'Đã gửi tới phụ huynh lớp.';

  @override
  String announcementsByAuthor(String author, String time) {
    return '$author · $time';
  }

  @override
  String get announcementsAllClasses => 'Tất cả lớp';

  @override
  String get rdAnnOpenCareSameDay => 'Xem Sổ bé ngày này';

  @override
  String get rdAnnMessageTeacher => 'Trao đổi với giáo viên';

  @override
  String get rdAnnLoadMore => 'Xem thêm hoạt động cũ hơn';

  @override
  String get rdAnnFilterMyChildClass => 'Theo lớp của bé';

  @override
  String get rdAnnFilterAllAnnouncements => 'Tất cả thông báo';

  @override
  String get announcementsQuickTemplatesLabel => 'Mẫu soạn nhanh';

  @override
  String get announcementsTplSuppliesChip => 'Đồ dùng đầu tuần';

  @override
  String get announcementsTplSuppliesTitle => 'Dặn dò chuẩn bị đồ dùng cá nhân đầu tuần cho các con';

  @override
  String get announcementsTplSuppliesBody =>
      'Kính gửi Quý Phụ huynh, đầu tuần mới nhờ bố mẹ chuẩn bị quần áo dự phòng, khăn mặt và bình nước cá nhân ghi tên bé trong ba lô giúp cô nhé. Trân trọng cảm ơn!';

  @override
  String get announcementsTplWarmthChip => 'Giữ ấm giao mùa';

  @override
  String get announcementsTplWarmthTitle => 'Lưu ý giữ ấm sức khỏe cho các con khi chuyển mùa';

  @override
  String get announcementsTplWarmthBody =>
      'Kính gửi Quý Phụ huynh, thời tiết sáng sớm và chiều muộn chuyển lạnh, nhờ bố mẹ mặc thêm áo khoác mỏng và gửi kèm 1–2 bộ đồ dài tay trong cặp cho các con ạ.';

  @override
  String get announcementsTplGrowthChip => 'Lịch cân đo';

  @override
  String get announcementsTplGrowthTitle => 'Thông báo lịch cân đo & theo dõi sức khỏe định kỳ';

  @override
  String get announcementsTplGrowthBody =>
      'Kính gửi Quý Phụ huynh, tuần này lớp tổ chức cân đo chiều cao, cân nặng định kỳ và cập nhật trên ứng dụng. Nhờ bố mẹ cho các con đi học đầy đủ, đúng giờ nhé ạ!';

  @override
  String get announcementsTplActivityChip => 'Trải nghiệm lớp';

  @override
  String get announcementsTplActivityTitle => 'Thông báo hoạt động trải nghiệm & vui chơi tập thể';

  @override
  String get announcementsTplActivityBody =>
      'Kính gửi Quý Phụ huynh, lớp sẽ tổ chức hoạt động trải nghiệm kỹ năng cho các con. Nhờ bố mẹ cho bé mặc trang phục gọn gàng, thoải mái để con tham gia vui vẻ nhé!';

  @override
  String get attendanceParentTitle => 'Chuyên cần';

  @override
  String get attendanceTeacherTitle => 'Điểm danh lớp';

  @override
  String get attendanceNoChild => 'Tài khoản chưa liên kết học sinh nào.';

  @override
  String get attendanceRequestLeave => 'Xin nghỉ phép';

  @override
  String get attendancePrevMonth => 'Tháng trước';

  @override
  String get attendanceNextMonth => 'Tháng sau';

  @override
  String get attendanceSummaryTitle => 'Tổng quan tháng';

  @override
  String get attendanceCalendarTitle => 'Lịch điểm danh';

  @override
  String get attendanceDetailsTitle => 'Chi tiết theo ngày';

  @override
  String get attendanceEmptyMonth => 'Tháng này chưa có điểm danh.';

  @override
  String get attendanceShortPresent => 'CM';

  @override
  String get attendanceShortLate => 'M';

  @override
  String get attendanceShortAbsent => 'V';

  @override
  String get attendanceShortAbsentPermission => 'P';

  @override
  String get attendanceCheckIn => 'Giờ đến';

  @override
  String get attendanceCheckOut => 'Giờ về';

  @override
  String get attendancePicker => 'Người đón';

  @override
  String get attendanceRecordedBy => 'Người ghi';

  @override
  String get attendanceEmptyClass => 'Lớp chưa có học sinh.';

  @override
  String get attendanceMarkAllPresent => 'Có mặt tất cả';

  @override
  String get attendanceUnsavedTag => 'Chưa lưu';

  @override
  String get attendanceAddNote => 'Thêm ghi chú';

  @override
  String get attendanceEditNote => 'Sửa ghi chú';

  @override
  String attendanceNoteSheetTitle(String name) {
    return 'Ghi chú · $name';
  }

  @override
  String get attendanceClearNote => 'Xóa ghi chú';

  @override
  String attendanceSaveCount(int count) {
    return 'Lưu điểm danh ($count)';
  }

  @override
  String get attendanceNoChanges => 'Chưa có thay đổi để lưu';

  @override
  String get attendanceDiscardMessage => 'Thay đổi điểm danh chưa lưu sẽ bị mất.';

  @override
  String attendanceSaveAllSuccess(int count) {
    return 'Đã lưu điểm danh cho $count học sinh.';
  }

  @override
  String attendanceSavePartial(int saved, int failed) {
    return 'Đã lưu $saved học sinh, $failed học sinh chưa lưu được. Kiểm tra các dòng báo lỗi.';
  }

  @override
  String get attendanceSaveUnknown => 'Một số mục quá thời gian chờ. Đã tải lại để kiểm tra.';

  @override
  String get attendanceRowUnknown => 'Quá thời gian chờ. Kiểm tra lại trạng thái lưu.';

  @override
  String get attendanceRowAlreadyExists => 'Học sinh đã có bản ghi. Đã cập nhật dữ liệu mới nhất.';

  @override
  String get attendanceRowFailed => 'Lưu thất bại. Kiểm tra và thử lại.';

  @override
  String get attendanceMonthlyRateTitle => 'Tỷ lệ chuyên cần';

  @override
  String attendanceRateSummary(int rate, int attended, int total) {
    return '$rate% · $attended/$total ngày';
  }

  @override
  String attendanceDaysCount(int count) {
    return '$count ngày';
  }

  @override
  String get attendanceUnknownSaveTitle => 'Chưa xác nhận được kết quả lưu';

  @override
  String get attendanceReloadStatus => 'Tải lại trạng thái';

  @override
  String attendanceUnsavedCount(int count) {
    return 'Có $count thay đổi chưa lưu';
  }

  @override
  String attendanceBulkMarkedPresent(int count) {
    return 'Đã đánh dấu có mặt cho $count bé chưa chấm.';
  }

  @override
  String get attendanceNoRecordForDay => 'Ngày này chưa có điểm danh.';

  @override
  String get attendanceReviewTitle => 'Kiểm tra trước khi lưu';

  @override
  String attendanceReviewDate(String date) {
    return 'Ngày $date';
  }

  @override
  String attendanceReviewSummary(int dirtyCount, int total) {
    return 'Sẽ lưu $dirtyCount thay đổi cho $total học sinh.';
  }

  @override
  String attendanceReviewPermissionCount(int count) {
    return '$count có phép';
  }

  @override
  String get attendanceReviewUnmarked => 'Chưa chấm';

  @override
  String attendanceReviewUnmarkedHint(int count) {
    return 'Còn $count bé chưa chọn trạng thái sẽ giữ nguyên và không bị ghi đè.';
  }

  @override
  String get attendanceReviewConfirmSave => 'Xác nhận lưu điểm danh';

  @override
  String get attendanceReviewBack => 'Quay lại kiểm tra';

  @override
  String get attendanceHeadcount => 'Sĩ số';

  @override
  String get attendanceProgressTitle => 'Tiến độ điểm danh';

  @override
  String attendanceProgressSummary(int recorded, int total) {
    return '$recorded/$total bé';
  }

  @override
  String attendanceBirthDateLabel(String date) {
    return 'Ngày sinh: $date';
  }

  @override
  String get attendanceBirthDateMissing => 'Chưa có ngày sinh';

  @override
  String attendanceViewChildIdentity(String name) {
    return 'Xem khuôn mặt và ngày sinh của $name';
  }

  @override
  String get attendanceChildIdentityTitle => 'Nhận diện học sinh';

  @override
  String get attendanceNoFacePhoto => 'Chưa cập nhật ảnh khuôn mặt';

  @override
  String get chatNewMessage => 'Tin nhắn mới';

  @override
  String get chatSearchHint => 'Tìm người, bé hoặc lớp';

  @override
  String get chatEmptyTitle => 'Chưa có cuộc trò chuyện';

  @override
  String get chatEmptyMessage => 'Bắt đầu trao đổi trực tiếp với giáo viên hoặc phụ huynh.';

  @override
  String get chatSearchEmptyTitle => 'Không tìm thấy trò chuyện';

  @override
  String get chatNoMessagesPreview => 'Chưa có tin nhắn';

  @override
  String chatUnreadSemantic(int count) {
    return '$count tin nhắn chưa đọc';
  }

  @override
  String get chatContactsTitle => 'Tin nhắn mới';

  @override
  String get chatContactsSearchHint => 'Tìm người, bé hoặc lớp';

  @override
  String get chatContactsEmptyTitle => 'Chưa có liên hệ';

  @override
  String get chatContactsEmptyMessage =>
      'Danh bạ chỉ hiển thị giáo viên chủ nhiệm hoặc phụ huynh đang liên kết với học sinh.';

  @override
  String get chatThreadEmptyTitle => 'Chưa có tin nhắn';

  @override
  String get chatThreadEmptyMessage => 'Hãy gửi tin nhắn đầu tiên để bắt đầu trao đổi.';

  @override
  String get chatLoadOlder => 'Tải tin nhắn cũ hơn';

  @override
  String get chatInputHint => 'Tin nhắn';

  @override
  String get chatSending => 'Đang gửi';

  @override
  String get chatSendFailed => 'Gửi thất bại';

  @override
  String get chatSendUnknown =>
      'Chưa rõ tin nhắn đã gửi hay chưa (hết thời gian chờ). Hãy tải lại để kiểm tra trước khi gửi lại.';

  @override
  String get chatCheckDelivery => 'Kiểm tra lại';

  @override
  String get chatRetrySend => 'Gửi lại';

  @override
  String get chatDiscardFailed => 'Bỏ tin';

  @override
  String get chatEdited => 'Đã sửa';

  @override
  String get chatDeleted => 'Tin nhắn đã bị xóa';

  @override
  String get chatEditAction => 'Chỉnh sửa tin nhắn';

  @override
  String get chatDeleteAction => 'Xóa tin nhắn';

  @override
  String get chatEditTitle => 'Chỉnh sửa tin nhắn';

  @override
  String get chatEditLabel => 'Nội dung tin nhắn';

  @override
  String get chatDeleteConfirmTitle => 'Xóa tin nhắn?';

  @override
  String get chatDeleteConfirmMessage => 'Nội dung tin nhắn sẽ bị ẩn với cả hai bên.';

  @override
  String get chatRefreshTooltip => 'Tải lại tin nhắn';

  @override
  String chatStudentClass(String student, String className) {
    return '$student · $className';
  }

  @override
  String get chatMoreOptions => 'Tùy chọn cuộc trò chuyện';

  @override
  String get chatArchiveAction => 'Lưu trữ cuộc trò chuyện';

  @override
  String get chatArchiveConfirmTitle => 'Lưu trữ cuộc trò chuyện?';

  @override
  String get chatArchiveConfirmMessage =>
      'Cuộc trò chuyện sẽ được ẩn khỏi danh sách tin nhắn chính. Tin nhắn mới sau này vẫn có thể hiển thị lại theo quy định của nhà trường.';

  @override
  String get chatArchivedSuccess => 'Đã lưu trữ cuộc trò chuyện.';

  @override
  String get chatSafetyAction => 'Hướng dẫn an toàn & phản ánh vi phạm';

  @override
  String get chatSafetyTitle => 'An toàn khi nhắn tin';

  @override
  String get chatSafetyBody =>
      'Hệ thống tin nhắn Kindexa chỉ cho phép trao đổi giữa phụ huynh đã xác minh và giáo viên chủ nhiệm của bé.\n\n• Để ẩn cuộc trò chuyện khỏi hộp thư chính, chọn \"Lưu trữ cuộc trò chuyện\".\n• Nếu gặp nội dung không phù hợp hoặc cần hỗ trợ khẩn, vui lòng chụp màn hình và phản ánh trực tiếp tới Văn phòng nhà trường hoặc Ban Giám hiệu để được xử lý chính thức.';

  @override
  String get rdChatFilterInbox => 'Hộp thư';

  @override
  String get rdChatFilterArchived => 'Đã lưu trữ';

  @override
  String get rdChatUnarchiveAction => 'Bỏ lưu trữ';

  @override
  String get rdChatUnarchivedNotice => 'Đã khôi phục hội thoại về hộp thư.';

  @override
  String get rdChatFilterAllChildren => 'Tất cả các bé';

  @override
  String get rdChatFilterAllClasses => 'Tất cả các lớp';

  @override
  String get rdChatEmptyArchivedTitle => 'Chưa có tin lưu trữ';

  @override
  String chatFilterUnread(int count) {
    return 'Chưa đọc ($count)';
  }

  @override
  String get chatSeen => 'Đã xem';

  @override
  String chatSeenAt(String time) {
    return 'Đã xem · $time';
  }

  @override
  String get chatCopyAction => 'Sao chép tin nhắn';

  @override
  String get chatCopiedToast => 'Đã sao chép nội dung tin nhắn';

  @override
  String get chatEditingBanner => 'Đang chỉnh sửa tin nhắn';

  @override
  String get chatCancelEdit => 'Hủy sửa';

  @override
  String chatDraftBadge(String draft) {
    return '[Nháp] $draft';
  }

  @override
  String get chatRoleHomeroomTeacher => 'Giáo viên chủ nhiệm';

  @override
  String chatRoleParentOf(String student) {
    return 'Phụ huynh bé $student';
  }

  @override
  String get chatUnreadDivider => 'Tin nhắn chưa đọc';

  @override
  String get chatJumpToLatest => 'Mới nhất';

  @override
  String chatJumpToNewCount(int count) {
    return '$count tin mới';
  }

  @override
  String get chatArchivedThreadBanner => 'Cuộc trò chuyện này đang ở mục Đã lưu trữ.';

  @override
  String chatCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get chatReportSafetyAction => 'Báo cáo / An toàn';

  @override
  String get chatSafetyCopyReportTemplate => 'Sao chép phiếu báo trường';

  @override
  String get chatSafetyReportTemplateCopied => 'Đã sao chép phiếu báo an toàn.';

  @override
  String get chatSafetyOpenSupportLink => 'Kênh hỗ trợ trường';

  @override
  String get chatReportReasonLabel => 'Lý do báo cáo';

  @override
  String get chatReportReasonInappropriate => 'Nội dung chưa phù hợp môi trường sư phạm';

  @override
  String get chatReportReasonHarassment => 'Quấy rối hoặc ngôn từ thiếu tôn trọng';

  @override
  String get chatReportReasonSpam => 'Tin nhắn rác / lặp lại bất thường';

  @override
  String get chatReportReasonChildSafety => 'Lo ngại liên quan an toàn trẻ em';

  @override
  String get chatReportReasonPrivacy => 'Chia sẻ thông tin cá nhân không phù hợp';

  @override
  String get chatReportSubmitBtn => 'Gửi Ban Giám hiệu';

  @override
  String get chatReportSubmittedToast => 'Đã gửi báo cáo tin nhắn tới Ban Giám hiệu nhà trường.';

  @override
  String get chatBlockUserBtn => 'Chặn tin nhắn người này';

  @override
  String get chatUnblockUserBtn => 'Bỏ chặn';

  @override
  String get chatBlockedThreadBanner => 'Đã tạm khóa nhắn tin. Thông báo điểm danh & đón trả vẫn gửi bình thường.';

  @override
  String get chatBlockUpdatedToast => 'Đã cập nhật trạng thái chặn hội thoại 1:1.';

  @override
  String chatYouPrefix(String message) {
    return 'Bạn: $message';
  }

  @override
  String chatStudentAllergyContext(String allergies) {
    return 'Lưu ý dị ứng: $allergies';
  }

  @override
  String get chatQuickTemplatesTooltip => 'Mẫu nhắn nhanh';

  @override
  String get chatQuickCatCare => 'Ăn ngủ';

  @override
  String get chatQuickCatHealth => 'Sức khỏe';

  @override
  String get chatQuickCatPickup => 'Đón trả';

  @override
  String get chatQuickCatGeneral => 'Phối hợp';

  @override
  String get chatQuickTeacherCare1 => 'Hôm nay con ăn hết suất, ngủ trưa ngoan và chơi vui cùng bạn ạ.';

  @override
  String get chatQuickTeacherCare2 => 'Trưa nay con ăn hơi chậm một chút, cô đã động viên con uống thêm sữa chiều ạ.';

  @override
  String get chatQuickTeacherHealth1 =>
      'Dạ cô đã nhận lời dặn của gia đình, cô sẽ theo dõi sát sức khỏe con hôm nay ạ.';

  @override
  String get chatQuickTeacherHealth2 => 'Trời chuyển lạnh, mai nhờ bố/mẹ gửi thêm áo ấm trong ba lô cho con nhé ạ.';

  @override
  String get chatQuickTeacherPickup1 => 'Dạ cô đã ghi nhận người đón hôm nay. Nhờ gia đình nhắc mang CCCD đối chiếu ạ.';

  @override
  String get chatQuickTeacherPickup2 => 'Dạ không sao ạ, chiều nay cô sẽ trông con ở lớp chờ bố/mẹ tới đón ạ.';

  @override
  String get chatQuickTeacherGeneral1 => 'Dạ cô đã nhận thông tin ạ. Cảm ơn gia đình đã phối hợp cùng cô!';

  @override
  String get chatQuickTeacherGeneral2 => 'Cô vừa cập nhật Sổ chăm sóc hôm nay, nhờ bố/mẹ mở xem thêm nhé ạ.';

  @override
  String get chatQuickParentCare1 => 'Nhờ các cô hôm nay động viên con ăn thêm rau và uống đủ nước ấm giúp gia đình ạ.';

  @override
  String get chatQuickParentCare2 => 'Cho gia đình hỏi hôm nay ở lớp con ăn trưa và ngủ có ngoan không ạ?';

  @override
  String get chatQuickParentHealth1 => 'Sáng nay con hơi sổ mũi nhẹ, nhờ các cô để ý sức khỏe con giúp gia đình nhé ạ.';

  @override
  String get chatQuickParentHealth2 => 'Con mới đi học lại sau đợt ốm, nhờ các cô theo dõi thêm giúp bố/mẹ ạ.';

  @override
  String get chatQuickParentPickup1 =>
      'Chiều nay bố/mẹ kẹt xe xin đón muộn khoảng 15 phút, nhờ cô trông giúp con nhé ạ.';

  @override
  String get chatQuickParentPickup2 => 'Hôm nay người thân đã đăng ký trên ứng dụng sẽ tới đón con thay bố mẹ ạ.';

  @override
  String get chatQuickParentGeneral1 => 'Dạ gia đình đã nhận được tin nhắn của cô ạ. Cảm ơn các cô rất nhiều!';

  @override
  String get chatQuickParentGeneral2 => 'Gia đình đã đón bé về nhà an toàn rồi ạ, cảm ơn các cô!';

  @override
  String get classroomsSwitchClass => 'Chọn lớp';

  @override
  String classroomsStudentCount(int count) {
    return '$count học sinh';
  }

  @override
  String get classroomsNoClasses => 'Bạn chưa được phân công lớp nào.';

  @override
  String get classroomsTitle => 'Danh sách lớp';

  @override
  String get classroomsSearchHint => 'Tên hoặc mã học sinh';

  @override
  String get classroomsFilterAll => 'Tất cả';

  @override
  String get classroomsEmptyStudents => 'Lớp hiện chưa có học sinh nào.';

  @override
  String get classroomsEmptySearch => 'Không có học sinh khớp từ khóa.';

  @override
  String get classroomsEmptyFilter => 'Không có học sinh ở trạng thái này.';

  @override
  String get classroomsClearFilter => 'Xem tất cả';

  @override
  String get classroomsLoadMore => 'Tải thêm học sinh';

  @override
  String get classroomsStudentDetailTitle => 'Hồ sơ học sinh';

  @override
  String get classroomsHealthAlertTitle => 'Cảnh báo dị ứng & bệnh nền';

  @override
  String get classroomsNoHealthAlert => 'Không có cảnh báo dị ứng hoặc bệnh nền.';

  @override
  String get classroomsAllergiesLabel => 'Dị ứng';

  @override
  String get classroomsDiseaseLabel => 'Bệnh nền / lưu ý y tế';

  @override
  String get classroomsBasicInfoTitle => 'Thông tin cơ bản';

  @override
  String get classroomsStudentCode => 'Mã học sinh';

  @override
  String get classroomsClassName => 'Lớp học';

  @override
  String get classroomsBirthDate => 'Ngày sinh';

  @override
  String get classroomsGender => 'Giới tính';

  @override
  String get classroomsGenderMale => 'Nam';

  @override
  String get classroomsGenderFemale => 'Nữ';

  @override
  String get classroomsBloodType => 'Nhóm máu';

  @override
  String get classroomsAddress => 'Địa chỉ';

  @override
  String get classroomsEmergencyContact => 'Liên hệ khẩn cấp';

  @override
  String get classroomsAuthorizedPickersTitle => 'Người được phép đón';

  @override
  String get classroomsNoPickers => 'Chưa có người được ủy quyền đón trẻ.';

  @override
  String get classroomsGrowthTitle => 'Tăng trưởng gần đây';

  @override
  String get classroomsNoGrowth => 'Chưa có bản ghi tăng trưởng.';

  @override
  String get classroomsVaccinationsTitle => 'Lịch sử tiêm chủng';

  @override
  String get classroomsNoVaccinations => 'Chưa có thông tin tiêm chủng.';

  @override
  String get classroomsAttendance30dTitle => 'Điểm danh 30 ngày';

  @override
  String get classroomsNoAttendance30d => 'Chưa có điểm danh trong 30 ngày qua.';

  @override
  String get classroomsMessageParent => 'Nhắn phụ huynh';

  @override
  String get classroomsHeadcount => 'Sĩ số';

  @override
  String get classroomsNotRecordedShort => 'Chưa ĐD';

  @override
  String get classroomsAttendanceLoadFailedTitle => 'Chưa tải được điểm danh hôm nay';

  @override
  String get classroomsAllergyReminderTitle => 'Lưu ý dị ứng & hồ sơ sức khỏe';

  @override
  String get classroomsAllergyReminderMessage => 'Mở hồ sơ bé để xem dị ứng nặng và người được phép đón.';

  @override
  String get rdClsQuickAttendance => 'Điểm danh lớp';

  @override
  String rdClsStudentAllergyChip(String summary) {
    return 'Dị ứng: $summary';
  }

  @override
  String get rdClsStudentMedicalChip => 'Lưu ý y tế';

  @override
  String get rdClsOpenPersonalCareBtn => 'Sổ chăm sóc riêng của bé';

  @override
  String get rdClsOpenMonthlyAttBtn => 'Xem lịch điểm danh theo tháng';

  @override
  String get rdClsAddStudentBtn => 'Thêm học sinh';

  @override
  String get rdClsEditStudentBtn => 'Cập nhật hồ sơ';

  @override
  String get rdClsStudentFormAddTitle => 'Thêm học sinh vào lớp';

  @override
  String get rdClsStudentFormEditTitle => 'Sửa hồ sơ học sinh';

  @override
  String get rdClsStudentFormPreviewTitle => 'Xem lại hồ sơ';

  @override
  String get rdClsStudentFormSaved => 'Đã lưu thông tin học sinh thành công.';

  @override
  String get rdClsParentContactsSection => 'Phụ huynh liên hệ';

  @override
  String get rdClsParentPrimaryBadge => 'Liên hệ chính';

  @override
  String get rdClsHealthInsuranceLabel => 'Mã BHYT';

  @override
  String get rdClsBloodTypeLabel => 'Nhóm máu';

  @override
  String get rdClsGrowthAddBtn => 'Ghi cân đo';

  @override
  String get rdClsGrowthSheetTitle => 'Ghi cân đo';

  @override
  String get rdClsGrowthMonthLabel => 'Tháng đo (YYYY-MM)';

  @override
  String get rdClsGrowthWeightLabel => 'Cân nặng (kg, 1–120)';

  @override
  String get rdClsGrowthHeightLabel => 'Chiều cao (cm, 30–200)';

  @override
  String get rdClsGrowthNoteLabel => 'Nhận xét thể trạng';

  @override
  String get rdClsGrowthInvalidInput =>
      'Vui lòng nhập tháng YYYY-MM, cân nặng 1–120 kg, chiều cao 30–200 cm và tỷ lệ BMI hợp lệ.';

  @override
  String get rdClsGrowthPreviewTitle => 'Xác nhận lưu chỉ số cân đo';

  @override
  String get rdClsGrowthDeleteTitle => 'Xóa bản ghi cân đo?';

  @override
  String rdClsGrowthDeleteBody(String month, String studentName) {
    return 'Xóa chỉ số cân đo tháng $month của bé $studentName?';
  }

  @override
  String get rdClsVaxAddBtn => 'Thêm mũi tiêm';

  @override
  String get rdClsVaxSheetTitle => 'Ghi mũi tiêm';

  @override
  String get rdClsVaxNameLabel => 'Tên vắc-xin';

  @override
  String get rdClsVaxDoseLabel => 'Mũi số (1–20)';

  @override
  String get rdClsVaxDateLabel => 'Ngày tiêm';

  @override
  String get rdClsVaxFacilityLabel => 'Cơ sở tiêm chủng';

  @override
  String get rdClsVaxStatusLabel => 'Trạng thái mũi tiêm';

  @override
  String get rdClsVaxInvalidInput =>
      'Vui lòng nhập tên vắc-xin, số mũi (1–20) và ngày tiêm không trước ngày sinh của bé.';

  @override
  String rdClsVaxPreviewTitle(String studentName) {
    return 'Xác nhận lưu mũi tiêm cho bé $studentName';
  }

  @override
  String get rdClsVaxDeleteTitle => 'Xóa mũi tiêm chủng?';

  @override
  String rdClsVaxDeleteBody(String vaccineName, String studentName) {
    return 'Xóa mũi tiêm $vaccineName của bé $studentName?';
  }

  @override
  String get clsReconcileCandidatesTitle => 'Trùng họ tên và ngày sinh';

  @override
  String get clsReconcileCandidatesBody => 'Có thể là hai bé khác nhau. Kiểm tra mã học sinh trước khi tạo hồ sơ.';

  @override
  String get clsReconcileConfirmExistingBtn => 'Hồ sơ đã tạo rồi — đóng biểu mẫu';

  @override
  String get clsReconcileConfirmDistinctBtn => 'Đây là bé khác — mở khóa để gửi lại';

  @override
  String get appName => 'Kindexa';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonConfirm => 'Xác nhận';

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonSend => 'Gửi';

  @override
  String get commonClose => 'Đóng';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonSeeAll => 'Xem tất cả';

  @override
  String get commonLoading => 'Đang tải';

  @override
  String get commonSearch => 'Tìm kiếm';

  @override
  String get commonToday => 'Hôm nay';

  @override
  String get commonNote => 'Ghi chú';

  @override
  String get commonOptional => 'Không bắt buộc';

  @override
  String commonUpdatedAt(String time) {
    return 'Cập nhật lúc $time';
  }

  @override
  String get commonStaleData => 'Dữ liệu có thể đã cũ — kéo xuống để tải lại';

  @override
  String get commonStaleShort => 'Có thể đã cũ';

  @override
  String get commonOffline => 'Mất kết nối mạng. Dữ liệu hiển thị có thể chưa mới nhất.';

  @override
  String get commonDiscardTitle => 'Bỏ thay đổi chưa lưu?';

  @override
  String get commonDiscardMessage => 'Các thay đổi bạn vừa nhập sẽ bị mất.';

  @override
  String get commonDiscard => 'Bỏ thay đổi';

  @override
  String get commonKeepEditing => 'Tiếp tục sửa';

  @override
  String get commonEmptyTitle => 'Chưa có dữ liệu';

  @override
  String get commonRequiredField => 'Vui lòng nhập thông tin này';

  @override
  String get commonNotAvailable => '—';

  @override
  String get commonUnread => 'Chưa đọc';

  @override
  String get commonMessageOptions => 'Tùy chọn tin nhắn';

  @override
  String get commonSheetExpand => 'Mở rộng bảng';

  @override
  String get commonSheetCollapse => 'Thu gọn bảng';

  @override
  String get commonDetails => 'Chi tiết';

  @override
  String get commonCollapse => 'Thu gọn';

  @override
  String get commonDismissAlert => 'Ẩn thông báo';

  @override
  String get commonNewTag => 'MỚI';

  @override
  String get commonBannerResume => 'Tiếp tục tin chạy';

  @override
  String get commonBannerPause => 'Tạm dừng tin chạy';

  @override
  String get commonBannerNext => 'Tin tiếp theo';

  @override
  String get commonBannerClose => 'Đóng dải tin';

  @override
  String get commonApprove => 'Phê duyệt';

  @override
  String get commonReject => 'Từ chối';

  @override
  String get commonProcessing => 'Đang xử lý';

  @override
  String get commonApproved => 'Đã phê duyệt';

  @override
  String get commonRejected => 'Đã từ chối';

  @override
  String get commonChecklistAllDone => 'Đã hoàn thành hết hôm nay';

  @override
  String commonChecklistProgressSemantic(int done, int total) {
    return 'Hoàn thành $done trên $total việc';
  }

  @override
  String get commonCopy => 'Sao chép';

  @override
  String get commonCopied => 'Đã sao chép';

  @override
  String get commonOtpHint => 'Nhập mã OTP 6 chữ số';

  @override
  String get commonYesterday => 'Hôm qua';

  @override
  String get commonOther => 'Khác';

  @override
  String get commonEdit => 'Chỉnh sửa';

  @override
  String get commonUndo => 'Hoàn tác';

  @override
  String get commonConfirmSend => 'Xác nhận gửi';

  @override
  String get commonClearFilter => 'Xóa bộ lọc';

  @override
  String get commonNotSelected => 'Chưa chọn';

  @override
  String get commonNotRecordedShort => 'Chưa ghi';

  @override
  String get commonRecordedShort => 'Đã ghi';

  @override
  String get commonModuleDisabledSnack => 'Chức năng này hiện chưa được bật cho trường của bạn';

  @override
  String get errorNetwork => 'Không thể kết nối tới máy chủ. Kiểm tra mạng và thử lại.';

  @override
  String get errorTimeout => 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.';

  @override
  String get errorTimeoutMutation => 'Chưa xác định được kết quả. Hãy tải lại để kiểm tra trước khi gửi lại.';

  @override
  String get errorBadRequest => 'Dữ liệu chưa hợp lệ.';

  @override
  String get errorUnauthorized => 'Phiên đăng nhập không còn hiệu lực.';

  @override
  String get errorForbidden => 'Bạn không có quyền truy cập chức năng này.';

  @override
  String get errorModuleDisabled => 'Phân hệ này chưa được kích hoạt cho trường của bạn.';

  @override
  String get errorNotFound => 'Không tìm thấy dữ liệu hoặc dữ liệu không thuộc phạm vi của bạn.';

  @override
  String get errorConflict => 'Dữ liệu vừa thay đổi. Vui lòng tải lại.';

  @override
  String get errorValidation => 'Thông tin chưa đáp ứng điều kiện.';

  @override
  String get errorRateLimited => 'Bạn thao tác quá nhanh. Vui lòng đợi một chút.';

  @override
  String get errorModuleUnavailable => 'Chức năng chưa được triển khai hoặc chưa kích hoạt.';

  @override
  String get errorMaintenance => 'Hệ thống đang bảo trì. Vui lòng quay lại sau.';

  @override
  String get errorServer => 'Máy chủ gặp sự cố. Vui lòng thử lại sau.';

  @override
  String get errorMalformed => 'Dữ liệu trả về không đúng định dạng.';

  @override
  String get errorStorage => 'Không thể truy cập bộ nhớ bảo mật trên thiết bị. Vui lòng thử lại hoặc đăng nhập lại.';

  @override
  String get errorUnknown => 'Đã xảy ra lỗi không xác định.';

  @override
  String get authLoginTitle => 'Đăng nhập';

  @override
  String get authLoginSubtitle => 'Phụ huynh & Nhân sự nhà trường';

  @override
  String get authUsername => 'Tên đăng nhập';

  @override
  String get authPassword => 'Mật khẩu';

  @override
  String get authSchoolCode => 'Mã trường';

  @override
  String get authSchoolCodeHint => 'Ví dụ: KINDEXA-A';

  @override
  String get authSchoolCodeRequired => 'Tài khoản này tồn tại ở nhiều trường. Vui lòng nhập mã trường.';

  @override
  String get authShowPassword => 'Hiện mật khẩu';

  @override
  String get authHidePassword => 'Ẩn mật khẩu';

  @override
  String get authSubmit => 'Đăng nhập';

  @override
  String get authForgotPassword => 'Quên mật khẩu?';

  @override
  String get authForgotPasswordMessage =>
      'Vui lòng liên hệ văn phòng nhà trường để được cấp lại mật khẩu. Ứng dụng không hỗ trợ tự đặt lại mật khẩu.';

  @override
  String get authNoRegistration => 'Tài khoản trường cấp · không hỗ trợ tự đăng ký';

  @override
  String get authInvalidCredentials => 'Tên đăng nhập hoặc mật khẩu không đúng.';

  @override
  String get authAccountLocked => 'Tài khoản đã bị khóa. Vui lòng liên hệ nhà trường.';

  @override
  String get authCampusLocked => 'Cơ sở của bạn hiện đang tạm khóa sử dụng hệ thống. Vui lòng liên hệ nhà trường.';

  @override
  String get authTenantSuspended => 'Trường đang tạm ngưng sử dụng hệ thống. Vui lòng liên hệ nhà trường.';

  @override
  String get authSessionExpired => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get authLoggedOut => 'Bạn đã đăng xuất.';

  @override
  String get authLogoutAllConfirmed => 'Đã đăng xuất và thu hồi phiên trên tất cả thiết bị.';

  @override
  String get authLogoutAllUnconfirmed =>
      'Đã đăng xuất trên thiết bị này, nhưng chưa xác nhận được máy chủ đã thu hồi các thiết bị khác do mất kết nối. Hãy thử lại khi có mạng.';

  @override
  String get authLogoutAllFailed =>
      'Đã đăng xuất trên thiết bị này, nhưng không thể thu hồi phiên trên các thiết bị khác. Hãy đăng nhập lại và đổi mật khẩu nếu nghi ngờ rủi ro.';

  @override
  String get authLogoutLocalOnly => 'Đã đăng xuất trên thiết bị này. Chưa thể báo máy chủ do lỗi kết nối.';

  @override
  String get authLogoutLocalClearFailed =>
      'Đã thoát phiên hiện tại nhưng không thể xóa sạch bộ nhớ bảo mật thiết bị. Hãy kiểm tra lại thiết bị trước khi dùng chung.';

  @override
  String get authPasswordChangedRelogin => 'Đổi mật khẩu thành công. Vui lòng đăng nhập lại.';

  @override
  String get authEmptyCredentials => 'Vui lòng nhập tên đăng nhập và mật khẩu.';

  @override
  String get authSplashConnecting => 'Đang kiểm tra phiên đăng nhập…';

  @override
  String get authSplashOffline => 'Không kết nối được máy chủ để kiểm tra phiên đăng nhập.';

  @override
  String get authUnsupportedRoleTitle => 'Vai trò chưa được hỗ trợ';

  @override
  String authUnsupportedRoleMessage(String role) {
    return 'Ứng dụng di động hỗ trợ Phụ huynh, Ban Giám đốc, Giáo viên, Bếp, Kế toán, Nhân sự và Bảo vệ. Vai trò quản trị \"$role\" vui lòng sử dụng phiên bản web của nhà trường.';
  }

  @override
  String get authLogout => 'Đăng xuất';

  @override
  String get authLogoutConfirm => 'Bạn có chắc muốn đăng xuất khỏi thiết bị này?';

  @override
  String get authLogoutAllDevices => 'Đăng xuất tất cả thiết bị';

  @override
  String get authLogoutAllConfirm =>
      'Toàn bộ phiên đăng nhập trên các thiết bị khác sẽ bị thu hồi ngay lập tức. Bạn muốn tiếp tục?';

  @override
  String get authContactSchool => 'Liên hệ nhà trường';

  @override
  String get passwordTitle => 'Đổi mật khẩu';

  @override
  String get passwordCurrent => 'Mật khẩu hiện tại';

  @override
  String get passwordNew => 'Mật khẩu mới';

  @override
  String get passwordConfirm => 'Nhập lại mật khẩu mới';

  @override
  String get passwordRule => 'Từ 8 đến 72 ký tự và khác mật khẩu hiện tại.';

  @override
  String get passwordMismatch => 'Mật khẩu nhập lại không khớp.';

  @override
  String get passwordLength => 'Mật khẩu mới phải từ 8 đến 72 ký tự.';

  @override
  String get passwordSame => 'Mật khẩu mới phải khác mật khẩu hiện tại.';

  @override
  String get passwordWrongCurrent => 'Mật khẩu hiện tại không đúng.';

  @override
  String get passwordSubmit => 'Cập nhật mật khẩu';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navCareBook => 'Sổ bé';

  @override
  String get navPickup => 'Đón trẻ';

  @override
  String get navMessages => 'Tin nhắn';

  @override
  String get navAccount => 'Tài khoản';

  @override
  String get navMenu => 'Menu';

  @override
  String get navToday => 'Hôm nay';

  @override
  String get navClass => 'Lớp học';

  @override
  String get navCare => 'Chăm sóc';

  @override
  String get navPersonal => 'Cá nhân';

  @override
  String get navOverview => 'Tổng quan';

  @override
  String get navApprovals => 'Phê duyệt';

  @override
  String get navOperations => 'Điều hành';

  @override
  String get navReports => 'Báo cáo';

  @override
  String get navTuition => 'Học phí';

  @override
  String get navExpenses => 'Chi phí';

  @override
  String get navCashbook => 'Sổ quỹ';

  @override
  String get navMenus => 'Thực đơn';

  @override
  String get navKitchenInventory => 'Kho bếp';

  @override
  String get navTasks => 'Nhiệm vụ';

  @override
  String get navHr => 'Nhân sự';

  @override
  String get navStaffing => 'Phân công';

  @override
  String get navTimekeeping => 'Chấm công';

  @override
  String get navTimesheet => 'Bảng công';

  @override
  String get navPayroll => 'Lương';

  @override
  String get navGateDuty => 'Trực cổng';

  @override
  String get navGatePickup => 'Đón trả';

  @override
  String get navVisitors => 'Khách';

  @override
  String get navSecurity => 'An ninh';

  @override
  String get navWorkspace => 'Không gian';

  @override
  String navTabBadgeSemantic(String label, String count) {
    return '$label, $count mới';
  }

  @override
  String get authBrandShort => 'Kindexa';

  @override
  String get authBrandPillPreschool => 'Mầm Non';

  @override
  String get authSplashWelcomePrefix => 'Chào mừng đến';

  @override
  String get authSplashTagline => 'Nơi bé bắt đầu hành trình\nhọc tập vui vẻ.';

  @override
  String get authOnboardingSlide1Line1 => 'Khám phá';

  @override
  String get authOnboardingSlide1Line2 => 'ngôi trường';

  @override
  String get authOnboardingSlide2Line1 => 'Học mà';

  @override
  String get authOnboardingSlide2Line2 => 'chơi';

  @override
  String get authOnboardingSlide3Line1 => 'Kết nối';

  @override
  String get authOnboardingSlide3Line2 => 'yêu thương';

  @override
  String get authOnboardingSkip => 'Bỏ qua';

  @override
  String get authOnboardingContinue => 'Tiếp tục';

  @override
  String get authOnboardingStart => 'Bắt đầu';

  @override
  String get authUsernameRequired => 'Vui lòng nhập tên đăng nhập';

  @override
  String get authPasswordRequired => 'Vui lòng nhập mật khẩu';

  @override
  String get authSupportShort => 'Hỗ trợ';

  @override
  String get greetingMorning => 'Chào buổi sáng';

  @override
  String get greetingAfternoon => 'Chào buổi chiều';

  @override
  String get greetingEvening => 'Chào buổi tối';

  @override
  String get statusPresent => 'Có mặt';

  @override
  String get statusLate => 'Đi muộn';

  @override
  String get statusAbsent => 'Vắng';

  @override
  String get statusAbsentPermission => 'Nghỉ có phép';

  @override
  String get statusNotRecorded => 'Chưa điểm danh';

  @override
  String get statusPending => 'Chờ duyệt';

  @override
  String get statusApproved => 'Đã duyệt';

  @override
  String get statusRejected => 'Từ chối';

  @override
  String get statusCancelled => 'Đã hủy';

  @override
  String get statusScheduled => 'Đã đăng ký';

  @override
  String get statusConfirmed => 'Đã bàn giao';

  @override
  String get statusResponded => 'Đã phản hồi';

  @override
  String get statusPaid => 'Đã thanh toán';

  @override
  String get statusPartial => 'Thanh toán một phần';

  @override
  String get statusUnpaid => 'Chưa thanh toán';

  @override
  String get statusUnknown => 'Không xác định';

  @override
  String get authSwitchAccount => 'Đăng nhập tài khoản khác';

  @override
  String get privacyShieldHint => 'Nội dung được ẩn để bảo vệ thông tin học sinh';

  @override
  String get privacyShowSensitive => 'Hiện thông tin nhạy cảm';

  @override
  String get privacyHideSensitive => 'Ẩn thông tin nhạy cảm';

  @override
  String get commonNotFoundRoute => 'Không tìm thấy màn hình yêu cầu';

  @override
  String get commonBackHome => 'Về trang chủ';

  @override
  String get bootstrapRecoveryTitle => 'Không thể hoàn tất khởi động';

  @override
  String get bootstrapRecoveryRecoverableBody =>
      'Ứng dụng gặp sự cố tạm thời khi tải bộ nhớ thiết lập trên thiết bị. Dữ liệu của bạn vẫn an toàn — vui lòng bấm Thử lại.';

  @override
  String get bootstrapRecoveryConfigBody =>
      'Cấu hình phiên bản hoặc môi trường không hợp lệ nên ứng dụng đã dừng an toàn. Vui lòng cập nhật bản chính thức hoặc liên hệ bộ phận kỹ thuật nhà trường.';

  @override
  String bootstrapRecoveryCodeLabel(String code) {
    return 'Mã chẩn đoán: $code';
  }

  @override
  String get errorWidgetFallbackMessage => 'Thành phần giao diện tạm thời gặp lỗi hiển thị.';

  @override
  String get errorVersionIncompatible =>
      'Phiên bản ứng dụng hiện tại không còn tương thích với hệ thống nhà trường. Vui lòng cập nhật phiên bản mới nhất để tiếp tục.';

  @override
  String get diagnosticsButtonLabel => 'Mã chẩn đoán hỗ trợ';

  @override
  String get diagnosticsSheetTitle => 'Thông tin chẩn đoán an toàn';

  @override
  String get diagnosticsSheetSubtitle =>
      'Nội dung dưới đây đã loại bỏ hoàn toàn mật khẩu, mã phiên và thông tin cá nhân của học sinh. Bạn có thể kiểm tra trước khi sao chép gửi bộ phận hỗ trợ.';

  @override
  String get diagnosticsCopyAction => 'Sao chép mã chẩn đoán';

  @override
  String get diagnosticsCopiedToast => 'Đã sao chép thông tin chẩn đoán an toàn';

  @override
  String get commonAverageShort => 'TB';

  @override
  String get commonInsufficientTrendData => 'Chưa đủ điểm dữ liệu để vẽ đường biểu diễn';

  @override
  String get commonSinglePointTrendNote => '1 điểm dữ liệu thực tế (gốc 0)';

  @override
  String get mobileDetailAnalyticsTitle => 'Chi tiết chỉ số & biểu đồ';

  @override
  String get mobileDetailAnalyticsSub => 'Chạm để mở rộng phân tích chuyên sâu';

  @override
  String get mobileReconciliationDetailTitle => 'Bảng đối chiếu theo lớp & biến động kho';

  @override
  String get mobileShiftChecklistTitle => 'Checklist quy trình trực ca';

  @override
  String mobileShowAllItems(int count) {
    return 'Xem tất cả ($count)';
  }

  @override
  String get mobileCollapseItems => 'Thu gọn danh sách';

  @override
  String get ptFastLeavePresetToday => 'Nghỉ hôm nay';

  @override
  String get ptFastLeavePresetTomorrow => 'Ngày mai';

  @override
  String get ptFastLeavePresetTwoDays => 'Nghỉ 2 ngày';

  @override
  String get ptFastPickupDateToday => 'Hôm nay';

  @override
  String get ptFastPickupDateTomorrow => 'Ngày mai';

  @override
  String get ptFastMessageTeacher => 'Nhắn cô giáo';

  @override
  String get ptFastCopyAmount => 'Sao chép số tiền';

  @override
  String ptFastCopiedAmount(String amount) {
    return 'Đã sao chép số tiền: $amount';
  }

  @override
  String get ptFastCopyPhone => 'Sao chép số điện thoại';

  @override
  String ptFastCopiedPhone(String phone) {
    return 'Đã sao chép SĐT: $phone';
  }

  @override
  String get ptFastProfileAdminSection => 'Thông tin hành chính khác (ít thay đổi)';

  @override
  String ptFastAttLeaveApproved(String reason) {
    return 'Đơn nghỉ đã duyệt: $reason';
  }

  @override
  String ptFastAttLeavePending(String reason) {
    return 'Đơn nghỉ chờ duyệt: $reason';
  }

  @override
  String ptFastAttUnsavedHint(int count) {
    return 'Chưa lưu · $count bé';
  }

  @override
  String get ptFastAttAllSavedHint => 'Đã lưu điểm danh';

  @override
  String get ptCalmAuthUsernameHint => 'Số điện thoại hoặc tài khoản trường cấp';

  @override
  String get ptCalmAuthPasswordHint => 'Nhập mật khẩu được bàn giao';

  @override
  String get ptCalmPersonalWithClassSub => 'Xem sinh hoạt chung trong sổ lớp.';

  @override
  String get ptCalmPersonalMorningSub => 'Giáo viên sẽ cập nhật sổ trong ngày.';

  @override
  String ptCalmTeacherCareExpandStudents(int count) {
    return 'Xem danh sách ($count bé)';
  }

  @override
  String get ptCalmTeacherCareCollapseStudents => 'Thu gọn';

  @override
  String studentRfidBadgeAssigned(String cardId) {
    return 'Thẻ từ: $cardId';
  }

  @override
  String get studentRfidBadgeUnassigned => 'Chưa gán thẻ từ';

  @override
  String get studentMealBringOwnBadge => 'Mang cơm riêng';

  @override
  String studentFoodTextureBadge(String texture) {
    return 'Kết cấu ăn: $texture';
  }

  @override
  String get dailyCareParentTitle => 'Sổ bé';

  @override
  String get dailyCareTeacherTitle => 'Sổ chăm sóc';

  @override
  String get dailyCareFilterAll => 'Tất cả';

  @override
  String get dailyCareActivities => 'Hoạt động';

  @override
  String get dailyCareMeals => 'Ăn uống';

  @override
  String get dailyCareSleep => 'Giấc ngủ';

  @override
  String get dailyCareHealth => 'Sức khỏe';

  @override
  String get dailyCareClassReport => 'Sổ chung của lớp';

  @override
  String get dailyCarePersonalReport => 'Nhật ký riêng của bé';

  @override
  String get dailyCarePrivateNote => 'Lưu ý riêng';

  @override
  String dailyCareRecordedBy(String name) {
    return 'Người ghi: $name';
  }

  @override
  String dailyCareSentAt(String time) {
    return 'Gửi lúc $time';
  }

  @override
  String get dailyCareNotRecorded => 'Chưa ghi';

  @override
  String get dailyCareEmptyTitle => 'Chưa có sổ chăm sóc';

  @override
  String get dailyCareEmptyMessage => 'Sổ sẽ hiện khi giáo viên gửi.';

  @override
  String get dailyCareEmptyFiltered => 'Ngày này chưa có sổ.';

  @override
  String get dailyCareClassSourceError => 'Không tải được sổ chung của lớp';

  @override
  String get dailyCarePersonalSourceError => 'Không tải được nhật ký riêng của bé';

  @override
  String get dailyCareNoClass => 'Bé chưa được xếp lớp nên chưa có sổ chung của lớp.';

  @override
  String get dailyCareMediaNotice => 'Xem ảnh hoạt động trên web của trường.';

  @override
  String get dailyCareFormDate => 'Ngày ghi sổ';

  @override
  String get dailyCareStudentNotesTitle => 'Lưu ý từng bé';

  @override
  String get dailyCareStudentNotesHelp => 'Chỉ phụ huynh của bé nhận được lưu ý này.';

  @override
  String get dailyCareAddNote => 'Thêm lưu ý';

  @override
  String get dailyCareEditNote => 'Sửa lưu ý';

  @override
  String dailyCareNoteFor(String name) {
    return 'Lưu ý riêng cho $name';
  }

  @override
  String get dailyCareRemoveNote => 'Xóa lưu ý';

  @override
  String get dailyCarePersonalLog => 'Nhật ký riêng';

  @override
  String dailyCarePersonalTitle(String name) {
    return 'Nhật ký riêng · $name';
  }

  @override
  String get dailyCarePersonalSaved => 'Đã lưu nhật ký riêng của bé';

  @override
  String get dailyCarePreview => 'Xem trước';

  @override
  String get dailyCarePreviewTitle => 'Xem trước sổ';

  @override
  String get dailyCareSubmit => 'Gửi sổ';

  @override
  String get dailyCareConfirmTitle => 'Gửi sổ chăm sóc?';

  @override
  String dailyCareConfirmMessage(String className) {
    return 'Sổ chung sẽ được gửi tới phụ huynh của lớp $className. Lưu ý riêng chỉ gửi tới phụ huynh của bé đó.';
  }

  @override
  String get dailyCareSubmitSuccess => 'Đã gửi sổ chăm sóc';

  @override
  String get dailyCareUnsaved => 'Bản nháp chưa gửi';

  @override
  String dailyCareSentInfo(String time, String name) {
    return 'Đã gửi lúc $time · $name';
  }

  @override
  String get dailyCareNotSentYet => 'Chưa gửi';

  @override
  String get dailyCareDiscardChanges => 'Hoàn tác';

  @override
  String get dailyCareErrorEmpty => 'Nhập nhận xét chung hoặc lưu ý riêng.';

  @override
  String get dailyCareErrorTooLong => 'Mỗi mục tối đa 1000 ký tự.';

  @override
  String get dailyCareErrorFuture => 'Không thể ghi sổ cho ngày tương lai.';

  @override
  String get dailyCareHistoryTitle => 'Sổ đã gửi';

  @override
  String get dailyCareStudentsError => 'Không tải được danh sách học sinh của lớp';

  @override
  String get dailyCareNoStudents => 'Lớp chưa có học sinh.';

  @override
  String dailyCareNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lưu ý riêng',
      zero: 'Chưa có lưu ý riêng',
    );
    return '$_temp0';
  }

  @override
  String get dailyCareNoClassAssigned => 'Bạn chưa được phân công lớp nào.';

  @override
  String get dailyCareChangeDateTitle => 'Đổi ngày khi chưa gửi?';

  @override
  String get dailyCareChangeDateMessage => 'Bản nháp chưa gửi chỉ được giữ trong phiên này.';

  @override
  String get dailyCareLeaveTitle => 'Rời trang khi chưa gửi sổ?';

  @override
  String get dailyCareLeaveMessage => 'Nội dung vừa nhập chưa gửi phụ huynh.';

  @override
  String get dailyCareCommonSection => 'Nhận xét cả lớp';

  @override
  String get dailyCareChangeClassTitle => 'Đổi lớp khi chưa gửi?';

  @override
  String get dailyCareChangeClassMessage => 'Bản nháp chưa gửi chỉ được giữ trong phiên này.';

  @override
  String get dailyCarePickDate => 'Chọn ngày';

  @override
  String get dailyCareYesterday => 'Hôm qua';

  @override
  String get dailyCareClearFilter => 'Xem tất cả ngày';

  @override
  String get dailyCareOpenToEdit => 'Mở ngày này để sửa';

  @override
  String get dailyCareHistoryEmpty => 'Lớp chưa có sổ chăm sóc nào được gửi.';

  @override
  String get dailyCareNoChildSelected => 'Chưa có thông tin bé để hiển thị sổ chăm sóc.';

  @override
  String get dailyCareDiscardTitle => 'Hoàn tác thay đổi?';

  @override
  String get dailyCareDiscardBody => 'Bỏ các thay đổi chưa gửi của ngày này.';

  @override
  String get dailyCareTodayProgressTitle => 'Nhật ký hôm nay';

  @override
  String dailyCareSectionsFraction(int done) {
    return '$done/4 mục';
  }

  @override
  String dailyCareSectionsRemaining(int count) {
    return '$count mục';
  }

  @override
  String get dailyCareAllergyLoadFailedTitle => 'Không tải được cảnh báo dị ứng lớp';

  @override
  String dailyCareAllergyLoadFailedMessage(String reason) {
    return '$reason — Chưa xác minh danh sách dị ứng, vui lòng kiểm tra hồ sơ trẻ trước khi cho ăn.';
  }

  @override
  String get dailyCareMealSafetyTitle => 'An toàn bữa ăn lớp';

  @override
  String get dailyCareAllergyListStale => 'Danh sách dị ứng (dữ liệu cũ)';

  @override
  String get dailyCareAllergyClassTitle => 'Cảnh báo dị ứng & y tế của lớp';

  @override
  String dailyCareChildrenCount(int count) {
    return '$count trẻ';
  }

  @override
  String get dailyCarePreviewAllergyUnverifiedTitle => 'Chưa xác minh cảnh báo dị ứng lớp';

  @override
  String get dailyCarePreviewAllergyUnverifiedMessage =>
      'Không tải được dị ứng. Hãy kiểm tra hồ sơ trẻ trước khi gửi sổ.';

  @override
  String dailyCarePreviewAllergyCountTitle(int count) {
    return 'Lớp có $count trẻ cần lưu ý dị ứng/y tế';
  }

  @override
  String get dailyCareSleepPickStartHelp => 'Chọn giờ bắt đầu ngủ';

  @override
  String get dailyCareSleepPickEndHelp => 'Chọn giờ thức dậy';

  @override
  String get dailyCareSleepEndBeforeStartError => 'Giờ thức dậy phải sau giờ bắt đầu ngủ';

  @override
  String get dailyCareSleepBothRequiredError => 'Vui lòng chọn cả giờ bắt đầu và giờ thức dậy';

  @override
  String get dailyCareSleepSheetTitle => 'Chọn giờ ngủ trưa';

  @override
  String get dailyCareSleepSheetSubtitle => 'Chọn giờ ngủ và giờ thức thực tế.';

  @override
  String get dailyCareSleepStartLabel => 'Bắt đầu ngủ';

  @override
  String get dailyCareSleepEndLabel => 'Thức dậy';

  @override
  String get dailyCareSleepInsertAction => 'Chèn giờ ngủ';

  @override
  String get dailyCareSleepPickAction => 'Chọn giờ ngủ';

  @override
  String get dailyCareTeacherProgressTitle => 'Tiến độ hôm nay';

  @override
  String dailyCareTeacherProgressSummary(int filled, int notesCount) {
    return '$filled/4 mục · $notesCount lưu ý';
  }

  @override
  String get dailyCareAllergyReminderMessage => 'Lưu ý dị ứng và sức khỏe từng bé trước khi gửi sổ.';

  @override
  String get rdCareStudentPreviewTitle => 'Xem trước nội dung gửi phụ huynh';

  @override
  String rdCareStudentPreviewSub(String studentName) {
    return 'Nội dung này sẽ hiển thị trực tiếp trong Sổ bé của phụ huynh bé $studentName.';
  }

  @override
  String get rdCareHistoryEmptyForDate => 'Chưa có báo cáo chăm sóc nào được lưu cho ngày đã chọn.';

  @override
  String get rdCareHistoryAllDatesBtn => 'Xem tất cả ngày';

  @override
  String get dailyCareActivitiesHint => 'Hoạt động học, vui chơi và tâm trạng chung của lớp...';

  @override
  String get dailyCareMealsHint => 'Tình hình ăn uống, khẩu phần và món các con thích...';

  @override
  String get dailyCareSleepHint => 'Khung giờ ngủ trưa và chất lượng giấc ngủ của lớp...';

  @override
  String get dailyCareHealthHint => 'Sức khỏe, vệ sinh và sinh hoạt chung trong ngày...';

  @override
  String get dailyCareSearchStudentHint => 'Tìm tên hoặc mã học sinh...';

  @override
  String get dailyCareNoMatchingStudent => 'Không tìm thấy học sinh phù hợp.';

  @override
  String get dailyCareSleepQuickRangesLabel => 'Chọn nhanh khung giờ ngủ trưa';

  @override
  String get dailyCareFooterEmptyHint => 'Nhập ít nhất 1 mục nhận xét chung hoặc 1 lưu ý riêng để gửi sổ';

  @override
  String get dailyCareRecordedBadge => 'Đã ghi';

  @override
  String get dailyCareNoteSeverityLabel => 'Mức lưu ý';

  @override
  String get dailyCareNoteSeverityMild => 'Bình thường';

  @override
  String get dailyCareNoteSeverityMedium => 'Cần chú ý';

  @override
  String get dailyCareNoteSeveritySevere => 'Quan trọng';

  @override
  String get dailyCareQuickPresetBtn => 'Gợi ý nhanh';

  @override
  String get dailyCareQuickPresetTitle => 'Chọn nhanh nhận xét';

  @override
  String get dailyCarePresetActivities1 => 'Cả lớp học tập hào hứng, ngoan ngoãn và chơi đoàn kết cùng bạn.';

  @override
  String get dailyCarePresetActivities2 => 'Các con tập thể dục sáng đều, tích cực tham gia tạo hình và góc vui chơi.';

  @override
  String get dailyCarePresetMeals1 => 'Các con ăn ngon miệng, hết suất sáng – trưa và uống sữa xế đầy đủ.';

  @override
  String get dailyCarePresetMeals2 => 'Đa số các con tự xúc ăn giỏi, hào hứng với món canh và tráng miệng hôm nay.';

  @override
  String get dailyCarePresetSleep1 => 'Cả lớp ngủ trưa đúng giờ (11:30 – 14:00), giấc ngủ sâu và ngoan.';

  @override
  String get dailyCarePresetSleep2 => 'Các con tự giác lên giường, ngủ đủ giấc và dậy tỉnh táo.';

  @override
  String get dailyCarePresetHealth1 => 'Sức khỏe cả lớp ổn định, rửa tay và vệ sinh cá nhân sạch sẽ trước bữa ăn.';

  @override
  String get dailyCarePresetHealth2 => 'Thời tiết chuyển mùa, cô đã nhắc các con uống nước ấm đầy đủ trong ngày.';

  @override
  String get feedbackTitle => 'Góp ý nhà trường';

  @override
  String get feedbackNewTitle => 'Gửi góp ý';

  @override
  String get feedbackNewAction => 'Gửi góp ý mới';

  @override
  String get feedbackEmptyTitle => 'Chưa có góp ý';

  @override
  String get feedbackEmptyMessage => 'Chỉ ban quản lý nhà trường nhận được góp ý.';

  @override
  String get feedbackCategory => 'Nhóm góp ý';

  @override
  String get feedbackCategoryGeneral => 'Chung';

  @override
  String get feedbackCategoryHealth => 'Sức khỏe';

  @override
  String get feedbackCategoryTuition => 'Học phí';

  @override
  String get feedbackCategoryService => 'Dịch vụ';

  @override
  String get feedbackCategoryComplaint => 'Khiếu nại';

  @override
  String get feedbackSubject => 'Tiêu đề';

  @override
  String get feedbackSubjectError => 'Tiêu đề cần từ 3 đến 160 ký tự';

  @override
  String get feedbackMessage => 'Nội dung';

  @override
  String get feedbackMessageError => 'Nội dung cần từ 10 đến 3000 ký tự';

  @override
  String feedbackForChild(String name) {
    return 'Góp ý về bé $name';
  }

  @override
  String get feedbackSubmit => 'Gửi góp ý';

  @override
  String get feedbackSubmitted => 'Đã gửi góp ý tới nhà trường.';

  @override
  String get feedbackSchoolResponse => 'Nhà trường phản hồi';

  @override
  String feedbackResponder(String name, String time) {
    return '$name · $time';
  }

  @override
  String feedbackSentAt(String time) {
    return 'Gửi lúc $time';
  }

  @override
  String get feedbackStatusInProgress => 'Đang xử lý';

  @override
  String get feedbackStatusClosed => 'Đã đóng';

  @override
  String get feedbackHeroEyebrow => 'Kết nối nhà trường';

  @override
  String get feedbackHeroTitle => 'Góp ý & phản hồi';

  @override
  String get feedbackHeroSubtitle => 'Trao đổi riêng với Ban quản lý';

  @override
  String get feedbackPrivacyAlertTitle => 'Bảo mật góp ý';

  @override
  String get feedbackPrivacyAlertMessage => 'Ban giám hiệu nhận góp ý riêng và phản hồi trong 24 giờ làm việc.';

  @override
  String get feedbackStatTotal => 'Tổng góp ý';

  @override
  String get feedbackStatResponded => 'Đã phản hồi';

  @override
  String get feedbackStatInProgress => 'Đang xử lý';

  @override
  String get feedbackHistoryHeader => 'Lịch sử góp ý';

  @override
  String get guardNotifications => 'Thông báo';

  @override
  String get guardGateLogTitle => 'Nhật ký cổng';

  @override
  String get guardFilterAll => 'Tất cả';

  @override
  String get guardLoadMore => 'Tải thêm';

  @override
  String get guardUpdateBtn => 'Cập nhật';

  @override
  String get guardGateDirectionArrival => 'Đến cổng';

  @override
  String get guardGateDirectionDeparture => 'Ra cổng';

  @override
  String get guardStatusWaitingPickup => 'Chờ đón';

  @override
  String get guardStatusAbsent => 'Vắng mặt';

  @override
  String get guardStatusOpen => 'Đang mở';

  @override
  String get guardStatusNew => 'Mới ghi nhận';

  @override
  String get guardStatusInProgress => 'Đang xử lý';

  @override
  String get guardStatusHandedOver => 'Đã bàn giao';

  @override
  String get guardStatusClosed => 'Đã đóng';

  @override
  String get guardSeverityEmergency => 'Khẩn cấp';

  @override
  String get guardSeveritySerious => 'Nghiêm trọng';

  @override
  String get guardSeverityNormal => 'Bình thường';

  @override
  String get guardPriorityHigh => 'Ưu tiên cao';

  @override
  String get guardPhoneLabel => 'Số điện thoại';

  @override
  String guardPhonePrefix(Object phone) {
    return 'SĐT: $phone';
  }

  @override
  String guardPhoneFullPrefix(Object phone) {
    return 'Số điện thoại: $phone';
  }

  @override
  String get guardVehiclePlateLabel => 'Biển số xe';

  @override
  String guardVehiclePlatePrefix(Object plate) {
    return 'Biển số: $plate';
  }

  @override
  String guardIdLast4Chip(Object last4) {
    return 'CCCD ***$last4';
  }

  @override
  String guardIdLast4ColonPrefix(Object last4) {
    return 'CCCD: ****$last4';
  }

  @override
  String guardIdLast4ParensPrefix(Object last4) {
    return 'CCCD (4 số cuối): ****$last4';
  }

  @override
  String guardConfirmIdLast4Line(Object last4) {
    return 'CCCD 4 số cuối: ****$last4';
  }

  @override
  String guardCheckInAt(Object time) {
    return 'Vào $time';
  }

  @override
  String guardCheckOutAt(Object time) {
    return 'Ra $time';
  }

  @override
  String guardHostPrefix(Object host) {
    return 'Gặp: $host';
  }

  @override
  String guardPickerPrefix(Object name) {
    return 'Người đón: $name';
  }

  @override
  String guardNotePrefix(Object note) {
    return 'Ghi chú: $note';
  }

  @override
  String guardEmergencyContactLine(Object contact, Object phoneLast4) {
    return 'Liên hệ khẩn cấp: $contact · ***$phoneLast4';
  }

  @override
  String guardChildLabel(Object name) {
    return 'Bé $name';
  }

  @override
  String guardChildWithClass(Object name, Object className) {
    return 'Bé $name · $className';
  }

  @override
  String get guardParentFallback => 'phụ huynh';

  @override
  String get guardPersonalVehicleFallback => 'Xe cá nhân';

  @override
  String get guardVehicleShortFallback => 'Xe';

  @override
  String guardVehicleInfoLine(Object info) {
    return 'Phương tiện: $info';
  }

  @override
  String get guardOtpProxyChip => 'OTP đón hộ';

  @override
  String get guardPhotoComparedCheckbox => 'Đã đối chiếu ảnh chân dung người đón (Bắt buộc)';

  @override
  String get guardNoMatchingStudentsTitle => 'Không tìm thấy học sinh phù hợp';

  @override
  String get guardRecordArrivalBtn => 'Ghi nhận bé đến cổng';

  @override
  String get guardAllowedAreaField => 'Khu vực được phép đến';

  @override
  String get guardOrgField => 'Đơn vị / Công ty';

  @override
  String get guardBadgeNumberField => 'Số thẻ khách';

  @override
  String get guardRecordedByInField => 'Người ghi nhận vào';

  @override
  String get guardCheckedOutByField => 'Người xác nhận ra';

  @override
  String get guardBoardTasksTitle => 'Nhiệm vụ Ban Giám hiệu';

  @override
  String get guardHandoverNoteField => 'Ghi chú bàn giao';

  @override
  String get guardPickerRelationField => 'Quan hệ với bé';

  @override
  String get guardGatePickupTitle => 'Cổng đón trẻ & QR';

  @override
  String get guardGatePickupLockedDesc => 'cổng đón trả trẻ, QR và OTP';

  @override
  String get guardGateRosterTab => 'Đón trả lớp';

  @override
  String get guardGateArrivalTab => 'Đến cổng';

  @override
  String get guardGateQrOtpTab => 'QR & OTP';

  @override
  String get guardUnknownOutcomeTitle => 'Chưa xác nhận được kết quả thao tác';

  @override
  String get guardUnknownOutcomeFallback =>
      'Thao tác vừa gửi bị mất kết nối hoặc quá thời gian chờ. Hãy tải lại trạng thái từ máy chủ để kiểm tra trước khi thực hiện lại.';

  @override
  String get guardUnknownOtpOutcomeHint =>
      'Chưa xác minh được kết quả gửi hoặc xác thực mã OTP. Tải lại danh sách không xác nhận được thao tác này. Hãy đối chiếu với người phụ trách trước khi tiếp tục; ứng dụng đang khóa thao tác ghi để tránh gửi lặp.';

  @override
  String get guardReloadStatusBtn => 'Tải lại trạng thái';

  @override
  String get guardHomeEyebrow => 'BẢO VỆ CỔNG';

  @override
  String guardHomeTitle(Object date) {
    return 'Trực cổng · $date';
  }

  @override
  String get guardHomeSubtitle => 'Kiểm soát khách ra vào, đón trả trẻ an toàn, giao nhận hàng và xử lý sự cố.';

  @override
  String get guardHomeQuickActionsSection => 'Tác vụ trực cổng nhanh';

  @override
  String get guardHomeVisitorsInsideSection => 'Khách đang ở trong trường';

  @override
  String get guardHomeOpenIncidentsSection => 'Sự cố an ninh đang theo dõi';

  @override
  String guardIncidentAtLocationSemantic(Object location) {
    return 'Chi tiết sự cố tại $location';
  }

  @override
  String get guardHomeLiveScansSection => 'Quét mặt Hikvision gần nhất';

  @override
  String get guardVisitorCheckoutConfirmTitle => 'Xác nhận khách rời trường';

  @override
  String guardVisitorCheckoutGateConfirmMsg(Object name) {
    return 'Ghi nhận khách $name đã rời khỏi cổng trường?';
  }

  @override
  String get guardConfirmGateOutBtn => 'Xác nhận ra cổng';

  @override
  String get guardSafetyTitle => 'Sự cố & Bàn giao ca';

  @override
  String get guardSafetyLockedDesc => 'sự cố an ninh, bàn giao ca và kích hoạt khẩn cấp';

  @override
  String get guardSafetyIncidentsTab => 'Sự cố an ninh';

  @override
  String get guardSafetyHandoversTab => 'Bàn giao ca';

  @override
  String get guardEmergencyCardTitle => 'Chế độ xử lý khẩn cấp';

  @override
  String get guardEmergencyCardDesc =>
      'Phát cảnh báo khẩn cấp tức thời tới Ban Giám hiệu, giáo viên và tổ bảo vệ khi xảy ra nguy cơ an ninh, cháy nổ hoặc y tế.';

  @override
  String get guardEmergencyActivateBtn => 'Kích hoạt chế độ khẩn cấp';

  @override
  String get guardLogsTitle => 'Khách & Giao nhận hàng';

  @override
  String get guardLogsLockedDesc => 'sổ khách ra vào và giao nhận hàng NCC';

  @override
  String get guardLogsVisitorsTab => 'Sổ khách ra vào';

  @override
  String get guardLogsDeliveriesTab => 'Giao nhận hàng NCC';

  @override
  String get guardArrivalSearchHint => 'Tìm tên bé, mã học sinh hoặc mã thẻ...';

  @override
  String get guardArrivalRuleTitle => 'Quy tắc ghi nhận qua cổng';

  @override
  String get guardArrivalRuleMsg =>
      'Tại đây bảo vệ chỉ ghi nhận bé ĐẾN cổng. Trả trẻ rời trường thực hiện ở mục Đón trả lớp.';

  @override
  String get guardArrivalLookupSection => 'Tra cứu học sinh & người đón';

  @override
  String get guardArrivalEmptySearchMsg => 'Kiểm tra lại tên bé, mã học sinh hoặc xóa bộ lọc tìm kiếm.';

  @override
  String get guardArrivalNoStudentsCard => 'Chưa có danh sách học sinh để tra cứu.';

  @override
  String guardGateLogTodaySection(Object count) {
    return 'Nhật ký cổng hôm nay ($count)';
  }

  @override
  String get guardGateLogEmptyToday => 'Chưa có lượt qua cổng nào trong ngày hôm nay.';

  @override
  String get guardConfirmPickupTitle => 'Xác nhận đối chiếu & giao trẻ';

  @override
  String get guardConfirmMandatoryAlertTitle => 'Bắt buộc đối chiếu trước khi bàn giao';

  @override
  String get guardConfirmMandatoryAlertMsg =>
      'Chỉ mở khóa xác nhận khi bảo vệ đã kiểm tra đủ giấy tờ, ảnh và biển số (nếu có).';

  @override
  String get guardConfirmIdentityCheck => 'Đã đối chiếu danh tính & giấy tờ người đón (Bắt buộc)';

  @override
  String guardConfirmVehicleCheck(Object plate) {
    return 'Đã đối chiếu phương tiện & biển số $plate (Bắt buộc)';
  }

  @override
  String get guardConfirmAbsentOverride => 'Bé có mặt thực tế hôm nay (bàn giao ngoại lệ)';

  @override
  String get guardHandoverNoteOptional => 'Ghi chú bàn giao (tùy chọn)';

  @override
  String get guardConfirmPickupSubmitBtn => 'Xác nhận giao trẻ';

  @override
  String get guardPickerHasPhotoHint => 'Hồ sơ có ảnh nhận diện người đón — cần đối chiếu trực tiếp.';

  @override
  String get guardDeliveryCheckoutTitle => 'Xác nhận xe giao hàng rời trường';

  @override
  String guardDeliveryCheckoutMsg(Object supplier) {
    return 'Ghi nhận xe giao hàng của $supplier đã rời khỏi cổng trường?';
  }

  @override
  String get guardDeliveryCheckoutBtn => 'Xe giao hàng ra';

  @override
  String get guardDeliveryStatExpectedPo => 'PO chờ giao';

  @override
  String get guardDeliveryStatTodayVehicles => 'Xe hôm nay';

  @override
  String get guardDeliveryStatusInside => 'Đang giao';

  @override
  String get guardDeliveryStatusDeparted => 'Đã rời cổng';

  @override
  String get guardDeliveryLogInBtn => 'Ghi nhận xe giao hàng vào';

  @override
  String guardDeliveryExpectedOrdersHeader(Object count) {
    return 'Đơn PO đã duyệt chờ giao ($count)';
  }

  @override
  String guardDeliveryLogHeader(Object total, Object inside) {
    return 'Sổ xe giao hàng ($total · $inside đang giao)';
  }

  @override
  String get guardDeliverySearchHint => 'Tìm nhà cung cấp, tài xế, mã PO, SĐT, người nhận, biển số...';

  @override
  String get guardDeliveryFilterEmptyTitle => 'Không có lượt giao hàng phù hợp';

  @override
  String get guardDeliveryFilterEmptyMsg => 'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ sổ giao hàng.';

  @override
  String get guardDeliveryEmptyDay => 'Chưa có lượt xe giao hàng nhà cung cấp nào trong ngày.';

  @override
  String get guardDeliveryReceiveByPoBtn => 'Tiếp nhận xe theo PO này';

  @override
  String guardDeliveryDetailSemantic(Object supplier) {
    return 'Chi tiết giao hàng $supplier';
  }

  @override
  String guardDeliveryCardSubtitle(Object driver, Object plate, Object recipient) {
    return 'Tài xế: $driver$plate · Nhận: $recipient';
  }

  @override
  String guardDeliveryPoCodePrefix(Object code) {
    return 'PO: $code';
  }

  @override
  String get guardDeliveryValidationError => 'Vui lòng nhập nhà cung cấp, tài xế, hàng hóa và người nhận.';

  @override
  String get guardDeliveryLinkPoLabel => 'Liên kết đơn mua hàng (PO)';

  @override
  String get guardDeliveryNoPoOption => 'Không liên kết đơn mua hàng';

  @override
  String get guardDeliverySupplierField => 'Nhà cung cấp *';

  @override
  String get guardDeliveryDriverField => 'Người giao hàng / Tài xế *';

  @override
  String get guardDeliveryItemsField => 'Hàng hóa giao đến *';

  @override
  String get guardDeliveryRecipientField => 'Người / Bộ phận nhận *';

  @override
  String get guardDeliverySubmitBtn => 'Ghi nhận xe vào giao hàng';

  @override
  String get guardDirectHandoverTitle => 'Bàn giao trẻ trực tiếp';

  @override
  String get guardSelectRegisteredPicker => 'Chọn người đón trong hồ sơ';

  @override
  String get guardEnterOtherPicker => 'Nhập người đón khác';

  @override
  String get guardUnregisteredPickerTitle => 'Quy định người đón chưa đăng ký';

  @override
  String get guardUnregisteredPickerMsg =>
      'Người đón ngoài danh sách ủy quyền bắt buộc có mã OTP xác thực từ phụ huynh hoặc xác nhận trực tiếp từ quản lý — không được bỏ qua quy trình xác minh.';

  @override
  String get guardPickerNameRequiredField => 'Họ tên người đón *';

  @override
  String get guardPickerRelationHint => 'VD: Ông ngoại, Cô ruột';

  @override
  String get guardVerifiedOtpIdField => 'Mã phiên OTP đã xác thực (nếu có)';

  @override
  String get guardDirectIdentityCheck => 'Đã đối chiếu danh tính người đón (Bắt buộc)';

  @override
  String guardDirectVehicleCheck(Object plate) {
    return 'Đã đối chiếu biển số $plate (Bắt buộc)';
  }

  @override
  String get guardDirectAbsentOverride => 'Bé có đi học thực tế hôm nay (bàn giao ngoại lệ)';

  @override
  String get guardDirectHandoverSubmitBtn => 'Xác nhận bàn giao trực tiếp';

  @override
  String get guardSchoolStaffFallback => 'Nhân sự trường';

  @override
  String guardAtTimeSuffix(Object time) {
    return ' lúc $time';
  }

  @override
  String guardActivatedByLine(Object actor, Object timeSuffix) {
    return 'Kích hoạt bởi $actor$timeSuffix';
  }

  @override
  String guardEmergencyActiveSemantic(Object title) {
    return 'Cảnh báo chế độ khẩn cấp đang bật: $title';
  }

  @override
  String get guardEmergencyActiveBannerTitle => 'CHẾ ĐỘ KHẨN CẤP ĐANG BẬT';

  @override
  String get guardEmergencyContactBoardNote => 'Liên hệ Ban Giám hiệu để kết thúc chế độ khẩn cấp.';

  @override
  String get guardMethodQr => 'Quét QR';

  @override
  String get guardMethodOtp => 'Mã OTP';

  @override
  String get guardMethodGateDevice => 'Thiết bị cổng';

  @override
  String get guardMethodPickup => 'Bàn giao trẻ';

  @override
  String get guardMethodManual => 'Thủ công';

  @override
  String get guardGateLogSubtitle => 'Lịch sử lượt học sinh đến cổng và bàn giao ra cổng theo ngày.';

  @override
  String get guardReadOnlyChip => 'Chỉ đọc';

  @override
  String get guardGateLogEmptyTitle => 'Chưa có lượt qua cổng';

  @override
  String get guardGateLogEmptyMsg => 'Không có ghi nhận lượt đến cổng hay ra cổng trong ngày đang chọn.';

  @override
  String get guardGateLogFilterEmptyTitle => 'Không có lượt phù hợp bộ lọc';

  @override
  String get guardGateLogFilterEmptyMsg => 'Thử chọn lại bộ lọc để xem toàn bộ nhật ký cổng trong ngày.';

  @override
  String guardRecordedByPrefix(Object name) {
    return 'Ghi nhận: $name';
  }

  @override
  String get guardCreateHandoverTitle => 'Tạo biên bản bàn giao ca trực';

  @override
  String get guardShiftField => 'Ca trực *';

  @override
  String get guardNoReceiversMsg => 'Chưa có tài khoản nhận bàn giao khả dụng.';

  @override
  String get guardReceiverField => 'Người nhận ca *';

  @override
  String get guardKeysEquipmentField => 'Chìa khóa & trang thiết bị';

  @override
  String get guardSaveSendHandoverBtn => 'Lưu & gửi bàn giao ca';

  @override
  String get guardAcceptHandoverTitle => 'Xác nhận nhận ca trực';

  @override
  String guardAcceptHandoverAlertTitle(Object name) {
    return 'Đối chiếu biên bản từ $name';
  }

  @override
  String guardAcceptHandoverAlertMsg(Object visitors, Object incidents) {
    return 'Khách còn lại: $visitors · Sự cố mở: $incidents. Trượt thanh bên dưới sau khi đã kiểm đếm đủ chìa khóa và thiết bị.';
  }

  @override
  String get guardAcceptHandoverNoteField => 'Ghi chú tiếp nhận (tùy chọn)';

  @override
  String get guardSlideAcceptHandoverLabel => 'Trượt để xác nhận nhận ca';

  @override
  String get guardSlideAcceptHandoverConfirmed => 'Đã xác nhận nhận ca';

  @override
  String get guardEmergencyOnlyBoardTitle => 'Chỉ Ban Giám hiệu mới có quyền kết thúc';

  @override
  String get guardEmergencyOnlyBoardMsg =>
      'Chỉ sử dụng khi có nguy cơ thực sự. Hệ thống sẽ phát cảnh báo ưu tiên tới Ban Giám hiệu, giáo viên và tổ bảo vệ.';

  @override
  String get guardEmergencyTypeField => 'Loại tình huống khẩn cấp *';

  @override
  String get guardEmergencyTitleField => 'Tiêu đề cảnh báo *';

  @override
  String get guardEmergencyInstructionsField => 'Hướng dẫn xử lý tức thời *';

  @override
  String get guardSlideActivateEmergencyLabel => 'Trượt để kích hoạt khẩn cấp';

  @override
  String get guardSlideActivateEmergencyConfirmed => 'Đang phát cảnh báo khẩn cấp...';

  @override
  String get guardHandoverStatTotal => 'Biên bản';

  @override
  String get guardHandoverStatPending => 'Chờ nhận';

  @override
  String get guardHandoverStatAccepted => 'Đã nhận';

  @override
  String get guardHandoverSafeProcessTitle => 'Quy trình bàn giao ca an toàn';

  @override
  String get guardHandoverSafeProcessMsg =>
      'Chỉ người được chỉ định nhận ca mới hiển thị nút xác nhận tiếp nhận bàn giao.';

  @override
  String get guardCreateHandoverBtn => 'Tạo bàn giao ca';

  @override
  String get guardHandoverEmptyDay => 'Chưa có biên bản bàn giao ca nào trong ngày.';

  @override
  String guardHandoverFromToLine(Object from, Object to) {
    return 'Giao: $from → Nhận: $to';
  }

  @override
  String get guardHandoverAcceptedChip => 'Đã nhận ca';

  @override
  String get guardHandoverPendingChip => 'Chờ xác nhận';

  @override
  String guardHandoverVisitorsRemainingChip(Object count) {
    return 'Khách còn lại: $count';
  }

  @override
  String guardHandoverOpenIncidentsChip(Object count) {
    return 'Sự cố đang mở: $count';
  }

  @override
  String guardHandoverEquipmentPrefix(Object items) {
    return 'Trang thiết bị & chìa khóa: $items';
  }

  @override
  String guardHandoverAcceptNotePrefix(Object note) {
    return 'Ghi chú nhận ca: $note';
  }

  @override
  String guardHandoverCreatedAt(Object time) {
    return 'Lập lúc $time';
  }

  @override
  String guardHandoverAcceptedAtSuffix(Object time) {
    return ' · Nhận lúc $time';
  }

  @override
  String get guardAcceptHandoverBtn => 'Xác nhận nhận ca';

  @override
  String guardShiftPendingBadge(Object shift) {
    return '$shift · Chờ nhận ca';
  }

  @override
  String guardShiftOnDutyBadge(Object shift) {
    return '$shift · Đang trực';
  }

  @override
  String get guardQuickSearchBtn => 'Tìm trẻ / người đón';

  @override
  String get guardReportIncidentBtn => 'Báo cáo sự cố';

  @override
  String guardHeroHeadlineVisitors(Object count) {
    return '$count khách đang trong trường';
  }

  @override
  String get guardHeroEyebrow => 'TRẠNG THÁI AN NINH CỔNG';

  @override
  String guardHeroSubtitle(Object waiting, Object verify, Object incidents, Object handovers) {
    return '$waiting chờ đón · $verify cần xác minh · $incidents sự cố mở · $handovers bàn giao chờ nhận';
  }

  @override
  String get guardHeroBadgeAttention => 'Cần chú ý';

  @override
  String get guardHeroBadgeStable => 'Ổn định';

  @override
  String get guardKpiWaitingPickup => 'Chờ đón hôm nay';

  @override
  String get guardKpiNeedsVerification => 'Cần xác minh';

  @override
  String get guardKpiVisitorsInside => 'Khách trong trường';

  @override
  String get guardKpiOpenIncidents => 'Sự cố mở';

  @override
  String get guardKpiDeliveries => 'Giao hàng';

  @override
  String get guardChecklistTitle => 'Checklist trực ca & kiểm tra cổng';

  @override
  String get guardChecklistSubtitle => 'Chạm từng mục để xác nhận kiểm tra an ninh đầu ca';

  @override
  String get guardChecklistAllDone => 'Đã hoàn tất kiểm tra an ninh đầu ca trực';

  @override
  String get guardChecklistPerimeterTitle => 'Kiểm tra khóa cổng, rào chắn & khu vực đón trả';

  @override
  String get guardChecklistPerimeterSub => 'Đảm bảo lối ra vào thông thoáng, an toàn cho trẻ';

  @override
  String get guardChecklistPerimeterTag => 'Đầu ca';

  @override
  String get guardChecklistDeviceTitle => 'Kiểm tra thiết bị quét mặt Hikvision & thẻ khách';

  @override
  String guardChecklistDeviceActiveSub(Object count) {
    return 'Đã ghi nhận $count lượt quét gần đây';
  }

  @override
  String get guardChecklistDeviceIdleSub => 'Chạm để xác nhận thiết bị cổng hoạt động bình thường';

  @override
  String get guardChecklistDeviceTag => 'Thiết bị';

  @override
  String get guardChecklistHandoverTitle => 'Đối chiếu sổ bàn giao ca & chìa khóa';

  @override
  String guardChecklistHandoverPendingSub(Object count) {
    return 'Còn $count biên bản bàn giao chờ nhận';
  }

  @override
  String get guardChecklistHandoverClearSub => 'Không còn biên bản bàn giao tồn đọng';

  @override
  String get guardChecklistHandoverTag => 'Bàn giao';

  @override
  String get guardTileGatePickup => 'Đón trẻ & QR';

  @override
  String get guardTileVisitorsDeliveries => 'Khách & Hàng';

  @override
  String get guardTileSafetyShift => 'Sự cố & Ca';

  @override
  String get guardTileTimekeeping => 'Chấm công';

  @override
  String get guardTileSchedule => 'Lịch trực';

  @override
  String get guardBoardTasksSecuritySub => 'Xem công việc phân công cho tổ bảo vệ trong ngày';

  @override
  String get guardNoVisitorsInside => 'Hiện không có khách ngoài nào đang ở trong khuôn viên trường.';

  @override
  String guardVisitorDetailViewSemantic(Object name) {
    return 'Xem chi tiết khách $name';
  }

  @override
  String guardBadgePrefix(Object badge) {
    return 'Thẻ: $badge';
  }

  @override
  String get guardCheckoutVisitorBtn => 'Check-out khách rời trường';

  @override
  String get guardNoLiveScans => 'Chưa ghi nhận lượt quét khuôn mặt gần đây từ thiết bị cổng.';

  @override
  String get guardRolePrincipal => 'Ban Giám hiệu';

  @override
  String get guardRoleVicePrincipal => 'Phó Hiệu trưởng';

  @override
  String get guardRoleAdmin => 'Quản trị trường';

  @override
  String get guardRoleGuard => 'Bảo vệ';

  @override
  String get guardRoleTeacher => 'Giáo viên';

  @override
  String get guardRoleHr => 'Nhân sự';

  @override
  String get guardRoleChef => 'Bếp / Dinh dưỡng';

  @override
  String get guardRoleAccountant => 'Kế toán';

  @override
  String get guardRoleNurse => 'Y tế';

  @override
  String get guardRoleSystem => 'Hệ thống';

  @override
  String guardRelatedStudentChip(Object name) {
    return 'Liên quan: $name';
  }

  @override
  String get guardIncidentDescLabel => 'Mô tả sự việc';

  @override
  String get guardIncidentActionTakenLabel => 'Biện pháp xử lý ban đầu';

  @override
  String get guardIncidentResolutionLabel => 'Ghi chú cập nhật';

  @override
  String get guardIncidentTimelineSection => 'Dòng thời gian xử lý';

  @override
  String get guardIncidentTimelineReported => 'Báo cáo sự cố';

  @override
  String get guardSecurityTeamFallback => 'Tổ bảo vệ';

  @override
  String get guardIncidentTimelineAck => 'Ban Giám hiệu tiếp nhận';

  @override
  String get guardSchoolMgmtFallback => 'Quản lý trường';

  @override
  String get guardIncidentTimelineDirective => 'Chỉ đạo quản lý';

  @override
  String get guardIncidentActionHandOver => 'Bàn giao quản lý';

  @override
  String get guardIncidentLockedHandedOver => 'Sự cố đã bàn giao cho Ban Giám hiệu xử lý — không thể chỉnh sửa.';

  @override
  String get guardIncidentLockedClosed => 'Sự cố đã được đóng bởi Ban Giám hiệu.';

  @override
  String get guardIncidentReadOnlyHint => 'Chế độ xem chi tiết chỉ đọc.';

  @override
  String guardIncidentUpdateTitle(Object status) {
    return 'Cập nhật: $status';
  }

  @override
  String get guardIncidentResolutionNoteLabel => 'Ghi chú xử lý (tùy chọn)';

  @override
  String get guardReportIncidentSheetTitle => 'Báo cáo sự cố an ninh';

  @override
  String get guardOnSiteEmergencyAlertTitle => 'Lưu ý quy trình khẩn cấp tại chỗ';

  @override
  String get guardIncidentCategoryField => 'Loại sự cố *';

  @override
  String get guardIncidentSeverityField => 'Mức độ nghiêm trọng *';

  @override
  String get guardIncidentSeverityNormalOpt => 'Thông thường';

  @override
  String get guardIncidentSeveritySeriousOpt => 'Nghiêm trọng (cảnh báo BGH)';

  @override
  String get guardIncidentSeverityEmergencyOpt => 'Khẩn cấp (cảnh báo ưu tiên)';

  @override
  String get guardIncidentLocationField => 'Vị trí xảy ra *';

  @override
  String get guardIncidentDescField => 'Mô tả sự việc *';

  @override
  String get guardIncidentSubmitBtn => 'Gửi báo cáo sự cố';

  @override
  String get guardIncidentStatTotal => 'Tổng sự cố';

  @override
  String get guardIncidentCreateNewBtn => 'Báo cáo sự cố mới';

  @override
  String get guardIncidentEmpty => 'Chưa ghi nhận sự cố an ninh nào.';

  @override
  String get guardIncidentFilterEmptyTitle => 'Không có sự cố phù hợp bộ lọc';

  @override
  String get guardIncidentFilterEmptyMsg => 'Chưa có sự cố nào thuộc mức độ hoặc trạng thái đang chọn.';

  @override
  String guardIncidentDetailSemantic(Object category, Object location) {
    return 'Chi tiết sự cố $category tại $location';
  }

  @override
  String guardIncidentActionTakenPrefix(Object action) {
    return 'Xử lý ban đầu: $action';
  }

  @override
  String guardResolutionNotePrefix(Object note) {
    return 'Ghi chú cập nhật: $note';
  }

  @override
  String get guardBoardDirectivesHeading => 'Chỉ đạo từ Ban Giám hiệu:';

  @override
  String get guardOtpStep1Title => 'Bước 1: Gửi mã OTP tới phụ huynh';

  @override
  String get guardOtpNoStudentsHint => 'Hãy tìm học sinh ở mục \"Đến cổng\" trước khi gửi OTP.';

  @override
  String get guardSelectStudentField => 'Chọn học sinh *';

  @override
  String get guardOtpProxyNameField => 'Họ tên người đón hộ *';

  @override
  String get guardOtpProxyPhoneField => 'Số điện thoại người đón *';

  @override
  String get guardOtpIdLast4Field => '4 số cuối CCCD (tùy chọn)';

  @override
  String get guardOtpPlateField => 'Biển số xe (tùy chọn)';

  @override
  String get guardOtpSendBtn => 'Gửi OTP tới phụ huynh';

  @override
  String get guardOtpStep2Title => 'Bước 2: Nhập mã OTP từ phụ huynh';

  @override
  String get guardOtpWaitingChip => 'Đang chờ OTP';

  @override
  String guardOtpPickerPhoneLine(Object last4) {
    return 'SĐT người đón: ***$last4';
  }

  @override
  String guardOtpExpiresAtSuffix(Object time) {
    return ' · Hết hạn lúc $time';
  }

  @override
  String get guardOtpSixDigitsField => 'Mã OTP 6 chữ số *';

  @override
  String get guardOtpVerifyBtn => 'Xác thực OTP';

  @override
  String get guardOtpNewRequestBtn => 'Tạo yêu cầu OTP mới';

  @override
  String guardOtpValidCardTitle(Object studentName) {
    return 'OTP hợp lệ · Bé $studentName';
  }

  @override
  String guardOtpProxyPickerLine(Object name) {
    return 'Người đón hộ: $name';
  }

  @override
  String get guardOtpVerifiedChip => 'Đã xác thực OTP';

  @override
  String get guardOtpConfirmNowBtn => 'Đối chiếu & xác nhận giao trẻ ngay';

  @override
  String get guardOtpResetBtn => 'Hoàn tất / Tạo phiên OTP khác';

  @override
  String get guardPickerPhotoDefaultLabel => 'Ảnh chân dung người đón đã đăng ký';

  @override
  String guardPickerPhotoNamedLabel(Object name) {
    return 'Ảnh chân dung người đón · $name';
  }

  @override
  String get guardPickerPhotoErrorMsg =>
      'Không tải được ảnh hồ sơ người đón — vui lòng kiểm tra trực tiếp giấy tờ tùy thân trước khi xác nhận.';

  @override
  String get guardPickupSafetyAlertTitle => 'Lưu ý an toàn bàn giao trẻ';

  @override
  String get guardPickupSafetyAlertMsg =>
      'Đăng ký người đón chưa phải xác minh — vui lòng đối chiếu giấy tờ, ảnh và biển số tại cổng trước khi bàn giao.';

  @override
  String get guardScheduledPickupSection => 'Thông tin lịch đón đã đăng ký';

  @override
  String guardRegisteredPickersSection(Object count) {
    return 'Danh sách người đón đã đăng ký ($count)';
  }

  @override
  String get guardNoRegisteredPickersMsg =>
      'Học sinh chưa có người đón đăng ký sẵn — cần OTP từ phụ huynh hoặc xác minh Ban Giám hiệu.';

  @override
  String guardHandedOverToLine(Object picker, Object timeSuffix, Object confirmedSuffix) {
    return 'Đã bàn giao cho $picker$timeSuffix$confirmedSuffix';
  }

  @override
  String guardConfirmedBySuffix(Object name) {
    return ' · Xác nhận: $name';
  }

  @override
  String get guardProceedVerifyHandoverBtn => 'Tiến hành đối chiếu & bàn giao';

  @override
  String get guardDirectHandoverOtherPickerBtn => 'Bàn giao trực tiếp (người đón khác)';

  @override
  String get guardProceedDirectHandoverBtn => 'Tiến hành đối chiếu & bàn giao trực tiếp';

  @override
  String get guardAuthorizedRegisteredChip => 'Ủy quyền đăng ký';

  @override
  String guardExpectedPickupTimeLine(Object time) {
    return 'Giờ đón dự kiến: $time';
  }

  @override
  String guardParentNotePrefix(Object note) {
    return 'Ghi chú phụ huynh: $note';
  }

  @override
  String guardScheduledPickupSemantic(Object studentName) {
    return 'Chi tiết lịch đón bé $studentName';
  }

  @override
  String get guardAwaitingHandoverChip => 'Chờ giao';

  @override
  String get guardViewDetailVerifyBtn => 'Xem chi tiết & đối chiếu';

  @override
  String guardRosterStudentSemantic(Object studentName) {
    return 'Chi tiết đón trẻ bé $studentName';
  }

  @override
  String guardDepartedShortLine(Object picker, Object timeSuffix) {
    return 'Đã giao cho $picker$timeSuffix';
  }

  @override
  String get guardUndoHandoverBtn => 'Hoàn tác bàn giao';

  @override
  String get guardUndoHandoverDialogTitle => 'Hoàn tác bàn giao trẻ';

  @override
  String get guardUndoHandoverReasonLabel => 'Lý do hoàn tác *';

  @override
  String guardUndoHandoverDialogMsg(Object studentName) {
    return 'Hệ thống sẽ gửi thông báo đính chính tới phụ huynh của bé $studentName.';
  }

  @override
  String get guardViewDetailConfirmBtn => 'Xem chi tiết & xác nhận giao trẻ';

  @override
  String get guardViewDetailHandoverBtn => 'Xem chi tiết & bàn giao';

  @override
  String get guardNoActiveClassrooms => 'Hiện chưa có lớp học hoạt động nào để theo dõi đón trả.';

  @override
  String get guardRosterSearchHint => 'Tìm tên bé, mã học sinh hoặc người đón...';

  @override
  String get guardScheduledPickupsHeader => 'Lịch đón đăng ký trước';

  @override
  String guardStudentListHeader(Object count) {
    return 'Danh sách học sinh ($count)';
  }

  @override
  String get guardClassroomNoStudents => 'Lớp chưa có học sinh đang theo học.';

  @override
  String get guardRosterFilterEmptyMsg => 'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ danh sách lớp.';

  @override
  String get guardSelectClassroomPrompt => 'Chọn một lớp để xem danh sách trả trẻ hôm nay.';

  @override
  String get guardQrCardTitle => 'Kiểm tra mã QR tại cổng';

  @override
  String get guardQrCardSubtitle => 'Nhập hoặc dán mã QR lịch đón (PICKUP:...) hoặc mã thẻ học sinh (STUDENT:...).';

  @override
  String get guardQrInputLabel => 'Mã QR / Mã thẻ';

  @override
  String get guardQrInputHint => 'VD: PICKUP:A1B2C3D4 hoặc HS001';

  @override
  String get guardQrCheckBtn => 'Kiểm tra mã QR';

  @override
  String get guardOtpSectionTitle => 'OTP đón hộ cho người chưa ủy quyền';

  @override
  String guardQrPickupResultTitle(Object studentName) {
    return 'Lịch đón: $studentName';
  }

  @override
  String get guardQrValidChip => 'Hợp lệ';

  @override
  String get guardVerifyConfirmHandoverBtn => 'Đối chiếu & xác nhận giao trẻ';

  @override
  String get guardGateStatusArrived => 'Đã vào trường';

  @override
  String get guardGateStatusNotRecorded => 'Chưa qua cổng';

  @override
  String get guardQuickSearchTitle => 'Tra cứu nhanh học sinh & người đón';

  @override
  String get guardQuickSearchSubtitle =>
      'Tìm xuyên tất cả lớp học — chỉ hiển thị 4 số cuối SĐT/CCCD để bảo vệ thông tin trẻ.';

  @override
  String get guardQuickSearchHint => 'Nhập tên bé, mã học sinh hoặc mã thẻ...';

  @override
  String get guardQuickSearchFilterEmptyMsg => 'Thử lại tên bé, mã học sinh hoặc xóa bộ lọc.';

  @override
  String get guardQuickSearchEmptyTitle => 'Chưa có danh sách học sinh';

  @override
  String get guardQuickSearchEmptyMsg => 'Nhập tên hoặc mã học sinh để tra cứu nhanh.';

  @override
  String get guardRecordArrivalShortBtn => 'Ghi nhận đến cổng';

  @override
  String get guardOpenGatePickupBtn => 'Mở cổng đón trẻ';

  @override
  String get guardSecurityOnlyBannerTitle => 'Chức năng dành riêng cho bảo vệ trực cổng';

  @override
  String guardSecurityOnlyBannerMsg(Object feature) {
    return 'Tài khoản nhân viên hỗ trợ không sử dụng mục $feature. Vui lòng quay lại không gian làm việc của bạn để chấm công, xem lịch và thông báo.';
  }

  @override
  String get guardBackToSupportWorkspaceBtn => 'Về không gian nhân viên hỗ trợ';

  @override
  String get guardSupportEyebrow => 'NHÂN VIÊN HỖ TRỢ';

  @override
  String get guardSupportHomeTitle => 'Không gian nhân viên hỗ trợ';

  @override
  String get guardSupportHeroEyebrow => 'HỒ SƠ CÔNG TÁC';

  @override
  String guardSupportHelloHeadline(Object name) {
    return '$name';
  }

  @override
  String guardSupportCodePrefix(Object code) {
    return 'Mã: $code';
  }

  @override
  String get guardSupportDailyToolsSection => 'Tiện ích công việc hằng ngày';

  @override
  String get guardSupportDailyChecklistSection => 'Nhắc việc trong ngày';

  @override
  String get guardSupportChecklistSubtitle => 'Chạm từng mục để đánh dấu công việc đã kiểm tra hôm nay';

  @override
  String get guardSupportChecklistAllDone => 'Hoàn tất mọi đầu việc nhắc nhở hôm nay';

  @override
  String get guardVerifyReasonOtp => 'Đón hộ qua mã OTP';

  @override
  String get guardVerifyReasonPhoto => 'Cần đối chiếu ảnh chân dung';

  @override
  String guardVerifyReasonVehicle(Object plate) {
    return 'Cần đối chiếu biển số $plate';
  }

  @override
  String get guardVerifyReasonAbsent => 'Bé đang điểm danh vắng mặt';

  @override
  String get guardVerificationQueueTitle => 'Trường hợp cần xác minh';

  @override
  String guardVerificationQueueCountChip(Object count) {
    return '$count trường hợp';
  }

  @override
  String get guardVerificationNoBypassTitle => 'Không bỏ qua quy trình xác minh';

  @override
  String get guardVerificationNoBypassMsg =>
      'Mọi trường hợp dưới đây cần đối chiếu kỹ tại Cổng đón trẻ hoặc liên hệ trực tiếp Ban Giám hiệu khi có sai khác.';

  @override
  String get guardVerificationEmptyTitle => 'Không có trường hợp cần xác minh đặc biệt';

  @override
  String get guardVerificationEmptyMsg => 'Các lượt đón và an ninh cổng hiện đang ổn định.';

  @override
  String guardVerificationIncidentsHeader(Object count) {
    return 'Cảnh báo an ninh cổng ($count)';
  }

  @override
  String guardVerificationPickupsHeader(Object count) {
    return 'Lịch đón cần đối chiếu kỹ ($count)';
  }

  @override
  String get guardOtpChip => 'OTP';

  @override
  String get guardVerifyChip => 'Đối chiếu';

  @override
  String get guardOpenGateToVerifyBtn => 'Mở cổng đón trẻ để xác minh';

  @override
  String get guardAlertChip => 'Cảnh báo';

  @override
  String get guardHoldChildSafeWarning => 'Giữ trẻ an toàn tại khu vực cổng và liên hệ ngay Ban Giám hiệu để xác minh.';

  @override
  String get guardViewIncidentDetailBtn => 'Xem chi tiết sự cố';

  @override
  String guardVisitorDetailSubtitle(Object date) {
    return 'Khách ra vào · $date';
  }

  @override
  String get guardVisitorStatusInside => 'Đang trong trường';

  @override
  String get guardVisitorStatusCheckedOut => 'Đã rời trường';

  @override
  String get guardPurposeField => 'Mục đích';

  @override
  String get guardVisitorHostDetailField => 'Người / bộ phận tiếp đón';

  @override
  String get guardVisitorAllowedAreaDetailField => 'Khu vực được phép';

  @override
  String get guardIdLast4DetailField => 'CCCD (4 số cuối)';

  @override
  String get guardVisitorCheckInTimeField => 'Giờ vào cổng';

  @override
  String get guardVisitorCheckOutTimeField => 'Giờ rời cổng';

  @override
  String guardDeliveryDetailSubtitle(Object date) {
    return 'Giao nhận hàng NCC · $date';
  }

  @override
  String get guardDeliveryPoCodeField => 'Mã đơn PO';

  @override
  String get guardDeliveryDriverDetailField => 'Tài xế giao hàng';

  @override
  String get guardDeliveryItemsDetailField => 'Hàng hóa giao nhận';

  @override
  String get guardDeliveryRecipientDetailField => 'Người nhận tại trường';

  @override
  String get guardDeliveryAreaDetailField => 'Khu vực giao nhận';

  @override
  String get guardDeliveryCheckInTimeField => 'Giờ xe vào cổng';

  @override
  String get guardDeliveryCheckOutTimeField => 'Giờ xe rời cổng';

  @override
  String get guardDeliveryCheckoutConfirmBtn => 'Xác nhận xe giao hàng ra';

  @override
  String get guardVisitorValidationRequired => 'Vui lòng nhập họ tên khách, mục đích và người cần gặp.';

  @override
  String get guardVisitorValidationId4 => 'Giấy tờ tùy thân chỉ nhập đúng 4 chữ số cuối.';

  @override
  String get guardCreateVisitorTitle => 'Ghi nhận khách vào trường';

  @override
  String get guardVisitorNameField => 'Họ tên khách *';

  @override
  String get guardVisitorPurposeField => 'Mục đích liên hệ *';

  @override
  String get guardVisitorHostField => 'Người / bộ phận cần gặp *';

  @override
  String get guardIdLast4ShortField => '4 số cuối CCCD';

  @override
  String get guardSaveVisitorBtn => 'Lưu khách vào trường';

  @override
  String guardVisitorCheckoutCampusConfirmMsg(Object name) {
    return 'Ghi nhận khách $name đã rời khỏi trường?';
  }

  @override
  String get guardVisitorCheckoutBtn => 'Khách rời trường';

  @override
  String get guardVisitorStatTotal => 'Tổng khách';

  @override
  String get guardVisitorStatInside => 'Trong trường';

  @override
  String get guardVisitorStatOut => 'Đã rời';

  @override
  String get guardVisitorLogInBtn => 'Ghi nhận khách vào';

  @override
  String get guardVisitorSearchHint => 'Tìm tên khách, đơn vị, thẻ, SĐT, người gặp, biển số...';

  @override
  String get guardVisitorFilterEmptyTitle => 'Không có lượt khách phù hợp bộ lọc';

  @override
  String get guardVisitorFilterEmptyMsg => 'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ sổ khách.';

  @override
  String get guardVisitorEmptyDay => 'Chưa có lượt khách ra vào nào trong ngày.';

  @override
  String guardVisitorDetailSemantic(Object name) {
    return 'Chi tiết khách $name';
  }

  @override
  String guardBadgeShortPrefix(Object badge) {
    return 'Thẻ $badge';
  }

  @override
  String get guardResolveEmergencyBtn => 'Kết thúc chế độ khẩn cấp';

  @override
  String get guardResolveEmergencyTitle => 'Kết thúc chế độ khẩn cấp';

  @override
  String get guardResolveEmergencyNoteLabel => 'Biên bản xử lý & xác nhận an toàn *';

  @override
  String get guardResolveEmergencyNoteHint => 'Nhập kết quả kiểm tra an toàn (tối thiểu 5 ký tự)';

  @override
  String get guardResolveEmergencyNoteMinError => 'Vui lòng nhập tối thiểu 5 ký tự biên bản kết thúc.';

  @override
  String get guardOtpFirstGuideNote =>
      'Ưu tiên xác thực bằng mã OTP 6 số từ phụ huynh và đối chiếu CCCD người đón ủy quyền.';

  @override
  String get healthTitle => 'Sức khỏe của bé';

  @override
  String get healthProfileTitle => 'Hồ sơ bé';

  @override
  String get healthHeightLabel => 'Chiều cao';

  @override
  String get healthWeightLabel => 'Cân nặng';

  @override
  String healthCmValue(String value) {
    return '$value cm';
  }

  @override
  String healthKgValue(String value) {
    return '$value kg';
  }

  @override
  String get healthGrowthSection => 'Biểu đồ tăng trưởng';

  @override
  String get healthGrowthEmpty => 'Chưa có số đo chiều cao, cân nặng.';

  @override
  String get healthGrowthSeriesHeight => 'Chiều cao (cm)';

  @override
  String get healthGrowthSeriesWeight => 'Cân nặng (kg)';

  @override
  String healthGrowthChartSemantics(String metric, int count, String summary) {
    return 'Biểu đồ tăng trưởng $metric với $count lần đo. $summary';
  }

  @override
  String get healthGrowthSinglePointNote => 'Cần ít nhất 2 lần đo để vẽ xu hướng.';

  @override
  String get healthAllergiesSection => 'Dị ứng';

  @override
  String get healthAllergiesEmpty => 'Chưa ghi nhận dị ứng.';

  @override
  String get healthConditionsSection => 'Bệnh nền & lưu ý y tế';

  @override
  String get healthConditionsEmpty => 'Chưa ghi nhận bệnh nền.';

  @override
  String get healthBloodTypeLabel => 'Nhóm máu';

  @override
  String get healthBloodTypeUnknown => 'Chưa cập nhật';

  @override
  String get healthVaccinationsSection => 'Lịch sử tiêm chủng';

  @override
  String get healthVaccinationsEmpty => 'Chưa ghi nhận mũi tiêm nào.';

  @override
  String get healthEmergencySection => 'Liên hệ khẩn cấp';

  @override
  String get healthEmergencyName => 'Người liên hệ';

  @override
  String get healthEmergencyPhone => 'Số điện thoại';

  @override
  String get healthEmergencyEmpty => 'Chưa cập nhật liên hệ khẩn cấp.';

  @override
  String get healthRequestUpdateButton => 'Đề nghị sửa hồ sơ';

  @override
  String get healthProfileRequestUpdateButton => 'Yêu cầu cập nhật hồ sơ';

  @override
  String get healthInfoSection => 'Thông tin cơ bản';

  @override
  String get healthStudentCode => 'Mã học sinh';

  @override
  String get healthFullName => 'Họ và tên';

  @override
  String get healthBirthDate => 'Ngày sinh';

  @override
  String get healthGender => 'Giới tính';

  @override
  String get healthGenderMale => 'Nam';

  @override
  String get healthGenderFemale => 'Nữ';

  @override
  String get healthClassName => 'Lớp học';

  @override
  String get healthAddress => 'Địa chỉ';

  @override
  String get healthPickersSection => 'Người được phép đón';

  @override
  String get healthPickersEmpty => 'Chưa có danh sách người được phép đón.';

  @override
  String get healthNoChildSelected => 'Chưa chọn học sinh để xem thông tin.';

  @override
  String get healthRecordDisclaimer => 'Số liệu lấy nguyên trạng từ hồ sơ nhà trường, không thay thế tư vấn y tế.';

  @override
  String healthVaccinationDose(int dose) {
    return 'Mũi $dose';
  }

  @override
  String get healthGenderOther => 'Khác';

  @override
  String healthLatestMeasuredDate(String date) {
    return 'Ngày đo gần nhất: $date';
  }

  @override
  String get rdHealthParentContactSection => 'Phụ huynh liên kết';

  @override
  String get rdHealthEmergencyContactSection => 'Liên hệ khẩn cấp';

  @override
  String get rdHealthSchoolVerifiedSection => 'Thông tin nhà trường xác nhận';

  @override
  String get rdHealthAdmissionDateLabel => 'Ngày nhập học';

  @override
  String get rdHealthSchoolYearLabel => 'Năm học';

  @override
  String get rdHealthSummarySection => 'Tóm tắt sức khỏe & lưu ý';

  @override
  String get rdHealthOpenFullBtn => 'Xem chi tiết sức khỏe & biểu đồ';

  @override
  String get rdHealthViewProfileRequestsBtn => 'Xem các yêu cầu sửa hồ sơ đã gửi';

  @override
  String get rdHealthTransferHistorySection => 'Lịch sử chuyển lớp';

  @override
  String get rdHealthTransferHistoryEmpty => 'Bé chưa phát sinh lịch sử chuyển lớp.';

  @override
  String rdHealthTransferArrow(String fromClass, String toClass) {
    return '$fromClass → $toClass';
  }

  @override
  String get rdHealthVaxStatusCompleted => 'Đã tiêm';

  @override
  String get rdHealthVaxStatusScheduled => 'Đã hẹn lịch';

  @override
  String get rdHealthVaxStatusMissed => 'Chưa tiêm / Hoãn';

  @override
  String rdHealthVaxFacility(String facility) {
    return 'Cơ sở tiêm: $facility';
  }

  @override
  String get healthGrowthSequenceAxisNote => 'Thiếu ngày đo nên biểu đồ xếp theo thứ tự lần đo.';

  @override
  String get healthGrowthDataTableHeader => 'Các lần đo';

  @override
  String get hrOpsPrevMonth => 'Tháng trước';

  @override
  String get hrOpsNextMonth => 'Tháng sau';

  @override
  String get hrOpsNotifications => 'Thông báo';

  @override
  String get hrOpsNotificationsSemantic => 'Thông báo nhân sự';

  @override
  String get hrOpsPersonalAttendance => 'Chấm công cá nhân';

  @override
  String get hrOpsBoardTasks => 'Nhiệm vụ Ban Giám hiệu';

  @override
  String get hrOpsAll => 'Tất cả';

  @override
  String hrOpsReasonPrefix(Object reason) {
    return 'Lý do: $reason';
  }

  @override
  String get hrOpsReasonLabel => 'Lý do';

  @override
  String get hrOpsNoReason => 'Không ghi lý do';

  @override
  String get hrOpsNoValue => 'Không';

  @override
  String get hrOpsPhone => 'Số điện thoại';

  @override
  String get hrOpsPhoneShort => 'SĐT';

  @override
  String get hrOpsEmail => 'Email';

  @override
  String get hrOpsSaveChanges => 'Lưu thay đổi';

  @override
  String get hrOpsUpdate => 'Cập nhật';

  @override
  String get hrOpsDepartmentLabel => 'Tổ / bộ phận';

  @override
  String get hrOpsContractLabel => 'Hợp đồng';

  @override
  String hrOpsByActorAt(Object username, Object time) {
    return 'Bởi @$username · $time';
  }

  @override
  String get hrOpsAssignReplacement => 'Điều động thay thế';

  @override
  String get hrOpsUncovered => 'Chưa phủ';

  @override
  String get hrOpsOnDuty => 'Đang trực';

  @override
  String hrOpsMissingTeachersChip(Object count) {
    return 'Thiếu $count GV';
  }

  @override
  String hrOpsPresentTeachersRatio(Object present, Object required) {
    return 'Hiện diện $present/$required GV';
  }

  @override
  String get hrOpsTeacherShortageLabel => 'Thiếu GV';

  @override
  String get hrOpsUncoveredShiftsLabel => 'Ca trống';

  @override
  String get hrOpsUnassigned => 'Chưa phân công';

  @override
  String hrOpsAbsentSuffix(Object name) {
    return '$name (vắng)';
  }

  @override
  String hrOpsReplacedByShort(Object name) {
    return 'Thay: $name';
  }

  @override
  String get hrOpsActiveShort => 'Đang làm';

  @override
  String get hrOpsOnLeave => 'Tạm nghỉ';

  @override
  String get hrOpsResignedShort => 'Đã nghỉ';

  @override
  String get hrOpsFullNameRequired => 'Họ và tên *';

  @override
  String get hrOpsPositionRequired => 'Chức danh *';

  @override
  String get hrOpsPendingPrincipalShort => 'Chờ HT duyệt';

  @override
  String get hrOpsPendingPrincipalFull => 'Chờ Hiệu trưởng duyệt';

  @override
  String hrOpsCheckInOutLine(Object checkIn, Object checkOut) {
    return 'Vào: $checkIn · Ra: $checkOut';
  }

  @override
  String get hrOpsNoPunch => 'Chưa chấm';

  @override
  String get hrOpsMissingPunch => 'Thiếu lượt';

  @override
  String get hrOpsLateLabel => 'Đi muộn';

  @override
  String get hrOpsEarlyLeaveLabel => 'Về sớm';

  @override
  String get hrOpsCompletePunch => 'Đủ lượt';

  @override
  String get hrOpsFinalizedShort => 'Đã chốt';

  @override
  String get hrOpsLeaveTab => 'Nghỉ phép';

  @override
  String get hrOpsAttendanceTab => 'Chấm công';

  @override
  String get hrOpsApprovalsFilter => 'Duyệt nghỉ & Công';

  @override
  String get hrOpsDeactivate => 'Vô hiệu hóa';

  @override
  String get hrOpsCreateAccount => 'Tạo tài khoản';

  @override
  String get hrOpsChangeRole => 'Đổi vai trò';

  @override
  String get hrOpsStudentShort => 'HS';

  @override
  String get hrOpsStaffShort => 'NV';

  @override
  String get hrOpsStudentLabel => 'Học sinh';

  @override
  String get hrOpsStaffLabel => 'Nhân sự';

  @override
  String get hrOpsPayrollTab => 'Bảng lương';

  @override
  String get hrOpsNoHistoryTitle => 'Chưa có lịch sử biến động';

  @override
  String hrOpsMinutesValue(Object minutes) {
    return '$minutes phút';
  }

  @override
  String get hrOpsLunchAllowance => 'Phụ cấp ăn trưa';

  @override
  String get hrOpsHomeEyebrow => 'NHÂN SỰ & LƯƠNG';

  @override
  String get hrOpsHomeTitle => 'Quản trị Nhân sự & Tài khoản';

  @override
  String get hrOpsHomeSubtitle => 'Hồ sơ hợp đồng, phân bổ bộ phận, tài khoản nội bộ và lịch sử biến động.';

  @override
  String get hrOpsSegEmployees => 'Hồ sơ nhân sự';

  @override
  String get hrOpsSegAccounts => 'Tài khoản nội bộ';

  @override
  String get hrOpsStaffingTopTitle => 'Phân công & Chuyển lớp';

  @override
  String get hrOpsStaffingEyebrow => 'NHÂN SỰ · PHÂN CÔNG';

  @override
  String get hrOpsStaffingTitle => 'Điều phối Phân công & Lớp học';

  @override
  String get hrOpsStaffingSubtitle =>
      'Gán GV chủ nhiệm, chia ca trực bếp/bảo vệ, dạy thay và chuyển lớp học sinh an toàn.';

  @override
  String get hrOpsSegClassrooms => 'Lớp & GV';

  @override
  String get hrOpsSegShifts => 'Ca & Thay';

  @override
  String get hrOpsSegTransfers => 'Chuyển lớp';

  @override
  String get hrOpsAttendanceTopTitle => 'Chấm công & Sinh trắc học';

  @override
  String get hrOpsAttendanceEyebrow => 'NHÂN SỰ · CHẤM CÔNG';

  @override
  String get hrOpsAttendanceTitle => 'Chấm công, Nghỉ phép & Sinh trắc';

  @override
  String get hrOpsAttendanceSubtitle => 'Theo dõi công toàn trường, cảnh báo thiếu hụt và quản trị ánh xạ thiết bị.';

  @override
  String get hrOpsSegBiometrics => 'Sinh trắc';

  @override
  String get hrOpsPayrollTopTitle => 'Lương & Nội bộ';

  @override
  String get hrOpsPayrollTitle => 'Bảng lương, Nội bộ & Kiểm toán';

  @override
  String get hrOpsPayrollSubtitle => 'Lập bảng lương nháp, phát hành bảng công, gửi thông báo và tra cứu nhật ký HR.';

  @override
  String get hrOpsSegInternal => 'Công & TB';

  @override
  String get hrOpsSegAudit => 'Kiểm toán';

  @override
  String get hrOpsHeroEyebrow => 'TỔNG QUAN NHÂN SỰ';

  @override
  String hrOpsHeroActiveHeadline(Object active, Object total) {
    return '$active/$total đang làm';
  }

  @override
  String hrOpsHeroSubtitle(Object departments, Object accounts) {
    return '$departments tổ/bộ phận · $accounts tài khoản nội bộ';
  }

  @override
  String get hrOpsMeterTitle => 'Cơ cấu trạng thái nhân sự';

  @override
  String hrOpsMeterSummary(Object active, Object total) {
    return '$active/$total hoạt động';
  }

  @override
  String get hrOpsRoleChartTitle => 'Phân bổ nhân sự theo khối';

  @override
  String hrOpsRoleChartTotal(Object total) {
    return '$total nhân sự';
  }

  @override
  String hrOpsRoleChartActive(Object active) {
    return '$active hoạt động';
  }

  @override
  String get hrOpsPrivacyGuardTitle => 'Bảo vệ dữ liệu & phân cấp HR';

  @override
  String get hrOpsPrivacyGuardMsg =>
      'SĐT và Email mặc định được che bằng PrivacyMask; CCCD, STK và lương chỉ hiển thị trong biểu mẫu hồ sơ. Hồ sơ Hiệu trưởng và Admin được khóa chỉnh sửa theo phân quyền.';

  @override
  String get hrOpsQuickActionsHeader => 'Tác vụ nhân sự nhanh';

  @override
  String get hrOpsTileStaffing => 'Phân công';

  @override
  String get hrOpsTileSchoolAttendance => 'Chấm công trường';

  @override
  String get hrOpsTilePayrollComms => 'Lương & Tin';

  @override
  String get hrOpsTileMyAttendance => 'Chấm công tôi';

  @override
  String get hrOpsTileWorkSchedule => 'Lịch làm việc';

  @override
  String get hrOpsShortcutsHeader => 'Lối tắt nhanh';

  @override
  String get hrOpsBoardTasksSubtitle => 'Theo dõi và cập nhật tiến độ đầu việc được giao cho phòng Nhân sự';

  @override
  String get hrOpsSystemNotifsTitle => 'Thông báo nhân sự & hệ thống';

  @override
  String get hrOpsSystemNotifsSubtitle => 'Xem thông báo chấm công, hồ sơ và nhắc việc nội bộ';

  @override
  String get hrOpsBarTeachersShort => 'GV';

  @override
  String get hrOpsBarTeachersFull => 'Khối Giáo viên';

  @override
  String get hrOpsBarKitchenShort => 'Bếp';

  @override
  String get hrOpsBarKitchenFull => 'Khối Bếp & Dinh dưỡng';

  @override
  String get hrOpsBarSupportShort => 'Hỗ trợ';

  @override
  String get hrOpsBarSupportFull => 'Bảo vệ & Hỗ trợ';

  @override
  String get hrOpsBarOfficeShort => 'VP/BGH';

  @override
  String get hrOpsBarOfficeFull => 'Văn phòng & Quản lý';

  @override
  String hrOpsPeopleCount(Object count) {
    return '$count người';
  }

  @override
  String get hrOpsTriageTitle => 'Cần xử lý hôm nay';

  @override
  String get hrOpsTriagePartialTitle => 'Một phần dữ liệu hôm nay chưa tải được';

  @override
  String hrOpsTriagePartialMsg(Object labels) {
    return 'Chưa tải: $labels. Nhân sự chưa có bản ghi chấm công không được tính là vắng mặt.';
  }

  @override
  String get hrOpsTriageClassStaffing => 'Phân công lớp';

  @override
  String hrOpsTriageShortageChip(Object count) {
    return 'Thiếu $count';
  }

  @override
  String get hrOpsTriageSufficientChip => 'Đủ người';

  @override
  String get hrOpsTriageAttendanceLeave => 'Chấm công & đơn nghỉ';

  @override
  String hrOpsTriagePendingPrincipalCount(Object count) {
    return '$count chờ HT';
  }

  @override
  String hrOpsTriagePayrollExceptionsTitle(Object month) {
    return 'Ngoại lệ bảng lương $month';
  }

  @override
  String hrOpsTriageExceptionCount(Object count) {
    return '$count ngoại lệ';
  }

  @override
  String get hrOpsTriageStable => 'Ổn định';

  @override
  String get hrOpsTriageSchedule7Days => 'Lịch làm việc 7 ngày';

  @override
  String hrOpsTriageHeaderShortages(Object count) {
    return '$count thiếu nhân sự';
  }

  @override
  String hrOpsTriageHeaderOnLeave(Object count) {
    return '$count tạm nghỉ';
  }

  @override
  String get hrOpsTriageHeaderQuick => 'Tác vụ nhanh';

  @override
  String get hrOpsTriageShortageSubDefault => 'Rà soát thiếu giáo viên đứng lớp và điều phối lịch trực tuần';

  @override
  String hrOpsTriageShortageSubAlert(Object teachers, Object shifts) {
    return 'Thiếu $teachers GV đứng lớp · $shifts ca trống · Bấm điều động thay thế';
  }

  @override
  String hrOpsTriageShortageSubOk(Object count) {
    return 'Đủ định biên $count lớp và ca trực hôm nay';
  }

  @override
  String get hrOpsTriagePendingSubDefault => 'Theo dõi chấm công ngày, đơn bù công và tổng hợp nghỉ phép';

  @override
  String hrOpsTriagePendingSubCounts(Object leaves, Object corrections) {
    return 'Chờ Hiệu trưởng duyệt: $leaves đơn nghỉ · $corrections bù công (chỉ xem)';
  }

  @override
  String get hrOpsTriagePayrollSubNotLoaded => 'Chưa tải được dữ liệu bảng lương tháng này';

  @override
  String hrOpsTriagePayrollSubExceptions(Object count) {
    return '$count phiếu cần rà soát (lương cơ bản thấp / khấu trừ / BHXH)';
  }

  @override
  String hrOpsTriagePayrollSubOk(Object count) {
    return 'Đã tổng hợp $count phiếu lương · Không có ngoại lệ';
  }

  @override
  String get hrOpsTriagePayrollSubEmpty => 'Chưa tạo bảng lương nháp kỳ này';

  @override
  String get hrOpsTriageScheduleSubDefault => 'Xem lịch phân công giáo viên và ca trực 7 ngày tới';

  @override
  String hrOpsTriageScheduleSubLoaded(Object classrooms, Object duties) {
    return 'Hôm nay: $classrooms lớp học · $duties ca trực hỗ trợ · Bấm xem 7 ngày';
  }

  @override
  String get hrOpsPresenceCheckedIn => 'Đã chấm công';

  @override
  String get hrOpsPresenceNoData => 'Chưa có dữ liệu công';

  @override
  String get hrOpsNotLoadedShort => 'Chưa tải';

  @override
  String get hrOpsEmpSearchHint => 'Tìm theo tên, mã NV, SĐT, bộ phận...';

  @override
  String get hrOpsEmpAllDepts => 'Mọi tổ/bộ phận';

  @override
  String get hrOpsEmpAddBtn => 'Thêm hồ sơ nhân sự';

  @override
  String get hrOpsEmpFilterEmptyTitle => 'Không tìm thấy hồ sơ nhân sự phù hợp';

  @override
  String get hrOpsEmpFilterEmptyMsg => 'Thử điều chỉnh từ khóa, trạng thái hoặc bộ phận đang lọc.';

  @override
  String get hrOpsEmpEmptyTitle => 'Chưa có hồ sơ nhân sự';

  @override
  String get hrOpsEmpEmptyMsg => 'Bấm Thêm hồ sơ nhân sự để tạo hồ sơ đầu tiên.';

  @override
  String get hrOpsEmpResignTitle => 'Xác nhận cho nghỉ việc';

  @override
  String hrOpsEmpResignMsg(Object fullName, Object employeeCode) {
    return 'Chuyển hồ sơ \"$fullName\" ($employeeCode) sang trạng thái Đã nghỉ việc? Tài khoản liên kết sẽ tự động vô hiệu hóa.';
  }

  @override
  String get hrOpsEmpResignBtn => 'Cho nghỉ việc';

  @override
  String get hrOpsEmpRestrictedMsg => 'Hồ sơ nằm ngoài phạm vi sửa đổi theo phân cấp quản trị HR.';

  @override
  String get hrOpsEmpEditBtn => 'Sửa hồ sơ';

  @override
  String get hrOpsEmpHistoryBtn => 'Lịch sử';

  @override
  String get hrOpsEmpFormNameError => 'Vui lòng nhập họ và tên nhân sự.';

  @override
  String get hrOpsEmpFormEditTitle => 'Cập nhật hồ sơ & hợp đồng';

  @override
  String get hrOpsEmpFormAddTitle => 'Thêm hồ sơ nhân sự mới';

  @override
  String get hrOpsEmpFormCodeLabel => 'Mã nhân viên (để trống để tự sinh)';

  @override
  String get hrOpsEmpFormPositionLabel => 'Chức danh công tác *';

  @override
  String get hrOpsEmpFormAutoDept => 'Tự động theo chức danh';

  @override
  String get hrOpsEmpFormContractTypeLabel => 'Loại hợp đồng';

  @override
  String get hrOpsEmpFormNotUpdated => 'Chưa cập nhật';

  @override
  String get hrOpsEmpFormWorkStatusLabel => 'Trạng thái làm việc';

  @override
  String get hrOpsEmpStatusActive => 'Đang làm việc';

  @override
  String get hrOpsEmpStatusResigned => 'Đã nghỉ việc';

  @override
  String get hrOpsEmpFormIdCardLabel => 'Số CCCD / CMND';

  @override
  String get hrOpsEmpFormBaseSalaryLabel => 'Lương cơ bản tháng (VNĐ)';

  @override
  String get hrOpsEmpFormPosAllowLabel => 'Phụ cấp chức vụ';

  @override
  String get hrOpsEmpFormBankLabel => 'Ngân hàng nhận lương';

  @override
  String get hrOpsEmpFormBankAccLabel => 'Số tài khoản ngân hàng';

  @override
  String get hrOpsEmpFormCreateBtn => 'Tạo hồ sơ';

  @override
  String get hrOpsProfileWorkInfo => 'Thông tin công tác';

  @override
  String get hrOpsProfileRoleGroup => 'Vai trò khối';

  @override
  String get hrOpsProfileNoDept => 'Chưa gán bộ phận';

  @override
  String get hrOpsProfileCampus => 'Cơ sở';

  @override
  String get hrOpsProfileWorkPhone => 'SĐT công việc';

  @override
  String get hrOpsProfileWorkEmail => 'Email công việc';

  @override
  String get hrOpsProfileClasses => 'Lớp phụ trách';

  @override
  String get hrOpsProfileShifts => 'Ca trực';

  @override
  String get hrOpsProfilePrivacyTitle => 'Chế độ bảo vệ quyền riêng tư';

  @override
  String get hrOpsProfilePrivacyMsg => 'CCCD, tài khoản ngân hàng và mức lương được ẩn trên hồ sơ điều hành này.';

  @override
  String get hrOpsProfileViewHistoryBtn => 'Xem lịch sử biến động hồ sơ';

  @override
  String hrOpsHistorySheetTitle(Object name) {
    return 'Lịch sử biến động — $name';
  }

  @override
  String get hrOpsHistoryEmptyMsg => 'Các thay đổi hợp đồng, chức danh và lương sẽ được ghi nhận tại đây.';

  @override
  String hrOpsHistoryChangedFields(Object fields) {
    return 'Trường thay đổi: $fields';
  }

  @override
  String get hrOpsAccLimitTitle => 'Giới hạn phân quyền Nhân sự (HR)';

  @override
  String get hrOpsAccLimitMsg =>
      'HR được quản lý tài khoản Giáo viên, Bếp, Kế toán, HR, Bảo vệ và Phó Hiệu trưởng. Không thể tạo/sửa tài khoản Admin, Hiệu trưởng hoặc chính mình.';

  @override
  String get hrOpsAccSyncBtn => 'Đồng bộ TK ↔ HS';

  @override
  String get hrOpsAccSearchHint => 'Tìm tài khoản theo tên, username, mã NV...';

  @override
  String get hrOpsAccEmptyTitle => 'Chưa có tài khoản nội bộ phù hợp';

  @override
  String get hrOpsAccEmptyMsg => 'Bấm Tạo tài khoản hoặc Đồng bộ TK ↔ HS để liên kết hồ sơ.';

  @override
  String get hrOpsAccDeactivateTitle => 'Vô hiệu hóa tài khoản';

  @override
  String hrOpsAccDeactivateMsg(Object username, Object fullName) {
    return 'Thu hồi quyền truy cập của \"@$username\" ($fullName)? Phiên đăng nhập hiện tại sẽ bị khóa.';
  }

  @override
  String hrOpsAccContactLine(Object phone, Object email) {
    return 'SĐT: $phone · Email: $email';
  }

  @override
  String get hrOpsAccFormValidation => 'Username ≥ 3 ký tự, mật khẩu ≥ 8 ký tự và họ tên bắt buộc.';

  @override
  String get hrOpsAccFormCreateTitle => 'Tạo tài khoản nội bộ';

  @override
  String get hrOpsAccFormUsername => 'Tên đăng nhập *';

  @override
  String get hrOpsAccFormPassword => 'Mật khẩu (tối thiểu 8 ký tự) *';

  @override
  String get hrOpsAccFormRoleGroup => 'Nhóm vai trò *';

  @override
  String hrOpsAccFormEditTitle(Object username) {
    return 'Cập nhật @$username';
  }

  @override
  String get hrOpsAccFormStatusLabel => 'Trạng thái tài khoản';

  @override
  String get hrOpsAccStatusActive => 'Hoạt động';

  @override
  String get hrOpsAccStatusSuspended => 'Tạm ngưng';

  @override
  String get hrOpsAccFormResetPass => 'Đặt lại mật khẩu mới (tùy chọn, ≥ 8 ký tự)';

  @override
  String hrOpsAccFormChangeRoleTitle(Object username) {
    return 'Đổi vai trò — @$username';
  }

  @override
  String get hrOpsAccFormNewRole => 'Vai trò mới *';

  @override
  String get hrOpsAccFormReleaseClasses => 'Gỡ phân công lớp đang đứng nếu có';

  @override
  String get hrOpsAccFormConfirmRole => 'Xác nhận đổi vai trò';

  @override
  String get hrOpsStaffingTotalClasses => 'Tổng số lớp';

  @override
  String get hrOpsStaffingShortageBtn => 'Thiếu nhân sự';

  @override
  String get hrOpsStaffingSchedule7dBtn => 'Lịch 7 ngày';

  @override
  String get hrOpsStaffingSearchHint => 'Tìm lớp học, giáo viên hoặc ca trực hỗ trợ...';

  @override
  String get hrOpsStaffingFilterEmptyTitle => 'Không tìm thấy lớp học hoặc nhân sự phù hợp';

  @override
  String get hrOpsStaffingFilterEmptyMsg => 'Thử nhập tên lớp, giáo viên khác hoặc xóa từ khóa tìm kiếm.';

  @override
  String get hrOpsStaffingClassesHeader => 'Phân công giáo viên theo lớp';

  @override
  String get hrOpsStaffingClassesEmpty => 'Chưa có lớp học đang hoạt động';

  @override
  String hrOpsStaffingDutiesHeader(Object count) {
    return 'Ca trực hỗ trợ hôm nay ($count)';
  }

  @override
  String get hrOpsQuotaOff => 'Ngày nghỉ lớp';

  @override
  String get hrOpsQuotaSurplus => 'Dư định biên';

  @override
  String get hrOpsQuotaSufficient => 'Đủ định biên';

  @override
  String get hrOpsAssignedTeachersLabel => 'GV phân công';

  @override
  String get hrOpsAssignHomeroomBtn => 'Gán GV chủ nhiệm';

  @override
  String get hrOpsAssignClassStaffBtn => 'Phân công GV lớp';

  @override
  String hrOpsDutyReplacedBy(Object name) {
    return ' · Người thay: $name';
  }

  @override
  String hrOpsHomeroomSheetTitle(Object className) {
    return 'GV chủ nhiệm — $className';
  }

  @override
  String get hrOpsHomeroomSelectLabel => 'Chọn giáo viên chủ nhiệm';

  @override
  String get hrOpsHomeroomUnassignOption => 'Bỏ phân công GV chủ nhiệm';

  @override
  String get hrOpsHomeroomSaveBtn => 'Lưu GV chủ nhiệm';

  @override
  String hrOpsClassStaffSheetTitle(Object className) {
    return 'Phân công GV lớp — $className';
  }

  @override
  String get hrOpsHomeroomLabel => 'Giáo viên chủ nhiệm';

  @override
  String get hrOpsNotAssigned => 'Chưa gán';

  @override
  String get hrOpsQuotaPerClassLabel => 'Định biên số giáo viên / lớp';

  @override
  String hrOpsTeachersCountOption(Object count) {
    return '$count giáo viên';
  }

  @override
  String get hrOpsSupportTeachersLabel => 'Giáo viên hỗ trợ / phụ trách cùng';

  @override
  String get hrOpsSaveClassStaffBtn => 'Lưu phân công lớp';

  @override
  String get hrOpsStatShifts => 'Ca trực';

  @override
  String get hrOpsStatReplacements => 'Thay thế';

  @override
  String get hrOpsCreateShiftBtn => 'Tạo ca trực';

  @override
  String get hrOpsAssignSubBtn => 'Phân dạy thay';

  @override
  String get hrOpsActiveShiftsHeader => 'Ca trực đang hiệu lực (Bếp / Bảo vệ)';

  @override
  String get hrOpsShiftsEmptyTitle => 'Chưa có ca trực trong ngày';

  @override
  String get hrOpsShiftsEmptyMsg => 'Bấm Tạo ca trực để phân ca cho nhân viên bếp hoặc bảo vệ.';

  @override
  String get hrOpsEffectivePeriodLabel => 'Hiệu lực';

  @override
  String get hrOpsEndShiftBtn => 'Kết thúc ca trực';

  @override
  String get hrOpsReplacementsHeader => 'Phân công dạy thay / thay ca';

  @override
  String get hrOpsReplacementsEmptyTitle => 'Chưa có phân công thay thế trong ngày';

  @override
  String hrOpsClassTitlePrefix(Object name) {
    return 'Lớp $name';
  }

  @override
  String hrOpsShiftTitlePrefix(Object name) {
    return 'Ca $name';
  }

  @override
  String hrOpsSubCoversAbsent(Object replacement, Object absent) {
    return '$replacement thay $absent';
  }

  @override
  String get hrOpsSubKindClassroom => 'Dạy thay';

  @override
  String get hrOpsSubKindShift => 'Thay ca';

  @override
  String get hrOpsDateLabel => 'Ngày';

  @override
  String get hrOpsAbsentStaffLabel => 'Người vắng';

  @override
  String get hrOpsReplacementStaffLabel => 'Người thay';

  @override
  String get hrOpsCancelAssignmentBtn => 'Hủy phân công';

  @override
  String get hrOpsEndShiftDialogTitle => 'Kết thúc ca trực?';

  @override
  String hrOpsEndShiftDialogMsg(Object name, Object start, Object end, Object employee) {
    return 'Hủy ca \"$name\" ($start–$end) của $employee?';
  }

  @override
  String get hrOpsEndShiftConfirmBtn => 'Kết thúc ca';

  @override
  String get hrOpsCancelSubDialogTitle => 'Hủy phân công thay thế?';

  @override
  String hrOpsCancelSubDialogMsg(Object replacement, Object absent, Object date) {
    return 'Hủy phân công $replacement thay cho $absent ngày $date?';
  }

  @override
  String get hrOpsCreateShiftTitle => 'Tạo ca trực (Bếp / Bảo vệ)';

  @override
  String get hrOpsShiftStaffLabel => 'Nhân viên bếp / bảo vệ *';

  @override
  String get hrOpsShiftNameLabel => 'Tên ca trực *';

  @override
  String get hrOpsShiftStartLabel => 'Giờ vào (HH:mm)';

  @override
  String get hrOpsShiftEndLabel => 'Giờ ra (HH:mm)';

  @override
  String get hrOpsShiftFromLabel => 'Từ ngày (YYYY-MM-DD)';

  @override
  String get hrOpsShiftUntilLabel => 'Đến ngày (YYYY-MM-DD)';

  @override
  String get hrOpsSaveShiftBtn => 'Lưu ca trực';

  @override
  String get hrOpsShiftValidationErr => 'Vui lòng chọn nhân viên và nhập tên ca.';

  @override
  String hrOpsCreateSubTitle(Object date) {
    return 'Phân công dạy thay / thay ca ($date)';
  }

  @override
  String get hrOpsSubTypeLabel => 'Loại thay thế';

  @override
  String get hrOpsSubTypeClassroom => 'Dạy thay lớp (Giáo viên)';

  @override
  String get hrOpsSubTypeShift => 'Thay ca trực (Bếp / Bảo vệ)';

  @override
  String get hrOpsSubClassLabel => 'Lớp cần dạy thay *';

  @override
  String get hrOpsSubShiftLabel => 'Ca trực cần thay *';

  @override
  String get hrOpsSubAbsentLabel => 'Nhân viên vắng (đã duyệt nghỉ) *';

  @override
  String get hrOpsSubReplacementLabel => 'Người thay thế *';

  @override
  String get hrOpsSaveSubBtn => 'Lưu phân công thay thế';

  @override
  String get hrOpsSubValidationErr => 'Chọn 2 nhân sự khác nhau cho người vắng và người thay.';

  @override
  String hrOpsShortageTitle(Object date) {
    return 'Thiếu nhân sự · $date';
  }

  @override
  String get hrOpsShortageSubtitle => 'Rà soát lớp thiếu giáo viên, ca trực chưa phủ và điều động người thay kịp thời.';

  @override
  String get hrOpsShortageNeedsCover => 'Cần điều động';

  @override
  String get hrOpsShortageSufficient => 'Đủ nhân sự';

  @override
  String get hrOpsShortageEmptyTitle => 'Đủ giáo viên đứng lớp và ca trực';

  @override
  String get hrOpsShortageEmptyMsg => 'Hiện không ghi nhận lớp thiếu định biên hoặc ca trực bếp/bảo vệ bị trống.';

  @override
  String get hrOpsShortageClassesHeader => 'Lớp thiếu giáo viên';

  @override
  String get hrOpsShortageDutiesHeader => 'Ca trực hỗ trợ chưa phủ (Bếp / Bảo vệ)';

  @override
  String get hrOpsShortageLeaveImpactTitle => 'Ảnh hưởng từ nghỉ phép hôm nay';

  @override
  String hrOpsShortageLeaveClassesLine(Object classes) {
    return 'Lớp thiếu GV: $classes';
  }

  @override
  String hrOpsShortageLeaveShiftsLine(Object shifts) {
    return 'Ca trực trống: $shifts';
  }

  @override
  String get hrOpsAbsentTeachersLabel => 'GV vắng';

  @override
  String hrOpsTimetableTitle(Object days) {
    return 'Lịch làm việc $days ngày';
  }

  @override
  String hrOpsTimetableShortagesChip(Object count) {
    return '$count cảnh báo thiếu';
  }

  @override
  String get hrOpsTimetableFullChip => 'Đủ lịch';

  @override
  String get hrOpsTimetableReadOnlyTitle => 'Lịch nhiều ngày chỉ xem trên di động';

  @override
  String get hrOpsTimetableReadOnlyMsg =>
      'Lập và chỉnh sửa lịch phân công hàng loạt được thực hiện trên giao diện Web.';

  @override
  String get hrOpsTimetablePrev7d => '7 ngày trước';

  @override
  String get hrOpsTimetableNext7d => '7 ngày sau';

  @override
  String get hrOpsTimetableEmptyTitle => 'Chưa có dữ liệu lịch làm việc';

  @override
  String get hrOpsTimetableEmptyMsg => 'Không có phân công lớp học hoặc ca trực trong khoảng ngày đã chọn.';

  @override
  String get hrOpsTimetableDayEmpty => 'Không có lịch phân công trong ngày này';

  @override
  String hrOpsTimetableClassesHeader(Object count) {
    return 'Lớp học ($count)';
  }

  @override
  String hrOpsTimetableDutiesHeader(Object count) {
    return 'Ca trực hỗ trợ ($count)';
  }

  @override
  String get hrOpsTimetableShiftCovered => 'Đủ ca';

  @override
  String get hrOpsTimetableClassOff => 'Nghỉ lớp';

  @override
  String get hrOpsTimetableClassOk => 'Đủ GV';

  @override
  String get hrOpsTeachersLabel => 'Giáo viên';

  @override
  String get hrOpsTransferSearchHint => 'Tìm học sinh theo họ tên hoặc mã HS...';

  @override
  String get hrOpsTransferEmptyTitle => 'Không tìm thấy học sinh phù hợp';

  @override
  String get hrOpsTransferEmptyMsg => 'Nhập họ tên hoặc mã học sinh để thực hiện chuyển lớp.';

  @override
  String get hrOpsTransferNoOtherClass => 'Chưa có lớp học khác để chuyển đến.';

  @override
  String hrOpsTransferCurrentClassLine(Object code, Object className) {
    return '$code · Lớp hiện tại: $className';
  }

  @override
  String get hrOpsTransferNoClass => 'Chưa xếp lớp';

  @override
  String get hrOpsTransferEnrolled => 'Đang học';

  @override
  String get hrOpsTransferHistoryBtn => 'Lịch sử chuyển lớp';

  @override
  String get hrOpsTransferReasonErr => 'Vui lòng nhập lý do chuyển lớp.';

  @override
  String get hrOpsTransferFailedFallback => 'Không thể chuyển lớp học sinh.';

  @override
  String hrOpsTransferSheetTitle(Object name) {
    return 'Chuyển lớp — $name';
  }

  @override
  String hrOpsTransferCurrentClass(Object className) {
    return 'Lớp hiện tại: $className';
  }

  @override
  String get hrOpsTransferTargetLabel => 'Lớp chuyển đến *';

  @override
  String hrOpsTransferClassOption(Object name, Object current, Object max, Object schoolYear) {
    return '$name ($current/$max HS · $schoolYear)';
  }

  @override
  String get hrOpsTransferReasonLabel => 'Lý do chuyển lớp *';

  @override
  String get hrOpsTransferSubmitting => 'Đang chuyển lớp...';

  @override
  String get hrOpsTransferConfirmBtn => 'Xác nhận chuyển lớp';

  @override
  String hrOpsTransferHistoryTitle(Object name) {
    return 'Lịch sử chuyển lớp — $name';
  }

  @override
  String get hrOpsTransferHistoryEmpty => 'Học sinh chưa từng chuyển lớp';

  @override
  String hrOpsTransferEffectiveBy(Object date, Object actor) {
    return 'Ngày hiệu lực: $date · Bởi $actor';
  }

  @override
  String get hrOpsAttStatRecords => 'Bản ghi';

  @override
  String get hrOpsAttStatCheckedIn => 'Chấm vào';

  @override
  String get hrOpsAttSearchHint => 'Tìm theo tên, mã NV, ca trực hoặc lý do...';

  @override
  String get hrOpsAttFilterEmptyTitle => 'Không tìm thấy nhân sự phù hợp';

  @override
  String get hrOpsAttFilterEmptyMsg => 'Thử nhập tên, mã nhân viên khác hoặc xóa bộ lọc đang chọn.';

  @override
  String get hrOpsAttSectionDaily => 'Bảng chấm công ngày';

  @override
  String get hrOpsAttStatusEmptyTitle => 'Không có bản công khớp trạng thái lọc';

  @override
  String get hrOpsAttStatusEmptyMsg => 'Thử chọn trạng thái khác hoặc xóa bộ lọc đang áp dụng.';

  @override
  String get hrOpsAttDayEmptyTitle => 'Chưa có dữ liệu chấm công ngày này';

  @override
  String get hrOpsAttDayEmptyMsg => 'Chọn ngày khác hoặc kiểm tra đồng bộ máy chấm công.';

  @override
  String hrOpsAttSectionCorrections(Object count) {
    return 'Đơn bổ sung công chờ duyệt ($count)';
  }

  @override
  String get hrOpsAttMonitorTitle => 'Chế độ theo dõi chấm công HR';

  @override
  String get hrOpsAttMonitorMsg => 'Hiệu trưởng / Quản trị trường trực tiếp phê duyệt đơn bổ sung công của nhân sự.';

  @override
  String get hrOpsAttApprovalHistoryBtn => 'Lịch sử duyệt chấm công & nghỉ phép';

  @override
  String get hrOpsAttNoCorrections => 'Không có đơn bổ sung chấm công nào đang chờ duyệt.';

  @override
  String hrOpsAttCorrectionSubtitle(Object date, Object type, Object time) {
    return 'Ngày $date · $type ($time)';
  }

  @override
  String get hrOpsAttSectionLive => 'Luồng quét trực tiếp gần đây';

  @override
  String get hrOpsAttNoLiveEvents => 'Chưa ghi nhận lượt quét trực tiếp mới từ máy chấm công.';

  @override
  String hrOpsAttLateShort(Object minutes) {
    return ' · Đi muộn ${minutes}p';
  }

  @override
  String hrOpsAttEarlyShort(Object minutes) {
    return ' · Về sớm ${minutes}p';
  }

  @override
  String hrOpsAttScheduledStart(Object time) {
    return 'Giờ vào chuẩn $time';
  }

  @override
  String get hrOpsAttNoShift => 'Chưa gán ca trực';

  @override
  String get hrOpsAttFinalizedChip => 'Đã chốt công';

  @override
  String get hrOpsAttUnfinalizedChip => 'Chưa chốt công';

  @override
  String hrOpsAttSourceChip(Object source) {
    return 'Nguồn: $source';
  }

  @override
  String get hrOpsAttDetailSection => 'Chi tiết ca & lượt chấm';

  @override
  String get hrOpsAttWorkShiftLabel => 'Ca làm việc';

  @override
  String get hrOpsAttScheduledStartLabel => 'Giờ vào chuẩn';

  @override
  String get hrOpsAttCheckInLabel => 'Giờ vào';

  @override
  String get hrOpsAttCheckOutLabel => 'Giờ ra';

  @override
  String get hrOpsAttTotalDurationLabel => 'Tổng thời gian';

  @override
  String get hrOpsAttOvertimeLabel => 'Tăng ca';

  @override
  String get hrOpsAttReadOnlyTitle => 'Bản công chỉ xem đối với HR';

  @override
  String get hrOpsAttReadOnlyMsg =>
      'HR không chỉnh sửa trực tiếp giờ chấm công. Nhân sự cần gửi đơn bổ sung công để Hiệu trưởng duyệt.';

  @override
  String get hrOpsLeavePrincipalTitle => 'Hiệu trưởng phê duyệt đơn nghỉ phép';

  @override
  String get hrOpsLeavePrincipalMsg =>
      'HR theo dõi tổng hợp ngày nghỉ và ảnh hưởng thiếu giáo viên/ca trực để sắp xếp người thay thế kịp thời.';

  @override
  String get hrOpsLeaveApprovalHistoryBtn => 'Lịch sử duyệt nghỉ & công';

  @override
  String get hrOpsLeaveStatRequests => 'Đơn nghỉ';

  @override
  String hrOpsLeaveShortageClassesTitle(Object date) {
    return 'Lớp thiếu giáo viên ngày $date';
  }

  @override
  String get hrOpsLeaveUncoveredShiftsTitle => 'Ca trực chưa có người thay';

  @override
  String get hrOpsLeaveSearchHint => 'Tìm theo tên nhân sự, mã NV hoặc lý do nghỉ...';

  @override
  String get hrOpsLeaveFilterEmptyTitle => 'Không tìm thấy đơn nghỉ phù hợp';

  @override
  String get hrOpsLeaveFilterEmptyMsg => 'Thử nhập tên, mã nhân viên khác hoặc xóa bộ lọc tìm kiếm.';

  @override
  String get hrOpsLeaveListHeader => 'Danh sách đơn nghỉ phép';

  @override
  String get hrOpsLeaveEmptyTitle => 'Chưa có đơn nghỉ phép trong năm';

  @override
  String get hrOpsLeaveEmptyMsg => 'Các đơn nghỉ phép nhân sự sẽ hiển thị tại đây ở chế độ theo dõi.';

  @override
  String hrOpsLeaveYearlyHeader(Object year) {
    return 'Tổng ngày nghỉ năm $year';
  }

  @override
  String hrOpsLeaveDaysSummaryChip(Object approved, Object pending) {
    return 'Duyệt $approved ngày · Chờ $pending ngày';
  }

  @override
  String hrOpsLeaveCardSubtitle(Object code, Object type, Object days) {
    return '$code · $type · $days ngày';
  }

  @override
  String hrOpsLeaveApproverLine(Object name) {
    return 'Người xử lý: $name';
  }

  @override
  String hrOpsLeaveRejectionLine(Object reason) {
    return 'Lý do từ chối: $reason';
  }

  @override
  String get hrOpsLeaveDetailPrincipalTitle => 'Quyền duyệt thuộc Hiệu trưởng';

  @override
  String get hrOpsLeaveDetailPrincipalMsg =>
      'HR xem chi tiết đơn nghỉ để theo dõi ảnh hưởng đứng lớp và chủ động điều động người thay.';

  @override
  String get hrOpsLeaveDateRangeLabel => 'Khoảng ngày';

  @override
  String hrOpsLeaveDateRangeValue(Object start, Object end, Object days) {
    return '$start → $end ($days ngày)';
  }

  @override
  String get hrOpsLeaveReasonLabel => 'Lý do nghỉ';

  @override
  String get hrOpsLeaveApproverLabel => 'Người xử lý';

  @override
  String get hrOpsLeaveYearlyTotalLabel => 'Tổng nghỉ năm';

  @override
  String hrOpsLeaveYearlyTotalValue(Object approved, Object pending) {
    return 'Đã duyệt $approved ngày · Đang chờ $pending ngày';
  }

  @override
  String hrOpsLeaveWorkDatesLabel(Object count) {
    return 'Các ngày công nghỉ ($count)';
  }

  @override
  String get hrOpsLeaveRejectionTitle => 'Lý do từ chối';

  @override
  String get hrOpsLeaveImpactTitle => 'Ảnh hưởng phân công hiện tại';

  @override
  String hrOpsLeaveImpactShifts(Object shifts) {
    return 'Ca trực trống liên quan: $shifts';
  }

  @override
  String hrOpsLeaveImpactClasses(Object classes) {
    return 'Lớp đang thiếu GV: $classes';
  }

  @override
  String get hrOpsCorrNoMatch => 'Chưa có bản ghi chấm công khớp trong ngày đang xem';

  @override
  String hrOpsCorrWorkDate(Object date) {
    return 'Ngày công $date';
  }

  @override
  String hrOpsCorrVersionChip(Object version) {
    return 'Phiên bản v$version';
  }

  @override
  String get hrOpsCorrCurrentPunchLabel => 'Công hiện tại';

  @override
  String get hrOpsCorrRequestedTimeLabel => 'Giờ đề nghị';

  @override
  String get hrOpsCorrRequestedAtLabel => 'Mốc đề nghị';

  @override
  String get hrOpsCorrSubmittedAtLabel => 'Gửi lúc';

  @override
  String get hrOpsCorrFullReasonLabel => 'Lý do đầy đủ';

  @override
  String get hrOpsCorrReadOnlyMsg =>
      'HR theo dõi đơn bổ sung chấm công ở chế độ chỉ xem; quyền phê duyệt hoặc từ chối thuộc Hiệu trưởng.';

  @override
  String get hrOpsBioKpiDevices => 'Thiết bị chấm công';

  @override
  String get hrOpsBioKpiFaces => 'Hồ sơ có khuôn mặt';

  @override
  String get hrOpsBioKpiSlots => 'Slot đã nạp máy';

  @override
  String get hrOpsBioKpiUnmatched => 'Chưa khớp hồ sơ';

  @override
  String get hrOpsBioDevicesHeader => 'Danh sách thiết bị';

  @override
  String get hrOpsBioDevicesEmptyTitle => 'Chưa có thiết bị chấm công';

  @override
  String get hrOpsBioDevicesEmptyMsg => 'Quản trị trường sẽ khai báo máy Hikvision/chấm công để HR ánh xạ nhân sự.';

  @override
  String get hrOpsBioUnmappedHeader => 'Sự kiện quét chưa ánh xạ';

  @override
  String get hrOpsBioUnmappedEmpty => 'Tất cả sự kiện quét từ thiết bị đã được ánh xạ đầy đủ.';

  @override
  String hrOpsBioDeviceIdPrefix(Object id) {
    return 'ID máy: $id';
  }

  @override
  String hrOpsBioEventSubtitle(Object code, Object method, Object time) {
    return 'Thiết bị $code · $method · $time';
  }

  @override
  String get hrOpsBioUnmappedChip => 'Chưa ánh xạ';

  @override
  String hrOpsBioMemoryLine(Object stored, Object capacity, Object faces, Object unmapped) {
    return 'Bộ nhớ: $stored/$capacity người · $faces khuôn mặt · Chưa ánh xạ: $unmapped';
  }

  @override
  String hrOpsBioLastSeen(Object time) {
    return 'Kết nối gần nhất: $time';
  }

  @override
  String get hrOpsBioManageMappingsBtn => 'Quản lý ánh xạ khuôn mặt / ID máy';

  @override
  String get hrOpsMapValidationErr => 'Vui lòng nhập ID trên máy và chọn hồ sơ nhân sự/học sinh.';

  @override
  String hrOpsMapSheetTitle(Object device) {
    return 'Ánh xạ ID máy — $device';
  }

  @override
  String get hrOpsMapSubjectTypeLabel => 'Đối tượng ánh xạ';

  @override
  String get hrOpsMapSubjectEmployee => 'Nhân sự (EMPLOYEE)';

  @override
  String get hrOpsMapSubjectStudent => 'Học sinh (STUDENT)';

  @override
  String get hrOpsMapExternalIdLabel => 'Mã ID trên máy chấm công (externalPersonId) *';

  @override
  String get hrOpsMapSelectProfileLabel => 'Chọn hồ sơ trên hệ thống *';

  @override
  String get hrOpsMapObjectIdLabel => 'Mã đối tượng hệ thống (User/Student ObjectId) *';

  @override
  String get hrOpsMapNoteLabel => 'Ghi chú (tùy chọn)';

  @override
  String get hrOpsMapSaveBtn => 'Lưu ánh xạ';

  @override
  String get hrOpsMapListHeader => 'Danh sách ánh xạ hiện có';

  @override
  String get hrOpsMapEmpty => 'Chưa có ánh xạ nào trên thiết bị này';

  @override
  String get hrOpsMapDeleteBtn => 'Xóa ánh xạ';

  @override
  String get hrOpsMapDeleteTitle => 'Xóa bản ghi ánh xạ';

  @override
  String hrOpsMapDeleteMsg(Object externalId, Object displayName) {
    return 'Gỡ ánh xạ ID máy \"$externalId\" khỏi $displayName?';
  }

  @override
  String get hrOpsPayRoleSepTitle => 'Phân tách vai trò bảng lương';

  @override
  String get hrOpsPayRoleSepMsg =>
      'HR lập bảng lương nháp và theo dõi trạng thái. Kế toán đối soát/chi trả và Hiệu trưởng phê duyệt.';

  @override
  String get hrOpsPayGenerateBtn => 'Tạo bảng lương nháp';

  @override
  String get hrOpsPayShowSalary => 'Hiện lương';

  @override
  String get hrOpsPayHideSalary => 'Ẩn lương';

  @override
  String get hrOpsPayStatSlips => 'Phiếu lương';

  @override
  String get hrOpsPayStatTotalNet => 'Tổng thực lĩnh';

  @override
  String get hrOpsPayExceptionSemantic => 'Xem chi tiết ngoại lệ bảng lương';

  @override
  String get hrOpsPayExceptionBannerTitle => 'Cần rà soát ngoại lệ bảng lương';

  @override
  String hrOpsPayEmptyTitle(Object month) {
    return 'Chưa có bảng lương $month';
  }

  @override
  String get hrOpsPayEmptyMsg => 'Bấm Tạo bảng lương nháp để tổng hợp công và nghỉ phép của kỳ lương này.';

  @override
  String hrOpsPayExLowBase(Object count) {
    return '$count hồ sơ lương cơ bản thấp bất thường';
  }

  @override
  String hrOpsPayExShortfall(Object count) {
    return '$count phiếu khấu trừ vượt lương gộp';
  }

  @override
  String hrOpsPayExUnconfirmedIns(Object count) {
    return '$count phiếu chưa xác nhận BHXH';
  }

  @override
  String get hrOpsPayExDefaultMsg => 'Bấm để xem chi tiết phiếu lương cần rà soát.';

  @override
  String hrOpsPayExJoinedMsg(Object summary) {
    return '$summary. Bấm để xem chi tiết.';
  }

  @override
  String hrOpsPayGenSheetTitle(Object month) {
    return 'Tạo bảng lương nháp · $month';
  }

  @override
  String get hrOpsPayGenPreserveTitle => 'Bảo toàn phiếu đã duyệt';

  @override
  String hrOpsPayGenPreserveMsg(Object month) {
    return 'Hệ thống tính lại toàn bộ phiếu lương ở trạng thái Nháp cho $month. Các phiếu đã đối soát, phê duyệt hoặc chi trả sẽ được giữ nguyên.';
  }

  @override
  String get hrOpsPayGenSlideLabel => 'Trượt để tạo bảng lương nháp';

  @override
  String get hrOpsPayGenSlideDone => 'Đang tổng hợp bảng lương...';

  @override
  String get hrOpsPayChipLowBase => 'Lương CB thấp';

  @override
  String get hrOpsPayChipShortfall => 'Vượt khấu trừ';

  @override
  String get hrOpsPayChipNoIns => 'Chưa xác nhận BHXH';

  @override
  String hrOpsPayWorkdaysLine(Object actual, Object standard, Object paid, Object unpaid) {
    return 'Công thực tế: $actual/$standard ngày · Nghỉ hưởng lương: $paid · Không lương: $unpaid';
  }

  @override
  String hrOpsPayGrossLine(Object amount) {
    return 'Tổng thu nhập: $amount';
  }

  @override
  String hrOpsPayNetLine(Object amount) {
    return 'Thực lĩnh: $amount';
  }

  @override
  String hrOpsPayDetailSubtitle(Object code, Object position, Object month, Object year) {
    return '$code · $position · Tháng $month/$year';
  }

  @override
  String get hrOpsPayShowAmounts => 'Hiện số tiền';

  @override
  String get hrOpsPayHideAmounts => 'Ẩn số tiền';

  @override
  String hrOpsPayAnomaliesTitle(Object count) {
    return 'Ngoại lệ cần lưu ý ($count)';
  }

  @override
  String get hrOpsPayDetailServerTitle => 'Chi tiết bảng lương (dữ liệu từ máy chủ)';

  @override
  String get hrOpsPayBaseSalary => 'Lương cơ bản';

  @override
  String get hrOpsPayActualDaysLabel => 'Công thực tế';

  @override
  String hrOpsPayActualDaysValue(Object actual, Object standard) {
    return '$actual/$standard ngày';
  }

  @override
  String hrOpsPayLeaveBreakdown(Object paid, Object unpaid) {
    return 'Hưởng lương $paid · Không lương $unpaid';
  }

  @override
  String get hrOpsPayPosAllowance => 'Phụ cấp CV';

  @override
  String get hrOpsPayOtherAllowance => 'Phụ cấp khác';

  @override
  String get hrOpsPayOvertime => 'Làm thêm giờ';

  @override
  String get hrOpsPayInsDeduction => 'Khấu trừ BHXH';

  @override
  String get hrOpsPayAdvance => 'Tạm ứng';

  @override
  String get hrOpsPayOtherDeduction => 'Khấu trừ khác';

  @override
  String get hrOpsPayShortfallLabel => 'Thiếu hụt KT';

  @override
  String get hrOpsPayGrossLabel => 'Tổng thu nhập';

  @override
  String get hrOpsPayNetLabel => 'Thực lĩnh';

  @override
  String get hrOpsPayInsTimelineTitle => 'Bảo hiểm & mốc xử lý';

  @override
  String get hrOpsPayInsConfirmLabel => 'Xác nhận BHXH';

  @override
  String get hrOpsPayInsConfirmed => 'Đã xác nhận';

  @override
  String get hrOpsPayInsUnconfirmed => 'Chưa xác nhận';

  @override
  String get hrOpsPayInsBasisLabel => 'Căn cứ BHXH';

  @override
  String get hrOpsPayReviewedAt => 'Kế toán đối soát';

  @override
  String get hrOpsPayConfirmedAt => 'Hiệu trưởng duyệt';

  @override
  String get hrOpsPayPaidAt => 'Ngày chi trả';

  @override
  String get hrOpsPayReadOnlyTitle => 'Chỉ xem đối với Nhân sự (HR)';

  @override
  String get hrOpsPayReadOnlyMsg =>
      'Điều chỉnh phụ cấp/khấu trừ, đối soát, xác nhận và chi trả lương thuộc quyền Kế toán / Hiệu trưởng trên Web.';

  @override
  String hrOpsPayAnomalyLowBase(Object amount) {
    return 'Lương cơ bản thấp bất thường ($amount, dưới 1.000.000 ₫/tháng).';
  }

  @override
  String hrOpsPayAnomalyShortfall(Object amount) {
    return 'Tổng khấu trừ vượt lương gộp ($amount).';
  }

  @override
  String get hrOpsPayAnomalyNoIns => 'Chưa xác nhận căn cứ bảo hiểm (BHXH) hoặc thiếu ghi chú căn cứ.';

  @override
  String get hrOpsCommRulesTitle => 'Quy tắc truyền thông nội bộ HR';

  @override
  String get hrOpsCommRulesMsg =>
      'HR gửi thông báo mức Bình thường (Thông báo chung, Lịch họp, Ca làm). Thông báo Chỉ đạo và mức Khẩn cấp dành riêng cho Ban Giám hiệu.';

  @override
  String get hrOpsCommPublishTimesheetBtn => 'Phát hành bảng công';

  @override
  String get hrOpsCommSendNoticeBtn => 'Gửi thông báo';

  @override
  String get hrOpsCommPublishedHeader => 'Bảng công tháng đã phát hành';

  @override
  String get hrOpsCommPublishedEmptyTitle => 'Chưa có bảng công nào được phát hành';

  @override
  String get hrOpsCommPublishedEmptyMsg =>
      'Phát hành bảng công các tháng đã kết thúc để nhân sự đối chiếu và xác nhận.';

  @override
  String get hrOpsCommNoticesHeader => 'Thông báo nội bộ đã gửi';

  @override
  String get hrOpsCommNoticesEmptyTitle => 'Chưa có thông báo nội bộ nào';

  @override
  String get hrOpsCommNoticesEmptyMsg => 'Bấm Gửi thông báo để thông tin tới nhân sự các bộ phận.';

  @override
  String hrOpsCommNoticeMeta(Object category, Object count, Object time) {
    return '$category · $count người nhận · $time';
  }

  @override
  String hrOpsCommEventAtPrefix(Object time) {
    return 'Thời điểm: $time';
  }

  @override
  String hrOpsCommLocationPrefix(Object location) {
    return ' · Địa điểm: $location';
  }

  @override
  String hrOpsCommTimesheetMeta(Object period, Object days, Object revision) {
    return 'Kỳ $period · $days công · Lần gửi #$revision';
  }

  @override
  String hrOpsCommStaffFeedback(Object note) {
    return 'Phản hồi NV: $note';
  }

  @override
  String get hrOpsPubTsValidationErr => 'Chọn nhân sự và nhập kỳ hợp lệ dạng YYYY-MM.';

  @override
  String get hrOpsPubTsTitle => 'Phát hành bảng công tháng';

  @override
  String get hrOpsPubTsRuleTitle => 'Điều kiện phát hành bảng công';

  @override
  String get hrOpsPubTsRuleMsg => 'Chỉ phát hành được cho các tháng đã kết thúc (định dạng YYYY-MM) và đã chốt công.';

  @override
  String get hrOpsPubTsNoStaff => 'Không có nhân sự nào có tài khoản đang hoạt động để phát hành bảng công.';

  @override
  String get hrOpsPubTsStaffLabel => 'Nhân sự nhận bảng công *';

  @override
  String get hrOpsPubTsPeriodLabel => 'Kỳ bảng công (YYYY-MM) *';

  @override
  String get hrOpsPubTsSlideLabel => 'Trượt để phát hành bảng công';

  @override
  String get hrOpsPubTsSlideDone => 'Đang phát hành bảng công...';

  @override
  String get hrOpsSendAnnErrContent => 'Vui lòng nhập tiêu đề và nội dung thông báo.';

  @override
  String get hrOpsSendAnnErrRoles => 'Vui lòng chọn ít nhất một nhóm vai trò nhận thông báo.';

  @override
  String get hrOpsSendAnnErrEventAt => 'Thông báo lịch họp/ca làm cần chọn thời điểm ở tương lai.';

  @override
  String get hrOpsSendAnnTitle => 'Gửi thông báo nội bộ';

  @override
  String get hrOpsSendAnnMissingInfo => 'Thiếu thông tin';

  @override
  String get hrOpsSendAnnCategoryLabel => 'Loại thông báo (Mức Bình thường) *';

  @override
  String get hrOpsSendAnnTitleLabel => 'Tiêu đề *';

  @override
  String get hrOpsSendAnnBodyLabel => 'Nội dung thông báo *';

  @override
  String get hrOpsSendAnnPickEventAt => 'Chọn thời điểm họp / ca làm *';

  @override
  String get hrOpsSendAnnLocationLabel => 'Địa điểm (tùy chọn)';

  @override
  String get hrOpsSendAnnRecipientsLabel => 'Nhóm nhân sự nhận thông báo *';

  @override
  String get hrOpsAuditAllGroups => 'Tất cả nhóm';

  @override
  String get hrOpsAuditApprovalsEmptyTitle => 'Không có nhật ký Duyệt nghỉ & Công';

  @override
  String get hrOpsAuditApprovalsEmptyMsg => 'Thử tải thêm nhật ký hoặc chuyển sang xem tất cả nhóm kiểm toán.';

  @override
  String get hrOpsAuditEmptyTitle => 'Chưa có bản ghi nhật ký kiểm toán';

  @override
  String get hrOpsAuditEmptyMsg => 'Nhật ký truy cập & thay đổi hồ sơ, phân công, công và lương sẽ hiển thị tại đây.';

  @override
  String get hrOpsAuditBlockedChip => 'Bị chặn';

  @override
  String hrOpsAuditTargetPrefix(Object target) {
    return 'Đối tượng: $target';
  }

  @override
  String hrOpsAuditChangesPrefix(Object changes) {
    return 'Thay đổi: $changes';
  }

  @override
  String get hrOpsAuditLoadMoreBtn => 'Tải thêm nhật ký';

  @override
  String get hrOpsAuditImmutableTitle => 'Nhật ký bất biến · Chỉ xem';

  @override
  String get hrOpsAuditImmutableMsg =>
      'Bản ghi kiểm toán không thể sửa hoặc xóa, dùng để đối chiếu mọi thay đổi dữ liệu HR.';

  @override
  String get hrOpsAuditOpLabel => 'Thao tác';

  @override
  String get hrOpsAuditSourceLabel => 'Nguồn ghi nhận';

  @override
  String get hrOpsAuditTargetLabel => 'Đối tượng';

  @override
  String get hrOpsAuditNoDiffTitle => 'Không có thay đổi trường dữ liệu';

  @override
  String get hrOpsAuditNoDiffMsg =>
      'Bản ghi này ghi nhận lượt truy cập xem hoặc sự kiện không thay đổi giá trị trước/sau.';

  @override
  String hrOpsAuditDiffHeader(Object count) {
    return 'Chi tiết thay đổi ($count)';
  }

  @override
  String get hrOpsAuditBefore => 'Trước';

  @override
  String get hrOpsAuditAfter => 'Sau';

  @override
  String get hrOpsAuditApprovalSheetTitle => 'Lịch sử duyệt Nghỉ phép & Chấm công';

  @override
  String get hrOpsAuditApprovalEmpty => 'Chưa có lịch sử duyệt trong nhóm này';

  @override
  String get hrOpsTimesheetTopTitle => 'Bảng công & Nội bộ';

  @override
  String get hrOpsTimesheetTitle => 'Bảng chấm công tháng & Truyền thông nội bộ';

  @override
  String get hrOpsTimesheetTab => 'Bảng công';

  @override
  String get hrOpsTimesheetRoleSepTitle => 'Tách quyền Bảng công & Lương';

  @override
  String get hrOpsTimesheetRoleSepMsg =>
      'Nhân sự (HR) theo dõi ngày công, giờ làm và cảnh báo chấm công tháng. Định mức lương hợp đồng và tính bảng lương do Kế toán phụ trách.';

  @override
  String get hrOpsTimesheetStatStaff => 'Nhân sự';

  @override
  String get hrOpsTimesheetStatActive => 'Có công';

  @override
  String get hrOpsTimesheetStatTotalCong => 'Tổng công';

  @override
  String get hrOpsTimesheetStatAlerts => 'Cảnh báo';

  @override
  String hrOpsTimesheetEmptyTitle(String month) {
    return 'Chưa có bảng chấm công $month';
  }

  @override
  String get hrOpsTimesheetEmptyMsg =>
      'Dữ liệu ngày công và giờ làm thực tế của nhân sự trong tháng sẽ hiển thị tại đây.';

  @override
  String hrOpsTimesheetCongLine(String totalCong, int standardDays, int presentDays, String paidLeave) {
    return 'Công: $totalCong/$standardDays · Có mặt $presentDays ngày · Nghỉ phép $paidLeave ngày';
  }

  @override
  String hrOpsTimesheetHoursLine(String normalHours, String overtimeHours) {
    return 'Giờ chuẩn: ${normalHours}g · Tăng ca: ${overtimeHours}g';
  }

  @override
  String hrOpsTimesheetLateChip(int count, int mins) {
    return 'Muộn $count lần (${mins}p)';
  }

  @override
  String hrOpsTimesheetMissingOutChip(int count) {
    return 'Thiếu giờ ra: $count';
  }

  @override
  String hrOpsContinuityAlertTitle(int count) {
    return 'Cảnh báo liên tục giáo viên lớp ($count lớp)';
  }

  @override
  String hrOpsContinuityAlertMsg(int critical, int absent, int orphan) {
    return '$critical lớp trống GV · $absent lớp có GV vắng · $orphan lớp lệch dữ liệu tham chiếu';
  }

  @override
  String get hrOpsContinuityReconcileBtn => 'Đồng bộ & xử lý thiếu GV';

  @override
  String get hrOpsRfidAssignBtn => 'Thẻ từ RFID';

  @override
  String hrOpsRfidSheetTitle(String studentName) {
    return 'Gán thẻ từ điểm danh — $studentName';
  }

  @override
  String get hrOpsRfidInputLabel => 'Mã thẻ từ RFID';

  @override
  String get hrOpsRfidInputHint => 'Nhập mã thẻ từ (để trống nếu gỡ thẻ)';

  @override
  String get hrOpsRfidSaveBtn => 'Lưu thẻ từ';

  @override
  String get hrOpsBioStudentCardsStat => 'Thẻ từ HS';

  @override
  String get kitchFilterAll => 'Tất cả';

  @override
  String kitchFilterAllCount(Object count) {
    return 'Tất cả ($count)';
  }

  @override
  String get kitchClearFilter => 'Xóa bộ lọc';

  @override
  String get kitchRetry => 'Thử lại';

  @override
  String get kitchDetails => 'Chi tiết';

  @override
  String get kitchEdit => 'Chỉnh sửa';

  @override
  String get kitchDelete => 'Xóa';

  @override
  String get kitchConfirmDelete => 'Xác nhận xóa';

  @override
  String get kitchToday => 'Hôm nay';

  @override
  String get kitchNoData => 'Chưa có dữ liệu';

  @override
  String get kitchPass => 'Đạt';

  @override
  String get kitchIncomplete => 'Chưa xong';

  @override
  String get kitchTotal => 'Tổng cộng';

  @override
  String kitchNoteColon(Object note) {
    return 'Ghi chú: $note';
  }

  @override
  String get kitchFieldNote => 'Ghi chú';

  @override
  String get kitchFieldUnit => 'Đơn vị';

  @override
  String get kitchFieldUnitReq => 'Đơn vị *';

  @override
  String get kitchFieldUnitLong => 'Đơn vị tính';

  @override
  String get kitchFieldQtyReq => 'Số lượng *';

  @override
  String get kitchFieldUnitPriceVnd => 'Đơn giá (₫)';

  @override
  String get kitchBtnPickDate => 'Chọn ngày';

  @override
  String kitchWeekNumber(Object week) {
    return 'Tuần $week';
  }

  @override
  String kitchWeekClassHeader(Object week, Object className) {
    return 'Tuần $week · $className';
  }

  @override
  String kitchWeekDateRange(Object week, Object start, Object end) {
    return 'Tuần $week ($start – $end)';
  }

  @override
  String kitchSchoolYearLabel(Object year) {
    return 'Năm học $year';
  }

  @override
  String kitchLotPrefix(Object batch) {
    return 'Lô $batch';
  }

  @override
  String kitchCodeColon(Object code) {
    return 'Mã: $code';
  }

  @override
  String kitchSupplierChip(Object supplier) {
    return 'NCC: $supplier';
  }

  @override
  String get kitchUnitMismatchWarn => 'Cảnh báo khác đơn vị tính';

  @override
  String get kitchUnitMismatchShort => 'Khác đơn vị tính';

  @override
  String get kitchNotificationsTooltip => 'Thông báo nhà bếp';

  @override
  String get kitchEmptyActiveClassesTitle => 'Chưa có lớp học hoạt động';

  @override
  String get kitchEmptyServingPlanMsg => 'Không có kế hoạch suất ăn nào cho ngày đã chọn.';

  @override
  String get kitchEyebrow => 'BẾP & DINH DƯỠNG';

  @override
  String get kitchHomeTitleHelper => 'Ca phụ bếp hôm nay';

  @override
  String get kitchHomeTitleChef => 'Điều phối nhà bếp hôm nay';

  @override
  String get kitchHomeSubtitleHelper => 'Tập trung số suất theo lớp, khay dị ứng và xác nhận nấu/giao lớp.';

  @override
  String get kitchHomeSubtitleChef => 'Theo dõi điểm danh, nấu & giao suất từng lớp và chốt đối soát cuối ngày.';

  @override
  String get kitchQuickActionsHeader => 'Tác vụ nhà bếp nhanh';

  @override
  String get kitchServingsByClassHeader => 'Suất ăn theo lớp';

  @override
  String get kitchBreakdownAction => 'Bảng chi tiết';

  @override
  String get kitchFilterEmptyClassesTitle => 'Không có lớp phù hợp bộ lọc';

  @override
  String get kitchFilterEmptyClassesMsg => 'Thử chọn lại toàn bộ lớp để xem đủ danh sách suất ăn.';

  @override
  String get kitchShortcutsHeader => 'Lối tắt nhanh';

  @override
  String get kitchFilterMissingAttendance => 'Chưa đủ ĐD';

  @override
  String get kitchFilterHasAllergy => 'Có dị ứng';

  @override
  String get kitchFilterNotCooked => 'Chưa nấu';

  @override
  String get kitchFilterNotDelivered => 'Chưa giao';

  @override
  String get kitchInventorySafetyTitle => 'Kho & ATTP';

  @override
  String get kitchTabSafetySamples => 'ATTP & Mẫu';

  @override
  String get kitchTabFefoStock => 'Kho FEFO';

  @override
  String get kitchTabRequestsEquip => 'Đề xuất & TB';

  @override
  String get kitchMenusDishesTitle => 'Thực đơn & Món ăn';

  @override
  String get kitchTabWeeklyMenus => 'Thực đơn tuần';

  @override
  String get kitchTabDishesCatalog => 'Danh mục món ăn';

  @override
  String get kitchChecklistTitle => 'Tiến độ phục vụ suất ăn hôm nay';

  @override
  String get kitchChecklistSubtitle => 'Theo dõi điểm danh, nấu suất và bàn giao từng lớp';

  @override
  String get kitchChecklistAllDone => 'Hoàn tất đủ 3 chặng phục vụ suất ăn hôm nay';

  @override
  String get kitchChecklistStep1Title => 'Bước 1 · Đủ điểm danh các lớp';

  @override
  String kitchChecklistStep1Done(Object count) {
    return 'Toàn bộ $count lớp đã chốt điểm danh hôm nay';
  }

  @override
  String kitchChecklistStep1Pending(Object confirmed, Object total) {
    return '$confirmed/$total lớp đã chốt · còn lớp chưa hoàn tất điểm danh';
  }

  @override
  String get kitchChecklistStep1Tag => 'Đủ điểm danh';

  @override
  String get kitchChecklistStep2Title => 'Bước 2 · Đã nấu suất ăn theo lớp';

  @override
  String kitchChecklistStep2Sub(Object cooked, Object planned) {
    return 'Đã nấu $cooked/$planned suất theo kế hoạch';
  }

  @override
  String get kitchChecklistStep2Tag => 'Đã nấu suất';

  @override
  String get kitchChecklistStep3Title => 'Bước 3 · Đã giao suất tới lớp & đối soát';

  @override
  String kitchChecklistStep3Sub(Object delivered, Object planned, Object received) {
    return 'Đã giao $delivered/$planned suất · Lớp nhận: $received';
  }

  @override
  String get kitchChecklistStep3Tag => 'Giao lớp';

  @override
  String get kitchQuickAllergyDirectory => 'Sổ dị ứng';

  @override
  String get kitchQuickMenus => 'Thực đơn';

  @override
  String get kitchQuickTasks => 'Nhiệm vụ';

  @override
  String get kitchQuickTimekeeping => 'Chấm công';

  @override
  String get kitchQuickSchedule => 'Lịch làm việc';

  @override
  String get kitchReconciliationTitle => 'Đối soát suất ăn cuối ngày';

  @override
  String get kitchReconciliationStatusClosed => 'Đã chốt';

  @override
  String get kitchReconciliationStatusReady => 'Sẵn sàng chốt';

  @override
  String get kitchReconciliationStatusBlocked => 'Còn vướng mắc';

  @override
  String kitchReconciliationClosedMsg(Object date) {
    return 'Ngày $date đã được chốt sổ an toàn.';
  }

  @override
  String kitchReconciliationClosedAtMsg(Object date, Object time) {
    return 'Ngày $date đã được chốt sổ an toàn lúc $time.';
  }

  @override
  String get kitchReconciliationHeadChefOnly => 'Thao tác chốt đối soát cuối ngày dành cho Bếp trưởng.';

  @override
  String get kitchReconciliationCloseAction => 'Chốt đối soát suất ăn';

  @override
  String get kitchShortcutSafetyTitle => 'Sổ kiểm thực 3 bước & Lưu mẫu 24h';

  @override
  String get kitchShortcutSafetySub => 'Ghi nhận kiểm thực theo bữa và theo dõi khóa hủy 24 giờ';

  @override
  String get kitchShortcutNotifTitle => 'Thông báo nhà bếp & hệ thống';

  @override
  String get kitchShortcutNotifSub => 'Cập nhật phê duyệt thực đơn, mua sắm và nhắc việc từ BGH';

  @override
  String kitchPortionsRatio(Object cooked, Object planned) {
    return '$cooked/$planned suất';
  }

  @override
  String kitchHeroAllergyMissing(Object count) {
    return 'Thiếu dữ liệu dị ứng ($count lớp)';
  }

  @override
  String kitchAllergyStudentsBadge(Object count) {
    return '$count bé dị ứng/bệnh lý';
  }

  @override
  String get kitchHeroEyebrow => 'SUẤT ĂN HÔM NAY';

  @override
  String kitchHeroSubtitle(Object delivered, Object received, Object allergyText) {
    return 'Đã giao: $delivered · Lớp nhận: $received · $allergyText';
  }

  @override
  String get kitchStatusClosedBook => 'Đã chốt sổ';

  @override
  String get kitchStatusOperating => 'Đang vận hành';

  @override
  String kitchAllergyFailTitle(Object count) {
    return 'Chưa tải được dữ liệu dị ứng ($count lớp)';
  }

  @override
  String kitchAllergyFailMessage(Object count, Object names) {
    return 'Chưa tải được dữ liệu dị ứng của $count lớp ($names) — KHÔNG suy diễn là không có dị ứng.';
  }

  @override
  String kitchAllergyNoticeTitle(Object count) {
    return 'Lưu ý $count bé dị ứng / chế độ ăn riêng';
  }

  @override
  String get kitchAllergyNoticeMessage =>
      'Tách khay và dán nhãn tên bé rõ ràng trước khi bàn giao suất ăn cho giáo viên lớp.';

  @override
  String get kitchOpenAllergyDirectoryBtn => 'Tra cứu sổ dị ứng';

  @override
  String get kitchStatConfirmedAtt => 'Đã chốt ĐD';

  @override
  String get kitchStatProjected => 'Dự kiến';

  @override
  String get kitchStatCooked => 'Đã nấu';

  @override
  String get kitchServingsTableBtn => 'Bảng suất theo lớp & lịch sử';

  @override
  String get kitchMeterTitle => 'Tiến độ nấu & chia suất';

  @override
  String kitchMeterSummary(Object received, Object planned) {
    return '$received/$planned nhận';
  }

  @override
  String get kitchMeterReceived => 'Lớp nhận';

  @override
  String get kitchMeterInTransit => 'Đang giao';

  @override
  String get kitchMeterWaitingDeliver => 'Chờ giao';

  @override
  String get kitchClosedBannerTitle => 'Đã chốt đối soát suất ăn cuối ngày';

  @override
  String kitchClosedAtPrefix(Object time) {
    return 'Chốt lúc $time · ';
  }

  @override
  String kitchClosedCounts(Object leftover, Object disposed) {
    return 'Còn lại: $leftover suất · Hủy: $disposed suất';
  }

  @override
  String kitchMissingAttTitle(Object classCount, Object unmarked) {
    return '$classCount lớp chưa hoàn tất điểm danh ($unmarked trẻ)';
  }

  @override
  String kitchMissingAttClassItem(Object className, Object count) {
    return '$className (còn $count)';
  }

  @override
  String get kitchMissingAttDetails =>
      'Số suất dự kiến sẽ tự cập nhật ngay khi giáo viên hoàn tất điểm danh. Bếp nên kiểm tra lại trước khi nấu mẻ cuối.';

  @override
  String get kitchMissingAttDetailsLabel => 'Lưu ý chia suất';

  @override
  String kitchMeterAllergyFailed(Object count) {
    return 'Chưa tải đủ dữ liệu dị ứng ($count lớp lỗi) — KHÔNG suy diễn là không có dị ứng.';
  }

  @override
  String kitchMeterAllergyPresent(Object count) {
    return 'Có $count bé cần khay dị ứng/bệnh lý riêng hôm nay.';
  }

  @override
  String get kitchMeterAllergyNone => 'Không có cảnh báo khay dị ứng phát sinh hôm nay.';

  @override
  String get kitchMealShortBreakfast => 'Sáng';

  @override
  String get kitchMealMorningSnack => 'Phụ sáng';

  @override
  String get kitchMealShortLunch => 'Trưa';

  @override
  String get kitchMealShortAfternoon => 'Phụ chiều';

  @override
  String get kitchTodayMenuTitle => 'Thực đơn hôm nay';

  @override
  String get kitchViewWeeklyMenuBtn => 'Xem thực đơn tuần';

  @override
  String get kitchAllergyDirTitle => 'Sổ theo dõi dị ứng & chế độ ăn riêng';

  @override
  String get kitchAllergyDirSubtitle => 'Chỉ hiển thị thông tin tối thiểu cho nhà bếp để tách khay an toàn.';

  @override
  String get kitchAllergyDirSearchHint => 'Tìm theo lớp, tên bé hoặc dị nguyên...';

  @override
  String kitchAllergyDirPartialTitle(Object count) {
    return 'Chưa tải đủ dữ liệu dị ứng ($count lớp)';
  }

  @override
  String get kitchAllergyDirEmptyFilterTitle => 'Không có học sinh dị ứng phù hợp bộ lọc';

  @override
  String get kitchAllergyDirEmptyFilterMsg => 'Thử xóa từ khóa hoặc chọn lại toàn bộ lớp.';

  @override
  String get kitchAllergyDirEmptyTitle => 'Không có cảnh báo dị ứng trong danh sách lớp';

  @override
  String get kitchAllergyDirEmptyMsg =>
      'Tất cả lớp đã tải thành công và chưa ghi nhận học sinh dị ứng hoặc bệnh lý dinh dưỡng.';

  @override
  String get kitchPresentTodayBadge => 'Có mặt hôm nay';

  @override
  String get kitchClassRecordBadge => 'Hồ sơ lớp';

  @override
  String kitchAllergyInstruction(Object allergen, Object note) {
    return 'Chỉ dẫn cần thiết ($allergen): $note';
  }

  @override
  String kitchMedicalNoteLine(Object note) {
    return 'Lưu ý bệnh lý: $note';
  }

  @override
  String kitchClassPresentCount(Object present, Object enrolled) {
    return 'Có mặt: $present/$enrolled';
  }

  @override
  String kitchClassAbsentSuffix(Object count) {
    return ' · Nghỉ: $count';
  }

  @override
  String kitchClassUnmarkedSuffix(Object count) {
    return ' · Chưa ĐD: $count';
  }

  @override
  String kitchRecommendedServings(Object count) {
    return 'Khuyến nghị: $count suất';
  }

  @override
  String get kitchAllergyPortionsUnknown => 'Chưa rõ suất dị ứng';

  @override
  String kitchRegularPortions(Object count) {
    return 'Suất thường: $count';
  }

  @override
  String kitchSpecialPortions(Object count) {
    return 'Suất đặc biệt: $count';
  }

  @override
  String kitchCookedChip(Object count) {
    return 'Đã nấu: $count';
  }

  @override
  String kitchDeliveredChip(Object count) {
    return 'Đã giao: $count';
  }

  @override
  String kitchReceivedChip(Object count) {
    return 'Lớp nhận: $count';
  }

  @override
  String kitchDeliveredAtTime(Object time) {
    return 'Giao lớp lúc $time';
  }

  @override
  String kitchReceivedAtTime(Object time) {
    return 'Lớp nhận lúc $time';
  }

  @override
  String kitchActionNoteLine(Object action, Object note) {
    return 'Ghi chú ($action): $note';
  }

  @override
  String get kitchClassAllergyFailMsg =>
      'Chưa tải được dữ liệu dị ứng của lớp này — KHÔNG suy diễn là không có dị ứng.';

  @override
  String kitchSeparateTraysNote(Object count) {
    return 'Lưu ý khay riêng cho $count học sinh';
  }

  @override
  String kitchExcludeAllergensLine(Object allergens) {
    return 'Loại trừ: $allergens';
  }

  @override
  String kitchMedicalNoteInline(Object note) {
    return ' · Bệnh lý: $note';
  }

  @override
  String get kitchBtnCookedDone => 'Đã nấu xong';

  @override
  String get kitchBtnEditCooked => 'Sửa số nấu';

  @override
  String get kitchBtnUpdateDelivery => 'Cập nhật giao lớp';

  @override
  String get kitchBtnDelivered => 'Đã giao lớp';

  @override
  String get kitchStatusWaitingCook => 'Chờ nấu';

  @override
  String get kitchStatusClassReceived => 'Lớp đã nhận';

  @override
  String kitchRecTableTitle(Object count) {
    return 'Đối chiếu suất theo lớp ($count lớp)';
  }

  @override
  String get kitchRecSafetyTitle => 'Sẵn sàng kiểm thực 3 bước theo bữa';

  @override
  String kitchRecSafetyChip(Object meal, Object status) {
    return '$meal: $status';
  }

  @override
  String kitchAllergyConflictSuffix(Object count) {
    return ' · $count dị ứng';
  }

  @override
  String kitchRecStockTitle(Object count) {
    return 'Biến động kho trong ngày ($count nguyên liệu)';
  }

  @override
  String kitchMoveExport(Object qty, Object unit) {
    return 'Xuất $qty $unit';
  }

  @override
  String kitchMoveReturn(Object qty, Object unit) {
    return 'Hoàn $qty $unit';
  }

  @override
  String kitchMoveSpoil(Object qty, Object unit) {
    return 'Hủy $qty $unit';
  }

  @override
  String kitchMoveAdjust(Object qty, Object unit) {
    return 'ĐC $qty $unit';
  }

  @override
  String get kitchColClass => 'Lớp';

  @override
  String get kitchColPlan => 'KH';

  @override
  String get kitchColCook => 'Nấu';

  @override
  String get kitchColDeliver => 'Giao';

  @override
  String get kitchColReceive => 'Nhận';

  @override
  String kitchTimeCooked(Object time) {
    return 'Nấu $time';
  }

  @override
  String kitchTimeDelivered(Object time) {
    return 'Giao $time';
  }

  @override
  String kitchTimeReceived(Object time) {
    return 'Nhận $time';
  }

  @override
  String get kitchErrNonNegativePortions => 'Số suất phải là số nguyên không âm';

  @override
  String kitchErrDeliveryExceedsCooked(Object max) {
    return 'Số suất giao không thể vượt quá số suất đã nấu ($max)';
  }

  @override
  String get kitchErrDeliveryDiffReason => 'Số suất giao khác số đã nấu; vui lòng nhập lý do';

  @override
  String get kitchErrCookedDiffReason => 'Số suất nấu khác số điểm danh; vui lòng nhập lý do';

  @override
  String get kitchSheetRecordDeliveryTitle => 'Ghi nhận đã giao lớp';

  @override
  String get kitchSheetRecordCookedTitle => 'Ghi nhận đã nấu xong';

  @override
  String kitchHintCookedCount(Object count) {
    return 'Số suất đã nấu: $count suất';
  }

  @override
  String kitchHintRecommendedCount(Object count) {
    return 'Số suất khuyến nghị theo điểm danh: $count suất';
  }

  @override
  String get kitchFieldActualDelivered => 'Số suất thực giao *';

  @override
  String get kitchFieldActualCooked => 'Số suất thực nấu *';

  @override
  String get kitchFieldVarianceNote => 'Ghi chú / Lý do chênh lệch';

  @override
  String get kitchFieldVarianceHint => 'Bắt buộc nếu số suất khác kế hoạch';

  @override
  String get kitchBtnConfirmSave => 'Xác nhận lưu';

  @override
  String get kitchErrCloseNonNegative => 'Số suất còn lại và số suất hủy phải là số nguyên không âm.';

  @override
  String kitchErrCloseSumMismatch(Object count) {
    return 'Tổng suất còn lại + hủy phải bằng đúng $count suất nấu chưa giao.';
  }

  @override
  String get kitchErrCloseVarianceNote => 'Có chênh lệch suất hoặc suất hủy; cần ghi rõ lý do trước khi chốt.';

  @override
  String get kitchSheetCloseRecTitle => 'Chốt đối soát suất ăn cuối ngày';

  @override
  String kitchCloseRecSummary(Object cooked, Object delivered, Object received, Object undelivered) {
    return 'Nấu: $cooked · Giao: $delivered · Nhận: $received · Chưa giao: $undelivered suất';
  }

  @override
  String get kitchCloseLockAlertTitle => 'Khóa dữ liệu sau khi chốt sổ';

  @override
  String kitchCloseLockAlertMsg(Object date) {
    return 'Sau khi chốt sổ ngày $date, bếp sẽ không thể chỉnh sửa số suất nấu/giao của ngày này.';
  }

  @override
  String get kitchFieldLeftoverPortions => 'Suất còn lại';

  @override
  String get kitchFieldDisposedPortions => 'Suất đã hủy';

  @override
  String get kitchFieldVarianceExplainReq => 'Ghi chú giải trình chênh lệch *';

  @override
  String get kitchFieldEndOfDayNote => 'Ghi chú cuối ngày';

  @override
  String get kitchSlideToCloseRec => 'Trượt để chốt đối soát cuối ngày';

  @override
  String get kitchSlideConfirmedRec => 'Đã chốt đối soát';

  @override
  String kitchBreakdownTitle(Object date) {
    return 'Bảng suất ăn theo lớp · $date';
  }

  @override
  String get kitchBreakdownSubtitle =>
      'Phân tách suất đã chốt điểm danh, suất dự kiến và khay dị ứng có mặt theo từng lớp.';

  @override
  String get kitchStatTotalCooked => 'Tổng nấu';

  @override
  String get kitchClosedEndOfDayTitle => 'Đã chốt sổ cuối ngày';

  @override
  String kitchClosedBreakdownMsg(Object time, Object leftover, Object disposed) {
    return 'Thời điểm chốt: $time · Còn lại: $leftover · Hủy: $disposed';
  }

  @override
  String get kitchSpecialDietIncompleteTitle => 'Chưa đủ dữ liệu suất đặc biệt';

  @override
  String get kitchBreakdownEmpty => 'Chưa có dữ liệu suất ăn theo lớp';

  @override
  String kitchChipPlan(Object count) {
    return 'KH: $count';
  }

  @override
  String kitchChipCook(Object value) {
    return 'Nấu: $value';
  }

  @override
  String kitchChipDeliver(Object value) {
    return 'Giao: $value';
  }

  @override
  String kitchChipReceive(Object value) {
    return 'Nhận: $value';
  }

  @override
  String kitchAllergyAbsentTodayNote(Object count) {
    return 'Lớp có $count bé thuộc hồ sơ dị ứng (hôm nay không có mặt trong danh sách điểm danh).';
  }

  @override
  String kitchDeliveredColonTime(Object time) {
    return 'Giao lớp: $time';
  }

  @override
  String kitchClassConfirmedColonTime(Object time) {
    return 'Lớp xác nhận: $time';
  }

  @override
  String get kitchRecordHistoryLabel => 'Lịch sử ghi nhận:';

  @override
  String kitchHistoryBulletPortions(Object action, Object count) {
    return '• $action: $count suất';
  }

  @override
  String get kitchNoAgeGroup => 'Chưa gắn độ tuổi';

  @override
  String kitchDishDetailSubtitle(Object category, Object grams) {
    return '$category · Định lượng ${grams}g/suất';
  }

  @override
  String get kitchNutritionPerServingTitle => 'Giá trị dinh dưỡng (1 khẩu phần)';

  @override
  String get kitchNoNutritionData => 'Chưa có dữ liệu dinh dưỡng';

  @override
  String kitchMacroProtein(Object value) {
    return 'Đạm ${value}g';
  }

  @override
  String kitchMacroFat(Object value) {
    return 'Béo ${value}g';
  }

  @override
  String kitchMacroCarbs(Object value) {
    return 'Bột ${value}g';
  }

  @override
  String get kitchAllergenWarningTitle => 'Cảnh báo dị nguyên';

  @override
  String get kitchNoMajorAllergens => 'Không khai báo dị nguyên chính.';

  @override
  String kitchDishIngredientsTitle(Object count) {
    return 'Thành phần nguyên liệu ($count)';
  }

  @override
  String get kitchNoIngredientsDeclared => 'Chưa khai báo định mức nguyên liệu.';

  @override
  String get kitchRecipeTitle => 'Hướng dẫn chế biến';

  @override
  String get kitchNoRecipeYet => 'Chưa cập nhật công thức chế biến.';

  @override
  String get kitchErrDishNameRequired => 'Vui lòng nhập tên món ăn';

  @override
  String get kitchAddDishTitle => 'Thêm món ăn mới';

  @override
  String get kitchEditDishTitle => 'Chỉnh sửa món ăn';

  @override
  String get kitchFieldDishName => 'Tên món ăn *';

  @override
  String get kitchFieldDishCategory => 'Nhóm món';

  @override
  String get kitchFieldCalories => 'Năng lượng (kcal)';

  @override
  String get kitchFieldServingSize => 'Khẩu phần (g)';

  @override
  String get kitchFieldProtein => 'Đạm (g)';

  @override
  String get kitchFieldFat => 'Béo (g)';

  @override
  String get kitchFieldCarbs => 'Tinh bột (g)';

  @override
  String get kitchFieldDishAllergens => 'Dị nguyên có trong món (chọn để tự cảnh báo)';

  @override
  String get kitchFieldRecipeNotes => 'Cách chế biến / ghi chú';

  @override
  String get kitchBtnSaveDish => 'Lưu món ăn';

  @override
  String get kitchSearchDishesHint => 'Tìm kiếm món ăn...';

  @override
  String get kitchDishesFilterEmptyTitle => 'Không tìm thấy món ăn phù hợp';

  @override
  String get kitchDishesFilterEmptyMsg => 'Thử xóa từ khóa hoặc đổi nhóm món để xem toàn bộ danh mục.';

  @override
  String get kitchDishesEmptyTitle => 'Chưa có món ăn trong danh mục';

  @override
  String kitchDishCardSubtitle(Object category, Object grams) {
    return '$category · ${grams}g/suất';
  }

  @override
  String kitchDishIngCountSuffix(Object count) {
    return ' · $count nguyên liệu';
  }

  @override
  String kitchDeleteDishConfirmTitle(Object name) {
    return 'Xóa món \"$name\"?';
  }

  @override
  String get kitchDeleteDishConfirmMsg =>
      'Nếu món đã nằm trong thực đơn cũ, hệ thống sẽ chuyển sang ngừng sử dụng để giữ lịch sử dị ứng.';

  @override
  String kitchDailyCaloriesChip(Object value) {
    return 'Năng lượng ngày: $value';
  }

  @override
  String kitchDayAllergyWarningsTitle(Object count) {
    return 'Cảnh báo dị ứng trong ngày ($count)';
  }

  @override
  String kitchDayAllergyWarningLine(Object student, Object allergen, Object severity, Object dish) {
    return '• $student: dị ứng $allergen ($severity) — món \"$dish\"';
  }

  @override
  String get kitchMealBreakfast => 'Bữa sáng';

  @override
  String get kitchMealBreakfastItems => 'Món sáng';

  @override
  String get kitchMealMorningSnackItems => 'Món phụ sáng';

  @override
  String get kitchMealLunch4Groups => 'Bữa trưa (4 nhóm món)';

  @override
  String get kitchDishMainCourse => 'Món mặn chính';

  @override
  String get kitchDishStirFry => 'Món xào / Rau';

  @override
  String get kitchDishSoup => 'Món canh';

  @override
  String get kitchDishDessert => 'Tráng miệng';

  @override
  String get kitchMealAfternoonSnack => 'Xế chiều';

  @override
  String get kitchMealAfternoonSnackItems => 'Món xế chiều';

  @override
  String get kitchNutritionExclusionsTitle => 'Ghi chú dinh dưỡng & loại trừ dị nguyên';

  @override
  String kitchMealNoteLine(Object note) {
    return 'Ghi chú bữa: $note';
  }

  @override
  String kitchCloneMenuTitle(Object week) {
    return 'Sao chép thực đơn tuần $week';
  }

  @override
  String kitchCloneMenuSubtitle(Object className) {
    return 'Nguồn: $className · Tạo bản nháp mới và tự động quét dị ứng lớp đích.';
  }

  @override
  String get kitchFieldTargetClass => 'Lớp học đích *';

  @override
  String get kitchBtnPickWeek => 'Chọn tuần';

  @override
  String get kitchBtnCloneMenu => 'Sao chép thực đơn';

  @override
  String get kitchErrMenuNoDish => 'Vui lòng chọn ít nhất một món ăn cho thực đơn.';

  @override
  String kitchCreateMenuTitle(Object className) {
    return 'Tạo thực đơn tuần · $className';
  }

  @override
  String kitchEditMenuTitle(Object className) {
    return 'Sửa thực đơn · $className';
  }

  @override
  String kitchMenuMondayStart(Object date, Object week) {
    return 'Thứ Hai bắt đầu: $date (Tuần $week)';
  }

  @override
  String get kitchBtnChangeWeek => 'Đổi tuần';

  @override
  String get kitchFieldDietaryType => 'Chế độ dinh dưỡng';

  @override
  String get kitchDietStandard => 'Tiêu chuẩn';

  @override
  String get kitchDietAllergyAdjusted => 'Điều chỉnh dị ứng';

  @override
  String get kitchDietMedical => 'Chế độ bệnh lý';

  @override
  String get kitchDietCustom => 'Tùy chỉnh';

  @override
  String get kitchSlotLunchMain => 'Trưa · Món mặn chính';

  @override
  String get kitchSlotLunchStirFry => 'Trưa · Món xào / Rau';

  @override
  String get kitchSlotLunchSoup => 'Trưa · Món canh';

  @override
  String get kitchSlotLunchDessert => 'Trưa · Tráng miệng';

  @override
  String get kitchFieldMedicalAllergyNote => 'Ghi chú y tế / dị ứng';

  @override
  String get kitchBtnCheckAllergies => 'Kiểm dị ứng';

  @override
  String get kitchBtnSaveMenu => 'Lưu thực đơn';

  @override
  String get kitchDropdownUnselected => '— Chưa chọn —';

  @override
  String get kitchApprovalNoteTitle => 'Ghi chú phê duyệt từ Ban Giám hiệu';

  @override
  String get kitchLunchUnset => 'Chưa cập nhật món trưa';

  @override
  String kitchLunchPreview(Object dishes) {
    return 'Trưa: $dishes';
  }

  @override
  String get kitchBtnClone => 'Sao chép';

  @override
  String get kitchBtnSubmitForApproval => 'Gửi BGH duyệt';

  @override
  String get kitchDayShortMon => 'T2';

  @override
  String get kitchDayShortTue => 'T3';

  @override
  String get kitchDayShortWed => 'T4';

  @override
  String get kitchDayShortThu => 'T5';

  @override
  String get kitchDayShortFri => 'T6';

  @override
  String get kitchDayShortSat => 'T7';

  @override
  String get kitchDayShortFallback => 'NG';

  @override
  String get kitchSubmitMenuConfirmTitle => 'Gửi Ban Giám hiệu duyệt?';

  @override
  String kitchSubmitMenuConfirmMsg(Object week, Object className) {
    return 'Thực đơn tuần $week lớp $className sẽ chuyển sang trạng thái chờ phê duyệt.';
  }

  @override
  String get kitchBtnSendApproval => 'Gửi duyệt';

  @override
  String get kitchLunchMainShort => 'Trưa chính';

  @override
  String get kitchLunchStirFryShort => 'Món xào';

  @override
  String get kitchLunchSoupShort => 'Canh trưa';

  @override
  String get kitchViewDayDetailsBtn => 'Xem chi tiết ngày';

  @override
  String get kitchStatClasses => 'Lớp học';

  @override
  String get kitchStatMenus => 'Thực đơn';

  @override
  String get kitchStatDishes => 'Món ăn';

  @override
  String get kitchAllergyCheckSafeTitle => 'Kết quả kiểm tra dị ứng: An toàn (0 xung đột)';

  @override
  String kitchAllergyCheckFoundTitle(Object count) {
    return 'Phát hiện $count xung đột dị ứng';
  }

  @override
  String get kitchAllergyCheckSafeMsg => 'Thực đơn phù hợp với danh sách dị ứng của lớp đang chọn.';

  @override
  String get kitchAllergyCheckFoundMsg => 'Cần điều chỉnh món ăn hoặc đánh dấu khay thay thế cho các bé sau.';

  @override
  String kitchAllergyCheckLine(Object student, Object allergen, Object severity, Object dish, Object day) {
    return '• $student: dị ứng $allergen ($severity) — món \"$dish\" ($day)';
  }

  @override
  String get kitchViewConflictsLabel => 'Xem danh sách xung đột';

  @override
  String get kitchBtnCreateWeeklyMenu => 'Tạo thực đơn tuần mới';

  @override
  String kitchNoMenusForClass(Object className) {
    return 'Lớp $className chưa có thực đơn tuần nào.';
  }

  @override
  String kitchClassAllergyBannerTitle(Object className, Object count) {
    return 'Cảnh báo dị ứng lớp $className ($count học sinh)';
  }

  @override
  String kitchClassAllergyBannerGeneric(Object count) {
    return 'Có $count học sinh cần theo dõi chế độ ăn riêng.';
  }

  @override
  String kitchClassAllergyBannerBlocked(Object allergens) {
    return 'Nhóm dị nguyên cần loại trừ: $allergens.';
  }

  @override
  String get kitchAllergyStudentsListLabel => 'Danh sách học sinh dị ứng';

  @override
  String get kitchStat3StepPassed => 'Đạt 3 bước';

  @override
  String get kitchStatSamples => 'Mẫu lưu';

  @override
  String get kitchStatLocked24h => 'Khóa 24h';

  @override
  String get kitchPartialSafetyTitle => 'Một phần dữ liệu ATTP/kho chưa tải đủ';

  @override
  String kitchPartialLoadListMsg(Object items) {
    return 'Không tải được: $items.';
  }

  @override
  String get kitchKitchenHistoryFullBtn => 'Lịch sử bếp (kiểm thực · mẫu 24h · kho · đối soát)';

  @override
  String get kitchMissingPublishedMenuTitle => 'Thiếu thực đơn công bố trong ngày';

  @override
  String kitchMissingPublishedMenuMsg(Object count) {
    return 'Còn $count lớp chưa có thực đơn công bố cho ngày này.';
  }

  @override
  String get kitchSampleLock24hTitle => 'Khóa hủy mẫu trước 24 giờ';

  @override
  String kitchSampleLock24hMsg(Object count) {
    return 'Hiện có $count mẫu thức ăn đang trong thời hạn lưu mẫu bắt buộc 24 giờ; chỉ có thể niêm phong hoặc gửi xét nghiệm trước thời hạn.';
  }

  @override
  String get kitchSafety3StepHeader => 'Kiểm thực 3 bước theo bữa';

  @override
  String kitchSampleLogHeader(Object count) {
    return 'Sổ lưu mẫu thức ăn 24h ($count)';
  }

  @override
  String get kitchAddSampleAction => '+ Lưu mẫu mới';

  @override
  String get kitchNoFoodSamplesMsg => 'Chưa có mẫu thức ăn nào được ghi nhận.';

  @override
  String get kitchNoPublishedDishesSub => 'Chưa có món trong thực đơn công bố';

  @override
  String get kitchSafetyAll3Done => 'Hoàn tất đủ 3 bước kiểm thực · Sẵn sàng chia suất';

  @override
  String get kitchStep1DoneTitle => 'B1 · Nguyên liệu (Đạt)';

  @override
  String get kitchStep1TodoTitle => 'B1 · Nguyên liệu đầu vào';

  @override
  String get kitchStep1Sub => 'Nguồn gốc, bao bì & cảm quan nguyên liệu tươi mới';

  @override
  String get kitchTagInspect => 'Kiểm tra';

  @override
  String get kitchTagLocked => 'Khóa';

  @override
  String get kitchStep2DoneTitle => 'B2 · Chế biến (Đạt)';

  @override
  String get kitchStep2TodoTitle => 'B2 · Quá trình chế biến';

  @override
  String get kitchStep2Sub => 'Vệ sinh bếp, dụng cụ, tách sống-chín & nhiệt độ nấu';

  @override
  String get kitchTagWaitS1 => 'Chờ B1';

  @override
  String get kitchStep3DoneTitle => 'B3 · Chia suất (Đạt)';

  @override
  String get kitchStep3TodoTitle => 'B3 · Trước khi chia suất & ăn';

  @override
  String get kitchStep3Sub => 'Cảm quan món chín, khử khuẩn khay & đã lưu mẫu 24h';

  @override
  String get kitchTagWaitS2 => 'Chờ B2';

  @override
  String kitchSafetyAllergyConflictTitle(Object count) {
    return '$count xung đột dị ứng cần xử lý trước B3';
  }

  @override
  String kitchSafetyAllergyConflictMsg(Object meal) {
    return 'Kiểm tra thực đơn $meal và ghi nhận món thay thế cho bé dị ứng.';
  }

  @override
  String kitchSampleStoredChip(Object time) {
    return 'Lưu: $time';
  }

  @override
  String get kitchSampleDisposeBtnReady => 'Hủy mẫu sau 24h / Xử lý';

  @override
  String get kitchSampleDisposeBtnLocked => 'Niêm phong / Gửi xét nghiệm (khóa hủy 24h)';

  @override
  String get kitchCheckS1Source => 'Nguồn gốc, hóa đơn & chứng từ nguyên liệu hợp lệ';

  @override
  String get kitchCheckS1Packaging => 'Bao bì nguyên vẹn, còn hạn sử dụng rõ ràng';

  @override
  String get kitchCheckS1Sensory => 'Cảm quan nguyên liệu tươi mới, không mùi lạ';

  @override
  String get kitchCheckS2Kitchen => 'Khu vực chế biến sạch sẽ, sàn khô ráo';

  @override
  String get kitchCheckS2Equipment => 'Dụng cụ, dao thớt vệ sinh đúng quy trình';

  @override
  String get kitchCheckS2Staff => 'Nhân viên bếp đủ bảo hộ, găng tay, tạp dề';

  @override
  String get kitchCheckS2Separated => 'Phân tách nghiêm ngặt thực phẩm sống và chín';

  @override
  String get kitchCheckS2Cooking => 'Kiểm soát nhiệt độ nấu chín kỹ đạt yêu cầu';

  @override
  String get kitchCheckS3Sensory => 'Món ăn chín đều, màu sắc & mùi vị đạt chuẩn';

  @override
  String get kitchCheckS3Utensils => 'Khay, thìa, bát chia suất sạch và đã khử khuẩn';

  @override
  String get kitchStep1FullTitle => 'Bước 1 · Nguyên liệu đầu vào';

  @override
  String get kitchStep2FullTitle => 'Bước 2 · Quá trình chế biến';

  @override
  String get kitchStep3FullTitle => 'Bước 3 · Trước khi chia suất & ăn';

  @override
  String get kitchErrSafetyFailedNoteReq => 'Có mục chưa đạt; bắt buộc nhập ghi chú xử lý';

  @override
  String get kitchStep3SampleReqTitle => 'Điều kiện lưu mẫu trước Bước 3';

  @override
  String get kitchStep3SampleReqMsg =>
      'Hệ thống yêu cầu đã lưu mẫu đủ các món trong thực đơn bữa này trước khi xác nhận đạt Bước 3.';

  @override
  String get kitchFieldSafetyNoteOptional => 'Ghi chú kiểm thực (không bắt buộc)';

  @override
  String get kitchFieldSafetyNoteRequired => 'Ghi chú xử lý mục chưa đạt *';

  @override
  String kitchBtnConfirmStepPass(Object step) {
    return 'Xác nhận đạt Bước $step';
  }

  @override
  String get kitchBtnRecordHeld => 'Ghi nhận tạm giữ (chưa đạt)';

  @override
  String get kitchErrSampleFieldsReq => 'Vui lòng nhập đầy đủ mã mẫu, tên món và tủ bảo quản.';

  @override
  String get kitchErrSampleMinWeight => 'Mẫu đặc tối thiểu 100 g, mẫu lỏng tối thiểu 150 ml.';

  @override
  String get kitchErrSampleTempRange => 'Nhiệt độ tủ lưu mẫu phải trong khoảng 2–8°C.';

  @override
  String get kitchCreateSampleTitle => 'Lưu mẫu thức ăn 24 giờ';

  @override
  String get kitchFieldMealRequired => 'Bữa ăn *';

  @override
  String get kitchFieldSampleCode => 'Mã mẫu *';

  @override
  String get kitchFieldSampleDishName => 'Tên món lưu mẫu *';

  @override
  String get kitchFieldSampleVolume => 'Thể tích (≥150ml)';

  @override
  String get kitchFieldSampleWeight => 'Khối lượng (≥100g)';

  @override
  String get kitchFieldSampleTemp => 'Nhiệt độ (2-8°C)';

  @override
  String get kitchFieldSampleFridge => 'Tủ lưu mẫu *';

  @override
  String get kitchFieldSensoryNote => 'Ghi chú cảm quan';

  @override
  String get kitchBtnSaveSample24h => 'Lưu mẫu 24h';

  @override
  String get kitchErrSampleIncidentReason => 'Vui lòng nhập lý do sự cố khi niêm phong hoặc gửi xét nghiệm.';

  @override
  String kitchDisposeSampleTitle(Object dishName) {
    return 'Xử lý mẫu · $dishName';
  }

  @override
  String kitchDisposeSampleSub(Object code, Object time) {
    return 'Mã $code · Lưu lúc $time';
  }

  @override
  String kitchDisposeSampleLockedBanner(Object remaining) {
    return '$remaining. Hệ thống khóa hủy mẫu thường trước 24 giờ; chỉ cho phép niêm phong kiểm tra hoặc gửi xét nghiệm khi nghi ngờ sự cố ATTP.';
  }

  @override
  String get kitchSampleOptDisposeNormal => 'Hủy thường (sau 24h)';

  @override
  String get kitchSampleOptSeal => 'Niêm phong kiểm tra';

  @override
  String get kitchSampleOptLab => 'Gửi xét nghiệm ATTP';

  @override
  String get kitchFieldSampleDisposeNote => 'Ghi chú hủy mẫu';

  @override
  String get kitchFieldSampleSealReason => 'Lý do sự cố / niêm phong *';

  @override
  String get kitchBtnConfirmDispose24h => 'Xác nhận hủy mẫu sau 24h';

  @override
  String get kitchBtnConfirmUpdateSample => 'Xác nhận cập nhật mẫu';

  @override
  String get kitchStatLots => 'Lô tồn';

  @override
  String get kitchStatAlerts => 'Cảnh báo';

  @override
  String get kitchStatIngredients => 'Nguyên liệu';

  @override
  String get kitchPartialInventoryTitle => 'Một phần dữ liệu kho/ATTP chưa tải đủ';

  @override
  String get kitchBtnImportStock => 'Nhập kho';

  @override
  String get kitchBtnExportFefo => 'Xuất bếp FEFO';

  @override
  String get kitchBtnAddIngredient => '+ Nguyên liệu';

  @override
  String get kitchSearchInventoryHint => 'Tìm nguyên liệu, mã hoặc nhà cung cấp...';

  @override
  String kitchInventoryLotsHeader(Object count) {
    return 'Danh sách lô tồn kho ($count)';
  }

  @override
  String get kitchInvFilterEmptyTitle => 'Không tìm thấy nguyên liệu phù hợp';

  @override
  String get kitchInvFilterEmptyMsg => 'Thử xóa từ khóa hoặc chọn lại bộ lọc kho.';

  @override
  String get kitchInvEmptyTitle => 'Chưa có lô nguyên liệu nào trong kho';

  @override
  String kitchZeroLotLowStockSub(Object current, Object unit, Object min) {
    return 'Còn $current $unit (ngưỡng $min) · Chưa có lô tồn';
  }

  @override
  String get kitchFilterLowStock => 'Sắp hết';

  @override
  String get kitchFilterExpiring => 'Sắp hết hạn';

  @override
  String get kitchFilterExpired => 'Hết hạn';

  @override
  String get kitchKitchenHistoryCardTitle => 'Lịch sử bếp';

  @override
  String get kitchKitchenHistoryCardSub =>
      'Tra cứu phiếu xuất/nhập kho, sổ kiểm thực 3 bước, mẫu lưu 24h & đối soát ngày';

  @override
  String kitchAlertExpiredLots(Object count) {
    return '$count lô hết hạn';
  }

  @override
  String kitchAlertExpiringLots(Object count) {
    return '$count lô cận date';
  }

  @override
  String kitchAlertLowStockCount(Object count) {
    return '$count nguyên liệu tồn thấp';
  }

  @override
  String kitchAlertLowStockBullet(Object name, Object current, Object unit, Object min) {
    return '• $name: còn $current $unit (ngưỡng $min)';
  }

  @override
  String kitchFefoAlertsTitle(Object count) {
    return 'Cảnh báo kho FEFO ($count)';
  }

  @override
  String get kitchViewLowStockLabel => 'Xem nguyên liệu tồn thấp';

  @override
  String kitchLotBatchExpiry(Object batch, Object expiry) {
    return 'Lô $batch · HSD: $expiry';
  }

  @override
  String kitchLotStockQty(Object qty, Object unit) {
    return 'Tồn kho: $qty $unit';
  }

  @override
  String kitchLotSupplierSuffix(Object supplier) {
    return ' · NCC: $supplier';
  }

  @override
  String get kitchBtnReturnLot => 'Hoàn trả kho';

  @override
  String get kitchBtnDisposeLot => 'Hủy lô';

  @override
  String kitchStdUnitColon(Object unit) {
    return 'ĐVT chuẩn: $unit';
  }

  @override
  String kitchCurrentStockChip(Object qty, Object unit) {
    return 'Tồn hiện tại: $qty $unit';
  }

  @override
  String kitchMinStockChip(Object qty, Object unit) {
    return 'Ngưỡng cảnh báo: $qty $unit';
  }

  @override
  String kitchUnitMismatchDetailMsg(Object count, Object unit) {
    return 'Có $count lô có đơn vị tính khác với ĐVT chuẩn ($unit). Tổng tồn ở trên chỉ cộng các lô cùng đơn vị.';
  }

  @override
  String kitchIngredientLotsHeader(Object count) {
    return 'Các lô hàng trong kho ($count)';
  }

  @override
  String get kitchIngredientNoLotsMsg => 'Hiện không có lô hàng tồn kho nào (không hiển thị hạn sử dụng giả định).';

  @override
  String kitchRecentTxHeader(Object count) {
    return 'Giao dịch kho gần đây ($count)';
  }

  @override
  String get kitchNoRecentTxMsg => 'Chưa có giao dịch gần đây cho nguyên liệu này.';

  @override
  String kitchLotDetailSub(Object expiry, Object qty, Object unit) {
    return 'HSD: $expiry · Tồn: $qty $unit';
  }

  @override
  String kitchUnitPriceChip(Object price) {
    return 'Đơn giá: $price';
  }

  @override
  String kitchLocationChip(Object location) {
    return 'Vị trí: $location';
  }

  @override
  String kitchUpdatedAtColon(Object time) {
    return 'Cập nhật: $time';
  }

  @override
  String get kitchErrIngredientNameReq => 'Vui lòng nhập tên nguyên liệu';

  @override
  String get kitchCreateIngredientTitle => 'Thêm nguyên liệu mới';

  @override
  String get kitchFieldIngredientName => 'Tên nguyên liệu *';

  @override
  String get kitchFieldIngredientCat => 'Nhóm nguyên liệu';

  @override
  String get kitchFieldMinStockAlert => 'Cảnh báo tồn thấp';

  @override
  String get kitchFieldDescSpec => 'Mô tả / quy cách';

  @override
  String get kitchBtnSaveIngredient => 'Lưu nguyên liệu';

  @override
  String get kitchErrImportInvalid => 'Vui lòng chọn nguyên liệu, số lượng > 0, nhà cung cấp và vị trí bảo quản.';

  @override
  String get kitchImportTitle => 'Nhập kho nguyên liệu';

  @override
  String get kitchFieldIngredientReq => 'Nguyên liệu *';

  @override
  String get kitchFieldImportQty => 'Số lượng nhập *';

  @override
  String kitchExpiryDateColon(Object date) {
    return 'Hạn sử dụng: $date';
  }

  @override
  String get kitchFieldSelectSupplier => 'Chọn NCC có sẵn';

  @override
  String get kitchDropdownEnterSupplierBelow => '— Nhập tên NCC bên dưới —';

  @override
  String get kitchFieldSupplierNameReq => 'Tên nhà cung cấp *';

  @override
  String get kitchFieldStorageLocReq => 'Vị trí bảo quản *';

  @override
  String get kitchFieldBatchOptional => 'Số lô (để trống hệ thống tự sinh)';

  @override
  String get kitchBtnConfirmImport => 'Xác nhận nhập kho';

  @override
  String get kitchErrExportInvalid => 'Vui lòng chọn nguyên liệu và số lượng xuất lớn hơn 0.';

  @override
  String get kitchExportTitle => 'Xuất bếp theo FEFO';

  @override
  String get kitchExportSubtitle => 'Hệ thống tự động ưu tiên trừ các lô còn hạn có ngày hết hạn sớm nhất.';

  @override
  String get kitchFieldExportIngredient => 'Nguyên liệu xuất *';

  @override
  String kitchExportAvailLine(Object unit, Object qty) {
    return 'Đơn vị tính: $unit · Tồn khả dụng: $qty $unit';
  }

  @override
  String get kitchFieldExportQty => 'Số lượng xuất *';

  @override
  String kitchFieldExportQtyUnit(Object unit) {
    return 'Số lượng xuất ($unit) *';
  }

  @override
  String get kitchFieldMeal => 'Bữa ăn';

  @override
  String get kitchMealGeneralAllDay => 'Chung cả ngày';

  @override
  String get kitchFieldExportReason => 'Lý do xuất kho';

  @override
  String get kitchBtnConfirmExportFefo => 'Xác nhận xuất FEFO';

  @override
  String get kitchErrReturnSourceReq => 'Cần chọn phiếu xuất nguồn hợp lệ của lô hàng này.';

  @override
  String get kitchErrReturnRawSafeReq => 'Chỉ hoàn trả nguyên liệu chưa chế biến, còn nguyên trạng và ATTP.';

  @override
  String get kitchErrReturnQtyPositive => 'Số lượng hoàn trả phải lớn hơn 0.';

  @override
  String kitchReturnLotTitle(Object name) {
    return 'Hoàn trả về lô · $name';
  }

  @override
  String kitchReturnLotSub(Object batch, Object qty, Object unit) {
    return 'Lô $batch · Còn $qty $unit';
  }

  @override
  String kitchReturnNoSourceTx(Object batch) {
    return 'Chưa tìm thấy phiếu xuất FEFO gần đây thuộc lô $batch để đối chiếu hoàn trả.';
  }

  @override
  String get kitchFieldSourceExportTx => 'Phiếu xuất nguồn *';

  @override
  String kitchExportTxOption(Object time, Object qty, Object unit) {
    return '$time · Xuất $qty $unit';
  }

  @override
  String get kitchFieldReturnQty => 'Số lượng hoàn trả *';

  @override
  String get kitchCheckReturnRawSafe => 'Xác nhận nguyên liệu chưa chế biến, còn nguyên trạng và bảo đảm ATTP';

  @override
  String get kitchFieldReturnReason => 'Lý do hoàn trả';

  @override
  String get kitchBtnConfirmReturn => 'Xác nhận hoàn trả';

  @override
  String kitchDisposeLotConfirmTitle(Object batch) {
    return 'Hủy lô $batch?';
  }

  @override
  String get kitchFieldDisposeReasonReq => 'Lý do xử lý hàng hết hạn / hư hỏng *';

  @override
  String kitchDisposeLotConfirmMsg(Object name, Object qty, Object unit) {
    return '$name · Tồn hiện tại: $qty $unit';
  }

  @override
  String get kitchBtnConfirmDisposeLot => 'Xác nhận hủy lô';

  @override
  String get kitchHistorySheetTitle => 'Lịch sử bếp (chỉ đọc)';

  @override
  String get kitchHistorySheetSub =>
      'Tra cứu phiếu xuất/nhập kho, sổ kiểm thực 3 bước, sổ mẫu lưu 24h và đối soát ngày.';

  @override
  String get kitchFilterExportShort => 'Xuất bếp';

  @override
  String get kitchFilterReturnShort => 'Hoàn trả';

  @override
  String get kitchFromDate => 'Từ ngày';

  @override
  String kitchFromDateValue(Object date) {
    return 'Từ $date';
  }

  @override
  String get kitchToDate => 'Đến ngày';

  @override
  String kitchToDateValue(Object date) {
    return 'Đến $date';
  }

  @override
  String get kitchClearDates => 'Xóa ngày';

  @override
  String get kitchHistoryTxFilterEmptyTitle => 'Không có giao dịch kho phù hợp bộ lọc';

  @override
  String get kitchHistoryTxFilterEmptyMsg => 'Thử xóa loại phiếu hoặc khoảng ngày để xem toàn bộ lịch sử.';

  @override
  String get kitchHistoryTxEmptyTitle => 'Chưa có giao dịch kho nào';

  @override
  String get kitchHistoryTxEmptyMsg => 'Các phiếu nhập, xuất FEFO, hoàn trả và hủy lô sẽ hiển thị tại đây.';

  @override
  String get kitchHistoryInspEmpty => 'Chưa có lịch sử sổ kiểm thực 3 bước';

  @override
  String kitchInspectorColon(Object name) {
    return 'Người kiểm: $name';
  }

  @override
  String kitchStepShort(Object step) {
    return 'B$step';
  }

  @override
  String kitchStepChipPass(Object code) {
    return '$code: Đạt';
  }

  @override
  String kitchStepChipFail(Object code) {
    return '$code: Chưa đạt';
  }

  @override
  String kitchStepChipNone(Object code) {
    return '$code: —';
  }

  @override
  String get kitchHistorySampleEmpty => 'Chưa có lịch sử mẫu lưu 24h';

  @override
  String kitchByPerson(Object name) {
    return 'Bởi $name';
  }

  @override
  String kitchDisposedAtColon(Object time) {
    return 'Hủy/xử lý: $time';
  }

  @override
  String get kitchHistoryRecEmpty => 'Chưa có dữ liệu đối soát cho ngày này';

  @override
  String kitchHistoryRecClosedTitle(Object date) {
    return 'Đã chốt sổ ngày $date';
  }

  @override
  String kitchAtTimePrefix(Object time) {
    return 'Lúc $time · ';
  }

  @override
  String kitchHistoryRecClosedCounts(Object leftover, Object disposed) {
    return 'Còn lại: $leftover · Hủy: $disposed';
  }

  @override
  String kitchKitchenRequestsHeader(Object count) {
    return 'Đề xuất nhà bếp ($count)';
  }

  @override
  String get kitchAddRequestAction => '+ Tạo đề xuất';

  @override
  String get kitchNoKitchenRequestsMsg => 'Chưa có phiếu đề xuất nhà bếp.';

  @override
  String kitchProcurementRequestsHeader(Object count) {
    return 'Đề xuất mua sắm ($count)';
  }

  @override
  String get kitchAddProcurementAction => '+ Đề xuất mua';

  @override
  String get kitchNoProcurementMsg => 'Chưa có đề xuất mua sắm tập trung.';

  @override
  String kitchSuppliersHeader(Object count) {
    return 'Nhà cung cấp ($count)';
  }

  @override
  String get kitchAddSupplierAction => '+ Thêm NCC';

  @override
  String get kitchNoSuppliersMsg => 'Chưa có danh sách nhà cung cấp.';

  @override
  String kitchEquipmentsHeader(Object count) {
    return 'Thiết bị nhà bếp ($count)';
  }

  @override
  String get kitchAddEquipmentAction => '+ Thêm thiết bị';

  @override
  String get kitchNoEquipmentsMsg => 'Chưa có thiết bị nhà bếp được khai báo.';

  @override
  String kitchResponseColon(Object note) {
    return 'Phản hồi: $note';
  }

  @override
  String kitchProcurementEstSub(Object reason, Object cost) {
    return '$reason · Dự kiến $cost';
  }

  @override
  String kitchEquipmentSub(Object category, Object location, Object count) {
    return '$category · $location · $count lần bảo dưỡng';
  }

  @override
  String get kitchBtnLogMaintenance => 'Ghi nhật ký bảo dưỡng';

  @override
  String get kitchErrKitchenReqFields => 'Vui lòng nhập đầy đủ mã phiếu, tiêu đề và thông tin hạng mục.';

  @override
  String get kitchCreateKitchenReqTitle => 'Tạo phiếu đề xuất nhà bếp';

  @override
  String get kitchFieldRequestCode => 'Mã phiếu *';

  @override
  String get kitchFieldRequestTitle => 'Tiêu đề đề xuất *';

  @override
  String get kitchFieldRequestType => 'Loại đề xuất';

  @override
  String get kitchReqTypeIngredient => 'Mua thực phẩm';

  @override
  String get kitchReqTypeEqRepair => 'Sửa thiết bị';

  @override
  String get kitchReqTypeBuyEquipShort => 'Mua thiết bị';

  @override
  String get kitchReqTypeSpecialDietShort => 'Chế độ ăn riêng';

  @override
  String get kitchReqTypeCleaning => 'Vật tư vệ sinh';

  @override
  String get kitchFieldPriority => 'Mức ưu tiên';

  @override
  String get kitchPriorityLow => 'Thấp';

  @override
  String get kitchPriorityNormal => 'Bình thường';

  @override
  String get kitchPriorityHigh => 'Cao';

  @override
  String get kitchPriorityUrgent => 'Khẩn cấp';

  @override
  String get kitchFieldItemNameReq => 'Tên hạng mục *';

  @override
  String get kitchFieldEstCostVnd => 'Dự kiến (₫)';

  @override
  String get kitchBtnSendKitchenReq => 'Gửi đề xuất bếp';

  @override
  String get kitchErrProcurementFields => 'Vui lòng nhập tên mặt hàng, số lượng > 0 và lý do mua sắm.';

  @override
  String get kitchCreateProcurementTitle => 'Đề xuất mua sắm chung';

  @override
  String get kitchFieldCatalogOptional => 'Chọn từ danh mục vật tư (tùy chọn)';

  @override
  String get kitchDropdownManualItem => '— Nhập tay mặt hàng —';

  @override
  String get kitchFieldCategory => 'Danh mục';

  @override
  String get kitchProcCatFood => 'Thực phẩm';

  @override
  String get kitchProcCatEquip => 'Thiết bị';

  @override
  String get kitchProcCatOther => 'Vật tư khác';

  @override
  String get kitchFieldUrgency => 'Độ khẩn';

  @override
  String get kitchUrgencyUrgent => 'Gấp';

  @override
  String get kitchUrgencyCritical => 'Rất khẩn';

  @override
  String get kitchFieldProcItemNameReq => 'Tên mặt hàng *';

  @override
  String get kitchFieldProcReasonReq => 'Lý do đề xuất mua sắm *';

  @override
  String get kitchBtnSendProcurement => 'Gửi đề xuất mua sắm';

  @override
  String get kitchErrSupplierFields => 'Vui lòng nhập đầy đủ tên, mã NCC và số điện thoại.';

  @override
  String get kitchCreateSupplierTitle => 'Thêm nhà cung cấp mới';

  @override
  String get kitchFieldSupplierCodeReq => 'Mã NCC *';

  @override
  String get kitchFieldPhoneReq => 'Số điện thoại *';

  @override
  String get kitchFieldContactPerson => 'Người liên hệ';

  @override
  String get kitchFieldAddress => 'Địa chỉ';

  @override
  String get kitchBtnSaveSupplier => 'Lưu nhà cung cấp';

  @override
  String get kitchErrEquipmentFields => 'Vui lòng nhập tên và mã thiết bị.';

  @override
  String get kitchCreateEquipmentTitle => 'Thêm thiết bị nhà bếp';

  @override
  String get kitchFieldEquipNameReq => 'Tên thiết bị *';

  @override
  String get kitchFieldEquipCodeReq => 'Mã thiết bị *';

  @override
  String get kitchFieldEquipCat => 'Nhóm thiết bị';

  @override
  String get kitchFieldCondition => 'Tình trạng';

  @override
  String get kitchFieldEquipLocation => 'Vị trí đặt thiết bị';

  @override
  String get kitchBtnSaveEquipment => 'Lưu thiết bị';

  @override
  String get kitchErrMaintDescReq => 'Vui lòng mô tả nội dung bảo dưỡng/sửa chữa.';

  @override
  String kitchMaintenanceTitle(Object name) {
    return 'Bảo dưỡng · $name';
  }

  @override
  String get kitchFieldMaintDescReq => 'Nội dung bảo dưỡng / kiểm tra *';

  @override
  String get kitchFieldCostVnd => 'Chi phí (₫)';

  @override
  String get kitchFieldTechnician => 'Kỹ thuật viên / Đơn vị';

  @override
  String get kitchFieldConditionAfter => 'Tình trạng sau bảo dưỡng';

  @override
  String get kitchFieldExtraNote => 'Ghi chú thêm';

  @override
  String get kitchBtnSaveMaintenance => 'Lưu nhật ký bảo dưỡng';

  @override
  String get kitchRecNoteMin5Error =>
      'Vui lòng nhập ghi chú giải trình tối thiểu 5 ký tự khi có chênh lệch hoặc cảnh báo.';

  @override
  String kitchRecWarningsTitle(int count) {
    return 'Cảnh báo đối soát ($count)';
  }

  @override
  String kitchRecSkippedClassesHint(int count) {
    return 'Bỏ qua $count lớp chưa có thực đơn công bố hôm nay';
  }

  @override
  String kitchAllergyTraysBadge(int count) {
    return '$count khay thay thế dị ứng';
  }

  @override
  String kitchExcludedServingsBadge(int count) {
    return '$count suất mang cơm riêng';
  }

  @override
  String get leaveRequestsTitle => 'Đơn xin nghỉ';

  @override
  String get leaveRequestsTeacherTitle => 'Đơn nghỉ của lớp';

  @override
  String get leaveRequestsNewTitle => 'Gửi đơn xin nghỉ';

  @override
  String get leaveRequestsNewAction => 'Tạo đơn mới';

  @override
  String get leaveRequestsEmptyTitle => 'Chưa có đơn xin nghỉ';

  @override
  String get leaveRequestsEmptyParentMessage => 'Gửi đơn khi bé cần nghỉ học.';

  @override
  String get leaveRequestsEmptyTeacherMessage => 'Không có đơn phù hợp.';

  @override
  String leaveRequestsForChild(String name) {
    return 'Xin nghỉ cho bé $name';
  }

  @override
  String get leaveRequestsStartDate => 'Từ ngày';

  @override
  String get leaveRequestsEndDate => 'Đến ngày';

  @override
  String leaveRequestsDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get leaveRequestsReason => 'Lý do xin nghỉ';

  @override
  String get leaveRequestsReasonError => 'Lý do cần từ 5 đến 500 ký tự';

  @override
  String get leaveRequestsDateOrderError => 'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu';

  @override
  String get leaveRequestsNoSchoolDayError => 'Cần ít nhất một ngày học (Thứ Hai – Thứ Sáu)';

  @override
  String get leaveRequestsSubmit => 'Gửi đơn xin nghỉ';

  @override
  String get leaveRequestsSubmitted => 'Đã gửi đơn xin nghỉ tới nhà trường.';

  @override
  String leaveRequestsRequester(String name) {
    return 'Người gửi: $name';
  }

  @override
  String get leaveRequestsReviewSection => 'Phản hồi';

  @override
  String leaveRequestsReviewer(String name) {
    return 'Người duyệt: $name';
  }

  @override
  String get leaveRequestsFilterAll => 'Tất cả';

  @override
  String get leaveRequestsTeacherReadOnlyHint => 'Giáo viên theo dõi lịch nghỉ. Ban giám hiệu duyệt đơn.';

  @override
  String get leaveRequestsMaxDaysError => 'Đơn xin nghỉ tối đa 60 ngày học.';

  @override
  String get leaveRequestsHeroEyebrow => 'Xin nghỉ phép';

  @override
  String get leaveRequestsHeroTitle => 'Đơn xin nghỉ của bé';

  @override
  String get leaveRequestsHeroSubtitle => 'Gửi trước 08:00 để trường kịp sắp xếp';

  @override
  String get leaveRequestsCutoffTitle => 'Giờ nhận đơn';

  @override
  String get leaveRequestsCutoffMessage => 'Đơn gửi trước 08:00 cập nhật vào điểm danh và suất ăn sau khi được duyệt.';

  @override
  String get leaveRequestsStatTotal => 'Tổng đơn';

  @override
  String get leaveRequestsSubmittedHeader => 'Đơn đã gửi';

  @override
  String get leaveRequestsEmptyFilterTitle => 'Không có đơn phù hợp bộ lọc';

  @override
  String get leaveRequestsEmptyFilterMessage => 'Chọn trạng thái khác hoặc xóa bộ lọc để xem mọi đơn.';

  @override
  String get rdLeaveFilterCancelled => 'Đã hủy';

  @override
  String get rdLeaveStatusCancelled => 'Đã hủy';

  @override
  String get rdLeaveFilterAllMonths => 'Tất cả tháng';

  @override
  String get rdLeaveCancelBtn => 'Hủy đơn nghỉ';

  @override
  String get rdLeaveCancelConfirmTitle => 'Xác nhận hủy đơn xin nghỉ';

  @override
  String rdLeaveCancelConfirmBody(String studentName, String dateRange, String reason) {
    return 'Hủy đơn xin nghỉ của bé $studentName ($dateRange)?\nLý do: $reason';
  }

  @override
  String get rdLeaveCancelSuccess => 'Đã hủy đơn xin nghỉ học.';

  @override
  String get rdLeaveCancelNotOpenYet => 'Ứng dụng chưa mở chức năng hủy đơn. Vui lòng liên hệ giáo viên lớp.';

  @override
  String get rdLeaveCancelNoLongerAllowed => 'Đơn đã được xử lý, không thể hủy.';

  @override
  String rdLeaveTeacherAttStatus(String status) {
    return 'Điểm danh trong ngày: $status';
  }

  @override
  String get rdLeaveTeacherOpenAttBtn => 'Mở điểm danh lớp';

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get notificationsFilterAll => 'Tất cả';

  @override
  String get notificationsFilterUnread => 'Chưa đọc';

  @override
  String get notificationsMarkAllRead => 'Đọc tất cả';

  @override
  String get notificationsAllMarkedRead => 'Đã đánh dấu tất cả là đã đọc.';

  @override
  String get notificationsEmptyTitle => 'Chưa có thông báo';

  @override
  String get notificationsEmptyUnreadTitle => 'Đã đọc hết thông báo';

  @override
  String get notificationsEmptyMessage => 'Thông báo của trường và lớp sẽ hiện ở đây.';

  @override
  String get notificationsDetailTitle => 'Chi tiết thông báo';

  @override
  String get pushBannerTitle => 'Bật thông báo đẩy ngoài màn hình';

  @override
  String get pushBannerBody =>
      'Nhận ngay tin nhắn từ giáo viên/phụ huynh và thông báo đón trả của bé trên thanh trạng thái và màn hình khóa.';

  @override
  String get pushBannerAllowAction => 'Cho phép thông báo';

  @override
  String get pushBannerLaterAction => 'Để sau';

  @override
  String get pushBannerDeniedTitle => 'Thông báo hệ thống đang tắt';

  @override
  String get pushBannerDeniedBody => 'Mở Cài đặt thông báo của thiết bị để bật lại chuông báo tin nhắn và đón trả trẻ.';

  @override
  String get pushOpenSettingsAction => 'Mở cài đặt máy';

  @override
  String get pushGrantedToast => 'Đã bật thông báo đẩy ngoài màn hình.';

  @override
  String get nutritionTitle => 'Thực đơn tuần';

  @override
  String nutritionWeekLabel(int week) {
    return 'Tuần $week';
  }

  @override
  String nutritionDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get nutritionEmptyTitle => 'Chưa có thực đơn';

  @override
  String get nutritionEmptyMessage => 'Lớp chưa có thực đơn công bố.';

  @override
  String get nutritionEmptyDays => 'Chưa có món ăn theo ngày.';

  @override
  String nutritionCalories(int calories) {
    return '$calories kcal';
  }

  @override
  String get nutritionMealBreakfast => 'Bữa sáng';

  @override
  String get nutritionMealMorningSnack => 'Bữa phụ sáng';

  @override
  String get nutritionMealLunch => 'Bữa trưa';

  @override
  String get nutritionMealAfternoonSnack => 'Bữa xế chiều';

  @override
  String get nutritionMealDinner => 'Bữa tối';

  @override
  String get nutritionLunchMain => 'Món mặn';

  @override
  String get nutritionLunchStirFry => 'Món xào';

  @override
  String get nutritionLunchSoup => 'Canh';

  @override
  String get nutritionLunchDessert => 'Tráng miệng';

  @override
  String get nutritionDayMonday => 'Thứ Hai';

  @override
  String get nutritionDayTuesday => 'Thứ Ba';

  @override
  String get nutritionDayWednesday => 'Thứ Tư';

  @override
  String get nutritionDayThursday => 'Thứ Năm';

  @override
  String get nutritionDayFriday => 'Thứ Sáu';

  @override
  String get nutritionDaySaturday => 'Thứ Bảy';

  @override
  String get nutritionDietStandard => 'Tiêu chuẩn';

  @override
  String get nutritionDietAllergyAdjusted => 'Điều chỉnh dị ứng';

  @override
  String get nutritionDietMedical => 'Chế độ y tế';

  @override
  String get nutritionDietCustom => 'Tùy chỉnh';

  @override
  String get nutritionDietaryAlertsTitle => 'Dị ứng';

  @override
  String nutritionDietaryAlertsCount(int count) {
    return '$count trẻ cần lưu ý';
  }

  @override
  String get nutritionDietaryAlertsNone => 'Chưa ghi nhận dị ứng hoặc chế độ ăn y tế.';

  @override
  String get nutritionBlockedAllergens => 'Cần tránh';

  @override
  String get nutritionMedicalReviewBadge => 'Cần lưu ý y tế';

  @override
  String get nutritionSeverityMild => 'Nhẹ';

  @override
  String get nutritionSeverityModerate => 'Trung bình';

  @override
  String get nutritionSeveritySevere => 'Nặng';

  @override
  String get nutritionSeverityAnaphylaxis => 'Sốc phản vệ';

  @override
  String get nutritionStatusPublished => 'Đã công bố';

  @override
  String get nutritionStatusDraft => 'Bản nháp';

  @override
  String get nutritionStatusPendingApproval => 'Chờ duyệt';

  @override
  String get nutritionStatusArchived => 'Đã lưu trữ';

  @override
  String get nutritionServingTitle => 'Suất ăn lớp';

  @override
  String nutritionServingPlanned(int count) {
    return 'Dự kiến: $count suất';
  }

  @override
  String nutritionServingCooked(int count) {
    return 'Bếp đã nấu: $count suất';
  }

  @override
  String nutritionServingDelivered(int count) {
    return 'Bếp đã giao: $count suất';
  }

  @override
  String nutritionServingReceived(int count) {
    return 'Lớp đã nhận: $count suất';
  }

  @override
  String get nutritionServingWaitingKitchen => 'Bếp chưa giao suất ăn cho lớp hôm nay.';

  @override
  String get nutritionServingReadyConfirm => 'Bếp đã giao, chờ giáo viên xác nhận.';

  @override
  String get nutritionServingConfirmedBadge => 'Đã nhận suất';

  @override
  String get nutritionServingConfirmAction => 'Xác nhận đã nhận';

  @override
  String get nutritionServingCountLabel => 'Số suất thực nhận';

  @override
  String nutritionServingCountInvalid(int max) {
    return 'Nhập số nguyên từ 0 đến $max suất bếp đã giao';
  }

  @override
  String get nutritionServingNoteLabel => 'Bắt buộc ghi chú nếu lệch suất';

  @override
  String get nutritionServingNoteRequired => 'Nêu lý do nếu số suất nhận khác số bếp giao.';

  @override
  String get nutritionServingConfirmSuccess => 'Đã xác nhận số suất ăn.';

  @override
  String get nutritionServingTodayOnly => 'Chỉ xác nhận nhận suất cho ngày hôm nay.';

  @override
  String get nutritionAlertsRefreshErrorTitle => 'Không cập nhật được cảnh báo dị ứng';

  @override
  String nutritionAlertsRefreshErrorMessage(String reason) {
    return '$reason. Dữ liệu cũ. Tải lại trước khi chia suất.';
  }

  @override
  String get nutritionAllergyAlertTitle => 'Cảnh báo dị ứng thực phẩm';

  @override
  String get nutritionSpecialDietTitle => 'Chế độ ăn điều chỉnh riêng';

  @override
  String get nutritionAllergyNoteTitle => 'Lưu ý dị ứng & khẩu phần';

  @override
  String nutritionAllergensExcludedMessage(String allergens) {
    return 'Bếp đã ghi nhận loại trừ: $allergens khỏi khẩu phần của bé.';
  }

  @override
  String get nutritionSpecialDietMessage => 'Thực đơn đã được điều chỉnh phù hợp chế độ dinh dưỡng/dị ứng của lớp.';

  @override
  String get nutritionNewAllergyHint => 'Nếu bé có dị ứng mới, hãy cập nhật Sức khỏe hoặc nhắn giáo viên.';

  @override
  String get rdNutrAllDays => 'Cả tuần';

  @override
  String get rdNutrTodayBadge => 'Hôm nay';

  @override
  String get rdNutrDayNoDishes => 'Ngày này không có món ăn trong thực đơn.';

  @override
  String get rdNutrMenuUnpublishedTitle => 'Thực đơn tuần chưa được công bố';

  @override
  String get rdNutrMenuUnpublishedSub => 'Nhà trường đang hoàn thiện và duyệt thực đơn cho tuần này.';

  @override
  String rdNutrChildAllergyChip(String allergens) {
    return 'Lưu ý dị ứng của bé: $allergens';
  }

  @override
  String get rdNutrClassDayDetailBtn => 'Chi tiết bữa ăn & suất lớp';

  @override
  String rdNutrClassDayDetailTitle(String dayLabel) {
    return 'Chi tiết bữa ăn lớp — $dayLabel';
  }

  @override
  String rdNutrPlannedServings(String count) {
    return 'Theo sĩ số: $count suất';
  }

  @override
  String rdNutrAffectedStudents(String names) {
    return 'Bé cần lưu ý dị ứng: $names';
  }

  @override
  String get rdNutrServingStatusNone => 'Bếp chưa cập nhật số suất giao cho ngày này.';

  @override
  String get rdNutrReceiptPreviewTitle => 'Kiểm tra số suất nhận';

  @override
  String rdNutrReceiptPreviewBody(String className, String dateLabel, String delivered, String received) {
    return 'Lớp: $className\nNgày: $dateLabel\nSuất bếp giao: $delivered\nSuất lớp xác nhận nhận: $received';
  }

  @override
  String get rdNutrServingHistoryTitle => 'Lịch sử giao nhận suất ăn';

  @override
  String get rdNutrServingHistoryEmpty => 'Ngày này chưa có giao nhận.';

  @override
  String rdNutrHistoryCooked(String count) {
    return 'Bếp đã nấu: $count suất';
  }

  @override
  String rdNutrHistoryDelivered(String count) {
    return 'Bếp đã giao: $count suất';
  }

  @override
  String rdNutrHistoryReceived(String count) {
    return 'Lớp đã nhận: $count suất';
  }

  @override
  String nutritionKitchenReplacement(String dish) {
    return 'Phương án Bếp: $dish';
  }

  @override
  String get nutritionBringOwnMealNotice => 'Bé mang suất ăn riêng từ gia đình (đã loại trừ khỏi suất bếp tiêu chuẩn).';

  @override
  String get parentHomeNotificationsTooltip => 'Thông báo';

  @override
  String parentHomeUnreadCount(int count) {
    return '$count thông báo chưa đọc';
  }

  @override
  String get parentHomeAttendanceTitle => 'Điểm danh hôm nay';

  @override
  String parentHomeCheckIn(String time) {
    return 'Giờ đến: $time';
  }

  @override
  String parentHomeCheckOut(String time) {
    return 'Giờ về: $time';
  }

  @override
  String get parentHomeAttendanceEmpty => 'Hôm nay chưa có điểm danh.';

  @override
  String get parentHomeCareTitle => 'Sổ chăm sóc hôm nay';

  @override
  String get parentHomeCareEmpty => 'Hôm nay chưa có sổ chăm sóc.';

  @override
  String get parentHomeCareActivities => 'Hoạt động';

  @override
  String get parentHomeCareMeals => 'Bữa ăn';

  @override
  String get parentHomeCareSleep => 'Giấc ngủ';

  @override
  String get parentHomeCareHealth => 'Sức khỏe';

  @override
  String get parentHomeCarePrivateNote => 'Lưu ý riêng cho bé';

  @override
  String get parentHomeMenuTitle => 'Thực đơn hôm nay';

  @override
  String get parentHomeMenuEmpty => 'Hôm nay chưa có thực đơn.';

  @override
  String get parentHomeMenuBreakfast => 'Sáng';

  @override
  String get parentHomeMenuLunch => 'Trưa';

  @override
  String get parentHomeMenuSnack => 'Xế';

  @override
  String parentHomeMenuCalories(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get parentHomeTuitionTitle => 'Học phí cần đóng';

  @override
  String get parentHomeTuitionAllPaid => 'Đã hoàn tất học phí';

  @override
  String get parentHomeTuitionEmpty => 'Chưa có hóa đơn học phí.';

  @override
  String parentHomeTuitionUnpaidCount(int count) {
    return '$count hóa đơn chưa hoàn tất';
  }

  @override
  String parentHomeTuitionNearestDue(String date) {
    return 'Hạn gần nhất: $date';
  }

  @override
  String get parentHomeAnnouncementsTitle => 'Thông báo lớp mới';

  @override
  String get parentHomeAnnouncementsEmpty => 'Chưa có thông báo lớp mới.';

  @override
  String get parentHomeQuickAccessTitle => 'Truy cập nhanh';

  @override
  String get parentHomeQuickLeave => 'Xin nghỉ';

  @override
  String get parentHomeQuickAttendance => 'Điểm danh';

  @override
  String get parentHomeQuickCare => 'Sổ chăm sóc';

  @override
  String get parentHomeQuickPickups => 'Đón trẻ';

  @override
  String get parentHomeQuickMenu => 'Thực đơn';

  @override
  String get parentHomeQuickTuition => 'Học phí';

  @override
  String get parentHomeQuickHealth => 'Sức khỏe';

  @override
  String get parentHomeQuickFeedback => 'Góp ý';

  @override
  String get parentHomeChatTooltip => 'Tin nhắn';

  @override
  String get parentHomeTodayTitle => 'Hôm nay của bé';

  @override
  String get parentHomeSeeDetail => 'Xem chi tiết';

  @override
  String get parentHomeArrivedLabel => 'Đến trường';

  @override
  String get parentHomeMealsShort => 'Ăn uống';

  @override
  String get parentHomeSleepShort => 'Giấc ngủ';

  @override
  String get parentHomeActivityShort => 'Hoạt động';

  @override
  String get parentHomeNotYetShort => 'Chưa ghi';

  @override
  String get parentHomeExploreBannerLine1 => 'Cùng bé khám phá';

  @override
  String get parentHomeExploreBannerLine2 => 'mỗi ngày tại Kindexa';

  @override
  String get parentHomeUnverifiedBadge => 'Chưa xác minh';

  @override
  String get parentHomeUnverifiedAttendanceTitle => 'Chưa xác minh trạng thái điểm danh';

  @override
  String get parentHomeUnverifiedAttendanceBody => 'Không tải được điểm danh. Vui lòng thử lại.';

  @override
  String get parentHomeUnverifiedCareBody => 'Không tải được nhật ký. Vui lòng thử lại.';

  @override
  String get parentHomeLoadErrorBadge => 'Lỗi tải dữ liệu';

  @override
  String get parentHomeQuickProfile => 'Hồ sơ bé';

  @override
  String get parentHomeQuickHealthGrowth => 'Y tế & Cân đo';

  @override
  String get parentHomeQuickSchoolFeedback => 'Góp ý trường';

  @override
  String get rdParentQuickMessages => 'Tin nhắn';

  @override
  String get parentHomeMenuDinner => 'Tối';

  @override
  String get personalProfileTitle => 'Hồ sơ cá nhân';

  @override
  String get personalProfileEditAction => 'Chỉnh sửa hồ sơ';

  @override
  String get personalProfileEditTitle => 'Sửa hồ sơ cá nhân';

  @override
  String get personalProfileSaveSuccess => 'Đã lưu cập nhật hồ sơ cá nhân.';

  @override
  String get personalProfileSectionBasic => 'Thông tin cá nhân';

  @override
  String get personalProfileSectionFamily => 'Gia đình & liên hệ khẩn cấp';

  @override
  String get personalProfileSectionWork => 'Công tác & hợp đồng';

  @override
  String get personalProfileSectionLegal => 'Giấy tờ pháp lý & bảo hiểm';

  @override
  String get personalProfileSectionBank => 'Ngân hàng và lương';

  @override
  String get personalProfileSectionClasses => 'Lớp phụ trách';

  @override
  String get personalProfileSectionChildren => 'Con đang theo học';

  @override
  String get personalProfileFullName => 'Họ và tên';

  @override
  String get personalProfileGender => 'Giới tính';

  @override
  String get personalProfileGenderMale => 'Nam';

  @override
  String get personalProfileGenderFemale => 'Nữ';

  @override
  String get personalProfileGenderOther => 'Khác';

  @override
  String get personalProfileBirthDate => 'Ngày sinh';

  @override
  String get personalProfileAddress => 'Địa chỉ';

  @override
  String get personalProfileHometown => 'Quê quán';

  @override
  String get personalProfileEthnicity => 'Dân tộc';

  @override
  String get personalProfileIdCard => 'Số CCCD / CMND';

  @override
  String get personalProfileIdCardDate => 'Ngày cấp CCCD';

  @override
  String get personalProfileIdCardPlace => 'Nơi cấp CCCD';

  @override
  String get personalProfileTaxCode => 'Mã số thuế';

  @override
  String get personalProfileSocialInsurance => 'Số sổ BHXH';

  @override
  String get personalProfileLegalReadOnlyNote => 'Bộ phận nhân sự quản lý thông tin pháp lý và bằng cấp.';

  @override
  String get personalProfileMaritalStatus => 'Tình trạng hôn nhân';

  @override
  String get personalProfileSpouseName => 'Họ tên vợ / chồng';

  @override
  String get personalProfileSpousePhone => 'SĐT vợ / chồng';

  @override
  String get personalProfileChildrenCount => 'Số con';

  @override
  String get personalProfileEmergencyName => 'Người liên hệ khẩn cấp';

  @override
  String get personalProfileEmergencyRelation => 'Mối quan hệ';

  @override
  String get personalProfileEmergencyPhone => 'SĐT liên hệ khẩn cấp';

  @override
  String get personalProfileFamilyNote => 'Ghi chú gia đình';

  @override
  String get personalProfileEmployeeCode => 'Mã nhân sự';

  @override
  String get personalProfilePosition => 'Chức danh';

  @override
  String get personalProfileDepartment => 'Phòng ban / Tổ';

  @override
  String get personalProfileCampus => 'Cơ sở';

  @override
  String get personalProfileContract => 'Hợp đồng';

  @override
  String get personalProfileQualification => 'Chuyên môn';

  @override
  String get personalProfileBankName => 'Ngân hàng';

  @override
  String get personalProfileBankAccount => 'Số tài khoản';

  @override
  String get personalProfileBankHolder => 'Chủ tài khoản';

  @override
  String get personalProfileBaseSalary => 'Lương cơ bản';

  @override
  String get personalProfileErrorFullName => 'Họ và tên phải từ 2 đến 120 ký tự.';

  @override
  String get personalProfileErrorPhone => 'Số điện thoại chưa đúng định dạng (8–20 ký tự).';

  @override
  String get personalProfileErrorEmail => 'Địa chỉ email chưa đúng định dạng.';

  @override
  String get personalProfileErrorBirthDate => 'Ngày sinh không hợp lệ hoặc nằm trong tương lai.';

  @override
  String get personalProfileCopyEmployeeCode => 'Sao chép mã nhân sự';

  @override
  String get pickupsParentTitle => 'Đón trẻ';

  @override
  String get pickupsTeacherTitle => 'Bàn giao trả trẻ';

  @override
  String get pickupsCreateTitle => 'Đăng ký người đón';

  @override
  String get pickupsAuthorizedTitle => 'Người được phép đón';

  @override
  String get pickupsAuthorizedEmpty => 'Chưa có người được ủy quyền.';

  @override
  String get pickupsAuthorizedGuide => 'Muốn thêm hoặc sửa người đón, hãy gửi yêu cầu cập nhật hồ sơ tới nhà trường.';

  @override
  String get pickupsRequestChangePickers => 'Yêu cầu đổi danh sách đón';

  @override
  String get pickupsPickersLoadError => 'Không tải được danh sách người được phép đón';

  @override
  String get pickupsRecordsLoadError => 'Không tải được lịch đón trẻ';

  @override
  String get pickupsSectionUpcoming => 'Sắp tới';

  @override
  String get pickupsSectionHistory => 'Lịch sử';

  @override
  String get pickupsUpcomingEmpty => 'Ngày này chưa có lịch chờ đón.';

  @override
  String get pickupsHistoryEmpty => 'Chưa có lịch sử bàn giao hoặc lịch hủy trong ngày này.';

  @override
  String get pickupsRegisterAction => 'Đăng ký người đón';

  @override
  String get pickupsTomorrow => 'Ngày mai';

  @override
  String get pickupsPickDate => 'Chọn ngày';

  @override
  String get pickupsDateLabel => 'Ngày đón';

  @override
  String get pickupsExpectedTimeLabel => 'Giờ đón (tùy chọn)';

  @override
  String get pickupsExpectedTimeHint => 'Chọn giờ dự kiến';

  @override
  String get pickupsClearTime => 'Xóa giờ';

  @override
  String get pickupsPickerLabel => 'Người đón';

  @override
  String get pickupsSelectPickerPrompt => 'Chọn người được ủy quyền đón bé';

  @override
  String get pickupsNoteLabel => 'Ghi chú cho giáo viên';

  @override
  String get pickupsSubmitCreate => 'Gửi đăng ký đón';

  @override
  String get pickupsCreateSuccess => 'Đã đăng ký người đón.';

  @override
  String get pickupsCancelAction => 'Hủy lịch đón';

  @override
  String get pickupsCancelTitle => 'Hủy lịch đón trẻ?';

  @override
  String get pickupsCancelMessage => 'Nhà trường sẽ nhận được thông báo hủy lịch đón này.';

  @override
  String get pickupsCancelReasonLabel => 'Lý do hủy lịch';

  @override
  String get pickupsCancelSuccess => 'Đã hủy lịch đón trẻ.';

  @override
  String get pickupsConfirmedBy => 'Người bàn giao';

  @override
  String get pickupsConfirmedAt => 'Thời gian bàn giao';

  @override
  String get pickupsCancellationReason => 'Lý do hủy';

  @override
  String get pickupsSummaryTotal => 'Sĩ số lớp';

  @override
  String get pickupsSummaryPresent => 'Có mặt';

  @override
  String get pickupsSummaryDeparted => 'Đã về';

  @override
  String get pickupsSummaryWaiting => 'Đang chờ';

  @override
  String get pickupsFilterWaiting => 'Đang chờ';

  @override
  String get pickupsFilterUnmarked => 'Chưa điểm danh';

  @override
  String get pickupsFilterDeparted => 'Đã về';

  @override
  String get pickupsFilterAbsent => 'Vắng';

  @override
  String pickupsUnmarkedNotice(int count) {
    return 'Có $count học sinh chưa điểm danh hôm nay — xem mục \"Chưa điểm danh\" để đối chiếu trước khi bàn giao.';
  }

  @override
  String get pickupsSearchHint => 'Tìm tên hoặc mã học sinh';

  @override
  String pickupsScheduledBadge(String name) {
    return 'Đã đặt lịch: $name';
  }

  @override
  String pickupsDepartedBy(String name) {
    return 'Người đón: $name';
  }

  @override
  String get pickupsHandoverAction => 'Bàn giao';

  @override
  String get pickupsHandoverSheetTitle => 'Xác nhận bàn giao trẻ';

  @override
  String get pickupsScheduledOptionLabel => 'Người đón theo lịch hẹn';

  @override
  String get pickupsOtherPickersLabel => 'Người đón trong hồ sơ bé';

  @override
  String get pickupsNoPickerOptions => 'Hồ sơ bé chưa có thông tin người đón.';

  @override
  String get pickupsVerifyIdentityLabel => 'Đã đối chiếu danh tính người đón';

  @override
  String get pickupsVerifyIdentityHelp => 'Bắt buộc kiểm tra trực tiếp người đón trước khi bàn giao.';

  @override
  String get pickupsPhotoComparedLabel => 'Đã đối chiếu ảnh người đón';

  @override
  String get pickupsVehicleComparedLabel => 'Đã đối chiếu phương tiện / biển số';

  @override
  String pickupsVehicleInfo(String info) {
    return 'Phương tiện: $info';
  }

  @override
  String get pickupsRequiredByProfile => 'Bắt buộc theo hồ sơ người đón';

  @override
  String get pickupsConfirmHandoverButton => 'Xác nhận bàn giao';

  @override
  String get pickupsHandoverSuccess => 'Đã xác nhận bàn giao trẻ.';

  @override
  String get pickupsAbsentWarningBanner => 'Bé đang vắng mặt — kiểm tra kỹ trước khi bàn giao.';

  @override
  String get pickupsAbsentConfirmTitle => 'Học sinh đang điểm danh vắng';

  @override
  String pickupsAbsentConfirmMessage(String name) {
    return '$name đang được điểm danh vắng mặt hôm nay. Bạn có chắc chắn bé có đến lớp và muốn xác nhận bàn giao ngoại lệ không?';
  }

  @override
  String get pickupsAbsentConfirmAction => 'Xác nhận bàn giao ngoại lệ';

  @override
  String get pickupsUndoAction => 'Hoàn tác';

  @override
  String get pickupsUndoTitle => 'Hoàn tác bàn giao trẻ?';

  @override
  String get pickupsUndoMessage => 'Cần ghi lý do hoàn tác. Phụ huynh sẽ nhận thông báo đính chính.';

  @override
  String get pickupsUndoReasonLabel => 'Lý do hoàn tác (bắt buộc)';

  @override
  String get pickupsUndoSuccess => 'Đã hoàn tác bàn giao trẻ.';

  @override
  String get pickupsUnknownOutcomeMessage =>
      'Chưa rõ kết quả bàn giao do lỗi kết nối. Hãy tải lại danh sách trước khi thao tác lại.';

  @override
  String get pickupsReloadCheck => 'Tải lại kiểm tra';

  @override
  String get pickupsRosterEmpty => 'Không có học sinh nào trong mục này.';

  @override
  String get pickupsNoChildSelected => 'Chưa có thông tin bé để xem lịch đón.';

  @override
  String get pickupsNoClassAssigned => 'Bạn chưa được phân công lớp nào.';

  @override
  String get pickupsErrorPickerRequired => 'Vui lòng chọn người được phép đón trẻ.';

  @override
  String get pickupsErrorPastDate => 'Chỉ có thể đăng ký lịch đón từ hôm nay trở đi.';

  @override
  String get pickupsErrorInvalidTime => 'Giờ dự kiến phải có định dạng HH:mm.';

  @override
  String get pickupsErrorNoteTooLong => 'Ghi chú tối đa 500 ký tự.';

  @override
  String get pickupsErrorIdentityRequired => 'Vui lòng tích xác nhận đã đối chiếu danh tính người đón.';

  @override
  String get pickupsErrorUndoReasonRequired => 'Vui lòng nhập lý do hoàn tác bàn giao.';

  @override
  String get pickupsPickerPhotoLabel => 'Ảnh người đón đã đăng ký';

  @override
  String get pickupsPickerNoPhoto => 'Chưa có ảnh — đối chiếu CCCD/giấy tờ.';

  @override
  String get pickupsPickerPhotoFailed => 'Lỗi tải ảnh — đối chiếu CCCD/giấy tờ.';

  @override
  String get pickupsConflictReloaded => 'Trạng thái đã đổi trên thiết bị khác. Đã tải lại danh sách.';

  @override
  String get pickupsUpcomingSection => 'Lịch đón sắp tới (hôm nay & ngày mai)';

  @override
  String get pickupsOtpTitle => 'Đón hộ qua mã OTP';

  @override
  String get pickupsOtpSubtitle => 'Gửi OTP 6 số cho phụ huynh để xác minh người đón ngoài danh sách.';

  @override
  String get pickupsOtpPickerName => 'Họ tên người đón hộ';

  @override
  String get pickupsOtpPickerPhone => 'SĐT người đón hộ';

  @override
  String get pickupsOtpRelationship => 'Quan hệ';

  @override
  String get pickupsOtpIdLast4 => '4 số cuối CCCD';

  @override
  String get pickupsOtpSendAction => 'Gửi mã OTP cho phụ huynh';

  @override
  String pickupsOtpSentHint(String last4, String expiry) {
    return 'Đã gửi mã OTP tới phụ huynh (SĐT đuôi $last4, hiệu lực tới $expiry). Nhập 6 số phụ huynh cung cấp.';
  }

  @override
  String get pickupsOtpCodeLabel => 'Mã OTP 6 chữ số';

  @override
  String get pickupsOtpVerifyAction => 'Xác minh OTP';

  @override
  String get pickupsOtpVerifiedSuccess => 'Đã xác minh OTP. Chọn học sinh để hoàn tất bàn giao.';

  @override
  String get pickupsOtpErrorName => 'Vui lòng nhập họ tên người đón hộ hợp lệ.';

  @override
  String get pickupsOtpErrorPhone => 'Số điện thoại người đón hộ chưa hợp lệ (8–20 ký tự).';

  @override
  String get pickupsOtpErrorIdLast4 => '4 số cuối CCCD phải gồm đúng 4 chữ số.';

  @override
  String get pickupsOtpErrorCode => 'Mã OTP phải gồm đúng 6 chữ số.';

  @override
  String get pickupsOtpChangeStudent => 'Đổi bé';

  @override
  String get pickupsOtpSearchEmpty => 'Không tìm thấy học sinh phù hợp.';

  @override
  String get pickupsOtpLoadMore => 'Tải thêm học sinh';

  @override
  String pickupsOtpCountdown(String remaining) {
    return 'Còn hiệu lực: $remaining';
  }

  @override
  String get pickupsOtpExpired => 'OTP đã hết hạn. Hãy quay lại để gửi mã mới.';

  @override
  String get pickupsOtpHandoverSeparationNotice => 'OTP chỉ tạo lịch đón hộ; cần xác nhận bàn giao tại lớp.';

  @override
  String get pickupsOtpUnknownOutcome =>
      'Chưa rõ kết quả OTP do lỗi kết nối. Hãy hỏi phụ huynh hoặc tải lại danh sách trước khi gửi lại.';

  @override
  String get pickupsStatAtSchool => 'Ở trường';

  @override
  String get pickupsStatHandedOver => 'Đã trả';

  @override
  String get pickupsStatSubstitute => 'Đón hộ';

  @override
  String get pickupsSafetyReloadTitle => 'Cần kiểm tra lại danh sách bàn giao';

  @override
  String get pickupsSafetyVerifyTitle => 'Đối chiếu danh tính trước khi bàn giao';

  @override
  String get pickupsSafetyVerifyMessage => 'Kiểm tra trực tiếp người đón, ảnh hồ sơ hoặc OTP đón hộ.';

  @override
  String get pickupsReviewTitle => 'Kiểm tra lịch đón';

  @override
  String get pickupsReviewSubtitle => 'Xác nhận đúng bé, người đón và ngày giờ trước khi gửi.';

  @override
  String get pickupsReviewStudentLabel => 'Học sinh';

  @override
  String get pickupsReviewPhoneLabel => 'Điện thoại';

  @override
  String get pickupsReviewTimeUnspecified => 'Chưa chỉ định';

  @override
  String get rdPickupSchoolVerified => 'Đã trường xác minh';

  @override
  String get rdPickupNewPickerHint => 'Chưa có người đón trong danh sách?';

  @override
  String get rdPickupNewPickerBtn => 'Yêu cầu thêm người đón';

  @override
  String rdPickupStudentHeader(String studentName) {
    return 'Học sinh: $studentName';
  }

  @override
  String get rdPickupVerifyOtpBtn => 'Xác minh mã OTP đón bé';

  @override
  String get rdPickupPastDateReadOnly => 'Đang xem lịch sử. Chỉ bàn giao hoặc hoàn tác trong hôm nay.';

  @override
  String get prinClearFilters => 'Xóa bộ lọc';

  @override
  String get prinFilterAll => 'Tất cả';

  @override
  String get prinViewDetails => 'Xem chi tiết';

  @override
  String get prinRoleSchoolBoard => 'Ban Giám hiệu';

  @override
  String get prinSelfCreatedTag => 'Tự lập';

  @override
  String get prinApproveRequest => 'Duyệt đơn';

  @override
  String get prinResponseNoteLabel => 'Ghi chú phản hồi';

  @override
  String get prinRespondParentTitle => 'Phản hồi phụ huynh';

  @override
  String get prinResponseContentMin3 => 'Nội dung phản hồi (tối thiểu 3 ký tự) *';

  @override
  String get prinSendResponse => 'Gửi phản hồi';

  @override
  String get prinRejectReasonRequired => 'Lý do từ chối *';

  @override
  String get prinRejectReasonMin5 => 'Lý do từ chối (tối thiểu 5 ký tự) *';

  @override
  String get prinRejectNoteRequired => 'Ghi chú từ chối *';

  @override
  String get prinReturnReasonRequired => 'Lý do trả lại *';

  @override
  String get prinResolutionNoteRequiredLabel => 'Ghi chú kết quả xử lý *';

  @override
  String get prinStatusClosed => 'Đã đóng';

  @override
  String get prinStatusInProgress => 'Đang xử lý';

  @override
  String prinDaysCount(Object days) {
    return '$days ngày';
  }

  @override
  String prinRecordsCount(int count) {
    return '$count hồ sơ';
  }

  @override
  String get prinFieldReason => 'Lý do';

  @override
  String get prinFieldCreatedAt => 'Ngày tạo';

  @override
  String get prinFieldNeededBy => 'Cần trước ngày';

  @override
  String get prinFieldReviewNote => 'Ghi chú duyệt';

  @override
  String get prinFieldDepartment => 'Phòng ban';

  @override
  String get prinFieldTotalEstimate => 'Tổng dự toán';

  @override
  String prinChildInClass(String studentName, String className) {
    return 'Bé $studentName ($className)';
  }

  @override
  String prinWeekAndClass(int week, String className) {
    return 'Tuần $week · $className';
  }

  @override
  String prinClassPeriodSubtitle(String className, String period) {
    return '$className · Kỳ $period';
  }

  @override
  String prinClassParentSubtitle(String className, String parent) {
    return '$className · PH: $parent';
  }

  @override
  String prinCreatedByLabel(String name) {
    return 'Người lập: $name';
  }

  @override
  String get prinVpApprovalsBarTitle => 'Phê duyệt chuyên môn';

  @override
  String get prinApprovalsBarTitle => 'Trung tâm Phê duyệt';

  @override
  String get prinDecisionHistoryBtn => 'Lịch sử duyệt';

  @override
  String get prinVpApprovalsEyebrow => 'PHÓ HIỆU TRƯỞNG · CHUYÊN MÔN';

  @override
  String get prinApprovalsEyebrow => 'BAN GIÁM ĐỐC · PHÊ DUYỆT';

  @override
  String get prinVpApprovalsTitle => 'Phê duyệt Chuyên môn & Bán trú';

  @override
  String get prinApprovalsTitle => 'Phê duyệt toàn trường';

  @override
  String get prinVpApprovalsSubtitle => 'Duyệt thực đơn tuần, đơn nghỉ phép và phản hồi hồ sơ phụ huynh.';

  @override
  String get prinApprovalsSubtitle => 'Xác nhận bảng lương, chi vận hành, hoàn học phí, nhân sự và bếp ăn.';

  @override
  String get prinTabMenus => 'Thực đơn';

  @override
  String get prinTabLeaves => 'Nghỉ phép';

  @override
  String get prinTabParentsStudents => 'PH & HS';

  @override
  String get prinTabFinance => 'Tài chính';

  @override
  String get prinTabHr => 'Nhân sự';

  @override
  String get prinTabKitchenProcurement => 'Bếp & Mua';

  @override
  String get prinApprovalsSearchHint => 'Tìm theo tên nhân sự, học sinh, lớp hoặc nội dung...';

  @override
  String get prinResolveEmergencyTitle => 'Kết thúc chế độ khẩn cấp?';

  @override
  String get prinResolveEmergencyMessage => 'Xác nhận tình huống tại cổng trường đã an toàn để tắt cảnh báo khẩn cấp.';

  @override
  String get prinResolveEmergencyReasonTitle => 'Kết quả xử lý tình huống khẩn cấp';

  @override
  String get prinConfirmEndEmergency => 'Xác nhận kết thúc';

  @override
  String get prinVpWorkspaceSubtitle => 'Không gian Phó Hiệu trưởng — Chuyên môn & Bán trú';

  @override
  String get prinSystemNotifications => 'Thông báo hệ thống';

  @override
  String get prinSendInternalDirective => 'Gửi chỉ đạo nội bộ';

  @override
  String get prinVpHomeEyebrow => 'BAN GIÁM ĐỐC · PHÓ HIỆU TRƯỞNG';

  @override
  String get prinHomeEyebrow => 'BAN GIÁM ĐỐC · HIỆU TRƯỞNG';

  @override
  String get prinVpHomeTitle => 'Chuyên môn & Bán trú';

  @override
  String get prinHomeTitle => 'Tổng quan điều hành';

  @override
  String get prinHomePartialSummaryError => 'Không thể tải đầy đủ số liệu tổng quan';

  @override
  String get prinQuickActionsHeader => 'Tác vụ điều hành nhanh';

  @override
  String get prinApproveStudentLeaveTitle => 'Duyệt đơn nghỉ học sinh?';

  @override
  String get prinRejectStudentLeaveTitle => 'Từ chối đơn nghỉ học sinh';

  @override
  String get prinApproveProfileChangeTitle => 'Duyệt sửa hồ sơ học sinh?';

  @override
  String prinApplyProfileInfoConfirm(String studentName) {
    return 'Áp dụng thông tin mới cho bé $studentName?';
  }

  @override
  String get prinRejectProfileChangeTitle => 'Từ chối sửa hồ sơ';

  @override
  String get prinCloseIncidentTitle => 'Đóng sự cố an ninh';

  @override
  String get prinIncidentResolutionRequired => 'Kết quả xử lý sự cố *';

  @override
  String get prinConfirmClose => 'Xác nhận đóng';

  @override
  String get prinEndEmergencyTitle => 'Kết thúc chế độ khẩn cấp';

  @override
  String get prinEndEmergencyBtn => 'Kết thúc khẩn cấp';

  @override
  String get prinCreateClassBtn => 'Tạo lớp';

  @override
  String get prinOpsBarTitle => 'Điều hành nhà trường';

  @override
  String get prinOpsEyebrow => 'BAN GIÁM ĐỐC · VẬN HÀNH';

  @override
  String get prinOpsTitle => 'Lớp học, Phụ huynh & Cổng';

  @override
  String get prinOpsSubtitle => 'Quản lý lớp học, chuyển lớp, phản hồi phụ huynh và giám sát an ninh cổng.';

  @override
  String get prinOpsTabClasses => 'Lớp & HS';

  @override
  String get prinOpsTabParents => 'PH & Hồ sơ';

  @override
  String get prinOpsTabSecurity => 'An ninh';

  @override
  String get prinStatClassrooms => 'Lớp học';

  @override
  String get prinStatStudents => 'Học sinh';

  @override
  String get prinStatNoHomeroom => 'Chưa GVCN';

  @override
  String get prinStatStudentLeaves => 'Đơn nghỉ HS';

  @override
  String get prinStatParentFeedback => 'Góp ý PH';

  @override
  String get prinStatProfileChanges => 'Sửa hồ sơ';

  @override
  String get prinStatGateArrived => 'Qua cổng';

  @override
  String get prinStatVisitorsInside => 'Khách vào';

  @override
  String get prinStatOpenIncidents => 'Sự cố mở';

  @override
  String get prinReportTabQuality => 'Chất lượng';

  @override
  String get prinReportTabAbsence => 'Vắng mặt';

  @override
  String get prinReportTabServings => 'Suất ăn';

  @override
  String get prinReportTabSecurityHr => 'An ninh & HR';

  @override
  String get prinVpReportsBarTitle => 'Báo cáo Chuyên môn';

  @override
  String get prinReportsBarTitle => 'Báo cáo Điều hành';

  @override
  String get prinSavedReportsTooltip => 'Báo cáo đã lưu';

  @override
  String get prinVpReportsEyebrow => 'PHÓ HIỆU TRƯỞNG · BÁO CÁO';

  @override
  String get prinReportsEyebrow => 'BAN GIÁM ĐỐC · BÁO CÁO';

  @override
  String get prinVpReportsTitle => 'Báo cáo Chuyên môn & Suất ăn';

  @override
  String get prinReportsTitle => 'Báo cáo Tổng hợp Toàn trường';

  @override
  String get prinVpReportsSubtitle => 'Theo dõi chất lượng lớp học, tình hình vắng mặt và kế hoạch suất ăn hằng ngày.';

  @override
  String get prinReportsSubtitle => 'Kế toán thu-chi, chất lượng lớp, vắng mặt, suất ăn, an ninh cổng và kiểm toán HR.';

  @override
  String get prinSavedReportsBtn => 'Bản đã lưu';

  @override
  String prinMealDateChip(String date) {
    return 'Ngày suất ăn: $date';
  }

  @override
  String get prinReportsPartialError => 'Một phần dữ liệu báo cáo chưa tải được';

  @override
  String get prinConfirmPayrollTitle => 'Xác nhận bảng lương?';

  @override
  String prinConfirmPayrollMessage(String employeeName, int month, int year) {
    return 'Xác nhận chốt bảng lương cho $employeeName tháng $month/$year.';
  }

  @override
  String get prinConfirmApprove => 'Xác nhận duyệt';

  @override
  String get prinReopenPayrollTitle => 'Mở lại phiếu lương';

  @override
  String get prinReopenReasonMin10 => 'Lý do mở lại (tối thiểu 10 ký tự) *';

  @override
  String get prinReopenPayslipBtn => 'Mở lại phiếu';

  @override
  String get prinApproveExpenseTitle => 'Phê duyệt đề xuất chi?';

  @override
  String prinApproveExpenseMessage(String payee) {
    return 'Duyệt chi cho $payee?';
  }

  @override
  String get prinRejectExpenseTitle => 'Từ chối đề xuất chi';

  @override
  String get prinApproveRefundTitle => 'Duyệt hoàn học phí?';

  @override
  String prinApproveRefundMessage(String studentName) {
    return 'Xác nhận duyệt hoàn học phí cho bé $studentName?';
  }

  @override
  String get prinRejectRefundTitle => 'Từ chối hoàn học phí';

  @override
  String get prinApproveStaffLeaveTitle => 'Duyệt đơn nghỉ phép?';

  @override
  String prinApproveStaffLeaveMessage(Object days, String employeeName) {
    return 'Duyệt đơn nghỉ $days ngày của $employeeName?';
  }

  @override
  String get prinRejectStaffLeaveTitle => 'Từ chối đơn nghỉ phép';

  @override
  String get prinApproveCorrectionTitle => 'Duyệt bổ sung chấm công?';

  @override
  String prinApproveCorrectionMessage(String employeeName, String time) {
    return 'Duyệt đơn của $employeeName lúc $time?';
  }

  @override
  String get prinRejectCorrectionTitle => 'Từ chối bổ sung chấm công';

  @override
  String get prinApproveMenuTitle => 'Duyệt & công bố thực đơn?';

  @override
  String prinApproveMenuMessage(int week, String className) {
    return 'Công bố thực đơn tuần $week lớp $className?';
  }

  @override
  String get prinReturnMenuTitle => 'Trả lại thực đơn chỉnh sửa';

  @override
  String get prinApproveKitchenReqTitle => 'Duyệt đề xuất bếp?';

  @override
  String get prinRejectKitchenReqTitle => 'Từ chối đề xuất bếp';

  @override
  String get prinApproveProcurementTitle => 'Duyệt đề xuất mua sắm?';

  @override
  String get prinRejectProcurementTitle => 'Từ chối đề xuất mua sắm';

  @override
  String get prinRespondFeedbackDialogTitle => 'Phản hồi góp ý phụ huynh';

  @override
  String get prinApproveChildProfileTitle => 'Duyệt cập nhật hồ sơ bé?';

  @override
  String prinApplyChangesForChild(String studentName) {
    return 'Áp dụng thay đổi cho bé $studentName?';
  }

  @override
  String get prinRejectProfileReqTitle => 'Từ chối yêu cầu đổi hồ sơ';

  @override
  String get prinClosePeriodTitle => 'Chốt & khóa kỳ kế toán';

  @override
  String get prinReopenPeriodTitle => 'Mở lại kỳ kế toán';

  @override
  String get prinClosePeriodAlertTitle => 'Thao tác khóa sổ tài chính';

  @override
  String get prinReopenPeriodAlertTitle => 'Thao tác mở lại sổ đã chốt';

  @override
  String get prinClosePeriodAlertMsg =>
      'Sau khi khóa kỳ, kế toán sẽ không thể ghi nhận thu/chi, điều chỉnh hóa đơn hay đối soát mới trong tháng này.';

  @override
  String get prinReopenPeriodAlertMsg =>
      'Mở lại kỳ cho phép điều chỉnh chứng từ đã khóa và sẽ được ghi nhận vào nhật ký kiểm toán.';

  @override
  String get prinPeriodReasonMin10 => 'Căn cứ / lý do (tối thiểu 10 ký tự) *';

  @override
  String get prinClosePeriodReasonHint => 'VD: Đã hoàn tất đối soát quỹ và chốt bảng lương tháng';

  @override
  String get prinReopenPeriodReasonHint => 'VD: Mở điều chỉnh hóa đơn sai lệch';

  @override
  String get prinSlideReadyHint => 'Đã đủ căn cứ — kéo thanh trượt sang phải để xác nhận gửi máy chủ.';

  @override
  String prinSlideNeedMoreChars(int remaining) {
    return 'Nhập thêm $remaining ký tự để mở khóa thanh trượt xác nhận.';
  }

  @override
  String get prinSlideToClosePeriod => 'Trượt để chốt & khóa kỳ';

  @override
  String get prinSlideToReopenPeriod => 'Trượt để mở lại kỳ kế toán';

  @override
  String get prinPeriodClosedConfirmed => 'Đã xác nhận khóa kỳ';

  @override
  String get prinPeriodReopenedConfirmed => 'Đã xác nhận mở kỳ';

  @override
  String prinExpenseCardSubtitle(String requester, String category) {
    return 'Người lập: $requester · Nhóm: $category';
  }

  @override
  String get prinNoSelfApproveProposal => 'Người lập không được tự duyệt đề xuất của mình.';

  @override
  String prinRefundCardSubtitle(String period, String requester) {
    return 'Kỳ $period · Đề nghị bởi: $requester';
  }

  @override
  String prinRefundHighlight(String amount, String reason) {
    return 'Hoàn $amount — $reason';
  }

  @override
  String get prinApproveRefundBtn => 'Duyệt hoàn phí';

  @override
  String get prinNoSelfApproveRequest => 'Người lập không được tự duyệt yêu cầu của mình.';

  @override
  String prinMonthlyPayrollHeader(int count) {
    return 'Bảng lương tháng ($count)';
  }

  @override
  String get prinShowSalaryShort => 'Hiện lương';

  @override
  String get prinHideSalaryShort => 'Ẩn lương';

  @override
  String get prinEmptyPayrollQueue => 'Không có bảng lương chờ xác nhận hoặc mở lại trong tháng này.';

  @override
  String prinOperatingExpenseHeader(int count) {
    return 'Đề xuất chi vận hành ($count)';
  }

  @override
  String get prinEmptyExpenseQueue => 'Không có đề xuất chi vận hành đang chờ duyệt.';

  @override
  String prinRefundRequestHeader(int count) {
    return 'Yêu cầu hoàn học phí ($count)';
  }

  @override
  String get prinEmptyRefundQueue => 'Không có yêu cầu hoàn học phí chờ duyệt.';

  @override
  String prinAccountingPeriodLabel(String period) {
    return 'Kỳ kế toán $period';
  }

  @override
  String prinPeriodLastUpdated(String actor, int revision) {
    return 'Cập nhật gần nhất: $actor · Phiên bản $revision';
  }

  @override
  String get prinPeriodClosedChip => 'Đã khóa kỳ';

  @override
  String get prinPeriodOpenChip => 'Đang mở';

  @override
  String get prinSourceChangedTitle => 'Dữ liệu nguồn thay đổi';

  @override
  String get prinSourceChangedMessage =>
      'Phát hiện chứng từ cập nhật sau lần chốt kỳ gần nhất. Vui lòng đối chiếu trước khi chốt lại.';

  @override
  String get prinCloseMonthPeriodBtn => 'Chốt & khóa kỳ tháng';

  @override
  String prinPayrollWorkdaysSubtitle(String department, Object actual, int standard) {
    return '$department · Công $actual/$standard';
  }

  @override
  String prinNetSalaryHighlight(String amount) {
    return 'Thực lĩnh (Net): $amount';
  }

  @override
  String get prinApprovePayrollBtn => 'Duyệt lương';

  @override
  String get prinNoSelfApprovePayrollShort => 'Không thể tự duyệt phiếu lương của mình.';

  @override
  String prinStaffLeaveHeader(int count) {
    return 'Đơn nghỉ phép nhân sự ($count)';
  }

  @override
  String get prinEmptyStaffLeaveQueue => 'Không có đơn nghỉ phép nhân sự chờ duyệt.';

  @override
  String prinLeaveDateRangeDays(String start, String end, Object days) {
    return '$start → $end · $days ngày';
  }

  @override
  String get prinApproveLeaveBtn => 'Duyệt nghỉ';

  @override
  String prinCorrectionHeader(int count) {
    return 'Đơn bổ sung chấm công ($count)';
  }

  @override
  String get prinEmptyCorrectionQueue => 'Không có đơn bổ sung chấm công chờ duyệt.';

  @override
  String prinCorrectionSubtitle(String type, String date, String time) {
    return '$type · $date lúc $time';
  }

  @override
  String get prinNoSelfApproveOwnSlip => 'Không thể tự duyệt phiếu của mình.';

  @override
  String prinPendingMenusHeader(int count) {
    return 'Thực đơn tuần chờ duyệt ($count)';
  }

  @override
  String get prinEmptyMenusQueue => 'Không có thực đơn tuần nào chờ phê duyệt.';

  @override
  String prinKitchenRequestsHeader(int count) {
    return 'Đề xuất nhà bếp ($count)';
  }

  @override
  String get prinEmptyKitchenRequestsQueue => 'Không có đề xuất bếp chờ xử lý.';

  @override
  String prinKitchenReqSubtitle(String requester, int count) {
    return 'Bếp: $requester · $count hạng mục';
  }

  @override
  String prinEstimatedCostHighlight(String amount) {
    return 'Dự toán: $amount';
  }

  @override
  String get prinApproveProposalBtn => 'Duyệt đề xuất';

  @override
  String prinProcurementHeader(int count) {
    return 'Đề xuất mua sắm ($count)';
  }

  @override
  String get prinEmptyProcurementQueue => 'Không có đề xuất mua sắm chờ phê duyệt.';

  @override
  String prinDeptItemCountSubtitle(String department, int count) {
    return '$department · $count hạng mục';
  }

  @override
  String get prinApproveProcurementBtn => 'Duyệt mua sắm';

  @override
  String get prinViewWeeklyMenu => 'Xem thực đơn tuần';

  @override
  String prinMenuDateCreatorSubtitle(String start, String end, String creator) {
    return '$start → $end · Lập bởi: $creator';
  }

  @override
  String prinMenuAllergyWarningText(int count) {
    return 'Có $count lưu ý dị ứng cần kiểm tra kỹ trước khi công bố.';
  }

  @override
  String prinMenuReadyPublishText(String year) {
    return 'Thực đơn năm học $year sẵn sàng công bố cho phụ huynh.';
  }

  @override
  String get prinApproveAndPublish => 'Duyệt công bố';

  @override
  String get prinReturnForEdit => 'Trả lại sửa';

  @override
  String prinAllergyCountChip(int count) {
    return '$count dị ứng';
  }

  @override
  String get prinReadyChip => 'Sẵn sàng';

  @override
  String get prinNoSelfApproveMenu => 'Người lập thực đơn không thể tự phê duyệt.';

  @override
  String get prinStudentLeaveHeader => 'Đơn xin nghỉ học sinh';

  @override
  String get prinEmptyStudentLeaveQueue => 'Chưa có đơn xin nghỉ học sinh cần xử lý.';

  @override
  String prinStudentLeaveSubtitle(String start, String end, String parent) {
    return '$start → $end · PH: $parent';
  }

  @override
  String prinParentFeedbackHeader(int count) {
    return 'Góp ý phụ huynh ($count)';
  }

  @override
  String get prinEmptyParentFeedbackQueue => 'Chưa có góp ý phụ huynh chờ phản hồi.';

  @override
  String prinFeedbackCardSubtitle(String student, String className, String parent) {
    return 'Bé $student ($className) · PH: $parent';
  }

  @override
  String prinSchoolResponsePrefix(String response) {
    return 'Phản hồi nhà trường: $response';
  }

  @override
  String get prinUpdateResponseBtn => 'Cập nhật phản hồi';

  @override
  String prinProfileChangeHeader(int count) {
    return 'Yêu cầu sửa hồ sơ học sinh ($count)';
  }

  @override
  String get prinEmptyProfileChangeQueue => 'Chưa có yêu cầu cập nhật hồ sơ học sinh.';

  @override
  String prinParentLabel(String parent) {
    return 'Phụ huynh: $parent';
  }

  @override
  String get prinApproveUpdateBtn => 'Duyệt cập nhật';

  @override
  String prinRequestedFieldsPrefix(String fields) {
    return 'Trường đề nghị sửa: $fields';
  }

  @override
  String get prinProfileInfoFallback => 'Thông tin hồ sơ';

  @override
  String prinDetailPayrollTitle(String name) {
    return 'Phiếu lương · $name';
  }

  @override
  String prinDetailPayrollSubtitle(String code, int month, int year) {
    return 'Mã NV: $code · Kỳ $month/$year';
  }

  @override
  String get prinNoDepartment => 'Chưa phân bộ phận';

  @override
  String get prinFieldPayrollRole => 'Vai trò tính lương';

  @override
  String get prinFieldActualWorkdays => 'Ngày công thực tế';

  @override
  String prinWorkdaysRatioValue(Object actual, int standard) {
    return '$actual/$standard công';
  }

  @override
  String get prinFieldCurrentStatus => 'Trạng thái hiện tại';

  @override
  String get prinNoSelfApproveOwnPayroll => 'Bạn không thể tự duyệt phiếu lương của chính mình.';

  @override
  String get prinConfirmPayrollApprovalBtn => 'Xác nhận duyệt lương';

  @override
  String prinDetailExpenseTitle(String payee) {
    return 'Đề xuất chi · $payee';
  }

  @override
  String get prinFieldExpenseCategory => 'Nhóm chi';

  @override
  String get prinFieldRequestedAmount => 'Số tiền đề nghị';

  @override
  String get prinFieldExpenseDesc => 'Nội dung chi';

  @override
  String get prinFieldCreatedDate => 'Ngày lập';

  @override
  String prinDetailRefundTitle(String student) {
    return 'Hoàn học phí · $student';
  }

  @override
  String get prinFieldRefundAmount => 'Số tiền hoàn';

  @override
  String get prinFieldRefundReason => 'Lý do hoàn phí';

  @override
  String get prinFieldRequester => 'Người đề nghị';

  @override
  String get prinFieldInvoiceCode => 'Mã hóa đơn';

  @override
  String prinDetailStaffLeaveTitle(String name) {
    return 'Đơn nghỉ phép · $name';
  }

  @override
  String get prinFieldLeaveDuration => 'Thời gian nghỉ';

  @override
  String get prinFieldLeaveDays => 'Số ngày nghỉ';

  @override
  String prinDetailCorrectionTitle(String name) {
    return 'Bổ sung chấm công · $name';
  }

  @override
  String prinVersionLabel(int version) {
    return 'Phiên bản v$version';
  }

  @override
  String get prinFieldWorkDate => 'Ngày công';

  @override
  String get prinFieldRequestedTime => 'Giờ đề nghị';

  @override
  String get prinFieldAdjustmentReason => 'Lý do điều chỉnh';

  @override
  String get prinNoSelfApproveOwnCorrection => 'Không thể tự duyệt phiếu bổ sung chấm công của mình.';

  @override
  String get prinFieldRequestType => 'Loại đề xuất';

  @override
  String get prinFieldProcurementReason => 'Lý do mua sắm';

  @override
  String prinDetailStudentLeaveTitle(String student) {
    return 'Đơn nghỉ HS · $student';
  }

  @override
  String prinDetailProfileChangeTitle(String student) {
    return 'Cập nhật hồ sơ · $student';
  }

  @override
  String get prinFieldSubmittedAt => 'Ngày gửi';

  @override
  String get prinRequestedUpdateFallback => 'Đề nghị cập nhật';

  @override
  String get prinFieldGrossSalary => 'Lương gộp (Gross)';

  @override
  String get prinFieldNetSalary => 'Thực lĩnh (Net)';

  @override
  String get prinShowSalaryAmount => 'Hiện mức lương';

  @override
  String get prinHideSalaryAmount => 'Ẩn mức lương';

  @override
  String prinProfileChangesSectionHeader(int count) {
    return 'Nội dung đề nghị thay đổi ($count)';
  }

  @override
  String prinLineItemsSectionHeader(int count) {
    return 'Danh sách hạng mục ($count)';
  }

  @override
  String get prinApprovalQueueHeader => 'Hàng đợi chờ phê duyệt';

  @override
  String get prinApprovalQueueLoadError => 'Không thể tải danh sách chờ duyệt';

  @override
  String get prinApprovalQueueEmpty => 'Hiện không có hồ sơ tồn đọng cần phê duyệt.';

  @override
  String get prinTodayPriorityAlertsHeader => 'Cảnh báo ưu tiên hôm nay';

  @override
  String get prinOperationalAlertsLoadError => 'Không thể tải cảnh báo điều hành';

  @override
  String get prinNoOperationalAlerts => 'Chưa ghi nhận cảnh báo điều hành.';

  @override
  String prinChipMissingTeachers(int count) {
    return 'Thiếu GV: $count';
  }

  @override
  String prinChipSecurityIncidents(int count) {
    return 'Sự cố an ninh: $count';
  }

  @override
  String prinChipMealDiscrepancies(int count) {
    return 'Lệch suất ăn: $count';
  }

  @override
  String prinChipWaitingPickup(int count) {
    return 'Chưa đón: $count bé';
  }

  @override
  String get prinViewAlertDetails => 'Xem chi tiết cảnh báo';

  @override
  String get prinQueuePayroll => 'Bảng lương chờ duyệt';

  @override
  String get prinQueueOperatingExpenses => 'Chi vận hành chờ duyệt';

  @override
  String get prinQueueRefunds => 'Hoàn học phí chờ duyệt';

  @override
  String get prinQueueStaffLeaves => 'Đơn nghỉ phép nhân sự';

  @override
  String get prinQueueProfileChanges => 'Đổi hồ sơ học sinh';

  @override
  String get prinQueueParentFeedback => 'Góp ý phụ huynh';

  @override
  String prinOverdueDaysShort(int days) {
    return 'Trễ ${days}n';
  }

  @override
  String get prinNoMatchingRecordsTitle => 'Không tìm thấy hồ sơ phù hợp';

  @override
  String get prinNoMatchingRecordsMsg => 'Thử nhập từ khóa khác hoặc xóa bộ lọc tìm kiếm hiện tại.';

  @override
  String get prinRecoveryConflictTitle => 'Hồ sơ đã thay đổi trên hệ thống';

  @override
  String get prinRecoveryConflictMessage =>
      'Phiếu phê duyệt hoặc kỳ kế toán đã được cập nhật từ phiên khác. Hãy tải lại trạng thái mới nhất để đối chiếu.';

  @override
  String get prinReloadStatus => 'Tải lại trạng thái';

  @override
  String get prinRecoveryUnknownTitle => 'Chưa rõ kết quả thao tác phê duyệt';

  @override
  String prinRecoveryUnknownWithDetail(String detail) {
    return '$detail Vui lòng tải lại trạng thái trước khi thao tác lại để tránh duyệt trùng.';
  }

  @override
  String get prinRecoveryUnknownMessage =>
      'Kết nối bị gián đoạn hoặc hết thời gian chờ. Hệ thống có thể đã xử lý yêu cầu — hãy tải lại trạng thái trước khi thử lại.';

  @override
  String get prinFilterPayroll => 'Bảng lương';

  @override
  String get prinFilterExpense => 'Chi vận hành';

  @override
  String get prinFilterRefund => 'Hoàn phí';

  @override
  String get prinFilterTimekeeping => 'Chấm công';

  @override
  String get prinStatTotalPending => 'Tổng chờ';

  @override
  String get prinFilterKitchenReq => 'Đề xuất bếp';

  @override
  String get prinFilterProcurement => 'Mua sắm';

  @override
  String get prinFilterHasAllergy => 'Có dị ứng';

  @override
  String get prinFilterTeachers => 'Giáo viên';

  @override
  String get prinFilterFeedback => 'Góp ý';

  @override
  String get prinFilterUrgentAllergy => 'Ưu tiên / Dị ứng';

  @override
  String get prinBackToSentList => 'Quay lại danh sách đã gửi';

  @override
  String get prinNoReceiptData => 'Chưa có dữ liệu biên nhận đọc.';

  @override
  String get prinReadLabel => 'Đã đọc';

  @override
  String get prinReadRateLabel => 'Tỷ lệ đọc';

  @override
  String prinRecipientsListHeader(int count) {
    return 'Danh sách người nhận ($count)';
  }

  @override
  String get prinNoRecipientsForNotice => 'Không có người nhận cho thông báo này.';

  @override
  String prinRoleReadAt(String role, String time) {
    return '$role · Đọc lúc $time';
  }

  @override
  String get prinNoDirectivesSentTitle => 'Chưa có chỉ đạo nào được gửi';

  @override
  String get prinNoDirectivesSentMsg => 'Các thông báo chỉ đạo toàn trường đã phát hành sẽ hiển thị tại đây.';

  @override
  String prinRecipientCount(int count) {
    return '$count người nhận';
  }

  @override
  String get prinDirCatDirective => 'Chỉ đạo';

  @override
  String get prinDirCatGeneral => 'Thông báo chung';

  @override
  String get prinDirCatMeeting => 'Lịch họp';

  @override
  String get prinPriorityNormal => 'Bình thường';

  @override
  String get prinPriorityImportant => 'Quan trọng';

  @override
  String get prinPriorityUrgent => 'Khẩn cấp';

  @override
  String get prinRoleKitchen => 'Bếp / Dinh dưỡng';

  @override
  String get prinRoleAccountant => 'Kế toán';

  @override
  String get prinRoleGuard => 'Bảo vệ';

  @override
  String get prinDirErrMissingTitleMsg => 'Vui lòng nhập đầy đủ tiêu đề và nội dung chỉ đạo.';

  @override
  String get prinDirErrNoRoles => 'Vui lòng chọn ít nhất một bộ phận nhận thông báo.';

  @override
  String get prinDirErrMissingMeetingTime => 'Vui lòng chọn đầy đủ ngày và giờ họp.';

  @override
  String get prinDirErrMeetingPast => 'Thời điểm họp phải ở trong tương lai.';

  @override
  String prinDirConfirmMeetingLine(String time) {
    return '\nThời gian họp: $time';
  }

  @override
  String get prinDirConfirmTitle => 'Xác nhận phát hành thông báo?';

  @override
  String prinDirConfirmMessage(String category, String priority, int count, String roles, String meetingLine) {
    return 'Loại: $category · Mức độ: $priority\nPhạm vi gửi ($count bộ phận): $roles.$meetingLine\n\nThông báo sẽ được gửi ngay tới toàn bộ nhân sự thuộc các bộ phận đã chọn.';
  }

  @override
  String get prinConfirmSendBtn => 'Xác nhận gửi';

  @override
  String get prinDirSheetTitle => 'Thông báo nội bộ / Chỉ đạo';

  @override
  String get prinDirTabCompose => 'Soạn chỉ đạo';

  @override
  String get prinDirTabSent => 'Đã gửi';

  @override
  String get prinSelectMeetingDate => 'Chọn ngày họp *';

  @override
  String get prinSelectMeetingTime => 'Chọn giờ họp *';

  @override
  String get prinNoticeTypeLabel => 'Loại thông báo';

  @override
  String get prinPriorityLevelLabel => 'Mức độ ưu tiên';

  @override
  String prinRecipientDeptsLabel(int count) {
    return 'Bộ phận nhận ($count)';
  }

  @override
  String get prinMeetingTimeRequiredLabel => 'Thời gian họp bắt buộc';

  @override
  String get prinTitleRequiredLabel => 'Tiêu đề *';

  @override
  String get prinDirectiveContentRequired => 'Nội dung chỉ đạo *';

  @override
  String get prinLocationOptionalLabel => 'Địa điểm (tùy chọn)';

  @override
  String get prinContinueAndConfirmSend => 'Tiếp tục & Xác nhận gửi';

  @override
  String prinClassListHeader(int count) {
    return 'Danh sách lớp học ($count)';
  }

  @override
  String get prinEmptyClassList => 'Chưa có lớp học nào đang hoạt động.';

  @override
  String prinAgeYears(String range) {
    return '$range tuổi';
  }

  @override
  String prinClassRowSubtitle(String ageGroup, String schoolYear, String teacher) {
    return '$ageGroup · $schoolYear · GVCN: $teacher';
  }

  @override
  String get prinUnassignedLabel => 'Chưa phân công';

  @override
  String prinRatioChildren(int current, int max) {
    return '$current/$max bé';
  }

  @override
  String get prinAssignHomeroomBtn => 'Phân công GVCN';

  @override
  String get prinChangeHomeroomBtn => 'Đổi GVCN';

  @override
  String prinStudentListHeader(int count) {
    return 'Danh sách học sinh ($count)';
  }

  @override
  String get prinStudentSearchHint => 'Tìm theo họ tên hoặc mã học sinh...';

  @override
  String get prinAllClassesChip => 'Tất cả lớp';

  @override
  String get prinNoMatchingStudentsTitle => 'Không tìm thấy học sinh phù hợp';

  @override
  String get prinNoMatchingStudentsMsg => 'Thử đổi lớp học hoặc xóa từ khóa tìm kiếm để xem lại toàn bộ danh sách.';

  @override
  String get prinEmptyStudentList => 'Chưa có học sinh nào trong danh sách.';

  @override
  String get prinUnassignedClassLabel => 'Chưa xếp lớp';

  @override
  String get prinChangeStatusBtn => 'Đổi trạng thái';

  @override
  String get prinTransferClassBtn => 'Chuyển lớp';

  @override
  String get prinStudentStatusEnrolled => 'Đang học';

  @override
  String get prinStudentStatusTempAbsent => 'Tạm nghỉ';

  @override
  String get prinStudentStatusPending => 'Chờ nhập học';

  @override
  String get prinStudentStatusTransferred => 'Chuyển trường';

  @override
  String get prinStudentStatusGraduated => 'Đã tốt nghiệp';

  @override
  String get prinStudentStatusWithdrawn => 'Thôi học';

  @override
  String get prinErrClassNameRequired => 'Vui lòng nhập tên lớp học.';

  @override
  String get prinErrMaxSizeRange => 'Sĩ số tối đa phải từ 1 đến 60.';

  @override
  String get prinErrSchoolYearFormat => 'Năm học phải theo dạng YYYY-YYYY (ví dụ 2026-2027).';

  @override
  String get prinCreateClassroomTitle => 'Tạo lớp học mới';

  @override
  String get prinClassNameRequired => 'Tên lớp *';

  @override
  String get prinClassNameHint => 'VD: Mầm 1, Chồi 2';

  @override
  String get prinAgeGroupLabel => 'Nhóm tuổi';

  @override
  String get prinMaxSizeRequired => 'Sĩ số tối đa (1–60) *';

  @override
  String get prinSchoolYearRequired => 'Năm học (YYYY-YYYY) *';

  @override
  String get prinCampusLabel => 'Cơ sở / Phân hiệu';

  @override
  String get prinCreateClassroomSubmit => 'Tạo lớp học';

  @override
  String prinAssignHomeroomTitle(String className) {
    return 'Phân công GVCN · $className';
  }

  @override
  String get prinUnassignCurrentHomeroom => 'Bỏ phân công GVCN hiện tại';

  @override
  String get prinNoEligibleTeachers => 'Chưa có danh sách giáo viên đủ điều kiện.';

  @override
  String get prinCurrentChip => 'Hiện tại';

  @override
  String get prinTileAlerts => 'Cảnh báo';

  @override
  String get prinTileAttendance => 'Điểm danh';

  @override
  String get prinTileKitchenStock => 'Bếp & Kho';

  @override
  String get prinOpsDrilldownHeader => 'Tra cứu nhanh theo phân hệ (Chỉ đọc)';

  @override
  String prinOpenIncidentsBannerTitle(int count) {
    return 'Có $count sự cố an ninh cổng chưa đóng';
  }

  @override
  String get prinOpenIncidentsBannerMsg =>
      'Chạm vào sự cố để xem đầy đủ diễn biến, ghi chỉ đạo quản lý hoặc đóng sự cố.';

  @override
  String prinLiveGateHeader(String date) {
    return 'Trực cổng trực tiếp ($date)';
  }

  @override
  String get prinKpiGateStudents => 'Học sinh qua cổng';

  @override
  String prinGateRemainingDeparted(int remaining, int departed) {
    return 'Đang trong trường: $remaining · Đã về: $departed';
  }

  @override
  String get prinKpiPickupSchedule => 'Lịch đón trả';

  @override
  String prinCompletedCountShort(int count) {
    return '$count xong';
  }

  @override
  String prinWaitingPickupCount(int count) {
    return 'Đang chờ đón: $count';
  }

  @override
  String get prinKpiVisitorsInside => 'Khách trong trường';

  @override
  String get prinKpiOpenIncidents => 'Sự cố đang mở';

  @override
  String prinGateIncidentsHeader(int count) {
    return 'Sự cố an ninh cổng ($count)';
  }

  @override
  String get prinNoClosedIncidents => 'Chưa có sự cố an ninh đã đóng trong danh sách.';

  @override
  String get prinNoOpenIncidents => 'Hiện không có sự cố an ninh nào đang mở.';

  @override
  String prinReportedByDate(String reporter, String date) {
    return 'Báo cáo bởi: $reporter · $date';
  }

  @override
  String prinAcknowledgedByChip(String name) {
    return 'Đã tiếp nhận bởi $name';
  }

  @override
  String prinDirectivesCountChip(int count) {
    return '$count chỉ đạo';
  }

  @override
  String get prinViewAndInstructBtn => 'Xem & Chỉ đạo';

  @override
  String get prinAcknowledgeAlertBtn => 'Tiếp nhận cảnh báo';

  @override
  String get prinCloseIncidentBtn => 'Đóng sự cố';

  @override
  String get prinSeveritySerious => 'Nghiêm trọng';

  @override
  String get prinSeverityNormal => 'Thông thường';

  @override
  String get prinStudentStatusCurrentlyEnrolled => 'Đang theo học';

  @override
  String prinChangeStudentStatusTitle(String studentName) {
    return 'Đổi trạng thái · $studentName';
  }

  @override
  String get prinChangeReasonLabel => 'Lý do thay đổi';

  @override
  String get prinSaveStatusBtn => 'Lưu trạng thái';

  @override
  String get prinErrSelectTargetClass => 'Vui lòng chọn lớp chuyển đến.';

  @override
  String get prinErrTransferReason => 'Vui lòng nhập lý do chuyển lớp.';

  @override
  String get prinErrTransferFailed => 'Không thể chuyển lớp học sinh.';

  @override
  String prinTransferStudentTitle(String studentName) {
    return 'Chuyển lớp · $studentName';
  }

  @override
  String prinCurrentClassLabel(String className) {
    return 'Lớp hiện tại: $className';
  }

  @override
  String get prinSelectTargetClassLabel => 'Chọn lớp chuyển đến *';

  @override
  String get prinTransferReasonRequired => 'Lý do chuyển lớp *';

  @override
  String get prinTransferringBtn => 'Đang chuyển lớp...';

  @override
  String get prinConfirmTransferBtn => 'Xác nhận chuyển lớp';

  @override
  String get prinAlertsSheetTitle => 'Cảnh báo điều hành';

  @override
  String prinDateLabel(String date) {
    return 'Ngày $date';
  }

  @override
  String get prinAlertsLoadError => 'Không thể tải dữ liệu cảnh báo';

  @override
  String get prinAlertsEmptyToday => 'Chưa có dữ liệu cảnh báo cho hôm nay.';

  @override
  String get prinFilterKitchen => 'Bếp ăn';

  @override
  String get prinFilterPickup => 'Đón trả';

  @override
  String get prinFilterOverdue => 'Quá hạn';

  @override
  String get prinFilterAllLevels => 'Mọi mức';

  @override
  String get prinNoMatchingAlertsTitle => 'Không có cảnh báo khớp bộ lọc';

  @override
  String get prinNoMatchingAlertsMsg => 'Thử chuyển bộ lọc về Tất cả để xem toàn bộ cảnh báo hôm nay.';

  @override
  String get prinNoAlertsToHandle => 'Hiện không ghi nhận cảnh báo điều hành nào cần xử lý.';

  @override
  String prinAlertsSecHeader(int count) {
    return 'An ninh cổng ($count)';
  }

  @override
  String get prinStatusOpenShort => 'Mở';

  @override
  String prinAlertsHrHeader(int count) {
    return 'Nhân sự & Ca trực ($count)';
  }

  @override
  String prinAlertShortageTitle(String className) {
    return 'Thiếu GV: $className';
  }

  @override
  String prinAlertShortageSubtitle(int present, int required, int missing) {
    return 'Hiện diện $present/$required GV (thiếu $missing)';
  }

  @override
  String prinAlertUncoveredShiftTitle(String shiftType) {
    return 'Ca trực trống: $shiftType';
  }

  @override
  String prinAlertHeldInspectionTitle(String mealType) {
    return 'Kiểm thực bị giữ: $mealType';
  }

  @override
  String prinDateAndInspector(String date, String inspector) {
    return 'Ngày $date · $inspector';
  }

  @override
  String prinAlertAllergyTitle(String studentName) {
    return 'Cảnh báo dị ứng: $studentName';
  }

  @override
  String prinAlertAllergyDish(String dish, String matched) {
    return 'Món $dish ($matched)';
  }

  @override
  String prinAlertDiscrepancyTitle(String className) {
    return 'Lệch suất ăn: $className';
  }

  @override
  String prinAlertNearExpiryTitle(String ingredient) {
    return 'Kho cận/hết hạn: $ingredient';
  }

  @override
  String prinQtyUnitExpColon(Object qty, String unit, String date) {
    return '$qty $unit · HSD: $date';
  }

  @override
  String prinAlertPendingKitchenReqTitle(String title) {
    return 'Đề xuất bếp chờ duyệt: $title';
  }

  @override
  String prinAlertsKitchenHeader(int count) {
    return 'Bếp ăn & An toàn thực phẩm ($count)';
  }

  @override
  String prinAlertsPickupHeader(int count) {
    return 'Trẻ đang chờ đón tại lớp ($count lớp)';
  }

  @override
  String prinPickupClassSummary(int waiting, int pickedUp, int absent) {
    return 'Đang chờ đón: $waiting bé · Đã đón: $pickedUp · Vắng: $absent';
  }

  @override
  String prinCountChildren(int count) {
    return '$count bé';
  }

  @override
  String prinAlertsOverdueHeader(int count) {
    return 'Phê duyệt & Nhiệm vụ quá hạn ($count)';
  }

  @override
  String prinDueDateLabel(String date) {
    return 'Hạn: $date';
  }

  @override
  String prinCreatedDateLabel(String date) {
    return 'Tạo lúc: $date';
  }

  @override
  String get prinOpenApprovalCenterBtn => 'Mở Trung tâm Phê duyệt';

  @override
  String prinActivatedByLabel(String name) {
    return 'Kích hoạt bởi: $name';
  }

  @override
  String prinEmergencyBannerTitle(String title) {
    return 'KHẨN CẤP: $title';
  }

  @override
  String get prinActivationDetailsLabel => 'Thông tin kích hoạt';

  @override
  String get prinTagSecurity => 'AN NINH';

  @override
  String prinRollingSecurityTitle(int count) {
    return '$count sự cố an ninh cổng đang mở';
  }

  @override
  String get prinRollingSecuritySub => 'Mở tab Điều hành để tiếp nhận và theo dõi xử lý.';

  @override
  String get prinTagHr => 'NHÂN SỰ';

  @override
  String prinRollingHrTitle(int count) {
    return 'Thiếu $count giáo viên đứng lớp hôm nay';
  }

  @override
  String get prinRollingHrSub => 'Kiểm tra phân công lớp học và điều phối nhân sự thay thế.';

  @override
  String get prinTagKitchen => 'BẾP ĂN';

  @override
  String prinRollingKitchenTitle(int count) {
    return 'Có $count sai lệch suất ăn bán trú';
  }

  @override
  String get prinRollingKitchenSub => 'Đối chiếu thực đơn và số suất thực nhận tại các lớp.';

  @override
  String get prinTagOverdue => 'QUÁ HẠN';

  @override
  String prinRollingOverdueSub(int days) {
    return 'Quá hạn $days ngày — cần xử lý ưu tiên.';
  }

  @override
  String get prinQuickAssignTasks => 'Giao việc';

  @override
  String get prinQuickClassNotices => 'Thông báo lớp';

  @override
  String get prinQuickInternalDirective => 'Chỉ đạo nội bộ';

  @override
  String get prinQuickNotifications => 'Thông báo';

  @override
  String get prinKpiTodayAttendance => 'Sĩ số đi học hôm nay';

  @override
  String prinRateAndClasses(int rate, int classes) {
    return '$rate% · $classes lớp';
  }

  @override
  String get prinKpiCareAndPickup => 'Chăm sóc & Đón trả';

  @override
  String prinRatioClasses(int done, int total) {
    return '$done/$total lớp';
  }

  @override
  String prinWaitingPickupChildren(int count) {
    return 'Đang chờ đón: $count bé';
  }

  @override
  String get prinKpiBoardingSample => 'Bán trú & Mẫu 24h';

  @override
  String prinRatioServings(int cooked, int planned) {
    return '$cooked/$planned suất';
  }

  @override
  String get prinSample24hDone => 'Đã lưu đủ mẫu 24h';

  @override
  String get prinSample24hCheck => 'Cần kiểm tra lưu mẫu 24h';

  @override
  String get prinKpiStaffPresent => 'Nhân sự hiện diện';

  @override
  String prinMissingTeachersShort(int count) {
    return 'Thiếu $count GV đứng lớp';
  }

  @override
  String get prinFullTeacherCoverage => 'Đủ giáo viên đứng lớp';

  @override
  String get prinKpiMonthlyTuition => 'Thu học phí tháng';

  @override
  String prinCollectedRateOfBilled(int rate, String billed) {
    return 'Đạt $rate% / $billed';
  }

  @override
  String get prinKpiOverdueDebt => 'Công nợ quá hạn';

  @override
  String prinNetCashflowSubtitle(String amount) {
    return 'Dòng tiền ròng: $amount';
  }

  @override
  String get prinKpiNetPayrollPool => 'Quỹ lương thực lĩnh';

  @override
  String prinPendingSlipsSubtitle(int count) {
    return 'Chờ duyệt: $count phiếu';
  }

  @override
  String get prinExcusedShort => 'Có phép';

  @override
  String get prinAbsentUnmarkedShort => 'Vắng/Chưa ĐD';

  @override
  String get prinTodayAttendanceBreakdown => 'Phân bổ chuyên cần hôm nay';

  @override
  String prinAttendanceMeterSubtitle(int done, int total, int pickedUp) {
    return 'Điểm danh xong $done/$total lớp · Đã đón $pickedUp bé';
  }

  @override
  String get prinSectionFinancePayroll => 'Tài chính & Quỹ lương';

  @override
  String prinTuitionCollectionBreakdown(String period) {
    return 'Cơ cấu thu học phí tháng $period';
  }

  @override
  String prinAchievedPercent(int rate) {
    return 'Đạt $rate%';
  }

  @override
  String get prinCollectedLabel => 'Đã thu';

  @override
  String get prinRemainingReceivable => 'Còn phải thu';

  @override
  String get prinSectionAcademicBoarding => 'Chuyên môn, Chăm sóc & Bán trú';

  @override
  String get prinSectionAttendanceBoardingHr => 'Sĩ số, Bán trú & Nhân sự';

  @override
  String get prinTypePayrollShort => 'Lương';

  @override
  String get prinTypeProfileShort => 'Hồ sơ';

  @override
  String get prinDecisionHistoryTitle => 'Lịch sử quyết định (Chỉ đọc)';

  @override
  String get prinDecisionHistorySubtitle => 'Ghi nhận 50 quyết định duyệt / từ chối gần nhất';

  @override
  String get prinDecisionHistoryEmptyTitle => 'Chưa có lịch sử phê duyệt';

  @override
  String get prinDecisionHistoryEmptyMsg => 'Các quyết định duyệt hoặc từ chối sẽ được lưu tự động tại đây.';

  @override
  String get prinRange7Days => '7 ngày';

  @override
  String get prinRange30Days => '30 ngày';

  @override
  String get prinNoMatchingDecisionsTitle => 'Không có quyết định khớp bộ lọc';

  @override
  String get prinNoMatchingDecisionsMsg => 'Thử mở rộng khoảng thời gian hoặc chọn loại hồ sơ Tất cả.';

  @override
  String get prinShowingLabel => 'Hiển thị';

  @override
  String prinDecisionsCountRatio(int shown, int total) {
    return '$shown/$total quyết định';
  }

  @override
  String get prinStatusReopened => 'Mở lại';

  @override
  String prinHeroAttendanceHeadline(int rate, int attended, int total) {
    return '$rate% · $attended/$total bé';
  }

  @override
  String get prinHeroVpEyebrow => 'CHUYÊN CẦN & BÁN TRÚ HÔM NAY';

  @override
  String get prinHeroExecEyebrow => 'VẬN HÀNH TOÀN TRƯỜNG HÔM NAY';

  @override
  String prinHeroVpSubtitle(int done, int total, String menu) {
    return '$done/$total lớp điểm danh xong · $menu';
  }

  @override
  String prinHeroExecSubtitle(int waiting, int done, int total) {
    return 'Chờ đón: $waiting bé · $done/$total lớp điểm danh xong';
  }

  @override
  String prinCountClasses(int count) {
    return '$count lớp';
  }

  @override
  String get prinStatAttendanceRate => 'Chuyên cần';

  @override
  String get prinStatCollected => 'Thực thu';

  @override
  String get prinPersonalUtilitiesHeader => 'Tiện ích cá nhân';

  @override
  String get prinMyTimekeepingTitle => 'Chấm công cá nhân';

  @override
  String get prinMyTimekeepingSub => 'Theo dõi lượt chấm công và bù công trong tháng';

  @override
  String get prinWeeklyScheduleTitle => 'Lịch phân công tuần';

  @override
  String get prinWeeklyScheduleSub => 'Xem lịch công tác và ca trực đã phân công';

  @override
  String get prinInternalNoticesTitle => 'Thông báo nội bộ';

  @override
  String get prinInternalNoticesSub => 'Đọc bản tin và chỉ đạo nội bộ toàn trường';

  @override
  String get prinPrevMonthTooltip => 'Tháng trước';

  @override
  String prinMonthPeriodLabel(String period) {
    return 'Tháng $period';
  }

  @override
  String get prinNextMonthTooltip => 'Tháng sau';

  @override
  String get prinBackToClassList => 'Quay lại danh sách lớp';

  @override
  String get prinAttDrilldownTitle => 'Điểm danh toàn trường (Chỉ đọc)';

  @override
  String get prinUnmarkedShort => 'Chưa ĐD';

  @override
  String get prinByAgeGroupHeader => 'Theo khối độ tuổi';

  @override
  String get prinNurseryBlockFallback => 'Khối Nhà trẻ';

  @override
  String prinAttendedChildrenRatio(int attended, int enrolled) {
    return '$attended/$enrolled bé đi học';
  }

  @override
  String get prinKindergartenBlockFallback => 'Khối Mẫu giáo';

  @override
  String prinAttendanceByClassHeader(int count) {
    return 'Điểm danh từng lớp ($count)';
  }

  @override
  String get prinNoClassAttendanceSummary => 'Chưa có bảng chi tiết điểm danh theo lớp.';

  @override
  String prinClassAttSummaryRow(int attended, int enrolled, int absent, int unmarked) {
    return 'Có mặt $attended/$enrolled · Vắng $absent · Chưa ĐD $unmarked';
  }

  @override
  String get prinNoClassAttendanceDetail => 'Chưa có dữ liệu điểm danh lớp.';

  @override
  String prinAttendanceExceptionsHeader(int count) {
    return 'Ngoại lệ điểm danh ($count)';
  }

  @override
  String get prinAllStudentsOnTime => 'Tất cả học sinh lớp này đều đi học đúng giờ.';

  @override
  String prinArrivedAtTime(String time) {
    return 'Đến lúc $time';
  }

  @override
  String get prinFinDrilldownTitle => 'Tài chính tổng hợp (Chỉ đọc)';

  @override
  String get prinFinPartialError => 'Một phần dữ liệu tài chính chưa tải được';

  @override
  String get prinCollectedThisPeriod => 'Đã thu kỳ này';

  @override
  String prinTotalBilledSubtitle(String amount) {
    return 'Tổng thu: $amount';
  }

  @override
  String prinOverdueAmountSubtitle(String amount) {
    return 'Quá hạn: $amount';
  }

  @override
  String prinTuitionByClassHeader(int count) {
    return 'Thu học phí theo lớp ($count)';
  }

  @override
  String prinClassInvoiceCount(String className, int count) {
    return '$className ($count HĐ)';
  }

  @override
  String prinTuitionDebtsHeader(int count) {
    return 'Công nợ học phí cần theo dõi ($count)';
  }

  @override
  String get prinDebtInvoicesStat => 'Hóa đơn nợ';

  @override
  String get prinTotalDebtStat => 'Tổng nợ';

  @override
  String get prinNoDebtInvoices => 'Không có hóa đơn học phí tồn nợ trong kỳ này.';

  @override
  String prinPeriodLabel(String period) {
    return 'Kỳ $period';
  }

  @override
  String prinPeriodDueDate(String period, String dueDate) {
    return 'Kỳ $period · Hạn $dueDate';
  }

  @override
  String get prinHrDrilldownTitle => 'Nhân sự toàn trường (Chỉ đọc)';

  @override
  String get prinHrPartialError => 'Một phần dữ liệu nhân sự chưa tải được';

  @override
  String get prinStaffTimekeepingTodayHeader => 'Chấm công nhân sự hôm nay';

  @override
  String get prinNotCheckedInShort => 'Chưa chấm';

  @override
  String get prinStaffOnLeaveToday => 'Nhân sự đang nghỉ phép trong ngày';

  @override
  String prinCountPeople(int count) {
    return '$count người';
  }

  @override
  String get prinShortagesAndDutiesHeader => 'Thiếu giáo viên & Ca trực trống';

  @override
  String get prinFullStaffingToday => 'Đủ giáo viên đứng lớp và ca trực trong ngày.';

  @override
  String prinPresentTeachersRatio(int present, int required) {
    return 'Hiện có $present/$required GV đứng lớp';
  }

  @override
  String prinShortageCountChip(int count) {
    return 'Thiếu $count';
  }

  @override
  String prinReplacementsHeader(int count) {
    return 'Điều động dạy thay ($count)';
  }

  @override
  String prinReplacementTitle(String replacement, String absent) {
    return '$replacement thay $absent';
  }

  @override
  String get prinTimekeepingExceptionsHeader => 'Ngoại lệ chấm công nhân sự';

  @override
  String prinRoleAndShift(String role, String shiftTime) {
    return '$role · Ca $shiftTime';
  }

  @override
  String get prinMissingClockInChip => 'Chưa chấm vào';

  @override
  String prinLateMinutesChip(int minutes) {
    return 'Muộn ${minutes}p';
  }

  @override
  String get prinAddInstructionTitle => 'Thêm chỉ đạo quản lý';

  @override
  String get prinInstructionContentRequired => 'Nội dung chỉ đạo xử lý *';

  @override
  String get prinInstructionDialogMsg =>
      'Chỉ đạo sẽ được lưu vào nhật ký sự cố để tổ bảo vệ và Ban Giám hiệu theo dõi.';

  @override
  String get prinSaveInstructionBtn => 'Lưu chỉ đạo';

  @override
  String get prinIncidentDetailTitle => 'Chi tiết sự cố an ninh';

  @override
  String get prinFieldIncidentLocation => 'Vị trí xảy ra';

  @override
  String get prinFieldIncidentTime => 'Thời điểm xảy ra';

  @override
  String get prinFieldReportedBy => 'Người báo cáo';

  @override
  String get prinFieldRelatedStudent => 'Học sinh liên quan';

  @override
  String get prinIncidentDescriptionLabel => 'Diễn biến sự cố';

  @override
  String get prinInitialGateActionLabel => 'Xử lý ban đầu tại cổng';

  @override
  String get prinIncidentResolutionTitle => 'Kết quả xử lý khi đóng sự cố';

  @override
  String prinManagementNotesHeader(int count) {
    return 'Chỉ đạo quản lý ($count)';
  }

  @override
  String get prinNoManagementNotes => 'Chưa có chỉ đạo quản lý nào cho sự cố này.';

  @override
  String get prinKitchenDrilldownTitle => 'Dinh dưỡng & Kho bếp (Chỉ đọc)';

  @override
  String get prinKitchenPartialError => 'Một phần dữ liệu bếp ăn chưa tải được';

  @override
  String get prinPlannedMealsStat => 'Kế hoạch';

  @override
  String get prinCookedMealsStat => 'Đã nấu';

  @override
  String get prinReceivedMealsStat => 'Lớp nhận';

  @override
  String prinKitchenBlockersTitle(int count) {
    return 'Lưu ý vận hành bếp ($count)';
  }

  @override
  String get prinRecommendedServingsStat => 'Suất đề xuất';

  @override
  String get prinCurrentMenuLabel => 'Thực đơn hiện hành';

  @override
  String get prinFoodAllergyStudentsLabel => 'Học sinh dị ứng thực phẩm';

  @override
  String get prinSample24hStatusLabel => 'Trạng thái lưu mẫu 24h';

  @override
  String get prinSample24hComplete => 'Đã lưu đủ';

  @override
  String get prinSample24hIncomplete => 'Chưa đủ mẫu';

  @override
  String prinClassMealProgressHeader(int count) {
    return 'Tiến độ suất ăn từng lớp ($count)';
  }

  @override
  String prinMealProgressSubtitle(int planned, String cooked, String delivered, String received) {
    return 'Báo: $planned · Nấu: $cooked · Giao: $delivered · Nhận: $received';
  }

  @override
  String get prinVarianceChip => 'Có lệch';

  @override
  String get prinMatchedChip => 'Khớp';

  @override
  String get prinMealSafetyHeader => 'Kiểm thực & Dị ứng theo bữa';

  @override
  String prinMealSafetySubtitle(int dishes, int conflicts) {
    return '$dishes món · Xung đột dị ứng: $conflicts';
  }

  @override
  String get prinInspectionPassedChip => 'Đạt kiểm thực';

  @override
  String get prinIncompleteChip => 'Chưa xong';

  @override
  String prinInventoryAlertsHeader(int count) {
    return 'Cảnh báo kho thực phẩm ($count)';
  }

  @override
  String get prinInventoryHealthyEmpty => 'Kho thực phẩm ổn định, chưa có lô cận hạn/tồn thấp.';

  @override
  String prinExpiredItemTitle(String name) {
    return 'Quá hạn: $name';
  }

  @override
  String prinQtyUnitExp(Object qty, String unit, String date) {
    return '$qty $unit · HSD $date';
  }

  @override
  String get prinExpiredChip => 'Hết hạn';

  @override
  String prinExpiringItemTitle(String name) {
    return 'Cận hạn: $name';
  }

  @override
  String get prinExpiringChip => 'Cận hạn';

  @override
  String prinLowStockItemTitle(String name) {
    return 'Tồn kho thấp: $name';
  }

  @override
  String prinLowStockSubtitle(Object stock, String unit, Object min) {
    return 'Hiện còn $stock $unit (ngưỡng $min)';
  }

  @override
  String get prinLowStockChip => 'Tồn thấp';

  @override
  String prinMenuDetailTitle(int week, String className) {
    return 'Thực đơn Tuần $week · $className';
  }

  @override
  String get prinFieldSchoolYear => 'Năm học';

  @override
  String get prinFieldCreatedBy => 'Người lập';

  @override
  String get prinFieldEffectiveRange => 'Áp dụng';

  @override
  String get prinFieldAllergensExcluded => 'Loại trừ dị nguyên';

  @override
  String get prinFieldMedicalNotes => 'Lưu ý y tế';

  @override
  String prinAllergyMedicalWarningsTitle(int count) {
    return 'Cảnh báo dị ứng / bệnh lý ($count)';
  }

  @override
  String prinDailyMenuBreakdownHeader(int count) {
    return 'Chi tiết thực đơn từng ngày ($count)';
  }

  @override
  String get prinNoDailyMenuItems => 'Thực đơn chưa có danh sách món theo ngày.';

  @override
  String get prinMealBreakfast => 'Bữa sáng';

  @override
  String get prinMealMorningSnack => 'Phụ sáng';

  @override
  String get prinMealLunch => 'Bữa trưa';

  @override
  String get prinMealAfternoonSnack => 'Phụ chiều';

  @override
  String get prinBackToListTooltip => 'Quay lại danh sách';

  @override
  String get prinSavedReportsSheetTitle => 'Báo cáo định kỳ đã lưu (Chỉ đọc)';

  @override
  String get prinSavedReportsEmptyTitle => 'Chưa có báo cáo định kỳ đã lưu';

  @override
  String get prinSavedReportsEmptyMsg => 'Các bản lưu báo cáo từ hệ thống sẽ hiển thị ở đây ở chế độ chỉ đọc.';

  @override
  String get prinNoSavedReportsInScope => 'Chưa có bản lưu báo cáo trong phạm vi xem.';

  @override
  String prinGeneratedByPrefix(String author) {
    return 'Lập bởi: $author';
  }

  @override
  String get prinStatusPublished => 'Đã công bố';

  @override
  String get prinStatusDraft => 'Bản nháp';

  @override
  String get prinNoSavedReportDetail => 'Không có nội dung chi tiết cho bản báo cáo này.';

  @override
  String get prinFieldReportType => 'Loại báo cáo';

  @override
  String get prinFieldReportPeriod => 'Kỳ báo cáo';

  @override
  String get prinFieldGeneratedBy => 'Người tạo';

  @override
  String get prinFieldSavedAt => 'Thời điểm lưu';

  @override
  String get prinSavedReportMetricsHeader => 'Chỉ số trong bản lưu';

  @override
  String get prinEmptyClassQuality => 'Chưa có dữ liệu chất lượng lớp học trong kỳ.';

  @override
  String prinAvgAttendanceCaption(String start, String end) {
    return 'Tỷ lệ đi học TB ($start – $end)';
  }

  @override
  String get prinCareLogSeriesLabel => 'Sổ chăm sóc';

  @override
  String get prinCareLogCaption => 'Tổng nhật ký chăm sóc đã ghi nhận';

  @override
  String prinCountFlaggedNotes(int count) {
    return '$count lưu ý';
  }

  @override
  String get prinClassAttendanceChartTitle => 'So sánh chuyên cần từng lớp';

  @override
  String get prinClassPrefixStrip => 'Lớp ';

  @override
  String prinClassQualityDetailHeader(int count) {
    return 'Chi tiết chất lượng theo lớp ($count)';
  }

  @override
  String prinClassQualityRowSub(int enrolled, int days) {
    return 'Sĩ số: $enrolled bé · $days ngày điểm danh';
  }

  @override
  String get prinPresentLateAbsentLabel => 'Có mặt / Đi muộn / Vắng';

  @override
  String get prinCareReportsRecordedLabel => 'Sổ chăm sóc đã ghi';

  @override
  String prinCareDaysAndFlags(int days, int flags) {
    return '$days ngày ($flags lưu ý)';
  }

  @override
  String prinFeedbackTotalPending(int total, int pending) {
    return '$total ($pending chờ xử lý)';
  }

  @override
  String get prinViewClassDetailBtn => 'Xem chi tiết lớp';

  @override
  String prinClassQualitySheetTitle(String className) {
    return 'Chất lượng lớp $className';
  }

  @override
  String prinPeriodDateRange(String start, String end) {
    return 'Kỳ $start – $end';
  }

  @override
  String get prinFieldClassEnrollment => 'Sĩ số lớp';

  @override
  String get prinFieldAttendanceDays => 'Số ngày điểm danh';

  @override
  String get prinFieldCareFlags => 'Lưu ý chăm sóc';

  @override
  String prinCountItems(int count) {
    return '$count mục';
  }

  @override
  String get prinEmptyAbsenceReport => 'Chưa có dữ liệu báo cáo vắng mặt học sinh.';

  @override
  String get prinAbsenceSummaryHeader => 'Tổng hợp vắng mặt & đi muộn';

  @override
  String get prinUnexcusedShort => 'Không phép';

  @override
  String prinFrequentAbsencesHeader(int count) {
    return 'Học sinh vắng / muộn nhiều ($count)';
  }

  @override
  String get prinNoStudentAbsences => 'Không có học sinh vắng mặt hoặc đi muộn trong kỳ.';

  @override
  String prinStudentAbsenceRowSub(int absent, int permitted, int late) {
    return 'Không phép: $absent · Có phép: $permitted · Muộn: $late';
  }

  @override
  String prinCountOccurrences(int count) {
    return '$count lượt';
  }

  @override
  String get prinEmptyDailyServings => 'Chưa có dữ liệu kế hoạch suất ăn hôm nay.';

  @override
  String prinDailyServingsHeader(String date) {
    return 'Suất ăn ngày $date';
  }

  @override
  String prinDailyServingsBanner(String date) {
    return 'Đang hiển thị số liệu suất ăn ngày hôm nay ($date) — độc lập với tháng báo cáo đang chọn.';
  }

  @override
  String get prinServingsByClassChartTitle => 'Suất ăn đề xuất theo lớp';

  @override
  String prinCountServings(int count) {
    return '$count suất';
  }

  @override
  String get prinServingsBreakdownHeader => 'Phân bổ suất ăn từng lớp';

  @override
  String prinClassServingRowSub(int present, int enrolled, int servings) {
    return 'Có mặt: $present/$enrolled · Suất đề xuất: $servings';
  }

  @override
  String get prinAttendanceCompleteChip => 'Đủ điểm danh';

  @override
  String get prinEmptyFinanceReport => 'Chưa có dữ liệu báo cáo tài chính cho tháng này.';

  @override
  String get prinTuitionByClassTitle => 'Thu học phí theo lớp';

  @override
  String prinCashflowChartTitle(String period) {
    return 'Cơ cấu thu chi kỳ $period';
  }

  @override
  String prinPercentAchievedShort(int pct) {
    return '$pct% đạt';
  }

  @override
  String get prinKpiTotalReceivable => 'Tổng phải thu';

  @override
  String prinCountInvoices(int count) {
    return '$count hóa đơn';
  }

  @override
  String get prinKpiCumulativeCollected => 'Đã thu lũy kế';

  @override
  String prinRemainingSubtitle(String amount) {
    return 'Còn lại: $amount';
  }

  @override
  String get prinKpiNetCashflow => 'Dòng tiền ròng';

  @override
  String prinIncomeSubtitle(String amount) {
    return 'Thu: $amount';
  }

  @override
  String get prinKpiMonthlyPayroll => 'Quỹ lương tháng';

  @override
  String prinCountPayslips(int count) {
    return '$count phiếu lương';
  }

  @override
  String get prinCashflowAccordionTitle => 'Cơ cấu dòng tiền trong kỳ';

  @override
  String prinCashflowAccordionSub(String period) {
    return 'Kỳ $period · Thu-Chi chi tiết';
  }

  @override
  String get prinRowTuitionIncome => 'Thu học phí';

  @override
  String get prinRowPayrollOutflow => 'Chi lương';

  @override
  String get prinRowProcurementOutflow => 'Chi mua sắm';

  @override
  String get prinRowRefundOutflow => 'Hoàn học phí';

  @override
  String prinInvoiceStatusTitle(String period) {
    return 'Trạng thái hóa đơn kỳ $period';
  }

  @override
  String prinCountTuitionInvoices(int count) {
    return '$count hóa đơn học phí';
  }

  @override
  String prinPaidCountChip(int count) {
    return '$count đủ';
  }

  @override
  String get prinRowTotalInvoices => 'Tổng hóa đơn';

  @override
  String get prinRowPaidFull => 'Đã đóng đủ';

  @override
  String get prinRowPartialPaid => 'Đóng một phần';

  @override
  String get prinRowUnpaid => 'Chưa đóng';

  @override
  String get prinClassTuitionAccordionTitle => 'Chi tiết học phí theo lớp';

  @override
  String prinClassesInPeriodSub(int count) {
    return '$count lớp trong kỳ';
  }

  @override
  String get prinRemainingTapDetail => 'Còn nợ · Chạm xem chi tiết';

  @override
  String prinClassTuitionSheetTitle(String className) {
    return 'Học phí lớp $className';
  }

  @override
  String prinPeriodInvoiceCount(String period, int count) {
    return 'Kỳ $period · $count hóa đơn';
  }

  @override
  String prinTuitionCollectedCaption(String period) {
    return 'Học phí đã thu · Kỳ $period';
  }

  @override
  String prinPercentOfPlan(int pct) {
    return '$pct% kế hoạch';
  }

  @override
  String get prinSeriesTotalOutflow => 'Tổng chi';

  @override
  String get prinOutflowCaption => 'Lương, vận hành, mua sắm & hoàn phí';

  @override
  String get prinSeriesNet => 'Ròng';

  @override
  String get prinNetCaption => 'Chênh lệch dòng tiền ghi nhận';

  @override
  String get prinPositiveNet => 'Dương';

  @override
  String get prinNegativeNet => 'Âm kỳ';

  @override
  String get prinBarShortTuition => 'Thu HP';

  @override
  String get prinBarShortOps => 'V.Hành';

  @override
  String get prinGateSecurityReportHeader => 'Tổng hợp an ninh cổng trường';

  @override
  String get prinEmptyGateSecurityReport => 'Chưa có số liệu báo cáo an ninh cổng trong tháng.';

  @override
  String get prinKpiGateCrossings => 'Lượt qua cổng';

  @override
  String prinGateInOutValue(int arrivals, int departures) {
    return '$arrivals vào / $departures ra';
  }

  @override
  String get prinKpiPickupHandovers => 'Bàn giao đón trả';

  @override
  String prinOtpPickupsSub(int count) {
    return 'Qua OTP: $count';
  }

  @override
  String get prinKpiVisitorsDeliveries => 'Khách & Giao hàng';

  @override
  String prinVisitorsDeliveriesVal(int visitors, int deliveries) {
    return '$visitors khách · $deliveries xe';
  }

  @override
  String prinShiftHandoversSub(int count) {
    return 'Bàn giao ca: $count';
  }

  @override
  String get prinKpiSecurityIncidents => 'Sự cố an ninh';

  @override
  String prinEmergencyCountSub(int count) {
    return 'Khẩn cấp: $count';
  }

  @override
  String prinHrAuditLogHeader(int count) {
    return 'Nhật ký kiểm toán nhân sự ($count)';
  }

  @override
  String get prinEmptyHrAuditLog => 'Không có bản ghi nhật ký kiểm toán HR trong khoảng thời gian này.';

  @override
  String get prinFieldAuditSource => 'Nguồn thao tác';

  @override
  String get prinInsufficientDataShort => 'Chưa đủ dữ liệu';

  @override
  String prinClassesIncludedCount(int included, int total) {
    return '$included/$total lớp có dữ liệu';
  }

  @override
  String prinAvgAttendanceBasisNote(int included, int total, String start, String end) {
    return 'Trung bình cộng trên $included/$total lớp có dữ liệu điểm danh ($start → $end)';
  }

  @override
  String get prinNoAttendanceRateBars =>
      'Các lớp trong kỳ chưa có tỷ lệ chuyên cần được ghi nhận. Xem chi tiết từng lớp bên dưới.';

  @override
  String prinContinuityBannerTitle(int count) {
    return 'Cảnh báo liên tục giáo viên ($count lớp)';
  }

  @override
  String prinContinuityBannerSub(int critical, int absent) {
    return '$critical lớp khuyết GV · $absent lớp có GV nghỉ hôm nay';
  }

  @override
  String get prinContinuityReconcileAction => 'Đồng bộ & xử lý thiếu GV';

  @override
  String get profileReqTitle => 'Yêu cầu cập nhật hồ sơ';

  @override
  String get profileReqCreateTitle => 'Cập nhật hồ sơ';

  @override
  String get profileReqNewButton => 'Tạo yêu cầu';

  @override
  String get profileReqEmptyTitle => 'Chưa có yêu cầu';

  @override
  String get profileReqEmptyMessage => 'Gửi thay đổi hồ sơ để nhà trường xét duyệt.';

  @override
  String get profileReqChangesHeader => 'Thay đổi đề xuất';

  @override
  String get profileReqReviewNote => 'Phản hồi nhà trường';

  @override
  String get profileReqPrefillWarning => 'Không tải được hồ sơ hiện tại. Bạn vẫn có thể nhập thay đổi.';

  @override
  String get profileReqFormIntro => 'Nhà trường chỉ nhận những mục bạn sửa.';

  @override
  String get profileReqAddress => 'Địa chỉ';

  @override
  String get profileReqBloodType => 'Nhóm máu';

  @override
  String get profileReqBloodTypeUnset => 'Chưa xác định';

  @override
  String get profileReqAllergies => 'Danh sách dị ứng';

  @override
  String get profileReqAllergiesHint => 'Ngăn cách các dị nguyên bằng dấu phẩy';

  @override
  String get profileReqDisease => 'Bệnh nền / lưu ý y tế';

  @override
  String get profileReqEmergencySection => 'Liên hệ khẩn cấp';

  @override
  String get profileReqEmergencyName => 'Họ tên người liên hệ';

  @override
  String get profileReqEmergencyPhone => 'Số điện thoại khẩn cấp';

  @override
  String get profileReqPickersSection => 'Người được phép đón';

  @override
  String get profileReqAddPicker => 'Thêm người đón';

  @override
  String get profileReqRemovePicker => 'Xóa người đón';

  @override
  String get profileReqPickerName => 'Họ tên người đón';

  @override
  String get profileReqPickerPhone => 'Số điện thoại';

  @override
  String get profileReqPickerRelation => 'Quan hệ với bé';

  @override
  String get profileReqSubmit => 'Gửi yêu cầu duyệt';

  @override
  String get profileReqSubmitSuccess => 'Đã gửi yêu cầu. Nhà trường duyệt trước khi áp dụng.';

  @override
  String get profileReqNoChangesError => 'Chưa có thay đổi.';

  @override
  String get profileReqInvalidPickerError => 'Tối đa 10 người đón. Mỗi người cần họ tên hợp lệ.';

  @override
  String get profileReqFieldFullName => 'Họ và tên';

  @override
  String get profileReqFieldBirthDate => 'Ngày sinh';

  @override
  String get profileReqFieldGender => 'Giới tính';

  @override
  String get profileReqFieldAddress => 'Địa chỉ';

  @override
  String get profileReqFieldNationality => 'Quốc tịch';

  @override
  String get profileReqFieldEthnicity => 'Dân tộc';

  @override
  String get profileReqFieldBirthPlace => 'Nơi sinh';

  @override
  String get profileReqFieldHealthInsuranceCode => 'Mã BHYT';

  @override
  String get profileReqFieldBloodType => 'Nhóm máu';

  @override
  String get profileReqFieldAllergies => 'Dị ứng';

  @override
  String get profileReqFieldDisease => 'Bệnh nền';

  @override
  String get profileReqFieldEmergencyContact => 'Liên hệ khẩn cấp';

  @override
  String get profileReqFieldAuthorizedPickers => 'Người được phép đón';

  @override
  String get profileReqPickerVehicleType => 'Loại phương tiện';

  @override
  String get profileReqPickerVehiclePlate => 'Biển số xe';

  @override
  String rdProfReqCompare(String oldVal, String newVal) {
    return '$oldVal → $newVal';
  }

  @override
  String get rdProfReqCurrentEmpty => 'Chưa cập nhật';

  @override
  String get rdProfReqPreviewTitle => 'Xem lại thay đổi';

  @override
  String get rdProfReqPreviewSubtitle => 'Kiểm tra các thay đổi trước khi gửi.';

  @override
  String get rdProfReqConfirmSubmit => 'Xác nhận gửi yêu cầu';

  @override
  String get rdProfReqFieldFullName => 'Họ và tên bé';

  @override
  String get rdProfReqFieldBirthDate => 'Ngày sinh';

  @override
  String get rdProfReqFieldGender => 'Giới tính';

  @override
  String get rdProfReqFieldNationality => 'Quốc tịch';

  @override
  String get rdProfReqFieldEthnicity => 'Dân tộc';

  @override
  String get rdProfReqFieldBirthPlace => 'Nơi sinh';

  @override
  String get ptUpPersonalNotRecorded => 'Chưa có ghi nhận riêng cho bé';

  @override
  String get ptUpClassCareSharedTitle => 'Sổ lớp';

  @override
  String ptUpClassCareSharedBy(String name, String time) {
    return '$name gửi lúc $time';
  }

  @override
  String get ptUpPersonalCareLoadError => 'Chưa tải được nhật ký riêng của bé';

  @override
  String get ptUpClassCareLoadError => 'Chưa tải được báo cáo chung của lớp';

  @override
  String get ptUpHandoverConfirmedTitle => 'Đã đón về';

  @override
  String ptUpHandoverConfirmedSub(String picker, String time) {
    return '$picker đón lúc $time';
  }

  @override
  String ptUpScheduledPickupSub(String picker, String time) {
    return 'Lịch đón hôm nay: $picker ($time)';
  }

  @override
  String get ptUpPickupStatusUnverified => 'Chưa xác minh được trạng thái bàn giao hôm nay';

  @override
  String get ptUpOpenChildProfile => 'Xem hồ sơ bé';

  @override
  String get ptUpCareFilterToday => 'Hôm nay';

  @override
  String get ptUpCareFilterYesterday => 'Hôm qua';

  @override
  String get ptUpCareFilterPickDate => 'Chọn ngày';

  @override
  String get ptUpCareFilterHistory => 'Lịch sử';

  @override
  String get ptUpCareEmptyTodayTitle => 'Hôm nay chưa có sổ';

  @override
  String get ptUpCareEmptyTodaySub => 'Giáo viên sẽ cập nhật sau giờ sinh hoạt.';

  @override
  String get ptUpCareViewHistoryBtn => 'Xem lịch sử';

  @override
  String ptUpCareProgressDateTitle(String date) {
    return 'Ghi nhận ngày $date';
  }

  @override
  String ptUpCarePersonalCountBadge(int count) {
    return 'Nhật ký riêng: $count/4 mục';
  }

  @override
  String get ptUpCareClassAvailableBadge => 'Đã có sổ lớp';

  @override
  String get ptUpCareClassPendingBadge => 'Chưa có sổ lớp';

  @override
  String get ptUpAttFutureDay => 'Chưa đến ngày học';

  @override
  String get ptUpAttWeekendDay => 'Ngày nghỉ cuối tuần';

  @override
  String get ptUpAttOpenSameDayCare => 'Xem Sổ bé ngày này';

  @override
  String get ptUpAttViewLeaveList => 'Đơn xin nghỉ đã gửi';

  @override
  String get ptUpLeaveContactSchoolToCancel => 'Cần hủy hoặc đổi ngày nghỉ? Hãy liên hệ giáo viên hoặc nhà trường.';

  @override
  String get ptUpLeaveReviewTitle => 'Kiểm tra đơn trước khi gửi';

  @override
  String get ptUpLeaveConfirmSubmit => 'Xác nhận gửi đơn';

  @override
  String get ptUpPickupSectionToday => 'Lịch đón và bàn giao';

  @override
  String get ptUpPickupSectionHistory => 'Lịch sử bàn giao gần đây';

  @override
  String get ptUpPickupVerifiedOtpBadge => 'Đã xác minh OTP';

  @override
  String ptUpPickupHandoverNote(String note) {
    return 'Ghi chú bàn giao: $note';
  }

  @override
  String get ptUpMenuAllergyUnverifiedTitle => 'Chưa xác minh được hồ sơ dị ứng của bé';

  @override
  String get ptUpMenuAllergyUnverifiedBody => 'Thử tải lại. Nếu chưa xác minh được, hãy hỏi giáo viên trước bữa ăn.';

  @override
  String get ptUpMenuNoAllergyRecorded => 'Hồ sơ hiện tại chưa ghi nhận dị ứng thực phẩm cho bé.';

  @override
  String get ptUpHealthTodaySectionTitle => 'Ghi nhận sức khỏe hôm nay';

  @override
  String get ptUpHealthTodayEmpty => 'Hôm nay chưa có lưu ý sức khỏe riêng cho bé.';

  @override
  String get ptUpHealthTodayLoadError => 'Chưa tải được ghi nhận sức khỏe trong ngày.';

  @override
  String get ptUpTuitionAllPeriods => 'Tất cả các kỳ';

  @override
  String ptUpProfileReviewerMeta(String reviewer, String time) {
    return 'Người xử lý: $reviewer • $time';
  }

  @override
  String get ptUpMenuParentGroupChild => 'Hồ sơ và sức khỏe';

  @override
  String get ptUpMenuParentGroupDaily => 'Sinh hoạt lớp';

  @override
  String get ptUpMenuParentGroupFinance => 'Tài chính';

  @override
  String get ptUpMenuParentGroupComms => 'Trao đổi và hỗ trợ';

  @override
  String get ptUpMenuParentGroupAccount => 'Tài khoản';

  @override
  String get ptUpMenuTeacherGroupAccount => 'Tài khoản';

  @override
  String get ptUpTeacherChecklistCareTitle => 'Gửi sổ chăm sóc lớp';

  @override
  String ptUpTeacherChecklistCareDoneSub(String time, int count) {
    return 'Đã gửi sổ lớp lúc $time ($count/4 mục chung)';
  }

  @override
  String get ptUpTeacherChecklistCareTodoSub => 'Chưa gửi báo cáo chăm sóc chung hôm nay';

  @override
  String get ptUpTeacherChecklistUnverifiedSub => 'Chưa kiểm tra được — chạm để mở hoặc thử lại';

  @override
  String get ptUpTeacherTagUnverified => 'Chưa xác minh';

  @override
  String ptUpTeacherTagUnmarked(int count) {
    return 'Chưa ĐD $count';
  }

  @override
  String get ptUpTeacherTagAllAbsent => 'Cả lớp nghỉ';

  @override
  String ptUpTeacherChecklistPartialSummary(int todo, int unverified) {
    return 'Còn $todo việc • $unverified mục chưa xác minh';
  }

  @override
  String ptUpTeacherHeadcountRecordedOnly(int recorded) {
    return 'Đã ghi nhận $recorded bé (chưa tải được tổng sĩ số)';
  }

  @override
  String ptUpTeacherDepartedBadge(int count) {
    return 'Đã đón về: $count';
  }

  @override
  String ptUpTeacherLateIncludedNote(int count) {
    return 'Trong đó $count bé đi muộn';
  }

  @override
  String get ptUpTeacherPendingLeavesCrossCheckTitle => 'Đơn nghỉ học sinh cần đối chiếu';

  @override
  String ptUpTeacherPendingLeavesCrossCheckSub(int count) {
    return '$count đơn đang chờ BGH xem xét — đối chiếu sĩ số lớp';
  }

  @override
  String get ptUpTeacherDietaryStaleWarning =>
      'Không làm mới được cảnh báo dị ứng — đang hiển thị dữ liệu lần trước. Hãy tải lại trước giờ ăn.';

  @override
  String get ptUpRosterDietaryErrorTitle => 'Chưa tải được danh sách dị ứng của lớp';

  @override
  String get ptUpStudentEmergencySection => 'Liên hệ khẩn cấp & người đón';

  @override
  String get ptUpAttSearchHint => 'Tên hoặc mã học sinh';

  @override
  String ptUpAttFilterUnmarked(int count) {
    return 'Chưa điểm danh ($count)';
  }

  @override
  String ptUpAttMarkUnmarkedPresent(int count) {
    return 'Đánh dấu Có mặt ($count bé chưa ghi)';
  }

  @override
  String get ptUpAttUndoBulkDraft => 'Hoàn tác chọn nhanh';

  @override
  String get ptUpAttEmptyFilter => 'Không có học sinh khớp bộ lọc hiện tại.';

  @override
  String get ptUpLeaveAttLoadFailed => 'Chưa tải được điểm danh hôm nay để đối chiếu.';

  @override
  String get ptUpLeaveApprovedNeedsSync =>
      'Đơn đã được BGH duyệt — cần đối chiếu và ghi nhận Nghỉ có phép trên bảng điểm danh.';

  @override
  String ptUpLeaveApprovedMismatch(String status) {
    return 'Đơn đã duyệt nghỉ nhưng điểm danh đang ghi: $status — cần kiểm tra lại.';
  }

  @override
  String get ptUpLeaveOpenClassAttendance => 'Mở điểm danh lớp';

  @override
  String get ptUpCareAllergyUnverifiedNotice =>
      'Chưa tải được nguồn dị ứng tự động — vui lòng đối chiếu hồ sơ sức khỏe của bé trước giờ ăn.';

  @override
  String ptUpCareNoteActionFor(String name) {
    return 'Lưu ý riêng cho $name';
  }

  @override
  String ptUpCarePersonalLogActionFor(String name) {
    return 'Nhật ký chăm sóc riêng của $name';
  }

  @override
  String ptUpPickupScheduledPickerLabel(String name, String relation) {
    return 'Dự kiến đón: $name ($relation)';
  }

  @override
  String get ptUpMealDailyLoadFailed => 'Chưa tải được số liệu suất ăn chi tiết của ngày này.';

  @override
  String ptUpAnnouncementAudienceNote(String className) {
    return 'Phụ huynh · $className';
  }

  @override
  String get ptUpChatSentConfirmed => 'Đã gửi';

  @override
  String get ptUpMenuTeacherStaffTimekeeping => 'Chấm công giáo viên';

  @override
  String get ptUpMenuTeacherStaffLeave => 'Xin nghỉ cá nhân';

  @override
  String get ptUpSectionRefreshFailed => 'Chưa làm mới được mục này — đang hiển thị dữ liệu trước đó.';

  @override
  String get ptUpRfidCheckInBadge => 'Quẹt thẻ RFID';

  @override
  String get ptUpDeviceCheckInBadge => 'Thiết bị chấm';

  @override
  String get ptUpSkipAfternoonSnackBadge => 'Đón sớm · Cắt bữa xế';

  @override
  String get ptUpIdCardOnFileBadge => 'Đã lưu CCCD';

  @override
  String get ptUpQuickAddPickerBtn => 'Thêm người đón';

  @override
  String get ptUpQuickAddPickerTitle => 'Thêm người đón';

  @override
  String get ptUpQuickAddPickerSubtitle => 'Nhà trường duyệt trước khi đón bé.';

  @override
  String get ptUpPickerFullNameField => 'Họ tên';

  @override
  String get ptUpPickerRelationField => 'Quan hệ';

  @override
  String get ptUpPickerPhoneField => 'Số điện thoại';

  @override
  String get ptUpPickerIdCardField => 'Số CCCD (4 số cuối hoặc đủ số)';

  @override
  String get ptUpPickerVehiclePlateField => 'Biển số xe';

  @override
  String get ptUpPickerSubmitBtn => 'Lưu & Gửi duyệt người đón';

  @override
  String get ptUpPickerSavedSuccess => 'Đã gửi người đón tới nhà trường.';

  @override
  String get ptUpPickerErrNameRequired => 'Nhập họ tên người đón (tối đa 120 ký tự).';

  @override
  String get ptUpPickerErrPhoneInvalid => 'SĐT cần 8–15 chữ số.';

  @override
  String get ptUpPickerErrIdCardInvalid => 'Nhập 4 số cuối, 9 hoặc 12 số.';

  @override
  String get ptUpHandoverSkipSnackTitle => 'Cắt bữa xế';

  @override
  String get ptUpHandoverSkipSnackSubtitle => 'Tự báo Bếp giảm suất ăn xế hôm nay.';

  @override
  String get ptUpStudentAttHistoryTooltip => 'Điểm danh 30 ngày';

  @override
  String ptUpStudentAttHistoryTitle(String name) {
    return '30 ngày gần đây · $name';
  }

  @override
  String ptUpStudentAttHistorySummary(int present, int absent, int rfid) {
    return 'Có mặt: $present · Vắng: $absent · Quẹt thẻ: $rfid';
  }

  @override
  String ptUpMealStandardAndAllergy(int standard, int allergy) {
    return 'Suất thường: $standard · Khay dị ứng: $allergy';
  }

  @override
  String get ptUpMealReportMorningBtn => 'Chốt báo sĩ số ăn sáng cho Bếp';

  @override
  String get ptUpMealReportedMorningChip => 'Đã chốt sĩ số với Bếp';

  @override
  String get ptUpMealReportMorningSuccess => 'Đã chốt báo sĩ số suất ăn sáng cho Nhà bếp.';

  @override
  String get ptUpMealCancelSectionTitle => 'Phiếu báo cắt suất ăn lớp';

  @override
  String get ptUpMealCancelOpenBtn => 'Báo cắt suất lớp';

  @override
  String get ptUpMealCancelSheetTitle => 'Báo cắt suất ăn lớp học';

  @override
  String get ptUpMealCancelDateLabel => 'Ngày áp dụng';

  @override
  String get ptUpMealCancelEventLabel => 'Sự kiện lớp';

  @override
  String get ptUpMealCancelEventParty => 'Liên hoan lớp';

  @override
  String get ptUpMealCancelEventBirthday => 'Sinh nhật tháng';

  @override
  String get ptUpMealCancelEventTrip => 'Dã ngoại / Ngoại khóa';

  @override
  String get ptUpMealCancelEventSchool => 'Sự kiện toàn trường';

  @override
  String get ptUpMealCancelMealsLabel => 'Bữa ăn cần cắt';

  @override
  String get ptUpMealCancelBillingLabel => 'Đối soát với Kế toán';

  @override
  String get ptUpMealCancelBillingPartyFund => 'Quỹ liên hoan lớp';

  @override
  String get ptUpMealCancelBillingRefund => 'Hoàn / trừ tiền ăn';

  @override
  String get ptUpMealCancelReasonLabel => 'Ghi chú cho Bếp & BGH';

  @override
  String get ptUpMealCancelSubmitBtn => 'Gửi phiếu báo cắt suất';

  @override
  String get ptUpMealCancelCreatedSuccess => 'Đã gửi phiếu báo cắt suất ăn lớp.';

  @override
  String get ptUpMealCancelRevokeBtn => 'Hủy phiếu';

  @override
  String get ptUpMealCancelRevokedSuccess => 'Đã hủy phiếu báo cắt suất.';

  @override
  String get ptUpMealCancelErrSelectMeal => 'Vui lòng chọn ít nhất 1 bữa ăn cần cắt.';

  @override
  String get ptUpGuardLegacyCodeLookupTitle => 'Tra cứu mã phiếu đón dự phòng';

  @override
  String ptUpTkLiveDaysSection(int count) {
    return 'Nhật ký quẹt công trong tháng ($count ngày)';
  }

  @override
  String get ptUpTeacherLeaveAlertCrossCheckMsg =>
      'Ban Giám hiệu phê duyệt đơn nghỉ — giáo viên xem danh sách để đối chiếu điểm danh & suất ăn lớp.';

  @override
  String get ptUpTeacherLeaveAlertCrossCheckBtn => 'Xem & đối chiếu';

  @override
  String get ptUpPickerErrContactOrIdRequired => 'Nhập SĐT hoặc CCCD để đối chiếu.';

  @override
  String get ptUpPickerErrNotVerified => 'Danh sách người đón ủy quyền chưa được nhà trường xác minh.';

  @override
  String get ptUpPickerErrLimitExceeded => 'Đã đạt giới hạn tối đa người đón ủy quyền cho học sinh.';

  @override
  String get ptUpPickerErrDuplicate => 'Người đón này đã tồn tại trong danh sách ủy quyền.';

  @override
  String get ptUpAttKitchenShortcut => 'Suất ăn & Báo bếp';

  @override
  String get settingsRoleParent => 'Phụ huynh';

  @override
  String get settingsRoleTeacher => 'Giáo viên';

  @override
  String get settingsUsernameLabel => 'Tên đăng nhập';

  @override
  String get settingsPhoneLabel => 'Số điện thoại';

  @override
  String get settingsEmailLabel => 'Email';

  @override
  String get settingsSchoolLabel => 'Trường';

  @override
  String get settingsSectionParent => 'Tiện ích phụ huynh';

  @override
  String get settingsSectionTeacher => 'Công việc giáo viên';

  @override
  String get settingsSectionPreferences => 'Cài đặt ứng dụng';

  @override
  String get settingsSectionSecuritySupport => 'Bảo mật & hỗ trợ';

  @override
  String get settingsPersonalProfile => 'Hồ sơ cá nhân';

  @override
  String get settingsChildProfile => 'Hồ sơ bé';

  @override
  String get settingsChildHealth => 'Sức khỏe';

  @override
  String get settingsProfileRequests => 'Yêu cầu cập nhật hồ sơ';

  @override
  String get settingsFeedback => 'Góp ý nhà trường';

  @override
  String get settingsTuition => 'Học phí';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsClassAnnouncements => 'Thông báo lớp';

  @override
  String get settingsTimekeeping => 'Chấm công';

  @override
  String get settingsSchedule => 'Lịch làm việc';

  @override
  String get settingsTimesheets => 'Bảng công cần xác nhận';

  @override
  String get settingsPayroll => 'Phiếu lương';

  @override
  String get settingsStaffLeave => 'Đơn nghỉ cá nhân';

  @override
  String get settingsInternalNotices => 'Thông báo nội bộ';

  @override
  String get settingsTheme => 'Giao diện';

  @override
  String get settingsThemeSystem => 'Theo hệ thống';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeDark => 'Tối';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTextSize => 'Cỡ chữ';

  @override
  String get settingsTextSizeSmall => 'Nhỏ';

  @override
  String get settingsTextSizeMedium => 'Trung bình';

  @override
  String get settingsTextSizeLarge => 'To';

  @override
  String get settingsTextSizePreview => 'Kindexa đồng hành cùng bé mỗi ngày';

  @override
  String get settingsHaptics => 'Rung phản hồi';

  @override
  String get settingsHapticsSubtitle => 'Rung nhẹ khi xác nhận thao tác';

  @override
  String get settingsPrivacy => 'Quyền riêng tư';

  @override
  String get settingsSupport => 'Hỗ trợ & liên hệ nhà trường';

  @override
  String get settingsSupportMessage =>
      'Nhà trường là đơn vị trực tiếp cấp tài khoản, quản lý hồ sơ học sinh, bàn giao đón trả và hỗ trợ phụ huynh/nhân sự theo từng cơ sở. Vui lòng liên hệ văn phòng hoặc Ban Giám hiệu nhà trường, hoặc mở Trung tâm hỗ trợ để xem hướng dẫn chi tiết.';

  @override
  String settingsSupportSchool(String name, String code) {
    return 'Đơn vị: $name ($code)';
  }

  @override
  String settingsAppVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get settingsPrivacyIntro =>
      'Chính sách quyền riêng tư và bảo vệ dữ liệu trẻ em dành cho người dùng trưởng thành (18+) sử dụng nền tảng quản lý mầm non Kindexa theo phân quyền của nhà trường.';

  @override
  String get settingsPrivacyStorageTitle => 'Dữ liệu lưu trên thiết bị';

  @override
  String get settingsPrivacyStorageBody =>
      'Thiết bị chỉ lưu mã phiên đăng nhập trong kho bảo mật phần cứng của hệ điều hành (Keychain / Encrypted Storage, không đồng bộ đám mây) và các tùy chọn giao diện không định danh cá nhân (ngôn ngữ, cỡ chữ, rung phản hồi).';

  @override
  String get settingsPrivacyNoCacheTitle => 'Dữ liệu nhạy cảm không lưu xuống đĩa';

  @override
  String get settingsPrivacyNoCacheBody =>
      'Hồ sơ học sinh, thông tin sức khỏe, dị ứng, danh sách đón trả, tin nhắn trao đổi, bảng lương và dữ liệu học phí chỉ xử lý trong bộ nhớ tạm khi mở ứng dụng, được che trên màn hình đa nhiệm và xóa sạch ngay khi đăng xuất.';

  @override
  String get settingsPrivacyAccessTitle => 'Kiểm soát quyền truy cập';

  @override
  String get settingsPrivacyAccessBody =>
      'Mọi truy vấn đều truyền qua kết nối mã hóa HTTPS/TLS và được máy chủ nhà trường kiểm chứng theo cơ sở (tenant), vai trò và đúng phạm vi học sinh/lớp được phân công. Ứng dụng không chứa quảng cáo, không theo dõi liên ứng dụng và không bán dữ liệu cá nhân.';

  @override
  String get settingsPrivacyContactTitle => 'Yêu cầu chỉnh sửa hoặc hỗ trợ';

  @override
  String get settingsPrivacyContactBody =>
      'Phụ huynh có thể gửi đề nghị đính chính hồ sơ của bé ngay trong mục Yêu cầu cập nhật hồ sơ. Khi cần cấp lại mật khẩu, thu hồi phiên từ xa, tạm khóa hoặc yêu cầu xóa tài khoản, vui lòng liên hệ trực tiếp văn phòng nhà trường hoặc qua liên kết chính thức bên dưới.';

  @override
  String get settingsPrivacyDeletionTitle => 'Quyền dữ liệu & xóa tài khoản';

  @override
  String get settingsPrivacyDeletionBody =>
      'Tài khoản người lớn (phụ huynh, giáo viên, nhân sự) hoàn toàn do nhà trường cấp (không có tự đăng ký công khai): (1) Tạm khóa tài khoản đình chỉ ngay quyền đăng nhập trên mọi thiết bị nhưng giữ nguyên dữ liệu để mở lại khi cần; (2) Yêu cầu xóa tài khoản sẽ xóa thông tin tài khoản đăng nhập cá nhân sau bước xác minh danh tính của nhà trường. Hồ sơ học sinh, điểm danh và sức khỏe của trẻ cùng chứng từ kế toán được nhà trường lưu giữ theo nghĩa vụ pháp luật giáo dục và không tự động bị xóa khi khóa hoặc xóa tài khoản phụ huynh.';

  @override
  String get settingsOfficialLinksTitle => 'Liên kết chính thức của nhà trường';

  @override
  String get settingsOfficialLinksNotConfigured =>
      'Các trang thông tin trực tuyến (Chính sách quyền riêng tư, Điều khoản, Hỗ trợ, Yêu cầu xóa tài khoản) hiện chưa được cấu hình. Vui lòng liên hệ văn phòng nhà trường khi cần văn bản đầy đủ.';

  @override
  String get settingsLinkPrivacyPolicy => 'Chính sách quyền riêng tư (Web)';

  @override
  String get settingsLinkTerms => 'Điều khoản sử dụng (Web)';

  @override
  String get settingsLinkSupport => 'Trung tâm hỗ trợ (Web)';

  @override
  String get settingsLinkAccountDeletion => 'Yêu cầu xóa tài khoản (Web)';

  @override
  String get settingsTerms => 'Điều khoản sử dụng';

  @override
  String get settingsTermsIntro =>
      'Điều khoản sử dụng, quy tắc an toàn trẻ em và miễn trừ y tế áp dụng cho phụ huynh/người giám hộ hợp pháp và nhân sự nhà trường trên nền tảng Kindexa.';

  @override
  String get settingsTermsAccountsTitle => 'Tài khoản do nhà trường cấp (Đối tượng 18+)';

  @override
  String get settingsTermsAccountsBody =>
      'Ứng dụng chỉ dành cho người trưởng thành (phụ huynh/người giám hộ hợp pháp và cán bộ, giáo viên, nhân viên được nhà trường cấp tài khoản); trẻ em không trực tiếp đăng nhập sử dụng. Người dùng có trách nhiệm bảo mật mật khẩu, không chia sẻ tài khoản và thông báo ngay cho nhà trường khi mất thiết bị.';

  @override
  String get settingsTermsMessagingTitle => 'Chuẩn mực trao đổi nội bộ & kiểm duyệt nội dung';

  @override
  String get settingsTermsMessagingBody =>
      'Tính năng nhắn tin và góp ý chỉ kết nối phụ huynh đã xác minh với giáo viên chủ nhiệm hoặc Ban Giám hiệu liên quan đến học sinh. Nghiêm cấm nội dung quấy rối, đe dọa, sai sự thật hoặc xâm phạm quyền riêng tư trẻ em; người dùng có thể lưu trữ hội thoại và báo cáo vi phạm trực tiếp cho Ban Giám hiệu để kiểm duyệt, khóa quyền nhắn tin hoặc thu hồi tài khoản vi phạm.';

  @override
  String get settingsTermsHealthDisclaimerTitle => 'Miễn trừ y tế đối với hồ sơ sức khỏe';

  @override
  String get settingsTermsHealthDisclaimerBody =>
      'Thông tin sức khỏe, dị ứng, thực đơn dinh dưỡng, cân đo và sổ chăm sóc hằng ngày chỉ phục vụ theo dõi sinh hoạt bán trú tại trường, KHÔNG phải thiết bị y tế, chẩn đoán hay tư vấn y khoa. Khi trẻ có dấu hiệu bất thường hoặc tình huống cấp cứu, vui lòng liên hệ ngay bác sĩ hoặc cơ sở y tế có chuyên môn.';

  @override
  String get settingsTermsSupportTitle => 'Hỗ trợ & liên hệ';

  @override
  String get settingsTermsSupportBody =>
      'Mọi yêu cầu hỗ trợ kỹ thuật, đính chính hồ sơ, phản ánh nội dung vi phạm hoặc thực hiện quyền chủ thể dữ liệu được tiếp nhận trực tiếp tại văn phòng nhà trường và Trung tâm hỗ trợ Kindexa.';

  @override
  String get settingsMenuYourShortcuts => 'Lối tắt của bạn';

  @override
  String get settingsMenuAllShortcuts => 'Tất cả lối tắt';

  @override
  String settingsMenuSearchResults(int count) {
    return 'Kết quả tìm kiếm ($count)';
  }

  @override
  String settingsMenuSearchEmpty(String query) {
    return 'Không tìm thấy mục phù hợp với \"$query\".';
  }

  @override
  String settingsMenuSeeMore(int count) {
    return 'Xem thêm ($count)';
  }

  @override
  String get settingsMenuQuickSettings => 'Cài đặt nhanh';

  @override
  String get settingsMenuSearchOpen => 'Tìm trong Menu';

  @override
  String get settingsMenuSearchClose => 'Đóng tìm kiếm';

  @override
  String get settingsMenuSearchHint => 'Tìm chức năng';

  @override
  String get settingsMenuClearQuery => 'Xóa từ khóa';

  @override
  String get settingsViewPersonalProfile => 'Xem hồ sơ cá nhân';

  @override
  String get menuGroupDaily => 'Hằng ngày';

  @override
  String get menuGroupAttendance => 'Chuyên cần';

  @override
  String get menuGroupNutrition => 'Dinh dưỡng';

  @override
  String get menuGroupMyClass => 'Lớp tôi';

  @override
  String get menuGroupClassroom => 'Lớp học';

  @override
  String get menuGroupClassAllergies => 'Dị ứng lớp';

  @override
  String get menuGroupOperations => 'Điều hành';

  @override
  String get menuGroupQuickAction => 'Xử lý nhanh';

  @override
  String get menuGroupSchool => 'Trường học';

  @override
  String get menuGroupAnalytics => 'Thống kê';

  @override
  String get menuGroupAccounting => 'Kế toán';

  @override
  String get menuGroupTuition => 'Thu học phí';

  @override
  String get menuGroupExpenses => 'Chi phí';

  @override
  String get menuGroupReconciliation => 'Đối soát';

  @override
  String get menuGroupServings => 'Suất ăn';

  @override
  String get menuGroupFoodSamples => 'Lưu mẫu';

  @override
  String get menuGroupTasks => 'Công việc';

  @override
  String get menuGroupRecords => 'Hồ sơ';

  @override
  String get menuGroupClassShifts => 'Lớp & Ca';

  @override
  String get menuGroupSchoolWide => 'Toàn trường';

  @override
  String get menuGroupInternal => 'Nội bộ';

  @override
  String get menuGroupOverview => 'Tổng quan';

  @override
  String get menuGroupVerification => 'Xác thực';

  @override
  String get menuGroupGateLog => 'Sổ cổng';

  @override
  String get menuGroupSecurity => 'An ninh';

  @override
  String get menuGroupChildRecord => 'Hồ sơ của bé';

  @override
  String get menuGroupHealthTracking => 'Theo dõi y tế';

  @override
  String get menuGroupAdmin => 'Hành chính';

  @override
  String get menuGroupSchoolContact => 'Trao đổi trường';

  @override
  String get menuGroupFinance => 'Tài chính';

  @override
  String get menuGroupUpdates => 'Cập nhật mới';

  @override
  String get menuGroupClassNews => 'Bản tin lớp';

  @override
  String get menuGroupBoarding => 'Bán trú';

  @override
  String get menuGroupTimekeeping => 'Chấm công & Bù công';

  @override
  String get menuGroupSchedule => 'Lịch phân công';

  @override
  String get menuGroupTimesheets => 'Đối chiếu công';

  @override
  String get menuGroupMyPayroll => 'Lương của tôi';

  @override
  String get menuGroupPersonalLeave => 'Nghỉ phép cá nhân';

  @override
  String get menuGroupSchoolNews => 'Bản tin trường';

  @override
  String get menuGroupInternalWork => 'Công việc nội bộ';

  @override
  String get menuGroupClassComms => 'Truyền thông lớp';

  @override
  String get menuGroupInbox => 'Trung tâm tin';

  @override
  String get menuGroupStudentsClass => 'Học sinh & Lớp học';

  @override
  String get menuShortcutStudents => 'Học sinh';

  @override
  String get menuShortcutExpensesPayroll => 'Chi & Lương';

  @override
  String get menuShortcutKitchenToday => 'Bếp hôm nay';

  @override
  String get menuShortcutKitchenSafety => 'Kho & ATTP';

  @override
  String get menuShortcutPayrollNotices => 'Lương & Tin';

  @override
  String get menuShortcutVisitorsGoods => 'Khách & Hàng';

  @override
  String get menuShortcutIncidentsShifts => 'Sự cố & Ca';

  @override
  String get menuShortcutMonthlyAttendance => 'Điểm danh tháng';

  @override
  String get menuShortcutMenuNutrition => 'Thực đơn & Dinh dưỡng';

  @override
  String get menuShortcutAssignDeptTasks => 'Giao việc các bộ phận';

  @override
  String get menuShortcutPrincipalTasks => 'Nhiệm vụ Ban Giám hiệu';

  @override
  String get menuShortcutClassAttendance => 'Điểm danh lớp';

  @override
  String get menuShortcutStudentPickups => 'Đón trả trẻ';

  @override
  String get menuShortcutClassMenuAllergies => 'Thực đơn và dị ứng';

  @override
  String get menuShortcutStudentLeaves => 'Đơn xin nghỉ học sinh';

  @override
  String get brandKitTitle => 'Bộ nhận diện Kindexa';

  @override
  String get brandKitTabLogo => 'Logo';

  @override
  String get brandKitTabMascot => 'Linh vật';

  @override
  String get brandKitTabGraphics => 'Đồ họa';

  @override
  String get brandKitTabBackgrounds => 'Nền';

  @override
  String get brandKitHeroSubtitle => 'Trọn bộ 83 tài nguyên PNG, họa tiết nền, linh vật và bảng màu chuẩn thương hiệu.';

  @override
  String get brandKitHeroReplayOnboarding => 'Xem Splash & Onboarding';

  @override
  String get brandKitSectionGlass => 'Minh họa 3D Glass & Lockup (10 PNG)';

  @override
  String get brandKitSectionLogoCore => 'Bộ Logo & Kích cỡ (19 PNG)';

  @override
  String get brandKitSectionMascotPose => 'Tư thế & Định dạng cốt lõi (8 PNG)';

  @override
  String get brandKitSectionMascotExpression => 'Biểu cảm linh vật (9 PNG)';

  @override
  String get brandKitSectionMascotState => 'Trạng thái & Logo 2D (12 PNG)';

  @override
  String get brandKitSectionModules => 'Icon Module ứng dụng (14 PNG)';

  @override
  String get brandKitSectionStickers => 'Sticker đồ họa trang trí (8 PNG)';

  @override
  String get brandKitSectionPatterns => 'Họa tiết lặp liền mạch (3 PNG)';

  @override
  String get brandKitSectionBackgrounds => 'Ảnh nền & Màn chào (8 ảnh)';

  @override
  String get brandKitSectionPalette => 'Bảng màu thương hiệu';

  @override
  String get brandKitSectionPillLanguage => 'Ngôn ngữ nhãn & thẻ pill';

  @override
  String get brandKitLogoAppIconRounded => 'App Icon Bo góc';

  @override
  String get brandKitLogoAppIconFullBleed => 'App Icon Đầy khung';

  @override
  String get brandKitLogoGlass3d => 'Glass 3D';

  @override
  String get brandKitLogoFlat2d => 'Phẳng 2D';

  @override
  String get brandKitLogoMonoGreen => 'Đơn sắc Xanh';

  @override
  String get brandKitLogoMonoWhite => 'Đơn sắc Trắng';

  @override
  String get brandKitLogoMonoBlack => 'Đơn sắc Đen';

  @override
  String get brandKitLogoHorizontalLight => 'Logo Ngang Sáng';

  @override
  String get brandKitLogoHorizontalDark => 'Logo Ngang Tối';

  @override
  String get brandKitLogoHorizontalBlack => 'Logo Ngang Đen';

  @override
  String get brandKitLogoHorizontalWhite => 'Logo Ngang Trắng';

  @override
  String get brandKitLogoVerticalLight => 'Logo Dọc Sáng';

  @override
  String get brandKitLogoVerticalDark => 'Logo Dọc Tối';

  @override
  String get brandKitLogoVerticalBlack => 'Logo Dọc Đen';

  @override
  String get brandKitLogoVerticalWhite => 'Logo Dọc Trắng';

  @override
  String get brandKitLogoWordmarkLight => 'Chữ Sáng';

  @override
  String get brandKitLogoWordmarkDark => 'Chữ Tối';

  @override
  String get brandKitLogoWordmarkBlack => 'Chữ Đen';

  @override
  String get brandKitLogoWordmarkWhite => 'Chữ Trắng';

  @override
  String get brandKitGlassFullBody => 'Mầm Non 3D Toàn thân';

  @override
  String get brandKitGlassBadge => 'Huy hiệu Kindexa';

  @override
  String get brandKitGlassAppIconTransparent => 'App Icon 3D Trong suốt';

  @override
  String get brandKitGlassAppIconLight => 'App Icon 3D Nền sáng';

  @override
  String get brandKitGlassHorizontal => 'Lockup Ngang 3D';

  @override
  String get brandKitGlassVertical => 'Lockup Dọc 3D';

  @override
  String get brandKitRefChubby => 'Tham chiếu Mập tròn';

  @override
  String get brandKitRefFace => 'Tham chiếu Khuôn mặt';

  @override
  String get brandKitRefFullBody => 'Tham chiếu Toàn thân';

  @override
  String get brandKitRefHalfBody => 'Tham chiếu Nửa thân';

  @override
  String get brandKitPoseFace => 'Khuôn mặt';

  @override
  String get brandKitPoseHalfBody => 'Nửa thân';

  @override
  String get brandKitPoseFullBody => 'Toàn thân';

  @override
  String get brandKitPoseWave => 'Vẫy chào';

  @override
  String get brandKitPoseReading => 'Đọc sách';

  @override
  String get brandKitPoseCelebrate => 'Ăn mừng';

  @override
  String get brandKitPoseHoldingHeart => 'Ôm trái tim';

  @override
  String get brandKitPoseSearching => 'Khám phá';

  @override
  String get brandKitExpHappy => 'Vui vẻ';

  @override
  String get brandKitExpExcited => 'Phấn khởi';

  @override
  String get brandKitExpCurious => 'Tò mò';

  @override
  String get brandKitExpSleep => 'Buồn ngủ';

  @override
  String get brandKitExpProud => 'Tự hào';

  @override
  String get brandKitExpShy => 'Ngại ngùng';

  @override
  String get brandKitExpLove => 'Yêu thương';

  @override
  String get brandKitExpSad => 'Buồn nhẹ';

  @override
  String get brandKitExpWink => 'Nháy mắt';

  @override
  String get brandKitStateEmpty => 'Trống dữ liệu';

  @override
  String get brandKitStateError => 'Báo lỗi';

  @override
  String get brandKitStateLoading => 'Đang tải';

  @override
  String get brandKitStateNoResults => 'Không tìm thấy';

  @override
  String get brandKitStateOffline => 'Ngoại tuyến';

  @override
  String get brandKitStateSuccess => 'Thành công';

  @override
  String get brandKitLogoSquircle => 'Logo Squircle';

  @override
  String get brandKitLogoRoundLight => 'Logo Tròn Sáng';

  @override
  String get brandKitLogoRoundDark => 'Logo Tròn Tối';

  @override
  String get brandKitLogoSquare => 'Logo Vuông';

  @override
  String get brandKitLogoMonoGreen2d => 'Đơn sắc Xanh 2D';

  @override
  String get brandKitLogoMonoNavy2d => 'Đơn sắc Navy 2D';

  @override
  String get brandKitModAttendance => 'Điểm danh';

  @override
  String get brandKitModCalendar => 'Lịch / Xin nghỉ';

  @override
  String get brandKitModFees => 'Học phí';

  @override
  String get brandKitModGallery => 'Thư viện ảnh';

  @override
  String get brandKitModGrowth => 'Phát triển';

  @override
  String get brandKitModHealth => 'Sức khỏe';

  @override
  String get brandKitModHome => 'Trang chủ';

  @override
  String get brandKitModLearning => 'Học tập';

  @override
  String get brandKitModMeal => 'Bữa ăn';

  @override
  String get brandKitModMessages => 'Tin nhắn';

  @override
  String get brandKitModNotifications => 'Thông báo';

  @override
  String get brandKitModProfile => 'Hồ sơ';

  @override
  String get brandKitModSchool => 'Ngôi trường';

  @override
  String get brandKitModSettings => 'Cài đặt';

  @override
  String get brandKitStickerBook => 'Sách học';

  @override
  String get brandKitStickerCloud => 'Đám mây';

  @override
  String get brandKitStickerFlower => 'Hoa cúc';

  @override
  String get brandKitStickerHeart => 'Trái tim';

  @override
  String get brandKitStickerHills => 'Đồi cỏ';

  @override
  String get brandKitStickerLeafPair => 'Cặp lá mầm';

  @override
  String get brandKitStickerStar => 'Ngôi sao';

  @override
  String get brandKitStickerSun => 'Mặt trời';

  @override
  String get brandKitPatternSprout => 'Mầm lá';

  @override
  String get brandKitPatternFlower => 'Hoa xuân';

  @override
  String get brandKitPatternCloud => 'Mây trời';

  @override
  String get brandKitBgCartoonLight => 'Cartoon Sáng';

  @override
  String get brandKitBgCartoonDark => 'Cartoon Tối';

  @override
  String get brandKitBgMeadowLight => 'Đồng cỏ Sáng';

  @override
  String get brandKitBgStarryDark => 'Đêm sao Tối';

  @override
  String get brandKitBgSplashWelcome => 'Splash Chào mừng';

  @override
  String get brandKitSwatchOwlGreen => 'Xanh Owl (CTA)';

  @override
  String get brandKitSwatchEelPrimary => 'Eel (Chữ chính)';

  @override
  String get brandKitTagLearning => 'Học tập';

  @override
  String get brandKitTagGrowth => 'Phát triển';

  @override
  String get brandKitTagNurturing => 'Nuôi dưỡng';

  @override
  String get brandKitTagSafety => 'An toàn';

  @override
  String get brandKitTagPlayful => 'Vui nhộn';

  @override
  String get rdMenuTeacherGroupClass => 'Lớp học';

  @override
  String get rdMenuTeacherGroupCare => 'Chăm sóc & bữa ăn';

  @override
  String get rdMenuTeacherGroupPersonal => 'Công việc và hồ sơ';

  @override
  String get rdMenuShortcutCareHistory => 'Lịch sử chăm sóc';

  @override
  String get rdMenuShortcutCareHistorySub => 'Xem lại sổ lớp theo ngày';

  @override
  String get settingsCheckForUpdates => 'Kiểm tra cập nhật';

  @override
  String get settingsUpdateAvailableTitle => 'Có phiên bản mới';

  @override
  String get settingsUpdateAvailableMessage =>
      'Đã có bản phát hành mới của Kindexa. Bạn có thể xem chi tiết thay đổi qua liên kết chính thức bên dưới.';

  @override
  String settingsUpdateCurrentBadge(String version) {
    return 'Hiện tại: $version';
  }

  @override
  String settingsUpdateNewBadge(String version) {
    return 'Mới nhất: $version';
  }

  @override
  String get settingsUpdateReleaseNotesLabel => 'Nội dung cập nhật';

  @override
  String get settingsUpdateNoReleaseNotes => 'Cải thiện độ ổn định và trải nghiệm sử dụng hằng ngày.';

  @override
  String get settingsUpdateReleaseUrlLabel => 'Liên kết bản phát hành chính thức (HTTPS)';

  @override
  String get settingsUpdateRemindLater => 'Để sau';

  @override
  String get settingsUpdateNowAction => 'Cập nhật ngay';

  @override
  String get settingsUpdateCancelDownload => 'Hủy tải';

  @override
  String get settingsUpdateInstallNowAction => 'Cài đặt bản cập nhật';

  @override
  String get settingsUpdateRetryAction => 'Tải lại bản cập nhật';

  @override
  String settingsUpdateDownloadingProgress(int percent) {
    return 'Đang tải bản cập nhật $percent%';
  }

  @override
  String get settingsUpdateDownloadingIndeterminate => 'Đang tải bản cập nhật từ máy chủ chính thức';

  @override
  String get settingsUpdateVerifying => 'Đang kiểm tra chữ ký và tính toàn vẹn của bản cập nhật';

  @override
  String get settingsUpdateCancelled => 'Đã hủy tải bản cập nhật.';

  @override
  String get settingsUpdatePermissionRequired =>
      'Vui lòng bật quyền cho phép cài đặt cập nhật từ Kindexa trong màn hình Cài đặt vừa mở. Trình cài đặt sẽ tự động tiếp tục khi bạn quay lại.';

  @override
  String get settingsUpdateInstallerLaunched =>
      'Đã mở trình cài đặt của thiết bị. Hãy nhấn \"Cập nhật\" trên hộp thoại hệ thống để hoàn tất.';

  @override
  String get settingsUpdateDownloadFailed =>
      'Tải gói cập nhật chưa thành công. Vui lòng kiểm tra kết nối mạng và thử lại.';

  @override
  String settingsUpdateUpToDate(String version) {
    return 'Bạn đang sử dụng phiên bản mới nhất ($version).';
  }

  @override
  String get settingsUpdateCheckFailed => 'Chưa thể kiểm tra phiên bản mới lúc này. Vui lòng thử lại sau.';

  @override
  String get settingsPushTitle => 'Thông báo đẩy ngoài màn hình';

  @override
  String get settingsPushStatusGranted => 'Đang bật cảnh báo trên thiết bị khi mở ứng dụng';

  @override
  String get settingsPushStatusServerConnected => 'Đã kết nối thông báo từ nhà trường';

  @override
  String get settingsPushStatusDevTransportReady => 'Đang bật cảnh báo trên thiết bị này';

  @override
  String get settingsPushRemoteUnavailableNote =>
      'Thông báo khi đóng ứng dụng sẽ tự động hoạt động ngay khi nhà trường bật dịch vụ thông báo từ xa.';

  @override
  String get settingsPushStatusDisabledApp => 'Đang tạm tắt trong ứng dụng';

  @override
  String get settingsPushStatusNotRequested => 'Chưa cấp quyền thông báo hệ thống';

  @override
  String get settingsPushStatusDeniedOs => 'Đang bị chặn trong Cài đặt thiết bị — chạm để mở';

  @override
  String get settingsPushStatusUnsupported => 'Thiết bị hiện tại không hỗ trợ kênh thông báo này';

  @override
  String get settingsPushChatChannel => 'Tin nhắn Giáo viên & Phụ huynh';

  @override
  String get settingsPushChatChannelSub => 'Cảnh báo trên thiết bị này khi phát hiện tin nhắn mới về bé';

  @override
  String get settingsPushSchoolChannel => 'Thông báo trường học & Đón trả';

  @override
  String get settingsPushSchoolChannelSub => 'Cảnh báo trên thiết bị này cho cập nhật lớp học và đón trả';

  @override
  String get settingsPushGrantBtn => 'Cấp quyền thông báo';

  @override
  String get settingsPushOpenOsBtn => 'Mở cài đặt thông báo của máy';

  @override
  String get menuSectionSchoolCoordination => 'Phối hợp nhà trường';

  @override
  String get menuSectionPrincipalLeadership => 'Điều hành & truyền thông trường';

  @override
  String get menuSectionPersonalHr => 'Chấm công & chế độ cá nhân';

  @override
  String get settingsSectionAccountSecurity => 'Tài khoản & bảo mật';

  @override
  String get settingsSectionSupportLegal => 'Hỗ trợ & pháp lý';

  @override
  String get menuSubParentAttendance => 'Ngày đi học & chuyên cần tháng';

  @override
  String get menuSubParentNutrition => 'Món ăn theo bữa & dinh dưỡng';

  @override
  String get menuSubParentLeave => 'Gửi đơn xin nghỉ cho giáo viên';

  @override
  String get menuSubParentClassNews => 'Hoạt động & dặn dò từ cô giáo';

  @override
  String get menuSubChildProfile => 'Thông tin học sinh & lịch sử lớp';

  @override
  String get menuSubChildHealth => 'Cân đo, thể chất & lưu ý dị ứng';

  @override
  String get menuSubProfileRequests => 'Đề nghị chỉnh sửa hồ sơ của bé';

  @override
  String get menuSubTuition => 'Khoản thu, biên lai & lịch sử đóng';

  @override
  String get menuSubNotifications => 'Tin tức chung & nhắc báo hệ thống';

  @override
  String get menuSubFeedback => 'Gửi góp ý tới Ban Giám hiệu';

  @override
  String get menuSubCareBook => 'Nhật ký ăn ngủ & sinh hoạt ngày';

  @override
  String get menuSubParentPickup => 'Người đón hộ & mã đón an toàn';

  @override
  String get menuSubMessages => 'Trao đổi trực tiếp trên ứng dụng';

  @override
  String get menuSubClassAttendance => 'Sĩ số, đến muộn & vắng mặt';

  @override
  String get menuSubTeacherPickups => 'Xác thực người đón & bàn giao';

  @override
  String get menuSubStudentLeaves => 'Theo dõi đơn phép phụ huynh gửi';

  @override
  String get menuSubTeacherClassNews => 'Đăng bản tin & hoạt động lớp';

  @override
  String get menuSubClassAllergies => 'Khẩu phần ngày & cảnh báo dị ứng';

  @override
  String get menuSubAssignedTasks => 'Việc được giao & báo cáo tiến độ';

  @override
  String get menuSubAssignDeptTasks => 'Phân công & giám sát các bộ phận';

  @override
  String get menuSubPrincipalClassNews => 'Theo dõi bảng tin các khối lớp';

  @override
  String get menuSubInternalNotices => 'Văn bản & bản tin nội bộ trường';

  @override
  String get menuSubTimekeeping => 'Vào/ra ca & giải trình bù công';

  @override
  String get menuSubSchedule => 'Ca trực & phân công trong tuần';

  @override
  String get menuSubTimesheets => 'Đối soát & xác nhận công tháng';

  @override
  String get menuSubStaffLeave => 'Tạo & theo dõi đơn nghỉ phép';

  @override
  String get menuSubPayroll => 'Chi tiết lương & phụ cấp tháng';

  @override
  String get menuSubTabDestination => 'Mở nhanh phân hệ chính';

  @override
  String get shellBackAgainToExit => 'Vuốt hoặc bấm Quay lại lần nữa để thoát ứng dụng';

  @override
  String get settingsOpenExternalLink => 'Mở trang web';

  @override
  String get settingsExternalLinkOpenFailed => 'Không mở được trình duyệt ngoài. Đã hỗ trợ sao chép địa chỉ liên kết.';

  @override
  String get settingsDataRightsRowTitle => 'Quyền dữ liệu, tạm khóa & xóa tài khoản';

  @override
  String get settingsDataRightsRowSubtitle =>
      'Phân biệt tạm khóa, xóa dữ liệu cá nhân và thời hạn lưu trữ hồ sơ trường';

  @override
  String get settingsPrivacyLockOutcomeTitle => '1. Tạm khóa / thu hồi quyền đăng nhập';

  @override
  String get settingsPrivacyLockOutcomeBody =>
      'Đình chỉ ngay lập tức phiên đăng nhập hiện tại trên mọi thiết bị (khi mất máy hoặc tạm ngừng công tác/theo học), có thể khôi phục khi văn phòng nhà trường xác minh.';

  @override
  String get settingsPrivacyEraseOutcomeTitle => '2. Xóa tài khoản cá nhân & lưu giữ hồ sơ học vụ';

  @override
  String get settingsPrivacyEraseOutcomeBody =>
      'Xóa thông tin tài khoản người dùng sau khi đối chiếu danh tính. Các hồ sơ bắt buộc theo quy định giáo dục và kế toán (học bạ, điểm danh, bàn giao trẻ, chứng từ học phí) được lưu trữ theo thời hạn luật định của nhà trường.';

  @override
  String get settingsPrivacySummaryBadge =>
      'Không quảng cáo · Không theo dõi liên ứng dụng · Tuân thủ bảo vệ dữ liệu trẻ em';

  @override
  String get settingsPrivacyCategoriesTitle => 'Danh mục dữ liệu xử lý & mục đích';

  @override
  String get settingsPrivacyCategoriesBody =>
      'Nhà trường là Bên kiểm soát dữ liệu học vụ; ứng dụng chỉ truyền và hiển thị dữ liệu phục vụ vận hành trường học (App Functionality): (1) Tài khoản & liên hệ người lớn do trường cấp; (2) Hồ sơ học sinh, điểm danh, đơn nghỉ & người đón ủy quyền/OTP; (3) Sổ chăm sóc, dinh dưỡng, cân đo & cảnh báo dị ứng; (4) Tin nhắn nội bộ & góp ý; (5) Tra cứu học phí và hồ sơ công/lương nhân sự (che mặc định số nhạy cảm); (6) Mã cài đặt thông báo đẩy (FID) chỉ khi bạn bật quyền thông báo.';

  @override
  String get settingsPrivacyChildrenTitle => 'Bảo vệ dữ liệu trẻ em & giới hạn độ tuổi (18+)';

  @override
  String get settingsPrivacyChildrenBody =>
      'Kindexa dành riêng cho cha mẹ/người giám hộ hợp pháp và nhân sự trưởng thành (18+); trẻ em không tự tạo tài khoản hay trực tiếp sử dụng. Dữ liệu của trẻ không bao giờ dùng cho tiếp thị, phân tích hành vi bên thứ ba hoặc huấn luyện AI ngoài phạm vi trường. Ứng dụng không thu thập sinh trắc học từ điện thoại cá nhân (phân hệ chấm công chỉ đối chiếu mã máy chấm công tại cổng trường).';

  @override
  String get settingsPrivacyPermissionsTitle => 'Quyền truy cập thiết bị tối thiểu';

  @override
  String get settingsPrivacyPermissionsBody =>
      'Ứng dụng chỉ sử dụng kết nối mạng mã hóa HTTPS, quyền thông báo hệ thống tùy chọn (bạn có thể tắt bất kỳ lúc nào trong Cài đặt thiết bị) và rung phản hồi xúc giác. Ứng dụng không yêu cầu quyền truy cập danh bạ, vị trí nền, micro, tin nhắn SMS hay bộ nhớ tệp rộng.';

  @override
  String get settingsTermsPickupSafetyTitle => 'An toàn bàn giao trẻ & xác thực người đón';

  @override
  String get settingsTermsPickupSafetyBody =>
      'Phụ huynh chịu trách nhiệm bảo mật mã OTP đón trẻ và cập nhật chính xác thông tin người đón được ủy quyền. Để bảo đảm an toàn tuyệt đối cho trẻ mầm non, giáo viên và bảo vệ có quyền kiểm tra giấy tờ tùy thân thực tế và từ chối bàn giao nếu thông tin người đón chưa được xác minh hợp lệ.';

  @override
  String get settingsTermsTuitionTitle => 'Học phí & dịch vụ giáo dục trực tiếp tại trường';

  @override
  String get settingsTermsTuitionBody =>
      'Ứng dụng được cung cấp miễn phí, không bán gói thuê bao hay nội dung kỹ thuật số trong ứng dụng (không In-App Purchase). Thông tin học phí và biên thu hiển thị cho phụ huynh chỉ ở chế độ tra cứu đối với dịch vụ nuôi dạy trực tiếp tại nhà trường.';

  @override
  String get settingsTermsLiabilityTitle => 'Quyền sở hữu trí tuệ & trách nhiệm dữ liệu';

  @override
  String get settingsTermsLiabilityBody =>
      'Phần mềm, giao diện và bộ nhận diện Kindexa thuộc quyền sở hữu hợp pháp của đơn vị phát triển. Nội dung học vụ, thông báo, thực đơn và chứng từ hiển thị trong từng cơ sở do nhà trường đó quản trị và chịu trách nhiệm về tính chính xác theo quy định pháp luật hiện hành.';

  @override
  String get settingsSupportPageTitle => 'Trung tâm hỗ trợ';

  @override
  String get settingsSupportIntro =>
      'Hướng dẫn hỗ trợ tài khoản, an toàn đón trả trẻ, phản ánh nội dung và thực hiện quyền dữ liệu cá nhân trên Kindexa.';

  @override
  String get settingsSupportPublicSchoolNotice =>
      'Mỗi trường mầm non quản lý độc lập danh sách phụ huynh, học sinh và nhân sự của cơ sở mình. Sau khi đăng nhập, ứng dụng sẽ hiển thị đúng tên và mã cơ sở đang phụ trách tài khoản của bạn.';

  @override
  String get settingsSupportAccountTitle => 'Tài khoản, mật khẩu & thu hồi thiết bị';

  @override
  String get settingsSupportAccountBody =>
      'Tài khoản được văn phòng nhà trường cấp theo vai trò. Bạn có thể tự đổi mật khẩu hoặc chọn \"Đăng xuất khỏi tất cả thiết bị\" trong mục Tài khoản & bảo mật khi đổi hoặc mất điện thoại; nếu quên mật khẩu hoặc cần mở khóa, vui lòng liên hệ quản trị nhà trường.';

  @override
  String get settingsSupportSafetyPickupTitle => 'Hồ sơ bé, dị ứng & bàn giao đón trả';

  @override
  String get settingsSupportSafetyPickupBody =>
      'Khi cần điều chỉnh thông tin sức khỏe, dị ứng thực phẩm hoặc danh sách người đón hộ, phụ huynh gửi đề nghị trong ứng dụng hoặc báo trực tiếp giáo viên chủ nhiệm và văn phòng trường để xác minh trước giờ ăn hoặc giờ tan học.';

  @override
  String get settingsSupportUgcTitle => 'Phản ánh tin nhắn & an toàn cộng đồng';

  @override
  String get settingsSupportUgcBody =>
      'Nếu phát hiện tin nhắn hoặc nội dung trao đổi không phù hợp, bạn có thể lưu trữ cuộc trò chuyện trong ứng dụng và thông báo ngay cho Ban Giám hiệu nhà trường để kiểm duyệt, khóa quyền nhắn tin vi phạm mà không làm gián đoạn thông báo khẩn cấp.';

  @override
  String get settingsSupportDataRightsTitle => 'Quyền dữ liệu, xóa tài khoản & chẩn đoán kỹ thuật';

  @override
  String get settingsSupportDataRightsBody =>
      'Bạn có quyền tra cứu, đề nghị đính chính, tạm khóa khẩn cấp hoặc gửi yêu cầu xóa tài khoản cá nhân theo quy định bảo vệ dữ liệu cá nhân. Khi gặp sự cố kết nối, bạn có thể mở \"Chẩn đoán kỹ thuật\" trong Menu để lấy mã lỗi ẩn danh (không chứa dữ liệu trẻ) gửi bộ phận kỹ thuật.';

  @override
  String get settingsOpenSupportCenter => 'Mở Trung tâm hỗ trợ';

  @override
  String get settingsLegalCrossLinksTitle => 'Tài liệu pháp lý & hỗ trợ liên quan';

  @override
  String get settingsHomeWidgetsTitle => 'Tiện ích màn hình chính';

  @override
  String get settingsHomeWidgetsSubtitle => 'Xem nhanh điểm danh, lịch đón & sĩ số ngoài màn hình';

  @override
  String get settingsHomeWidgetsSheetIntro =>
      'Tiện ích tự động đổi nội dung theo tài khoản Phụ huynh hoặc Giáo viên đang đăng nhập, ẩn mã OTP/y tế nhạy cảm và tự xóa sạch khi đăng xuất.';

  @override
  String get settingsHomeWidgetTodayTitle => 'Thẻ Hôm nay (4×2)';

  @override
  String get settingsHomeWidgetTodayDesc => 'Hiện trạng thái điểm danh, lịch đón hoặc sĩ số lớp kèm 2 nút mở nhanh.';

  @override
  String get settingsHomeWidgetCompactTitle => 'Ô Gọn nhẹ (2×2)';

  @override
  String get settingsHomeWidgetCompactDesc => 'Ô vuông nhỏ hiển thị nhanh trạng thái của bé hoặc sĩ số lớp hiện tại.';

  @override
  String get settingsHomeWidgetPinBtn => 'Ghim ra màn hình';

  @override
  String get settingsHomeWidgetPinSent => 'Đã gửi yêu cầu ghim tiện ích ra màn hình chính.';

  @override
  String get settingsHomeWidgetManualGuide =>
      'Mẹo: Bạn cũng có thể nhấn giữ khoảng trống ngoài màn hình chính điện thoại -> chọn Tiện ích (Widgets) -> tìm Kindexa để thêm.';

  @override
  String homeWidgetCareLine(String summary) {
    return 'Ăn/Ngủ: $summary';
  }

  @override
  String get homeWidgetCarePending => 'Sổ chăm sóc: Chưa có cập nhật hôm nay';

  @override
  String get homeWidgetPickupPending => 'Lịch đón: Chưa đăng ký hôm nay';

  @override
  String homeWidgetTeacherPresentMetric(int present, int total) {
    return '$present/$total có mặt';
  }

  @override
  String homeWidgetTeacherPickupLine(int waiting, int departed, int absent) {
    return 'Chờ đón: $waiting · Đã về: $departed · Vắng: $absent';
  }

  @override
  String homeWidgetTeacherUnmarkedLine(int count) {
    return 'Còn $count bé chưa điểm danh';
  }

  @override
  String get homeWidgetTeacherCareSent => 'Sổ chăm sóc lớp: Đã gửi hôm nay';

  @override
  String get homeWidgetTeacherCarePending => 'Sổ chăm sóc lớp: Chưa gửi';

  @override
  String homeWidgetStaffReadyLine(String role) {
    return 'Chạm để mở bàn làm việc $role';
  }

  @override
  String homeWidgetUpdatedShort(String time) {
    return 'Cập nhật $time';
  }

  @override
  String get homeWidgetPrivacyBadge => 'Có tin mới';

  @override
  String get homeWidgetPrivacyOpenToView => 'Chạm để xem hôm nay';

  @override
  String get homeWidgetPrivacyProtectedNote => 'Đã ẩn thông tin riêng tư';

  @override
  String get payrollTitle => 'Phiếu lương';

  @override
  String payrollPeriodLabel(int month, int year) {
    return 'Tháng $month/$year';
  }

  @override
  String get payrollEmptyTitle => 'Chưa có phiếu lương';

  @override
  String get payrollEmptyMessage => 'Chưa có phiếu lương đã xác nhận cho kỳ này.';

  @override
  String get payrollNetSalary => 'Thực lĩnh';

  @override
  String get payrollBaseSalary => 'Lương cơ bản';

  @override
  String get payrollWorkDays => 'Ngày công';

  @override
  String payrollWorkDaysValue(String actual, String standard) {
    return '$actual / $standard ngày';
  }

  @override
  String get payrollOvertimePay => 'Tiền làm thêm giờ';

  @override
  String get payrollAllowancesSection => 'Phụ cấp';

  @override
  String get payrollAllowancePosition => 'Phụ cấp chức vụ';

  @override
  String get payrollAllowanceLunch => 'Phụ cấp ăn trưa';

  @override
  String get payrollAllowanceOther => 'Phụ cấp khác';

  @override
  String get payrollAllowanceTotal => 'Tổng phụ cấp';

  @override
  String get payrollDeductionsSection => 'Khấu trừ';

  @override
  String get payrollDeductionInsurance => 'Bảo hiểm';

  @override
  String get payrollDeductionAdvance => 'Tạm ứng';

  @override
  String get payrollDeductionOther => 'Khấu trừ khác';

  @override
  String get payrollDeductionTotal => 'Tổng khấu trừ';

  @override
  String get payrollDetailsSection => 'Thông tin chi trả';

  @override
  String get payrollPaymentMethod => 'Hình thức chi trả';

  @override
  String get payrollMethodCash => 'Tiền mặt';

  @override
  String get payrollMethodBank => 'Chuyển khoản';

  @override
  String get payrollPaymentRef => 'Mã chứng từ';

  @override
  String get payrollPaidAt => 'Ngày chi trả';

  @override
  String get payrollStatusPaid => 'Đã chi trả';

  @override
  String get payrollStatusConfirmed => 'Đã xác nhận';

  @override
  String get payrollStatusReviewed => 'Đã đối soát';

  @override
  String get payrollStatusDraft => 'Bản nháp';

  @override
  String get payrollPrivacyNote => 'Thông tin lương chỉ hiển thị trong phiên và không lưu vào thiết bị.';

  @override
  String get staffLeaveTitle => 'Đơn nghỉ phép';

  @override
  String get staffLeaveCreateTitle => 'Tạo đơn nghỉ phép';

  @override
  String get staffLeaveNewButton => 'Xin nghỉ phép';

  @override
  String get staffLeaveEmptyTitle => 'Chưa có đơn nghỉ phép';

  @override
  String get staffLeaveEmptyMessage => 'Bạn chưa gửi đơn xin nghỉ phép nào.';

  @override
  String get staffLeaveTypeLabel => 'Loại nghỉ phép';

  @override
  String get staffLeaveTypeAnnual => 'Phép năm';

  @override
  String get staffLeaveTypeSick => 'Nghỉ ốm';

  @override
  String get staffLeaveTypeMaternity => 'Thai sản';

  @override
  String get staffLeaveTypePersonal => 'Việc riêng';

  @override
  String get staffLeaveTypeUnpaid => 'Nghỉ không lương';

  @override
  String get staffLeaveTypeCompensatory => 'Nghỉ bù';

  @override
  String get staffLeaveStartDate => 'Từ ngày';

  @override
  String get staffLeaveEndDate => 'Đến ngày';

  @override
  String staffLeaveDaysCount(String days) {
    return '$days ngày công';
  }

  @override
  String get staffLeaveReason => 'Lý do nghỉ phép';

  @override
  String get staffLeaveReasonLengthError => 'Lý do phải từ 5 đến 500 ký tự.';

  @override
  String get staffLeaveDateOrderError => 'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu.';

  @override
  String get staffLeaveNoEmployeeError => 'Chưa tìm thấy hồ sơ. Thử lại hoặc liên hệ nhân sự.';

  @override
  String get staffLeaveSubmit => 'Gửi đơn nghỉ phép';

  @override
  String get staffLeaveSubmitSuccess => 'Đã gửi đơn, chờ duyệt.';

  @override
  String get staffLeaveRejectionReason => 'Lý do từ chối';

  @override
  String get staffLeaveApprovedBy => 'Người duyệt';

  @override
  String get staffLeaveReviewTitle => 'Kiểm tra đơn nghỉ phép';

  @override
  String get staffLeaveReviewSubtitle => 'Kiểm tra loại nghỉ, thời gian và lý do.';

  @override
  String get staffLeaveReviewPeriod => 'Thời gian nghỉ';

  @override
  String get staffLeaveReviewTotalDays => 'Tổng số ngày';

  @override
  String staffLeaveTotalDaysValue(int days) {
    return '$days ngày';
  }

  @override
  String get staffTasksCompleteDialogTitle => 'Báo cáo hoàn tất nhiệm vụ';

  @override
  String get staffTasksCompleteResultLabel => 'Kết quả (tùy chọn)';

  @override
  String get staffTasksCompleteConfirmAction => 'Xác nhận hoàn tất';

  @override
  String get staffTasksReviewDialogTitle => 'Yêu cầu bộ phận xem lại';

  @override
  String get staffTasksReviewNoteLabel => 'Ý kiến chỉ đạo';

  @override
  String get staffTasksReviewSendAction => 'Gửi yêu cầu';

  @override
  String get staffTasksAssignFab => 'Giao việc';

  @override
  String get staffTasksExecutiveTopBar => 'Giao việc các bộ phận';

  @override
  String get staffTasksStaffTopBar => 'Nhiệm vụ Ban Giám hiệu';

  @override
  String get staffTasksEmptyTitle => 'Chưa có nhiệm vụ nào';

  @override
  String get staffTasksEmptyExecutiveMessage => 'Nhấn \"Giao việc\" để tạo nhiệm vụ mới cho bộ phận.';

  @override
  String get staffTasksEmptyStaffMessage => 'Bộ phận chưa có việc mới.';

  @override
  String get staffTasksHeroEyebrow => 'CÔNG VIỆC NỘI BỘ';

  @override
  String get staffTasksHeroExecutiveTitle => 'Điều phối nhiệm vụ bộ phận';

  @override
  String get staffTasksHeroStaffTitle => 'Nhiệm vụ từ Ban Giám hiệu';

  @override
  String get staffTasksHeroExecutiveSubtitle => 'Theo dõi tiến độ xử lý, giao việc mới và yêu cầu xem lại khi cần.';

  @override
  String get staffTasksHeroStaffSubtitle => 'Nhận việc và báo cáo kết quả';

  @override
  String staffTasksFilterAllCount(int count) {
    return 'Tất cả ($count)';
  }

  @override
  String staffTasksFilterTodayCount(int count) {
    return 'Hôm nay ($count)';
  }

  @override
  String staffTasksFilterOverdueCount(int count) {
    return 'Quá hạn ($count)';
  }

  @override
  String get staffTasksFilterAllStatuses => 'Mọi trạng thái';

  @override
  String get staffTasksFilterEmptyTitle => 'Không có việc phù hợp';

  @override
  String get staffTasksFilterEmptyMessage => 'Thử chọn mốc thời gian khác hoặc xóa bộ lọc để xem toàn bộ nhiệm vụ.';

  @override
  String staffTasksDetailListHeader(int count) {
    return 'Chi tiết công việc ($count)';
  }

  @override
  String get staffTasksCreateTitle => 'Giao nhiệm vụ cho bộ phận';

  @override
  String get staffTasksCreateTitleLabel => 'Tiêu đề công việc *';

  @override
  String get staffTasksCreateTitleHint => 'Ví dụ: Hoàn tất hồ sơ đầu tháng';

  @override
  String get staffTasksCreateDepartmentLabel => 'Bộ phận phụ trách';

  @override
  String get staffTasksCreateAssigneeLabel => 'Người phụ trách (tuỳ chọn)';

  @override
  String get staffTasksCreateWholeDepartment => 'Giao cả bộ phận';

  @override
  String get staffTasksCreatePriorityLabel => 'Mức độ ưu tiên';

  @override
  String get staffTasksCreatePickDueDate => 'Chọn hạn xử lý (tuỳ chọn)';

  @override
  String staffTasksCreateDueDateValue(String date) {
    return 'Hạn xử lý: $date';
  }

  @override
  String get staffTasksCreateDescriptionLabel => 'Nội dung chi tiết';

  @override
  String get staffTasksCreateDescriptionHint => 'Yêu cầu, mốc bàn giao hoặc lưu ý...';

  @override
  String get staffTasksCreateSubmitAction => 'Giao việc ngay';

  @override
  String get staffTasksStatPending => 'Chờ xử lý';

  @override
  String get staffTasksStatActive => 'Đang làm';

  @override
  String get staffTasksStatCompleted => 'Hoàn thành';

  @override
  String get staffTasksProgressTitle => 'Tiến độ công việc';

  @override
  String staffTasksProgressSummary(int done, int total) {
    return '$done/$total xong';
  }

  @override
  String get staffTasksMeterReview => 'Xem lại';

  @override
  String get staffTasksMeterPending => 'Chờ nhận';

  @override
  String get staffTasksChecklistTitle => 'Việc ưu tiên';

  @override
  String get staffTasksChecklistDetailSubtitle => 'Trạng thái từng việc';

  @override
  String get staffTasksChecklistExecutiveSubtitle => 'Theo dõi trạng thái hoàn tất của các bộ phận';

  @override
  String get staffTasksChecklistStaffSubtitle => 'Mở công việc để nhận hoặc báo hoàn tất.';

  @override
  String get staffTasksChecklistAllDone => 'Tất cả đầu việc trong danh sách đã hoàn thành';

  @override
  String staffTasksDueShort(String date) {
    return 'Hạn $date';
  }

  @override
  String staffTasksDepartmentMeta(String department) {
    return 'Bộ phận: $department';
  }

  @override
  String staffTasksAssignedByMeta(String name) {
    return 'Người giao: $name';
  }

  @override
  String staffTasksDueColon(String date) {
    return 'Hạn: $date';
  }

  @override
  String staffTasksResultReportMeta(String note) {
    return 'Kết quả báo cáo: $note';
  }

  @override
  String get staffTasksActionAccept => 'Tiếp nhận';

  @override
  String get staffTasksActionReportComplete => 'Báo cáo hoàn tất';

  @override
  String get staffTasksActionRequestReview => 'Yêu cầu xem lại';

  @override
  String get staffTasksOverdueBadge => 'Quá hạn';

  @override
  String get staffTasksFieldDepartment => 'Bộ phận';

  @override
  String get staffTasksFieldAssignedBy => 'Người giao';

  @override
  String get staffTasksFieldAssignee => 'Người thực hiện';

  @override
  String get staffTasksFieldCreatedAt => 'Ngày tạo';

  @override
  String get staffTasksFieldDueDate => 'Hạn hoàn thành';

  @override
  String staffTasksDueDateOverdue(String date) {
    return '$date (Quá hạn)';
  }

  @override
  String get staffTasksResultReportTitle => 'Kết quả báo cáo';

  @override
  String get staffTasksHistoryTitle => 'Lịch sử cập nhật';

  @override
  String get rdTaskAllPriorities => 'Mọi mức ưu tiên';

  @override
  String get rdTaskPriorityNormal => 'Bình thường';

  @override
  String get rdTaskPriorityHigh => 'Ưu tiên cao';

  @override
  String get rdTaskPriorityUrgent => 'Khẩn cấp';

  @override
  String get rdTaskOpenInternalNotices => 'Thông báo nội bộ';

  @override
  String get timekeepingTitle => 'Chấm công';

  @override
  String get timekeepingRecordsTab => 'Lịch sử công';

  @override
  String get timekeepingCorrectionsTab => 'Điều chỉnh';

  @override
  String get timekeepingEmptyRecords => 'Chưa có dữ liệu chấm công gần đây.';

  @override
  String get timekeepingEmptyCorrections => 'Chưa có yêu cầu điều chỉnh.';

  @override
  String get timekeepingCheckIn => 'Giờ vào';

  @override
  String get timekeepingCheckOut => 'Giờ ra';

  @override
  String timekeepingWorkdayValue(String days) {
    return '$days công';
  }

  @override
  String get timekeepingFinalized => 'Đã chốt';

  @override
  String get timekeepingIncomplete => 'Thiếu lượt';

  @override
  String timekeepingLateMinutes(int minutes) {
    return 'Muộn $minutes phút';
  }

  @override
  String timekeepingEarlyMinutes(int minutes) {
    return 'Về sớm $minutes phút';
  }

  @override
  String timekeepingOvertimeMinutes(int minutes) {
    return 'Tăng ca $minutes phút';
  }

  @override
  String get timekeepingAddCorrection => 'Gửi điều chỉnh công';

  @override
  String get timekeepingCorrectionTitle => 'Đề nghị chấm công bù';

  @override
  String get timekeepingCorrectionDate => 'Ngày công';

  @override
  String get timekeepingCorrectionType => 'Loại điều chỉnh';

  @override
  String get timekeepingMissingCheckIn => 'Quên chấm vào';

  @override
  String get timekeepingMissingCheckOut => 'Quên chấm ra';

  @override
  String get timekeepingRequestedTime => 'Giờ đề nghị';

  @override
  String get timekeepingCorrectionReason => 'Lý do điều chỉnh';

  @override
  String get timekeepingCorrectionSubmitted => 'Đã gửi phiếu điều chỉnh công chờ phê duyệt.';

  @override
  String get timekeepingStatusDraft => 'Bản nháp';

  @override
  String get timekeepingStatusExpired => 'Hết hạn';

  @override
  String get timekeepingStatusRevoked => 'Đã thu hồi';

  @override
  String get timekeepingScheduleTitle => 'Lịch phân công';

  @override
  String get timekeepingScheduleEmpty => 'Không có phân công nào trong ngày này.';

  @override
  String get timekeepingClassroomsSection => 'Lớp phụ trách';

  @override
  String get timekeepingShiftsSection => 'Ca làm việc';

  @override
  String get timekeepingReplacementsSection => 'Phân công dạy thay / thay ca';

  @override
  String get timekeepingDutiesSection => 'Nhiệm vụ trực';

  @override
  String get timekeepingCoveringBadge => 'Dạy thay';

  @override
  String get timekeepingDayOffBadge => 'Ngày nghỉ lớp';

  @override
  String get timekeepingQuotaSufficient => 'Đủ nhân sự';

  @override
  String get timekeepingQuotaShortage => 'Thiếu nhân sự';

  @override
  String get timekeepingQuotaSurplus => 'Dư nhân sự';

  @override
  String timekeepingReplacingLabel(String name) {
    return 'Thay cho $name';
  }

  @override
  String get timekeepingTimesheetsTitle => 'Bảng công tháng';

  @override
  String get timekeepingTimesheetsEmpty => 'Chưa có bảng công nào được gửi xác nhận.';

  @override
  String timekeepingTimesheetPeriod(String period) {
    return 'Kỳ công $period';
  }

  @override
  String timekeepingTimesheetTotalDays(String days) {
    return 'Tổng cộng: $days công';
  }

  @override
  String timekeepingTimesheetRevision(int revision) {
    return 'Lần gửi #$revision';
  }

  @override
  String get timekeepingTimesheetDisputed => 'Có phản hồi';

  @override
  String get timekeepingTimesheetConfirmed => 'Đã xác nhận';

  @override
  String get timekeepingTimesheetConfirmAction => 'Xác nhận đúng';

  @override
  String get timekeepingTimesheetDisputeAction => 'Báo sai lệch';

  @override
  String get timekeepingTimesheetConfirmTitle => 'Xác nhận bảng công?';

  @override
  String timekeepingTimesheetConfirmMessage(String period) {
    return 'Bạn xác nhận số ngày công kỳ $period là chính xác?';
  }

  @override
  String get timekeepingTimesheetDisputeTitle => 'Phản hồi bảng công';

  @override
  String get timekeepingTimesheetDisputeLabel => 'Nội dung cần kiểm tra';

  @override
  String get timekeepingTimesheetDisputeConfirmTitle => 'Gửi phản hồi tới HR?';

  @override
  String timekeepingTimesheetDisputeConfirmMessage(String period) {
    return 'Bộ phận nhân sự sẽ rà soát bảng công kỳ $period theo phản hồi của bạn.';
  }

  @override
  String get timekeepingTimesheetResponded => 'Đã ghi nhận phản hồi bảng công.';

  @override
  String timekeepingTimesheetShowDays(int count) {
    return 'Xem chi tiết $count ngày';
  }

  @override
  String get timekeepingTimesheetYourNote => 'Phản hồi của bạn';

  @override
  String get timekeepingNoticesTitle => 'Thông báo nội bộ';

  @override
  String get timekeepingNoticesEmpty => 'Chưa có thông báo nội bộ nào.';

  @override
  String get timekeepingNoticeCategoryShift => 'Ca làm';

  @override
  String get timekeepingNoticeCategoryMeeting => 'Họp';

  @override
  String get timekeepingNoticeCategoryGeneral => 'Chung';

  @override
  String get timekeepingNoticeCategoryDirective => 'Chỉ đạo';

  @override
  String get timekeepingNoticePriorityUrgent => 'Khẩn';

  @override
  String get timekeepingNoticePriorityHigh => 'Quan trọng';

  @override
  String get timekeepingNoticeLocation => 'Địa điểm';

  @override
  String get timekeepingNoticeEventTime => 'Thời gian';

  @override
  String get timekeepingLoadMore => 'Tải thêm';

  @override
  String get timekeepingRoleAll => 'Toàn trường';

  @override
  String get timekeepingRoleTeacher => 'Giáo viên';

  @override
  String get timekeepingRolePrincipal => 'Ban Giám hiệu';

  @override
  String get timekeepingRoleHr => 'Nhân sự';

  @override
  String get timekeepingRoleAccountant => 'Kế toán';

  @override
  String get timekeepingRoleChef => 'Bếp / Dinh dưỡng';

  @override
  String get timekeepingRoleGuard => 'Bảo vệ';

  @override
  String get timekeepingRoleParent => 'Phụ huynh';

  @override
  String get timekeepingRoleAdmin => 'Quản trị';

  @override
  String get timekeepingSourceBiometric => 'Máy chấm công';

  @override
  String get timekeepingSourceManual => 'Thủ công';

  @override
  String get timekeepingSourceCorrection => 'Điều chỉnh';

  @override
  String get timekeepingSourceMerged => 'Tổng hợp';

  @override
  String rdTkDayDetailTitle(String dateLabel) {
    return 'Ngày công $dateLabel';
  }

  @override
  String get rdTkDayNoRecord => 'Chưa có dữ liệu chấm công cho ngày này.';

  @override
  String get rdTkDayOffOrLeave => 'Ngày nghỉ / Không phát sinh ca trực.';

  @override
  String get rdTkDayIncompleteHint => 'Phát hiện thiếu giờ vào/ra hoặc sai lệch công — có thể gửi giải trình bù công.';

  @override
  String get rdTkQuickExplainBtn => 'Giải trình / Bù công ngày này';

  @override
  String get rdTkAdjSectionTitle => 'Đơn điều chỉnh / bù công';

  @override
  String get rdTkAdjSaveDraftBtn => 'Lưu nháp';

  @override
  String get rdTkAdjSubmitBtn => 'Gửi duyệt';

  @override
  String get rdTkAdjEditBtn => 'Sửa đơn';

  @override
  String get rdTkAdjCancelBtn => 'Hủy đơn';

  @override
  String get rdTkAdjCancelReasonLabel => 'Lý do hủy đơn';

  @override
  String rdTkAdjCompare(String oldTime, String newTime) {
    return 'Giờ ghi nhận cũ: $oldTime → Đề nghị sửa: $newTime';
  }

  @override
  String get rdTkAdjStatusDraft => 'Bản nháp';

  @override
  String get rdTkScheduleWeekPrev => 'Tuần trước';

  @override
  String get rdTkScheduleWeekNext => 'Tuần sau';

  @override
  String get rdTkScheduleMainBadge => 'Lịch dạy chính';

  @override
  String get rdTkScheduleSubBadge => 'Lịch dạy thay';

  @override
  String get rdTkScheduleShiftDetailTitle => 'Chi tiết ca làm';

  @override
  String get rdTkScheduleSchoolNotices => 'Tin nội bộ';

  @override
  String tkLiveCalendarTitle(int month, int year) {
    return 'Tổng hợp chấm công tháng $month/$year';
  }

  @override
  String tkLiveCalendarSummary(String totalCong, int standardDays, int presentDays, String hours) {
    return 'Tổng công: $totalCong/$standardDays · Có mặt $presentDays ngày · Giờ làm ${hours}g';
  }

  @override
  String tkLiveCalendarLeaves(String paidLeave, String unpaidLeave) {
    return 'Nghỉ hưởng lương: $paidLeave ngày · Không lương: $unpaidLeave ngày';
  }

  @override
  String get studentsSwitchChild => 'Chọn bé';

  @override
  String get studentsNoChildren => 'Tài khoản chưa liên kết học sinh. Liên hệ nhà trường.';

  @override
  String get studentsLoadChildrenError => 'Không tải được danh sách con';

  @override
  String get teacherHomeTitle => 'Hôm nay';

  @override
  String get teacherHomeNotificationsTooltip => 'Thông báo';

  @override
  String teacherHomeNotificationsUnread(int count) {
    return 'Thông báo ($count chưa đọc)';
  }

  @override
  String get teacherHomeQuickActionsTitle => 'Truy cập nhanh';

  @override
  String get teacherHomeQuickAttendance => 'Điểm danh';

  @override
  String get teacherHomeQuickCare => 'Sổ chăm sóc';

  @override
  String get teacherHomeQuickPickups => 'Đón trả';

  @override
  String get teacherHomeQuickAnnouncement => 'Thông báo lớp';

  @override
  String get teacherHomeQuickMenu => 'Thực đơn';

  @override
  String get teacherHomeQuickTimekeeping => 'Chấm công';

  @override
  String get teacherHomeClassOverviewTitle => 'Tổng quan lớp';

  @override
  String get teacherHomeOpenAttendance => 'Điểm danh';

  @override
  String teacherHomeTotalStudents(int count) {
    return 'Sĩ số: $count';
  }

  @override
  String teacherHomeNotRecordedCount(int count) {
    return 'Chưa điểm danh: $count';
  }

  @override
  String get teacherHomePickupTitle => 'Đón trả hôm nay';

  @override
  String get teacherHomePickupDeparted => 'Đã về';

  @override
  String get teacherHomePickupWaiting => 'Đang chờ đón';

  @override
  String teacherHomePickupPresentSummary(int present, int total) {
    return 'Có mặt hôm nay: $present/$total học sinh';
  }

  @override
  String get teacherHomePendingLeavesTitle => 'Đơn xin nghỉ chờ duyệt';

  @override
  String teacherHomePendingLeavesCount(int count) {
    return '$count đơn chờ duyệt (chỉ xem)';
  }

  @override
  String get teacherHomeNoPendingLeaves => 'Không có đơn chờ duyệt.';

  @override
  String get teacherHomeDietaryAlertsTitle => 'Cảnh báo dị ứng lớp';

  @override
  String get teacherHomeOpenMenu => 'Xem thực đơn';

  @override
  String teacherHomeDietaryAlertsCount(int count) {
    return '$count học sinh cần lưu ý dị ứng / y tế';
  }

  @override
  String get teacherHomeNoDietaryAlerts => 'Không có cảnh báo dị ứng trong lớp.';

  @override
  String get teacherHomeTasksTitle => 'Việc cần làm';

  @override
  String get teacherHomeNoTasks => 'Không có việc cần nhắc.';

  @override
  String get teacherHomeRoleLabel => 'Giáo viên';

  @override
  String teacherHomeEyebrow(String date) {
    return '$date · Giáo viên';
  }

  @override
  String get teacherHomeSubtitle => 'Sĩ số, chăm sóc và đón trả hôm nay';

  @override
  String get teacherHomeTodayAttendanceEyebrow => 'SĨ SỐ HÔM NAY';

  @override
  String teacherHomePresentCountLabel(int present, int total) {
    return '$present/$total bé có mặt';
  }

  @override
  String get teacherHomePresentSuffix => 'bé có mặt';

  @override
  String teacherHomeStudentsFraction(int recorded, int total) {
    return '$recorded/$total đã điểm danh';
  }

  @override
  String teacherHomeStudentsCountChip(int count) {
    return '$count đã điểm danh';
  }

  @override
  String get teacherHomeCompleteBadge => 'Đủ';

  @override
  String get teacherHomeAttendanceCompleted => 'Đã hoàn tất điểm danh hôm nay';

  @override
  String get teacherHomeNoStudentsYet => 'Lớp chưa có danh sách học sinh hôm nay';

  @override
  String get teacherHomeChecklistTitle => 'Việc cần làm hôm nay';

  @override
  String teacherHomeChecklistRemaining(int count) {
    return 'Còn $count đầu việc cần xử lý';
  }

  @override
  String get teacherHomeChecklistAttendanceTitle => 'Điểm danh sáng';

  @override
  String teacherHomeChecklistAttendanceSubtitle(int recorded, int total) {
    return '$recorded/$total bé đã ghi nhận';
  }

  @override
  String get teacherHomeChecklistAttendanceFallback => 'Mở bảng điểm danh lớp';

  @override
  String get teacherHomeChecklistCareTitle => 'Ghi sổ chăm sóc';

  @override
  String get teacherHomeChecklistCareSubtitle => 'Ghi bữa ăn, giấc ngủ và hoạt động';

  @override
  String get teacherHomeChecklistPickupTitle => 'Xác nhận đón trả';

  @override
  String get teacherHomeChecklistPickupFallback => 'Đối chiếu người đón, bàn giao an toàn';

  @override
  String get teacherHomeTagDone => 'Xong';

  @override
  String teacherHomeTagRemaining(int count) {
    return 'Còn $count';
  }

  @override
  String get teacherHomeTagTodo => 'Cần làm';

  @override
  String get teacherHomeTagOpen => 'Mở';

  @override
  String teacherHomeTagWaiting(int count) {
    return 'Chờ $count';
  }

  @override
  String get teacherHomeQuickSectionTitle => 'Thao tác nhanh';

  @override
  String get teacherHomeQuickClassMenu => 'Thực đơn lớp';

  @override
  String get teacherHomeQuickLeaveRequests => 'Đơn xin nghỉ';

  @override
  String get teacherHomeQuickStudentList => 'Danh sách bé';

  @override
  String get teacherHomeQuickWorkSchedule => 'Lịch làm việc';

  @override
  String get teacherHomePickupVerifyHint => 'Đối chiếu danh tính trước khi bàn giao';

  @override
  String get teacherHomePendingLeavesNotice => 'Ban giám hiệu duyệt đơn. Giáo viên theo dõi sĩ số.';

  @override
  String get teacherHomeDietaryLoadFailed => 'Không tải được cảnh báo dị ứng · Chạm tải lại';

  @override
  String teacherHomeDietaryLoadFailedWithError(String error) {
    return '$error Cần tải lại trước giờ ăn của bé.';
  }

  @override
  String get teacherHomeNoDietaryAlertsSubtitle => 'Không có cảnh báo dị ứng đang ghi nhận';

  @override
  String get teacherHomeDietaryCheckPortions => 'Kiểm tra kỹ khẩu phần ăn hôm nay.';

  @override
  String teacherHomeDietaryAvoid(String allergens) {
    return 'Cần tránh: $allergens';
  }

  @override
  String get teacherHomeDietaryDetailsLabel => 'Danh sách bé dị ứng';

  @override
  String get teacherHomeOperationalFallbackTitle => 'Nhắc việc vận hành';

  @override
  String get teacherHomeOperationalFallbackBody => 'Kiểm tra tiến độ công việc lớp hôm nay.';

  @override
  String get teacherHomeOperationalOpenAction => 'Mở xử lý';

  @override
  String teacherHomeDietaryHighDangerCount(int count) {
    return 'Dị ứng nặng: $count học sinh cần lưu ý';
  }

  @override
  String get tuitionTitle => 'Học phí';

  @override
  String get tuitionDetailTitle => 'Chi tiết hóa đơn';

  @override
  String get tuitionSummaryDueLabel => 'Còn phải đóng';

  @override
  String get tuitionSummaryAllPaid => 'Đã đóng đủ';

  @override
  String tuitionSummaryUnpaidCount(int count) {
    return '$count hóa đơn chưa đóng đủ';
  }

  @override
  String get tuitionReadOnlyNotice => 'Liên hệ văn phòng để đóng phí. Ứng dụng chỉ hỗ trợ tra cứu.';

  @override
  String get tuitionEmptyTitle => 'Chưa có hóa đơn học phí';

  @override
  String get tuitionEmptyMessage => 'Chưa có hóa đơn cho bé.';

  @override
  String tuitionPeriod(String period) {
    return 'Kỳ $period';
  }

  @override
  String get tuitionPeriodLabel => 'Kỳ học phí';

  @override
  String get tuitionTotalAmount => 'Tổng phải đóng';

  @override
  String get tuitionPaidAmount => 'Đã đóng';

  @override
  String get tuitionRemainingAmount => 'Còn lại';

  @override
  String get tuitionDueDate => 'Hạn đóng';

  @override
  String get tuitionBreakdownTitle => 'Chi tiết các khoản';

  @override
  String get tuitionBaseFee => 'Học phí cơ bản';

  @override
  String get tuitionMealFee => 'Tiền ăn';

  @override
  String get tuitionBusFee => 'Xe đưa đón';

  @override
  String get tuitionExtraFee => 'Phụ thu';

  @override
  String get tuitionDiscount => 'Giảm trừ';

  @override
  String get tuitionPaymentsTitle => 'Lịch sử thanh toán';

  @override
  String get tuitionPaymentsEmpty => 'Chưa có thanh toán';

  @override
  String get tuitionTapToViewReceipt => 'Chạm để xem biên lai';

  @override
  String get tuitionAdjustmentsTitle => 'Điều chỉnh học phí';

  @override
  String get tuitionAdjustmentsEmpty => 'Không có điều chỉnh nào cho hóa đơn này.';

  @override
  String get tuitionAdjustmentDiscount => 'Giảm trừ';

  @override
  String get tuitionAdjustmentSurcharge => 'Phụ thu';

  @override
  String get tuitionAdjustmentRefund => 'Hoàn tiền';

  @override
  String get tuitionReceiptTitle => 'Biên lai thu tiền';

  @override
  String get tuitionReceiptNumber => 'Số biên lai';

  @override
  String get tuitionReceiptPaidAt => 'Thời gian thu';

  @override
  String get tuitionReceiptMethod => 'Hình thức';

  @override
  String get tuitionReceiptTxnRef => 'Mã giao dịch';

  @override
  String get tuitionReceiptAmount => 'Số tiền đã thu';

  @override
  String get tuitionReceiptStudent => 'Học sinh';

  @override
  String get tuitionReceiptClass => 'Lớp';

  @override
  String get tuitionMethodCash => 'Tiền mặt';

  @override
  String get tuitionMethodBankTransfer => 'Chuyển khoản';

  @override
  String get tuitionMethodEwallet => 'Ví điện tử';

  @override
  String get tuitionMethodOther => 'Khác';

  @override
  String get tuitionStatusOverdue => 'Quá hạn';

  @override
  String get tuitionHeroEyebrow => 'Tài chính học đường';

  @override
  String get tuitionHeroTitle => 'Tổng quan học phí';

  @override
  String get tuitionHeroSubtitle => 'Còn lại theo bộ lọc';

  @override
  String get tuitionHeroNeedsReconcile => 'Học phí cần đối soát';

  @override
  String get tuitionHeroSettled => 'Hoàn tất học phí';

  @override
  String get tuitionStatTotal => 'Tổng hóa đơn';

  @override
  String get tuitionStatUnpaid => 'Chưa đóng đủ';

  @override
  String get tuitionStatPaid => 'Đã hoàn tất';

  @override
  String tuitionFilterAllCount(int count) {
    return 'Tất cả ($count)';
  }

  @override
  String tuitionFilterUnpaidCount(int count) {
    return 'Chưa đóng ($count)';
  }

  @override
  String tuitionFilterPaidCount(int count) {
    return 'Đã đóng ($count)';
  }

  @override
  String get tuitionInvoiceListHeader => 'Danh sách hóa đơn';

  @override
  String get tuitionEmptyFilterTitle => 'Không có hóa đơn phù hợp bộ lọc';

  @override
  String get tuitionEmptyFilterMessage => 'Chọn trạng thái khác hoặc xóa bộ lọc.';

  @override
  String get tuitionGuideSectionHeader => 'Hướng dẫn & cơ cấu phí';

  @override
  String tuitionBreakdownAccordionTitle(String period) {
    return 'Cơ cấu khoản thu ($period)';
  }

  @override
  String tuitionBreakdownTotalSubtitle(String amount) {
    return 'Tổng $amount';
  }

  @override
  String get tuitionPaymentGuideTitle => 'Hướng dẫn thanh toán & biên lai';

  @override
  String get tuitionPaymentGuideSubtitle => 'Đối soát trực tiếp với kế toán';

  @override
  String get tuitionDueDateNoteTitle => 'Lưu ý hạn đóng & biên lai điện tử';

  @override
  String get tuitionDueDateNoteSubtitle => 'Cập nhật khi trường xác nhận thu';

  @override
  String get tuitionDueDateNoteBody => 'Mở hóa đơn để xem giao dịch, điều chỉnh và biên lai.';

  @override
  String get tuitionCopyReceiptNumber => 'Sao chép số biên lai';

  @override
  String get tuitionCopyTxnRef => 'Sao chép mã giao dịch';

  @override
  String get rdTuitionAllPeriods => 'Tất cả kỳ';

  @override
  String get rdTuitionPaidAmount => 'Đã đóng';

  @override
  String get tuitionTransferMemoLabel => 'Nội dung chuyển khoản gợi ý';

  @override
  String get tuitionCopyTransferMemo => 'Sao chép nội dung CK';

  @override
  String tuitionCopiedTransferMemo(String memo) {
    return 'Đã sao chép nội dung chuyển khoản: $memo';
  }
}
