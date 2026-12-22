// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get acctNotifications => 'Notifications';

  @override
  String get acctFinanceNotificationsSemantic => 'Financial notifications';

  @override
  String get acctPendingTxTitle => 'Pending transactions';

  @override
  String get acctPendingTxSubtitle =>
      'Approved refunds, purchases, operating expenses & payroll awaiting disbursement and entries needing review';

  @override
  String get acctAlertsTitle => 'Financial alerts';

  @override
  String get acctAlertsSubtitle =>
      'Review overdue tuition, missing vouchers, reconciliation variances, and payslips requiring checks';

  @override
  String get acctQuickReportTitle => 'Quick report';

  @override
  String get acctQuickReportSubtitle =>
      'Compare income and expenses over the last 3 months and browse saved periodic reports';

  @override
  String get acctStudentTuitionLookupTitle => 'Student tuition lookup';

  @override
  String get acctStudentTuitionLookupSubtitle =>
      'Open this period\'s invoice list to view each student\'s multi-period tuition history';

  @override
  String get acctFinanceSystemNotifsTitle => 'Financial & system notifications';

  @override
  String get acctFinanceSystemNotifsSubtitle => 'View refund approvals, expense approvals, and reminders';

  @override
  String get acctBoardTasksTitle => 'Board tasks';

  @override
  String get acctBoardTasksSubtitle => 'Track and update tasks assigned to the Accounting department';

  @override
  String get acctHomeEyebrow => 'TUITION ACCOUNTING';

  @override
  String get acctHomeTitle => 'Financial overview';

  @override
  String get acctHomeSubtitle => 'Track tuition collection, receivables, procurement & payroll by period.';

  @override
  String get acctHeroCollectedEyebrow => 'TOTAL COLLECTED THIS PERIOD';

  @override
  String get acctNotLoaded => 'Not loaded';

  @override
  String acctHeroInvoiceSummary(Object paid, Object total, Object partial) {
    return '$paid/$total fully paid · $partial partially paid';
  }

  @override
  String acctHeroFinanceReportFailed(Object period) {
    return 'Could not load tuition report for period $period';
  }

  @override
  String get acctHeroDefaultSubtitle => 'Balance tuition revenue, receivables, and monthly spending';

  @override
  String acctPeriodBadge(Object period) {
    return 'Period $period';
  }

  @override
  String get acctKpiTotalBilled => 'Total billed';

  @override
  String get acctKpiTuitionCollected => 'Tuition collected';

  @override
  String get acctKpiRemainingDebt => 'Remaining receivables';

  @override
  String get acctKpiTotalOutflow => 'Total expenses & payroll';

  @override
  String get acctSectionControlQuick => 'Quick control & monitoring';

  @override
  String get acctSectionQuickActions => 'Quick accounting actions';

  @override
  String get acctQuickTileTuition => 'Tuition';

  @override
  String get acctQuickTileExpensesPayroll => 'Expenses & Payroll';

  @override
  String get acctQuickTileCashbook => 'Cashbook';

  @override
  String get acctQuickTileTimekeeping => 'Timekeeping';

  @override
  String get acctQuickTileWorkSchedule => 'Work schedule';

  @override
  String get acctSectionClassCollection => 'Collection rate by classroom';

  @override
  String get acctSectionCommitments => 'Procurement & period commitments';

  @override
  String get acctSectionQuickLinks => 'Quick shortcuts';

  @override
  String get acctRemindOverdueTitle => 'Remind overdue tuition';

  @override
  String get acctRemindDebtTitle => 'Send tuition reminders';

  @override
  String acctRemindOverdueMsg(Object period) {
    return 'Send reminders to parents for overdue invoices in period $period?';
  }

  @override
  String acctRemindAllDebtMsg(Object period) {
    return 'Send reminders to parents for all unpaid invoices in period $period?';
  }

  @override
  String get acctSendNotification => 'Send notification';

  @override
  String get acctDeleteFeeScheduleTitle => 'Delete fee schedule template?';

  @override
  String acctDeleteFeeScheduleMsg(Object scope, Object period) {
    return 'Delete fee schedule $scope for period $period. Existing invoices will not be affected.';
  }

  @override
  String get acctDeleteFeeScheduleConfirm => 'Delete fee schedule';

  @override
  String get acctTuitionPageTitle => 'Tuition & Collections';

  @override
  String get acctInvoicesLabel => 'Invoices';

  @override
  String get acctUnpaidDebtLabel => 'Unpaid';

  @override
  String get acctRefundLabel => 'Refunds';

  @override
  String get acctDebtsAndFeesTab => 'Debts · Fees';

  @override
  String get acctPayRefundAction => 'Disburse refund';

  @override
  String get acctSubmitForPrincipalTitle => 'Send for Principal approval?';

  @override
  String acctSubmitForPrincipalMsg(Object employee, Object month, Object year) {
    return 'Confirm that you have fully verified $employee\'s payslip for period $month/$year?';
  }

  @override
  String get acctSubmitForApproval => 'Submit for approval';

  @override
  String get acctPayrollProgressTitle => 'Payroll processing progress';

  @override
  String acctPayslipsCount(Object count) {
    return '$count payslips';
  }

  @override
  String get acctMeterPaid => 'Paid';

  @override
  String get acctMeterAwaitingPay => 'To pay';

  @override
  String get acctMeterAwaitingPrincipal => 'Principal';

  @override
  String get acctMeterDraft => 'Draft';

  @override
  String get acctExpenseBreakdownTitle => 'Purchase & operating expense split';

  @override
  String get acctProcurementLabel => 'Purchases';

  @override
  String get acctOperatingLabel => 'Operating';

  @override
  String get acctExpensesPayrollPageTitle => 'Expenses & Payroll';

  @override
  String get acctPayslipsStatLabel => 'Payslips';

  @override
  String get acctPurchaseOrdersStatLabel => 'Orders';

  @override
  String get acctExpenseRequestsStatLabel => 'Requests';

  @override
  String get acctPayrollLabel => 'Payroll';

  @override
  String get acctPurchaseExpensesLabel => 'Purchases';

  @override
  String get acctOperatingExpensesLabel => 'Operating';

  @override
  String get acctPoDeliveredWaitingTitle => 'Delivered purchase order awaiting payment';

  @override
  String get acctRecordPurchaseExpense => 'Record purchase expense';

  @override
  String get acctOperatingRequestTitle => 'Operating expense request';

  @override
  String get acctDisburseApprovedAction => 'Disburse approved request';

  @override
  String get acctCashbookPageTitle => 'Cashbook & Reconciliation';

  @override
  String get acctEntriesStatLabel => 'Entries';

  @override
  String get acctReconciliationStatLabel => 'Reconciled';

  @override
  String get acctAuditLogStatLabel => 'Audit log';

  @override
  String get acctPendingTxButton => 'Pending transactions';

  @override
  String get acctCashbookReconTab => 'Cashbook · Recon';

  @override
  String get acctPayrollAuditTab => 'Payroll audit';

  @override
  String acctPartialLoadBanner(Object sources) {
    return 'Partially failed to load: $sources. Missing metrics are not shown as 0.';
  }

  @override
  String get acctRetry => 'Retry';

  @override
  String get acctActionRequired => 'Action required';

  @override
  String get acctPeriodPriority => 'Period priority';

  @override
  String get acctStatusStable => 'On track';

  @override
  String get acctOverdueNotLoaded => 'Overdue: Not loaded';

  @override
  String acctOverdueValue(Object amount) {
    return 'Overdue: $amount';
  }

  @override
  String get acctProcurementNotLoaded => 'Procurement: Not loaded';

  @override
  String acctProcurementSummaryChip(Object reqCount, Object orderCount, Object amount) {
    return 'Procurement: $reqCount requests · $orderCount orders ($amount)';
  }

  @override
  String get acctFindTuition => 'Find tuition';

  @override
  String get acctOverduePriorityHint =>
      'Prioritize reviewing overdue receivables and sending tuition reminders before closing the period.';

  @override
  String get acctCashflowNotLoaded => 'Could not load Income · Receivables · Expenses breakdown for this period.';

  @override
  String get acctCashflowMixTitle => 'Income · Receivables · Expenses';

  @override
  String get acctPartialData => 'Partial data';

  @override
  String get acctCollectedShort => 'Collected';

  @override
  String get acctDebtShort => 'Receivables';

  @override
  String get acctExpensesShort => 'Expenses';

  @override
  String get acctCollectionByClassChart => 'Tuition collected by classroom';

  @override
  String get acctPeriodCashflowChart => 'Period cash flow';

  @override
  String get acctClassPrefix => 'Class ';

  @override
  String acctStudentsPaidDelta(Object paid, Object total) {
    return '$paid/$total students';
  }

  @override
  String get acctBarTuitionShort => 'Tuition';

  @override
  String get acctBarTuitionFull => 'Tuition income';

  @override
  String get acctBarOperatingShort => 'Ops';

  @override
  String get acctBarPayrollShort => 'Payroll';

  @override
  String get acctBarPayrollFull => 'Payroll expense';

  @override
  String acctClassRateSummary(Object percent, Object paid, Object total) {
    return '$percent% · $paid/$total students';
  }

  @override
  String acctCollectedAmount(Object amount) {
    return 'Collected: $amount';
  }

  @override
  String acctRemainingAmount(Object amount) {
    return 'Remaining: $amount';
  }

  @override
  String get acctPendingPurchaseReq => 'Pending purchase requests';

  @override
  String acctPendingPurchaseReqCount(Object count) {
    return 'Pending purchase requests ($count)';
  }

  @override
  String get acctCommittedPo => 'Committed purchase orders';

  @override
  String acctCommittedPoCount(Object count) {
    return 'Committed purchase orders ($count)';
  }

  @override
  String get acctPurchaseSpentPeriod => 'Purchase expenses this period';

  @override
  String get acctOperatingSpentPeriod => 'Operating expenses this period';

  @override
  String get acctTotalPayrollFund => 'Total payroll';

  @override
  String acctTotalPayrollFundCount(Object count) {
    return 'Total payroll ($count staff)';
  }

  @override
  String get acctOpenTuitionTab => 'Open Tuition & Receivables';

  @override
  String get acctOpenExpensesTab => 'Open Expenses & Payroll';

  @override
  String get acctOpenCashbookTab => 'Open Cashbook & Reconciliation';

  @override
  String acctAlertsCountSubtitle(Object period, Object count) {
    return '$period · $count items to review';
  }

  @override
  String acctAlertsNotesCount(Object count) {
    return '$count alerts';
  }

  @override
  String get acctAlertsInfoBanner =>
      'Summary of items requiring reconciliation and voucher updates based on current records.';

  @override
  String acctAlertsPartialFail(Object sources) {
    return 'Some alert sources could not be loaded: $sources.';
  }

  @override
  String get acctAlertsEmptyTitle => 'No financial alerts';

  @override
  String get acctAlertsEmptyMsg =>
      'No overdue receivables or reconciliation variances found for loaded sources this period.';

  @override
  String get acctNoteBadge => 'Notice';

  @override
  String get acctFilterAll => 'All';

  @override
  String get acctOpenRefundsAction => 'Open Tuition Refunds';

  @override
  String get acctOpenPurchaseAction => 'Open Purchase Expenses';

  @override
  String get acctOpenOperatingAction => 'Open Operating Expenses';

  @override
  String get acctOpenPayrollAction => 'Open Payroll';

  @override
  String acctPendingTxCountSubtitle(Object period, Object count) {
    return '$period · $count items awaiting disbursement / review';
  }

  @override
  String get acctPendingTxInfoBanner =>
      'Lists only Board-approved items awaiting disbursement and entries needing voucher review. No automated bank matching.';

  @override
  String acctPartialSourcesFail(Object sources) {
    return 'Some data could not be loaded: $sources.';
  }

  @override
  String get acctPendingTxEmptyTitle => 'No pending transactions';

  @override
  String get acctPendingTxEmptyMsg =>
      'All approved items have been disbursed and no entries require voucher review in this filter.';

  @override
  String get acctNeedsReviewShort => 'Review';

  @override
  String get acctTapToViewVoucher => 'Tap to view voucher details';

  @override
  String acctQuickReportSubtitleMonth(Object month) {
    return '3-month comparison up to $month';
  }

  @override
  String get acctQuickReportInfoBanner =>
      'Quick reports support mobile monitoring. Excel exports and detailed ledger reconciliation are available on Web.';

  @override
  String get acctCompareLast3Months => 'Last 3 months comparison';

  @override
  String acctSavedReportsHeader(Object count) {
    return 'Saved periodic reports ($count)';
  }

  @override
  String acctSavedReportsLoadFail(Object error) {
    return 'Could not load saved reports: $error';
  }

  @override
  String get acctSavedReportsEmptyTitle => 'No saved periodic reports';

  @override
  String get acctSavedReportsEmptyMsg => 'Periodic summary reports saved in the system will appear here.';

  @override
  String acctReportDetailLoadFail(Object error) {
    return 'Could not load report details: $error';
  }

  @override
  String get acctNetPositive => 'Net surplus';

  @override
  String get acctNetNegative => 'Net deficit';

  @override
  String get acctMonthDataLoadFailed => 'Unable to load data for this month';

  @override
  String get acctNetDifference => 'Net balance';

  @override
  String get acctOverdueTuitionLabel => 'Overdue tuition';

  @override
  String get acctStatusPublished => 'Published';

  @override
  String get acctStatusDraft => 'Draft';

  @override
  String get acctYes => 'Yes';

  @override
  String get acctNo => 'No';

  @override
  String acctCountItems(Object count) {
    return '$count items';
  }

  @override
  String acctCountFields(Object count) {
    return '$count fields';
  }

  @override
  String acctReportDetailTitle(Object type, Object period) {
    return '$type report details ($period)';
  }

  @override
  String get acctCreatedBy => 'Prepared by';

  @override
  String get acctSavedAt => 'Saved at';

  @override
  String get acctNoteLabel => 'Note';

  @override
  String get acctPreviousMonth => 'Previous month';

  @override
  String get acctNextMonth => 'Next month';

  @override
  String get acctPeriodClosedChip => 'Accounting period closed';

  @override
  String get acctPeriodOpenChip => 'Accounting period open';

  @override
  String acctPeriodClosedBannerMsg(Object month) {
    return '$month has been closed by the Board of Directors. Invoicing, collections/disbursements, adjustments, and reconciliation are locked for this period.';
  }

  @override
  String get acctConflictTitle => 'Data has changed on the server';

  @override
  String get acctConflictFallback =>
      'This record or accounting period was updated in another session. Please reload the latest state before continuing.';

  @override
  String get acctReloadStatus => 'Reload status';

  @override
  String get acctUnknownWriteTitle => 'Write outcome uncertain';

  @override
  String acctUnknownWriteWithDetail(Object detail) {
    return '$detail Please reload status to verify before retrying to avoid duplicate entries.';
  }

  @override
  String get acctUnknownWriteFallback =>
      'Connection interrupted or timed out. The server may have already processed the request — please reload status before retrying.';

  @override
  String get acctStudentFallback => 'Student';

  @override
  String get acctStudentTuitionTitle => 'Student tuition profile';

  @override
  String get acctTuitionScopeChip => 'Tuition scope';

  @override
  String get acctNoTuitionInvoicesTitle => 'No tuition invoices';

  @override
  String get acctStudentNoInvoicesMsg => 'No invoices have been issued for this student yet.';

  @override
  String acctMultiPeriodSummary(Object count) {
    return 'Multi-period summary ($count invoices)';
  }

  @override
  String acctOverdueCountChip(Object count) {
    return '$count overdue';
  }

  @override
  String get acctHasBalanceChip => 'Balance due';

  @override
  String get acctFullyPaidChip => 'Fully paid';

  @override
  String get acctTotalBilledMulti => 'Total billed (all periods)';

  @override
  String get acctTotalCollected => 'Total collected';

  @override
  String get acctTotalRemainingDebt => 'Total remaining balance';

  @override
  String get acctInvoiceHistoryByPeriod => 'Invoice history by period';

  @override
  String acctDueDatePrefix(Object date) {
    return ' · Due $date';
  }

  @override
  String get acctOverdueChip => 'Overdue';

  @override
  String get acctPaidSlashRemaining => 'Paid / Remaining';

  @override
  String get acctTapToOpenInvoiceDetail => 'Tap to open invoice details';

  @override
  String get acctPoDeliveredChip => 'Delivered · Awaiting payment';

  @override
  String get acctNeedsVoucherReviewChip => 'Voucher review needed';

  @override
  String get acctRecordedInCashbookChip => 'Recorded in cashbook';

  @override
  String get acctVoucherWarningTitle => 'Voucher / reconciliation warning';

  @override
  String get acctAmountInflow => 'Amount collected';

  @override
  String get acctAmountTransaction => 'Transaction amount';

  @override
  String get acctRevealShow => 'Show';

  @override
  String get acctRevealHide => 'Hide';

  @override
  String get acctCounterpartyLabel => 'Counterparty';

  @override
  String get acctReferenceCodeLabel => 'Reference code';

  @override
  String get acctPeriodLabel => 'Period';

  @override
  String get acctTimeLabel => 'Time';

  @override
  String get acctMethodLabel => 'Payment method';

  @override
  String get acctDocumentNumberLabel => 'Voucher number';

  @override
  String get acctNotRecorded => 'Not recorded';

  @override
  String get acctTransactionRefLabel => 'Transaction ref';

  @override
  String get acctDescriptionLabel => 'Description';

  @override
  String get acctApprovedByLabel => 'Approved by';

  @override
  String acctActionWithClosedPeriod(Object action) {
    return '$action (Period closed)';
  }

  @override
  String get acctFeeBreakdownTitle => 'Fee breakdown';

  @override
  String get acctTuitionBaseLabel => 'Base tuition';

  @override
  String get acctMealFeeLabel => 'Meal fee';

  @override
  String get acctBusFeeFullLabel => 'Shuttle bus fee';

  @override
  String get acctOtherFeeLabel => 'Other fees';

  @override
  String get acctDiscountLabel => 'Discount';

  @override
  String get acctRemainingToCollect => 'Remaining due';

  @override
  String get acctDueDateLabel => 'Due date';

  @override
  String acctReasonWithText(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String acctInvoiceTotalTransition(Object before, Object after) {
    return 'Invoice total: $before → $after';
  }

  @override
  String acctClassPeriodSubtitle(Object className, Object period) {
    return '$className · Period $period';
  }

  @override
  String get acctCollectTuitionClosed => 'Collect tuition (Period closed)';

  @override
  String get acctCollectTuition => 'Collect tuition';

  @override
  String get acctAdjustFeeClosed => 'Adjust fee (Period closed)';

  @override
  String get acctAdjustFee => 'Adjust fee';

  @override
  String acctAdjustmentLogCount(Object count) {
    return 'Adjustment log ($count)';
  }

  @override
  String acctAdjustmentLoadFail(Object error) {
    return 'Could not load adjustment history: $error';
  }

  @override
  String get acctNoAdjustmentsYet => 'No discounts, surcharges, or refund adjustments recorded.';

  @override
  String acctPaymentsAndReceiptsCount(Object count) {
    return 'Payment history & Receipts ($count)';
  }

  @override
  String acctPaymentsLoadFail(Object error) {
    return 'Could not load payment history: $error';
  }

  @override
  String get acctNoPaymentsYet => 'No payments recorded for this invoice yet.';

  @override
  String get acctReceiptFallbackTitle => 'Receipt';

  @override
  String acctTxnRefShort(Object ref) {
    return ' · Ref $ref';
  }

  @override
  String get acctViewReceipt => 'View receipt';

  @override
  String get acctPurchaseDetailTitle => 'Purchase expense details';

  @override
  String get acctRecordedBadge => 'Recorded';

  @override
  String get acctExpenseAmountLabel => 'Amount paid';

  @override
  String get acctPurchaseOrderCodeLabel => 'Purchase order code';

  @override
  String get acctSupplierLabel => 'Supplier';

  @override
  String get acctCategoryTypeLabel => 'Type';

  @override
  String get acctTxnIdLabel => 'Transaction ID';

  @override
  String get acctNoneLabel => 'None';

  @override
  String get acctRecordedByLabel => 'Recorded by';

  @override
  String get acctPaidDateLabel => 'Payment date';

  @override
  String get acctOperatingDetailTitle => 'Operating expense details';

  @override
  String get acctDisbursedBadge => 'Disbursed';

  @override
  String get acctPayeeLabel => 'Payee';

  @override
  String get acctCategoryLabel => 'Category';

  @override
  String get acctExpenseContentLabel => 'Expense details';

  @override
  String get acctApprovalBasisLabel => 'Approval reference';

  @override
  String get acctPaidTimeLabel => 'Disbursed at';

  @override
  String acctPayrollPeriodSuffix(Object month, Object year) {
    return ' · Payroll $month/$year';
  }

  @override
  String get acctShowSalary => 'Show salary';

  @override
  String get acctHideSalary => 'Hide salary';

  @override
  String get acctDeductionShortfallTitle => 'Deduction shortfall';

  @override
  String acctDeductionShortfallDetail(Object amount) {
    return 'This payslip has a deduction shortfall of $amount. Please review before submitting for approval.';
  }

  @override
  String get acctAdjustAndInsurance => 'Adjustments & Insurance';

  @override
  String get acctSendToPrincipalReview => 'Send for Principal review';

  @override
  String get acctPeriodClosedShort => 'Period closed';

  @override
  String get acctConfirmPaySalary => 'Confirm salary payment';

  @override
  String get acctWorkAndIncomeHeader => 'Attendance & Earnings';

  @override
  String get acctWorkDaysLabel => 'Work days';

  @override
  String acctWorkDaysDetail(Object actual, Object standard, Object paidLeave, Object unpaidLeave) {
    return '$actual/$standard (Paid leave: $paidLeave, Unpaid: $unpaidLeave)';
  }

  @override
  String get acctBaseSalaryLabel => 'Base salary';

  @override
  String get acctPositionAllowanceLabel => 'Position allowance';

  @override
  String get acctLunchAllowanceLabel => 'Meal allowance';

  @override
  String get acctOtherAllowanceLabel => 'Other allowances';

  @override
  String acctOvertimeLabel(Object minutes) {
    return 'Overtime ($minutes min)';
  }

  @override
  String get acctGrossSalaryLabel => 'Gross salary';

  @override
  String get acctDeductionsAndInsuranceHeader => 'Deductions & Insurance';

  @override
  String get acctSocialInsuranceDeduction => 'Social insurance deduction';

  @override
  String get acctSalaryAdvanceLabel => 'Salary advance';

  @override
  String get acctOtherDeductionLabel => 'Other deductions';

  @override
  String get acctInsuranceBasisLabel => 'Insurance basis';

  @override
  String get acctConfirmedLabel => 'Confirmed';

  @override
  String get acctUnconfirmedLabel => 'Unconfirmed';

  @override
  String get acctNetSalaryLabel => 'Net salary';

  @override
  String get acctPaidAtLabel => 'Paid at';

  @override
  String get acctStatusUnpaidFilter => 'Unpaid';

  @override
  String get acctStatusPartialFilter => 'Partial';

  @override
  String get acctStatusPaidFilter => 'Paid';

  @override
  String acctInvoiceListCount(Object count) {
    return 'Invoice list ($count)';
  }

  @override
  String get acctBulkCreateBtn => 'Bulk create';

  @override
  String get acctInvoiceSearchHint => 'Search by student or classroom...';

  @override
  String get acctAllClassesFilter => 'All classrooms';

  @override
  String get acctNoMatchingInvoicesTitle => 'No matching invoices found';

  @override
  String get acctNoMatchingInvoicesMsg => 'Try adjusting your search keyword, classroom, or status filter.';

  @override
  String get acctClearFilters => 'Clear filters';

  @override
  String get acctNoInvoicesInPeriodTitle => 'No invoices for this period';

  @override
  String get acctNoInvoicesInPeriodMsg => 'Tap Bulk create to generate tuition invoices for the selected period.';

  @override
  String acctShowingInvoicesPage(Object shown, Object total, Object page, Object totalPages) {
    return 'Showing $shown/$total invoices (Page $page/$totalPages)';
  }

  @override
  String get acctLoadMore => 'Load more';

  @override
  String acctDueAndTapHint(Object date) {
    return 'Due: $date · Tap to collect / view receipt';
  }

  @override
  String acctDebtSummaryPeriod(Object period) {
    return 'Receivables summary · $period';
  }

  @override
  String acctInvoicesCountChip(Object count) {
    return '$count invoices';
  }

  @override
  String get acctOfWhichOverdue => 'Including overdue';

  @override
  String get acctRemindAllDebts => 'Remind all unpaid';

  @override
  String get acctRemindOverdueOnly => 'Overdue only';

  @override
  String acctDebtListCount(Object count) {
    return 'Receivables list ($count)';
  }

  @override
  String get acctNoDebtPeriodTitle => 'No outstanding balance this period';

  @override
  String get acctNoDebtPeriodMsg => 'All valid invoices have been paid in full.';

  @override
  String acctDebtRowSubtitle(Object className, Object dueDate, Object amount) {
    return '$className · Due $dueDate · Owed $amount';
  }

  @override
  String acctFeeSchedulesCount(Object count) {
    return 'Fee schedules ($count)';
  }

  @override
  String get acctAddFeeScheduleAction => '+ Add fee schedule';

  @override
  String acctNoFeeSchedulePeriodTitle(Object period) {
    return 'No fee schedule for period $period';
  }

  @override
  String get acctNoFeeSchedulePeriodMsg => 'Configure fee templates by classroom for faster and accurate billing.';

  @override
  String get acctCreateFeeScheduleBtn => 'Create fee schedule';

  @override
  String get acctFeeScheduleRulesTitle => 'Fee schedule & discount rules';

  @override
  String get acctFeeScheduleRulesSubtitle => 'Bulk invoicing guide for accountants';

  @override
  String get acctFeeScheduleRulesBody =>
      'Classroom-specific fee schedules take priority over the school-wide default. Once a period is closed, fee schedules cannot be edited or deleted to preserve reconciliation.';

  @override
  String acctDefaultDueDate(Object date) {
    return 'Default due date: $date';
  }

  @override
  String get acctBusFeeShortLabel => 'Bus fee';

  @override
  String get acctExtraFeeShortLabel => 'Extra fee';

  @override
  String get acctDeductionDiscountLabel => 'Discount';

  @override
  String get acctEdit => 'Edit';

  @override
  String get acctDelete => 'Delete';

  @override
  String acctRefundRequestsCount(Object count) {
    return 'Tuition refund requests ($count)';
  }

  @override
  String get acctCreateRequestBtn => 'New request';

  @override
  String get acctRefundEligibleHint =>
      'Refund requests can only be created for invoices with recorded payments in the selected period.';

  @override
  String get acctNoRefundRequestsTitle => 'No tuition refund requests';

  @override
  String get acctNoRefundRequestsMsg => 'Pending and Board-approved refund requests will appear here.';

  @override
  String acctInvoiceNumberHash(Object id) {
    return 'Invoice #$id';
  }

  @override
  String acctPeriodPrefixDot(Object period) {
    return ' · Period $period';
  }

  @override
  String get acctRefundAmountLabel => 'Refund amount';

  @override
  String acctRequestedByPrefix(Object name) {
    return 'Requested by: $name';
  }

  @override
  String acctApprovedBySuffix(Object name) {
    return ' · Approved by: $name';
  }

  @override
  String acctReviewNoteWithText(Object note) {
    return 'Review note: $note';
  }

  @override
  String get acctErrAmountsNonNegative => 'All fee amounts must be non-negative whole numbers';

  @override
  String get acctErrSelectClassroom => 'Please select a classroom';

  @override
  String get acctErrDueDateFormat => 'Due date must use YYYY-MM-DD format';

  @override
  String acctBulkCreateTitle(Object period) {
    return 'Bulk create invoices · Period $period';
  }

  @override
  String get acctScopeWholeSchool => 'Whole school';

  @override
  String get acctScopeByClass => 'By classroom';

  @override
  String get acctTuitionBaseVndField => 'Base tuition (VND)';

  @override
  String get acctMealFeeVndField => 'Meal fee (VND)';

  @override
  String get acctBusFeeVndField => 'Bus fee (VND)';

  @override
  String get acctOtherExtraVndField => 'Other surcharges (VND)';

  @override
  String get acctDiscountVndField => 'Discount (VND)';

  @override
  String get acctDueDateFieldFormat => 'Payment due date (YYYY-MM-DD)';

  @override
  String get acctDeductPriorMealSwitch => 'Auto-deduct prior month excused absence meal credit';

  @override
  String get acctGeneralNoteField => 'General note';

  @override
  String get acctPreviewResultHeader => 'Preview summary';

  @override
  String get acctStudentCountLabel => 'Students';

  @override
  String acctStudentsCountUnit(Object count) {
    return '$count students';
  }

  @override
  String get acctAlreadyInvoicedLabel => 'Already invoiced this period';

  @override
  String get acctStandardPerStudentLabel => 'Standard / student';

  @override
  String acctMealCreditDeductionLabel(Object count) {
    return 'Meal credit deduction ($count students)';
  }

  @override
  String get acctEstimatedTotalLabel => 'Estimated total';

  @override
  String get acctStep1PreviewBtn => 'Step 1: Preview invoices';

  @override
  String acctStep2ConfirmCreateBtn(Object count) {
    return 'Step 2: Confirm creating $count invoices';
  }

  @override
  String get acctCannotCreateDuplicate => 'Cannot create (duplicate invoices exist)';

  @override
  String get acctErrFeesNonNegative => 'All fee items must be non-negative whole numbers';

  @override
  String get acctErrDueDateFormatFull => 'Due date must be in YYYY-MM-DD format';

  @override
  String acctAddFeeSchedulePeriodTitle(Object period) {
    return 'Add fee schedule · $period';
  }

  @override
  String get acctUpdateFeeScheduleTitle => 'Update fee schedule template';

  @override
  String get acctScopeSchoolDefault => 'School-wide default';

  @override
  String get acctExtraFeeVndField => 'Surcharge (VND)';

  @override
  String get acctDueDateShortFormatField => 'Due date (YYYY-MM-DD)';

  @override
  String get acctSaveFeeScheduleBtn => 'Save fee schedule';

  @override
  String get acctRecordPaymentClosed => 'Record payment (Period closed)';

  @override
  String get acctRecordPayment => 'Record payment';

  @override
  String get acctAdjustDiscountSurcharge => 'Adjust discount / surcharge';

  @override
  String get acctViewPaymentsAndReceipts => 'View payment history & receipts';

  @override
  String acctErrPaymentRange(Object max) {
    return 'Payment amount must be between 1 and $max';
  }

  @override
  String get acctErrNonCashRefRequired => 'Bank transfer / e-wallet requires a transaction reference';

  @override
  String acctStudentRemainingSubtitle(Object student, Object amount) {
    return '$student · Remaining $amount';
  }

  @override
  String get acctIdempotentPaymentTitle => 'Safe collection with idempotency lock';

  @override
  String get acctIdempotentRetryMsg => 'The idempotency key stays pinned when retrying within this dialog.';

  @override
  String get acctAmountPaidVndField => 'Payment amount (VND)';

  @override
  String get acctBankQrRefRequiredField => 'Bank / QR transaction ref *';

  @override
  String get acctNoteOptionalField => 'Note (optional)';

  @override
  String get acctSlideUnlockPaymentHint => 'Enter a valid amount to unlock the confirmation slider.';

  @override
  String get acctSlideUnlockPaymentRefHint =>
      'Enter a valid amount and transaction reference to unlock the confirmation slider.';

  @override
  String get acctSlideConfirmPayment => 'Slide to confirm payment';

  @override
  String get acctSlideSubmittingPayment => 'Recording payment';

  @override
  String get acctPaymentFailedFallback => 'Could not record tuition payment';

  @override
  String get acctErrAdjustPositive => 'Enter an adjustment amount greater than 0';

  @override
  String get acctErrDiscountExceedsRemaining => 'Discount cannot exceed the remaining balance';

  @override
  String get acctErrAdjustReasonMinLen => 'Adjustment reason must be at least 5 characters';

  @override
  String get acctAdjustInvoiceTitle => 'Adjust invoice';

  @override
  String get acctSurchargeLabel => 'Surcharge';

  @override
  String get acctAmountVndField => 'Amount (VND)';

  @override
  String get acctAdjustReasonField => 'Adjustment reason (min 5 characters)';

  @override
  String get acctSaveAdjustmentBtn => 'Save adjustment';

  @override
  String get acctPaymentsAndReceiptsTitle => 'Payment history & Receipts';

  @override
  String acctStudentClassPeriodSubtitle(Object student, Object className, Object period) {
    return '$student · $className · Period $period';
  }

  @override
  String get acctNoPaymentsTitle => 'No payment transactions';

  @override
  String get acctInvoiceNoPaymentsMsg => 'No payments have been recorded for this invoice yet.';

  @override
  String acctTxnCodeLine(Object ref) {
    return 'Ref: $ref';
  }

  @override
  String get acctTapToViewReceiptDetail => 'Tap to view receipt details';

  @override
  String get acctReceiptHeaderTitle => 'Payment receipt';

  @override
  String get acctReceiptNumberLabel => 'Receipt no.';

  @override
  String get acctPaymentTypeLabel => 'Method';

  @override
  String get acctThisPaymentAmount => 'This payment';

  @override
  String get acctCumulativePaidTotal => 'Cumulative paid / Total';

  @override
  String acctErrRefundRange(Object max) {
    return 'Refund amount must be between 1 and $max';
  }

  @override
  String get acctErrRefundReasonMinLen => 'Refund reason must be at least 5 characters';

  @override
  String get acctCreateRefundTitle => 'Create tuition refund request';

  @override
  String get acctSelectPaidInvoiceField => 'Select paid invoice';

  @override
  String acctInvoiceDropdownItem(Object student, Object className, Object paid) {
    return '$student ($className) · Paid $paid';
  }

  @override
  String get acctProposedRefundVndField => 'Requested refund amount (VND)';

  @override
  String get acctRefundReasonField => 'Refund reason (min 5 characters)';

  @override
  String get acctSubmitRefundRequestBtn => 'Submit refund request';

  @override
  String get acctErrPaidDateFormat => 'Payment date must be in YYYY-MM-DD format';

  @override
  String get acctErrRefundDocRequired => 'Refund payment voucher number is required';

  @override
  String get acctErrBankTransferRefRequired => 'Bank transfer requires a transaction reference';

  @override
  String get acctPayTuitionRefundTitle => 'Disburse tuition refund';

  @override
  String get acctConfirmRefundPayoutTitle => 'Confirm refund disbursement';

  @override
  String get acctActualPaidDateField => 'Actual payment date (YYYY-MM-DD)';

  @override
  String get acctExpenseVoucherRequiredField => 'Payment voucher no. *';

  @override
  String get acctBankRefRequiredField => 'Bank transfer ref *';

  @override
  String get acctSlideUnlockRefundHint => 'Enter payment date and voucher number to unlock the slider.';

  @override
  String get acctSlideUnlockRefundRefHint =>
      'Enter payment date, voucher number, and transaction reference to unlock the slider.';

  @override
  String get acctSlideConfirmRefund => 'Slide to confirm refund disbursement';

  @override
  String get acctSlideSubmittingRefund => 'Submitting refund disbursement';

  @override
  String get acctRefundPayFailedFallback => 'Could not record tuition refund disbursement';

  @override
  String acctDeliveredOrdersCount(Object count) {
    return 'Delivered orders awaiting payment ($count)';
  }

  @override
  String get acctNoPendingOrdersTitle => 'No purchase orders awaiting payment';

  @override
  String get acctNoPendingOrdersMsg => 'All delivered orders have been fully paid.';

  @override
  String acctOrderDateLine(Object date) {
    return 'Order date: $date';
  }

  @override
  String get acctDeliveredBadge => 'Delivered';

  @override
  String get acctOrderTotalLabel => 'Order total';

  @override
  String get acctRemainingToPayLabel => 'Remaining to pay';

  @override
  String acctPurchaseLedgerHeader(Object period, Object count) {
    return 'Purchase ledger · $period ($count)';
  }

  @override
  String get acctTotalPaidInPeriod => 'Total paid this period';

  @override
  String get acctNoPurchaseVouchersPeriod => 'No purchase expense vouchers this period';

  @override
  String acctDocShort(Object doc) {
    return ' · Doc $doc';
  }

  @override
  String acctOperatingRequestsCount(Object count) {
    return 'Operating expense requests ($count)';
  }

  @override
  String get acctCreateProposalBtn => 'New request';

  @override
  String get acctNoOperatingRequestsTitle => 'No operating expense requests';

  @override
  String get acctNoOperatingRequestsMsg =>
      'Create requests for utilities or maintenance for Board approval before disbursement.';

  @override
  String acctOperatingLedgerHeader(Object month, Object count) {
    return 'Operating ledger · $month ($count)';
  }

  @override
  String get acctTotalOperatingMonth => 'Total monthly operating expenses';

  @override
  String get acctNoOperatingExpensesMonth => 'No operating expenses this month';

  @override
  String get acctProposedAmountLabel => 'Requested amount';

  @override
  String acctReviewCommentLine(Object note) {
    return 'Review comment: $note';
  }

  @override
  String get acctSalaryProtectedTitle => 'Salary figures are masked';

  @override
  String get acctSalaryProtectedMsg =>
      'Tap \"Show salary\" to inspect temporarily; figures auto-hide after inactivity.';

  @override
  String acctTotalPayrollMonthHeader(Object month) {
    return 'Total payroll · $month';
  }

  @override
  String acctPayslipsFullCount(Object count) {
    return '$count payslips';
  }

  @override
  String get acctTotalNetPayLabel => 'Total net pay';

  @override
  String get acctNoPayrollMonthTitle => 'No payroll for this month';

  @override
  String get acctNoPayrollMonthMsg =>
      'HR needs to generate the draft payroll before Accounting can review and disburse.';

  @override
  String get acctGrossShortLabel => 'Gross pay';

  @override
  String get acctNetShortLabel => 'Net pay';

  @override
  String acctWorkAndInsuranceLine(Object actual, Object standard, Object status) {
    return 'Days: $actual/$standard · Insurance: $status';
  }

  @override
  String get acctInsuranceConfirmHint =>
      'Confirm social insurance and enter the verification basis in Adjustments before submitting for Principal review.';

  @override
  String acctPaidOnDate(Object date) {
    return 'Paid $date';
  }

  @override
  String get acctErrPayeeRequired => 'Enter payee / recipient name';

  @override
  String get acctErrExpenseDescRequired => 'Enter expense description';

  @override
  String get acctErrProposedAmountPositive => 'Requested amount must be a positive whole number';

  @override
  String get acctCreateOperatingRequestTitle => 'Create operating expense request';

  @override
  String get acctPayeeRequiredField => 'Payee / recipient *';

  @override
  String get acctExpenseDescRequiredField => 'Expense description *';

  @override
  String get acctProposedAmountVndField => 'Requested amount (VND) *';

  @override
  String get acctSubmittingProposal => 'Submitting request...';

  @override
  String get acctSubmitProposalForApproval => 'Submit for approval';

  @override
  String get acctOperatingRequestFailedFallback => 'Could not submit operating expense request';

  @override
  String get acctErrAdjustmentsNonNegative => 'All adjustment amounts must be non-negative whole numbers';

  @override
  String get acctErrInsuranceBasisRequired => 'Please enter the verification basis when confirming social insurance';

  @override
  String get acctAdjustPayslipTitle => 'Adjust payslip';

  @override
  String get acctBonusAllowanceVndField => 'Bonus / other allowance (VND)';

  @override
  String get acctInsuranceDedVndField => 'Social insurance deduction (VND)';

  @override
  String get acctSalaryAdvanceVndField => 'Salary advance (VND)';

  @override
  String get acctOtherDedVndField => 'Other deductions (VND)';

  @override
  String get acctConfirmInsuranceSwitch => 'Confirm social insurance verified';

  @override
  String get acctInsuranceBasisField => 'Social insurance verification basis';

  @override
  String get acctInsuranceBasisHint => 'e.g. 10.5% contribution per employment contract';

  @override
  String get acctAccountantNoteField => 'Accountant note';

  @override
  String get acctSavePayrollAdjustBtn => 'Save payroll adjustments';

  @override
  String get acctErrPayrollPaidDateFormat => 'Payment date must be in YYYY-MM-DD format';

  @override
  String get acctErrPayrollRefRequired => 'Voucher number / payment reference is required';

  @override
  String get acctConfirmPayrollPayTitle => 'Confirm payroll disbursement';

  @override
  String acctEmployeePeriodSubtitle(Object employee, Object month, Object year) {
    return '$employee · Period $month/$year';
  }

  @override
  String get acctConfirmApprovedPayrollAlertTitle => 'Confirm approved payroll disbursement';

  @override
  String get acctConfirmApprovedPayrollAlertMsg =>
      'Once confirmed by the server, this payslip will be marked Paid and posted to the cashbook.';

  @override
  String get acctPayrollPaidDateField => 'Payment date (YYYY-MM-DD)';

  @override
  String get acctVoucherOrRefRequiredField => 'Voucher no. / Transaction ref *';

  @override
  String get acctSlideUnlockPayrollHint =>
      'Enter payment date and voucher / reference number to unlock the confirmation slider.';

  @override
  String get acctSlideConfirmPayroll => 'Slide to confirm salary payment';

  @override
  String get acctSlideSubmittingPayroll => 'Submitting salary payment';

  @override
  String acctPoDisburseSubtitle(Object code, Object supplier, Object remaining) {
    return '$code · $supplier (Remaining $remaining)';
  }

  @override
  String get acctSlideConfirmPurchase => 'Slide to confirm purchase expense';

  @override
  String get acctSlideSubmittingPurchase => 'Submitting purchase expense';

  @override
  String get acctRecordApprovedOperatingTitle => 'Record approved operating expense';

  @override
  String get acctSlideConfirmOperating => 'Slide to confirm operating expense';

  @override
  String get acctSlideSubmittingOperating => 'Submitting operating expense';

  @override
  String acctErrDisburseRange(Object max) {
    return 'Disbursement amount must be between 1 and $max';
  }

  @override
  String get acctErrExpenseDocRequired => 'Expense voucher number is required';

  @override
  String get acctIdempotentDisburseTitle => 'Disbursement with session idempotency lock';

  @override
  String get acctIdempotentDisburseMsg =>
      'The idempotency key stays pinned across retries in this dialog. Verify voucher details before sliding.';

  @override
  String get acctExpenseAmountVndField => 'Expense amount (VND)';

  @override
  String get acctDisburseFailedFallback => 'Could not record expense disbursement';

  @override
  String acctCashbookIssuesAlertTitle(Object count) {
    return 'Found $count entries needing voucher review';
  }

  @override
  String acctUnreconciledDaysAlertTitle(Object count) {
    return '$count days pending end-of-day reconciliation';
  }

  @override
  String get acctCashbookVerifyAlertMsg =>
      'Check bank statements and cash count sheets to ensure books balance before closing the period.';

  @override
  String get acctCashflowDistributionTitle => 'Cashbook cash flow mix';

  @override
  String acctNetDiffColon(Object amount) {
    return 'Net balance: $amount';
  }

  @override
  String get acctTotalInflowLabel => 'Total inflow';

  @override
  String get acctTotalOutflowLabel => 'Total outflow';

  @override
  String get acctInOutByChannelTitle => 'Inflow · Outflow by payment channel';

  @override
  String get acctPeriodTotalInflow => 'Total inflow this period';

  @override
  String get acctPeriodTotalOutflow => 'Total outflow this period';

  @override
  String get acctPeriodEndingNet => 'Period ending net balance';

  @override
  String get acctCashInOutLabel => 'Cash (In / Out)';

  @override
  String get acctBankInOutLabel => 'Bank transfer (In / Out)';

  @override
  String get acctWalletInOutLabel => 'E-wallet (In / Out)';

  @override
  String acctDailyReconCountTitle(Object count) {
    return 'End-of-day cash reconciliation ($count days)';
  }

  @override
  String acctDaysUnreconciledCount(Object count) {
    return '$count days unreconciled';
  }

  @override
  String get acctAllActiveDaysReconciled => 'All active days reconciled';

  @override
  String acctPendingCountShort(Object count) {
    return '$count pending';
  }

  @override
  String get acctCompleteShort => 'Done';

  @override
  String acctCashbookEntriesCount(Object count) {
    return 'Cashbook entries ($count)';
  }

  @override
  String get acctNoCashbookEntriesTitle => 'No cashbook entries this month';

  @override
  String get acctNoCashbookEntriesMsg =>
      'Tuition collections, refunds, purchases, operating expenses, and payroll payouts appear here automatically.';

  @override
  String acctShowingCashbookPage(Object shown, Object total, Object page, Object totalPages) {
    return 'Showing $shown/$total entries (Page $page/$totalPages)';
  }

  @override
  String acctDayTitle(Object date) {
    return 'Date $date';
  }

  @override
  String acctDaySummarySubtitle(Object count, Object inflow, Object outflow) {
    return '$count txns · In $inflow · Out $outflow';
  }

  @override
  String acctReconEvidenceLine(Object ref, Object actor, Object rev) {
    return 'Voucher: $ref · By $actor (Rev $rev)';
  }

  @override
  String acctHistoryCountBtn(Object count) {
    return 'History ($count)';
  }

  @override
  String get acctReconcileCashBtn => 'Reconcile';

  @override
  String get acctUpdateReconBtn => 'Update recon';

  @override
  String get acctAuditBannerTitle => 'Payroll & period audit trail';

  @override
  String get acctAuditBannerMsg =>
      'All social insurance adjustments, review submissions, salary disbursements, and period close/reopen actions are immutably logged.';

  @override
  String get acctAuditMobileScopeMsg =>
      'Mobile displays payroll audit logs, period close/reopen history, and sub-logs (invoice adjustments, daily reconciliations). Full school financial audit logs are on Web.';

  @override
  String acctPeriodHistoryCount(Object count) {
    return 'Period close / reopen history ($count)';
  }

  @override
  String acctPayrollAuditCount(Object count) {
    return 'Payroll audit logs ($count)';
  }

  @override
  String get acctNoPayrollAuditTitle => 'No payroll audit logs yet';

  @override
  String get acctNoPayrollAuditMsg => 'Adjustments, reviews, and payroll disbursement logs will be recorded here.';

  @override
  String acctNoteWithText(Object note) {
    return 'Note: $note';
  }

  @override
  String acctChangedFieldsLine(Object fields) {
    return 'Changed fields: $fields';
  }

  @override
  String acctShowingRecordsCount(Object shown, Object total) {
    return 'Showing $shown/$total records';
  }

  @override
  String acctActionWithRevision(Object action, Object rev) {
    return '$action (Rev $rev)';
  }

  @override
  String get acctNoAdditionalNote => 'No additional notes.';

  @override
  String get acctErrReconNonNegative => 'All counted figures must be non-negative whole numbers';

  @override
  String get acctErrReconEvidenceRequired => 'Bank statement ref or cash count sheet number is required';

  @override
  String get acctErrReconReasonMinLen => 'Updating reconciliation requires a change reason of at least 5 characters';

  @override
  String acctReconSheetTitle(Object date) {
    return 'Cash reconciliation · $date';
  }

  @override
  String acctReconBookSummary(Object cashIn, Object cashOut, Object bankIn, Object bankOut) {
    return 'Book: Cash $cashIn/$cashOut · Bank $bankIn/$bankOut';
  }

  @override
  String get acctActualCashInField => 'Actual Cash In (VND)';

  @override
  String get acctActualCashOutField => 'Actual Cash Out (VND)';

  @override
  String get acctActualBankInField => 'Actual Bank In (VND)';

  @override
  String get acctActualBankOutField => 'Actual Bank Out (VND)';

  @override
  String get acctActualWalletInField => 'Actual E-wallet In (VND)';

  @override
  String get acctActualWalletOutField => 'Actual E-wallet Out (VND)';

  @override
  String get acctReconEvidenceField => 'Bank statement / Verification ref *';

  @override
  String get acctReconEvidenceHint => 'e.g. STMT-VCB-20261203';

  @override
  String get acctReconNoteField => 'Reconciliation note';

  @override
  String get acctReconUpdateReasonField => 'Reason for update (min 5 characters) *';

  @override
  String get acctSaveDailyReconBtn => 'Save end-of-day reconciliation';

  @override
  String acctReconHistoryTitle(Object date) {
    return 'Reconciliation history · $date';
  }

  @override
  String acctReconHistorySubtitle(Object count) {
    return '$count saved cash count revisions (manual statement verification)';
  }

  @override
  String acctRevisionNumber(Object rev) {
    return 'Revision #$rev';
  }

  @override
  String get acctActualInOutLabel => 'Actual (In / Out)';

  @override
  String get acctBookInOutLabel => 'Book (In / Out)';

  @override
  String acctEditReasonLine(Object reason) {
    return 'Edit reason: $reason';
  }

  @override
  String get acctPendingPaymentFixedIntent =>
      'This payment is awaiting confirmation. Its amount and details stay unchanged. After reloading the ledger, you can confirm the same request again; the app never resends it automatically.';

  @override
  String get acctRetryPendingPayment => 'Confirm the pending payment again';

  @override
  String get acctPendingExpenseFixedIntent =>
      'This expense/payroll operation is awaiting server confirmation. Its payload and idempotency key are frozen to prevent duplicate disbursement.';

  @override
  String get acctRetryPendingExpense => 'Confirm the exact pending disbursement again';

  @override
  String acctRestoredPendingWriteNotice(Object target) {
    return 'A financial operation started before the app closed has an unverified outcome (reference: $target). Reload and verify the ledger before starting a new write.';
  }

  @override
  String get acctConfirmLedgerReconciled => 'Verified actual ledger — unlock operations';

  @override
  String get acctGeneratePayrollBtn => 'Calculate monthly payroll';

  @override
  String acctGeneratePayrollConfirmTitle(String month) {
    return 'Calculate draft payroll for $month';
  }

  @override
  String get acctGeneratePayrollConfirmMsg =>
      'The system will aggregate monthly timesheets and contract salary configs to generate or refresh draft payslips for this period.';

  @override
  String get acctSalaryConfigBtn => 'Salary configs';

  @override
  String get acctSalaryConfigSheetTitle => 'Contract Salary Configurations';

  @override
  String get acctSalaryConfigEmpty => 'No active staff profiles found for salary configuration.';

  @override
  String get acctBaseSalaryField => 'Monthly base salary (VND)';

  @override
  String get acctPositionAllowanceField => 'Position allowance (VND)';

  @override
  String get acctLunchAllowanceField => 'Lunch allowance (VND)';

  @override
  String get acctStandardWorkDaysField => 'Standard workdays / month';

  @override
  String get acctSaveSalaryConfigBtn => 'Save salary config';

  @override
  String get announcementsTitle => 'Class announcements';

  @override
  String get announcementsNewTitle => 'New class announcement';

  @override
  String get announcementsNewAction => 'New announcement';

  @override
  String get announcementsEmptyTitle => 'No class announcements yet';

  @override
  String get announcementsEmptyMessage => 'Announcements from homeroom teachers will appear here.';

  @override
  String get announcementsTargetClass => 'Class';

  @override
  String get announcementsTitleLabel => 'Title';

  @override
  String get announcementsTitleError => 'Title must be between 1 and 160 characters.';

  @override
  String get announcementsContentLabel => 'Content';

  @override
  String get announcementsContentError => 'Content must be between 1 and 2000 characters.';

  @override
  String get announcementsSubmit => 'Send to class parents';

  @override
  String get announcementsConfirmTitle => 'Send class announcement?';

  @override
  String announcementsConfirmMessage(String className) {
    return 'This announcement will be sent to all parents in $className and cannot be recalled.';
  }

  @override
  String get announcementsCreatedSuccess => 'Sent to class parents.';

  @override
  String announcementsByAuthor(String author, String time) {
    return '$author · $time';
  }

  @override
  String get announcementsAllClasses => 'All classes';

  @override
  String get rdAnnOpenCareSameDay => 'Open Care Book for this day';

  @override
  String get rdAnnMessageTeacher => 'Message teacher';

  @override
  String get rdAnnLoadMore => 'Load older activities';

  @override
  String get rdAnnFilterMyChildClass => 'Child\'s class';

  @override
  String get rdAnnFilterAllAnnouncements => 'All announcements';

  @override
  String get announcementsQuickTemplatesLabel => 'Quick templates';

  @override
  String get announcementsTplSuppliesChip => 'Weekly supplies';

  @override
  String get announcementsTplSuppliesTitle => 'Weekly personal supplies reminder';

  @override
  String get announcementsTplSuppliesBody =>
      'Dear Parents, for the new week please pack spare clothes, a face towel, and a labeled water bottle in your child\'s backpack. Thank you!';

  @override
  String get announcementsTplWarmthChip => 'Keep warm';

  @override
  String get announcementsTplWarmthTitle => 'Seasonal weather & warm clothing reminder';

  @override
  String get announcementsTplWarmthBody =>
      'Dear Parents, mornings and late afternoons are getting cooler. Please add a light jacket and 1–2 long-sleeve outfits in your child\'s bag.';

  @override
  String get announcementsTplGrowthChip => 'Growth check';

  @override
  String get announcementsTplGrowthTitle => 'Scheduled height & weight checkup';

  @override
  String get announcementsTplGrowthBody =>
      'Dear Parents, this week our class will conduct routine height and weight checks and update results in the app. Please bring your child on time!';

  @override
  String get announcementsTplActivityChip => 'Class activity';

  @override
  String get announcementsTplActivityTitle => 'Upcoming hands-on class activity';

  @override
  String get announcementsTplActivityBody =>
      'Dear Parents, our class will host a hands-on group activity. Please dress your child in comfortable clothes so everyone can enjoy!';

  @override
  String get attendanceParentTitle => 'Attendance';

  @override
  String get attendanceTeacherTitle => 'Class attendance';

  @override
  String get attendanceNoChild => 'No child is linked to this account yet.';

  @override
  String get attendanceRequestLeave => 'Request leave';

  @override
  String get attendancePrevMonth => 'Previous month';

  @override
  String get attendanceNextMonth => 'Next month';

  @override
  String get attendanceSummaryTitle => 'Monthly summary';

  @override
  String get attendanceCalendarTitle => 'Attendance calendar';

  @override
  String get attendanceDetailsTitle => 'Daily details';

  @override
  String get attendanceEmptyMonth => 'No attendance records for this month yet.';

  @override
  String get attendanceShortPresent => 'P';

  @override
  String get attendanceShortLate => 'L';

  @override
  String get attendanceShortAbsent => 'A';

  @override
  String get attendanceShortAbsentPermission => 'E';

  @override
  String get attendanceCheckIn => 'Check-in';

  @override
  String get attendanceCheckOut => 'Check-out';

  @override
  String get attendancePicker => 'Picked up by';

  @override
  String get attendanceRecordedBy => 'Recorded by';

  @override
  String get attendanceEmptyClass => 'No enrolled students in this class yet.';

  @override
  String get attendanceMarkAllPresent => 'Mark all present';

  @override
  String get attendanceUnsavedTag => 'Unsaved';

  @override
  String get attendanceAddNote => 'Add note';

  @override
  String get attendanceEditNote => 'Edit note';

  @override
  String attendanceNoteSheetTitle(String name) {
    return 'Note · $name';
  }

  @override
  String get attendanceClearNote => 'Clear note';

  @override
  String attendanceSaveCount(int count) {
    return 'Save attendance ($count)';
  }

  @override
  String get attendanceNoChanges => 'No changes to save';

  @override
  String get attendanceDiscardMessage => 'Your unsaved attendance edits will be lost.';

  @override
  String attendanceSaveAllSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count students', one: '1 student');
    return 'Saved attendance for $_temp0.';
  }

  @override
  String attendanceSavePartial(int saved, int failed) {
    return 'Saved $saved, failed $failed. Please check highlighted rows.';
  }

  @override
  String get attendanceSaveUnknown => 'Some save results are unknown due to timeout. Reloaded from server to verify.';

  @override
  String get attendanceRowUnknown =>
      'Save result unknown due to timeout — reloaded latest status from server to verify.';

  @override
  String get attendanceRowAlreadyExists =>
      'Student already had a record on the server — updated to latest server data.';

  @override
  String get attendanceRowFailed => 'Could not save this student. Please review and try again.';

  @override
  String get attendanceMonthlyRateTitle => 'Monthly attendance rate';

  @override
  String attendanceRateSummary(int rate, int attended, int total) {
    return '$rate% · $attended/$total days';
  }

  @override
  String attendanceDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get attendanceUnknownSaveTitle => 'Save result unconfirmed';

  @override
  String get attendanceReloadStatus => 'Reload status';

  @override
  String attendanceUnsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsaved changes',
      one: '1 unsaved change',
    );
    return '$_temp0';
  }

  @override
  String attendanceBulkMarkedPresent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unmarked children',
      one: '1 unmarked child',
    );
    return 'Marked $_temp0 as present.';
  }

  @override
  String get attendanceNoRecordForDay => 'No attendance record for this day';

  @override
  String get attendanceReviewTitle => 'Review before saving';

  @override
  String attendanceReviewDate(String date) {
    return 'Date $date';
  }

  @override
  String attendanceReviewSummary(int dirtyCount, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      dirtyCount,
      locale: localeName,
      other: '$dirtyCount changes',
      one: '1 change',
    );
    String _temp1 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total students', one: '1 student');
    return 'Will save $_temp0 for $_temp1.';
  }

  @override
  String attendanceReviewPermissionCount(int count) {
    return '$count excused';
  }

  @override
  String get attendanceReviewUnmarked => 'Unmarked';

  @override
  String attendanceReviewUnmarkedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unmarked children',
      one: '1 unmarked child',
    );
    return '$_temp0 will remain unchanged and will not be overwritten.';
  }

  @override
  String get attendanceReviewConfirmSave => 'Confirm & save attendance';

  @override
  String get attendanceReviewBack => 'Go back & review';

  @override
  String get attendanceHeadcount => 'Enrolled';

  @override
  String get attendanceProgressTitle => 'Attendance progress';

  @override
  String attendanceProgressSummary(int recorded, int total) {
    return '$recorded/$total children';
  }

  @override
  String attendanceBirthDateLabel(String date) {
    return 'DOB: $date';
  }

  @override
  String get attendanceBirthDateMissing => 'No birth date';

  @override
  String attendanceViewChildIdentity(String name) {
    return 'View face photo and birth date of $name';
  }

  @override
  String get attendanceChildIdentityTitle => 'Student identification';

  @override
  String get attendanceNoFacePhoto => 'No face photo uploaded yet';

  @override
  String get chatNewMessage => 'New message';

  @override
  String get chatSearchHint => 'Search people, children or classes';

  @override
  String get chatEmptyTitle => 'No conversations yet';

  @override
  String get chatEmptyMessage => 'Start a direct conversation with a teacher or parent.';

  @override
  String get chatSearchEmptyTitle => 'No matching chats';

  @override
  String get chatNoMessagesPreview => 'No messages yet';

  @override
  String chatUnreadSemantic(int count) {
    return '$count unread messages';
  }

  @override
  String get chatContactsTitle => 'New message';

  @override
  String get chatContactsSearchHint => 'Search people, children or classes';

  @override
  String get chatContactsEmptyTitle => 'No contacts yet';

  @override
  String get chatContactsEmptyMessage => 'Contacts only include homeroom teachers and linked parents.';

  @override
  String get chatThreadEmptyTitle => 'No messages yet';

  @override
  String get chatThreadEmptyMessage => 'Send the first message to start the conversation.';

  @override
  String get chatLoadOlder => 'Load older messages';

  @override
  String get chatInputHint => 'Type a message';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatSendFailed => 'Failed to send';

  @override
  String get chatSendUnknown => 'Delivery outcome is unknown (timed out). Refresh to verify before resending.';

  @override
  String get chatCheckDelivery => 'Check again';

  @override
  String get chatRetrySend => 'Resend';

  @override
  String get chatDiscardFailed => 'Discard';

  @override
  String get chatEdited => 'Edited';

  @override
  String get chatDeleted => 'Message deleted';

  @override
  String get chatEditAction => 'Edit message';

  @override
  String get chatDeleteAction => 'Delete message';

  @override
  String get chatEditTitle => 'Edit message';

  @override
  String get chatEditLabel => 'Message text';

  @override
  String get chatDeleteConfirmTitle => 'Delete message?';

  @override
  String get chatDeleteConfirmMessage => 'This message content will be hidden for both participants.';

  @override
  String get chatRefreshTooltip => 'Refresh messages';

  @override
  String chatStudentClass(String student, String className) {
    return '$student · $className';
  }

  @override
  String get chatMoreOptions => 'Conversation options';

  @override
  String get chatArchiveAction => 'Archive conversation';

  @override
  String get chatArchiveConfirmTitle => 'Archive conversation?';

  @override
  String get chatArchiveConfirmMessage =>
      'This conversation will be hidden from your active inbox. New messages later may restore it according to school policy.';

  @override
  String get chatArchivedSuccess => 'Conversation archived.';

  @override
  String get chatSafetyAction => 'Safety & school escalation';

  @override
  String get chatSafetyTitle => 'Messaging safety';

  @override
  String get chatSafetyBody =>
      'Kindexa messaging only connects verified parents with their child\'s homeroom teachers.\n\n• To hide a thread from your inbox, choose \"Archive conversation\".\n• For inappropriate content or urgent concerns, take a screenshot and escalate directly to the school office or Principal for official review.';

  @override
  String get rdChatFilterInbox => 'Inbox';

  @override
  String get rdChatFilterArchived => 'Archived';

  @override
  String get rdChatUnarchiveAction => 'Unarchive';

  @override
  String get rdChatUnarchivedNotice => 'Conversation restored to inbox.';

  @override
  String get rdChatFilterAllChildren => 'All children';

  @override
  String get rdChatFilterAllClasses => 'All classes';

  @override
  String get rdChatEmptyArchivedTitle => 'No archived chats';

  @override
  String chatFilterUnread(int count) {
    return 'Unread ($count)';
  }

  @override
  String get chatSeen => 'Seen';

  @override
  String chatSeenAt(String time) {
    return 'Seen · $time';
  }

  @override
  String get chatCopyAction => 'Copy message';

  @override
  String get chatCopiedToast => 'Message copied to clipboard';

  @override
  String get chatEditingBanner => 'Editing message';

  @override
  String get chatCancelEdit => 'Cancel edit';

  @override
  String chatDraftBadge(String draft) {
    return '[Draft] $draft';
  }

  @override
  String get chatRoleHomeroomTeacher => 'Homeroom teacher';

  @override
  String chatRoleParentOf(String student) {
    return 'Parent of $student';
  }

  @override
  String get chatUnreadDivider => 'New messages';

  @override
  String get chatJumpToLatest => 'Latest';

  @override
  String chatJumpToNewCount(int count) {
    return '$count new';
  }

  @override
  String get chatArchivedThreadBanner => 'This conversation is currently archived.';

  @override
  String chatCharCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get chatReportSafetyAction => 'Report / Safety';

  @override
  String get chatSafetyCopyReportTemplate => 'Copy school report note';

  @override
  String get chatSafetyReportTemplateCopied => 'Copied safety report note.';

  @override
  String get chatSafetyOpenSupportLink => 'School support';

  @override
  String get chatReportReasonLabel => 'Reason for report';

  @override
  String get chatReportReasonInappropriate => 'Inappropriate content for school communication';

  @override
  String get chatReportReasonHarassment => 'Harassment or disrespectful language';

  @override
  String get chatReportReasonSpam => 'Spam or abnormal repetitive messages';

  @override
  String get chatReportReasonChildSafety => 'Child safety concern';

  @override
  String get chatReportReasonPrivacy => 'Inappropriate sharing of personal data';

  @override
  String get chatReportSubmitBtn => 'Send to school leadership';

  @override
  String get chatReportSubmittedToast => 'Message report submitted to the school Principal.';

  @override
  String get chatBlockUserBtn => 'Block messages';

  @override
  String get chatUnblockUserBtn => 'Unblock';

  @override
  String get chatBlockedThreadBanner => 'Messaging paused. Attendance & pickup alerts remain active.';

  @override
  String get chatBlockUpdatedToast => 'Updated 1:1 conversation block status.';

  @override
  String chatYouPrefix(String message) {
    return 'You: $message';
  }

  @override
  String chatStudentAllergyContext(String allergies) {
    return 'Allergy alert: $allergies';
  }

  @override
  String get chatQuickTemplatesTooltip => 'Quick replies';

  @override
  String get chatQuickCatCare => 'Meals & nap';

  @override
  String get chatQuickCatHealth => 'Health';

  @override
  String get chatQuickCatPickup => 'Pickup';

  @override
  String get chatQuickCatGeneral => 'General';

  @override
  String get chatQuickTeacherCare1 =>
      'Today your child finished all meals, napped well, and played happily with classmates.';

  @override
  String get chatQuickTeacherCare2 => 'Lunch was a bit slower today, so we encouraged extra afternoon milk.';

  @override
  String get chatQuickTeacherHealth1 => 'We received your health note and will monitor your child closely today.';

  @override
  String get chatQuickTeacherHealth2 =>
      'The weather is turning cooler — please pack a warm jacket in the backpack tomorrow.';

  @override
  String get chatQuickTeacherPickup1 =>
      'We noted today\'s authorized picker. Please remind them to bring their ID card.';

  @override
  String get chatQuickTeacherPickup2 => 'No problem — we will stay with your child in class until you arrive.';

  @override
  String get chatQuickTeacherGeneral1 => 'Got your message — thank you for coordinating with us!';

  @override
  String get chatQuickTeacherGeneral2 => 'We just updated today\'s Care Book — feel free to check the details.';

  @override
  String get chatQuickParentCare1 =>
      'Could you encourage our child to eat veggies and drink warm water today? Thank you!';

  @override
  String get chatQuickParentCare2 => 'How did lunch and nap time go for our child today?';

  @override
  String get chatQuickParentHealth1 =>
      'Our child has a mild runny nose this morning — please keep an eye on them today.';

  @override
  String get chatQuickParentHealth2 =>
      'Our child just returned after being sick — please help monitor their energy today.';

  @override
  String get chatQuickParentPickup1 =>
      'We\'re stuck in traffic and may arrive 15 minutes late — thank you for watching our child.';

  @override
  String get chatQuickParentPickup2 => 'An authorized relative registered in the app will pick up our child today.';

  @override
  String get chatQuickParentGeneral1 => 'Received your message — thank you so much for taking care of our child!';

  @override
  String get chatQuickParentGeneral2 => 'We arrived home safely with our child — thank you teachers!';

  @override
  String get classroomsSwitchClass => 'Choose class';

  @override
  String classroomsStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count students', one: '1 student');
    return '$_temp0';
  }

  @override
  String get classroomsNoClasses => 'You have not been assigned to any class.';

  @override
  String get classroomsTitle => 'Class roster';

  @override
  String get classroomsSearchHint => 'Search by student name or code';

  @override
  String get classroomsFilterAll => 'All';

  @override
  String get classroomsEmptyStudents => 'No enrolled students in this class yet.';

  @override
  String get classroomsEmptySearch => 'No students match your search.';

  @override
  String get classroomsEmptyFilter => 'No students match the selected attendance filter.';

  @override
  String get classroomsClearFilter => 'Show all';

  @override
  String get classroomsLoadMore => 'Load more students';

  @override
  String get classroomsStudentDetailTitle => 'Student profile';

  @override
  String get classroomsHealthAlertTitle => 'Allergy & medical alerts';

  @override
  String get classroomsNoHealthAlert => 'No allergy or medical alerts recorded.';

  @override
  String get classroomsAllergiesLabel => 'Allergies';

  @override
  String get classroomsDiseaseLabel => 'Medical condition / notes';

  @override
  String get classroomsBasicInfoTitle => 'Basic information';

  @override
  String get classroomsStudentCode => 'Student code';

  @override
  String get classroomsClassName => 'Class';

  @override
  String get classroomsBirthDate => 'Date of birth';

  @override
  String get classroomsGender => 'Gender';

  @override
  String get classroomsGenderMale => 'Male';

  @override
  String get classroomsGenderFemale => 'Female';

  @override
  String get classroomsBloodType => 'Blood type';

  @override
  String get classroomsAddress => 'Address';

  @override
  String get classroomsEmergencyContact => 'Emergency contact';

  @override
  String get classroomsAuthorizedPickersTitle => 'Authorized pickups';

  @override
  String get classroomsNoPickers => 'No authorized pickers listed yet.';

  @override
  String get classroomsGrowthTitle => 'Recent growth';

  @override
  String get classroomsNoGrowth => 'No growth records yet.';

  @override
  String get classroomsVaccinationsTitle => 'Vaccinations';

  @override
  String get classroomsNoVaccinations => 'No vaccination records yet.';

  @override
  String get classroomsAttendance30dTitle => '30-day attendance';

  @override
  String get classroomsNoAttendance30d => 'No attendance records in the last 30 days.';

  @override
  String get classroomsMessageParent => 'Message parents';

  @override
  String get classroomsHeadcount => 'Enrolled';

  @override
  String get classroomsNotRecordedShort => 'Unmarked';

  @override
  String get classroomsAttendanceLoadFailedTitle => 'Could not load today\'s attendance';

  @override
  String get classroomsAllergyReminderTitle => 'Allergy & health notes';

  @override
  String get classroomsAllergyReminderMessage => 'Tap any child to view severe allergy alerts and authorized pickers.';

  @override
  String get rdClsQuickAttendance => 'Class attendance';

  @override
  String rdClsStudentAllergyChip(String summary) {
    return 'Allergy: $summary';
  }

  @override
  String get rdClsStudentMedicalChip => 'Medical note';

  @override
  String get rdClsOpenPersonalCareBtn => 'Individual care report';

  @override
  String get rdClsOpenMonthlyAttBtn => 'View monthly attendance';

  @override
  String get rdClsAddStudentBtn => 'Add student';

  @override
  String get rdClsEditStudentBtn => 'Edit student info';

  @override
  String get rdClsStudentFormAddTitle => 'Add student to class';

  @override
  String get rdClsStudentFormEditTitle => 'Edit student profile';

  @override
  String get rdClsStudentFormPreviewTitle => 'Review profile';

  @override
  String get rdClsStudentFormSaved => 'Student information saved successfully.';

  @override
  String get rdClsParentContactsSection => 'Parent contacts';

  @override
  String get rdClsParentPrimaryBadge => 'Primary';

  @override
  String get rdClsHealthInsuranceLabel => 'Health insurance ID';

  @override
  String get rdClsBloodTypeLabel => 'Blood type';

  @override
  String get rdClsGrowthAddBtn => 'Record growth';

  @override
  String get rdClsGrowthSheetTitle => 'Record measurements';

  @override
  String get rdClsGrowthMonthLabel => 'Measurement month (YYYY-MM)';

  @override
  String get rdClsGrowthWeightLabel => 'Weight (kg, 1–120)';

  @override
  String get rdClsGrowthHeightLabel => 'Height (cm, 30–200)';

  @override
  String get rdClsGrowthNoteLabel => 'Growth note';

  @override
  String get rdClsGrowthInvalidInput =>
      'Please enter a valid YYYY-MM month, weight 1–120 kg, height 30–200 cm, and plausible BMI.';

  @override
  String get rdClsGrowthPreviewTitle => 'Confirm growth measurement';

  @override
  String get rdClsGrowthDeleteTitle => 'Delete growth record?';

  @override
  String rdClsGrowthDeleteBody(String month, String studentName) {
    return 'Delete the $month growth record for $studentName?';
  }

  @override
  String get rdClsVaxAddBtn => 'Add vaccination';

  @override
  String get rdClsVaxSheetTitle => 'Record vaccination';

  @override
  String get rdClsVaxNameLabel => 'Vaccine name';

  @override
  String get rdClsVaxDoseLabel => 'Dose number (1–20)';

  @override
  String get rdClsVaxDateLabel => 'Vaccination date';

  @override
  String get rdClsVaxFacilityLabel => 'Vaccination facility';

  @override
  String get rdClsVaxStatusLabel => 'Vaccination status';

  @override
  String get rdClsVaxInvalidInput =>
      'Please enter vaccine name, dose (1–20), and a date not before the child\'s birth date.';

  @override
  String rdClsVaxPreviewTitle(String studentName) {
    return 'Confirm vaccination for $studentName';
  }

  @override
  String get rdClsVaxDeleteTitle => 'Delete vaccination record?';

  @override
  String rdClsVaxDeleteBody(String vaccineName, String studentName) {
    return 'Delete vaccination $vaccineName for $studentName?';
  }

  @override
  String get clsReconcileCandidatesTitle => 'Matching name and birth date found in class roster';

  @override
  String get clsReconcileCandidatesBody =>
      'One or more students in this class share the same name and birth date. Because twins or homonyms may share these fields, please verify the student code below before deciding so duplicate records are not created:';

  @override
  String get clsReconcileConfirmExistingBtn => 'Already created — close form';

  @override
  String get clsReconcileConfirmDistinctBtn => 'Different child — unlock to resubmit';

  @override
  String get appName => 'Kindexa';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSend => 'Send';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonToday => 'Today';

  @override
  String get commonNote => 'Note';

  @override
  String get commonOptional => 'Optional';

  @override
  String commonUpdatedAt(String time) {
    return 'Updated at $time';
  }

  @override
  String get commonStaleData => 'Data may be outdated — pull down to refresh';

  @override
  String get commonStaleShort => 'May be outdated';

  @override
  String get commonOffline => 'You are offline. Displayed data may not be up to date.';

  @override
  String get commonDiscardTitle => 'Discard unsaved changes?';

  @override
  String get commonDiscardMessage => 'The changes you entered will be lost.';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get commonKeepEditing => 'Keep editing';

  @override
  String get commonEmptyTitle => 'Nothing here yet';

  @override
  String get commonRequiredField => 'This field is required';

  @override
  String get commonNotAvailable => '—';

  @override
  String get commonUnread => 'Unread';

  @override
  String get commonMessageOptions => 'Message options';

  @override
  String get commonSheetExpand => 'Expand sheet';

  @override
  String get commonSheetCollapse => 'Collapse sheet';

  @override
  String get commonDetails => 'Details';

  @override
  String get commonCollapse => 'Collapse';

  @override
  String get commonDismissAlert => 'Dismiss alert';

  @override
  String get commonNewTag => 'NEW';

  @override
  String get commonBannerResume => 'Resume ticker';

  @override
  String get commonBannerPause => 'Pause ticker';

  @override
  String get commonBannerNext => 'Next announcement';

  @override
  String get commonBannerClose => 'Close banner';

  @override
  String get commonApprove => 'Approve';

  @override
  String get commonReject => 'Reject';

  @override
  String get commonProcessing => 'Processing';

  @override
  String get commonApproved => 'Approved';

  @override
  String get commonRejected => 'Rejected';

  @override
  String get commonChecklistAllDone => 'All tasks completed today';

  @override
  String commonChecklistProgressSemantic(int done, int total) {
    return 'Completed $done of $total items';
  }

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonOtpHint => 'Enter 6-digit OTP code';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonOther => 'Other';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonConfirmSend => 'Confirm & send';

  @override
  String get commonClearFilter => 'Clear filter';

  @override
  String get commonNotSelected => 'Not selected';

  @override
  String get commonNotRecordedShort => 'Not recorded';

  @override
  String get commonRecordedShort => 'Recorded';

  @override
  String get commonModuleDisabledSnack => 'This feature is not enabled for your school';

  @override
  String get errorNetwork => 'Cannot reach the server. Check your connection and try again.';

  @override
  String get errorTimeout => 'The server took too long to respond. Please retry.';

  @override
  String get errorTimeoutMutation => 'Result unknown. Refresh to verify before sending again.';

  @override
  String get errorBadRequest => 'Invalid data.';

  @override
  String get errorUnauthorized => 'Your session is no longer valid.';

  @override
  String get errorForbidden => 'You do not have permission to access this feature.';

  @override
  String get errorModuleDisabled => 'This module is not enabled for your school.';

  @override
  String get errorNotFound => 'Not found, or outside your access scope.';

  @override
  String get errorConflict => 'Data has changed. Please refresh.';

  @override
  String get errorValidation => 'The information does not meet requirements.';

  @override
  String get errorRateLimited => 'Too many requests. Please wait a moment.';

  @override
  String get errorModuleUnavailable => 'This feature is not available yet.';

  @override
  String get errorMaintenance => 'The system is under maintenance. Please come back later.';

  @override
  String get errorServer => 'Server error. Please try again later.';

  @override
  String get errorMalformed => 'Unexpected response format.';

  @override
  String get errorStorage => 'Unable to access secure device storage. Please retry or sign in again.';

  @override
  String get errorUnknown => 'An unknown error occurred.';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authLoginSubtitle => 'For Parents & School Staff';

  @override
  String get authUsername => 'Username';

  @override
  String get authPassword => 'Password';

  @override
  String get authSchoolCode => 'School code';

  @override
  String get authSchoolCodeHint => 'e.g. KINDEXA-A';

  @override
  String get authSchoolCodeRequired => 'This account exists in several schools. Please enter the school code.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSubmit => 'Sign in';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authForgotPasswordMessage =>
      'Please contact the school office to reset your password. Self-service reset is not supported.';

  @override
  String get authNoRegistration => 'School-issued account · no self-registration';

  @override
  String get authInvalidCredentials => 'Incorrect username or password.';

  @override
  String get authAccountLocked => 'This account is locked. Please contact the school.';

  @override
  String get authCampusLocked => 'Your campus is currently suspended. Please contact the school.';

  @override
  String get authTenantSuspended => 'This school is suspended. Please contact the school.';

  @override
  String get authSessionExpired => 'Your session has expired. Please sign in again.';

  @override
  String get authLoggedOut => 'You have signed out.';

  @override
  String get authLogoutAllConfirmed => 'Signed out and revoked sessions on all devices.';

  @override
  String get authLogoutAllUnconfirmed =>
      'Signed out on this device, but could not confirm remote revocation of other devices due to a network error. Please retry when back online.';

  @override
  String get authLogoutAllFailed =>
      'Signed out on this device, but revoking other devices failed. Sign in again and change your password if you suspect unauthorized access.';

  @override
  String get authLogoutLocalOnly => 'Signed out on this device. Could not notify the server due to a connection error.';

  @override
  String get authLogoutLocalClearFailed =>
      'Ended the active session, but failed to clear secure storage on this device. Verify the device before sharing it.';

  @override
  String get authPasswordChangedRelogin => 'Password changed. Please sign in again.';

  @override
  String get authEmptyCredentials => 'Please enter username and password.';

  @override
  String get authSplashConnecting => 'Checking your session…';

  @override
  String get authSplashOffline => 'Cannot reach the server to verify your session.';

  @override
  String get authUnsupportedRoleTitle => 'Role not supported';

  @override
  String authUnsupportedRoleMessage(String role) {
    return 'The mobile app supports parents, principals, teachers, kitchen, accounting, HR, and guard roles. Admin role \"$role\" should use the school\'s web portal.';
  }

  @override
  String get authLogout => 'Sign out';

  @override
  String get authLogoutConfirm => 'Sign out from this device?';

  @override
  String get authLogoutAllDevices => 'Sign out all devices';

  @override
  String get authLogoutAllConfirm => 'All active sessions on other devices will be revoked immediately. Continue?';

  @override
  String get authContactSchool => 'Contact school';

  @override
  String get passwordTitle => 'Change password';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordConfirm => 'Confirm new password';

  @override
  String get passwordRule => '8–72 characters and different from the current password.';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get passwordLength => 'New password must be 8–72 characters.';

  @override
  String get passwordSame => 'New password must differ from the current one.';

  @override
  String get passwordWrongCurrent => 'Current password is incorrect.';

  @override
  String get passwordSubmit => 'Update password';

  @override
  String get navHome => 'Home';

  @override
  String get navCareBook => 'Care book';

  @override
  String get navPickup => 'Pickup';

  @override
  String get navMessages => 'Messages';

  @override
  String get navAccount => 'Account';

  @override
  String get navMenu => 'Menu';

  @override
  String get navToday => 'Today';

  @override
  String get navClass => 'Class';

  @override
  String get navCare => 'Care';

  @override
  String get navPersonal => 'Me';

  @override
  String get navOverview => 'Overview';

  @override
  String get navApprovals => 'Approvals';

  @override
  String get navOperations => 'Operations';

  @override
  String get navReports => 'Reports';

  @override
  String get navTuition => 'Tuition';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navCashbook => 'Cashbook';

  @override
  String get navMenus => 'Menus';

  @override
  String get navKitchenInventory => 'Kitchen';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navHr => 'HR';

  @override
  String get navStaffing => 'Staffing';

  @override
  String get navTimekeeping => 'Attendance';

  @override
  String get navTimesheet => 'Timesheet';

  @override
  String get navPayroll => 'Payroll';

  @override
  String get navGateDuty => 'Gate';

  @override
  String get navGatePickup => 'Pickup';

  @override
  String get navVisitors => 'Visitors';

  @override
  String get navSecurity => 'Safety';

  @override
  String get navWorkspace => 'Workspace';

  @override
  String navTabBadgeSemantic(String label, String count) {
    return '$label, $count unread';
  }

  @override
  String get authBrandShort => 'Kindexa';

  @override
  String get authBrandPillPreschool => 'Preschool';

  @override
  String get authSplashWelcomePrefix => 'Welcome to';

  @override
  String get authSplashTagline => 'Where little learners start\na joyful journey.';

  @override
  String get authOnboardingSlide1Line1 => 'Explore';

  @override
  String get authOnboardingSlide1Line2 => 'your school';

  @override
  String get authOnboardingSlide2Line1 => 'Learn';

  @override
  String get authOnboardingSlide2Line2 => '& play';

  @override
  String get authOnboardingSlide3Line1 => 'Stay';

  @override
  String get authOnboardingSlide3Line2 => 'connected';

  @override
  String get authOnboardingSkip => 'Skip';

  @override
  String get authOnboardingContinue => 'Continue';

  @override
  String get authOnboardingStart => 'Get started';

  @override
  String get authUsernameRequired => 'Please enter your username';

  @override
  String get authPasswordRequired => 'Please enter your password';

  @override
  String get authSupportShort => 'Support';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get statusPresent => 'Present';

  @override
  String get statusLate => 'Late';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusAbsentPermission => 'Excused';

  @override
  String get statusNotRecorded => 'Not recorded';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusConfirmed => 'Handed over';

  @override
  String get statusResponded => 'Responded';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusPartial => 'Partially paid';

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get authSwitchAccount => 'Sign in with another account';

  @override
  String get privacyShieldHint => 'Content hidden to protect student privacy';

  @override
  String get privacyShowSensitive => 'Show sensitive details';

  @override
  String get privacyHideSensitive => 'Hide sensitive details';

  @override
  String get commonNotFoundRoute => 'Requested screen not found';

  @override
  String get commonBackHome => 'Back to home';

  @override
  String get bootstrapRecoveryTitle => 'Unable to finish startup';

  @override
  String get bootstrapRecoveryRecoverableBody =>
      'The app encountered a temporary issue while loading local settings. Your data remains safe — please tap Retry.';

  @override
  String get bootstrapRecoveryConfigBody =>
      'The build or environment configuration is invalid, so the app stopped safely. Please install an official update or contact school support.';

  @override
  String bootstrapRecoveryCodeLabel(String code) {
    return 'Diagnostic code: $code';
  }

  @override
  String get errorWidgetFallbackMessage => 'A UI component encountered a display issue.';

  @override
  String get errorVersionIncompatible =>
      'This app version is no longer compatible with the school system. Please update to the latest version to continue.';

  @override
  String get diagnosticsButtonLabel => 'Support diagnostics';

  @override
  String get diagnosticsSheetTitle => 'Safe diagnostic summary';

  @override
  String get diagnosticsSheetSubtitle =>
      'The summary below contains no passwords, session tokens, or student personal data. Please review it before copying for support.';

  @override
  String get diagnosticsCopyAction => 'Copy diagnostic summary';

  @override
  String get diagnosticsCopiedToast => 'Copied safe diagnostic summary';

  @override
  String get commonAverageShort => 'AVG';

  @override
  String get commonInsufficientTrendData => 'Not enough data points to plot a trend line';

  @override
  String get commonSinglePointTrendNote => '1 actual data point (0 baseline)';

  @override
  String get mobileDetailAnalyticsTitle => 'Detailed metrics & charts';

  @override
  String get mobileDetailAnalyticsSub => 'Tap to expand in-depth breakdown';

  @override
  String get mobileReconciliationDetailTitle => 'Class & stock variance breakdown';

  @override
  String get mobileShiftChecklistTitle => 'Shift procedure checklist';

  @override
  String mobileShowAllItems(int count) {
    return 'Show all ($count)';
  }

  @override
  String get mobileCollapseItems => 'Collapse list';

  @override
  String get ptFastLeavePresetToday => 'Today';

  @override
  String get ptFastLeavePresetTomorrow => 'Tomorrow';

  @override
  String get ptFastLeavePresetTwoDays => '2 days';

  @override
  String get ptFastPickupDateToday => 'Today';

  @override
  String get ptFastPickupDateTomorrow => 'Tomorrow';

  @override
  String get ptFastMessageTeacher => 'Message teacher';

  @override
  String get ptFastCopyAmount => 'Copy amount';

  @override
  String ptFastCopiedAmount(String amount) {
    return 'Copied amount: $amount';
  }

  @override
  String get ptFastCopyPhone => 'Copy phone number';

  @override
  String ptFastCopiedPhone(String phone) {
    return 'Copied phone: $phone';
  }

  @override
  String get ptFastProfileAdminSection => 'Other administrative info (rarely changed)';

  @override
  String ptFastAttLeaveApproved(String reason) {
    return 'Approved leave: $reason';
  }

  @override
  String ptFastAttLeavePending(String reason) {
    return 'Pending leave request: $reason';
  }

  @override
  String ptFastAttUnsavedHint(int count) {
    return 'Unsaved draft ($count) · Tap Save below to record';
  }

  @override
  String get ptFastAttAllSavedHint => 'All class attendance saved';

  @override
  String get ptCalmAuthUsernameHint => 'Phone number or school-issued username';

  @override
  String get ptCalmAuthPasswordHint => 'Enter your assigned password';

  @override
  String get ptCalmPersonalWithClassSub =>
      'Teachers only add individual notes when extra attention is needed; shared class activities appear above.';

  @override
  String get ptCalmPersonalMorningSub =>
      'Teachers will update shared class activities and any individual notes during the day.';

  @override
  String ptCalmTeacherCareExpandStudents(int count) {
    return 'Select another child for an individual note ($count)';
  }

  @override
  String get ptCalmTeacherCareCollapseStudents => 'Collapse student list';

  @override
  String studentRfidBadgeAssigned(String cardId) {
    return 'RFID: $cardId';
  }

  @override
  String get studentRfidBadgeUnassigned => 'No RFID card';

  @override
  String get studentMealBringOwnBadge => 'Brings own meal';

  @override
  String studentFoodTextureBadge(String texture) {
    return 'Texture: $texture';
  }

  @override
  String get dailyCareParentTitle => 'Care book';

  @override
  String get dailyCareTeacherTitle => 'Class care report';

  @override
  String get dailyCareFilterAll => 'All';

  @override
  String get dailyCareActivities => 'Activities';

  @override
  String get dailyCareMeals => 'Meals';

  @override
  String get dailyCareSleep => 'Sleep';

  @override
  String get dailyCareHealth => 'Health';

  @override
  String get dailyCareClassReport => 'Class report';

  @override
  String get dailyCarePersonalReport => 'Personal daily log';

  @override
  String get dailyCarePrivateNote => 'Private note for your child';

  @override
  String dailyCareRecordedBy(String name) {
    return 'Recorded by: $name';
  }

  @override
  String dailyCareSentAt(String time) {
    return 'Sent at $time';
  }

  @override
  String get dailyCareNotRecorded => 'Not recorded';

  @override
  String get dailyCareEmptyTitle => 'No care reports yet';

  @override
  String get dailyCareEmptyMessage => 'When the teacher sends the daily report, it will appear here.';

  @override
  String get dailyCareEmptyFiltered => 'No care report on the selected day.';

  @override
  String get dailyCareClassSourceError => 'Could not load the class report';

  @override
  String get dailyCarePersonalSourceError => 'Could not load your child\'s personal log';

  @override
  String get dailyCareNoClass => 'Your child is not assigned to a class yet, so there is no class report.';

  @override
  String get dailyCareMediaNotice => 'Activity photos are currently available on the school web portal only.';

  @override
  String get dailyCareFormDate => 'Report date';

  @override
  String get dailyCareStudentNotesTitle => 'Private notes per child';

  @override
  String get dailyCareStudentNotesHelp => 'A private note is sent only to that child\'s parents.';

  @override
  String get dailyCareAddNote => 'Add note';

  @override
  String get dailyCareEditNote => 'Edit note';

  @override
  String dailyCareNoteFor(String name) {
    return 'Private note for $name';
  }

  @override
  String get dailyCareRemoveNote => 'Remove note';

  @override
  String get dailyCarePersonalLog => 'Personal log';

  @override
  String dailyCarePersonalTitle(String name) {
    return 'Personal log · $name';
  }

  @override
  String get dailyCarePersonalSaved => 'Personal log saved';

  @override
  String get dailyCarePreview => 'Preview';

  @override
  String get dailyCarePreviewTitle => 'Review care report';

  @override
  String get dailyCareSubmit => 'Send report';

  @override
  String get dailyCareConfirmTitle => 'Send care report?';

  @override
  String dailyCareConfirmMessage(String className) {
    return 'The class report will be sent to parents of $className. Private notes go only to that child\'s parents.';
  }

  @override
  String get dailyCareSubmitSuccess => 'Care report sent';

  @override
  String get dailyCareUnsaved => 'Unsent changes';

  @override
  String dailyCareSentInfo(String time, String name) {
    return 'Sent at $time · $name';
  }

  @override
  String get dailyCareNotSentYet => 'No report sent for this day';

  @override
  String get dailyCareDiscardChanges => 'Undo';

  @override
  String get dailyCareErrorEmpty => 'Enter a general comment or at least one private note.';

  @override
  String get dailyCareErrorTooLong => 'Each field allows up to 1000 characters.';

  @override
  String get dailyCareErrorFuture => 'Cannot write a report for a future date.';

  @override
  String get dailyCareHistoryTitle => 'Recently sent days';

  @override
  String get dailyCareStudentsError => 'Could not load the class student list';

  @override
  String get dailyCareNoStudents => 'This class has no students.';

  @override
  String dailyCareNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count private notes',
      one: '1 private note',
      zero: 'No private notes',
    );
    return '$_temp0';
  }

  @override
  String get dailyCareNoClassAssigned => 'You are not assigned to any class.';

  @override
  String get dailyCareChangeDateTitle => 'Change date before sending?';

  @override
  String get dailyCareChangeDateMessage =>
      'The current draft is kept for this session but has NOT been sent to parents.';

  @override
  String get dailyCareLeaveTitle => 'Leave without sending?';

  @override
  String get dailyCareLeaveMessage => 'What you entered has not been sent to parents.';

  @override
  String get dailyCareCommonSection => 'General class comments';

  @override
  String get dailyCareChangeClassTitle => 'Switch class before sending?';

  @override
  String get dailyCareChangeClassMessage =>
      'Your draft for the current class is kept for this session but has NOT been sent to parents.';

  @override
  String get dailyCarePickDate => 'Pick date';

  @override
  String get dailyCareYesterday => 'Yesterday';

  @override
  String get dailyCareClearFilter => 'Show all days';

  @override
  String get dailyCareOpenToEdit => 'Open this date to edit';

  @override
  String get dailyCareHistoryEmpty => 'No care reports have been sent for this class yet.';

  @override
  String get dailyCareNoChildSelected => 'No child selected to view the care book.';

  @override
  String get dailyCareDiscardTitle => 'Discard care report draft?';

  @override
  String get dailyCareDiscardBody => 'Your unsaved edits for this date will revert to the last sent version.';

  @override
  String get dailyCareTodayProgressTitle => 'Today\'s care book progress';

  @override
  String dailyCareSectionsFraction(int done) {
    return '$done/4 sections';
  }

  @override
  String dailyCareSectionsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sections', one: '1 section');
    return '$_temp0';
  }

  @override
  String get dailyCareAllergyLoadFailedTitle => 'Could not load class allergy alerts';

  @override
  String dailyCareAllergyLoadFailedMessage(String reason) {
    return '$reason — Allergy list unverified. Please check student profiles before serving meals.';
  }

  @override
  String get dailyCareMealSafetyTitle => 'Class meal safety';

  @override
  String get dailyCareAllergyListStale => 'Allergy list (outdated data)';

  @override
  String get dailyCareAllergyClassTitle => 'Class allergy & medical alerts';

  @override
  String dailyCareChildrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count children', one: '1 child');
    return '$_temp0';
  }

  @override
  String get dailyCarePreviewAllergyUnverifiedTitle => 'Class allergy alerts unverified';

  @override
  String get dailyCarePreviewAllergyUnverifiedMessage =>
      'Could not load allergy data — please review student profiles before sending the report.';

  @override
  String dailyCarePreviewAllergyCountTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count children', one: '1 child');
    return 'Class has $_temp0 with allergy/medical notes';
  }

  @override
  String get dailyCareSleepPickStartHelp => 'Select nap start time';

  @override
  String get dailyCareSleepPickEndHelp => 'Select wake-up time';

  @override
  String get dailyCareSleepEndBeforeStartError => 'Wake-up time must be after sleep start time';

  @override
  String get dailyCareSleepBothRequiredError => 'Please select both start and wake-up times';

  @override
  String get dailyCareSleepSheetTitle => 'Select nap time';

  @override
  String get dailyCareSleepSheetSubtitle => 'Pick the actual start and wake-up times to insert into the Sleep section.';

  @override
  String get dailyCareSleepStartLabel => 'Sleep start';

  @override
  String get dailyCareSleepEndLabel => 'Wake up';

  @override
  String get dailyCareSleepInsertAction => 'Insert sleep time';

  @override
  String get dailyCareSleepPickAction => 'Pick sleep time';

  @override
  String get dailyCareTeacherProgressTitle => 'Today\'s progress';

  @override
  String dailyCareTeacherProgressSummary(int filled, int notesCount) {
    String _temp0 = intl.Intl.pluralLogic(notesCount, locale: localeName, other: '$notesCount notes', one: '1 note');
    return '$filled/4 sections · $_temp0';
  }

  @override
  String get dailyCareAllergyReminderMessage =>
      'Check food allergies and each child\'s health status before sending the report.';

  @override
  String get rdCareStudentPreviewTitle => 'Preview report sent to parent';

  @override
  String rdCareStudentPreviewSub(String studentName) {
    return 'This note will be visible directly in $studentName\'s Parent Care Book.';
  }

  @override
  String get rdCareHistoryEmptyForDate => 'No daily care report saved for the selected date.';

  @override
  String get rdCareHistoryAllDatesBtn => 'Show all dates';

  @override
  String get dailyCareActivitiesHint => 'Class learning activities, play, and overall mood...';

  @override
  String get dailyCareMealsHint => 'How the class ate, portions, and favorite dishes...';

  @override
  String get dailyCareSleepHint => 'Nap schedule and how the children slept...';

  @override
  String get dailyCareHealthHint => 'General health, hygiene, and daily well-being...';

  @override
  String get dailyCareSearchStudentHint => 'Search student name or code...';

  @override
  String get dailyCareNoMatchingStudent => 'No matching students found.';

  @override
  String get dailyCareSleepQuickRangesLabel => 'Quick nap schedules';

  @override
  String get dailyCareFooterEmptyHint => 'Enter at least 1 general section or 1 private note to send';

  @override
  String get dailyCareRecordedBadge => 'Recorded';

  @override
  String get dailyCareNoteSeverityLabel => 'Priority';

  @override
  String get dailyCareNoteSeverityMild => 'Normal';

  @override
  String get dailyCareNoteSeverityMedium => 'Watch';

  @override
  String get dailyCareNoteSeveritySevere => 'Urgent';

  @override
  String get dailyCareQuickPresetBtn => 'Quick fill';

  @override
  String get dailyCareQuickPresetTitle => 'Quick care notes';

  @override
  String get dailyCarePresetActivities1 => 'The class participated eagerly, behaved well, and played kindly together.';

  @override
  String get dailyCarePresetActivities2 => 'Everyone joined morning exercises and enjoyed crafts and play corners.';

  @override
  String get dailyCarePresetMeals1 => 'Children ate well, finished breakfast and lunch, and had afternoon milk.';

  @override
  String get dailyCarePresetMeals2 => 'Most children fed themselves neatly and enjoyed today\'s soup and fruit.';

  @override
  String get dailyCarePresetSleep1 => 'The class napped on time (11:30 – 14:00) soundly and peacefully.';

  @override
  String get dailyCarePresetSleep2 => 'Children settled smoothly, rested well, and woke up refreshed.';

  @override
  String get dailyCarePresetHealth1 => 'Class health was steady with clean handwashing before every meal.';

  @override
  String get dailyCarePresetHealth2 =>
      'With changing weather, teachers reminded children to drink warm water regularly.';

  @override
  String get feedbackTitle => 'Feedback to school';

  @override
  String get feedbackNewTitle => 'Send feedback';

  @override
  String get feedbackNewAction => 'New feedback';

  @override
  String get feedbackEmptyTitle => 'No feedback yet';

  @override
  String get feedbackEmptyMessage => 'Your feedback is sent privately to the school management.';

  @override
  String get feedbackCategory => 'Category';

  @override
  String get feedbackCategoryGeneral => 'General';

  @override
  String get feedbackCategoryHealth => 'Health';

  @override
  String get feedbackCategoryTuition => 'Tuition';

  @override
  String get feedbackCategoryService => 'Service';

  @override
  String get feedbackCategoryComplaint => 'Complaint';

  @override
  String get feedbackSubject => 'Subject';

  @override
  String get feedbackSubjectError => 'Subject must be 3 to 160 characters';

  @override
  String get feedbackMessage => 'Message';

  @override
  String get feedbackMessageError => 'Message must be 10 to 3000 characters';

  @override
  String feedbackForChild(String name) {
    return 'Feedback about $name';
  }

  @override
  String get feedbackSubmit => 'Send feedback';

  @override
  String get feedbackSubmitted => 'Your feedback has been sent.';

  @override
  String get feedbackSchoolResponse => 'School reply';

  @override
  String feedbackResponder(String name, String time) {
    return '$name · $time';
  }

  @override
  String feedbackSentAt(String time) {
    return 'Sent at $time';
  }

  @override
  String get feedbackStatusInProgress => 'In progress';

  @override
  String get feedbackStatusClosed => 'Closed';

  @override
  String get feedbackHeroEyebrow => 'School connection';

  @override
  String get feedbackHeroTitle => 'Feedback & responses';

  @override
  String get feedbackHeroSubtitle => 'Communicate privately directly with school management';

  @override
  String get feedbackPrivacyAlertTitle => 'Feedback privacy';

  @override
  String get feedbackPrivacyAlertMessage =>
      'Parent feedback is sent privately to the principal\'s office and answered within 24 business hours.';

  @override
  String get feedbackStatTotal => 'Total';

  @override
  String get feedbackStatResponded => 'Responded';

  @override
  String get feedbackStatInProgress => 'In progress';

  @override
  String get feedbackHistoryHeader => 'Feedback history';

  @override
  String get guardNotifications => 'Notifications';

  @override
  String get guardGateLogTitle => 'Gate log';

  @override
  String get guardFilterAll => 'All';

  @override
  String get guardLoadMore => 'Load more';

  @override
  String get guardUpdateBtn => 'Update';

  @override
  String get guardGateDirectionArrival => 'Arrival';

  @override
  String get guardGateDirectionDeparture => 'Departure';

  @override
  String get guardStatusWaitingPickup => 'Awaiting pickup';

  @override
  String get guardStatusAbsent => 'Absent';

  @override
  String get guardStatusOpen => 'Open';

  @override
  String get guardStatusNew => 'Newly reported';

  @override
  String get guardStatusInProgress => 'In progress';

  @override
  String get guardStatusHandedOver => 'Handed over';

  @override
  String get guardStatusClosed => 'Closed';

  @override
  String get guardSeverityEmergency => 'Emergency';

  @override
  String get guardSeveritySerious => 'Serious';

  @override
  String get guardSeverityNormal => 'Normal';

  @override
  String get guardPriorityHigh => 'High priority';

  @override
  String get guardPhoneLabel => 'Phone number';

  @override
  String guardPhonePrefix(Object phone) {
    return 'Phone: $phone';
  }

  @override
  String guardPhoneFullPrefix(Object phone) {
    return 'Phone number: $phone';
  }

  @override
  String get guardVehiclePlateLabel => 'License plate';

  @override
  String guardVehiclePlatePrefix(Object plate) {
    return 'Plate: $plate';
  }

  @override
  String guardIdLast4Chip(Object last4) {
    return 'ID ***$last4';
  }

  @override
  String guardIdLast4ColonPrefix(Object last4) {
    return 'ID: ****$last4';
  }

  @override
  String guardIdLast4ParensPrefix(Object last4) {
    return 'National ID (last 4): ****$last4';
  }

  @override
  String guardConfirmIdLast4Line(Object last4) {
    return 'National ID (last 4): ****$last4';
  }

  @override
  String guardCheckInAt(Object time) {
    return 'In $time';
  }

  @override
  String guardCheckOutAt(Object time) {
    return 'Out $time';
  }

  @override
  String guardHostPrefix(Object host) {
    return 'Host: $host';
  }

  @override
  String guardPickerPrefix(Object name) {
    return 'Picker: $name';
  }

  @override
  String guardNotePrefix(Object note) {
    return 'Note: $note';
  }

  @override
  String guardEmergencyContactLine(Object contact, Object phoneLast4) {
    return 'Emergency contact: $contact · ***$phoneLast4';
  }

  @override
  String guardChildLabel(Object name) {
    return '$name';
  }

  @override
  String guardChildWithClass(Object name, Object className) {
    return '$name · $className';
  }

  @override
  String get guardParentFallback => 'parent';

  @override
  String get guardPersonalVehicleFallback => 'Personal vehicle';

  @override
  String get guardVehicleShortFallback => 'Vehicle';

  @override
  String guardVehicleInfoLine(Object info) {
    return 'Vehicle: $info';
  }

  @override
  String get guardOtpProxyChip => 'Proxy OTP';

  @override
  String get guardPhotoComparedCheckbox => 'Verified picker portrait photo (Required)';

  @override
  String get guardNoMatchingStudentsTitle => 'No matching students found';

  @override
  String get guardRecordArrivalBtn => 'Log student arrival';

  @override
  String get guardAllowedAreaField => 'Authorized area';

  @override
  String get guardOrgField => 'Organization / Company';

  @override
  String get guardBadgeNumberField => 'Visitor badge no.';

  @override
  String get guardRecordedByInField => 'Checked in by';

  @override
  String get guardCheckedOutByField => 'Checked out by';

  @override
  String get guardBoardTasksTitle => 'Board tasks';

  @override
  String get guardHandoverNoteField => 'Handover note';

  @override
  String get guardPickerRelationField => 'Relationship to student';

  @override
  String get guardGatePickupTitle => 'Gate Pickup & QR';

  @override
  String get guardGatePickupLockedDesc => 'gate pickup, QR, and OTP';

  @override
  String get guardGateRosterTab => 'Class pickup';

  @override
  String get guardGateArrivalTab => 'Gate arrival';

  @override
  String get guardGateQrOtpTab => 'QR & OTP';

  @override
  String get guardUnknownOutcomeTitle => 'Action result unconfirmed';

  @override
  String get guardUnknownOutcomeFallback =>
      'The submitted action lost connection or timed out. Please reload status from the server to verify before retrying.';

  @override
  String get guardUnknownOtpOutcomeHint =>
      'The OTP request or verification result is unconfirmed. Reloading the list cannot verify this action. Check with the responsible staff member before continuing; write actions remain locked to prevent duplicate requests.';

  @override
  String get guardReloadStatusBtn => 'Reload status';

  @override
  String get guardHomeEyebrow => 'GATE SECURITY';

  @override
  String guardHomeTitle(Object date) {
    return 'Gate duty · $date';
  }

  @override
  String get guardHomeSubtitle => 'Manage visitors, safe student handover, deliveries, and security incidents.';

  @override
  String get guardHomeQuickActionsSection => 'Quick gate actions';

  @override
  String get guardHomeVisitorsInsideSection => 'Visitors currently on campus';

  @override
  String get guardHomeOpenIncidentsSection => 'Active security incidents';

  @override
  String guardIncidentAtLocationSemantic(Object location) {
    return 'Incident details at $location';
  }

  @override
  String get guardHomeLiveScansSection => 'Recent Hikvision face scans';

  @override
  String get guardVisitorCheckoutConfirmTitle => 'Confirm visitor check-out';

  @override
  String guardVisitorCheckoutGateConfirmMsg(Object name) {
    return 'Check out visitor $name from the school gate?';
  }

  @override
  String get guardConfirmGateOutBtn => 'Confirm check-out';

  @override
  String get guardSafetyTitle => 'Incidents & Shift Handover';

  @override
  String get guardSafetyLockedDesc => 'security incidents, shift handover, and emergency activation';

  @override
  String get guardSafetyIncidentsTab => 'Security incidents';

  @override
  String get guardSafetyHandoversTab => 'Shift handover';

  @override
  String get guardEmergencyCardTitle => 'Emergency response mode';

  @override
  String get guardEmergencyCardDesc =>
      'Broadcast an immediate emergency alert to the Board of Directors, teachers, and security team for security, fire, or medical threats.';

  @override
  String get guardEmergencyActivateBtn => 'Activate emergency mode';

  @override
  String get guardLogsTitle => 'Visitors & Deliveries';

  @override
  String get guardLogsLockedDesc => 'visitor log and supplier deliveries';

  @override
  String get guardLogsVisitorsTab => 'Visitor log';

  @override
  String get guardLogsDeliveriesTab => 'Supplier deliveries';

  @override
  String get guardArrivalSearchHint => 'Search student name, code, or card ID...';

  @override
  String get guardArrivalRuleTitle => 'Gate entry rule';

  @override
  String get guardArrivalRuleMsg =>
      'Security only logs student ARRIVALS here. Departures and handovers must be processed under Class pickup.';

  @override
  String get guardArrivalLookupSection => 'Student & picker lookup';

  @override
  String get guardArrivalEmptySearchMsg => 'Check the student name or code, or clear your search filter.';

  @override
  String get guardArrivalNoStudentsCard => 'No student records available for lookup yet.';

  @override
  String guardGateLogTodaySection(Object count) {
    return 'Today\'s gate log ($count)';
  }

  @override
  String get guardGateLogEmptyToday => 'No gate entries recorded today.';

  @override
  String get guardConfirmPickupTitle => 'Verify & confirm handover';

  @override
  String get guardConfirmMandatoryAlertTitle => 'Verification required before handover';

  @override
  String get guardConfirmMandatoryAlertMsg =>
      'Confirmation unlocks only after verifying ID documents, photo, and license plate (if applicable).';

  @override
  String get guardConfirmIdentityCheck => 'Verified picker identity & ID documents (Required)';

  @override
  String guardConfirmVehicleCheck(Object plate) {
    return 'Verified vehicle & license plate $plate (Required)';
  }

  @override
  String get guardConfirmAbsentOverride => 'Student is physically present today (exception handover)';

  @override
  String get guardHandoverNoteOptional => 'Handover note (optional)';

  @override
  String get guardConfirmPickupSubmitBtn => 'Confirm handover';

  @override
  String get guardPickerHasPhotoHint => 'Picker photo on file — in-person visual comparison required.';

  @override
  String get guardDeliveryCheckoutTitle => 'Confirm delivery departure';

  @override
  String guardDeliveryCheckoutMsg(Object supplier) {
    return 'Check out delivery vehicle from $supplier at the school gate?';
  }

  @override
  String get guardDeliveryCheckoutBtn => 'Check out vehicle';

  @override
  String get guardDeliveryStatExpectedPo => 'Pending POs';

  @override
  String get guardDeliveryStatTodayVehicles => 'Today\'s trucks';

  @override
  String get guardDeliveryStatusInside => 'Delivering';

  @override
  String get guardDeliveryStatusDeparted => 'Departed';

  @override
  String get guardDeliveryLogInBtn => 'Log delivery arrival';

  @override
  String guardDeliveryExpectedOrdersHeader(Object count) {
    return 'Approved POs awaiting delivery ($count)';
  }

  @override
  String guardDeliveryLogHeader(Object total, Object inside) {
    return 'Delivery log ($total · $inside on campus)';
  }

  @override
  String get guardDeliverySearchHint => 'Search supplier, driver, PO code, phone, recipient, plate...';

  @override
  String get guardDeliveryFilterEmptyTitle => 'No matching deliveries';

  @override
  String get guardDeliveryFilterEmptyMsg => 'Try another keyword or clear filters to view all deliveries.';

  @override
  String get guardDeliveryEmptyDay => 'No supplier deliveries logged today.';

  @override
  String get guardDeliveryReceiveByPoBtn => 'Log vehicle for this PO';

  @override
  String guardDeliveryDetailSemantic(Object supplier) {
    return 'Delivery details for $supplier';
  }

  @override
  String guardDeliveryCardSubtitle(Object driver, Object plate, Object recipient) {
    return 'Driver: $driver$plate · Recipient: $recipient';
  }

  @override
  String guardDeliveryPoCodePrefix(Object code) {
    return 'PO: $code';
  }

  @override
  String get guardDeliveryValidationError => 'Please enter supplier, driver, items, and recipient.';

  @override
  String get guardDeliveryLinkPoLabel => 'Link Purchase Order (PO)';

  @override
  String get guardDeliveryNoPoOption => 'No linked purchase order';

  @override
  String get guardDeliverySupplierField => 'Supplier *';

  @override
  String get guardDeliveryDriverField => 'Delivery person / Driver *';

  @override
  String get guardDeliveryItemsField => 'Delivered items *';

  @override
  String get guardDeliveryRecipientField => 'Recipient / Department *';

  @override
  String get guardDeliverySubmitBtn => 'Check in delivery vehicle';

  @override
  String get guardDirectHandoverTitle => 'Direct student handover';

  @override
  String get guardSelectRegisteredPicker => 'Select authorized picker';

  @override
  String get guardEnterOtherPicker => 'Enter another picker';

  @override
  String get guardUnregisteredPickerTitle => 'Unregistered picker policy';

  @override
  String get guardUnregisteredPickerMsg =>
      'Unregistered pickers must provide a parent-verified OTP or direct management approval — never bypass verification.';

  @override
  String get guardPickerNameRequiredField => 'Picker full name *';

  @override
  String get guardPickerRelationHint => 'e.g. Grandfather, Aunt';

  @override
  String get guardVerifiedOtpIdField => 'Verified OTP session ID (if any)';

  @override
  String get guardDirectIdentityCheck => 'Verified picker identity (Required)';

  @override
  String guardDirectVehicleCheck(Object plate) {
    return 'Verified license plate $plate (Required)';
  }

  @override
  String get guardDirectAbsentOverride => 'Student attended school today (exception handover)';

  @override
  String get guardDirectHandoverSubmitBtn => 'Confirm direct handover';

  @override
  String get guardSchoolStaffFallback => 'School staff';

  @override
  String guardAtTimeSuffix(Object time) {
    return ' at $time';
  }

  @override
  String guardActivatedByLine(Object actor, Object timeSuffix) {
    return 'Activated by $actor$timeSuffix';
  }

  @override
  String guardEmergencyActiveSemantic(Object title) {
    return 'Active emergency mode alert: $title';
  }

  @override
  String get guardEmergencyActiveBannerTitle => 'EMERGENCY MODE ACTIVE';

  @override
  String get guardEmergencyContactBoardNote => 'Contact the Board of Directors to end emergency mode.';

  @override
  String get guardMethodQr => 'QR scan';

  @override
  String get guardMethodOtp => 'OTP code';

  @override
  String get guardMethodGateDevice => 'Gate terminal';

  @override
  String get guardMethodPickup => 'Student handover';

  @override
  String get guardMethodManual => 'Manual';

  @override
  String get guardGateLogSubtitle => 'Daily log of student gate arrivals and handover departures.';

  @override
  String get guardReadOnlyChip => 'Read-only';

  @override
  String get guardGateLogEmptyTitle => 'No gate logs yet';

  @override
  String get guardGateLogEmptyMsg => 'No arrival or departure records found for the selected date.';

  @override
  String get guardGateLogFilterEmptyTitle => 'No matching gate entries';

  @override
  String get guardGateLogFilterEmptyMsg => 'Try another filter to view all gate entries for the day.';

  @override
  String guardRecordedByPrefix(Object name) {
    return 'Logged by: $name';
  }

  @override
  String get guardCreateHandoverTitle => 'Create shift handover log';

  @override
  String get guardShiftField => 'Duty shift *';

  @override
  String get guardNoReceiversMsg => 'No eligible handover recipients available.';

  @override
  String get guardReceiverField => 'Incoming guard *';

  @override
  String get guardKeysEquipmentField => 'Keys & equipment';

  @override
  String get guardSaveSendHandoverBtn => 'Save & send handover';

  @override
  String get guardAcceptHandoverTitle => 'Confirm shift takeover';

  @override
  String guardAcceptHandoverAlertTitle(Object name) {
    return 'Review handover from $name';
  }

  @override
  String guardAcceptHandoverAlertMsg(Object visitors, Object incidents) {
    return 'Visitors remaining: $visitors · Open incidents: $incidents. Slide below after verifying all keys and equipment.';
  }

  @override
  String get guardAcceptHandoverNoteField => 'Acceptance note (optional)';

  @override
  String get guardSlideAcceptHandoverLabel => 'Slide to accept shift';

  @override
  String get guardSlideAcceptHandoverConfirmed => 'Shift accepted';

  @override
  String get guardEmergencyOnlyBoardTitle => 'Only the Board of Directors can resolve';

  @override
  String get guardEmergencyOnlyBoardMsg =>
      'Use only in real emergencies. A high-priority alert will be sent to the Board, teachers, and security staff.';

  @override
  String get guardEmergencyTypeField => 'Emergency category *';

  @override
  String get guardEmergencyTitleField => 'Alert title *';

  @override
  String get guardEmergencyInstructionsField => 'Immediate instructions *';

  @override
  String get guardSlideActivateEmergencyLabel => 'Slide to activate emergency';

  @override
  String get guardSlideActivateEmergencyConfirmed => 'Broadcasting emergency alert...';

  @override
  String get guardHandoverStatTotal => 'Logs';

  @override
  String get guardHandoverStatPending => 'Pending';

  @override
  String get guardHandoverStatAccepted => 'Accepted';

  @override
  String get guardHandoverSafeProcessTitle => 'Secure shift handover process';

  @override
  String get guardHandoverSafeProcessMsg =>
      'Only the designated incoming guard sees the button to accept the shift handover.';

  @override
  String get guardCreateHandoverBtn => 'Create shift handover';

  @override
  String get guardHandoverEmptyDay => 'No shift handover logs recorded today.';

  @override
  String guardHandoverFromToLine(Object from, Object to) {
    return 'From: $from → To: $to';
  }

  @override
  String get guardHandoverAcceptedChip => 'Accepted';

  @override
  String get guardHandoverPendingChip => 'Pending';

  @override
  String guardHandoverVisitorsRemainingChip(Object count) {
    return 'Visitors remaining: $count';
  }

  @override
  String guardHandoverOpenIncidentsChip(Object count) {
    return 'Open incidents: $count';
  }

  @override
  String guardHandoverEquipmentPrefix(Object items) {
    return 'Keys & equipment: $items';
  }

  @override
  String guardHandoverAcceptNotePrefix(Object note) {
    return 'Acceptance note: $note';
  }

  @override
  String guardHandoverCreatedAt(Object time) {
    return 'Created at $time';
  }

  @override
  String guardHandoverAcceptedAtSuffix(Object time) {
    return ' · Accepted at $time';
  }

  @override
  String get guardAcceptHandoverBtn => 'Accept shift';

  @override
  String guardShiftPendingBadge(Object shift) {
    return '$shift · Pending handover';
  }

  @override
  String guardShiftOnDutyBadge(Object shift) {
    return '$shift · On duty';
  }

  @override
  String get guardQuickSearchBtn => 'Find student / picker';

  @override
  String get guardReportIncidentBtn => 'Report incident';

  @override
  String guardHeroHeadlineVisitors(Object count) {
    return '$count visitors on campus';
  }

  @override
  String get guardHeroEyebrow => 'GATE SECURITY STATUS';

  @override
  String guardHeroSubtitle(Object waiting, Object verify, Object incidents, Object handovers) {
    return '$waiting awaiting pickup · $verify to verify · $incidents open incidents · $handovers pending handovers';
  }

  @override
  String get guardHeroBadgeAttention => 'Needs attention';

  @override
  String get guardHeroBadgeStable => 'All clear';

  @override
  String get guardKpiWaitingPickup => 'Awaiting pickup';

  @override
  String get guardKpiNeedsVerification => 'Needs verification';

  @override
  String get guardKpiVisitorsInside => 'Visitors inside';

  @override
  String get guardKpiOpenIncidents => 'Open incidents';

  @override
  String get guardKpiDeliveries => 'Deliveries';

  @override
  String get guardChecklistTitle => 'Shift & gate inspection checklist';

  @override
  String get guardChecklistSubtitle => 'Tap each item to confirm start-of-shift security checks';

  @override
  String get guardChecklistAllDone => 'Start-of-shift security inspection complete';

  @override
  String get guardChecklistPerimeterTitle => 'Check gate locks, barriers & drop-off zone';

  @override
  String get guardChecklistPerimeterSub => 'Ensure entrances and exits are clear and safe for children';

  @override
  String get guardChecklistPerimeterTag => 'Shift start';

  @override
  String get guardChecklistDeviceTitle => 'Check Hikvision face terminal & visitor badges';

  @override
  String guardChecklistDeviceActiveSub(Object count) {
    return '$count recent scans recorded';
  }

  @override
  String get guardChecklistDeviceIdleSub => 'Tap to confirm gate terminal is working normally';

  @override
  String get guardChecklistDeviceTag => 'Devices';

  @override
  String get guardChecklistHandoverTitle => 'Review shift handover log & keys';

  @override
  String guardChecklistHandoverPendingSub(Object count) {
    return '$count pending shift handovers to accept';
  }

  @override
  String get guardChecklistHandoverClearSub => 'No pending shift handovers';

  @override
  String get guardChecklistHandoverTag => 'Handover';

  @override
  String get guardTileGatePickup => 'Pickup & QR';

  @override
  String get guardTileVisitorsDeliveries => 'Visitors & Goods';

  @override
  String get guardTileSafetyShift => 'Safety & Shift';

  @override
  String get guardTileTimekeeping => 'Timekeeping';

  @override
  String get guardTileSchedule => 'Schedule';

  @override
  String get guardBoardTasksSecuritySub => 'View daily tasks assigned to the security team';

  @override
  String get guardNoVisitorsInside => 'No external visitors are currently on campus.';

  @override
  String guardVisitorDetailViewSemantic(Object name) {
    return 'View details for visitor $name';
  }

  @override
  String guardBadgePrefix(Object badge) {
    return 'Badge: $badge';
  }

  @override
  String get guardCheckoutVisitorBtn => 'Check out visitor';

  @override
  String get guardNoLiveScans => 'No recent face scans recorded from the gate terminal.';

  @override
  String get guardRolePrincipal => 'Board of Directors';

  @override
  String get guardRoleVicePrincipal => 'Vice Principal';

  @override
  String get guardRoleAdmin => 'School Admin';

  @override
  String get guardRoleGuard => 'Security Guard';

  @override
  String get guardRoleTeacher => 'Teacher';

  @override
  String get guardRoleHr => 'HR';

  @override
  String get guardRoleChef => 'Kitchen / Nutrition';

  @override
  String get guardRoleAccountant => 'Accountant';

  @override
  String get guardRoleNurse => 'School Nurse';

  @override
  String get guardRoleSystem => 'System';

  @override
  String guardRelatedStudentChip(Object name) {
    return 'Related: $name';
  }

  @override
  String get guardIncidentDescLabel => 'Incident description';

  @override
  String get guardIncidentActionTakenLabel => 'Initial action taken';

  @override
  String get guardIncidentResolutionLabel => 'Update note';

  @override
  String get guardIncidentTimelineSection => 'Handling timeline';

  @override
  String get guardIncidentTimelineReported => 'Incident reported';

  @override
  String get guardSecurityTeamFallback => 'Security team';

  @override
  String get guardIncidentTimelineAck => 'Acknowledged by Board';

  @override
  String get guardSchoolMgmtFallback => 'School management';

  @override
  String get guardIncidentTimelineDirective => 'Management directive';

  @override
  String get guardIncidentActionHandOver => 'Hand over to management';

  @override
  String get guardIncidentLockedHandedOver =>
      'Incident has been handed over to the Board of Directors — editing is disabled.';

  @override
  String get guardIncidentLockedClosed => 'Incident has been closed by the Board of Directors.';

  @override
  String get guardIncidentReadOnlyHint => 'Read-only detail view.';

  @override
  String guardIncidentUpdateTitle(Object status) {
    return 'Update: $status';
  }

  @override
  String get guardIncidentResolutionNoteLabel => 'Handling note (optional)';

  @override
  String get guardReportIncidentSheetTitle => 'Report security incident';

  @override
  String get guardOnSiteEmergencyAlertTitle => 'On-site emergency protocol notice';

  @override
  String get guardIncidentCategoryField => 'Incident type *';

  @override
  String get guardIncidentSeverityField => 'Severity *';

  @override
  String get guardIncidentSeverityNormalOpt => 'Normal';

  @override
  String get guardIncidentSeveritySeriousOpt => 'Serious (alert Board)';

  @override
  String get guardIncidentSeverityEmergencyOpt => 'Emergency (priority alert)';

  @override
  String get guardIncidentLocationField => 'Location *';

  @override
  String get guardIncidentDescField => 'Incident description *';

  @override
  String get guardIncidentSubmitBtn => 'Submit incident report';

  @override
  String get guardIncidentStatTotal => 'Total incidents';

  @override
  String get guardIncidentCreateNewBtn => 'Report new incident';

  @override
  String get guardIncidentEmpty => 'No security incidents recorded.';

  @override
  String get guardIncidentFilterEmptyTitle => 'No matching incidents';

  @override
  String get guardIncidentFilterEmptyMsg => 'No incidents match the selected severity or status.';

  @override
  String guardIncidentDetailSemantic(Object category, Object location) {
    return 'Details for $category at $location';
  }

  @override
  String guardIncidentActionTakenPrefix(Object action) {
    return 'Initial action: $action';
  }

  @override
  String guardResolutionNotePrefix(Object note) {
    return 'Update note: $note';
  }

  @override
  String get guardBoardDirectivesHeading => 'Directives from the Board:';

  @override
  String get guardOtpStep1Title => 'Step 1: Send OTP to parent';

  @override
  String get guardOtpNoStudentsHint => 'Search for a student under \"Gate arrival\" before sending an OTP.';

  @override
  String get guardSelectStudentField => 'Select student *';

  @override
  String get guardOtpProxyNameField => 'Proxy picker full name *';

  @override
  String get guardOtpProxyPhoneField => 'Picker phone number *';

  @override
  String get guardOtpIdLast4Field => 'Last 4 digits of National ID (optional)';

  @override
  String get guardOtpPlateField => 'License plate (optional)';

  @override
  String get guardOtpSendBtn => 'Send OTP to parent';

  @override
  String get guardOtpStep2Title => 'Step 2: Enter OTP from parent';

  @override
  String get guardOtpWaitingChip => 'Awaiting OTP';

  @override
  String guardOtpPickerPhoneLine(Object last4) {
    return 'Picker phone: ***$last4';
  }

  @override
  String guardOtpExpiresAtSuffix(Object time) {
    return ' · Expires at $time';
  }

  @override
  String get guardOtpSixDigitsField => '6-digit OTP code *';

  @override
  String get guardOtpVerifyBtn => 'Verify OTP';

  @override
  String get guardOtpNewRequestBtn => 'Create new OTP request';

  @override
  String guardOtpValidCardTitle(Object studentName) {
    return 'Valid OTP · $studentName';
  }

  @override
  String guardOtpProxyPickerLine(Object name) {
    return 'Proxy picker: $name';
  }

  @override
  String get guardOtpVerifiedChip => 'OTP verified';

  @override
  String get guardOtpConfirmNowBtn => 'Verify & confirm handover now';

  @override
  String get guardOtpResetBtn => 'Done / Start another OTP session';

  @override
  String get guardPickerPhotoDefaultLabel => 'Registered picker portrait photo';

  @override
  String guardPickerPhotoNamedLabel(Object name) {
    return 'Picker portrait · $name';
  }

  @override
  String get guardPickerPhotoErrorMsg =>
      'Unable to load picker photo — please inspect ID documents in person before confirming.';

  @override
  String get guardPickupSafetyAlertTitle => 'Student handover safety notice';

  @override
  String get guardPickupSafetyAlertMsg =>
      'Pre-registration does not equal verification — always verify ID, photo, and license plate at the gate before handover.';

  @override
  String get guardScheduledPickupSection => 'Scheduled pickup details';

  @override
  String guardRegisteredPickersSection(Object count) {
    return 'Authorized pickers ($count)';
  }

  @override
  String get guardNoRegisteredPickersMsg =>
      'No pre-registered pickers on file — parent OTP or Board verification is required.';

  @override
  String guardHandedOverToLine(Object picker, Object timeSuffix, Object confirmedSuffix) {
    return 'Handed over to $picker$timeSuffix$confirmedSuffix';
  }

  @override
  String guardConfirmedBySuffix(Object name) {
    return ' · Confirmed by: $name';
  }

  @override
  String get guardProceedVerifyHandoverBtn => 'Proceed to verify & hand over';

  @override
  String get guardDirectHandoverOtherPickerBtn => 'Direct handover (other picker)';

  @override
  String get guardProceedDirectHandoverBtn => 'Proceed to verify & direct handover';

  @override
  String get guardAuthorizedRegisteredChip => 'Pre-authorized';

  @override
  String guardExpectedPickupTimeLine(Object time) {
    return 'Expected pickup time: $time';
  }

  @override
  String guardParentNotePrefix(Object note) {
    return 'Parent note: $note';
  }

  @override
  String guardScheduledPickupSemantic(Object studentName) {
    return 'Pickup schedule details for $studentName';
  }

  @override
  String get guardAwaitingHandoverChip => 'Pending';

  @override
  String get guardViewDetailVerifyBtn => 'View details & verify';

  @override
  String guardRosterStudentSemantic(Object studentName) {
    return 'Pickup details for $studentName';
  }

  @override
  String guardDepartedShortLine(Object picker, Object timeSuffix) {
    return 'Handed to $picker$timeSuffix';
  }

  @override
  String get guardUndoHandoverBtn => 'Undo handover';

  @override
  String get guardUndoHandoverDialogTitle => 'Undo student handover';

  @override
  String get guardUndoHandoverReasonLabel => 'Reason to undo *';

  @override
  String guardUndoHandoverDialogMsg(Object studentName) {
    return 'A correction notice will be sent to $studentName\'s parent.';
  }

  @override
  String get guardViewDetailConfirmBtn => 'View details & confirm handover';

  @override
  String get guardViewDetailHandoverBtn => 'View details & hand over';

  @override
  String get guardNoActiveClassrooms => 'No active classrooms available for pickup tracking.';

  @override
  String get guardRosterSearchHint => 'Search student name, code, or picker...';

  @override
  String get guardScheduledPickupsHeader => 'Pre-scheduled pickups';

  @override
  String guardStudentListHeader(Object count) {
    return 'Student roster ($count)';
  }

  @override
  String get guardClassroomNoStudents => 'No enrolled students in this classroom.';

  @override
  String get guardRosterFilterEmptyMsg => 'Try another keyword or clear filters to view the full classroom roster.';

  @override
  String get guardSelectClassroomPrompt => 'Select a classroom to view today\'s pickup roster.';

  @override
  String get guardQrCardTitle => 'Verify gate QR code';

  @override
  String get guardQrCardSubtitle => 'Enter or paste a pickup QR code (PICKUP:...) or student card code (STUDENT:...).';

  @override
  String get guardQrInputLabel => 'QR code / Card ID';

  @override
  String get guardQrInputHint => 'e.g. PICKUP:A1B2C3D4 or HS001';

  @override
  String get guardQrCheckBtn => 'Verify QR code';

  @override
  String get guardOtpSectionTitle => 'Proxy pickup OTP for unregistered pickers';

  @override
  String guardQrPickupResultTitle(Object studentName) {
    return 'Pickup: $studentName';
  }

  @override
  String get guardQrValidChip => 'Valid';

  @override
  String get guardVerifyConfirmHandoverBtn => 'Verify & confirm handover';

  @override
  String get guardGateStatusArrived => 'On campus';

  @override
  String get guardGateStatusNotRecorded => 'Not at gate';

  @override
  String get guardQuickSearchTitle => 'Quick student & picker lookup';

  @override
  String get guardQuickSearchSubtitle =>
      'Search across all classrooms — only last 4 digits of phone/ID are shown to protect student privacy.';

  @override
  String get guardQuickSearchHint => 'Enter student name, code, or card ID...';

  @override
  String get guardQuickSearchFilterEmptyMsg => 'Try another student name or code, or clear the filter.';

  @override
  String get guardQuickSearchEmptyTitle => 'No student list yet';

  @override
  String get guardQuickSearchEmptyMsg => 'Enter a student name or code for quick lookup.';

  @override
  String get guardRecordArrivalShortBtn => 'Log arrival';

  @override
  String get guardOpenGatePickupBtn => 'Open gate pickup';

  @override
  String get guardSecurityOnlyBannerTitle => 'Gate security personnel only';

  @override
  String guardSecurityOnlyBannerMsg(Object feature) {
    return 'Support staff accounts do not have access to $feature. Please return to your workspace for timekeeping, schedules, and notices.';
  }

  @override
  String get guardBackToSupportWorkspaceBtn => 'Back to support workspace';

  @override
  String get guardSupportEyebrow => 'SUPPORT STAFF';

  @override
  String get guardSupportHomeTitle => 'Support staff workspace';

  @override
  String get guardSupportHeroEyebrow => 'STAFF PROFILE';

  @override
  String guardSupportHelloHeadline(Object name) {
    return '$name';
  }

  @override
  String guardSupportCodePrefix(Object code) {
    return 'ID: $code';
  }

  @override
  String get guardSupportDailyToolsSection => 'Daily work tools';

  @override
  String get guardSupportDailyChecklistSection => 'Daily reminders';

  @override
  String get guardSupportChecklistSubtitle => 'Tap each item to mark today\'s checks complete';

  @override
  String get guardSupportChecklistAllDone => 'All daily reminders completed';

  @override
  String get guardVerifyReasonOtp => 'Proxy pickup via OTP';

  @override
  String get guardVerifyReasonPhoto => 'Portrait photo check required';

  @override
  String guardVerifyReasonVehicle(Object plate) {
    return 'Verify license plate $plate';
  }

  @override
  String get guardVerifyReasonAbsent => 'Student marked absent today';

  @override
  String get guardVerificationQueueTitle => 'Cases requiring verification';

  @override
  String guardVerificationQueueCountChip(Object count) {
    return '$count cases';
  }

  @override
  String get guardVerificationNoBypassTitle => 'Never skip verification';

  @override
  String get guardVerificationNoBypassMsg =>
      'All cases below require careful verification at the Pickup Gate or immediate contact with the Board if anything does not match.';

  @override
  String get guardVerificationEmptyTitle => 'No special verification cases';

  @override
  String get guardVerificationEmptyMsg => 'Pickups and gate security are currently all clear.';

  @override
  String guardVerificationIncidentsHeader(Object count) {
    return 'Gate security alerts ($count)';
  }

  @override
  String guardVerificationPickupsHeader(Object count) {
    return 'Pickups needing close verification ($count)';
  }

  @override
  String get guardOtpChip => 'OTP';

  @override
  String get guardVerifyChip => 'Verify';

  @override
  String get guardOpenGateToVerifyBtn => 'Open pickup gate to verify';

  @override
  String get guardAlertChip => 'Alert';

  @override
  String get guardHoldChildSafeWarning =>
      'Keep the child safe at the gate area and contact the Board of Directors immediately to verify.';

  @override
  String get guardViewIncidentDetailBtn => 'View incident details';

  @override
  String guardVisitorDetailSubtitle(Object date) {
    return 'Visitor · $date';
  }

  @override
  String get guardVisitorStatusInside => 'On campus';

  @override
  String get guardVisitorStatusCheckedOut => 'Checked out';

  @override
  String get guardPurposeField => 'Purpose';

  @override
  String get guardVisitorHostDetailField => 'Host / Department';

  @override
  String get guardVisitorAllowedAreaDetailField => 'Authorized area';

  @override
  String get guardIdLast4DetailField => 'National ID (last 4)';

  @override
  String get guardVisitorCheckInTimeField => 'Check-in time';

  @override
  String get guardVisitorCheckOutTimeField => 'Check-out time';

  @override
  String guardDeliveryDetailSubtitle(Object date) {
    return 'Supplier delivery · $date';
  }

  @override
  String get guardDeliveryPoCodeField => 'Purchase order code';

  @override
  String get guardDeliveryDriverDetailField => 'Delivery driver';

  @override
  String get guardDeliveryItemsDetailField => 'Delivered items';

  @override
  String get guardDeliveryRecipientDetailField => 'School recipient';

  @override
  String get guardDeliveryAreaDetailField => 'Delivery zone';

  @override
  String get guardDeliveryCheckInTimeField => 'Vehicle arrival time';

  @override
  String get guardDeliveryCheckOutTimeField => 'Vehicle departure time';

  @override
  String get guardDeliveryCheckoutConfirmBtn => 'Confirm vehicle departure';

  @override
  String get guardVisitorValidationRequired => 'Please enter visitor name, purpose, and host.';

  @override
  String get guardVisitorValidationId4 => 'Enter only the last 4 digits of the National ID.';

  @override
  String get guardCreateVisitorTitle => 'Log visitor check-in';

  @override
  String get guardVisitorNameField => 'Visitor full name *';

  @override
  String get guardVisitorPurposeField => 'Purpose of visit *';

  @override
  String get guardVisitorHostField => 'Host / Department *';

  @override
  String get guardIdLast4ShortField => 'Last 4 digits of National ID';

  @override
  String get guardSaveVisitorBtn => 'Check in visitor';

  @override
  String guardVisitorCheckoutCampusConfirmMsg(Object name) {
    return 'Check out visitor $name from campus?';
  }

  @override
  String get guardVisitorCheckoutBtn => 'Check out visitor';

  @override
  String get guardVisitorStatTotal => 'Total visitors';

  @override
  String get guardVisitorStatInside => 'On campus';

  @override
  String get guardVisitorStatOut => 'Checked out';

  @override
  String get guardVisitorLogInBtn => 'Log visitor arrival';

  @override
  String get guardVisitorSearchHint => 'Search visitor, company, badge, phone, host, plate...';

  @override
  String get guardVisitorFilterEmptyTitle => 'No matching visitors';

  @override
  String get guardVisitorFilterEmptyMsg => 'Try another keyword or clear filters to view all visitors.';

  @override
  String get guardVisitorEmptyDay => 'No visitors logged today.';

  @override
  String guardVisitorDetailSemantic(Object name) {
    return 'Visitor details for $name';
  }

  @override
  String guardBadgeShortPrefix(Object badge) {
    return 'Badge $badge';
  }

  @override
  String get guardResolveEmergencyBtn => 'Resolve emergency mode';

  @override
  String get guardResolveEmergencyTitle => 'Resolve emergency mode';

  @override
  String get guardResolveEmergencyNoteLabel => 'Resolution & safety confirmation note *';

  @override
  String get guardResolveEmergencyNoteHint => 'Enter safety verification summary (at least 5 characters)';

  @override
  String get guardResolveEmergencyNoteMinError => 'Please enter at least 5 characters for the resolution note.';

  @override
  String get guardOtpFirstGuideNote => 'Prioritize 6-digit parent OTP verification and authorized picker ID check.';

  @override
  String get healthTitle => 'Child Health';

  @override
  String get healthProfileTitle => 'Child profile';

  @override
  String get healthHeightLabel => 'Height';

  @override
  String get healthWeightLabel => 'Weight';

  @override
  String healthCmValue(String value) {
    return '$value cm';
  }

  @override
  String healthKgValue(String value) {
    return '$value kg';
  }

  @override
  String get healthGrowthSection => 'Growth chart';

  @override
  String get healthGrowthEmpty => 'No height or weight measurements yet.';

  @override
  String get healthGrowthSeriesHeight => 'Height (cm)';

  @override
  String get healthGrowthSeriesWeight => 'Weight (kg)';

  @override
  String healthGrowthChartSemantics(String metric, int count, String summary) {
    return 'Growth chart for $metric with $count records. $summary';
  }

  @override
  String get healthGrowthSinglePointNote => 'At least 2 measurements are needed to draw a trend line.';

  @override
  String get healthAllergiesSection => 'Allergies';

  @override
  String get healthAllergiesEmpty => 'No allergies recorded.';

  @override
  String get healthConditionsSection => 'Medical conditions & notes';

  @override
  String get healthConditionsEmpty => 'No medical conditions recorded.';

  @override
  String get healthBloodTypeLabel => 'Blood type';

  @override
  String get healthBloodTypeUnknown => 'Not updated';

  @override
  String get healthVaccinationsSection => 'Vaccination history';

  @override
  String get healthVaccinationsEmpty => 'No vaccination records yet.';

  @override
  String get healthEmergencySection => 'Emergency contact';

  @override
  String get healthEmergencyName => 'Contact name';

  @override
  String get healthEmergencyPhone => 'Phone number';

  @override
  String get healthEmergencyEmpty => 'No emergency contact on file.';

  @override
  String get healthRequestUpdateButton => 'Request an update';

  @override
  String get healthProfileRequestUpdateButton => 'Request profile update';

  @override
  String get healthInfoSection => 'Basic information';

  @override
  String get healthStudentCode => 'Student code';

  @override
  String get healthFullName => 'Full name';

  @override
  String get healthBirthDate => 'Date of birth';

  @override
  String get healthGender => 'Gender';

  @override
  String get healthGenderMale => 'Male';

  @override
  String get healthGenderFemale => 'Female';

  @override
  String get healthClassName => 'Class';

  @override
  String get healthAddress => 'Address';

  @override
  String get healthPickersSection => 'Authorized pickers';

  @override
  String get healthPickersEmpty => 'No authorized pickers listed.';

  @override
  String get healthNoChildSelected => 'No child selected.';

  @override
  String get healthRecordDisclaimer =>
      'Measurements are shown as recorded by the school and do not constitute medical advice.';

  @override
  String healthVaccinationDose(int dose) {
    return 'Dose $dose';
  }

  @override
  String get healthGenderOther => 'Other';

  @override
  String healthLatestMeasuredDate(String date) {
    return 'Last measured: $date';
  }

  @override
  String get rdHealthParentContactSection => 'Linked parent';

  @override
  String get rdHealthEmergencyContactSection => 'Emergency contact';

  @override
  String get rdHealthSchoolVerifiedSection => 'School-verified enrollment';

  @override
  String get rdHealthAdmissionDateLabel => 'Admission date';

  @override
  String get rdHealthSchoolYearLabel => 'School year';

  @override
  String get rdHealthSummarySection => 'Health & care notes';

  @override
  String get rdHealthOpenFullBtn => 'View full health & growth chart';

  @override
  String get rdHealthViewProfileRequestsBtn => 'View submitted profile requests';

  @override
  String get rdHealthTransferHistorySection => 'Class transfer history';

  @override
  String get rdHealthTransferHistoryEmpty => 'No class transfer history yet.';

  @override
  String rdHealthTransferArrow(String fromClass, String toClass) {
    return '$fromClass → $toClass';
  }

  @override
  String get rdHealthVaxStatusCompleted => 'Completed';

  @override
  String get rdHealthVaxStatusScheduled => 'Scheduled';

  @override
  String get rdHealthVaxStatusMissed => 'Missed / Postponed';

  @override
  String rdHealthVaxFacility(String facility) {
    return 'Facility: $facility';
  }

  @override
  String get healthGrowthSequenceAxisNote =>
      'Horizontal axis is ordered by measurement sequence because some records lack exact dates.';

  @override
  String get healthGrowthDataTableHeader => 'Measurements';

  @override
  String get hrOpsPrevMonth => 'Previous month';

  @override
  String get hrOpsNextMonth => 'Next month';

  @override
  String get hrOpsNotifications => 'Notifications';

  @override
  String get hrOpsNotificationsSemantic => 'HR notifications';

  @override
  String get hrOpsPersonalAttendance => 'Personal attendance';

  @override
  String get hrOpsBoardTasks => 'Board tasks';

  @override
  String get hrOpsAll => 'All';

  @override
  String hrOpsReasonPrefix(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String get hrOpsReasonLabel => 'Reason';

  @override
  String get hrOpsNoReason => 'No reason provided';

  @override
  String get hrOpsNoValue => 'None';

  @override
  String get hrOpsPhone => 'Phone number';

  @override
  String get hrOpsPhoneShort => 'Phone';

  @override
  String get hrOpsEmail => 'Email';

  @override
  String get hrOpsSaveChanges => 'Save changes';

  @override
  String get hrOpsUpdate => 'Update';

  @override
  String get hrOpsDepartmentLabel => 'Department';

  @override
  String get hrOpsContractLabel => 'Contract';

  @override
  String hrOpsByActorAt(Object username, Object time) {
    return 'By @$username · $time';
  }

  @override
  String get hrOpsAssignReplacement => 'Assign replacement';

  @override
  String get hrOpsUncovered => 'Uncovered';

  @override
  String get hrOpsOnDuty => 'On duty';

  @override
  String hrOpsMissingTeachersChip(Object count) {
    return '$count teacher(s) short';
  }

  @override
  String hrOpsPresentTeachersRatio(Object present, Object required) {
    return '$present/$required teachers present';
  }

  @override
  String get hrOpsTeacherShortageLabel => 'Teacher shortage';

  @override
  String get hrOpsUncoveredShiftsLabel => 'Uncovered shifts';

  @override
  String get hrOpsUnassigned => 'Unassigned';

  @override
  String hrOpsAbsentSuffix(Object name) {
    return '$name (absent)';
  }

  @override
  String hrOpsReplacedByShort(Object name) {
    return 'Sub: $name';
  }

  @override
  String get hrOpsActiveShort => 'Active';

  @override
  String get hrOpsOnLeave => 'On leave';

  @override
  String get hrOpsResignedShort => 'Resigned';

  @override
  String get hrOpsFullNameRequired => 'Full name *';

  @override
  String get hrOpsPositionRequired => 'Position *';

  @override
  String get hrOpsPendingPrincipalShort => 'Pending Principal';

  @override
  String get hrOpsPendingPrincipalFull => 'Pending Principal approval';

  @override
  String hrOpsCheckInOutLine(Object checkIn, Object checkOut) {
    return 'In: $checkIn · Out: $checkOut';
  }

  @override
  String get hrOpsNoPunch => 'No punch';

  @override
  String get hrOpsMissingPunch => 'Missing punch';

  @override
  String get hrOpsLateLabel => 'Late';

  @override
  String get hrOpsEarlyLeaveLabel => 'Early leave';

  @override
  String get hrOpsCompletePunch => 'Complete';

  @override
  String get hrOpsFinalizedShort => 'Finalized';

  @override
  String get hrOpsLeaveTab => 'Leave';

  @override
  String get hrOpsAttendanceTab => 'Attendance';

  @override
  String get hrOpsApprovalsFilter => 'Leave & Attendance approvals';

  @override
  String get hrOpsDeactivate => 'Deactivate';

  @override
  String get hrOpsCreateAccount => 'Create account';

  @override
  String get hrOpsChangeRole => 'Change role';

  @override
  String get hrOpsStudentShort => 'STU';

  @override
  String get hrOpsStaffShort => 'STF';

  @override
  String get hrOpsStudentLabel => 'Student';

  @override
  String get hrOpsStaffLabel => 'Staff';

  @override
  String get hrOpsPayrollTab => 'Payroll';

  @override
  String get hrOpsNoHistoryTitle => 'No change history yet';

  @override
  String hrOpsMinutesValue(Object minutes) {
    return '$minutes min';
  }

  @override
  String get hrOpsLunchAllowance => 'Lunch allowance';

  @override
  String get hrOpsHomeEyebrow => 'HR & PAYROLL';

  @override
  String get hrOpsHomeTitle => 'HR & Account Management';

  @override
  String get hrOpsHomeSubtitle => 'Staff contracts, department assignments, internal accounts, and change history.';

  @override
  String get hrOpsSegEmployees => 'Staff Directory';

  @override
  String get hrOpsSegAccounts => 'Internal Accounts';

  @override
  String get hrOpsStaffingTopTitle => 'Staffing & Transfers';

  @override
  String get hrOpsStaffingEyebrow => 'HR · STAFFING';

  @override
  String get hrOpsStaffingTitle => 'Staffing & Classroom Coordination';

  @override
  String get hrOpsStaffingSubtitle =>
      'Assign homeroom teachers, schedule kitchen/security shifts, cover absences, and transfer students safely.';

  @override
  String get hrOpsSegClassrooms => 'Classes';

  @override
  String get hrOpsSegShifts => 'Shifts & Subs';

  @override
  String get hrOpsSegTransfers => 'Transfers';

  @override
  String get hrOpsAttendanceTopTitle => 'Attendance & Biometrics';

  @override
  String get hrOpsAttendanceEyebrow => 'HR · ATTENDANCE';

  @override
  String get hrOpsAttendanceTitle => 'Attendance, Leave & Biometrics';

  @override
  String get hrOpsAttendanceSubtitle =>
      'Monitor school-wide attendance, staffing alerts, and biometric device mappings.';

  @override
  String get hrOpsSegBiometrics => 'Biometrics';

  @override
  String get hrOpsPayrollTopTitle => 'Payroll & Internal';

  @override
  String get hrOpsPayrollTitle => 'Payroll, Internal & Audit';

  @override
  String get hrOpsPayrollSubtitle =>
      'Generate draft payroll, publish timesheets, send notices, and inspect HR audit logs.';

  @override
  String get hrOpsSegInternal => 'Timesheets & Notices';

  @override
  String get hrOpsSegAudit => 'Audit';

  @override
  String get hrOpsHeroEyebrow => 'WORKFORCE OVERVIEW';

  @override
  String hrOpsHeroActiveHeadline(Object active, Object total) {
    return '$active/$total active';
  }

  @override
  String hrOpsHeroSubtitle(Object departments, Object accounts) {
    return '$departments departments · $accounts internal accounts';
  }

  @override
  String get hrOpsMeterTitle => 'Staff status breakdown';

  @override
  String hrOpsMeterSummary(Object active, Object total) {
    return '$active/$total active';
  }

  @override
  String get hrOpsRoleChartTitle => 'Staff by group';

  @override
  String hrOpsRoleChartTotal(Object total) {
    return '$total staff';
  }

  @override
  String hrOpsRoleChartActive(Object active) {
    return '$active active';
  }

  @override
  String get hrOpsPrivacyGuardTitle => 'Data privacy & HR hierarchy';

  @override
  String get hrOpsPrivacyGuardMsg =>
      'Phone and email are masked by default; National ID, bank account, and salary are only shown inside the profile form. Principal and Admin profiles are locked from HR edits.';

  @override
  String get hrOpsQuickActionsHeader => 'Quick HR actions';

  @override
  String get hrOpsTileStaffing => 'Staffing';

  @override
  String get hrOpsTileSchoolAttendance => 'School attendance';

  @override
  String get hrOpsTilePayrollComms => 'Payroll & Notices';

  @override
  String get hrOpsTileMyAttendance => 'My attendance';

  @override
  String get hrOpsTileWorkSchedule => 'Work schedule';

  @override
  String get hrOpsShortcutsHeader => 'Quick shortcuts';

  @override
  String get hrOpsBoardTasksSubtitle => 'Track and update progress on tasks assigned to HR';

  @override
  String get hrOpsSystemNotifsTitle => 'HR & system notifications';

  @override
  String get hrOpsSystemNotifsSubtitle => 'View attendance, profile, and internal reminder notifications';

  @override
  String get hrOpsBarTeachersShort => 'Tch';

  @override
  String get hrOpsBarTeachersFull => 'Teaching staff';

  @override
  String get hrOpsBarKitchenShort => 'Ktch';

  @override
  String get hrOpsBarKitchenFull => 'Kitchen & Nutrition';

  @override
  String get hrOpsBarSupportShort => 'Supp';

  @override
  String get hrOpsBarSupportFull => 'Security & Support';

  @override
  String get hrOpsBarOfficeShort => 'Off/Adm';

  @override
  String get hrOpsBarOfficeFull => 'Office & Management';

  @override
  String hrOpsPeopleCount(Object count) {
    return '$count staff';
  }

  @override
  String get hrOpsTriageTitle => 'Today\'s action center';

  @override
  String get hrOpsTriagePartialTitle => 'Some of today\'s data failed to load';

  @override
  String hrOpsTriagePartialMsg(Object labels) {
    return 'Could not load: $labels. Staff without a punch record are not counted as absent.';
  }

  @override
  String get hrOpsTriageClassStaffing => 'Class staffing';

  @override
  String hrOpsTriageShortageChip(Object count) {
    return '$count short';
  }

  @override
  String get hrOpsTriageSufficientChip => 'Fully staffed';

  @override
  String get hrOpsTriageAttendanceLeave => 'Attendance & leave';

  @override
  String hrOpsTriagePendingPrincipalCount(Object count) {
    return '$count pending';
  }

  @override
  String hrOpsTriagePayrollExceptionsTitle(Object month) {
    return 'Payroll exceptions — $month';
  }

  @override
  String hrOpsTriageExceptionCount(Object count) {
    return '$count flagged';
  }

  @override
  String get hrOpsTriageStable => 'All clear';

  @override
  String get hrOpsTriageSchedule7Days => '7-day work schedule';

  @override
  String hrOpsTriageHeaderShortages(Object count) {
    return '$count staffing gaps';
  }

  @override
  String hrOpsTriageHeaderOnLeave(Object count) {
    return '$count on leave';
  }

  @override
  String get hrOpsTriageHeaderQuick => 'Quick actions';

  @override
  String get hrOpsTriageShortageSubDefault => 'Review classroom teacher shortages and coordinate weekly shifts';

  @override
  String hrOpsTriageShortageSubAlert(Object teachers, Object shifts) {
    return '$teachers classroom teacher(s) short · $shifts uncovered shift(s) · Tap to assign cover';
  }

  @override
  String hrOpsTriageShortageSubOk(Object count) {
    return 'All $count classes and duty shifts are covered today';
  }

  @override
  String get hrOpsTriagePendingSubDefault => 'Track daily attendance, punch corrections, and leave summary';

  @override
  String hrOpsTriagePendingSubCounts(Object leaves, Object corrections) {
    return 'Pending Principal approval: $leaves leave · $corrections corrections (read-only)';
  }

  @override
  String get hrOpsTriagePayrollSubNotLoaded => 'This month\'s payroll data could not be loaded';

  @override
  String hrOpsTriagePayrollSubExceptions(Object count) {
    return '$count payslip(s) to review (low base salary / deductions / social insurance)';
  }

  @override
  String hrOpsTriagePayrollSubOk(Object count) {
    return '$count payslips compiled · No exceptions';
  }

  @override
  String get hrOpsTriagePayrollSubEmpty => 'Draft payroll has not been generated for this period';

  @override
  String get hrOpsTriageScheduleSubDefault => 'View teacher assignments and duty shifts for the next 7 days';

  @override
  String hrOpsTriageScheduleSubLoaded(Object classrooms, Object duties) {
    return 'Today: $classrooms classes · $duties support shifts · Tap for 7-day view';
  }

  @override
  String get hrOpsPresenceCheckedIn => 'Checked in';

  @override
  String get hrOpsPresenceNoData => 'No attendance data';

  @override
  String get hrOpsNotLoadedShort => 'Not loaded';

  @override
  String get hrOpsEmpSearchHint => 'Search by name, staff ID, phone, department...';

  @override
  String get hrOpsEmpAllDepts => 'All departments';

  @override
  String get hrOpsEmpAddBtn => 'Add staff profile';

  @override
  String get hrOpsEmpFilterEmptyTitle => 'No matching staff profiles';

  @override
  String get hrOpsEmpFilterEmptyMsg => 'Try adjusting your search keywords, status, or department filter.';

  @override
  String get hrOpsEmpEmptyTitle => 'No staff profiles yet';

  @override
  String get hrOpsEmpEmptyMsg => 'Tap Add staff profile to create the first record.';

  @override
  String get hrOpsEmpResignTitle => 'Confirm resignation';

  @override
  String hrOpsEmpResignMsg(Object fullName, Object employeeCode) {
    return 'Mark \"$fullName\" ($employeeCode) as Resigned? Any linked account will be automatically deactivated.';
  }

  @override
  String get hrOpsEmpResignBtn => 'Mark resigned';

  @override
  String get hrOpsEmpRestrictedMsg => 'This profile is outside HR edit permissions.';

  @override
  String get hrOpsEmpEditBtn => 'Edit profile';

  @override
  String get hrOpsEmpHistoryBtn => 'History';

  @override
  String get hrOpsEmpFormNameError => 'Please enter the staff member\'s full name.';

  @override
  String get hrOpsEmpFormEditTitle => 'Update profile & contract';

  @override
  String get hrOpsEmpFormAddTitle => 'Add new staff profile';

  @override
  String get hrOpsEmpFormCodeLabel => 'Staff ID (leave blank to auto-generate)';

  @override
  String get hrOpsEmpFormPositionLabel => 'Job position *';

  @override
  String get hrOpsEmpFormAutoDept => 'Auto-assign by position';

  @override
  String get hrOpsEmpFormContractTypeLabel => 'Contract type';

  @override
  String get hrOpsEmpFormNotUpdated => 'Not set';

  @override
  String get hrOpsEmpFormWorkStatusLabel => 'Employment status';

  @override
  String get hrOpsEmpStatusActive => 'Active';

  @override
  String get hrOpsEmpStatusResigned => 'Resigned';

  @override
  String get hrOpsEmpFormIdCardLabel => 'National ID number';

  @override
  String get hrOpsEmpFormBaseSalaryLabel => 'Monthly base salary (VND)';

  @override
  String get hrOpsEmpFormPosAllowLabel => 'Position allowance';

  @override
  String get hrOpsEmpFormBankLabel => 'Payroll bank';

  @override
  String get hrOpsEmpFormBankAccLabel => 'Bank account number';

  @override
  String get hrOpsEmpFormCreateBtn => 'Create profile';

  @override
  String get hrOpsProfileWorkInfo => 'Employment details';

  @override
  String get hrOpsProfileRoleGroup => 'Role group';

  @override
  String get hrOpsProfileNoDept => 'No department assigned';

  @override
  String get hrOpsProfileCampus => 'Campus';

  @override
  String get hrOpsProfileWorkPhone => 'Work phone';

  @override
  String get hrOpsProfileWorkEmail => 'Work email';

  @override
  String get hrOpsProfileClasses => 'Assigned classes';

  @override
  String get hrOpsProfileShifts => 'Duty shifts';

  @override
  String get hrOpsProfilePrivacyTitle => 'Privacy protection active';

  @override
  String get hrOpsProfilePrivacyMsg => 'National ID, bank account, and salary are hidden on this operational profile.';

  @override
  String get hrOpsProfileViewHistoryBtn => 'View profile change history';

  @override
  String hrOpsHistorySheetTitle(Object name) {
    return 'Change history — $name';
  }

  @override
  String get hrOpsHistoryEmptyMsg => 'Contract, position, and salary changes will be recorded here.';

  @override
  String hrOpsHistoryChangedFields(Object fields) {
    return 'Changed fields: $fields';
  }

  @override
  String get hrOpsAccLimitTitle => 'HR permission boundaries';

  @override
  String get hrOpsAccLimitMsg =>
      'HR may manage Teacher, Kitchen, Accountant, HR, Security, and Vice Principal accounts. Admin, Principal, and self-account changes are restricted.';

  @override
  String get hrOpsAccSyncBtn => 'Sync Accounts ↔ Profiles';

  @override
  String get hrOpsAccSearchHint => 'Search accounts by name, username, staff ID...';

  @override
  String get hrOpsAccEmptyTitle => 'No matching internal accounts';

  @override
  String get hrOpsAccEmptyMsg => 'Tap Create account or Sync Accounts ↔ Profiles to link staff records.';

  @override
  String get hrOpsAccDeactivateTitle => 'Deactivate account';

  @override
  String hrOpsAccDeactivateMsg(Object username, Object fullName) {
    return 'Revoke access for \"@$username\" ($fullName)? Active sign-in sessions will be locked.';
  }

  @override
  String hrOpsAccContactLine(Object phone, Object email) {
    return 'Phone: $phone · Email: $email';
  }

  @override
  String get hrOpsAccFormValidation =>
      'Username must be ≥ 3 characters, password ≥ 8 characters, and full name is required.';

  @override
  String get hrOpsAccFormCreateTitle => 'Create internal account';

  @override
  String get hrOpsAccFormUsername => 'Username *';

  @override
  String get hrOpsAccFormPassword => 'Password (min 8 characters) *';

  @override
  String get hrOpsAccFormRoleGroup => 'Role group *';

  @override
  String hrOpsAccFormEditTitle(Object username) {
    return 'Update @$username';
  }

  @override
  String get hrOpsAccFormStatusLabel => 'Account status';

  @override
  String get hrOpsAccStatusActive => 'Active';

  @override
  String get hrOpsAccStatusSuspended => 'Suspended';

  @override
  String get hrOpsAccFormResetPass => 'Reset password (optional, ≥ 8 characters)';

  @override
  String hrOpsAccFormChangeRoleTitle(Object username) {
    return 'Change role — @$username';
  }

  @override
  String get hrOpsAccFormNewRole => 'New role *';

  @override
  String get hrOpsAccFormReleaseClasses => 'Release current classroom assignments if any';

  @override
  String get hrOpsAccFormConfirmRole => 'Confirm role change';

  @override
  String get hrOpsStaffingTotalClasses => 'Total classes';

  @override
  String get hrOpsStaffingShortageBtn => 'Staffing gaps';

  @override
  String get hrOpsStaffingSchedule7dBtn => '7-day schedule';

  @override
  String get hrOpsStaffingSearchHint => 'Search classes, teachers, or support shifts...';

  @override
  String get hrOpsStaffingFilterEmptyTitle => 'No matching classes or staff';

  @override
  String get hrOpsStaffingFilterEmptyMsg => 'Try another class or teacher name, or clear the search query.';

  @override
  String get hrOpsStaffingClassesHeader => 'Classroom teacher assignments';

  @override
  String get hrOpsStaffingClassesEmpty => 'No active classes found';

  @override
  String hrOpsStaffingDutiesHeader(Object count) {
    return 'Today\'s support shifts ($count)';
  }

  @override
  String get hrOpsQuotaOff => 'No class today';

  @override
  String get hrOpsQuotaSurplus => 'Overstaffed';

  @override
  String get hrOpsQuotaSufficient => 'Staffed';

  @override
  String get hrOpsAssignedTeachersLabel => 'Assigned staff';

  @override
  String get hrOpsAssignHomeroomBtn => 'Set homeroom';

  @override
  String get hrOpsAssignClassStaffBtn => 'Assign class staff';

  @override
  String hrOpsDutyReplacedBy(Object name) {
    return ' · Cover: $name';
  }

  @override
  String hrOpsHomeroomSheetTitle(Object className) {
    return 'Homeroom teacher — $className';
  }

  @override
  String get hrOpsHomeroomSelectLabel => 'Select homeroom teacher';

  @override
  String get hrOpsHomeroomUnassignOption => 'Unassign homeroom teacher';

  @override
  String get hrOpsHomeroomSaveBtn => 'Save homeroom teacher';

  @override
  String hrOpsClassStaffSheetTitle(Object className) {
    return 'Class teacher staffing — $className';
  }

  @override
  String get hrOpsHomeroomLabel => 'Homeroom teacher';

  @override
  String get hrOpsNotAssigned => 'Not assigned';

  @override
  String get hrOpsQuotaPerClassLabel => 'Required teachers per class';

  @override
  String hrOpsTeachersCountOption(Object count) {
    return '$count teacher(s)';
  }

  @override
  String get hrOpsSupportTeachersLabel => 'Assistant / co-teachers';

  @override
  String get hrOpsSaveClassStaffBtn => 'Save class assignment';

  @override
  String get hrOpsStatShifts => 'Shifts';

  @override
  String get hrOpsStatReplacements => 'Replacements';

  @override
  String get hrOpsCreateShiftBtn => 'Create shift';

  @override
  String get hrOpsAssignSubBtn => 'Assign cover';

  @override
  String get hrOpsActiveShiftsHeader => 'Active duty shifts (Kitchen / Security)';

  @override
  String get hrOpsShiftsEmptyTitle => 'No duty shifts for this day';

  @override
  String get hrOpsShiftsEmptyMsg => 'Tap Create shift to assign shifts for kitchen or security staff.';

  @override
  String get hrOpsEffectivePeriodLabel => 'Effective';

  @override
  String get hrOpsEndShiftBtn => 'End duty shift';

  @override
  String get hrOpsReplacementsHeader => 'Substitute & shift cover assignments';

  @override
  String get hrOpsReplacementsEmptyTitle => 'No replacement assignments for this day';

  @override
  String hrOpsClassTitlePrefix(Object name) {
    return 'Class $name';
  }

  @override
  String hrOpsShiftTitlePrefix(Object name) {
    return 'Shift $name';
  }

  @override
  String hrOpsSubCoversAbsent(Object replacement, Object absent) {
    return '$replacement covering $absent';
  }

  @override
  String get hrOpsSubKindClassroom => 'Substitute';

  @override
  String get hrOpsSubKindShift => 'Shift cover';

  @override
  String get hrOpsDateLabel => 'Date';

  @override
  String get hrOpsAbsentStaffLabel => 'Absent staff';

  @override
  String get hrOpsReplacementStaffLabel => 'Replacement';

  @override
  String get hrOpsCancelAssignmentBtn => 'Cancel assignment';

  @override
  String get hrOpsEndShiftDialogTitle => 'End duty shift?';

  @override
  String hrOpsEndShiftDialogMsg(Object name, Object start, Object end, Object employee) {
    return 'End shift \"$name\" ($start–$end) for $employee?';
  }

  @override
  String get hrOpsEndShiftConfirmBtn => 'End shift';

  @override
  String get hrOpsCancelSubDialogTitle => 'Cancel replacement assignment?';

  @override
  String hrOpsCancelSubDialogMsg(Object replacement, Object absent, Object date) {
    return 'Cancel $replacement covering for $absent on $date?';
  }

  @override
  String get hrOpsCreateShiftTitle => 'Create duty shift (Kitchen / Security)';

  @override
  String get hrOpsShiftStaffLabel => 'Kitchen / security staff *';

  @override
  String get hrOpsShiftNameLabel => 'Shift name *';

  @override
  String get hrOpsShiftStartLabel => 'Start time (HH:mm)';

  @override
  String get hrOpsShiftEndLabel => 'End time (HH:mm)';

  @override
  String get hrOpsShiftFromLabel => 'From date (YYYY-MM-DD)';

  @override
  String get hrOpsShiftUntilLabel => 'Until date (YYYY-MM-DD)';

  @override
  String get hrOpsSaveShiftBtn => 'Save shift';

  @override
  String get hrOpsShiftValidationErr => 'Please select a staff member and enter a shift name.';

  @override
  String hrOpsCreateSubTitle(Object date) {
    return 'Assign substitute / shift cover ($date)';
  }

  @override
  String get hrOpsSubTypeLabel => 'Replacement type';

  @override
  String get hrOpsSubTypeClassroom => 'Classroom substitute (Teacher)';

  @override
  String get hrOpsSubTypeShift => 'Duty shift cover (Kitchen / Security)';

  @override
  String get hrOpsSubClassLabel => 'Class needing cover *';

  @override
  String get hrOpsSubShiftLabel => 'Duty shift needing cover *';

  @override
  String get hrOpsSubAbsentLabel => 'Absent staff (approved leave) *';

  @override
  String get hrOpsSubReplacementLabel => 'Replacement staff *';

  @override
  String get hrOpsSaveSubBtn => 'Save replacement';

  @override
  String get hrOpsSubValidationErr => 'Please select two different staff members for absent and replacement.';

  @override
  String hrOpsShortageTitle(Object date) {
    return 'Staffing gaps · $date';
  }

  @override
  String get hrOpsShortageSubtitle => 'Review understaffed classes and uncovered shifts, and assign cover promptly.';

  @override
  String get hrOpsShortageNeedsCover => 'Cover needed';

  @override
  String get hrOpsShortageSufficient => 'Fully staffed';

  @override
  String get hrOpsShortageEmptyTitle => 'All classes and shifts are covered';

  @override
  String get hrOpsShortageEmptyMsg => 'No understaffed classrooms or uncovered kitchen/security shifts reported.';

  @override
  String get hrOpsShortageClassesHeader => 'Understaffed classes';

  @override
  String get hrOpsShortageDutiesHeader => 'Uncovered support shifts (Kitchen / Security)';

  @override
  String get hrOpsShortageLeaveImpactTitle => 'Impact from today\'s leave';

  @override
  String hrOpsShortageLeaveClassesLine(Object classes) {
    return 'Understaffed classes: $classes';
  }

  @override
  String hrOpsShortageLeaveShiftsLine(Object shifts) {
    return 'Uncovered shifts: $shifts';
  }

  @override
  String get hrOpsAbsentTeachersLabel => 'Absent teachers';

  @override
  String hrOpsTimetableTitle(Object days) {
    return '$days-day work schedule';
  }

  @override
  String hrOpsTimetableShortagesChip(Object count) {
    return '$count shortage alert(s)';
  }

  @override
  String get hrOpsTimetableFullChip => 'Fully scheduled';

  @override
  String get hrOpsTimetableReadOnlyTitle => 'Multi-day schedule is view-only on mobile';

  @override
  String get hrOpsTimetableReadOnlyMsg => 'Bulk schedule planning and editing are performed on the Web portal.';

  @override
  String get hrOpsTimetablePrev7d => 'Previous 7 days';

  @override
  String get hrOpsTimetableNext7d => 'Next 7 days';

  @override
  String get hrOpsTimetableEmptyTitle => 'No schedule data available';

  @override
  String get hrOpsTimetableEmptyMsg => 'No classroom assignments or duty shifts found for the selected date range.';

  @override
  String get hrOpsTimetableDayEmpty => 'No assignments scheduled for this day';

  @override
  String hrOpsTimetableClassesHeader(Object count) {
    return 'Classes ($count)';
  }

  @override
  String hrOpsTimetableDutiesHeader(Object count) {
    return 'Support shifts ($count)';
  }

  @override
  String get hrOpsTimetableShiftCovered => 'Covered';

  @override
  String get hrOpsTimetableClassOff => 'Off day';

  @override
  String get hrOpsTimetableClassOk => 'Covered';

  @override
  String get hrOpsTeachersLabel => 'Teachers';

  @override
  String get hrOpsTransferSearchHint => 'Search students by name or student ID...';

  @override
  String get hrOpsTransferEmptyTitle => 'No matching students found';

  @override
  String get hrOpsTransferEmptyMsg => 'Enter a student name or ID to perform a class transfer.';

  @override
  String get hrOpsTransferNoOtherClass => 'No other classes available to transfer to.';

  @override
  String hrOpsTransferCurrentClassLine(Object code, Object className) {
    return '$code · Current class: $className';
  }

  @override
  String get hrOpsTransferNoClass => 'Unassigned';

  @override
  String get hrOpsTransferEnrolled => 'Enrolled';

  @override
  String get hrOpsTransferHistoryBtn => 'Transfer history';

  @override
  String get hrOpsTransferReasonErr => 'Please enter a reason for the transfer.';

  @override
  String get hrOpsTransferFailedFallback => 'Could not transfer student.';

  @override
  String hrOpsTransferSheetTitle(Object name) {
    return 'Transfer class — $name';
  }

  @override
  String hrOpsTransferCurrentClass(Object className) {
    return 'Current class: $className';
  }

  @override
  String get hrOpsTransferTargetLabel => 'Target class *';

  @override
  String hrOpsTransferClassOption(Object name, Object current, Object max, Object schoolYear) {
    return '$name ($current/$max students · $schoolYear)';
  }

  @override
  String get hrOpsTransferReasonLabel => 'Transfer reason *';

  @override
  String get hrOpsTransferSubmitting => 'Transferring...';

  @override
  String get hrOpsTransferConfirmBtn => 'Confirm transfer';

  @override
  String hrOpsTransferHistoryTitle(Object name) {
    return 'Transfer history — $name';
  }

  @override
  String get hrOpsTransferHistoryEmpty => 'This student has no transfer history';

  @override
  String hrOpsTransferEffectiveBy(Object date, Object actor) {
    return 'Effective date: $date · By $actor';
  }

  @override
  String get hrOpsAttStatRecords => 'Records';

  @override
  String get hrOpsAttStatCheckedIn => 'Checked in';

  @override
  String get hrOpsAttSearchHint => 'Search by name, staff ID, shift, or reason...';

  @override
  String get hrOpsAttFilterEmptyTitle => 'No matching staff found';

  @override
  String get hrOpsAttFilterEmptyMsg => 'Try another name or staff ID, or clear the active filter.';

  @override
  String get hrOpsAttSectionDaily => 'Daily attendance log';

  @override
  String get hrOpsAttStatusEmptyTitle => 'No attendance records match this status';

  @override
  String get hrOpsAttStatusEmptyMsg => 'Try selecting another status or clearing the active filter.';

  @override
  String get hrOpsAttDayEmptyTitle => 'No attendance data for this day';

  @override
  String get hrOpsAttDayEmptyMsg => 'Select another date or check time clock sync.';

  @override
  String hrOpsAttSectionCorrections(Object count) {
    return 'Pending attendance corrections ($count)';
  }

  @override
  String get hrOpsAttMonitorTitle => 'HR attendance monitoring mode';

  @override
  String get hrOpsAttMonitorMsg =>
      'The Principal / School Admin directly approves staff attendance correction requests.';

  @override
  String get hrOpsAttApprovalHistoryBtn => 'Attendance & leave approval history';

  @override
  String get hrOpsAttNoCorrections => 'No pending attendance correction requests.';

  @override
  String hrOpsAttCorrectionSubtitle(Object date, Object type, Object time) {
    return '$date · $type ($time)';
  }

  @override
  String get hrOpsAttSectionLive => 'Recent live scan stream';

  @override
  String get hrOpsAttNoLiveEvents => 'No recent live scans recorded from time clocks.';

  @override
  String hrOpsAttLateShort(Object minutes) {
    return ' · Late ${minutes}m';
  }

  @override
  String hrOpsAttEarlyShort(Object minutes) {
    return ' · Early ${minutes}m';
  }

  @override
  String hrOpsAttScheduledStart(Object time) {
    return 'Scheduled start $time';
  }

  @override
  String get hrOpsAttNoShift => 'No shift assigned';

  @override
  String get hrOpsAttFinalizedChip => 'Finalized';

  @override
  String get hrOpsAttUnfinalizedChip => 'Unfinalized';

  @override
  String hrOpsAttSourceChip(Object source) {
    return 'Source: $source';
  }

  @override
  String get hrOpsAttDetailSection => 'Shift & punch details';

  @override
  String get hrOpsAttWorkShiftLabel => 'Work shift';

  @override
  String get hrOpsAttScheduledStartLabel => 'Scheduled start';

  @override
  String get hrOpsAttCheckInLabel => 'Check-in';

  @override
  String get hrOpsAttCheckOutLabel => 'Check-out';

  @override
  String get hrOpsAttTotalDurationLabel => 'Total duration';

  @override
  String get hrOpsAttOvertimeLabel => 'Overtime';

  @override
  String get hrOpsAttReadOnlyTitle => 'Attendance record is read-only for HR';

  @override
  String get hrOpsAttReadOnlyMsg =>
      'HR cannot directly edit punch times. Staff must submit an attendance correction request for Principal approval.';

  @override
  String get hrOpsLeavePrincipalTitle => 'Principal approves leave requests';

  @override
  String get hrOpsLeavePrincipalMsg =>
      'HR monitors leave totals and teacher/shift coverage impact to arrange replacements promptly.';

  @override
  String get hrOpsLeaveApprovalHistoryBtn => 'Leave & attendance history';

  @override
  String get hrOpsLeaveStatRequests => 'Requests';

  @override
  String hrOpsLeaveShortageClassesTitle(Object date) {
    return 'Understaffed classes on $date';
  }

  @override
  String get hrOpsLeaveUncoveredShiftsTitle => 'Uncovered duty shifts';

  @override
  String get hrOpsLeaveSearchHint => 'Search by staff name, ID, or leave reason...';

  @override
  String get hrOpsLeaveFilterEmptyTitle => 'No matching leave requests';

  @override
  String get hrOpsLeaveFilterEmptyMsg => 'Try another name or staff ID, or clear the search filter.';

  @override
  String get hrOpsLeaveListHeader => 'Leave requests';

  @override
  String get hrOpsLeaveEmptyTitle => 'No leave requests this year';

  @override
  String get hrOpsLeaveEmptyMsg => 'Staff leave requests will appear here in view-only monitoring mode.';

  @override
  String hrOpsLeaveYearlyHeader(Object year) {
    return 'Leave summary for $year';
  }

  @override
  String hrOpsLeaveDaysSummaryChip(Object approved, Object pending) {
    return 'Approved ${approved}d · Pending ${pending}d';
  }

  @override
  String hrOpsLeaveCardSubtitle(Object code, Object type, Object days) {
    return '$code · $type · $days day(s)';
  }

  @override
  String hrOpsLeaveApproverLine(Object name) {
    return 'Reviewed by: $name';
  }

  @override
  String hrOpsLeaveRejectionLine(Object reason) {
    return 'Rejection reason: $reason';
  }

  @override
  String get hrOpsLeaveDetailPrincipalTitle => 'Approval belongs to the Principal';

  @override
  String get hrOpsLeaveDetailPrincipalMsg =>
      'HR views leave details to track classroom coverage impact and proactively assign replacements.';

  @override
  String get hrOpsLeaveDateRangeLabel => 'Date range';

  @override
  String hrOpsLeaveDateRangeValue(Object start, Object end, Object days) {
    return '$start → $end ($days day(s))';
  }

  @override
  String get hrOpsLeaveReasonLabel => 'Leave reason';

  @override
  String get hrOpsLeaveApproverLabel => 'Reviewed by';

  @override
  String get hrOpsLeaveYearlyTotalLabel => 'Yearly total';

  @override
  String hrOpsLeaveYearlyTotalValue(Object approved, Object pending) {
    return 'Approved $approved day(s) · Pending $pending day(s)';
  }

  @override
  String hrOpsLeaveWorkDatesLabel(Object count) {
    return 'Affected workdays ($count)';
  }

  @override
  String get hrOpsLeaveRejectionTitle => 'Rejection reason';

  @override
  String get hrOpsLeaveImpactTitle => 'Current staffing impact';

  @override
  String hrOpsLeaveImpactShifts(Object shifts) {
    return 'Affected uncovered shifts: $shifts';
  }

  @override
  String hrOpsLeaveImpactClasses(Object classes) {
    return 'Understaffed classes: $classes';
  }

  @override
  String get hrOpsCorrNoMatch => 'No matching attendance record for the viewed date';

  @override
  String hrOpsCorrWorkDate(Object date) {
    return 'Workday $date';
  }

  @override
  String hrOpsCorrVersionChip(Object version) {
    return 'Version v$version';
  }

  @override
  String get hrOpsCorrCurrentPunchLabel => 'Current punch';

  @override
  String get hrOpsCorrRequestedTimeLabel => 'Requested time';

  @override
  String get hrOpsCorrRequestedAtLabel => 'Requested timestamp';

  @override
  String get hrOpsCorrSubmittedAtLabel => 'Submitted at';

  @override
  String get hrOpsCorrFullReasonLabel => 'Full reason';

  @override
  String get hrOpsCorrReadOnlyMsg =>
      'HR monitors attendance correction requests in read-only mode; approval or rejection belongs to the Principal.';

  @override
  String get hrOpsBioKpiDevices => 'Time clocks';

  @override
  String get hrOpsBioKpiFaces => 'Profiles with face ID';

  @override
  String get hrOpsBioKpiSlots => 'Device slots used';

  @override
  String get hrOpsBioKpiUnmatched => 'Unmatched IDs';

  @override
  String get hrOpsBioDevicesHeader => 'Device list';

  @override
  String get hrOpsBioDevicesEmptyTitle => 'No biometric devices';

  @override
  String get hrOpsBioDevicesEmptyMsg =>
      'School Admin registers Hikvision/time clock devices so HR can map staff profiles.';

  @override
  String get hrOpsBioUnmappedHeader => 'Unmapped scan events';

  @override
  String get hrOpsBioUnmappedEmpty => 'All device scan events have been mapped.';

  @override
  String hrOpsBioDeviceIdPrefix(Object id) {
    return 'Device ID: $id';
  }

  @override
  String hrOpsBioEventSubtitle(Object code, Object method, Object time) {
    return 'Device $code · $method · $time';
  }

  @override
  String get hrOpsBioUnmappedChip => 'Unmapped';

  @override
  String hrOpsBioMemoryLine(Object stored, Object capacity, Object faces, Object unmapped) {
    return 'Memory: $stored/$capacity users · $faces faces · Unmapped: $unmapped';
  }

  @override
  String hrOpsBioLastSeen(Object time) {
    return 'Last seen: $time';
  }

  @override
  String get hrOpsBioManageMappingsBtn => 'Manage face / device ID mappings';

  @override
  String get hrOpsMapValidationErr => 'Please enter the device ID and select a staff or student profile.';

  @override
  String hrOpsMapSheetTitle(Object device) {
    return 'Device ID mappings — $device';
  }

  @override
  String get hrOpsMapSubjectTypeLabel => 'Mapping target type';

  @override
  String get hrOpsMapSubjectEmployee => 'Staff (EMPLOYEE)';

  @override
  String get hrOpsMapSubjectStudent => 'Student (STUDENT)';

  @override
  String get hrOpsMapExternalIdLabel => 'Device person ID (externalPersonId) *';

  @override
  String get hrOpsMapSelectProfileLabel => 'Select system profile *';

  @override
  String get hrOpsMapObjectIdLabel => 'System Object ID (User/Student ObjectId) *';

  @override
  String get hrOpsMapNoteLabel => 'Note (optional)';

  @override
  String get hrOpsMapSaveBtn => 'Save mapping';

  @override
  String get hrOpsMapListHeader => 'Existing mappings';

  @override
  String get hrOpsMapEmpty => 'No mappings on this device yet';

  @override
  String get hrOpsMapDeleteBtn => 'Delete mapping';

  @override
  String get hrOpsMapDeleteTitle => 'Delete mapping record';

  @override
  String hrOpsMapDeleteMsg(Object externalId, Object displayName) {
    return 'Remove device ID mapping \"$externalId\" from $displayName?';
  }

  @override
  String get hrOpsPayRoleSepTitle => 'Payroll role separation';

  @override
  String get hrOpsPayRoleSepMsg =>
      'HR generates draft payroll and tracks status. Accounting reviews/disburses and the Principal approves.';

  @override
  String get hrOpsPayGenerateBtn => 'Generate draft payroll';

  @override
  String get hrOpsPayShowSalary => 'Show pay';

  @override
  String get hrOpsPayHideSalary => 'Hide pay';

  @override
  String get hrOpsPayStatSlips => 'Payslips';

  @override
  String get hrOpsPayStatTotalNet => 'Total net pay';

  @override
  String get hrOpsPayExceptionSemantic => 'View payroll exception details';

  @override
  String get hrOpsPayExceptionBannerTitle => 'Payroll exceptions need review';

  @override
  String hrOpsPayEmptyTitle(Object month) {
    return 'No payroll for $month';
  }

  @override
  String get hrOpsPayEmptyMsg => 'Tap Generate draft payroll to compile attendance and leave for this pay period.';

  @override
  String hrOpsPayExLowBase(Object count) {
    return '$count profile(s) with unusually low base salary';
  }

  @override
  String hrOpsPayExShortfall(Object count) {
    return '$count payslip(s) with deductions exceeding gross pay';
  }

  @override
  String hrOpsPayExUnconfirmedIns(Object count) {
    return '$count payslip(s) missing social insurance confirmation';
  }

  @override
  String get hrOpsPayExDefaultMsg => 'Tap to inspect payslips needing review.';

  @override
  String hrOpsPayExJoinedMsg(Object summary) {
    return '$summary. Tap for details.';
  }

  @override
  String hrOpsPayGenSheetTitle(Object month) {
    return 'Generate draft payroll · $month';
  }

  @override
  String get hrOpsPayGenPreserveTitle => 'Approved payslips preserved';

  @override
  String hrOpsPayGenPreserveMsg(Object month) {
    return 'Recalculates all Draft payslips for $month. Reviewed, confirmed, or paid payslips remain untouched.';
  }

  @override
  String get hrOpsPayGenSlideLabel => 'Slide to generate draft payroll';

  @override
  String get hrOpsPayGenSlideDone => 'Generating draft payroll...';

  @override
  String get hrOpsPayChipLowBase => 'Low base pay';

  @override
  String get hrOpsPayChipShortfall => 'Deduction shortfall';

  @override
  String get hrOpsPayChipNoIns => 'Insurance unconfirmed';

  @override
  String hrOpsPayWorkdaysLine(Object actual, Object standard, Object paid, Object unpaid) {
    return 'Workdays: $actual/${standard}d · Paid leave: $paid · Unpaid: $unpaid';
  }

  @override
  String hrOpsPayGrossLine(Object amount) {
    return 'Gross pay: $amount';
  }

  @override
  String hrOpsPayNetLine(Object amount) {
    return 'Net pay: $amount';
  }

  @override
  String hrOpsPayDetailSubtitle(Object code, Object position, Object month, Object year) {
    return '$code · $position · Month $month/$year';
  }

  @override
  String get hrOpsPayShowAmounts => 'Show amounts';

  @override
  String get hrOpsPayHideAmounts => 'Hide amounts';

  @override
  String hrOpsPayAnomaliesTitle(Object count) {
    return 'Flagged exceptions ($count)';
  }

  @override
  String get hrOpsPayDetailServerTitle => 'Payslip details (server figures)';

  @override
  String get hrOpsPayBaseSalary => 'Base salary';

  @override
  String get hrOpsPayActualDaysLabel => 'Actual workdays';

  @override
  String hrOpsPayActualDaysValue(Object actual, Object standard) {
    return '$actual/$standard day(s)';
  }

  @override
  String hrOpsPayLeaveBreakdown(Object paid, Object unpaid) {
    return 'Paid $paid · Unpaid $unpaid';
  }

  @override
  String get hrOpsPayPosAllowance => 'Position allowance';

  @override
  String get hrOpsPayOtherAllowance => 'Other allowance';

  @override
  String get hrOpsPayOvertime => 'Overtime';

  @override
  String get hrOpsPayInsDeduction => 'Social insurance';

  @override
  String get hrOpsPayAdvance => 'Salary advance';

  @override
  String get hrOpsPayOtherDeduction => 'Other deduction';

  @override
  String get hrOpsPayShortfallLabel => 'Deduction shortfall';

  @override
  String get hrOpsPayGrossLabel => 'Gross salary';

  @override
  String get hrOpsPayNetLabel => 'Net salary';

  @override
  String get hrOpsPayInsTimelineTitle => 'Insurance & processing timeline';

  @override
  String get hrOpsPayInsConfirmLabel => 'Insurance confirmed';

  @override
  String get hrOpsPayInsConfirmed => 'Confirmed';

  @override
  String get hrOpsPayInsUnconfirmed => 'Not confirmed';

  @override
  String get hrOpsPayInsBasisLabel => 'Insurance basis';

  @override
  String get hrOpsPayReviewedAt => 'Accountant reviewed';

  @override
  String get hrOpsPayConfirmedAt => 'Principal approved';

  @override
  String get hrOpsPayPaidAt => 'Disbursed on';

  @override
  String get hrOpsPayReadOnlyTitle => 'Read-only for HR';

  @override
  String get hrOpsPayReadOnlyMsg =>
      'Adjusting allowances/deductions, reviewing, approving, and disbursing payroll are handled by Accounting and the Principal on Web.';

  @override
  String hrOpsPayAnomalyLowBase(Object amount) {
    return 'Unusually low base salary ($amount, under 1,000,000 VND/month).';
  }

  @override
  String hrOpsPayAnomalyShortfall(Object amount) {
    return 'Total deductions exceed gross salary ($amount).';
  }

  @override
  String get hrOpsPayAnomalyNoIns => 'Social insurance basis is not confirmed or basis note is missing.';

  @override
  String get hrOpsCommRulesTitle => 'HR internal communications rules';

  @override
  String get hrOpsCommRulesMsg =>
      'HR sends Normal-priority notices (General, Meeting, Shift). Directives and Urgent notices are reserved for the Board of Directors.';

  @override
  String get hrOpsCommPublishTimesheetBtn => 'Publish timesheet';

  @override
  String get hrOpsCommSendNoticeBtn => 'Send notice';

  @override
  String get hrOpsCommPublishedHeader => 'Published monthly timesheets';

  @override
  String get hrOpsCommPublishedEmptyTitle => 'No timesheets published yet';

  @override
  String get hrOpsCommPublishedEmptyMsg => 'Publish timesheets for completed months so staff can review and confirm.';

  @override
  String get hrOpsCommNoticesHeader => 'Sent internal notices';

  @override
  String get hrOpsCommNoticesEmptyTitle => 'No internal notices yet';

  @override
  String get hrOpsCommNoticesEmptyMsg => 'Tap Send notice to broadcast updates to staff departments.';

  @override
  String hrOpsCommNoticeMeta(Object category, Object count, Object time) {
    return '$category · $count recipient(s) · $time';
  }

  @override
  String hrOpsCommEventAtPrefix(Object time) {
    return 'Time: $time';
  }

  @override
  String hrOpsCommLocationPrefix(Object location) {
    return ' · Location: $location';
  }

  @override
  String hrOpsCommTimesheetMeta(Object period, Object days, Object revision) {
    return 'Period $period · $days workday(s) · Rev #$revision';
  }

  @override
  String hrOpsCommStaffFeedback(Object note) {
    return 'Staff feedback: $note';
  }

  @override
  String get hrOpsPubTsValidationErr => 'Select a staff member and enter a valid YYYY-MM period.';

  @override
  String get hrOpsPubTsTitle => 'Publish monthly timesheet';

  @override
  String get hrOpsPubTsRuleTitle => 'Publishing requirements';

  @override
  String get hrOpsPubTsRuleMsg =>
      'Timesheets can only be published for completed months (YYYY-MM) with finalized attendance.';

  @override
  String get hrOpsPubTsNoStaff => 'No staff with active accounts available to publish timesheets.';

  @override
  String get hrOpsPubTsStaffLabel => 'Recipient staff *';

  @override
  String get hrOpsPubTsPeriodLabel => 'Timesheet period (YYYY-MM) *';

  @override
  String get hrOpsPubTsSlideLabel => 'Slide to publish timesheet';

  @override
  String get hrOpsPubTsSlideDone => 'Publishing timesheet...';

  @override
  String get hrOpsSendAnnErrContent => 'Please enter a title and message body.';

  @override
  String get hrOpsSendAnnErrRoles => 'Please select at least one recipient role group.';

  @override
  String get hrOpsSendAnnErrEventAt => 'Meeting/shift notices require a future date and time.';

  @override
  String get hrOpsSendAnnTitle => 'Send internal announcement';

  @override
  String get hrOpsSendAnnMissingInfo => 'Missing information';

  @override
  String get hrOpsSendAnnCategoryLabel => 'Notice category (Normal priority) *';

  @override
  String get hrOpsSendAnnTitleLabel => 'Title *';

  @override
  String get hrOpsSendAnnBodyLabel => 'Message *';

  @override
  String get hrOpsSendAnnPickEventAt => 'Select meeting / shift time *';

  @override
  String get hrOpsSendAnnLocationLabel => 'Location (optional)';

  @override
  String get hrOpsSendAnnRecipientsLabel => 'Recipient staff groups *';

  @override
  String get hrOpsAuditAllGroups => 'All categories';

  @override
  String get hrOpsAuditApprovalsEmptyTitle => 'No Leave & Attendance approval logs';

  @override
  String get hrOpsAuditApprovalsEmptyMsg => 'Try loading more logs or switching to all audit categories.';

  @override
  String get hrOpsAuditEmptyTitle => 'No audit log entries yet';

  @override
  String get hrOpsAuditEmptyMsg =>
      'Access and change logs for profiles, staffing, attendance, and payroll will appear here.';

  @override
  String get hrOpsAuditBlockedChip => 'Blocked';

  @override
  String hrOpsAuditTargetPrefix(Object target) {
    return 'Target: $target';
  }

  @override
  String hrOpsAuditChangesPrefix(Object changes) {
    return 'Changed: $changes';
  }

  @override
  String get hrOpsAuditLoadMoreBtn => 'Load more logs';

  @override
  String get hrOpsAuditImmutableTitle => 'Immutable log · Read-only';

  @override
  String get hrOpsAuditImmutableMsg =>
      'Audit entries cannot be edited or deleted and serve as a verifiable trail for all HR data changes.';

  @override
  String get hrOpsAuditOpLabel => 'Operation';

  @override
  String get hrOpsAuditSourceLabel => 'Source';

  @override
  String get hrOpsAuditTargetLabel => 'Target';

  @override
  String get hrOpsAuditNoDiffTitle => 'No field changes recorded';

  @override
  String get hrOpsAuditNoDiffMsg => 'This entry logs a view event or an action with no before/after field diff.';

  @override
  String hrOpsAuditDiffHeader(Object count) {
    return 'Change details ($count)';
  }

  @override
  String get hrOpsAuditBefore => 'Before';

  @override
  String get hrOpsAuditAfter => 'After';

  @override
  String get hrOpsAuditApprovalSheetTitle => 'Leave & Attendance approval history';

  @override
  String get hrOpsAuditApprovalEmpty => 'No approval history in this category';

  @override
  String get hrOpsTimesheetTopTitle => 'Timesheet & Internal';

  @override
  String get hrOpsTimesheetTitle => 'Monthly Timesheet & Internal Comms';

  @override
  String get hrOpsTimesheetTab => 'Timesheet';

  @override
  String get hrOpsTimesheetRoleSepTitle => 'Timesheet & Payroll Segregation';

  @override
  String get hrOpsTimesheetRoleSepMsg =>
      'HR monitors monthly workdays, hours, and attendance alerts. Contract salary rates and payroll calculation are managed exclusively by Accounting.';

  @override
  String get hrOpsTimesheetStatStaff => 'Staff';

  @override
  String get hrOpsTimesheetStatActive => 'Active';

  @override
  String get hrOpsTimesheetStatTotalCong => 'Total days';

  @override
  String get hrOpsTimesheetStatAlerts => 'Alerts';

  @override
  String hrOpsTimesheetEmptyTitle(String month) {
    return 'No timesheet data for $month';
  }

  @override
  String get hrOpsTimesheetEmptyMsg => 'Staff workdays and attendance hours for the selected month will appear here.';

  @override
  String hrOpsTimesheetCongLine(String totalCong, int standardDays, int presentDays, String paidLeave) {
    return 'Workdays: $totalCong/$standardDays · Present ${presentDays}d · Paid leave ${paidLeave}d';
  }

  @override
  String hrOpsTimesheetHoursLine(String normalHours, String overtimeHours) {
    return 'Regular hours: ${normalHours}h · Overtime: ${overtimeHours}h';
  }

  @override
  String hrOpsTimesheetLateChip(int count, int mins) {
    return 'Late ${count}x (${mins}m)';
  }

  @override
  String hrOpsTimesheetMissingOutChip(int count) {
    return 'Missing check-out: $count';
  }

  @override
  String hrOpsContinuityAlertTitle(int count) {
    return 'Classroom teacher continuity alerts ($count classes)';
  }

  @override
  String hrOpsContinuityAlertMsg(int critical, int absent, int orphan) {
    return '$critical unassigned · $absent with absent teacher · $orphan out-of-sync references';
  }

  @override
  String get hrOpsContinuityReconcileBtn => 'Reconcile teacher assignments';

  @override
  String get hrOpsRfidAssignBtn => 'RFID card';

  @override
  String hrOpsRfidSheetTitle(String studentName) {
    return 'Assign RFID card — $studentName';
  }

  @override
  String get hrOpsRfidInputLabel => 'RFID card code';

  @override
  String get hrOpsRfidInputHint => 'Enter card code (leave blank to clear)';

  @override
  String get hrOpsRfidSaveBtn => 'Save RFID card';

  @override
  String get hrOpsBioStudentCardsStat => 'Student RFID';

  @override
  String get kitchFilterAll => 'All';

  @override
  String kitchFilterAllCount(Object count) {
    return 'All ($count)';
  }

  @override
  String get kitchClearFilter => 'Clear filter';

  @override
  String get kitchRetry => 'Retry';

  @override
  String get kitchDetails => 'Details';

  @override
  String get kitchEdit => 'Edit';

  @override
  String get kitchDelete => 'Delete';

  @override
  String get kitchConfirmDelete => 'Confirm Delete';

  @override
  String get kitchToday => 'Today';

  @override
  String get kitchNoData => 'No data';

  @override
  String get kitchPass => 'Pass';

  @override
  String get kitchIncomplete => 'Incomplete';

  @override
  String get kitchTotal => 'Total';

  @override
  String kitchNoteColon(Object note) {
    return 'Note: $note';
  }

  @override
  String get kitchFieldNote => 'Notes';

  @override
  String get kitchFieldUnit => 'Unit';

  @override
  String get kitchFieldUnitReq => 'Unit *';

  @override
  String get kitchFieldUnitLong => 'Unit of measure';

  @override
  String get kitchFieldQtyReq => 'Quantity *';

  @override
  String get kitchFieldUnitPriceVnd => 'Unit price (₫)';

  @override
  String get kitchBtnPickDate => 'Pick date';

  @override
  String kitchWeekNumber(Object week) {
    return 'Week $week';
  }

  @override
  String kitchWeekClassHeader(Object week, Object className) {
    return 'Week $week · $className';
  }

  @override
  String kitchWeekDateRange(Object week, Object start, Object end) {
    return 'Week $week ($start – $end)';
  }

  @override
  String kitchSchoolYearLabel(Object year) {
    return 'School year $year';
  }

  @override
  String kitchLotPrefix(Object batch) {
    return 'Lot $batch';
  }

  @override
  String kitchCodeColon(Object code) {
    return 'Code: $code';
  }

  @override
  String kitchSupplierChip(Object supplier) {
    return 'Supplier: $supplier';
  }

  @override
  String get kitchUnitMismatchWarn => 'Unit mismatch warning';

  @override
  String get kitchUnitMismatchShort => 'Unit mismatch';

  @override
  String get kitchNotificationsTooltip => 'Kitchen notifications';

  @override
  String get kitchEmptyActiveClassesTitle => 'No active classes yet';

  @override
  String get kitchEmptyServingPlanMsg => 'No meal serving plan for the selected date.';

  @override
  String get kitchEyebrow => 'KITCHEN & NUTRITION';

  @override
  String get kitchHomeTitleHelper => 'Today\'s Kitchen Assistant Shift';

  @override
  String get kitchHomeTitleChef => 'Today\'s Kitchen Operations';

  @override
  String get kitchHomeSubtitleHelper => 'Focus on class portions, allergy trays, and cook/delivery confirmations.';

  @override
  String get kitchHomeSubtitleChef =>
      'Track attendance, cook & deliver class portions, and finalize end-of-day reconciliation.';

  @override
  String get kitchQuickActionsHeader => 'Quick Kitchen Actions';

  @override
  String get kitchServingsByClassHeader => 'Portions by Class';

  @override
  String get kitchBreakdownAction => 'Detailed Table';

  @override
  String get kitchFilterEmptyClassesTitle => 'No classes match the filter';

  @override
  String get kitchFilterEmptyClassesMsg => 'Try selecting all classes to view the full serving list.';

  @override
  String get kitchShortcutsHeader => 'Quick Shortcuts';

  @override
  String get kitchFilterMissingAttendance => 'Incomplete att.';

  @override
  String get kitchFilterHasAllergy => 'Has allergies';

  @override
  String get kitchFilterNotCooked => 'Not cooked';

  @override
  String get kitchFilterNotDelivered => 'Not delivered';

  @override
  String get kitchInventorySafetyTitle => 'Stock & Food Safety';

  @override
  String get kitchTabSafetySamples => 'Safety & Samples';

  @override
  String get kitchTabFefoStock => 'FEFO Stock';

  @override
  String get kitchTabRequestsEquip => 'Requests & Equip.';

  @override
  String get kitchMenusDishesTitle => 'Menus & Dishes';

  @override
  String get kitchTabWeeklyMenus => 'Weekly Menus';

  @override
  String get kitchTabDishesCatalog => 'Dish Catalog';

  @override
  String get kitchChecklistTitle => 'Today\'s Meal Service Progress';

  @override
  String get kitchChecklistSubtitle => 'Track attendance, cooking, and class delivery';

  @override
  String get kitchChecklistAllDone => 'All 3 meal service stages completed today';

  @override
  String get kitchChecklistStep1Title => 'Step 1 · Class Attendance Complete';

  @override
  String kitchChecklistStep1Done(Object count) {
    return 'All $count classes have finalized attendance today';
  }

  @override
  String kitchChecklistStep1Pending(Object confirmed, Object total) {
    return '$confirmed/$total classes finalized · some classes still pending attendance';
  }

  @override
  String get kitchChecklistStep1Tag => 'Attendance ready';

  @override
  String get kitchChecklistStep2Title => 'Step 2 · Class Portions Cooked';

  @override
  String kitchChecklistStep2Sub(Object cooked, Object planned) {
    return 'Cooked $cooked/$planned planned portions';
  }

  @override
  String get kitchChecklistStep2Tag => 'Cooked';

  @override
  String get kitchChecklistStep3Title => 'Step 3 · Delivered & Reconciled';

  @override
  String kitchChecklistStep3Sub(Object delivered, Object planned, Object received) {
    return 'Delivered $delivered/$planned portions · Class received: $received';
  }

  @override
  String get kitchChecklistStep3Tag => 'Delivered';

  @override
  String get kitchQuickAllergyDirectory => 'Allergy Log';

  @override
  String get kitchQuickMenus => 'Menus';

  @override
  String get kitchQuickTasks => 'Tasks';

  @override
  String get kitchQuickTimekeeping => 'Timekeeping';

  @override
  String get kitchQuickSchedule => 'Work Schedule';

  @override
  String get kitchReconciliationTitle => 'End-of-Day Meal Reconciliation';

  @override
  String get kitchReconciliationStatusClosed => 'Closed';

  @override
  String get kitchReconciliationStatusReady => 'Ready to close';

  @override
  String get kitchReconciliationStatusBlocked => 'Has blockers';

  @override
  String kitchReconciliationClosedMsg(Object date) {
    return '$date has been safely closed.';
  }

  @override
  String kitchReconciliationClosedAtMsg(Object date, Object time) {
    return '$date was safely closed at $time.';
  }

  @override
  String get kitchReconciliationHeadChefOnly => 'End-of-day reconciliation closing is restricted to the Head Chef.';

  @override
  String get kitchReconciliationCloseAction => 'Finalize Meal Reconciliation';

  @override
  String get kitchShortcutSafetyTitle => '3-Step Inspection & 24h Samples';

  @override
  String get kitchShortcutSafetySub => 'Record meal inspections and track 24-hour sample retention lock';

  @override
  String get kitchShortcutNotifTitle => 'Kitchen & System Notifications';

  @override
  String get kitchShortcutNotifSub => 'Menu approvals, procurement updates, and leadership reminders';

  @override
  String kitchPortionsRatio(Object cooked, Object planned) {
    return '$cooked/$planned portions';
  }

  @override
  String kitchHeroAllergyMissing(Object count) {
    return 'Missing allergy data ($count classes)';
  }

  @override
  String kitchAllergyStudentsBadge(Object count) {
    return '$count allergy/medical diet';
  }

  @override
  String get kitchHeroEyebrow => 'TODAY\'S PORTIONS';

  @override
  String kitchHeroSubtitle(Object delivered, Object received, Object allergyText) {
    return 'Delivered: $delivered · Received: $received · $allergyText';
  }

  @override
  String get kitchStatusClosedBook => 'Closed';

  @override
  String get kitchStatusOperating => 'In progress';

  @override
  String kitchAllergyFailTitle(Object count) {
    return 'Could not load allergy data ($count classes)';
  }

  @override
  String kitchAllergyFailMessage(Object count, Object names) {
    return 'Could not load allergy data for $count class(es) ($names) — DO NOT assume there are no allergies.';
  }

  @override
  String kitchAllergyNoticeTitle(Object count) {
    return 'Note: $count child(ren) with allergies / special diet';
  }

  @override
  String get kitchAllergyNoticeMessage =>
      'Separate trays and clearly label each child\'s name before handing meals to class teachers.';

  @override
  String get kitchOpenAllergyDirectoryBtn => 'View allergy directory';

  @override
  String get kitchStatConfirmedAtt => 'Confirmed';

  @override
  String get kitchStatProjected => 'Projected';

  @override
  String get kitchStatCooked => 'Cooked';

  @override
  String get kitchServingsTableBtn => 'Class portions table & history';

  @override
  String get kitchMeterTitle => 'Cooking & Delivery Progress';

  @override
  String kitchMeterSummary(Object received, Object planned) {
    return '$received/$planned received';
  }

  @override
  String get kitchMeterReceived => 'Received';

  @override
  String get kitchMeterInTransit => 'In transit';

  @override
  String get kitchMeterWaitingDeliver => 'Awaiting delivery';

  @override
  String get kitchClosedBannerTitle => 'End-of-day meal reconciliation closed';

  @override
  String kitchClosedAtPrefix(Object time) {
    return 'Closed at $time · ';
  }

  @override
  String kitchClosedCounts(Object leftover, Object disposed) {
    return 'Leftover: $leftover portions · Disposed: $disposed portions';
  }

  @override
  String kitchMissingAttTitle(Object classCount, Object unmarked) {
    return '$classCount class(es) have incomplete attendance ($unmarked children)';
  }

  @override
  String kitchMissingAttClassItem(Object className, Object count) {
    return '$className ($count unmarked)';
  }

  @override
  String get kitchMissingAttDetails =>
      'Projected portions update automatically once teachers finish attendance. Check again before cooking the final batch.';

  @override
  String get kitchMissingAttDetailsLabel => 'Portioning note';

  @override
  String kitchMeterAllergyFailed(Object count) {
    return 'Incomplete allergy data ($count failed class(es)) — DO NOT assume there are no allergies.';
  }

  @override
  String kitchMeterAllergyPresent(Object count) {
    return '$count child(ren) need separate allergy/medical trays today.';
  }

  @override
  String get kitchMeterAllergyNone => 'No allergy tray alerts for today.';

  @override
  String get kitchMealShortBreakfast => 'Breakfast';

  @override
  String get kitchMealMorningSnack => 'Morning snack';

  @override
  String get kitchMealShortLunch => 'Lunch';

  @override
  String get kitchMealShortAfternoon => 'Afternoon';

  @override
  String get kitchTodayMenuTitle => 'Today\'s Menu';

  @override
  String get kitchViewWeeklyMenuBtn => 'View weekly menu';

  @override
  String get kitchAllergyDirTitle => 'Allergy & Special Diet Directory';

  @override
  String get kitchAllergyDirSubtitle => 'Displays only essential kitchen info for safe tray separation.';

  @override
  String get kitchAllergyDirSearchHint => 'Search by class, child name, or allergen...';

  @override
  String kitchAllergyDirPartialTitle(Object count) {
    return 'Incomplete allergy data ($count classes)';
  }

  @override
  String get kitchAllergyDirEmptyFilterTitle => 'No allergic students match this filter';

  @override
  String get kitchAllergyDirEmptyFilterMsg => 'Try clearing the search query or selecting all classes.';

  @override
  String get kitchAllergyDirEmptyTitle => 'No allergy alerts across classes';

  @override
  String get kitchAllergyDirEmptyMsg =>
      'All classes loaded successfully with no recorded food allergies or medical diets.';

  @override
  String get kitchPresentTodayBadge => 'Present today';

  @override
  String get kitchClassRecordBadge => 'Class roster';

  @override
  String kitchAllergyInstruction(Object allergen, Object note) {
    return 'Important note ($allergen): $note';
  }

  @override
  String kitchMedicalNoteLine(Object note) {
    return 'Medical note: $note';
  }

  @override
  String kitchClassPresentCount(Object present, Object enrolled) {
    return 'Present: $present/$enrolled';
  }

  @override
  String kitchClassAbsentSuffix(Object count) {
    return ' · Absent: $count';
  }

  @override
  String kitchClassUnmarkedSuffix(Object count) {
    return ' · Unmarked: $count';
  }

  @override
  String kitchRecommendedServings(Object count) {
    return 'Recommended: $count portions';
  }

  @override
  String get kitchAllergyPortionsUnknown => 'Allergy portions unknown';

  @override
  String kitchRegularPortions(Object count) {
    return 'Standard: $count';
  }

  @override
  String kitchSpecialPortions(Object count) {
    return 'Special diet: $count';
  }

  @override
  String kitchCookedChip(Object count) {
    return 'Cooked: $count';
  }

  @override
  String kitchDeliveredChip(Object count) {
    return 'Delivered: $count';
  }

  @override
  String kitchReceivedChip(Object count) {
    return 'Received: $count';
  }

  @override
  String kitchDeliveredAtTime(Object time) {
    return 'Delivered at $time';
  }

  @override
  String kitchReceivedAtTime(Object time) {
    return 'Class received at $time';
  }

  @override
  String kitchActionNoteLine(Object action, Object note) {
    return 'Note ($action): $note';
  }

  @override
  String get kitchClassAllergyFailMsg =>
      'Could not load allergy data for this class — DO NOT assume there are no allergies.';

  @override
  String kitchSeparateTraysNote(Object count) {
    return 'Separate trays needed for $count student(s)';
  }

  @override
  String kitchExcludeAllergensLine(Object allergens) {
    return 'Exclude: $allergens';
  }

  @override
  String kitchMedicalNoteInline(Object note) {
    return ' · Medical: $note';
  }

  @override
  String get kitchBtnCookedDone => 'Mark Cooked';

  @override
  String get kitchBtnEditCooked => 'Edit Cooked';

  @override
  String get kitchBtnUpdateDelivery => 'Update Delivery';

  @override
  String get kitchBtnDelivered => 'Delivered to Class';

  @override
  String get kitchStatusWaitingCook => 'Pending cook';

  @override
  String get kitchStatusClassReceived => 'Class received';

  @override
  String kitchRecTableTitle(Object count) {
    return 'Portion Reconciliation by Class ($count classes)';
  }

  @override
  String get kitchRecSafetyTitle => '3-Step Food Safety Readiness by Meal';

  @override
  String kitchRecSafetyChip(Object meal, Object status) {
    return '$meal: $status';
  }

  @override
  String kitchAllergyConflictSuffix(Object count) {
    return ' · $count allergy';
  }

  @override
  String kitchRecStockTitle(Object count) {
    return 'Daily Stock Movements ($count ingredients)';
  }

  @override
  String kitchMoveExport(Object qty, Object unit) {
    return 'Out $qty $unit';
  }

  @override
  String kitchMoveReturn(Object qty, Object unit) {
    return 'Ret $qty $unit';
  }

  @override
  String kitchMoveSpoil(Object qty, Object unit) {
    return 'Disp $qty $unit';
  }

  @override
  String kitchMoveAdjust(Object qty, Object unit) {
    return 'Adj $qty $unit';
  }

  @override
  String get kitchColClass => 'Class';

  @override
  String get kitchColPlan => 'Plan';

  @override
  String get kitchColCook => 'Cook';

  @override
  String get kitchColDeliver => 'Deliv';

  @override
  String get kitchColReceive => 'Recv';

  @override
  String kitchTimeCooked(Object time) {
    return 'Cooked $time';
  }

  @override
  String kitchTimeDelivered(Object time) {
    return 'Delivered $time';
  }

  @override
  String kitchTimeReceived(Object time) {
    return 'Received $time';
  }

  @override
  String get kitchErrNonNegativePortions => 'Portion count must be a non-negative integer';

  @override
  String kitchErrDeliveryExceedsCooked(Object max) {
    return 'Delivered portions cannot exceed cooked portions ($max)';
  }

  @override
  String get kitchErrDeliveryDiffReason => 'Delivered count differs from cooked count; please enter a reason';

  @override
  String get kitchErrCookedDiffReason => 'Cooked count differs from attendance count; please enter a reason';

  @override
  String get kitchSheetRecordDeliveryTitle => 'Record Class Delivery';

  @override
  String get kitchSheetRecordCookedTitle => 'Record Cooked Portions';

  @override
  String kitchHintCookedCount(Object count) {
    return 'Cooked portions: $count';
  }

  @override
  String kitchHintRecommendedCount(Object count) {
    return 'Recommended portions by attendance: $count';
  }

  @override
  String get kitchFieldActualDelivered => 'Actual portions delivered *';

  @override
  String get kitchFieldActualCooked => 'Actual portions cooked *';

  @override
  String get kitchFieldVarianceNote => 'Note / Reason for variance';

  @override
  String get kitchFieldVarianceHint => 'Required if count differs from plan';

  @override
  String get kitchBtnConfirmSave => 'Confirm & Save';

  @override
  String get kitchErrCloseNonNegative => 'Leftover and disposed counts must be non-negative integers.';

  @override
  String kitchErrCloseSumMismatch(Object count) {
    return 'Leftover + disposed must equal exactly $count undelivered cooked portions.';
  }

  @override
  String get kitchErrCloseVarianceNote =>
      'There is a portion variance or disposal; a reason is required before closing.';

  @override
  String get kitchSheetCloseRecTitle => 'Finalize End-of-Day Reconciliation';

  @override
  String kitchCloseRecSummary(Object cooked, Object delivered, Object received, Object undelivered) {
    return 'Cooked: $cooked · Delivered: $delivered · Received: $received · Undelivered: $undelivered';
  }

  @override
  String get kitchCloseLockAlertTitle => 'Data locks after closing';

  @override
  String kitchCloseLockAlertMsg(Object date) {
    return 'After closing $date, the kitchen can no longer edit cooked or delivered portion counts for this day.';
  }

  @override
  String get kitchFieldLeftoverPortions => 'Leftover portions';

  @override
  String get kitchFieldDisposedPortions => 'Disposed portions';

  @override
  String get kitchFieldVarianceExplainReq => 'Variance explanation note *';

  @override
  String get kitchFieldEndOfDayNote => 'End-of-day note';

  @override
  String get kitchSlideToCloseRec => 'Slide to finalize daily reconciliation';

  @override
  String get kitchSlideConfirmedRec => 'Reconciliation finalized';

  @override
  String kitchBreakdownTitle(Object date) {
    return 'Class Portions Table · $date';
  }

  @override
  String get kitchBreakdownSubtitle => 'Breakdown of confirmed, projected, and allergy trays present per class.';

  @override
  String get kitchStatTotalCooked => 'Total cooked';

  @override
  String get kitchClosedEndOfDayTitle => 'End-of-day closed';

  @override
  String kitchClosedBreakdownMsg(Object time, Object leftover, Object disposed) {
    return 'Closed at: $time · Leftover: $leftover · Disposed: $disposed';
  }

  @override
  String get kitchSpecialDietIncompleteTitle => 'Incomplete special-diet data';

  @override
  String get kitchBreakdownEmpty => 'No class serving data yet';

  @override
  String kitchChipPlan(Object count) {
    return 'Plan: $count';
  }

  @override
  String kitchChipCook(Object value) {
    return 'Cooked: $value';
  }

  @override
  String kitchChipDeliver(Object value) {
    return 'Delivered: $value';
  }

  @override
  String kitchChipReceive(Object value) {
    return 'Received: $value';
  }

  @override
  String kitchAllergyAbsentTodayNote(Object count) {
    return 'Class has $count child(ren) on allergy record (not marked present today).';
  }

  @override
  String kitchDeliveredColonTime(Object time) {
    return 'Delivered: $time';
  }

  @override
  String kitchClassConfirmedColonTime(Object time) {
    return 'Class confirmed: $time';
  }

  @override
  String get kitchRecordHistoryLabel => 'Recorded history:';

  @override
  String kitchHistoryBulletPortions(Object action, Object count) {
    return '• $action: $count portions';
  }

  @override
  String get kitchNoAgeGroup => 'No age group assigned';

  @override
  String kitchDishDetailSubtitle(Object category, Object grams) {
    return '$category · Portion ${grams}g/serving';
  }

  @override
  String get kitchNutritionPerServingTitle => 'Nutrition Facts (1 serving)';

  @override
  String get kitchNoNutritionData => 'No nutrition data yet';

  @override
  String kitchMacroProtein(Object value) {
    return 'Protein ${value}g';
  }

  @override
  String kitchMacroFat(Object value) {
    return 'Fat ${value}g';
  }

  @override
  String kitchMacroCarbs(Object value) {
    return 'Carbs ${value}g';
  }

  @override
  String get kitchAllergenWarningTitle => 'Allergen Warnings';

  @override
  String get kitchNoMajorAllergens => 'No major allergens declared.';

  @override
  String kitchDishIngredientsTitle(Object count) {
    return 'Ingredients ($count)';
  }

  @override
  String get kitchNoIngredientsDeclared => 'No ingredient quantities specified.';

  @override
  String get kitchRecipeTitle => 'Preparation Instructions';

  @override
  String get kitchNoRecipeYet => 'No recipe added yet.';

  @override
  String get kitchErrDishNameRequired => 'Please enter a dish name';

  @override
  String get kitchAddDishTitle => 'Add New Dish';

  @override
  String get kitchEditDishTitle => 'Edit Dish';

  @override
  String get kitchFieldDishName => 'Dish name *';

  @override
  String get kitchFieldDishCategory => 'Dish category';

  @override
  String get kitchFieldCalories => 'Calories (kcal)';

  @override
  String get kitchFieldServingSize => 'Serving size (g)';

  @override
  String get kitchFieldProtein => 'Protein (g)';

  @override
  String get kitchFieldFat => 'Fat (g)';

  @override
  String get kitchFieldCarbs => 'Carbs (g)';

  @override
  String get kitchFieldDishAllergens => 'Allergens in this dish (select for auto-alerts)';

  @override
  String get kitchFieldRecipeNotes => 'Preparation / notes';

  @override
  String get kitchBtnSaveDish => 'Save Dish';

  @override
  String get kitchSearchDishesHint => 'Search dishes...';

  @override
  String get kitchDishesFilterEmptyTitle => 'No matching dishes found';

  @override
  String get kitchDishesFilterEmptyMsg => 'Try clearing the search query or changing the category filter.';

  @override
  String get kitchDishesEmptyTitle => 'No dishes in catalog yet';

  @override
  String kitchDishCardSubtitle(Object category, Object grams) {
    return '$category · ${grams}g/serving';
  }

  @override
  String kitchDishIngCountSuffix(Object count) {
    return ' · $count ingredients';
  }

  @override
  String kitchDeleteDishConfirmTitle(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get kitchDeleteDishConfirmMsg =>
      'If this dish was used in past menus, it will be archived to preserve allergy history.';

  @override
  String kitchDailyCaloriesChip(Object value) {
    return 'Daily energy: $value';
  }

  @override
  String kitchDayAllergyWarningsTitle(Object count) {
    return 'Daily Allergy Warnings ($count)';
  }

  @override
  String kitchDayAllergyWarningLine(Object student, Object allergen, Object severity, Object dish) {
    return '• $student: allergic to $allergen ($severity) — dish \"$dish\"';
  }

  @override
  String get kitchMealBreakfast => 'Breakfast';

  @override
  String get kitchMealBreakfastItems => 'Breakfast dishes';

  @override
  String get kitchMealMorningSnackItems => 'Morning snack dishes';

  @override
  String get kitchMealLunch4Groups => 'Lunch (4 dish groups)';

  @override
  String get kitchDishMainCourse => 'Main dish';

  @override
  String get kitchDishStirFry => 'Stir-fry / Vegetables';

  @override
  String get kitchDishSoup => 'Soup';

  @override
  String get kitchDishDessert => 'Dessert';

  @override
  String get kitchMealAfternoonSnack => 'Afternoon snack';

  @override
  String get kitchMealAfternoonSnackItems => 'Afternoon snack dishes';

  @override
  String get kitchNutritionExclusionsTitle => 'Nutrition & Allergen Exclusion Notes';

  @override
  String kitchMealNoteLine(Object note) {
    return 'Meal note: $note';
  }

  @override
  String kitchCloneMenuTitle(Object week) {
    return 'Clone Week $week Menu';
  }

  @override
  String kitchCloneMenuSubtitle(Object className) {
    return 'Source: $className · Creates a new draft and auto-scans target class allergies.';
  }

  @override
  String get kitchFieldTargetClass => 'Target class *';

  @override
  String get kitchBtnPickWeek => 'Pick week';

  @override
  String get kitchBtnCloneMenu => 'Clone Menu';

  @override
  String get kitchErrMenuNoDish => 'Please select at least one dish for the menu.';

  @override
  String kitchCreateMenuTitle(Object className) {
    return 'Create Weekly Menu · $className';
  }

  @override
  String kitchEditMenuTitle(Object className) {
    return 'Edit Menu · $className';
  }

  @override
  String kitchMenuMondayStart(Object date, Object week) {
    return 'Start Monday: $date (Week $week)';
  }

  @override
  String get kitchBtnChangeWeek => 'Change week';

  @override
  String get kitchFieldDietaryType => 'Dietary plan';

  @override
  String get kitchDietStandard => 'Standard';

  @override
  String get kitchDietAllergyAdjusted => 'Allergy adjusted';

  @override
  String get kitchDietMedical => 'Medical diet';

  @override
  String get kitchDietCustom => 'Custom';

  @override
  String get kitchSlotLunchMain => 'Lunch · Main dish';

  @override
  String get kitchSlotLunchStirFry => 'Lunch · Stir-fry / Veg';

  @override
  String get kitchSlotLunchSoup => 'Lunch · Soup';

  @override
  String get kitchSlotLunchDessert => 'Lunch · Dessert';

  @override
  String get kitchFieldMedicalAllergyNote => 'Medical / allergy notes';

  @override
  String get kitchBtnCheckAllergies => 'Check Allergies';

  @override
  String get kitchBtnSaveMenu => 'Save Menu';

  @override
  String get kitchDropdownUnselected => '— Not selected —';

  @override
  String get kitchApprovalNoteTitle => 'Leadership approval note';

  @override
  String get kitchLunchUnset => 'Lunch dishes not set';

  @override
  String kitchLunchPreview(Object dishes) {
    return 'Lunch: $dishes';
  }

  @override
  String get kitchBtnClone => 'Clone';

  @override
  String get kitchBtnSubmitForApproval => 'Submit for Approval';

  @override
  String get kitchDayShortMon => 'Mon';

  @override
  String get kitchDayShortTue => 'Tue';

  @override
  String get kitchDayShortWed => 'Wed';

  @override
  String get kitchDayShortThu => 'Thu';

  @override
  String get kitchDayShortFri => 'Fri';

  @override
  String get kitchDayShortSat => 'Sat';

  @override
  String get kitchDayShortFallback => 'Day';

  @override
  String get kitchSubmitMenuConfirmTitle => 'Submit to school leadership?';

  @override
  String kitchSubmitMenuConfirmMsg(Object week, Object className) {
    return 'Week $week menu for $className will be moved to pending approval.';
  }

  @override
  String get kitchBtnSendApproval => 'Submit';

  @override
  String get kitchLunchMainShort => 'Main';

  @override
  String get kitchLunchStirFryShort => 'Stir-fry';

  @override
  String get kitchLunchSoupShort => 'Soup';

  @override
  String get kitchViewDayDetailsBtn => 'View day details';

  @override
  String get kitchStatClasses => 'Classes';

  @override
  String get kitchStatMenus => 'Menus';

  @override
  String get kitchStatDishes => 'Dishes';

  @override
  String get kitchAllergyCheckSafeTitle => 'Allergy check: Safe (0 conflicts)';

  @override
  String kitchAllergyCheckFoundTitle(Object count) {
    return 'Detected $count allergy conflict(s)';
  }

  @override
  String get kitchAllergyCheckSafeMsg => 'The menu complies with the selected class\'s allergy list.';

  @override
  String get kitchAllergyCheckFoundMsg => 'Adjust dishes or mark substitute trays for the following children.';

  @override
  String kitchAllergyCheckLine(Object student, Object allergen, Object severity, Object dish, Object day) {
    return '• $student: allergic to $allergen ($severity) — dish \"$dish\" ($day)';
  }

  @override
  String get kitchViewConflictsLabel => 'View conflict list';

  @override
  String get kitchBtnCreateWeeklyMenu => 'Create Weekly Menu';

  @override
  String kitchNoMenusForClass(Object className) {
    return 'Class $className has no weekly menus yet.';
  }

  @override
  String kitchClassAllergyBannerTitle(Object className, Object count) {
    return 'Class $className allergy alert ($count students)';
  }

  @override
  String kitchClassAllergyBannerGeneric(Object count) {
    return '$count student(s) require special diet monitoring.';
  }

  @override
  String kitchClassAllergyBannerBlocked(Object allergens) {
    return 'Allergens to exclude: $allergens.';
  }

  @override
  String get kitchAllergyStudentsListLabel => 'List of allergic students';

  @override
  String get kitchStat3StepPassed => '3-step passed';

  @override
  String get kitchStatSamples => 'Samples';

  @override
  String get kitchStatLocked24h => '24h locked';

  @override
  String get kitchPartialSafetyTitle => 'Some food safety/stock data failed to load';

  @override
  String kitchPartialLoadListMsg(Object items) {
    return 'Failed to load: $items.';
  }

  @override
  String get kitchKitchenHistoryFullBtn => 'Kitchen History (inspections · 24h samples · stock · reconciliation)';

  @override
  String get kitchMissingPublishedMenuTitle => 'Missing published menus for today';

  @override
  String kitchMissingPublishedMenuMsg(Object count) {
    return '$count class(es) do not have a published menu for this date.';
  }

  @override
  String get kitchSampleLock24hTitle => '24-hour sample retention lock';

  @override
  String kitchSampleLock24hMsg(Object count) {
    return '$count food sample(s) are within the mandatory 24-hour retention period; they can only be sealed or sent to a lab early.';
  }

  @override
  String get kitchSafety3StepHeader => '3-Step Food Inspection by Meal';

  @override
  String kitchSampleLogHeader(Object count) {
    return '24h Food Sample Log ($count)';
  }

  @override
  String get kitchAddSampleAction => '+ Add sample';

  @override
  String get kitchNoFoodSamplesMsg => 'No food samples recorded yet.';

  @override
  String get kitchNoPublishedDishesSub => 'No dishes in published menu yet';

  @override
  String get kitchSafetyAll3Done => 'All 3 inspection steps complete · Ready to serve';

  @override
  String get kitchStep1DoneTitle => 'S1 · Ingredients (Passed)';

  @override
  String get kitchStep1TodoTitle => 'S1 · Raw Ingredients';

  @override
  String get kitchStep1Sub => 'Origin, packaging & freshness sensory check';

  @override
  String get kitchTagInspect => 'Inspect';

  @override
  String get kitchTagLocked => 'Locked';

  @override
  String get kitchStep2DoneTitle => 'S2 · Cooking (Passed)';

  @override
  String get kitchStep2TodoTitle => 'S2 · Cooking Process';

  @override
  String get kitchStep2Sub => 'Kitchen & utensil hygiene, raw/cooked separation & temperature';

  @override
  String get kitchTagWaitS1 => 'Wait S1';

  @override
  String get kitchStep3DoneTitle => 'S3 · Portioning (Passed)';

  @override
  String get kitchStep3TodoTitle => 'S3 · Before Serving';

  @override
  String get kitchStep3Sub => 'Cooked dish sensory check, sanitized trays & 24h sample saved';

  @override
  String get kitchTagWaitS2 => 'Wait S2';

  @override
  String kitchSafetyAllergyConflictTitle(Object count) {
    return '$count allergy conflict(s) to resolve before S3';
  }

  @override
  String kitchSafetyAllergyConflictMsg(Object meal) {
    return 'Review the $meal menu and record substitute dishes for allergic children.';
  }

  @override
  String kitchSampleStoredChip(Object time) {
    return 'Stored: $time';
  }

  @override
  String get kitchSampleDisposeBtnReady => 'Dispose after 24h / Manage';

  @override
  String get kitchSampleDisposeBtnLocked => 'Seal / Send to Lab (24h locked)';

  @override
  String get kitchCheckS1Source => 'Valid ingredient origin, invoices & certificates';

  @override
  String get kitchCheckS1Packaging => 'Intact packaging with clear expiration dates';

  @override
  String get kitchCheckS1Sensory => 'Fresh sensory appearance with no off-odors';

  @override
  String get kitchCheckS2Kitchen => 'Clean cooking area with dry floors';

  @override
  String get kitchCheckS2Equipment => 'Utensils, knives & cutting boards properly sanitized';

  @override
  String get kitchCheckS2Staff => 'Kitchen staff wearing full PPE, gloves & aprons';

  @override
  String get kitchCheckS2Separated => 'Strict separation of raw and cooked foods';

  @override
  String get kitchCheckS2Cooking => 'Thorough cooking temperature verified';

  @override
  String get kitchCheckS3Sensory => 'Evenly cooked food with standard color & flavor';

  @override
  String get kitchCheckS3Utensils => 'Serving trays, spoons & bowls clean and sterilized';

  @override
  String get kitchStep1FullTitle => 'Step 1 · Raw Ingredients';

  @override
  String get kitchStep2FullTitle => 'Step 2 · Cooking Process';

  @override
  String get kitchStep3FullTitle => 'Step 3 · Before Serving';

  @override
  String get kitchErrSafetyFailedNoteReq => 'Some items failed; corrective action note is required';

  @override
  String get kitchStep3SampleReqTitle => 'Sample requirement before Step 3';

  @override
  String get kitchStep3SampleReqMsg =>
      'All dishes in this meal\'s menu must have 24h samples saved before confirming Step 3.';

  @override
  String get kitchFieldSafetyNoteOptional => 'Inspection note (optional)';

  @override
  String get kitchFieldSafetyNoteRequired => 'Corrective action note for failed items *';

  @override
  String kitchBtnConfirmStepPass(Object step) {
    return 'Confirm Step $step Passed';
  }

  @override
  String get kitchBtnRecordHeld => 'Place on Hold (Failed)';

  @override
  String get kitchErrSampleFieldsReq => 'Please enter sample code, dish name, and storage fridge.';

  @override
  String get kitchErrSampleMinWeight => 'Solid samples require at least 100 g; liquid samples require at least 150 ml.';

  @override
  String get kitchErrSampleTempRange => 'Sample fridge temperature must be between 2–8°C.';

  @override
  String get kitchCreateSampleTitle => 'Save 24-Hour Food Sample';

  @override
  String get kitchFieldMealRequired => 'Meal *';

  @override
  String get kitchFieldSampleCode => 'Sample code *';

  @override
  String get kitchFieldSampleDishName => 'Sampled dish name *';

  @override
  String get kitchFieldSampleVolume => 'Volume (≥150ml)';

  @override
  String get kitchFieldSampleWeight => 'Weight (≥100g)';

  @override
  String get kitchFieldSampleTemp => 'Temp (2-8°C)';

  @override
  String get kitchFieldSampleFridge => 'Sample fridge *';

  @override
  String get kitchFieldSensoryNote => 'Sensory notes';

  @override
  String get kitchBtnSaveSample24h => 'Save 24h Sample';

  @override
  String get kitchErrSampleIncidentReason => 'Please enter an incident reason when sealing or sending to lab.';

  @override
  String kitchDisposeSampleTitle(Object dishName) {
    return 'Manage Sample · $dishName';
  }

  @override
  String kitchDisposeSampleSub(Object code, Object time) {
    return 'Code $code · Stored at $time';
  }

  @override
  String kitchDisposeSampleLockedBanner(Object remaining) {
    return '$remaining. Normal disposal is locked for 24 hours; only sealing or lab testing is permitted for suspected food safety incidents.';
  }

  @override
  String get kitchSampleOptDisposeNormal => 'Normal disposal (after 24h)';

  @override
  String get kitchSampleOptSeal => 'Seal for inspection';

  @override
  String get kitchSampleOptLab => 'Send for food safety lab test';

  @override
  String get kitchFieldSampleDisposeNote => 'Disposal notes';

  @override
  String get kitchFieldSampleSealReason => 'Incident / sealing reason *';

  @override
  String get kitchBtnConfirmDispose24h => 'Confirm 24h Sample Disposal';

  @override
  String get kitchBtnConfirmUpdateSample => 'Confirm Sample Update';

  @override
  String get kitchStatLots => 'Stock lots';

  @override
  String get kitchStatAlerts => 'Alerts';

  @override
  String get kitchStatIngredients => 'Ingredients';

  @override
  String get kitchPartialInventoryTitle => 'Some stock/food safety data failed to load';

  @override
  String get kitchBtnImportStock => 'Stock In';

  @override
  String get kitchBtnExportFefo => 'FEFO Issue';

  @override
  String get kitchBtnAddIngredient => '+ Ingredient';

  @override
  String get kitchSearchInventoryHint => 'Search ingredients, codes, or suppliers...';

  @override
  String kitchInventoryLotsHeader(Object count) {
    return 'Inventory Stock Lots ($count)';
  }

  @override
  String get kitchInvFilterEmptyTitle => 'No matching ingredients found';

  @override
  String get kitchInvFilterEmptyMsg => 'Try clearing the search query or changing the stock filter.';

  @override
  String get kitchInvEmptyTitle => 'No inventory lots in stock yet';

  @override
  String kitchZeroLotLowStockSub(Object current, Object unit, Object min) {
    return 'Left $current $unit (min $min) · No active lot';
  }

  @override
  String get kitchFilterLowStock => 'Low stock';

  @override
  String get kitchFilterExpiring => 'Expiring soon';

  @override
  String get kitchFilterExpired => 'Expired';

  @override
  String get kitchKitchenHistoryCardTitle => 'Kitchen History';

  @override
  String get kitchKitchenHistoryCardSub =>
      'Browse stock receipts/issues, 3-step inspections, 24h samples & daily reconciliation';

  @override
  String kitchAlertExpiredLots(Object count) {
    return '$count expired lot(s)';
  }

  @override
  String kitchAlertExpiringLots(Object count) {
    return '$count expiring lot(s)';
  }

  @override
  String kitchAlertLowStockCount(Object count) {
    return '$count low-stock item(s)';
  }

  @override
  String kitchAlertLowStockBullet(Object name, Object current, Object unit, Object min) {
    return '• $name: $current $unit left (min $min)';
  }

  @override
  String kitchFefoAlertsTitle(Object count) {
    return 'FEFO Stock Alerts ($count)';
  }

  @override
  String get kitchViewLowStockLabel => 'View low-stock ingredients';

  @override
  String kitchLotBatchExpiry(Object batch, Object expiry) {
    return 'Lot $batch · Exp: $expiry';
  }

  @override
  String kitchLotStockQty(Object qty, Object unit) {
    return 'In stock: $qty $unit';
  }

  @override
  String kitchLotSupplierSuffix(Object supplier) {
    return ' · Supplier: $supplier';
  }

  @override
  String get kitchBtnReturnLot => 'Return to Stock';

  @override
  String get kitchBtnDisposeLot => 'Dispose Lot';

  @override
  String kitchStdUnitColon(Object unit) {
    return 'Std. unit: $unit';
  }

  @override
  String kitchCurrentStockChip(Object qty, Object unit) {
    return 'Current stock: $qty $unit';
  }

  @override
  String kitchMinStockChip(Object qty, Object unit) {
    return 'Alert threshold: $qty $unit';
  }

  @override
  String kitchUnitMismatchDetailMsg(Object count, Object unit) {
    return '$count lot(s) use a different unit than the standard unit ($unit). Total stock above includes matching units only.';
  }

  @override
  String kitchIngredientLotsHeader(Object count) {
    return 'Stock Lots ($count)';
  }

  @override
  String get kitchIngredientNoLotsMsg => 'No stock lots currently on hand (no assumed expiry date shown).';

  @override
  String kitchRecentTxHeader(Object count) {
    return 'Recent Stock Transactions ($count)';
  }

  @override
  String get kitchNoRecentTxMsg => 'No recent transactions for this ingredient.';

  @override
  String kitchLotDetailSub(Object expiry, Object qty, Object unit) {
    return 'Exp: $expiry · Stock: $qty $unit';
  }

  @override
  String kitchUnitPriceChip(Object price) {
    return 'Unit price: $price';
  }

  @override
  String kitchLocationChip(Object location) {
    return 'Location: $location';
  }

  @override
  String kitchUpdatedAtColon(Object time) {
    return 'Updated: $time';
  }

  @override
  String get kitchErrIngredientNameReq => 'Please enter an ingredient name';

  @override
  String get kitchCreateIngredientTitle => 'Add New Ingredient';

  @override
  String get kitchFieldIngredientName => 'Ingredient name *';

  @override
  String get kitchFieldIngredientCat => 'Ingredient category';

  @override
  String get kitchFieldMinStockAlert => 'Low-stock threshold';

  @override
  String get kitchFieldDescSpec => 'Description / specifications';

  @override
  String get kitchBtnSaveIngredient => 'Save Ingredient';

  @override
  String get kitchErrImportInvalid => 'Please select an ingredient, quantity > 0, supplier, and storage location.';

  @override
  String get kitchImportTitle => 'Import Stock';

  @override
  String get kitchFieldIngredientReq => 'Ingredient *';

  @override
  String get kitchFieldImportQty => 'Import quantity *';

  @override
  String kitchExpiryDateColon(Object date) {
    return 'Expiry date: $date';
  }

  @override
  String get kitchFieldSelectSupplier => 'Select existing supplier';

  @override
  String get kitchDropdownEnterSupplierBelow => '— Enter supplier name below —';

  @override
  String get kitchFieldSupplierNameReq => 'Supplier name *';

  @override
  String get kitchFieldStorageLocReq => 'Storage location *';

  @override
  String get kitchFieldBatchOptional => 'Batch number (auto-generated if blank)';

  @override
  String get kitchBtnConfirmImport => 'Confirm Stock In';

  @override
  String get kitchErrExportInvalid => 'Please select an ingredient and issue quantity > 0.';

  @override
  String get kitchExportTitle => 'FEFO Kitchen Issue';

  @override
  String get kitchExportSubtitle =>
      'Automatically deducts from unexpired lots with the earliest expiration dates first.';

  @override
  String get kitchFieldExportIngredient => 'Ingredient to issue *';

  @override
  String kitchExportAvailLine(Object unit, Object qty) {
    return 'Unit: $unit · Available stock: $qty $unit';
  }

  @override
  String get kitchFieldExportQty => 'Issue quantity *';

  @override
  String kitchFieldExportQtyUnit(Object unit) {
    return 'Issue quantity ($unit) *';
  }

  @override
  String get kitchFieldMeal => 'Meal';

  @override
  String get kitchMealGeneralAllDay => 'All-day / General';

  @override
  String get kitchFieldExportReason => 'Issue reason';

  @override
  String get kitchBtnConfirmExportFefo => 'Confirm FEFO Issue';

  @override
  String get kitchErrReturnSourceReq => 'Please select a valid source issue slip for this lot.';

  @override
  String get kitchErrReturnRawSafeReq => 'Only raw, unopened, and food-safe ingredients may be returned.';

  @override
  String get kitchErrReturnQtyPositive => 'Return quantity must be greater than 0.';

  @override
  String kitchReturnLotTitle(Object name) {
    return 'Return to Lot · $name';
  }

  @override
  String kitchReturnLotSub(Object batch, Object qty, Object unit) {
    return 'Lot $batch · Remaining $qty $unit';
  }

  @override
  String kitchReturnNoSourceTx(Object batch) {
    return 'No recent FEFO issue slips found for lot $batch to link this return.';
  }

  @override
  String get kitchFieldSourceExportTx => 'Source issue slip *';

  @override
  String kitchExportTxOption(Object time, Object qty, Object unit) {
    return '$time · Issued $qty $unit';
  }

  @override
  String get kitchFieldReturnQty => 'Return quantity *';

  @override
  String get kitchCheckReturnRawSafe => 'Confirm ingredient is raw, intact, and meets food safety standards';

  @override
  String get kitchFieldReturnReason => 'Return reason';

  @override
  String get kitchBtnConfirmReturn => 'Confirm Return';

  @override
  String kitchDisposeLotConfirmTitle(Object batch) {
    return 'Dispose lot $batch?';
  }

  @override
  String get kitchFieldDisposeReasonReq => 'Reason for expired / spoiled disposal *';

  @override
  String kitchDisposeLotConfirmMsg(Object name, Object qty, Object unit) {
    return '$name · Current stock: $qty $unit';
  }

  @override
  String get kitchBtnConfirmDisposeLot => 'Confirm Disposal';

  @override
  String get kitchHistorySheetTitle => 'Kitchen History (Read-only)';

  @override
  String get kitchHistorySheetSub =>
      'Review stock movements, 3-step inspections, 24h food samples, and daily reconciliations.';

  @override
  String get kitchFilterExportShort => 'Issue';

  @override
  String get kitchFilterReturnShort => 'Return';

  @override
  String get kitchFromDate => 'From date';

  @override
  String kitchFromDateValue(Object date) {
    return 'From $date';
  }

  @override
  String get kitchToDate => 'To date';

  @override
  String kitchToDateValue(Object date) {
    return 'To $date';
  }

  @override
  String get kitchClearDates => 'Clear dates';

  @override
  String get kitchHistoryTxFilterEmptyTitle => 'No stock transactions match this filter';

  @override
  String get kitchHistoryTxFilterEmptyMsg => 'Try clearing the transaction type or date range to see all history.';

  @override
  String get kitchHistoryTxEmptyTitle => 'No stock transactions yet';

  @override
  String get kitchHistoryTxEmptyMsg => 'Imports, FEFO issues, returns, and lot disposals will appear here.';

  @override
  String get kitchHistoryInspEmpty => 'No 3-step inspection history yet';

  @override
  String kitchInspectorColon(Object name) {
    return 'Inspector: $name';
  }

  @override
  String kitchStepShort(Object step) {
    return 'S$step';
  }

  @override
  String kitchStepChipPass(Object code) {
    return '$code: Pass';
  }

  @override
  String kitchStepChipFail(Object code) {
    return '$code: Fail';
  }

  @override
  String kitchStepChipNone(Object code) {
    return '$code: —';
  }

  @override
  String get kitchHistorySampleEmpty => 'No 24h food sample history yet';

  @override
  String kitchByPerson(Object name) {
    return 'By $name';
  }

  @override
  String kitchDisposedAtColon(Object time) {
    return 'Disposed/handled: $time';
  }

  @override
  String get kitchHistoryRecEmpty => 'No reconciliation data for this date';

  @override
  String kitchHistoryRecClosedTitle(Object date) {
    return 'Closed for $date';
  }

  @override
  String kitchAtTimePrefix(Object time) {
    return 'At $time · ';
  }

  @override
  String kitchHistoryRecClosedCounts(Object leftover, Object disposed) {
    return 'Leftover: $leftover · Disposed: $disposed';
  }

  @override
  String kitchKitchenRequestsHeader(Object count) {
    return 'Kitchen Requests ($count)';
  }

  @override
  String get kitchAddRequestAction => '+ New request';

  @override
  String get kitchNoKitchenRequestsMsg => 'No kitchen requests yet.';

  @override
  String kitchProcurementRequestsHeader(Object count) {
    return 'Procurement Requests ($count)';
  }

  @override
  String get kitchAddProcurementAction => '+ New order';

  @override
  String get kitchNoProcurementMsg => 'No centralized procurement requests yet.';

  @override
  String kitchSuppliersHeader(Object count) {
    return 'Suppliers ($count)';
  }

  @override
  String get kitchAddSupplierAction => '+ Add supplier';

  @override
  String get kitchNoSuppliersMsg => 'No suppliers added yet.';

  @override
  String kitchEquipmentsHeader(Object count) {
    return 'Kitchen Equipment ($count)';
  }

  @override
  String get kitchAddEquipmentAction => '+ Add equipment';

  @override
  String get kitchNoEquipmentsMsg => 'No kitchen equipment registered yet.';

  @override
  String kitchResponseColon(Object note) {
    return 'Response: $note';
  }

  @override
  String kitchProcurementEstSub(Object reason, Object cost) {
    return '$reason · Est. $cost';
  }

  @override
  String kitchEquipmentSub(Object category, Object location, Object count) {
    return '$category · $location · $count maintenance log(s)';
  }

  @override
  String get kitchBtnLogMaintenance => 'Log Maintenance';

  @override
  String get kitchErrKitchenReqFields => 'Please fill in request code, title, and item details.';

  @override
  String get kitchCreateKitchenReqTitle => 'Create Kitchen Request';

  @override
  String get kitchFieldRequestCode => 'Request code *';

  @override
  String get kitchFieldRequestTitle => 'Request title *';

  @override
  String get kitchFieldRequestType => 'Request type';

  @override
  String get kitchReqTypeIngredient => 'Ingredient purchase';

  @override
  String get kitchReqTypeEqRepair => 'Equipment repair';

  @override
  String get kitchReqTypeBuyEquipShort => 'Buy equipment';

  @override
  String get kitchReqTypeSpecialDietShort => 'Special diet';

  @override
  String get kitchReqTypeCleaning => 'Cleaning supplies';

  @override
  String get kitchFieldPriority => 'Priority';

  @override
  String get kitchPriorityLow => 'Low';

  @override
  String get kitchPriorityNormal => 'Normal';

  @override
  String get kitchPriorityHigh => 'High';

  @override
  String get kitchPriorityUrgent => 'Urgent';

  @override
  String get kitchFieldItemNameReq => 'Item name *';

  @override
  String get kitchFieldEstCostVnd => 'Est. cost (₫)';

  @override
  String get kitchBtnSendKitchenReq => 'Submit Kitchen Request';

  @override
  String get kitchErrProcurementFields => 'Please enter item name, quantity > 0, and procurement reason.';

  @override
  String get kitchCreateProcurementTitle => 'Centralized Procurement Request';

  @override
  String get kitchFieldCatalogOptional => 'Select from catalog (optional)';

  @override
  String get kitchDropdownManualItem => '— Enter item manually —';

  @override
  String get kitchFieldCategory => 'Category';

  @override
  String get kitchProcCatFood => 'Food';

  @override
  String get kitchProcCatEquip => 'Equipment';

  @override
  String get kitchProcCatOther => 'Other supplies';

  @override
  String get kitchFieldUrgency => 'Urgency';

  @override
  String get kitchUrgencyUrgent => 'Urgent';

  @override
  String get kitchUrgencyCritical => 'Critical';

  @override
  String get kitchFieldProcItemNameReq => 'Product name *';

  @override
  String get kitchFieldProcReasonReq => 'Procurement reason *';

  @override
  String get kitchBtnSendProcurement => 'Submit Procurement Request';

  @override
  String get kitchErrSupplierFields => 'Please enter supplier name, code, and phone number.';

  @override
  String get kitchCreateSupplierTitle => 'Add New Supplier';

  @override
  String get kitchFieldSupplierCodeReq => 'Supplier code *';

  @override
  String get kitchFieldPhoneReq => 'Phone number *';

  @override
  String get kitchFieldContactPerson => 'Contact person';

  @override
  String get kitchFieldAddress => 'Address';

  @override
  String get kitchBtnSaveSupplier => 'Save Supplier';

  @override
  String get kitchErrEquipmentFields => 'Please enter equipment name and code.';

  @override
  String get kitchCreateEquipmentTitle => 'Add Kitchen Equipment';

  @override
  String get kitchFieldEquipNameReq => 'Equipment name *';

  @override
  String get kitchFieldEquipCodeReq => 'Equipment code *';

  @override
  String get kitchFieldEquipCat => 'Equipment category';

  @override
  String get kitchFieldCondition => 'Condition';

  @override
  String get kitchFieldEquipLocation => 'Equipment location';

  @override
  String get kitchBtnSaveEquipment => 'Save Equipment';

  @override
  String get kitchErrMaintDescReq => 'Please describe the maintenance or repair work.';

  @override
  String kitchMaintenanceTitle(Object name) {
    return 'Maintenance · $name';
  }

  @override
  String get kitchFieldMaintDescReq => 'Maintenance / inspection details *';

  @override
  String get kitchFieldCostVnd => 'Cost (₫)';

  @override
  String get kitchFieldTechnician => 'Technician / Vendor';

  @override
  String get kitchFieldConditionAfter => 'Condition after maintenance';

  @override
  String get kitchFieldExtraNote => 'Additional notes';

  @override
  String get kitchBtnSaveMaintenance => 'Save Maintenance Log';

  @override
  String get kitchRecNoteMin5Error =>
      'Please enter an explanation note of at least 5 characters when variances or warnings exist.';

  @override
  String kitchRecWarningsTitle(int count) {
    return 'Reconciliation warnings ($count)';
  }

  @override
  String kitchRecSkippedClassesHint(int count) {
    return 'Skipped $count classes without a published menu today';
  }

  @override
  String kitchAllergyTraysBadge(int count) {
    return '$count allergy substitute trays';
  }

  @override
  String kitchExcludedServingsBadge(int count) {
    return '$count home-meal exemptions';
  }

  @override
  String get leaveRequestsTitle => 'Leave requests';

  @override
  String get leaveRequestsTeacherTitle => 'Class leave requests';

  @override
  String get leaveRequestsNewTitle => 'New leave request';

  @override
  String get leaveRequestsNewAction => 'New request';

  @override
  String get leaveRequestsEmptyTitle => 'No leave requests';

  @override
  String get leaveRequestsEmptyParentMessage => 'Submit a leave request whenever your child needs to be absent.';

  @override
  String get leaveRequestsEmptyTeacherMessage => 'No matching leave requests for this class.';

  @override
  String leaveRequestsForChild(String name) {
    return 'Leave request for $name';
  }

  @override
  String get leaveRequestsStartDate => 'Start date';

  @override
  String get leaveRequestsEndDate => 'End date';

  @override
  String leaveRequestsDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get leaveRequestsReason => 'Reason';

  @override
  String get leaveRequestsReasonError => 'Reason must be 5 to 500 characters';

  @override
  String get leaveRequestsDateOrderError => 'End date must be on or after start date';

  @override
  String get leaveRequestsNoSchoolDayError => 'Selected range must include at least one school day (Mon–Fri)';

  @override
  String get leaveRequestsSubmit => 'Submit leave request';

  @override
  String get leaveRequestsSubmitted => 'Leave request has been submitted.';

  @override
  String leaveRequestsRequester(String name) {
    return 'Submitted by: $name';
  }

  @override
  String get leaveRequestsReviewSection => 'Review note';

  @override
  String leaveRequestsReviewer(String name) {
    return 'Reviewed by: $name';
  }

  @override
  String get leaveRequestsFilterAll => 'All';

  @override
  String get leaveRequestsTeacherReadOnlyHint =>
      'View-only for teachers; leave approvals are handled by school management.';

  @override
  String get leaveRequestsMaxDaysError => 'Leave request cannot exceed 60 school days.';

  @override
  String get leaveRequestsHeroEyebrow => 'Leave requests';

  @override
  String get leaveRequestsHeroTitle => 'Child\'s leave requests';

  @override
  String get leaveRequestsHeroSubtitle => 'Submit before 08:00 so teachers and the kitchen can plan ahead';

  @override
  String get leaveRequestsCutoffTitle => 'Submission & approval cutoff';

  @override
  String get leaveRequestsCutoffMessage =>
      'Requests submitted before 08:00 will update attendance and meal counts as soon as the school approves.';

  @override
  String get leaveRequestsStatTotal => 'Total';

  @override
  String get leaveRequestsSubmittedHeader => 'Submitted requests';

  @override
  String get leaveRequestsEmptyFilterTitle => 'No matching requests';

  @override
  String get leaveRequestsEmptyFilterMessage =>
      'Try another status or clear the filter to view all submitted requests.';

  @override
  String get rdLeaveFilterCancelled => 'Cancelled';

  @override
  String get rdLeaveStatusCancelled => 'Cancelled';

  @override
  String get rdLeaveFilterAllMonths => 'All months';

  @override
  String get rdLeaveCancelBtn => 'Cancel request';

  @override
  String get rdLeaveCancelConfirmTitle => 'Confirm leave cancellation';

  @override
  String rdLeaveCancelConfirmBody(String studentName, String dateRange, String reason) {
    return 'Cancel the leave request for $studentName ($dateRange)?\nReason: $reason';
  }

  @override
  String get rdLeaveCancelSuccess => 'Leave request cancelled.';

  @override
  String get rdLeaveCancelNotOpenYet =>
      'In-app leave cancellation is not enabled by the school yet; please contact the homeroom teacher.';

  @override
  String get rdLeaveCancelNoLongerAllowed =>
      'This leave request has already been processed and can no longer be cancelled.';

  @override
  String rdLeaveTeacherAttStatus(String status) {
    return 'Attendance status: $status';
  }

  @override
  String get rdLeaveTeacherOpenAttBtn => 'Open class attendance';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterUnread => 'Unread';

  @override
  String get notificationsMarkAllRead => 'Read all';

  @override
  String get notificationsAllMarkedRead => 'All notifications marked as read.';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyUnreadTitle => 'All caught up';

  @override
  String get notificationsEmptyMessage => 'New updates from the school and classroom will appear here.';

  @override
  String get notificationsDetailTitle => 'Notification details';

  @override
  String get pushBannerTitle => 'Enable system notifications';

  @override
  String get pushBannerBody =>
      'Receive instant teacher/parent messages and child pickup alerts on your status bar and lock screen.';

  @override
  String get pushBannerAllowAction => 'Allow notifications';

  @override
  String get pushBannerLaterAction => 'Not now';

  @override
  String get pushBannerDeniedTitle => 'System notifications are turned off';

  @override
  String get pushBannerDeniedBody => 'Open device notification settings to re-enable message and pickup alerts.';

  @override
  String get pushOpenSettingsAction => 'Open settings';

  @override
  String get pushGrantedToast => 'System notifications enabled.';

  @override
  String get nutritionTitle => 'Weekly Menu';

  @override
  String nutritionWeekLabel(int week) {
    return 'Week $week';
  }

  @override
  String nutritionDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get nutritionEmptyTitle => 'No menu available';

  @override
  String get nutritionEmptyMessage => 'The school has not published a menu for this class yet.';

  @override
  String get nutritionEmptyDays => 'No daily dish details have been added for this week.';

  @override
  String nutritionCalories(int calories) {
    return '$calories kcal';
  }

  @override
  String get nutritionMealBreakfast => 'Breakfast';

  @override
  String get nutritionMealMorningSnack => 'Morning snack';

  @override
  String get nutritionMealLunch => 'Lunch';

  @override
  String get nutritionMealAfternoonSnack => 'Afternoon snack';

  @override
  String get nutritionMealDinner => 'Dinner';

  @override
  String get nutritionLunchMain => 'Main dish';

  @override
  String get nutritionLunchStirFry => 'Side / stir-fry';

  @override
  String get nutritionLunchSoup => 'Soup';

  @override
  String get nutritionLunchDessert => 'Dessert';

  @override
  String get nutritionDayMonday => 'Monday';

  @override
  String get nutritionDayTuesday => 'Tuesday';

  @override
  String get nutritionDayWednesday => 'Wednesday';

  @override
  String get nutritionDayThursday => 'Thursday';

  @override
  String get nutritionDayFriday => 'Friday';

  @override
  String get nutritionDaySaturday => 'Saturday';

  @override
  String get nutritionDietStandard => 'Standard';

  @override
  String get nutritionDietAllergyAdjusted => 'Allergy adjusted';

  @override
  String get nutritionDietMedical => 'Medical diet';

  @override
  String get nutritionDietCustom => 'Custom';

  @override
  String get nutritionDietaryAlertsTitle => 'Allergies';

  @override
  String nutritionDietaryAlertsCount(int count) {
    return '$count students flagged';
  }

  @override
  String get nutritionDietaryAlertsNone => 'No students with declared allergies or special medical diets.';

  @override
  String get nutritionBlockedAllergens => 'Avoid';

  @override
  String get nutritionMedicalReviewBadge => 'Medical note';

  @override
  String get nutritionSeverityMild => 'Mild';

  @override
  String get nutritionSeverityModerate => 'Moderate';

  @override
  String get nutritionSeveritySevere => 'Severe';

  @override
  String get nutritionSeverityAnaphylaxis => 'Anaphylaxis';

  @override
  String get nutritionStatusPublished => 'Published';

  @override
  String get nutritionStatusDraft => 'Draft';

  @override
  String get nutritionStatusPendingApproval => 'Pending approval';

  @override
  String get nutritionStatusArchived => 'Archived';

  @override
  String get nutritionServingTitle => 'Class meals';

  @override
  String nutritionServingPlanned(int count) {
    return 'Planned: $count servings';
  }

  @override
  String nutritionServingCooked(int count) {
    return 'Cooked: $count servings';
  }

  @override
  String nutritionServingDelivered(int count) {
    return 'Delivered: $count servings';
  }

  @override
  String nutritionServingReceived(int count) {
    return 'Received: $count servings';
  }

  @override
  String get nutritionServingWaitingKitchen => 'Kitchen has not delivered meals to this class today.';

  @override
  String get nutritionServingReadyConfirm => 'Meals delivered — waiting for teacher confirmation.';

  @override
  String get nutritionServingConfirmedBadge => 'Received';

  @override
  String get nutritionServingConfirmAction => 'Confirm receipt';

  @override
  String get nutritionServingCountLabel => 'Actual servings received';

  @override
  String nutritionServingCountInvalid(int max) {
    return 'Enter an integer from 0 to $max delivered servings';
  }

  @override
  String get nutritionServingNoteLabel => 'Note required if counts differ';

  @override
  String get nutritionServingNoteRequired => 'Please enter a reason when received count differs from delivered count';

  @override
  String get nutritionServingConfirmSuccess => 'Meal count confirmed.';

  @override
  String get nutritionServingTodayOnly => 'Meal receipt confirmation is only available for today.';

  @override
  String get nutritionAlertsRefreshErrorTitle => 'Could not refresh allergy alerts';

  @override
  String nutritionAlertsRefreshErrorMessage(String reason) {
    return '$reason — Showing outdated data. Please retry before portioning meals.';
  }

  @override
  String get nutritionAllergyAlertTitle => 'Food allergy alert';

  @override
  String get nutritionSpecialDietTitle => 'Special adjusted diet';

  @override
  String get nutritionAllergyNoteTitle => 'Allergy & meal notes';

  @override
  String nutritionAllergensExcludedMessage(String allergens) {
    return 'The kitchen has recorded excluding: $allergens from your child\'s meals.';
  }

  @override
  String get nutritionSpecialDietMessage => 'The menu has been adjusted for the class\'s dietary and allergy needs.';

  @override
  String get nutritionNewAllergyHint =>
      'If your child develops a new food allergy, please update the Health section or message the teacher.';

  @override
  String get rdNutrAllDays => 'All week';

  @override
  String get rdNutrTodayBadge => 'Today';

  @override
  String get rdNutrDayNoDishes => 'No dishes scheduled for this day.';

  @override
  String get rdNutrMenuUnpublishedTitle => 'Weekly menu not published yet';

  @override
  String get rdNutrMenuUnpublishedSub => 'The school is finalizing and approving this week\'s menu.';

  @override
  String rdNutrChildAllergyChip(String allergens) {
    return 'Child allergy alert: $allergens';
  }

  @override
  String get rdNutrClassDayDetailBtn => 'Class meal & serving details';

  @override
  String rdNutrClassDayDetailTitle(String dayLabel) {
    return 'Class meal details — $dayLabel';
  }

  @override
  String rdNutrPlannedServings(String count) {
    return 'Expected servings: $count';
  }

  @override
  String rdNutrAffectedStudents(String names) {
    return 'Students with allergy alerts: $names';
  }

  @override
  String get rdNutrServingStatusNone => 'Kitchen has not recorded serving delivery for this date yet.';

  @override
  String get rdNutrReceiptPreviewTitle => 'Review meal count';

  @override
  String rdNutrReceiptPreviewBody(String className, String dateLabel, String delivered, String received) {
    return 'Class: $className\nDate: $dateLabel\nDelivered: $delivered\nConfirmed received: $received';
  }

  @override
  String get rdNutrServingHistoryTitle => 'Meal serving history';

  @override
  String get rdNutrServingHistoryEmpty => 'No meal serving history for the selected date.';

  @override
  String rdNutrHistoryCooked(String count) {
    return 'Cooked: $count servings';
  }

  @override
  String rdNutrHistoryDelivered(String count) {
    return 'Delivered: $count servings';
  }

  @override
  String rdNutrHistoryReceived(String count) {
    return 'Class received: $count servings';
  }

  @override
  String nutritionKitchenReplacement(String dish) {
    return 'Kitchen substitute: $dish';
  }

  @override
  String get nutritionBringOwnMealNotice =>
      'Child brings meals from home (excluded from standard school kitchen portions).';

  @override
  String get parentHomeNotificationsTooltip => 'Notifications';

  @override
  String parentHomeUnreadCount(int count) {
    return '$count unread notifications';
  }

  @override
  String get parentHomeAttendanceTitle => 'Today\'s attendance';

  @override
  String parentHomeCheckIn(String time) {
    return 'Check-in: $time';
  }

  @override
  String parentHomeCheckOut(String time) {
    return 'Check-out: $time';
  }

  @override
  String get parentHomeAttendanceEmpty => 'No attendance recorded for today.';

  @override
  String get parentHomeCareTitle => 'Today\'s care report';

  @override
  String get parentHomeCareEmpty => 'No care report published for today yet.';

  @override
  String get parentHomeCareActivities => 'Activities';

  @override
  String get parentHomeCareMeals => 'Meals';

  @override
  String get parentHomeCareSleep => 'Sleep';

  @override
  String get parentHomeCareHealth => 'Health';

  @override
  String get parentHomeCarePrivateNote => 'Private note';

  @override
  String get parentHomeMenuTitle => 'Today\'s menu';

  @override
  String get parentHomeMenuEmpty => 'No menu available for today.';

  @override
  String get parentHomeMenuBreakfast => 'Breakfast';

  @override
  String get parentHomeMenuLunch => 'Lunch';

  @override
  String get parentHomeMenuSnack => 'Snack';

  @override
  String parentHomeMenuCalories(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get parentHomeTuitionTitle => 'Tuition due';

  @override
  String get parentHomeTuitionAllPaid => 'All tuition paid';

  @override
  String get parentHomeTuitionEmpty => 'No tuition invoices yet.';

  @override
  String parentHomeTuitionUnpaidCount(int count) {
    return '$count unpaid invoices';
  }

  @override
  String parentHomeTuitionNearestDue(String date) {
    return 'Nearest due: $date';
  }

  @override
  String get parentHomeAnnouncementsTitle => 'Class announcements';

  @override
  String get parentHomeAnnouncementsEmpty => 'No recent class announcements.';

  @override
  String get parentHomeQuickAccessTitle => 'Quick access';

  @override
  String get parentHomeQuickLeave => 'Leave request';

  @override
  String get parentHomeQuickAttendance => 'Attendance';

  @override
  String get parentHomeQuickCare => 'Care book';

  @override
  String get parentHomeQuickPickups => 'Pickups';

  @override
  String get parentHomeQuickMenu => 'Menu';

  @override
  String get parentHomeQuickTuition => 'Tuition';

  @override
  String get parentHomeQuickHealth => 'Health';

  @override
  String get parentHomeQuickFeedback => 'Feedback';

  @override
  String get parentHomeChatTooltip => 'Messages';

  @override
  String get parentHomeTodayTitle => 'Child\'s day today';

  @override
  String get parentHomeSeeDetail => 'See details';

  @override
  String get parentHomeArrivedLabel => 'Check-in';

  @override
  String get parentHomeMealsShort => 'Meals';

  @override
  String get parentHomeSleepShort => 'Sleep';

  @override
  String get parentHomeActivityShort => 'Activities';

  @override
  String get parentHomeNotYetShort => 'Pending';

  @override
  String get parentHomeExploreBannerLine1 => 'Explore every day';

  @override
  String get parentHomeExploreBannerLine2 => 'together at Kindexa';

  @override
  String get parentHomeUnverifiedBadge => 'Unverified';

  @override
  String get parentHomeUnverifiedAttendanceTitle => 'Attendance status unverified';

  @override
  String get parentHomeUnverifiedAttendanceBody => 'Could not load today\'s attendance — please retry';

  @override
  String get parentHomeUnverifiedCareBody => 'Could not load today\'s care log — please retry';

  @override
  String get parentHomeLoadErrorBadge => 'Load error';

  @override
  String get parentHomeQuickProfile => 'Child profile';

  @override
  String get parentHomeQuickHealthGrowth => 'Health & Growth';

  @override
  String get parentHomeQuickSchoolFeedback => 'School feedback';

  @override
  String get rdParentQuickMessages => 'Messages';

  @override
  String get parentHomeMenuDinner => 'Dinner';

  @override
  String get personalProfileTitle => 'Personal profile';

  @override
  String get personalProfileEditAction => 'Edit profile';

  @override
  String get personalProfileEditTitle => 'Edit profile';

  @override
  String get personalProfileSaveSuccess => 'Personal profile updated.';

  @override
  String get personalProfileSectionBasic => 'Personal information';

  @override
  String get personalProfileSectionFamily => 'Family & emergency contact';

  @override
  String get personalProfileSectionWork => 'Employment & contract';

  @override
  String get personalProfileSectionLegal => 'Legal ID & insurance';

  @override
  String get personalProfileSectionBank => 'Banking and pay';

  @override
  String get personalProfileSectionClasses => 'Assigned classrooms';

  @override
  String get personalProfileSectionChildren => 'Linked children';

  @override
  String get personalProfileFullName => 'Full name';

  @override
  String get personalProfileGender => 'Gender';

  @override
  String get personalProfileGenderMale => 'Male';

  @override
  String get personalProfileGenderFemale => 'Female';

  @override
  String get personalProfileGenderOther => 'Other';

  @override
  String get personalProfileBirthDate => 'Date of birth';

  @override
  String get personalProfileAddress => 'Address';

  @override
  String get personalProfileHometown => 'Hometown';

  @override
  String get personalProfileEthnicity => 'Ethnicity';

  @override
  String get personalProfileIdCard => 'ID card number';

  @override
  String get personalProfileIdCardDate => 'Issue date';

  @override
  String get personalProfileIdCardPlace => 'Issue place';

  @override
  String get personalProfileTaxCode => 'Tax code';

  @override
  String get personalProfileSocialInsurance => 'Social insurance number';

  @override
  String get personalProfileLegalReadOnlyNote =>
      'Legal IDs and qualifications are managed by HR and cannot be edited here.';

  @override
  String get personalProfileMaritalStatus => 'Marital status';

  @override
  String get personalProfileSpouseName => 'Spouse name';

  @override
  String get personalProfileSpousePhone => 'Spouse phone';

  @override
  String get personalProfileChildrenCount => 'Number of children';

  @override
  String get personalProfileEmergencyName => 'Emergency contact';

  @override
  String get personalProfileEmergencyRelation => 'Relationship';

  @override
  String get personalProfileEmergencyPhone => 'Emergency phone';

  @override
  String get personalProfileFamilyNote => 'Family note';

  @override
  String get personalProfileEmployeeCode => 'Employee code';

  @override
  String get personalProfilePosition => 'Position';

  @override
  String get personalProfileDepartment => 'Department';

  @override
  String get personalProfileCampus => 'Campus';

  @override
  String get personalProfileContract => 'Contract';

  @override
  String get personalProfileQualification => 'Qualification';

  @override
  String get personalProfileBankName => 'Bank';

  @override
  String get personalProfileBankAccount => 'Account number';

  @override
  String get personalProfileBankHolder => 'Account holder';

  @override
  String get personalProfileBaseSalary => 'Base salary';

  @override
  String get personalProfileErrorFullName => 'Full name must be between 2 and 120 characters.';

  @override
  String get personalProfileErrorPhone => 'Phone number format is invalid (8–20 characters).';

  @override
  String get personalProfileErrorEmail => 'Email address format is invalid.';

  @override
  String get personalProfileErrorBirthDate => 'Date of birth is invalid or in the future.';

  @override
  String get personalProfileCopyEmployeeCode => 'Copy employee ID';

  @override
  String get pickupsParentTitle => 'Pickup';

  @override
  String get pickupsTeacherTitle => 'Child handover';

  @override
  String get pickupsCreateTitle => 'Register pickup';

  @override
  String get pickupsAuthorizedTitle => 'Authorized pickers';

  @override
  String get pickupsAuthorizedEmpty => 'No authorized pickers are listed in your child\'s profile yet.';

  @override
  String get pickupsAuthorizedGuide =>
      'To add or update authorized pickers, submit a profile change request to the school.';

  @override
  String get pickupsRequestChangePickers => 'Request picker list change';

  @override
  String get pickupsPickersLoadError => 'Could not load authorized pickers';

  @override
  String get pickupsRecordsLoadError => 'Could not load pickup schedules';

  @override
  String get pickupsSectionUpcoming => 'Upcoming';

  @override
  String get pickupsSectionHistory => 'History';

  @override
  String get pickupsUpcomingEmpty => 'No active pickup schedule on the selected date.';

  @override
  String get pickupsHistoryEmpty => 'No handover history or cancelled schedules on the selected date.';

  @override
  String get pickupsRegisterAction => 'Register picker';

  @override
  String get pickupsTomorrow => 'Tomorrow';

  @override
  String get pickupsPickDate => 'Pick date';

  @override
  String get pickupsDateLabel => 'Pickup date';

  @override
  String get pickupsExpectedTimeLabel => 'Expected time (optional)';

  @override
  String get pickupsExpectedTimeHint => 'Select expected time';

  @override
  String get pickupsClearTime => 'Clear time';

  @override
  String get pickupsPickerLabel => 'Picker';

  @override
  String get pickupsSelectPickerPrompt => 'Choose an authorized picker';

  @override
  String get pickupsNoteLabel => 'Note for teacher';

  @override
  String get pickupsSubmitCreate => 'Submit pickup registration';

  @override
  String get pickupsCreateSuccess => 'Pickup registration submitted.';

  @override
  String get pickupsCancelAction => 'Cancel schedule';

  @override
  String get pickupsCancelTitle => 'Cancel pickup schedule?';

  @override
  String get pickupsCancelMessage => 'The school will be notified about this cancellation.';

  @override
  String get pickupsCancelReasonLabel => 'Cancellation reason';

  @override
  String get pickupsCancelSuccess => 'Pickup schedule cancelled.';

  @override
  String get pickupsConfirmedBy => 'Confirmed by';

  @override
  String get pickupsConfirmedAt => 'Handover time';

  @override
  String get pickupsCancellationReason => 'Cancellation reason';

  @override
  String get pickupsSummaryTotal => 'Total';

  @override
  String get pickupsSummaryPresent => 'Present';

  @override
  String get pickupsSummaryDeparted => 'Departed';

  @override
  String get pickupsSummaryWaiting => 'Waiting';

  @override
  String get pickupsFilterWaiting => 'Waiting';

  @override
  String get pickupsFilterUnmarked => 'Unmarked';

  @override
  String get pickupsFilterDeparted => 'Departed';

  @override
  String get pickupsFilterAbsent => 'Absent';

  @override
  String pickupsUnmarkedNotice(int count) {
    return '$count students have not been marked present or absent today — check the \"Unmarked\" tab before handover.';
  }

  @override
  String get pickupsSearchHint => 'Search student name or code';

  @override
  String pickupsScheduledBadge(String name) {
    return 'Scheduled: $name';
  }

  @override
  String pickupsDepartedBy(String name) {
    return 'Picked up by: $name';
  }

  @override
  String get pickupsHandoverAction => 'Handover';

  @override
  String get pickupsHandoverSheetTitle => 'Verify child handover';

  @override
  String get pickupsScheduledOptionLabel => 'Scheduled picker';

  @override
  String get pickupsOtherPickersLabel => 'Pickers on student profile';

  @override
  String get pickupsNoPickerOptions => 'No picker options available on this student\'s profile.';

  @override
  String get pickupsVerifyIdentityLabel => 'I have verified the picker\'s identity';

  @override
  String get pickupsVerifyIdentityHelp => 'Required before confirming child handover.';

  @override
  String get pickupsPhotoComparedLabel => 'Compared picker photo';

  @override
  String get pickupsVehicleComparedLabel => 'Compared vehicle / plate';

  @override
  String pickupsVehicleInfo(String info) {
    return 'Vehicle: $info';
  }

  @override
  String get pickupsRequiredByProfile => 'Required by picker profile';

  @override
  String get pickupsConfirmHandoverButton => 'Confirm handover';

  @override
  String get pickupsHandoverSuccess => 'Child handover confirmed.';

  @override
  String get pickupsAbsentWarningBanner =>
      'This student is marked absent today. Please verify carefully before handing over.';

  @override
  String get pickupsAbsentConfirmTitle => 'Student marked absent today';

  @override
  String pickupsAbsentConfirmMessage(String name) {
    return '$name is marked absent today. Are you sure the child attended class and you want to force handover?';
  }

  @override
  String get pickupsAbsentConfirmAction => 'Confirm exception handover';

  @override
  String get pickupsUndoAction => 'Undo';

  @override
  String get pickupsUndoTitle => 'Undo child handover?';

  @override
  String get pickupsUndoMessage =>
      'A reason is required (e.g. wrong student or wrong picker). Parents will receive a correction notice.';

  @override
  String get pickupsUndoReasonLabel => 'Reason for undo (required)';

  @override
  String get pickupsUndoSuccess => 'Child handover undone.';

  @override
  String get pickupsUnknownOutcomeMessage =>
      'Handover result is unknown due to a connection error. Please reload to verify before trying again.';

  @override
  String get pickupsReloadCheck => 'Reload to check';

  @override
  String get pickupsRosterEmpty => 'No students in this category.';

  @override
  String get pickupsNoChildSelected => 'No child selected to view pickup schedules.';

  @override
  String get pickupsNoClassAssigned => 'You are not assigned to any class.';

  @override
  String get pickupsErrorPickerRequired => 'Please select an authorized picker.';

  @override
  String get pickupsErrorPastDate => 'Pickup date must be today or later.';

  @override
  String get pickupsErrorInvalidTime => 'Expected time must be in HH:mm format.';

  @override
  String get pickupsErrorNoteTooLong => 'Note allows up to 500 characters.';

  @override
  String get pickupsErrorIdentityRequired => 'Please confirm you have verified the picker\'s identity.';

  @override
  String get pickupsErrorUndoReasonRequired => 'Please enter a reason to undo handover.';

  @override
  String get pickupsPickerPhotoLabel => 'Registered picker photo';

  @override
  String get pickupsPickerNoPhoto => 'No registered photo — verify ID card.';

  @override
  String get pickupsPickerPhotoFailed => 'Could not load photo — please verify ID card.';

  @override
  String get pickupsConflictReloaded => 'Handover status changed on another device. Roster refreshed.';

  @override
  String get pickupsUpcomingSection => 'Upcoming pickups (today & tomorrow)';

  @override
  String get pickupsOtpTitle => 'Substitute pickup OTP';

  @override
  String get pickupsOtpSubtitle => 'Send a 6-digit OTP to parents to authorize a substitute picker.';

  @override
  String get pickupsOtpPickerName => 'Substitute picker name';

  @override
  String get pickupsOtpPickerPhone => 'Picker phone';

  @override
  String get pickupsOtpRelationship => 'Relation';

  @override
  String get pickupsOtpIdLast4 => 'Last 4 ID digits';

  @override
  String get pickupsOtpSendAction => 'Send OTP to parent';

  @override
  String pickupsOtpSentHint(String last4, String expiry) {
    return 'OTP sent to parent (phone ending $last4, expires at $expiry). Enter the 6-digit code.';
  }

  @override
  String get pickupsOtpCodeLabel => '6-digit OTP code';

  @override
  String get pickupsOtpVerifyAction => 'Verify OTP';

  @override
  String get pickupsOtpVerifiedSuccess => 'Pickup OTP verified. Select the student to complete handover.';

  @override
  String get pickupsOtpErrorName => 'Please enter a valid substitute picker name.';

  @override
  String get pickupsOtpErrorPhone => 'Substitute picker phone format is invalid (8–20 characters).';

  @override
  String get pickupsOtpErrorIdLast4 => 'Last 4 ID digits must be exactly 4 digits.';

  @override
  String get pickupsOtpErrorCode => 'OTP code must be exactly 6 digits.';

  @override
  String get pickupsOtpChangeStudent => 'Change';

  @override
  String get pickupsOtpSearchEmpty => 'No matching students found.';

  @override
  String get pickupsOtpLoadMore => 'Load more students';

  @override
  String pickupsOtpCountdown(String remaining) {
    return 'Expires in: $remaining';
  }

  @override
  String get pickupsOtpExpired => 'OTP code has expired. Please go back and request a new code.';

  @override
  String get pickupsOtpHandoverSeparationNotice =>
      'OTP only creates a scheduled pickup; confirm handover on the class roster.';

  @override
  String get pickupsOtpUnknownOutcome =>
      'OTP request or verification result is unknown due to a connection error. Confirm with the parent or reload the roster before retrying.';

  @override
  String get pickupsStatAtSchool => 'At school';

  @override
  String get pickupsStatHandedOver => 'Handed over';

  @override
  String get pickupsStatSubstitute => 'Scheduled';

  @override
  String get pickupsSafetyReloadTitle => 'Please recheck the handover roster';

  @override
  String get pickupsSafetyVerifyTitle => 'Verify identity before handover';

  @override
  String get pickupsSafetyVerifyMessage => 'Check the picker in person, profile photo, or substitute pickup OTP code.';

  @override
  String get pickupsReviewTitle => 'Review pickup registration';

  @override
  String get pickupsReviewSubtitle =>
      'Please confirm the child, picker, and date/time before submitting to the school.';

  @override
  String get pickupsReviewStudentLabel => 'Student';

  @override
  String get pickupsReviewPhoneLabel => 'Phone';

  @override
  String get pickupsReviewTimeUnspecified => 'Not specified';

  @override
  String get rdPickupSchoolVerified => 'School verified';

  @override
  String get rdPickupNewPickerHint => 'Picker not in the authorized list?';

  @override
  String get rdPickupNewPickerBtn => 'Request to add a new authorized picker';

  @override
  String rdPickupStudentHeader(String studentName) {
    return 'Student: $studentName';
  }

  @override
  String get rdPickupVerifyOtpBtn => 'Verify pickup OTP';

  @override
  String get rdPickupPastDateReadOnly =>
      'Viewing historical pickup roster — handover/undo is only available for today.';

  @override
  String get prinClearFilters => 'Clear Filters';

  @override
  String get prinFilterAll => 'All';

  @override
  String get prinViewDetails => 'View Details';

  @override
  String get prinRoleSchoolBoard => 'School Board';

  @override
  String get prinSelfCreatedTag => 'Self-created';

  @override
  String get prinApproveRequest => 'Approve Request';

  @override
  String get prinResponseNoteLabel => 'Response note';

  @override
  String get prinRespondParentTitle => 'Reply to Parent';

  @override
  String get prinResponseContentMin3 => 'Response content (minimum 3 characters) *';

  @override
  String get prinSendResponse => 'Send Reply';

  @override
  String get prinRejectReasonRequired => 'Rejection reason *';

  @override
  String get prinRejectReasonMin5 => 'Rejection reason (minimum 5 characters) *';

  @override
  String get prinRejectNoteRequired => 'Rejection note *';

  @override
  String get prinReturnReasonRequired => 'Return reason *';

  @override
  String get prinResolutionNoteRequiredLabel => 'Resolution notes *';

  @override
  String get prinStatusClosed => 'Closed';

  @override
  String get prinStatusInProgress => 'In Progress';

  @override
  String prinDaysCount(Object days) {
    return '$days days';
  }

  @override
  String prinRecordsCount(int count) {
    return '$count items';
  }

  @override
  String get prinFieldReason => 'Reason';

  @override
  String get prinFieldCreatedAt => 'Created At';

  @override
  String get prinFieldNeededBy => 'Needed By';

  @override
  String get prinFieldReviewNote => 'Review Note';

  @override
  String get prinFieldDepartment => 'Department';

  @override
  String get prinFieldTotalEstimate => 'Total Estimate';

  @override
  String prinChildInClass(String studentName, String className) {
    return '$studentName ($className)';
  }

  @override
  String prinWeekAndClass(int week, String className) {
    return 'Week $week · $className';
  }

  @override
  String prinClassPeriodSubtitle(String className, String period) {
    return '$className · Period $period';
  }

  @override
  String prinClassParentSubtitle(String className, String parent) {
    return '$className · Parent: $parent';
  }

  @override
  String prinCreatedByLabel(String name) {
    return 'Submitted by: $name';
  }

  @override
  String get prinVpApprovalsBarTitle => 'Academic Approvals';

  @override
  String get prinApprovalsBarTitle => 'Approval Center';

  @override
  String get prinDecisionHistoryBtn => 'Decision History';

  @override
  String get prinVpApprovalsEyebrow => 'VICE PRINCIPAL · ACADEMICS';

  @override
  String get prinApprovalsEyebrow => 'LEADERSHIP · APPROVALS';

  @override
  String get prinVpApprovalsTitle => 'Academic & Boarding Approvals';

  @override
  String get prinApprovalsTitle => 'School-wide Approvals';

  @override
  String get prinVpApprovalsSubtitle => 'Approve weekly menus, leave requests, and parent profile updates.';

  @override
  String get prinApprovalsSubtitle =>
      'Confirm payrolls, operating expenses, tuition refunds, HR, and kitchen requests.';

  @override
  String get prinTabMenus => 'Menus';

  @override
  String get prinTabLeaves => 'Leaves';

  @override
  String get prinTabParentsStudents => 'Parents & Students';

  @override
  String get prinTabFinance => 'Finance';

  @override
  String get prinTabHr => 'HR';

  @override
  String get prinTabKitchenProcurement => 'Kitchen & Buy';

  @override
  String get prinApprovalsSearchHint => 'Search by staff, student, class, or keyword...';

  @override
  String get prinResolveEmergencyTitle => 'End emergency mode?';

  @override
  String get prinResolveEmergencyMessage =>
      'Confirm the school gate situation is safe to turn off the emergency alert.';

  @override
  String get prinResolveEmergencyReasonTitle => 'Emergency resolution summary';

  @override
  String get prinConfirmEndEmergency => 'Confirm End';

  @override
  String get prinVpWorkspaceSubtitle => 'Vice Principal Workspace — Academics & Boarding';

  @override
  String get prinSystemNotifications => 'System Notifications';

  @override
  String get prinSendInternalDirective => 'Send Internal Directive';

  @override
  String get prinVpHomeEyebrow => 'LEADERSHIP · VICE PRINCIPAL';

  @override
  String get prinHomeEyebrow => 'LEADERSHIP · PRINCIPAL';

  @override
  String get prinVpHomeTitle => 'Academics & Boarding';

  @override
  String get prinHomeTitle => 'Executive Overview';

  @override
  String get prinHomePartialSummaryError => 'Could not load complete overview metrics';

  @override
  String get prinQuickActionsHeader => 'Quick Management Actions';

  @override
  String get prinApproveStudentLeaveTitle => 'Approve student leave request?';

  @override
  String get prinRejectStudentLeaveTitle => 'Reject student leave request';

  @override
  String get prinApproveProfileChangeTitle => 'Approve student profile update?';

  @override
  String prinApplyProfileInfoConfirm(String studentName) {
    return 'Apply the updated information for $studentName?';
  }

  @override
  String get prinRejectProfileChangeTitle => 'Reject profile update';

  @override
  String get prinCloseIncidentTitle => 'Close security incident';

  @override
  String get prinIncidentResolutionRequired => 'Incident resolution outcome *';

  @override
  String get prinConfirmClose => 'Confirm Close';

  @override
  String get prinEndEmergencyTitle => 'End emergency mode';

  @override
  String get prinEndEmergencyBtn => 'End Emergency';

  @override
  String get prinCreateClassBtn => 'New Class';

  @override
  String get prinOpsBarTitle => 'School Operations';

  @override
  String get prinOpsEyebrow => 'LEADERSHIP · OPERATIONS';

  @override
  String get prinOpsTitle => 'Classes, Parents & Gate';

  @override
  String get prinOpsSubtitle => 'Manage classrooms, class transfers, parent feedback, and gate security monitoring.';

  @override
  String get prinOpsTabClasses => 'Classes';

  @override
  String get prinOpsTabParents => 'Parents';

  @override
  String get prinOpsTabSecurity => 'Security';

  @override
  String get prinStatClassrooms => 'Classes';

  @override
  String get prinStatStudents => 'Students';

  @override
  String get prinStatNoHomeroom => 'No Homeroom';

  @override
  String get prinStatStudentLeaves => 'Student Leaves';

  @override
  String get prinStatParentFeedback => 'Parent Feedback';

  @override
  String get prinStatProfileChanges => 'Profile Edits';

  @override
  String get prinStatGateArrived => 'Checked In';

  @override
  String get prinStatVisitorsInside => 'Visitors';

  @override
  String get prinStatOpenIncidents => 'Open Incidents';

  @override
  String get prinReportTabQuality => 'Quality';

  @override
  String get prinReportTabAbsence => 'Absences';

  @override
  String get prinReportTabServings => 'Meals';

  @override
  String get prinReportTabSecurityHr => 'Security & HR';

  @override
  String get prinVpReportsBarTitle => 'Academic Reports';

  @override
  String get prinReportsBarTitle => 'Executive Reports';

  @override
  String get prinSavedReportsTooltip => 'Saved Reports';

  @override
  String get prinVpReportsEyebrow => 'VICE PRINCIPAL · REPORTS';

  @override
  String get prinReportsEyebrow => 'LEADERSHIP · REPORTS';

  @override
  String get prinVpReportsTitle => 'Academic & Meal Reports';

  @override
  String get prinReportsTitle => 'School-wide Executive Reports';

  @override
  String get prinVpReportsSubtitle => 'Track classroom quality, student absences, and daily meal plans.';

  @override
  String get prinReportsSubtitle =>
      'Income & expenses, classroom quality, absences, meals, gate security, and HR audit.';

  @override
  String get prinSavedReportsBtn => 'Saved';

  @override
  String prinMealDateChip(String date) {
    return 'Meal date: $date';
  }

  @override
  String get prinReportsPartialError => 'Some report data failed to load';

  @override
  String get prinConfirmPayrollTitle => 'Confirm payroll?';

  @override
  String prinConfirmPayrollMessage(String employeeName, int month, int year) {
    return 'Confirm finalizing payroll for $employeeName for $month/$year.';
  }

  @override
  String get prinConfirmApprove => 'Confirm Approval';

  @override
  String get prinReopenPayrollTitle => 'Reopen payslip';

  @override
  String get prinReopenReasonMin10 => 'Reopen reason (minimum 10 characters) *';

  @override
  String get prinReopenPayslipBtn => 'Reopen Payslip';

  @override
  String get prinApproveExpenseTitle => 'Approve expense request?';

  @override
  String prinApproveExpenseMessage(String payee) {
    return 'Approve expense for $payee?';
  }

  @override
  String get prinRejectExpenseTitle => 'Reject expense request';

  @override
  String get prinApproveRefundTitle => 'Approve tuition refund?';

  @override
  String prinApproveRefundMessage(String studentName) {
    return 'Confirm approving tuition refund for $studentName?';
  }

  @override
  String get prinRejectRefundTitle => 'Reject tuition refund';

  @override
  String get prinApproveStaffLeaveTitle => 'Approve leave request?';

  @override
  String prinApproveStaffLeaveMessage(Object days, String employeeName) {
    return 'Approve $days-day leave request for $employeeName?';
  }

  @override
  String get prinRejectStaffLeaveTitle => 'Reject leave request';

  @override
  String get prinApproveCorrectionTitle => 'Approve attendance adjustment?';

  @override
  String prinApproveCorrectionMessage(String employeeName, String time) {
    return 'Approve request for $employeeName at $time?';
  }

  @override
  String get prinRejectCorrectionTitle => 'Reject attendance adjustment';

  @override
  String get prinApproveMenuTitle => 'Approve & publish menu?';

  @override
  String prinApproveMenuMessage(int week, String className) {
    return 'Publish week $week menu for $className?';
  }

  @override
  String get prinReturnMenuTitle => 'Return menu for revision';

  @override
  String get prinApproveKitchenReqTitle => 'Approve kitchen request?';

  @override
  String get prinRejectKitchenReqTitle => 'Reject kitchen request';

  @override
  String get prinApproveProcurementTitle => 'Approve procurement request?';

  @override
  String get prinRejectProcurementTitle => 'Reject procurement request';

  @override
  String get prinRespondFeedbackDialogTitle => 'Reply to Parent Feedback';

  @override
  String get prinApproveChildProfileTitle => 'Approve child profile update?';

  @override
  String prinApplyChangesForChild(String studentName) {
    return 'Apply changes for $studentName?';
  }

  @override
  String get prinRejectProfileReqTitle => 'Reject profile change request';

  @override
  String get prinClosePeriodTitle => 'Close & lock accounting period';

  @override
  String get prinReopenPeriodTitle => 'Reopen accounting period';

  @override
  String get prinClosePeriodAlertTitle => 'Financial period closing';

  @override
  String get prinReopenPeriodAlertTitle => 'Reopening closed period';

  @override
  String get prinClosePeriodAlertMsg =>
      'Once closed, accounting cannot record new transactions, adjust invoices, or reconcile entries for this month.';

  @override
  String get prinReopenPeriodAlertMsg =>
      'Reopening allows modifying locked records and will be logged in the audit trail.';

  @override
  String get prinPeriodReasonMin10 => 'Basis / reason (minimum 10 characters) *';

  @override
  String get prinClosePeriodReasonHint => 'e.g. Completed cash reconciliation and finalized monthly payroll';

  @override
  String get prinReopenPeriodReasonHint => 'e.g. Reopening to adjust discrepant invoice';

  @override
  String get prinSlideReadyHint => 'Reason complete — slide right to confirm and submit.';

  @override
  String prinSlideNeedMoreChars(int remaining) {
    return 'Enter $remaining more characters to unlock the confirmation slider.';
  }

  @override
  String get prinSlideToClosePeriod => 'Slide to close & lock period';

  @override
  String get prinSlideToReopenPeriod => 'Slide to reopen period';

  @override
  String get prinPeriodClosedConfirmed => 'Period closing confirmed';

  @override
  String get prinPeriodReopenedConfirmed => 'Period reopening confirmed';

  @override
  String prinExpenseCardSubtitle(String requester, String category) {
    return 'Submitted by: $requester · Category: $category';
  }

  @override
  String get prinNoSelfApproveProposal => 'Submitters cannot approve their own proposal.';

  @override
  String prinRefundCardSubtitle(String period, String requester) {
    return 'Period $period · Requested by: $requester';
  }

  @override
  String prinRefundHighlight(String amount, String reason) {
    return 'Refund $amount — $reason';
  }

  @override
  String get prinApproveRefundBtn => 'Approve Refund';

  @override
  String get prinNoSelfApproveRequest => 'Submitters cannot approve their own request.';

  @override
  String prinMonthlyPayrollHeader(int count) {
    return 'Monthly Payroll ($count)';
  }

  @override
  String get prinShowSalaryShort => 'Show Salary';

  @override
  String get prinHideSalaryShort => 'Hide Salary';

  @override
  String get prinEmptyPayrollQueue => 'No payrolls awaiting confirmation or reopening this month.';

  @override
  String prinOperatingExpenseHeader(int count) {
    return 'Operating Expense Requests ($count)';
  }

  @override
  String get prinEmptyExpenseQueue => 'No pending operating expense requests.';

  @override
  String prinRefundRequestHeader(int count) {
    return 'Tuition Refund Requests ($count)';
  }

  @override
  String get prinEmptyRefundQueue => 'No pending tuition refund requests.';

  @override
  String prinAccountingPeriodLabel(String period) {
    return 'Accounting Period $period';
  }

  @override
  String prinPeriodLastUpdated(String actor, int revision) {
    return 'Last updated by: $actor · Revision $revision';
  }

  @override
  String get prinPeriodClosedChip => 'Closed';

  @override
  String get prinPeriodOpenChip => 'Open';

  @override
  String get prinSourceChangedTitle => 'Source Data Changed';

  @override
  String get prinSourceChangedMessage =>
      'Records were updated after the last period close. Please reconcile before closing again.';

  @override
  String get prinCloseMonthPeriodBtn => 'Close & Lock Period';

  @override
  String prinPayrollWorkdaysSubtitle(String department, Object actual, int standard) {
    return '$department · Workdays $actual/$standard';
  }

  @override
  String prinNetSalaryHighlight(String amount) {
    return 'Net Salary: $amount';
  }

  @override
  String get prinApprovePayrollBtn => 'Approve Payroll';

  @override
  String get prinNoSelfApprovePayrollShort => 'You cannot approve your own payslip.';

  @override
  String prinStaffLeaveHeader(int count) {
    return 'Staff Leave Requests ($count)';
  }

  @override
  String get prinEmptyStaffLeaveQueue => 'No pending staff leave requests.';

  @override
  String prinLeaveDateRangeDays(String start, String end, Object days) {
    return '$start → $end · $days days';
  }

  @override
  String get prinApproveLeaveBtn => 'Approve Leave';

  @override
  String prinCorrectionHeader(int count) {
    return 'Attendance Adjustments ($count)';
  }

  @override
  String get prinEmptyCorrectionQueue => 'No pending attendance adjustments.';

  @override
  String prinCorrectionSubtitle(String type, String date, String time) {
    return '$type · $date at $time';
  }

  @override
  String get prinNoSelfApproveOwnSlip => 'You cannot approve your own submission.';

  @override
  String prinPendingMenusHeader(int count) {
    return 'Pending Weekly Menus ($count)';
  }

  @override
  String get prinEmptyMenusQueue => 'No weekly menus pending approval.';

  @override
  String prinKitchenRequestsHeader(int count) {
    return 'Kitchen Requests ($count)';
  }

  @override
  String get prinEmptyKitchenRequestsQueue => 'No pending kitchen requests.';

  @override
  String prinKitchenReqSubtitle(String requester, int count) {
    return 'Kitchen: $requester · $count items';
  }

  @override
  String prinEstimatedCostHighlight(String amount) {
    return 'Estimate: $amount';
  }

  @override
  String get prinApproveProposalBtn => 'Approve Request';

  @override
  String prinProcurementHeader(int count) {
    return 'Procurement Requests ($count)';
  }

  @override
  String get prinEmptyProcurementQueue => 'No pending procurement requests.';

  @override
  String prinDeptItemCountSubtitle(String department, int count) {
    return '$department · $count items';
  }

  @override
  String get prinApproveProcurementBtn => 'Approve Purchase';

  @override
  String get prinViewWeeklyMenu => 'View Weekly Menu';

  @override
  String prinMenuDateCreatorSubtitle(String start, String end, String creator) {
    return '$start → $end · Created by: $creator';
  }

  @override
  String prinMenuAllergyWarningText(int count) {
    return '$count allergy warnings require review before publishing.';
  }

  @override
  String prinMenuReadyPublishText(String year) {
    return 'School year $year menu is ready to publish to parents.';
  }

  @override
  String get prinApproveAndPublish => 'Publish';

  @override
  String get prinReturnForEdit => 'Return';

  @override
  String prinAllergyCountChip(int count) {
    return '$count allergies';
  }

  @override
  String get prinReadyChip => 'Ready';

  @override
  String get prinNoSelfApproveMenu => 'Menu creators cannot approve their own menu.';

  @override
  String get prinStudentLeaveHeader => 'Student Leave Requests';

  @override
  String get prinEmptyStudentLeaveQueue => 'No pending student leave requests.';

  @override
  String prinStudentLeaveSubtitle(String start, String end, String parent) {
    return '$start → $end · Parent: $parent';
  }

  @override
  String prinParentFeedbackHeader(int count) {
    return 'Parent Feedback ($count)';
  }

  @override
  String get prinEmptyParentFeedbackQueue => 'No parent feedback awaiting reply.';

  @override
  String prinFeedbackCardSubtitle(String student, String className, String parent) {
    return '$student ($className) · Parent: $parent';
  }

  @override
  String prinSchoolResponsePrefix(String response) {
    return 'School reply: $response';
  }

  @override
  String get prinUpdateResponseBtn => 'Update Reply';

  @override
  String prinProfileChangeHeader(int count) {
    return 'Student Profile Updates ($count)';
  }

  @override
  String get prinEmptyProfileChangeQueue => 'No pending student profile update requests.';

  @override
  String prinParentLabel(String parent) {
    return 'Parent: $parent';
  }

  @override
  String get prinApproveUpdateBtn => 'Approve Update';

  @override
  String prinRequestedFieldsPrefix(String fields) {
    return 'Requested fields: $fields';
  }

  @override
  String get prinProfileInfoFallback => 'Profile information';

  @override
  String prinDetailPayrollTitle(String name) {
    return 'Payslip · $name';
  }

  @override
  String prinDetailPayrollSubtitle(String code, int month, int year) {
    return 'Staff ID: $code · Period $month/$year';
  }

  @override
  String get prinNoDepartment => 'Unassigned department';

  @override
  String get prinFieldPayrollRole => 'Payroll Role';

  @override
  String get prinFieldActualWorkdays => 'Actual Workdays';

  @override
  String prinWorkdaysRatioValue(Object actual, int standard) {
    return '$actual/$standard days';
  }

  @override
  String get prinFieldCurrentStatus => 'Current Status';

  @override
  String get prinNoSelfApproveOwnPayroll => 'You cannot approve your own payslip.';

  @override
  String get prinConfirmPayrollApprovalBtn => 'Confirm Payroll';

  @override
  String prinDetailExpenseTitle(String payee) {
    return 'Expense · $payee';
  }

  @override
  String get prinFieldExpenseCategory => 'Expense Category';

  @override
  String get prinFieldRequestedAmount => 'Requested Amount';

  @override
  String get prinFieldExpenseDesc => 'Description';

  @override
  String get prinFieldCreatedDate => 'Submitted Date';

  @override
  String prinDetailRefundTitle(String student) {
    return 'Tuition Refund · $student';
  }

  @override
  String get prinFieldRefundAmount => 'Refund Amount';

  @override
  String get prinFieldRefundReason => 'Refund Reason';

  @override
  String get prinFieldRequester => 'Requested By';

  @override
  String get prinFieldInvoiceCode => 'Invoice ID';

  @override
  String prinDetailStaffLeaveTitle(String name) {
    return 'Leave Request · $name';
  }

  @override
  String get prinFieldLeaveDuration => 'Leave Period';

  @override
  String get prinFieldLeaveDays => 'Total Days';

  @override
  String prinDetailCorrectionTitle(String name) {
    return 'Attendance Adjustment · $name';
  }

  @override
  String prinVersionLabel(int version) {
    return 'Version v$version';
  }

  @override
  String get prinFieldWorkDate => 'Work Date';

  @override
  String get prinFieldRequestedTime => 'Requested Time';

  @override
  String get prinFieldAdjustmentReason => 'Adjustment Reason';

  @override
  String get prinNoSelfApproveOwnCorrection => 'You cannot approve your own attendance adjustment.';

  @override
  String get prinFieldRequestType => 'Request Type';

  @override
  String get prinFieldProcurementReason => 'Purchase Reason';

  @override
  String prinDetailStudentLeaveTitle(String student) {
    return 'Student Leave · $student';
  }

  @override
  String prinDetailProfileChangeTitle(String student) {
    return 'Profile Update · $student';
  }

  @override
  String get prinFieldSubmittedAt => 'Submitted At';

  @override
  String get prinRequestedUpdateFallback => 'Update requested';

  @override
  String get prinFieldGrossSalary => 'Gross Salary';

  @override
  String get prinFieldNetSalary => 'Net Salary';

  @override
  String get prinShowSalaryAmount => 'Show Salary';

  @override
  String get prinHideSalaryAmount => 'Hide Salary';

  @override
  String prinProfileChangesSectionHeader(int count) {
    return 'Requested Changes ($count)';
  }

  @override
  String prinLineItemsSectionHeader(int count) {
    return 'Line Items ($count)';
  }

  @override
  String get prinApprovalQueueHeader => 'Pending Approval Queue';

  @override
  String get prinApprovalQueueLoadError => 'Could not load approval queue';

  @override
  String get prinApprovalQueueEmpty => 'No pending items require approval.';

  @override
  String get prinTodayPriorityAlertsHeader => 'Today\'s Priority Alerts';

  @override
  String get prinOperationalAlertsLoadError => 'Could not load operational alerts';

  @override
  String get prinNoOperationalAlerts => 'No operational alerts recorded.';

  @override
  String prinChipMissingTeachers(int count) {
    return 'Teacher shortage: $count';
  }

  @override
  String prinChipSecurityIncidents(int count) {
    return 'Security incidents: $count';
  }

  @override
  String prinChipMealDiscrepancies(int count) {
    return 'Meal discrepancies: $count';
  }

  @override
  String prinChipWaitingPickup(int count) {
    return 'Waiting pickup: $count';
  }

  @override
  String get prinViewAlertDetails => 'View alert details';

  @override
  String get prinQueuePayroll => 'Pending Payrolls';

  @override
  String get prinQueueOperatingExpenses => 'Pending Operating Expenses';

  @override
  String get prinQueueRefunds => 'Pending Tuition Refunds';

  @override
  String get prinQueueStaffLeaves => 'Staff Leave Requests';

  @override
  String get prinQueueProfileChanges => 'Student Profile Updates';

  @override
  String get prinQueueParentFeedback => 'Parent Feedback';

  @override
  String prinOverdueDaysShort(int days) {
    return '${days}d late';
  }

  @override
  String get prinNoMatchingRecordsTitle => 'No matching records found';

  @override
  String get prinNoMatchingRecordsMsg => 'Try another keyword or clear the active search filter.';

  @override
  String get prinRecoveryConflictTitle => 'Record changed on the server';

  @override
  String get prinRecoveryConflictMessage =>
      'This approval or accounting period was updated from another session. Reload to see the latest status.';

  @override
  String get prinReloadStatus => 'Reload Status';

  @override
  String get prinRecoveryUnknownTitle => 'Approval outcome uncertain';

  @override
  String prinRecoveryUnknownWithDetail(String detail) {
    return '$detail Please reload the status before retrying to avoid duplicate approvals.';
  }

  @override
  String get prinRecoveryUnknownMessage =>
      'The connection was interrupted or timed out. The server may have already processed your request — please reload before retrying.';

  @override
  String get prinFilterPayroll => 'Payroll';

  @override
  String get prinFilterExpense => 'Expenses';

  @override
  String get prinFilterRefund => 'Refunds';

  @override
  String get prinFilterTimekeeping => 'Attendance';

  @override
  String get prinStatTotalPending => 'Total Pending';

  @override
  String get prinFilterKitchenReq => 'Kitchen Req';

  @override
  String get prinFilterProcurement => 'Procurement';

  @override
  String get prinFilterHasAllergy => 'Has Allergies';

  @override
  String get prinFilterTeachers => 'Teachers';

  @override
  String get prinFilterFeedback => 'Feedback';

  @override
  String get prinFilterUrgentAllergy => 'Urgent / Allergy';

  @override
  String get prinBackToSentList => 'Back to sent list';

  @override
  String get prinNoReceiptData => 'No read receipt data yet.';

  @override
  String get prinReadLabel => 'Read';

  @override
  String get prinReadRateLabel => 'Read Rate';

  @override
  String prinRecipientsListHeader(int count) {
    return 'Recipients ($count)';
  }

  @override
  String get prinNoRecipientsForNotice => 'No recipients for this announcement.';

  @override
  String prinRoleReadAt(String role, String time) {
    return '$role · Read at $time';
  }

  @override
  String get prinNoDirectivesSentTitle => 'No directives sent yet';

  @override
  String get prinNoDirectivesSentMsg => 'School-wide directives you publish will appear here.';

  @override
  String prinRecipientCount(int count) {
    return '$count recipients';
  }

  @override
  String get prinDirCatDirective => 'Directive';

  @override
  String get prinDirCatGeneral => 'General Notice';

  @override
  String get prinDirCatMeeting => 'Meeting';

  @override
  String get prinPriorityNormal => 'Normal';

  @override
  String get prinPriorityImportant => 'Important';

  @override
  String get prinPriorityUrgent => 'Urgent';

  @override
  String get prinRoleKitchen => 'Kitchen / Nutrition';

  @override
  String get prinRoleAccountant => 'Accountant';

  @override
  String get prinRoleGuard => 'Security';

  @override
  String get prinDirErrMissingTitleMsg => 'Please enter both a title and directive message.';

  @override
  String get prinDirErrNoRoles => 'Please select at least one recipient department.';

  @override
  String get prinDirErrMissingMeetingTime => 'Please select both the meeting date and time.';

  @override
  String get prinDirErrMeetingPast => 'The meeting time must be in the future.';

  @override
  String prinDirConfirmMeetingLine(String time) {
    return '\nMeeting time: $time';
  }

  @override
  String get prinDirConfirmTitle => 'Confirm publishing announcement?';

  @override
  String prinDirConfirmMessage(String category, String priority, int count, String roles, String meetingLine) {
    return 'Type: $category · Priority: $priority\nRecipients ($count departments): $roles.$meetingLine\n\nThis announcement will be sent immediately to all staff in the selected departments.';
  }

  @override
  String get prinConfirmSendBtn => 'Confirm Send';

  @override
  String get prinDirSheetTitle => 'Internal Notice / Directive';

  @override
  String get prinDirTabCompose => 'Compose';

  @override
  String get prinDirTabSent => 'Sent';

  @override
  String get prinSelectMeetingDate => 'Select date *';

  @override
  String get prinSelectMeetingTime => 'Select time *';

  @override
  String get prinNoticeTypeLabel => 'Announcement Type';

  @override
  String get prinPriorityLevelLabel => 'Priority Level';

  @override
  String prinRecipientDeptsLabel(int count) {
    return 'Recipient Departments ($count)';
  }

  @override
  String get prinMeetingTimeRequiredLabel => 'Meeting schedule (required)';

  @override
  String get prinTitleRequiredLabel => 'Title *';

  @override
  String get prinDirectiveContentRequired => 'Directive content *';

  @override
  String get prinLocationOptionalLabel => 'Location (optional)';

  @override
  String get prinContinueAndConfirmSend => 'Continue & Confirm Send';

  @override
  String prinClassListHeader(int count) {
    return 'Classrooms ($count)';
  }

  @override
  String get prinEmptyClassList => 'No active classrooms yet.';

  @override
  String prinAgeYears(String range) {
    return '$range yrs';
  }

  @override
  String prinClassRowSubtitle(String ageGroup, String schoolYear, String teacher) {
    return '$ageGroup · $schoolYear · Homeroom: $teacher';
  }

  @override
  String get prinUnassignedLabel => 'Unassigned';

  @override
  String prinRatioChildren(int current, int max) {
    return '$current/$max children';
  }

  @override
  String get prinAssignHomeroomBtn => 'Assign Homeroom';

  @override
  String get prinChangeHomeroomBtn => 'Change Homeroom';

  @override
  String prinStudentListHeader(int count) {
    return 'Students ($count)';
  }

  @override
  String get prinStudentSearchHint => 'Search by student name or code...';

  @override
  String get prinAllClassesChip => 'All Classes';

  @override
  String get prinNoMatchingStudentsTitle => 'No matching students found';

  @override
  String get prinNoMatchingStudentsMsg =>
      'Try switching classrooms or clearing your search query to view all students.';

  @override
  String get prinEmptyStudentList => 'No students in this list yet.';

  @override
  String get prinUnassignedClassLabel => 'Unassigned class';

  @override
  String get prinChangeStatusBtn => 'Change Status';

  @override
  String get prinTransferClassBtn => 'Transfer Class';

  @override
  String get prinStudentStatusEnrolled => 'Enrolled';

  @override
  String get prinStudentStatusTempAbsent => 'On Hold';

  @override
  String get prinStudentStatusPending => 'Pending Admission';

  @override
  String get prinStudentStatusTransferred => 'Transferred';

  @override
  String get prinStudentStatusGraduated => 'Graduated';

  @override
  String get prinStudentStatusWithdrawn => 'Withdrawn';

  @override
  String get prinErrClassNameRequired => 'Please enter a classroom name.';

  @override
  String get prinErrMaxSizeRange => 'Maximum capacity must be between 1 and 60.';

  @override
  String get prinErrSchoolYearFormat => 'School year must follow YYYY-YYYY format (e.g. 2026-2027).';

  @override
  String get prinCreateClassroomTitle => 'Create New Classroom';

  @override
  String get prinClassNameRequired => 'Classroom name *';

  @override
  String get prinClassNameHint => 'e.g. Nursery 1, Pre-K 2';

  @override
  String get prinAgeGroupLabel => 'Age Group';

  @override
  String get prinMaxSizeRequired => 'Max capacity (1–60) *';

  @override
  String get prinSchoolYearRequired => 'School year (YYYY-YYYY) *';

  @override
  String get prinCampusLabel => 'Campus / Branch';

  @override
  String get prinCreateClassroomSubmit => 'Create Classroom';

  @override
  String prinAssignHomeroomTitle(String className) {
    return 'Assign Homeroom Teacher · $className';
  }

  @override
  String get prinUnassignCurrentHomeroom => 'Remove Current Homeroom Teacher';

  @override
  String get prinNoEligibleTeachers => 'No eligible teachers available.';

  @override
  String get prinCurrentChip => 'Current';

  @override
  String get prinTileAlerts => 'Alerts';

  @override
  String get prinTileAttendance => 'Attendance';

  @override
  String get prinTileKitchenStock => 'Kitchen';

  @override
  String get prinOpsDrilldownHeader => 'Quick Module Lookup (Read-only)';

  @override
  String prinOpenIncidentsBannerTitle(int count) {
    return '$count open gate security incidents';
  }

  @override
  String get prinOpenIncidentsBannerMsg =>
      'Tap an incident to review full details, record management instructions, or close it.';

  @override
  String prinLiveGateHeader(String date) {
    return 'Live Gate Duty ($date)';
  }

  @override
  String get prinKpiGateStudents => 'Gate Check-Ins';

  @override
  String prinGateRemainingDeparted(int remaining, int departed) {
    return 'On campus: $remaining · Departed: $departed';
  }

  @override
  String get prinKpiPickupSchedule => 'Pickup Schedule';

  @override
  String prinCompletedCountShort(int count) {
    return '$count done';
  }

  @override
  String prinWaitingPickupCount(int count) {
    return 'Waiting pickup: $count';
  }

  @override
  String get prinKpiVisitorsInside => 'Visitors On Campus';

  @override
  String get prinKpiOpenIncidents => 'Open Incidents';

  @override
  String prinGateIncidentsHeader(int count) {
    return 'Gate Security Incidents ($count)';
  }

  @override
  String get prinNoClosedIncidents => 'No closed security incidents yet.';

  @override
  String get prinNoOpenIncidents => 'No open security incidents.';

  @override
  String prinReportedByDate(String reporter, String date) {
    return 'Reported by: $reporter · $date';
  }

  @override
  String prinAcknowledgedByChip(String name) {
    return 'Acknowledged by $name';
  }

  @override
  String prinDirectivesCountChip(int count) {
    return '$count notes';
  }

  @override
  String get prinViewAndInstructBtn => 'View & Instruct';

  @override
  String get prinAcknowledgeAlertBtn => 'Acknowledge';

  @override
  String get prinCloseIncidentBtn => 'Close Incident';

  @override
  String get prinSeveritySerious => 'Serious';

  @override
  String get prinSeverityNormal => 'Normal';

  @override
  String get prinStudentStatusCurrentlyEnrolled => 'Currently Enrolled';

  @override
  String prinChangeStudentStatusTitle(String studentName) {
    return 'Change Status · $studentName';
  }

  @override
  String get prinChangeReasonLabel => 'Reason for change';

  @override
  String get prinSaveStatusBtn => 'Save Status';

  @override
  String get prinErrSelectTargetClass => 'Please select a destination classroom.';

  @override
  String get prinErrTransferReason => 'Please enter a reason for the transfer.';

  @override
  String get prinErrTransferFailed => 'Could not transfer the student.';

  @override
  String prinTransferStudentTitle(String studentName) {
    return 'Transfer Class · $studentName';
  }

  @override
  String prinCurrentClassLabel(String className) {
    return 'Current class: $className';
  }

  @override
  String get prinSelectTargetClassLabel => 'Select destination classroom *';

  @override
  String get prinTransferReasonRequired => 'Transfer reason *';

  @override
  String get prinTransferringBtn => 'Transferring...';

  @override
  String get prinConfirmTransferBtn => 'Confirm Transfer';

  @override
  String get prinAlertsSheetTitle => 'Operational Alerts';

  @override
  String prinDateLabel(String date) {
    return 'Date $date';
  }

  @override
  String get prinAlertsLoadError => 'Could not load alert data';

  @override
  String get prinAlertsEmptyToday => 'No alert data for today yet.';

  @override
  String get prinFilterKitchen => 'Kitchen';

  @override
  String get prinFilterPickup => 'Pickup';

  @override
  String get prinFilterOverdue => 'Overdue';

  @override
  String get prinFilterAllLevels => 'All Levels';

  @override
  String get prinNoMatchingAlertsTitle => 'No matching alerts';

  @override
  String get prinNoMatchingAlertsMsg => 'Try resetting the filter to All to view all of today\'s alerts.';

  @override
  String get prinNoAlertsToHandle => 'No operational alerts require attention.';

  @override
  String prinAlertsSecHeader(int count) {
    return 'Gate Security ($count)';
  }

  @override
  String get prinStatusOpenShort => 'Open';

  @override
  String prinAlertsHrHeader(int count) {
    return 'HR & Duty Shifts ($count)';
  }

  @override
  String prinAlertShortageTitle(String className) {
    return 'Teacher shortage: $className';
  }

  @override
  String prinAlertShortageSubtitle(int present, int required, int missing) {
    return 'Present $present/$required teachers ($missing short)';
  }

  @override
  String prinAlertUncoveredShiftTitle(String shiftType) {
    return 'Uncovered shift: $shiftType';
  }

  @override
  String prinAlertHeldInspectionTitle(String mealType) {
    return 'Inspection held: $mealType';
  }

  @override
  String prinDateAndInspector(String date, String inspector) {
    return 'Date $date · $inspector';
  }

  @override
  String prinAlertAllergyTitle(String studentName) {
    return 'Allergy alert: $studentName';
  }

  @override
  String prinAlertAllergyDish(String dish, String matched) {
    return 'Dish: $dish ($matched)';
  }

  @override
  String prinAlertDiscrepancyTitle(String className) {
    return 'Meal discrepancy: $className';
  }

  @override
  String prinAlertNearExpiryTitle(String ingredient) {
    return 'Expiring / expired stock: $ingredient';
  }

  @override
  String prinQtyUnitExpColon(Object qty, String unit, String date) {
    return '$qty $unit · Exp: $date';
  }

  @override
  String prinAlertPendingKitchenReqTitle(String title) {
    return 'Pending kitchen request: $title';
  }

  @override
  String prinAlertsKitchenHeader(int count) {
    return 'Kitchen & Food Safety ($count)';
  }

  @override
  String prinAlertsPickupHeader(int count) {
    return 'Children Waiting for Pickup ($count classes)';
  }

  @override
  String prinPickupClassSummary(int waiting, int pickedUp, int absent) {
    return 'Waiting: $waiting · Picked up: $pickedUp · Absent: $absent';
  }

  @override
  String prinCountChildren(int count) {
    return '$count children';
  }

  @override
  String prinAlertsOverdueHeader(int count) {
    return 'Overdue Approvals & Tasks ($count)';
  }

  @override
  String prinDueDateLabel(String date) {
    return 'Due: $date';
  }

  @override
  String prinCreatedDateLabel(String date) {
    return 'Created: $date';
  }

  @override
  String get prinOpenApprovalCenterBtn => 'Open Approval Center';

  @override
  String prinActivatedByLabel(String name) {
    return 'Activated by: $name';
  }

  @override
  String prinEmergencyBannerTitle(String title) {
    return 'EMERGENCY: $title';
  }

  @override
  String get prinActivationDetailsLabel => 'Activation details';

  @override
  String get prinTagSecurity => 'SECURITY';

  @override
  String prinRollingSecurityTitle(int count) {
    return '$count open gate security incidents';
  }

  @override
  String get prinRollingSecuritySub => 'Open the Operations tab to acknowledge and monitor resolution.';

  @override
  String get prinTagHr => 'HR';

  @override
  String prinRollingHrTitle(int count) {
    return 'Short $count classroom teachers today';
  }

  @override
  String get prinRollingHrSub => 'Review classroom assignments and arrange substitute staff.';

  @override
  String get prinTagKitchen => 'KITCHEN';

  @override
  String prinRollingKitchenTitle(int count) {
    return '$count boarding meal discrepancies';
  }

  @override
  String get prinRollingKitchenSub => 'Reconcile menus and actual meal counts received by classes.';

  @override
  String get prinTagOverdue => 'OVERDUE';

  @override
  String prinRollingOverdueSub(int days) {
    return 'Overdue by $days days — priority action required.';
  }

  @override
  String get prinQuickAssignTasks => 'Assign Tasks';

  @override
  String get prinQuickClassNotices => 'Class Notices';

  @override
  String get prinQuickInternalDirective => 'Directives';

  @override
  String get prinQuickNotifications => 'Notices';

  @override
  String get prinKpiTodayAttendance => 'Today\'s Attendance';

  @override
  String prinRateAndClasses(int rate, int classes) {
    return '$rate% · $classes classes';
  }

  @override
  String get prinKpiCareAndPickup => 'Care & Pickup';

  @override
  String prinRatioClasses(int done, int total) {
    return '$done/$total classes';
  }

  @override
  String prinWaitingPickupChildren(int count) {
    return 'Waiting pickup: $count children';
  }

  @override
  String get prinKpiBoardingSample => 'Boarding & 24h Samples';

  @override
  String prinRatioServings(int cooked, int planned) {
    return '$cooked/$planned meals';
  }

  @override
  String get prinSample24hDone => 'All 24h food samples stored';

  @override
  String get prinSample24hCheck => 'Check 24h food sample logs';

  @override
  String get prinKpiStaffPresent => 'Staff Present';

  @override
  String prinMissingTeachersShort(int count) {
    return 'Short $count teachers';
  }

  @override
  String get prinFullTeacherCoverage => 'Full teacher coverage';

  @override
  String get prinKpiMonthlyTuition => 'Monthly Tuition Collected';

  @override
  String prinCollectedRateOfBilled(int rate, String billed) {
    return '$rate% of $billed';
  }

  @override
  String get prinKpiOverdueDebt => 'Overdue Receivables';

  @override
  String prinNetCashflowSubtitle(String amount) {
    return 'Net cashflow: $amount';
  }

  @override
  String get prinKpiNetPayrollPool => 'Net Payroll Total';

  @override
  String prinPendingSlipsSubtitle(int count) {
    return 'Pending approval: $count slips';
  }

  @override
  String get prinExcusedShort => 'Excused';

  @override
  String get prinAbsentUnmarkedShort => 'Absent / Unmarked';

  @override
  String get prinTodayAttendanceBreakdown => 'Today\'s Attendance Breakdown';

  @override
  String prinAttendanceMeterSubtitle(int done, int total, int pickedUp) {
    return 'Marked $done/$total classes · Picked up $pickedUp children';
  }

  @override
  String get prinSectionFinancePayroll => 'Finance & Payroll';

  @override
  String prinTuitionCollectionBreakdown(String period) {
    return 'Tuition Collection · $period';
  }

  @override
  String prinAchievedPercent(int rate) {
    return '$rate% achieved';
  }

  @override
  String get prinCollectedLabel => 'Collected';

  @override
  String get prinRemainingReceivable => 'Remaining';

  @override
  String get prinSectionAcademicBoarding => 'Academics, Care & Boarding';

  @override
  String get prinSectionAttendanceBoardingHr => 'Attendance, Boarding & HR';

  @override
  String get prinTypePayrollShort => 'Payroll';

  @override
  String get prinTypeProfileShort => 'Profiles';

  @override
  String get prinDecisionHistoryTitle => 'Decision History (Read-only)';

  @override
  String get prinDecisionHistorySubtitle => 'Shows the 50 most recent approvals and rejections';

  @override
  String get prinDecisionHistoryEmptyTitle => 'No approval history yet';

  @override
  String get prinDecisionHistoryEmptyMsg => 'Your approval and rejection decisions will be logged here automatically.';

  @override
  String get prinRange7Days => '7 days';

  @override
  String get prinRange30Days => '30 days';

  @override
  String get prinNoMatchingDecisionsTitle => 'No matching decisions';

  @override
  String get prinNoMatchingDecisionsMsg => 'Try widening the date range or selecting All record types.';

  @override
  String get prinShowingLabel => 'Showing';

  @override
  String prinDecisionsCountRatio(int shown, int total) {
    return '$shown/$total decisions';
  }

  @override
  String get prinStatusReopened => 'Reopened';

  @override
  String prinHeroAttendanceHeadline(int rate, int attended, int total) {
    return '$rate% · $attended/$total children';
  }

  @override
  String get prinHeroVpEyebrow => 'TODAY\'S ATTENDANCE & BOARDING';

  @override
  String get prinHeroExecEyebrow => 'TODAY\'S SCHOOL OPERATIONS';

  @override
  String prinHeroVpSubtitle(int done, int total, String menu) {
    return '$done/$total classes marked · $menu';
  }

  @override
  String prinHeroExecSubtitle(int waiting, int done, int total) {
    return 'Waiting pickup: $waiting · $done/$total classes marked';
  }

  @override
  String prinCountClasses(int count) {
    return '$count classes';
  }

  @override
  String get prinStatAttendanceRate => 'Attendance';

  @override
  String get prinStatCollected => 'Collected';

  @override
  String get prinPersonalUtilitiesHeader => 'Personal Utilities';

  @override
  String get prinMyTimekeepingTitle => 'My Timekeeping';

  @override
  String get prinMyTimekeepingSub => 'View daily clock-ins and monthly adjustment requests';

  @override
  String get prinWeeklyScheduleTitle => 'Weekly Duty Schedule';

  @override
  String get prinWeeklyScheduleSub => 'View assigned work schedules and duty shifts';

  @override
  String get prinInternalNoticesTitle => 'Internal Announcements';

  @override
  String get prinInternalNoticesSub => 'Read school-wide bulletins and leadership directives';

  @override
  String get prinPrevMonthTooltip => 'Previous month';

  @override
  String prinMonthPeriodLabel(String period) {
    return 'Month $period';
  }

  @override
  String get prinNextMonthTooltip => 'Next month';

  @override
  String get prinBackToClassList => 'Back to class list';

  @override
  String get prinAttDrilldownTitle => 'School Attendance (Read-only)';

  @override
  String get prinUnmarkedShort => 'Unmarked';

  @override
  String get prinByAgeGroupHeader => 'By Age Group';

  @override
  String get prinNurseryBlockFallback => 'Nursery Group';

  @override
  String prinAttendedChildrenRatio(int attended, int enrolled) {
    return '$attended/$enrolled attending';
  }

  @override
  String get prinKindergartenBlockFallback => 'Kindergarten Group';

  @override
  String prinAttendanceByClassHeader(int count) {
    return 'Attendance by Classroom ($count)';
  }

  @override
  String get prinNoClassAttendanceSummary => 'No classroom attendance breakdown yet.';

  @override
  String prinClassAttSummaryRow(int attended, int enrolled, int absent, int unmarked) {
    return 'Present $attended/$enrolled · Absent $absent · Unmarked $unmarked';
  }

  @override
  String get prinNoClassAttendanceDetail => 'No attendance records for this class.';

  @override
  String prinAttendanceExceptionsHeader(int count) {
    return 'Attendance Exceptions ($count)';
  }

  @override
  String get prinAllStudentsOnTime => 'All students in this class arrived on time.';

  @override
  String prinArrivedAtTime(String time) {
    return 'Arrived at $time';
  }

  @override
  String get prinFinDrilldownTitle => 'Consolidated Finance (Read-only)';

  @override
  String get prinFinPartialError => 'Some financial data failed to load';

  @override
  String get prinCollectedThisPeriod => 'Collected This Period';

  @override
  String prinTotalBilledSubtitle(String amount) {
    return 'Total billed: $amount';
  }

  @override
  String prinOverdueAmountSubtitle(String amount) {
    return 'Overdue: $amount';
  }

  @override
  String prinTuitionByClassHeader(int count) {
    return 'Tuition by Classroom ($count)';
  }

  @override
  String prinClassInvoiceCount(String className, int count) {
    return '$className ($count inv.)';
  }

  @override
  String prinTuitionDebtsHeader(int count) {
    return 'Outstanding Tuition Invoices ($count)';
  }

  @override
  String get prinDebtInvoicesStat => 'Unpaid Invoices';

  @override
  String get prinTotalDebtStat => 'Total Balance';

  @override
  String get prinNoDebtInvoices => 'No unpaid tuition invoices for this period.';

  @override
  String prinPeriodLabel(String period) {
    return 'Period $period';
  }

  @override
  String prinPeriodDueDate(String period, String dueDate) {
    return 'Period $period · Due $dueDate';
  }

  @override
  String get prinHrDrilldownTitle => 'School Staffing & HR (Read-only)';

  @override
  String get prinHrPartialError => 'Some HR data failed to load';

  @override
  String get prinStaffTimekeepingTodayHeader => 'Staff Attendance Today';

  @override
  String get prinNotCheckedInShort => 'Not Clocked In';

  @override
  String get prinStaffOnLeaveToday => 'Staff on leave today';

  @override
  String prinCountPeople(int count) {
    return '$count staff';
  }

  @override
  String get prinShortagesAndDutiesHeader => 'Teacher Shortages & Uncovered Shifts';

  @override
  String get prinFullStaffingToday => 'All classrooms and duty shifts are fully covered today.';

  @override
  String prinPresentTeachersRatio(int present, int required) {
    return '$present/$required teachers present';
  }

  @override
  String prinShortageCountChip(int count) {
    return '$count short';
  }

  @override
  String prinReplacementsHeader(int count) {
    return 'Substitute Assignments ($count)';
  }

  @override
  String prinReplacementTitle(String replacement, String absent) {
    return '$replacement covering for $absent';
  }

  @override
  String get prinTimekeepingExceptionsHeader => 'Staff Attendance Exceptions';

  @override
  String prinRoleAndShift(String role, String shiftTime) {
    return '$role · Shift $shiftTime';
  }

  @override
  String get prinMissingClockInChip => 'Not Clocked In';

  @override
  String prinLateMinutesChip(int minutes) {
    return '${minutes}m late';
  }

  @override
  String get prinAddInstructionTitle => 'Add Management Instruction';

  @override
  String get prinInstructionContentRequired => 'Instruction details *';

  @override
  String get prinInstructionDialogMsg =>
      'This instruction will be logged on the incident for Security and School Leadership.';

  @override
  String get prinSaveInstructionBtn => 'Save Instruction';

  @override
  String get prinIncidentDetailTitle => 'Security Incident Details';

  @override
  String get prinFieldIncidentLocation => 'Location';

  @override
  String get prinFieldIncidentTime => 'Occurred At';

  @override
  String get prinFieldReportedBy => 'Reported By';

  @override
  String get prinFieldRelatedStudent => 'Related Student';

  @override
  String get prinIncidentDescriptionLabel => 'Incident Description';

  @override
  String get prinInitialGateActionLabel => 'Initial Gate Response';

  @override
  String get prinIncidentResolutionTitle => 'Closing Resolution Outcome';

  @override
  String prinManagementNotesHeader(int count) {
    return 'Management Instructions ($count)';
  }

  @override
  String get prinNoManagementNotes => 'No management instructions recorded for this incident yet.';

  @override
  String get prinKitchenDrilldownTitle => 'Nutrition & Kitchen Stock (Read-only)';

  @override
  String get prinKitchenPartialError => 'Some kitchen data failed to load';

  @override
  String get prinPlannedMealsStat => 'Planned';

  @override
  String get prinCookedMealsStat => 'Cooked';

  @override
  String get prinReceivedMealsStat => 'Received';

  @override
  String prinKitchenBlockersTitle(int count) {
    return 'Kitchen Operational Notes ($count)';
  }

  @override
  String get prinRecommendedServingsStat => 'Recommended';

  @override
  String get prinCurrentMenuLabel => 'Active Menu';

  @override
  String get prinFoodAllergyStudentsLabel => 'Students with Food Allergies';

  @override
  String get prinSample24hStatusLabel => '24h Food Sample Status';

  @override
  String get prinSample24hComplete => 'Complete';

  @override
  String get prinSample24hIncomplete => 'Incomplete';

  @override
  String prinClassMealProgressHeader(int count) {
    return 'Meal Progress by Classroom ($count)';
  }

  @override
  String prinMealProgressSubtitle(int planned, String cooked, String delivered, String received) {
    return 'Plan: $planned · Cook: $cooked · Deliv: $delivered · Recv: $received';
  }

  @override
  String get prinVarianceChip => 'Variance';

  @override
  String get prinMatchedChip => 'Matched';

  @override
  String get prinMealSafetyHeader => 'Food Inspection & Allergies by Meal';

  @override
  String prinMealSafetySubtitle(int dishes, int conflicts) {
    return '$dishes dishes · Allergy conflicts: $conflicts';
  }

  @override
  String get prinInspectionPassedChip => 'Passed';

  @override
  String get prinIncompleteChip => 'Pending';

  @override
  String prinInventoryAlertsHeader(int count) {
    return 'Kitchen Inventory Alerts ($count)';
  }

  @override
  String get prinInventoryHealthyEmpty => 'Kitchen inventory is healthy with no expiring or low-stock items.';

  @override
  String prinExpiredItemTitle(String name) {
    return 'Expired: $name';
  }

  @override
  String prinQtyUnitExp(Object qty, String unit, String date) {
    return '$qty $unit · Exp $date';
  }

  @override
  String get prinExpiredChip => 'Expired';

  @override
  String prinExpiringItemTitle(String name) {
    return 'Expiring Soon: $name';
  }

  @override
  String get prinExpiringChip => 'Expiring';

  @override
  String prinLowStockItemTitle(String name) {
    return 'Low Stock: $name';
  }

  @override
  String prinLowStockSubtitle(Object stock, String unit, Object min) {
    return 'In stock: $stock $unit (min $min)';
  }

  @override
  String get prinLowStockChip => 'Low Stock';

  @override
  String prinMenuDetailTitle(int week, String className) {
    return 'Week $week Menu · $className';
  }

  @override
  String get prinFieldSchoolYear => 'School Year';

  @override
  String get prinFieldCreatedBy => 'Created By';

  @override
  String get prinFieldEffectiveRange => 'Effective';

  @override
  String get prinFieldAllergensExcluded => 'Excluded Allergens';

  @override
  String get prinFieldMedicalNotes => 'Medical Notes';

  @override
  String prinAllergyMedicalWarningsTitle(int count) {
    return 'Allergy / Medical Warnings ($count)';
  }

  @override
  String prinDailyMenuBreakdownHeader(int count) {
    return 'Daily Menu Breakdown ($count)';
  }

  @override
  String get prinNoDailyMenuItems => 'No daily dish list available for this menu.';

  @override
  String get prinMealBreakfast => 'Breakfast';

  @override
  String get prinMealMorningSnack => 'Morning Snack';

  @override
  String get prinMealLunch => 'Lunch';

  @override
  String get prinMealAfternoonSnack => 'Afternoon Snack';

  @override
  String get prinBackToListTooltip => 'Back to list';

  @override
  String get prinSavedReportsSheetTitle => 'Saved Periodic Reports (Read-only)';

  @override
  String get prinSavedReportsEmptyTitle => 'No saved periodic reports';

  @override
  String get prinSavedReportsEmptyMsg => 'Saved system reports will appear here in read-only mode.';

  @override
  String get prinNoSavedReportsInScope => 'No saved reports available within your access scope.';

  @override
  String prinGeneratedByPrefix(String author) {
    return 'Generated by: $author';
  }

  @override
  String get prinStatusPublished => 'Published';

  @override
  String get prinStatusDraft => 'Draft';

  @override
  String get prinNoSavedReportDetail => 'No detail data available for this report.';

  @override
  String get prinFieldReportType => 'Report Type';

  @override
  String get prinFieldReportPeriod => 'Report Period';

  @override
  String get prinFieldGeneratedBy => 'Generated By';

  @override
  String get prinFieldSavedAt => 'Saved At';

  @override
  String get prinSavedReportMetricsHeader => 'Report Metrics';

  @override
  String get prinEmptyClassQuality => 'No classroom quality data for this period.';

  @override
  String prinAvgAttendanceCaption(String start, String end) {
    return 'Avg attendance ($start – $end)';
  }

  @override
  String get prinCareLogSeriesLabel => 'Care Logs';

  @override
  String get prinCareLogCaption => 'Total daily care logs recorded';

  @override
  String prinCountFlaggedNotes(int count) {
    return '$count flags';
  }

  @override
  String get prinClassAttendanceChartTitle => 'Attendance by Classroom';

  @override
  String get prinClassPrefixStrip => 'Class ';

  @override
  String prinClassQualityDetailHeader(int count) {
    return 'Classroom Quality Details ($count)';
  }

  @override
  String prinClassQualityRowSub(int enrolled, int days) {
    return 'Enrolled: $enrolled · $days attendance days';
  }

  @override
  String get prinPresentLateAbsentLabel => 'Present / Late / Absent';

  @override
  String get prinCareReportsRecordedLabel => 'Care Logs Recorded';

  @override
  String prinCareDaysAndFlags(int days, int flags) {
    return '$days days ($flags flags)';
  }

  @override
  String prinFeedbackTotalPending(int total, int pending) {
    return '$total ($pending pending)';
  }

  @override
  String get prinViewClassDetailBtn => 'View Class Details';

  @override
  String prinClassQualitySheetTitle(String className) {
    return 'Classroom Quality · $className';
  }

  @override
  String prinPeriodDateRange(String start, String end) {
    return 'Period $start – $end';
  }

  @override
  String get prinFieldClassEnrollment => 'Class Enrollment';

  @override
  String get prinFieldAttendanceDays => 'Attendance Days';

  @override
  String get prinFieldCareFlags => 'Care Flags';

  @override
  String prinCountItems(int count) {
    return '$count items';
  }

  @override
  String get prinEmptyAbsenceReport => 'No student absence report data.';

  @override
  String get prinAbsenceSummaryHeader => 'Absences & Tardiness Summary';

  @override
  String get prinUnexcusedShort => 'Unexcused';

  @override
  String prinFrequentAbsencesHeader(int count) {
    return 'Frequent Absences & Tardies ($count)';
  }

  @override
  String get prinNoStudentAbsences => 'No student absences or tardies in this period.';

  @override
  String prinStudentAbsenceRowSub(int absent, int permitted, int late) {
    return 'Unexcused: $absent · Excused: $permitted · Late: $late';
  }

  @override
  String prinCountOccurrences(int count) {
    return '$count times';
  }

  @override
  String get prinEmptyDailyServings => 'No daily meal plan data for today.';

  @override
  String prinDailyServingsHeader(String date) {
    return 'Meals for $date';
  }

  @override
  String prinDailyServingsBanner(String date) {
    return 'Showing today\'s meal figures ($date) — independent of the selected report month.';
  }

  @override
  String get prinServingsByClassChartTitle => 'Recommended Meals by Class';

  @override
  String prinCountServings(int count) {
    return '$count meals';
  }

  @override
  String get prinServingsBreakdownHeader => 'Meal Allocation by Classroom';

  @override
  String prinClassServingRowSub(int present, int enrolled, int servings) {
    return 'Present: $present/$enrolled · Recommended: $servings';
  }

  @override
  String get prinAttendanceCompleteChip => 'Completed';

  @override
  String get prinEmptyFinanceReport => 'No financial report data for this month.';

  @override
  String get prinTuitionByClassTitle => 'Tuition by Classroom';

  @override
  String prinCashflowChartTitle(String period) {
    return 'Cashflow Structure · $period';
  }

  @override
  String prinPercentAchievedShort(int pct) {
    return '$pct% achieved';
  }

  @override
  String get prinKpiTotalReceivable => 'Total Billed';

  @override
  String prinCountInvoices(int count) {
    return '$count invoices';
  }

  @override
  String get prinKpiCumulativeCollected => 'Total Collected';

  @override
  String prinRemainingSubtitle(String amount) {
    return 'Remaining: $amount';
  }

  @override
  String get prinKpiNetCashflow => 'Net Cashflow';

  @override
  String prinIncomeSubtitle(String amount) {
    return 'Income: $amount';
  }

  @override
  String get prinKpiMonthlyPayroll => 'Monthly Payroll';

  @override
  String prinCountPayslips(int count) {
    return '$count payslips';
  }

  @override
  String get prinCashflowAccordionTitle => 'Period Cashflow Breakdown';

  @override
  String prinCashflowAccordionSub(String period) {
    return 'Period $period · Income & Outflows';
  }

  @override
  String get prinRowTuitionIncome => 'Tuition Income';

  @override
  String get prinRowPayrollOutflow => 'Payroll Outflow';

  @override
  String get prinRowProcurementOutflow => 'Procurement Outflow';

  @override
  String get prinRowRefundOutflow => 'Tuition Refunds';

  @override
  String prinInvoiceStatusTitle(String period) {
    return 'Invoice Status · $period';
  }

  @override
  String prinCountTuitionInvoices(int count) {
    return '$count tuition invoices';
  }

  @override
  String prinPaidCountChip(int count) {
    return '$count paid';
  }

  @override
  String get prinRowTotalInvoices => 'Total Invoices';

  @override
  String get prinRowPaidFull => 'Paid in Full';

  @override
  String get prinRowPartialPaid => 'Partially Paid';

  @override
  String get prinRowUnpaid => 'Unpaid';

  @override
  String get prinClassTuitionAccordionTitle => 'Tuition Breakdown by Class';

  @override
  String prinClassesInPeriodSub(int count) {
    return '$count classes in period';
  }

  @override
  String get prinRemainingTapDetail => 'Balance due · Tap for details';

  @override
  String prinClassTuitionSheetTitle(String className) {
    return 'Class Tuition · $className';
  }

  @override
  String prinPeriodInvoiceCount(String period, int count) {
    return 'Period $period · $count invoices';
  }

  @override
  String prinTuitionCollectedCaption(String period) {
    return 'Tuition collected · Period $period';
  }

  @override
  String prinPercentOfPlan(int pct) {
    return '$pct% of target';
  }

  @override
  String get prinSeriesTotalOutflow => 'Total Outflow';

  @override
  String get prinOutflowCaption => 'Payroll, operations, procurement & refunds';

  @override
  String get prinSeriesNet => 'Net';

  @override
  String get prinNetCaption => 'Recorded net cashflow';

  @override
  String get prinPositiveNet => 'Positive';

  @override
  String get prinNegativeNet => 'Deficit';

  @override
  String get prinBarShortTuition => 'Tuition';

  @override
  String get prinBarShortOps => 'Ops';

  @override
  String get prinGateSecurityReportHeader => 'School Gate Security Summary';

  @override
  String get prinEmptyGateSecurityReport => 'No gate security report data for this month.';

  @override
  String get prinKpiGateCrossings => 'Gate Crossings';

  @override
  String prinGateInOutValue(int arrivals, int departures) {
    return '$arrivals in / $departures out';
  }

  @override
  String get prinKpiPickupHandovers => 'Pickup Handovers';

  @override
  String prinOtpPickupsSub(int count) {
    return 'Via OTP: $count';
  }

  @override
  String get prinKpiVisitorsDeliveries => 'Visitors & Deliveries';

  @override
  String prinVisitorsDeliveriesVal(int visitors, int deliveries) {
    return '$visitors visitors · $deliveries deliveries';
  }

  @override
  String prinShiftHandoversSub(int count) {
    return 'Shift handovers: $count';
  }

  @override
  String get prinKpiSecurityIncidents => 'Security Incidents';

  @override
  String prinEmergencyCountSub(int count) {
    return 'Emergency: $count';
  }

  @override
  String prinHrAuditLogHeader(int count) {
    return 'HR Audit Log ($count)';
  }

  @override
  String get prinEmptyHrAuditLog => 'No HR audit log entries for this period.';

  @override
  String get prinFieldAuditSource => 'Action Source';

  @override
  String get prinInsufficientDataShort => 'Insufficient data';

  @override
  String prinClassesIncludedCount(int included, int total) {
    return '$included/$total classes with data';
  }

  @override
  String prinAvgAttendanceBasisNote(int included, int total, String start, String end) {
    return 'Simple mean across $included/$total classes with attendance data ($start → $end)';
  }

  @override
  String get prinNoAttendanceRateBars =>
      'No classes have recorded attendance rates for this period yet. Review per-class details below.';

  @override
  String prinContinuityBannerTitle(int count) {
    return 'Teacher continuity alerts ($count classes)';
  }

  @override
  String prinContinuityBannerSub(int critical, int absent) {
    return '$critical unassigned · $absent with absent teacher today';
  }

  @override
  String get prinContinuityReconcileAction => 'Reconcile teacher assignments';

  @override
  String get profileReqTitle => 'Profile Update Requests';

  @override
  String get profileReqCreateTitle => 'Update profile';

  @override
  String get profileReqNewButton => 'New request';

  @override
  String get profileReqEmptyTitle => 'No requests';

  @override
  String get profileReqEmptyMessage =>
      'Submit a request whenever you need to update address, allergies, emergency contact, or authorized pickers.';

  @override
  String get profileReqChangesHeader => 'Proposed changes';

  @override
  String get profileReqReviewNote => 'School review note';

  @override
  String get profileReqPrefillWarning => 'Profile unavailable. You can still enter changes.';

  @override
  String get profileReqFormIntro => 'Only fields you modify will be submitted for school approval.';

  @override
  String get profileReqAddress => 'Address';

  @override
  String get profileReqBloodType => 'Blood type';

  @override
  String get profileReqBloodTypeUnset => 'Not specified';

  @override
  String get profileReqAllergies => 'Allergies';

  @override
  String get profileReqAllergiesHint => 'Separate allergens with commas';

  @override
  String get profileReqDisease => 'Medical condition / note';

  @override
  String get profileReqEmergencySection => 'Emergency contact';

  @override
  String get profileReqEmergencyName => 'Contact name';

  @override
  String get profileReqEmergencyPhone => 'Emergency phone';

  @override
  String get profileReqPickersSection => 'Authorized pickers';

  @override
  String get profileReqAddPicker => 'Add picker';

  @override
  String get profileReqRemovePicker => 'Remove picker';

  @override
  String get profileReqPickerName => 'Picker full name';

  @override
  String get profileReqPickerPhone => 'Phone number';

  @override
  String get profileReqPickerRelation => 'Relationship to child';

  @override
  String get profileReqSubmit => 'Submit for approval';

  @override
  String get profileReqSubmitSuccess => 'Profile update request submitted. The school will review before applying.';

  @override
  String get profileReqNoChangesError => 'No changes yet.';

  @override
  String get profileReqInvalidPickerError => 'Each authorized picker requires a full name (maximum 10 pickers).';

  @override
  String get profileReqFieldFullName => 'Full name';

  @override
  String get profileReqFieldBirthDate => 'Date of birth';

  @override
  String get profileReqFieldGender => 'Gender';

  @override
  String get profileReqFieldAddress => 'Address';

  @override
  String get profileReqFieldNationality => 'Nationality';

  @override
  String get profileReqFieldEthnicity => 'Ethnicity';

  @override
  String get profileReqFieldBirthPlace => 'Place of birth';

  @override
  String get profileReqFieldHealthInsuranceCode => 'Health insurance code';

  @override
  String get profileReqFieldBloodType => 'Blood type';

  @override
  String get profileReqFieldAllergies => 'Allergies';

  @override
  String get profileReqFieldDisease => 'Medical condition';

  @override
  String get profileReqFieldEmergencyContact => 'Emergency contact';

  @override
  String get profileReqFieldAuthorizedPickers => 'Authorized pickers';

  @override
  String get profileReqPickerVehicleType => 'Vehicle type';

  @override
  String get profileReqPickerVehiclePlate => 'License plate';

  @override
  String rdProfReqCompare(String oldVal, String newVal) {
    return '$oldVal → $newVal';
  }

  @override
  String get rdProfReqCurrentEmpty => 'Not set';

  @override
  String get rdProfReqPreviewTitle => 'Review changes';

  @override
  String get rdProfReqPreviewSubtitle => 'Review current vs proposed values before submitting for school approval.';

  @override
  String get rdProfReqConfirmSubmit => 'Confirm & submit request';

  @override
  String get rdProfReqFieldFullName => 'Child full name';

  @override
  String get rdProfReqFieldBirthDate => 'Date of birth';

  @override
  String get rdProfReqFieldGender => 'Gender';

  @override
  String get rdProfReqFieldNationality => 'Nationality';

  @override
  String get rdProfReqFieldEthnicity => 'Ethnicity';

  @override
  String get rdProfReqFieldBirthPlace => 'Place of birth';

  @override
  String get ptUpPersonalNotRecorded => 'Not yet recorded for your child';

  @override
  String get ptUpClassCareSharedTitle => 'Shared class update';

  @override
  String ptUpClassCareSharedBy(String name, String time) {
    return 'Sent by $name at $time';
  }

  @override
  String get ptUpPersonalCareLoadError => 'Could not load your child\'s personal log';

  @override
  String get ptUpClassCareLoadError => 'Could not load the shared class report';

  @override
  String get ptUpHandoverConfirmedTitle => 'Picked up';

  @override
  String ptUpHandoverConfirmedSub(String picker, String time) {
    return 'Picked up by $picker at $time';
  }

  @override
  String ptUpScheduledPickupSub(String picker, String time) {
    return 'Today\'s pickup: $picker ($time)';
  }

  @override
  String get ptUpPickupStatusUnverified => 'Could not verify today\'s pickup status';

  @override
  String get ptUpOpenChildProfile => 'View child profile';

  @override
  String get ptUpCareFilterToday => 'Today';

  @override
  String get ptUpCareFilterYesterday => 'Yesterday';

  @override
  String get ptUpCareFilterPickDate => 'Pick date';

  @override
  String get ptUpCareFilterHistory => 'History';

  @override
  String get ptUpCareEmptyTodayTitle => 'No care records for today yet';

  @override
  String get ptUpCareEmptyTodaySub =>
      'Teachers update care logs after meals, naps, or activities. You can browse previous days anytime.';

  @override
  String get ptUpCareViewHistoryBtn => 'View previous days';

  @override
  String ptUpCareProgressDateTitle(String date) {
    return 'Updates for $date';
  }

  @override
  String ptUpCarePersonalCountBadge(int count) {
    return 'Personal log: $count/4 items';
  }

  @override
  String get ptUpCareClassAvailableBadge => 'Class report available';

  @override
  String get ptUpCareClassPendingBadge => 'No class report yet';

  @override
  String get ptUpAttFutureDay => 'Upcoming school day';

  @override
  String get ptUpAttWeekendDay => 'Weekend';

  @override
  String get ptUpAttOpenSameDayCare => 'Open Care Book for this day';

  @override
  String get ptUpAttViewLeaveList => 'Submitted leave requests';

  @override
  String get ptUpLeaveContactSchoolToCancel =>
      'Need to cancel or change dates? Please contact your homeroom teacher or school office.';

  @override
  String get ptUpLeaveReviewTitle => 'Review leave request before sending';

  @override
  String get ptUpLeaveConfirmSubmit => 'Confirm & submit';

  @override
  String get ptUpPickupSectionToday => 'Pickup and handover';

  @override
  String get ptUpPickupSectionHistory => 'Recent handover history';

  @override
  String get ptUpPickupVerifiedOtpBadge => 'OTP verified';

  @override
  String ptUpPickupHandoverNote(String note) {
    return 'Handover note: $note';
  }

  @override
  String get ptUpMenuAllergyUnverifiedTitle => 'Could not verify child allergy profile';

  @override
  String get ptUpMenuAllergyUnverifiedBody =>
      'Allergy records failed to load. Please check directly with the homeroom teacher before meals or tap Retry.';

  @override
  String get ptUpMenuNoAllergyRecorded => 'No food allergies currently recorded on your child\'s profile.';

  @override
  String get ptUpHealthTodaySectionTitle => 'Today\'s health log';

  @override
  String get ptUpHealthTodayEmpty => 'No personal health notes recorded for today yet.';

  @override
  String get ptUpHealthTodayLoadError => 'Could not load today\'s health log.';

  @override
  String get ptUpTuitionAllPeriods => 'All billing periods';

  @override
  String ptUpProfileReviewerMeta(String reviewer, String time) {
    return 'Reviewed by $reviewer • $time';
  }

  @override
  String get ptUpMenuParentGroupChild => 'Profile and health';

  @override
  String get ptUpMenuParentGroupDaily => 'Class activities';

  @override
  String get ptUpMenuParentGroupFinance => 'Finance';

  @override
  String get ptUpMenuParentGroupComms => 'Communication & support';

  @override
  String get ptUpMenuParentGroupAccount => 'Account';

  @override
  String get ptUpMenuTeacherGroupAccount => 'Account';

  @override
  String get ptUpTeacherChecklistCareTitle => 'Send class care report';

  @override
  String ptUpTeacherChecklistCareDoneSub(String time, int count) {
    return 'Class report sent at $time ($count/4 shared items)';
  }

  @override
  String get ptUpTeacherChecklistCareTodoSub => 'Today\'s shared class report not sent yet';

  @override
  String get ptUpTeacherChecklistUnverifiedSub => 'Could not verify — tap to open or retry';

  @override
  String get ptUpTeacherTagUnverified => 'Unverified';

  @override
  String ptUpTeacherTagUnmarked(int count) {
    return 'Unmarked $count';
  }

  @override
  String get ptUpTeacherTagAllAbsent => 'All absent';

  @override
  String ptUpTeacherChecklistPartialSummary(int todo, int unverified) {
    return '$todo remaining • $unverified unverified';
  }

  @override
  String ptUpTeacherHeadcountRecordedOnly(int recorded) {
    return '$recorded students recorded (total roster unavailable)';
  }

  @override
  String ptUpTeacherDepartedBadge(int count) {
    return 'Picked up: $count';
  }

  @override
  String ptUpTeacherLateIncludedNote(int count) {
    return 'Includes $count late arrivals';
  }

  @override
  String get ptUpTeacherPendingLeavesCrossCheckTitle => 'Student leaves to cross-check';

  @override
  String ptUpTeacherPendingLeavesCrossCheckSub(int count) {
    return '$count pending principal review — cross-check attendance';
  }

  @override
  String get ptUpTeacherDietaryStaleWarning =>
      'Could not refresh dietary alerts — showing previous data. Please reload before meals.';

  @override
  String get ptUpRosterDietaryErrorTitle => 'Could not load class dietary alerts';

  @override
  String get ptUpStudentEmergencySection => 'Emergency contact & pickers';

  @override
  String get ptUpAttSearchHint => 'Student name or ID';

  @override
  String ptUpAttFilterUnmarked(int count) {
    return 'Unmarked ($count)';
  }

  @override
  String ptUpAttMarkUnmarkedPresent(int count) {
    return 'Mark Present ($count unmarked)';
  }

  @override
  String get ptUpAttUndoBulkDraft => 'Undo bulk draft';

  @override
  String get ptUpAttEmptyFilter => 'No students match the current filter.';

  @override
  String get ptUpLeaveAttLoadFailed => 'Could not load today\'s attendance for cross-checking.';

  @override
  String get ptUpLeaveApprovedNeedsSync =>
      'Approved by Principal — please cross-check and mark Excused Absence on class attendance.';

  @override
  String ptUpLeaveApprovedMismatch(String status) {
    return 'Approved leave conflicts with recorded attendance ($status) — please verify.';
  }

  @override
  String get ptUpLeaveOpenClassAttendance => 'Open class attendance';

  @override
  String get ptUpCareAllergyUnverifiedNotice =>
      'Automatic allergy lookup unavailable — please check student health records directly before meals.';

  @override
  String ptUpCareNoteActionFor(String name) {
    return 'Private note for $name';
  }

  @override
  String ptUpCarePersonalLogActionFor(String name) {
    return 'Personal care log for $name';
  }

  @override
  String ptUpPickupScheduledPickerLabel(String name, String relation) {
    return 'Scheduled picker: $name ($relation)';
  }

  @override
  String get ptUpMealDailyLoadFailed => 'Could not load detailed meal counts for this date.';

  @override
  String ptUpAnnouncementAudienceNote(String className) {
    return 'Parents in $className';
  }

  @override
  String get ptUpChatSentConfirmed => 'Sent';

  @override
  String get ptUpMenuTeacherStaffTimekeeping => 'Staff timekeeping';

  @override
  String get ptUpMenuTeacherStaffLeave => 'Personal staff leave';

  @override
  String get ptUpSectionRefreshFailed => 'Could not refresh this section — showing previous data.';

  @override
  String get ptUpRfidCheckInBadge => 'RFID card';

  @override
  String get ptUpDeviceCheckInBadge => 'Check-in device';

  @override
  String get ptUpSkipAfternoonSnackBadge => 'Early pickup · Skip afternoon snack';

  @override
  String get ptUpIdCardOnFileBadge => 'ID card on file';

  @override
  String get ptUpQuickAddPickerBtn => 'Add picker';

  @override
  String get ptUpQuickAddPickerTitle => 'Add picker';

  @override
  String get ptUpQuickAddPickerSubtitle => 'Reviewed by school before pickup.';

  @override
  String get ptUpPickerFullNameField => 'Full name';

  @override
  String get ptUpPickerRelationField => 'Relation';

  @override
  String get ptUpPickerPhoneField => 'Phone number';

  @override
  String get ptUpPickerIdCardField => 'ID card (last 4 or full)';

  @override
  String get ptUpPickerVehiclePlateField => 'License plate';

  @override
  String get ptUpPickerSubmitBtn => 'Save & Submit picker';

  @override
  String get ptUpPickerSavedSuccess => 'Submitted picker to school.';

  @override
  String get ptUpPickerErrNameRequired => 'Enter picker name (max 120 chars).';

  @override
  String get ptUpPickerErrPhoneInvalid => 'Phone needs 8–15 digits.';

  @override
  String get ptUpPickerErrIdCardInvalid => 'Enter last 4, 9, or 12 digits.';

  @override
  String get ptUpHandoverSkipSnackTitle => 'Skip snack';

  @override
  String get ptUpHandoverSkipSnackSubtitle => 'Notifies kitchen to skip afternoon snack.';

  @override
  String get ptUpStudentAttHistoryTooltip => '30-day attendance';

  @override
  String ptUpStudentAttHistoryTitle(String name) {
    return 'Last 30 days · $name';
  }

  @override
  String ptUpStudentAttHistorySummary(int present, int absent, int rfid) {
    return 'Present: $present · Absent: $absent · RFID: $rfid';
  }

  @override
  String ptUpMealStandardAndAllergy(int standard, int allergy) {
    return 'Standard: $standard · Allergy trays: $allergy';
  }

  @override
  String get ptUpMealReportMorningBtn => 'Confirm morning meal headcount';

  @override
  String get ptUpMealReportedMorningChip => 'Morning headcount confirmed';

  @override
  String get ptUpMealReportMorningSuccess => 'Confirmed morning meal headcount with kitchen.';

  @override
  String get ptUpMealCancelSectionTitle => 'Class meal cancellation notices';

  @override
  String get ptUpMealCancelOpenBtn => 'Cancel class meals';

  @override
  String get ptUpMealCancelSheetTitle => 'Register class meal cancellation';

  @override
  String get ptUpMealCancelDateLabel => 'Target date';

  @override
  String get ptUpMealCancelEventLabel => 'Class event';

  @override
  String get ptUpMealCancelEventParty => 'Class party';

  @override
  String get ptUpMealCancelEventBirthday => 'Monthly birthday';

  @override
  String get ptUpMealCancelEventTrip => 'Field trip';

  @override
  String get ptUpMealCancelEventSchool => 'School event';

  @override
  String get ptUpMealCancelMealsLabel => 'Meals to cancel';

  @override
  String get ptUpMealCancelBillingLabel => 'Accounting settlement';

  @override
  String get ptUpMealCancelBillingPartyFund => 'Class party fund';

  @override
  String get ptUpMealCancelBillingRefund => 'Deduct / refund meal fee';

  @override
  String get ptUpMealCancelReasonLabel => 'Note for Kitchen & Principal';

  @override
  String get ptUpMealCancelSubmitBtn => 'Submit meal cancellation';

  @override
  String get ptUpMealCancelCreatedSuccess => 'Submitted class meal cancellation.';

  @override
  String get ptUpMealCancelRevokeBtn => 'Revoke';

  @override
  String get ptUpMealCancelRevokedSuccess => 'Revoked meal cancellation.';

  @override
  String get ptUpMealCancelErrSelectMeal => 'Please select at least one meal to cancel.';

  @override
  String get ptUpGuardLegacyCodeLookupTitle => 'Backup pickup code lookup';

  @override
  String ptUpTkLiveDaysSection(int count) {
    return 'Live monthly check-in log ($count days)';
  }

  @override
  String get ptUpTeacherLeaveAlertCrossCheckMsg =>
      'Principal reviews leave requests — open the list to cross-check class attendance and meal counts.';

  @override
  String get ptUpTeacherLeaveAlertCrossCheckBtn => 'View & cross-check';

  @override
  String get ptUpPickerErrContactOrIdRequired => 'Enter phone or ID card to verify.';

  @override
  String get ptUpPickerErrNotVerified => 'Authorized pickers have not been verified by the school yet.';

  @override
  String get ptUpPickerErrLimitExceeded => 'Reached the maximum number of authorized pickers for this child.';

  @override
  String get ptUpPickerErrDuplicate => 'This picker already exists in the authorized list.';

  @override
  String get ptUpAttKitchenShortcut => 'Meals & kitchen';

  @override
  String get settingsRoleParent => 'Parent';

  @override
  String get settingsRoleTeacher => 'Teacher';

  @override
  String get settingsUsernameLabel => 'Username';

  @override
  String get settingsPhoneLabel => 'Phone';

  @override
  String get settingsEmailLabel => 'Email';

  @override
  String get settingsSchoolLabel => 'School';

  @override
  String get settingsSectionParent => 'Parent services';

  @override
  String get settingsSectionTeacher => 'Teacher workspace';

  @override
  String get settingsSectionPreferences => 'App preferences';

  @override
  String get settingsSectionSecuritySupport => 'Security & support';

  @override
  String get settingsPersonalProfile => 'Personal profile';

  @override
  String get settingsChildProfile => 'Child profile';

  @override
  String get settingsChildHealth => 'Health records';

  @override
  String get settingsProfileRequests => 'Profile update requests';

  @override
  String get settingsFeedback => 'School feedback';

  @override
  String get settingsTuition => 'Tuition';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsClassAnnouncements => 'Class announcements';

  @override
  String get settingsTimekeeping => 'Timekeeping';

  @override
  String get settingsSchedule => 'Work schedule';

  @override
  String get settingsTimesheets => 'Timesheets to confirm';

  @override
  String get settingsPayroll => 'Payroll';

  @override
  String get settingsStaffLeave => 'Personal leave requests';

  @override
  String get settingsInternalNotices => 'Internal notices';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsTextSizeSmall => 'Small';

  @override
  String get settingsTextSizeMedium => 'Medium';

  @override
  String get settingsTextSizeLarge => 'Large';

  @override
  String get settingsTextSizePreview => 'Kindexa accompanies your child every day';

  @override
  String get settingsHaptics => 'Haptic feedback';

  @override
  String get settingsHapticsSubtitle => 'Subtle vibration on key actions';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsSupport => 'Help & school contact';

  @override
  String get settingsSupportMessage =>
      'Your school directly provisions accounts, manages student and pickup records, and provides first-line support for parents and staff. Please contact your school office or leadership, or open the Support Center for detailed guidance.';

  @override
  String settingsSupportSchool(String name, String code) {
    return 'School: $name ($code)';
  }

  @override
  String settingsAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsPrivacyIntro =>
      'Privacy policy and child data protection disclosures for adult users (18+) accessing the Kindexa preschool platform within their school-assigned scope.';

  @override
  String get settingsPrivacyStorageTitle => 'What is stored on this device';

  @override
  String get settingsPrivacyStorageBody =>
      'Only your active session token (stored in hardware-backed OS Keychain / Encrypted Storage, excluded from cloud backup) and non-identifying display preferences (language, text size, haptics) are saved on your device.';

  @override
  String get settingsPrivacyNoCacheTitle => 'Sensitive records are not cached to disk';

  @override
  String get settingsPrivacyNoCacheBody =>
      'Student profiles, health and allergy records, pickup rosters, messages, payroll, and tuition figures reside in volatile memory only while the app is open, are shielded in the OS app switcher, and are wiped immediately on sign-out.';

  @override
  String get settingsPrivacyAccessTitle => 'Server-enforced access control';

  @override
  String get settingsPrivacyAccessBody =>
      'All traffic is encrypted over HTTPS/TLS and authorized by the school server per tenant, role, and assigned students or classrooms. The app contains no third-party advertising, no cross-app tracking, and never sells personal data.';

  @override
  String get settingsPrivacyContactTitle => 'Account and data requests';

  @override
  String get settingsPrivacyContactBody =>
      'Parents can submit student record corrections via Profile Update Requests in the app. To update access permissions, revoke lost devices, reset your password, or request account deletion, please contact the school office directly or use the official links below.';

  @override
  String get settingsPrivacyDeletionTitle => 'Data rights & account deletion';

  @override
  String get settingsPrivacyDeletionBody =>
      'Adult accounts (parents, teachers, staff) are provisioned exclusively by participating schools (no public self-registration): (1) Account lock/deactivation immediately suspends sign-in access across all devices while preserving records for reactivation; (2) Account deletion permanently removes personal sign-in account data following school verification. Official student enrollment, attendance, pickup, health, and accounting records remain retained by the school under statutory educational obligations and are not automatically erased when a parent account is locked or deleted.';

  @override
  String get settingsOfficialLinksTitle => 'Official school links';

  @override
  String get settingsOfficialLinksNotConfigured =>
      'Official online pages (Privacy Policy, Terms, Support, Account Deletion) are not yet configured. Please contact the school office for full documents.';

  @override
  String get settingsLinkPrivacyPolicy => 'Privacy Policy (Web)';

  @override
  String get settingsLinkTerms => 'Terms of Use (Web)';

  @override
  String get settingsLinkSupport => 'Support Center (Web)';

  @override
  String get settingsLinkAccountDeletion => 'Account deletion request (Web)';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsTermsIntro =>
      'Terms of use, child-safety rules, and non-medical disclaimers for adult parents/legal guardians and authorized school staff using Kindexa.';

  @override
  String get settingsTermsAccountsTitle => 'School-provisioned accounts (Adults 18+)';

  @override
  String get settingsTermsAccountsBody =>
      'This app is built exclusively for adults (parents/legal guardians and authorized preschool staff) using school-issued accounts; children do not sign in or use the app directly. Keep your credentials confidential, do not share accounts, and notify your school immediately if a device is lost.';

  @override
  String get settingsTermsMessagingTitle => 'Closed-ecosystem messaging & UGC moderation';

  @override
  String get settingsTermsMessagingBody =>
      'Messaging and feedback connect verified parents with assigned teachers or school leadership only. Harassment, threats, false statements, or unauthorized disclosure of child information are strictly prohibited; users can archive threads and report violations to school leadership for moderation, messaging suspension, or account revocation.';

  @override
  String get settingsTermsHealthDisclaimerTitle => 'Non-medical disclaimer for health records';

  @override
  String get settingsTermsHealthDisclaimerBody =>
      'Health notes, allergy flags, nutrition menus, growth logs, and daily care records are informational school records only and do NOT constitute a medical device, medical diagnosis, or clinical advice. Consult a qualified physician or emergency medical service for health concerns.';

  @override
  String get settingsTermsSupportTitle => 'Support & school contact';

  @override
  String get settingsTermsSupportBody =>
      'All technical support, record corrections, UGC content escalations, and personal data requests are handled through your school administration office and the Kindexa Support Center.';

  @override
  String get settingsMenuYourShortcuts => 'Your shortcuts';

  @override
  String get settingsMenuAllShortcuts => 'All shortcuts';

  @override
  String settingsMenuSearchResults(int count) {
    return 'Search results ($count)';
  }

  @override
  String settingsMenuSearchEmpty(String query) {
    return 'No items found for \"$query\".';
  }

  @override
  String settingsMenuSeeMore(int count) {
    return 'See more ($count)';
  }

  @override
  String get settingsMenuQuickSettings => 'Quick settings';

  @override
  String get settingsMenuSearchOpen => 'Search Menu';

  @override
  String get settingsMenuSearchClose => 'Close search';

  @override
  String get settingsMenuSearchHint => 'Search features';

  @override
  String get settingsMenuClearQuery => 'Clear search';

  @override
  String get settingsViewPersonalProfile => 'View personal profile';

  @override
  String get menuGroupDaily => 'Daily';

  @override
  String get menuGroupAttendance => 'Attendance';

  @override
  String get menuGroupNutrition => 'Nutrition';

  @override
  String get menuGroupMyClass => 'My class';

  @override
  String get menuGroupClassroom => 'Classroom';

  @override
  String get menuGroupClassAllergies => 'Class allergies';

  @override
  String get menuGroupOperations => 'Operations';

  @override
  String get menuGroupQuickAction => 'Quick review';

  @override
  String get menuGroupSchool => 'School';

  @override
  String get menuGroupAnalytics => 'Analytics';

  @override
  String get menuGroupAccounting => 'Accounting';

  @override
  String get menuGroupTuition => 'Tuition';

  @override
  String get menuGroupExpenses => 'Expenses';

  @override
  String get menuGroupReconciliation => 'Reconciliation';

  @override
  String get menuGroupServings => 'Servings';

  @override
  String get menuGroupFoodSamples => 'Food safety';

  @override
  String get menuGroupTasks => 'Tasks';

  @override
  String get menuGroupRecords => 'Records';

  @override
  String get menuGroupClassShifts => 'Classes & Shifts';

  @override
  String get menuGroupSchoolWide => 'School-wide';

  @override
  String get menuGroupInternal => 'Internal';

  @override
  String get menuGroupOverview => 'Overview';

  @override
  String get menuGroupVerification => 'Verification';

  @override
  String get menuGroupGateLog => 'Gate log';

  @override
  String get menuGroupSecurity => 'Security';

  @override
  String get menuGroupChildRecord => 'Child records';

  @override
  String get menuGroupHealthTracking => 'Health tracking';

  @override
  String get menuGroupAdmin => 'Administration';

  @override
  String get menuGroupSchoolContact => 'School contact';

  @override
  String get menuGroupFinance => 'Finance';

  @override
  String get menuGroupUpdates => 'New updates';

  @override
  String get menuGroupClassNews => 'Class news';

  @override
  String get menuGroupBoarding => 'Boarding';

  @override
  String get menuGroupTimekeeping => 'Timekeeping';

  @override
  String get menuGroupSchedule => 'Schedule';

  @override
  String get menuGroupTimesheets => 'Timesheets';

  @override
  String get menuGroupMyPayroll => 'My payroll';

  @override
  String get menuGroupPersonalLeave => 'Personal leave';

  @override
  String get menuGroupSchoolNews => 'School news';

  @override
  String get menuGroupInternalWork => 'Internal tasks';

  @override
  String get menuGroupClassComms => 'Class comms';

  @override
  String get menuGroupInbox => 'Inbox';

  @override
  String get menuGroupStudentsClass => 'Students & Class';

  @override
  String get menuShortcutStudents => 'Students';

  @override
  String get menuShortcutExpensesPayroll => 'Expenses & Payroll';

  @override
  String get menuShortcutKitchenToday => 'Kitchen today';

  @override
  String get menuShortcutKitchenSafety => 'Stock & Safety';

  @override
  String get menuShortcutPayrollNotices => 'Payroll & News';

  @override
  String get menuShortcutVisitorsGoods => 'Visitors & Goods';

  @override
  String get menuShortcutIncidentsShifts => 'Incidents & Shifts';

  @override
  String get menuShortcutMonthlyAttendance => 'Monthly attendance';

  @override
  String get menuShortcutMenuNutrition => 'Menu & Nutrition';

  @override
  String get menuShortcutAssignDeptTasks => 'Assign department tasks';

  @override
  String get menuShortcutPrincipalTasks => 'Principal tasks';

  @override
  String get menuShortcutClassAttendance => 'Class attendance';

  @override
  String get menuShortcutStudentPickups => 'Child pickups';

  @override
  String get menuShortcutClassMenuAllergies => 'Menu and allergies';

  @override
  String get menuShortcutStudentLeaves => 'Student leave requests';

  @override
  String get brandKitTitle => 'Kindexa Brand Kit';

  @override
  String get brandKitTabLogo => 'Logo';

  @override
  String get brandKitTabMascot => 'Mascot';

  @override
  String get brandKitTabGraphics => 'Graphics';

  @override
  String get brandKitTabBackgrounds => 'Backgrounds';

  @override
  String get brandKitHeroSubtitle =>
      'Full set of 83 PNG assets, seamless patterns, mascot, and official brand palette.';

  @override
  String get brandKitHeroReplayOnboarding => 'View Splash & Onboarding';

  @override
  String get brandKitSectionGlass => '3D Glass Illustrations & Lockups (10 PNG)';

  @override
  String get brandKitSectionLogoCore => 'Logo Suite & Sizes (19 PNG)';

  @override
  String get brandKitSectionMascotPose => 'Core Poses & Formats (8 PNG)';

  @override
  String get brandKitSectionMascotExpression => 'Mascot Expressions (9 PNG)';

  @override
  String get brandKitSectionMascotState => 'Status & 2D Logos (12 PNG)';

  @override
  String get brandKitSectionModules => 'App Module Icons (14 PNG)';

  @override
  String get brandKitSectionStickers => 'Decorative Graphic Stickers (8 PNG)';

  @override
  String get brandKitSectionPatterns => 'Seamless Repeating Patterns (3 PNG)';

  @override
  String get brandKitSectionBackgrounds => 'Backgrounds & Welcome Screens (8 images)';

  @override
  String get brandKitSectionPalette => 'Brand Color Palette';

  @override
  String get brandKitSectionPillLanguage => 'Label & Pill Language';

  @override
  String get brandKitLogoAppIconRounded => 'Rounded App Icon';

  @override
  String get brandKitLogoAppIconFullBleed => 'Full-Bleed App Icon';

  @override
  String get brandKitLogoGlass3d => '3D Glass';

  @override
  String get brandKitLogoFlat2d => '2D Flat';

  @override
  String get brandKitLogoMonoGreen => 'Mono Green';

  @override
  String get brandKitLogoMonoWhite => 'Mono White';

  @override
  String get brandKitLogoMonoBlack => 'Mono Black';

  @override
  String get brandKitLogoHorizontalLight => 'Horizontal Logo Light';

  @override
  String get brandKitLogoHorizontalDark => 'Horizontal Logo Dark';

  @override
  String get brandKitLogoHorizontalBlack => 'Horizontal Logo Black';

  @override
  String get brandKitLogoHorizontalWhite => 'Horizontal Logo White';

  @override
  String get brandKitLogoVerticalLight => 'Vertical Logo Light';

  @override
  String get brandKitLogoVerticalDark => 'Vertical Logo Dark';

  @override
  String get brandKitLogoVerticalBlack => 'Vertical Logo Black';

  @override
  String get brandKitLogoVerticalWhite => 'Vertical Logo White';

  @override
  String get brandKitLogoWordmarkLight => 'Wordmark Light';

  @override
  String get brandKitLogoWordmarkDark => 'Wordmark Dark';

  @override
  String get brandKitLogoWordmarkBlack => 'Wordmark Black';

  @override
  String get brandKitLogoWordmarkWhite => 'Wordmark White';

  @override
  String get brandKitGlassFullBody => '3D Sprout Full Body';

  @override
  String get brandKitGlassBadge => 'Kindexa Badge';

  @override
  String get brandKitGlassAppIconTransparent => '3D App Icon Transparent';

  @override
  String get brandKitGlassAppIconLight => '3D App Icon Light Bg';

  @override
  String get brandKitGlassHorizontal => '3D Horizontal Lockup';

  @override
  String get brandKitGlassVertical => '3D Vertical Lockup';

  @override
  String get brandKitRefChubby => 'Chubby Reference';

  @override
  String get brandKitRefFace => 'Face Reference';

  @override
  String get brandKitRefFullBody => 'Full Body Reference';

  @override
  String get brandKitRefHalfBody => 'Half Body Reference';

  @override
  String get brandKitPoseFace => 'Face';

  @override
  String get brandKitPoseHalfBody => 'Half Body';

  @override
  String get brandKitPoseFullBody => 'Full Body';

  @override
  String get brandKitPoseWave => 'Waving';

  @override
  String get brandKitPoseReading => 'Reading';

  @override
  String get brandKitPoseCelebrate => 'Celebrating';

  @override
  String get brandKitPoseHoldingHeart => 'Holding Heart';

  @override
  String get brandKitPoseSearching => 'Exploring';

  @override
  String get brandKitExpHappy => 'Happy';

  @override
  String get brandKitExpExcited => 'Excited';

  @override
  String get brandKitExpCurious => 'Curious';

  @override
  String get brandKitExpSleep => 'Sleepy';

  @override
  String get brandKitExpProud => 'Proud';

  @override
  String get brandKitExpShy => 'Shy';

  @override
  String get brandKitExpLove => 'Loving';

  @override
  String get brandKitExpSad => 'Mildly Sad';

  @override
  String get brandKitExpWink => 'Winking';

  @override
  String get brandKitStateEmpty => 'Empty State';

  @override
  String get brandKitStateError => 'Error State';

  @override
  String get brandKitStateLoading => 'Loading';

  @override
  String get brandKitStateNoResults => 'Not Found';

  @override
  String get brandKitStateOffline => 'Offline';

  @override
  String get brandKitStateSuccess => 'Success';

  @override
  String get brandKitLogoSquircle => 'Squircle Logo';

  @override
  String get brandKitLogoRoundLight => 'Round Logo Light';

  @override
  String get brandKitLogoRoundDark => 'Round Logo Dark';

  @override
  String get brandKitLogoSquare => 'Square Logo';

  @override
  String get brandKitLogoMonoGreen2d => '2D Mono Green';

  @override
  String get brandKitLogoMonoNavy2d => '2D Mono Navy';

  @override
  String get brandKitModAttendance => 'Attendance';

  @override
  String get brandKitModCalendar => 'Calendar / Leave';

  @override
  String get brandKitModFees => 'Tuition';

  @override
  String get brandKitModGallery => 'Photo Gallery';

  @override
  String get brandKitModGrowth => 'Growth';

  @override
  String get brandKitModHealth => 'Health';

  @override
  String get brandKitModHome => 'Home';

  @override
  String get brandKitModLearning => 'Learning';

  @override
  String get brandKitModMeal => 'Meals';

  @override
  String get brandKitModMessages => 'Messages';

  @override
  String get brandKitModNotifications => 'Notices';

  @override
  String get brandKitModProfile => 'Profile';

  @override
  String get brandKitModSchool => 'School';

  @override
  String get brandKitModSettings => 'Settings';

  @override
  String get brandKitStickerBook => 'Book';

  @override
  String get brandKitStickerCloud => 'Cloud';

  @override
  String get brandKitStickerFlower => 'Daisy';

  @override
  String get brandKitStickerHeart => 'Heart';

  @override
  String get brandKitStickerHills => 'Green Hills';

  @override
  String get brandKitStickerLeafPair => 'Sprout Pair';

  @override
  String get brandKitStickerStar => 'Star';

  @override
  String get brandKitStickerSun => 'Sun';

  @override
  String get brandKitPatternSprout => 'Sprout';

  @override
  String get brandKitPatternFlower => 'Sunflower';

  @override
  String get brandKitPatternCloud => 'Clouds';

  @override
  String get brandKitBgCartoonLight => 'Cartoon Light';

  @override
  String get brandKitBgCartoonDark => 'Cartoon Dark';

  @override
  String get brandKitBgMeadowLight => 'Meadow Light';

  @override
  String get brandKitBgStarryDark => 'Starry Night Dark';

  @override
  String get brandKitBgSplashWelcome => 'Welcome Splash';

  @override
  String get brandKitSwatchOwlGreen => 'Owl Green (CTA)';

  @override
  String get brandKitSwatchEelPrimary => 'Eel (Primary Text)';

  @override
  String get brandKitTagLearning => 'Learning';

  @override
  String get brandKitTagGrowth => 'Growth';

  @override
  String get brandKitTagNurturing => 'Nurturing';

  @override
  String get brandKitTagSafety => 'Safety';

  @override
  String get brandKitTagPlayful => 'Playful';

  @override
  String get rdMenuTeacherGroupClass => 'Class';

  @override
  String get rdMenuTeacherGroupCare => 'Care & nutrition';

  @override
  String get rdMenuTeacherGroupPersonal => 'Work and profile';

  @override
  String get rdMenuShortcutCareHistory => 'Care report history';

  @override
  String get rdMenuShortcutCareHistorySub => 'Review past class reports';

  @override
  String get settingsCheckForUpdates => 'Check for updates';

  @override
  String get settingsUpdateAvailableTitle => 'New version available';

  @override
  String get settingsUpdateAvailableMessage =>
      'A newer release of Kindexa is available. You can review the release details via the official link below.';

  @override
  String settingsUpdateCurrentBadge(String version) {
    return 'Current: $version';
  }

  @override
  String settingsUpdateNewBadge(String version) {
    return 'Latest: $version';
  }

  @override
  String get settingsUpdateReleaseNotesLabel => 'Release notes';

  @override
  String get settingsUpdateNoReleaseNotes => 'Stability and everyday experience improvements.';

  @override
  String get settingsUpdateReleaseUrlLabel => 'Official release link (HTTPS)';

  @override
  String get settingsUpdateRemindLater => 'Remind later';

  @override
  String get settingsUpdateNowAction => 'Update now';

  @override
  String get settingsUpdateCancelDownload => 'Cancel download';

  @override
  String get settingsUpdateInstallNowAction => 'Install update';

  @override
  String get settingsUpdateRetryAction => 'Retry update';

  @override
  String settingsUpdateDownloadingProgress(int percent) {
    return 'Downloading update $percent%';
  }

  @override
  String get settingsUpdateDownloadingIndeterminate => 'Downloading from the official server';

  @override
  String get settingsUpdateVerifying => 'Verifying update integrity and signature';

  @override
  String get settingsUpdateCancelled => 'Update download cancelled.';

  @override
  String get settingsUpdatePermissionRequired =>
      'Please allow installing updates from Kindexa in the Settings screen that opened. Installation will resume automatically when you return.';

  @override
  String get settingsUpdateInstallerLaunched =>
      'System installer opened. Tap \"Update\" on the Android prompt to finish.';

  @override
  String get settingsUpdateDownloadFailed =>
      'Could not download the update package. Please check your connection and try again.';

  @override
  String settingsUpdateUpToDate(String version) {
    return 'You are using the latest version ($version).';
  }

  @override
  String get settingsUpdateCheckFailed => 'Unable to check for updates right now. Please try again later.';

  @override
  String get settingsPushTitle => 'System push notifications';

  @override
  String get settingsPushStatusGranted => 'On-device alerts active while app is running';

  @override
  String get settingsPushStatusServerConnected => 'Connected to school notifications';

  @override
  String get settingsPushStatusDevTransportReady => 'On-device alerts active on this device';

  @override
  String get settingsPushRemoteUnavailableNote =>
      'Remote background alerts while the app is closed will activate once your school enables remote notifications.';

  @override
  String get settingsPushStatusDisabledApp => 'Paused in app settings';

  @override
  String get settingsPushStatusNotRequested => 'Permission not yet granted';

  @override
  String get settingsPushStatusDeniedOs => 'Blocked in device Settings — tap to open';

  @override
  String get settingsPushStatusUnsupported => 'Not supported on this platform';

  @override
  String get settingsPushChatChannel => 'Teacher & Parent messages';

  @override
  String get settingsPushChatChannelSub => 'On-device status-bar alert when new messages arrive about your child';

  @override
  String get settingsPushSchoolChannel => 'School & pickup alerts';

  @override
  String get settingsPushSchoolChannelSub => 'On-device status-bar alert for classroom notices and pickup updates';

  @override
  String get settingsPushGrantBtn => 'Grant permission';

  @override
  String get settingsPushOpenOsBtn => 'Open device notification settings';

  @override
  String get menuSectionSchoolCoordination => 'School coordination';

  @override
  String get menuSectionPrincipalLeadership => 'Leadership & school comms';

  @override
  String get menuSectionPersonalHr => 'Timekeeping & personal HR';

  @override
  String get settingsSectionAccountSecurity => 'Account & security';

  @override
  String get settingsSectionSupportLegal => 'Support & legal';

  @override
  String get menuSubParentAttendance => 'Monthly attendance & absences';

  @override
  String get menuSubParentNutrition => 'Daily meals & weekly nutrition';

  @override
  String get menuSubParentLeave => 'Submit leave notice to teachers';

  @override
  String get menuSubParentClassNews => 'Classroom updates from teachers';

  @override
  String get menuSubChildProfile => 'Student details & class history';

  @override
  String get menuSubChildHealth => 'Growth metrics & allergy alerts';

  @override
  String get menuSubProfileRequests => 'Request student record updates';

  @override
  String get menuSubTuition => 'Invoices, receipts & payment history';

  @override
  String get menuSubNotifications => 'School alerts & system reminders';

  @override
  String get menuSubFeedback => 'Send feedback to school leadership';

  @override
  String get menuSubCareBook => 'Daily meals, naps & activity log';

  @override
  String get menuSubParentPickup => 'Authorized guardians & pickup OTP';

  @override
  String get menuSubMessages => 'Direct in-app messaging';

  @override
  String get menuSubClassAttendance => 'Roll call, late arrivals & absences';

  @override
  String get menuSubTeacherPickups => 'Verify guardians & child handover';

  @override
  String get menuSubStudentLeaves => 'Review parent-submitted leave notes';

  @override
  String get menuSubTeacherClassNews => 'Post class news & parent updates';

  @override
  String get menuSubClassAllergies => 'Meal servings & allergy warnings';

  @override
  String get menuSubAssignedTasks => 'Assigned tasks & progress updates';

  @override
  String get menuSubAssignDeptTasks => 'Assign & track department tasks';

  @override
  String get menuSubPrincipalClassNews => 'Monitor announcements across classes';

  @override
  String get menuSubInternalNotices => 'Internal memos & staff bulletins';

  @override
  String get menuSubTimekeeping => 'Clock in/out & attendance adjustments';

  @override
  String get menuSubSchedule => 'Weekly shifts & duty schedule';

  @override
  String get menuSubTimesheets => 'Review & confirm monthly timesheets';

  @override
  String get menuSubStaffLeave => 'Submit & track personal leave';

  @override
  String get menuSubPayroll => 'Monthly salary & allowance breakdown';

  @override
  String get menuSubTabDestination => 'Open main workspace tab';

  @override
  String get shellBackAgainToExit => 'Swipe or press back again to exit the app';

  @override
  String get settingsOpenExternalLink => 'Open web page';

  @override
  String get settingsExternalLinkOpenFailed => 'Could not open external browser. You can copy the link instead.';

  @override
  String get settingsDataRightsRowTitle => 'Data rights, account lock & deletion';

  @override
  String get settingsDataRightsRowSubtitle => 'Account lock vs personal data deletion & school record retention';

  @override
  String get settingsPrivacyLockOutcomeTitle => '1. Temporary account lock / access revocation';

  @override
  String get settingsPrivacyLockOutcomeBody =>
      'Immediately revokes active sessions across all devices (for lost devices or temporary leave) and can be restored after school office verification.';

  @override
  String get settingsPrivacyEraseOutcomeTitle => '2. Personal account deletion & statutory retention';

  @override
  String get settingsPrivacyEraseOutcomeBody =>
      'Removes personal user-account data after identity verification. Mandatory educational and financial records (student roster, attendance, child handovers, tuition receipts) remain retained under statutory school obligations.';

  @override
  String get settingsPrivacySummaryBadge => 'No Ads · No Cross-App Tracking · Child Data Protection Compliant';

  @override
  String get settingsPrivacyCategoriesTitle => 'Data categories processed & purposes';

  @override
  String get settingsPrivacyCategoriesBody =>
      'Your school acts as the educational Data Controller; the app transmits and displays data solely for school operations (App Functionality): (1) School-issued adult account & contact details; (2) Student profiles, attendance, leave notes & authorized pickup/OTP records; (3) Daily care logs, nutrition, growth metrics & allergy alerts; (4) In-app messages & school feedback; (5) Read-only tuition statements and staff timekeeping/payroll records (sensitive numbers masked by default); (6) Push installation identifier (FID) only when you opt in to notifications.';

  @override
  String get settingsPrivacyChildrenTitle => 'Child data protection & adult audience (18+)';

  @override
  String get settingsPrivacyChildrenBody =>
      'Kindexa is designed solely for adult parents/legal guardians and school staff (18+); children never create accounts or sign in directly. Child records are never used for advertising, third-party behavioral analytics, or external AI training. The app collects no biometric templates from personal phones (staff timekeeping screens only reference school-gate hardware device IDs).';

  @override
  String get settingsPrivacyPermissionsTitle => 'Minimal device permissions';

  @override
  String get settingsPrivacyPermissionsBody =>
      'The app uses only encrypted HTTPS network access, optional OS push notifications (which you can disable anytime in device Settings), and subtle haptic feedback. It never requests Contacts, background Location, Microphone, SMS, or broad file-storage permissions.';

  @override
  String get settingsTermsPickupSafetyTitle => 'Child handover safety & guardian verification';

  @override
  String get settingsTermsPickupSafetyBody =>
      'Parents/guardians must safeguard pickup OTP codes and maintain accurate authorized-picker details. To protect preschool children, teachers and gate security are authorized to inspect physical government IDs and decline handover whenever identity verification is incomplete.';

  @override
  String get settingsTermsTuitionTitle => 'Tuition statements & in-person school services';

  @override
  String get settingsTermsTuitionBody =>
      'The app is free to download and offers no paid digital subscriptions or in-app purchases. Tuition statements and receipts shown to parents are read-only references for real-world educational services delivered at the school.';

  @override
  String get settingsTermsLiabilityTitle => 'Intellectual property & institutional data accuracy';

  @override
  String get settingsTermsLiabilityBody =>
      'The Kindexa software, interface, and brand assets remain the intellectual property of the platform provider. Educational records, menus, announcements, and financial receipts within each tenant are managed and verified by the respective school under applicable law.';

  @override
  String get settingsSupportPageTitle => 'Support Center';

  @override
  String get settingsSupportIntro =>
      'Guidance on school-provisioned accounts, child handover safety, content reporting, and personal data rights on Kindexa.';

  @override
  String get settingsSupportPublicSchoolNotice =>
      'Each participating preschool independently manages its own parent, student, and staff accounts. Once signed in, the app displays the exact campus name and school code managing your account.';

  @override
  String get settingsSupportAccountTitle => 'Accounts, passwords & lost-device revocation';

  @override
  String get settingsSupportAccountBody =>
      'Accounts are issued by your school office by role. You can change your password or use \"Log out of all devices\" under Account & Security if a phone is lost or replaced; for password resets or account unlocks, contact your school administrator.';

  @override
  String get settingsSupportSafetyPickupTitle => 'Student records, allergies & pickup verification';

  @override
  String get settingsSupportSafetyPickupBody =>
      'To update medical notes, food allergies, or authorized pickup delegates, submit a request in the app or notify your homeroom teacher and school office directly so changes are verified before mealtime or dismissal.';

  @override
  String get settingsSupportUgcTitle => 'Reporting inappropriate messages & community safety';

  @override
  String get settingsSupportUgcBody =>
      'If you encounter inappropriate messages or conduct, archive the conversation in the app and report it immediately to school leadership for moderation and messaging suspension without interrupting emergency safety alerts.';

  @override
  String get settingsSupportDataRightsTitle => 'Data rights, account deletion & safe diagnostics';

  @override
  String get settingsSupportDataRightsBody =>
      'You may request data access, corrections, emergency account lock, or personal account deletion under applicable data-protection law. For connectivity issues, open \"Technical Diagnostics\" in Menu to share a redacted, zero-PII fault code with support.';

  @override
  String get settingsOpenSupportCenter => 'Open Support Center';

  @override
  String get settingsLegalCrossLinksTitle => 'Related legal & support documents';

  @override
  String get settingsHomeWidgetsTitle => 'Home screen widgets';

  @override
  String get settingsHomeWidgetsSubtitle => 'Glance at attendance, pickup & class roster on your home screen';

  @override
  String get settingsHomeWidgetsSheetIntro =>
      'Widgets adapt automatically to your signed-in Parent or Teacher account, hide sensitive OTP/medical notes, and wipe clean on sign-out.';

  @override
  String get settingsHomeWidgetTodayTitle => 'Today Card (4×2)';

  @override
  String get settingsHomeWidgetTodayDesc =>
      'Shows attendance, pickup schedule or class headcount with 2 quick-action buttons.';

  @override
  String get settingsHomeWidgetCompactTitle => 'Compact Tile (2×2)';

  @override
  String get settingsHomeWidgetCompactDesc =>
      'Compact square tile showing your child\'s live status or class headcount.';

  @override
  String get settingsHomeWidgetPinBtn => 'Pin to home screen';

  @override
  String get settingsHomeWidgetPinSent => 'Requested to pin the widget to your home screen.';

  @override
  String get settingsHomeWidgetManualGuide =>
      'Tip: You can also press and hold an empty area on your phone\'s home screen -> tap Widgets (+) -> choose Kindexa.';

  @override
  String homeWidgetCareLine(String summary) {
    return 'Meals/Nap: $summary';
  }

  @override
  String get homeWidgetCarePending => 'Care log: No updates posted yet today';

  @override
  String get homeWidgetPickupPending => 'Pickup: Not scheduled for today';

  @override
  String homeWidgetTeacherPresentMetric(int present, int total) {
    return '$present/$total present';
  }

  @override
  String homeWidgetTeacherPickupLine(int waiting, int departed, int absent) {
    return 'Waiting: $waiting · Picked up: $departed · Absent: $absent';
  }

  @override
  String homeWidgetTeacherUnmarkedLine(int count) {
    return '$count students not marked yet';
  }

  @override
  String get homeWidgetTeacherCareSent => 'Class care report: Sent today';

  @override
  String get homeWidgetTeacherCarePending => 'Class care report: Not sent yet';

  @override
  String homeWidgetStaffReadyLine(String role) {
    return 'Tap to open $role workspace';
  }

  @override
  String homeWidgetUpdatedShort(String time) {
    return 'Updated $time';
  }

  @override
  String get homeWidgetPrivacyBadge => 'Updated';

  @override
  String get homeWidgetPrivacyOpenToView => 'Tap to view today';

  @override
  String get homeWidgetPrivacyProtectedNote => 'Private info hidden';

  @override
  String get payrollTitle => 'Payslip';

  @override
  String payrollPeriodLabel(int month, int year) {
    return '$month/$year';
  }

  @override
  String get payrollEmptyTitle => 'No payslip available';

  @override
  String get payrollEmptyMessage => 'No confirmed payslip found for this period.';

  @override
  String get payrollNetSalary => 'Net salary';

  @override
  String get payrollBaseSalary => 'Base salary';

  @override
  String get payrollWorkDays => 'Workdays';

  @override
  String payrollWorkDaysValue(String actual, String standard) {
    return '$actual / $standard days';
  }

  @override
  String get payrollOvertimePay => 'Overtime pay';

  @override
  String get payrollAllowancesSection => 'Allowances';

  @override
  String get payrollAllowancePosition => 'Position allowance';

  @override
  String get payrollAllowanceLunch => 'Lunch allowance';

  @override
  String get payrollAllowanceOther => 'Other allowances';

  @override
  String get payrollAllowanceTotal => 'Total allowances';

  @override
  String get payrollDeductionsSection => 'Deductions';

  @override
  String get payrollDeductionInsurance => 'Insurance';

  @override
  String get payrollDeductionAdvance => 'Salary advance';

  @override
  String get payrollDeductionOther => 'Other deductions';

  @override
  String get payrollDeductionTotal => 'Total deductions';

  @override
  String get payrollDetailsSection => 'Payment details';

  @override
  String get payrollPaymentMethod => 'Payment method';

  @override
  String get payrollMethodCash => 'Cash';

  @override
  String get payrollMethodBank => 'Bank transfer';

  @override
  String get payrollPaymentRef => 'Reference';

  @override
  String get payrollPaidAt => 'Paid on';

  @override
  String get payrollStatusPaid => 'Paid';

  @override
  String get payrollStatusConfirmed => 'Confirmed';

  @override
  String get payrollStatusReviewed => 'Reviewed';

  @override
  String get payrollStatusDraft => 'Draft';

  @override
  String get payrollPrivacyNote => 'Payslip details stay in memory only and are never cached to disk.';

  @override
  String get staffLeaveTitle => 'Leave requests';

  @override
  String get staffLeaveCreateTitle => 'New Leave Request';

  @override
  String get staffLeaveNewButton => 'Request leave';

  @override
  String get staffLeaveEmptyTitle => 'No leave requests';

  @override
  String get staffLeaveEmptyMessage => 'You have not submitted any leave requests yet.';

  @override
  String get staffLeaveTypeLabel => 'Leave type';

  @override
  String get staffLeaveTypeAnnual => 'Annual leave';

  @override
  String get staffLeaveTypeSick => 'Sick leave';

  @override
  String get staffLeaveTypeMaternity => 'Maternity leave';

  @override
  String get staffLeaveTypePersonal => 'Personal leave';

  @override
  String get staffLeaveTypeUnpaid => 'Unpaid leave';

  @override
  String get staffLeaveTypeCompensatory => 'Compensatory leave';

  @override
  String get staffLeaveStartDate => 'Start date';

  @override
  String get staffLeaveEndDate => 'End date';

  @override
  String staffLeaveDaysCount(String days) {
    return '$days workdays';
  }

  @override
  String get staffLeaveReason => 'Reason';

  @override
  String get staffLeaveReasonLengthError => 'Reason must be between 5 and 500 characters.';

  @override
  String get staffLeaveDateOrderError => 'End date must be on or after start date.';

  @override
  String get staffLeaveNoEmployeeError => 'Linked employee record not found. Please retry or contact HR.';

  @override
  String get staffLeaveSubmit => 'Submit leave request';

  @override
  String get staffLeaveSubmitSuccess => 'Sent for approval.';

  @override
  String get staffLeaveRejectionReason => 'Rejection reason';

  @override
  String get staffLeaveApprovedBy => 'Reviewed by';

  @override
  String get staffLeaveReviewTitle => 'Review leave request';

  @override
  String get staffLeaveReviewSubtitle =>
      'Please confirm the leave type, dates, and reason before submitting for approval.';

  @override
  String get staffLeaveReviewPeriod => 'Leave period';

  @override
  String get staffLeaveReviewTotalDays => 'Total days';

  @override
  String staffLeaveTotalDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: '$days days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get staffTasksCompleteDialogTitle => 'Report task completion';

  @override
  String get staffTasksCompleteResultLabel => 'Result (optional)';

  @override
  String get staffTasksCompleteConfirmAction => 'Confirm completion';

  @override
  String get staffTasksReviewDialogTitle => 'Request department revision';

  @override
  String get staffTasksReviewNoteLabel => 'Review instructions';

  @override
  String get staffTasksReviewSendAction => 'Send request';

  @override
  String get staffTasksAssignFab => 'Assign task';

  @override
  String get staffTasksExecutiveTopBar => 'Department task assignments';

  @override
  String get staffTasksStaffTopBar => 'Principal tasks';

  @override
  String get staffTasksEmptyTitle => 'No tasks yet';

  @override
  String get staffTasksEmptyExecutiveMessage => 'Tap \"Assign task\" to create a new task for a department.';

  @override
  String get staffTasksEmptyStaffMessage => 'Your department currently has no new tasks to handle.';

  @override
  String get staffTasksHeroEyebrow => 'INTERNAL TASKS';

  @override
  String get staffTasksHeroExecutiveTitle => 'Coordinate department tasks';

  @override
  String get staffTasksHeroStaffTitle => 'Tasks from the Principal';

  @override
  String get staffTasksHeroExecutiveSubtitle => 'Track progress, assign new tasks, and request revisions when needed.';

  @override
  String get staffTasksHeroStaffSubtitle => 'Accept assigned work and submit completion updates.';

  @override
  String staffTasksFilterAllCount(int count) {
    return 'All ($count)';
  }

  @override
  String staffTasksFilterTodayCount(int count) {
    return 'Today ($count)';
  }

  @override
  String staffTasksFilterOverdueCount(int count) {
    return 'Overdue ($count)';
  }

  @override
  String get staffTasksFilterAllStatuses => 'All statuses';

  @override
  String get staffTasksFilterEmptyTitle => 'No matching tasks';

  @override
  String get staffTasksFilterEmptyMessage => 'Try another timeframe or clear the filter to view all tasks.';

  @override
  String staffTasksDetailListHeader(int count) {
    return 'Task details ($count)';
  }

  @override
  String get staffTasksCreateTitle => 'Assign task to department';

  @override
  String get staffTasksCreateTitleLabel => 'Task title *';

  @override
  String get staffTasksCreateTitleHint => 'e.g. Complete monthly records';

  @override
  String get staffTasksCreateDepartmentLabel => 'Assigned department';

  @override
  String get staffTasksCreateAssigneeLabel => 'Assignee (optional)';

  @override
  String get staffTasksCreateWholeDepartment => 'Assign whole department';

  @override
  String get staffTasksCreatePriorityLabel => 'Priority';

  @override
  String get staffTasksCreatePickDueDate => 'Select due date (optional)';

  @override
  String staffTasksCreateDueDateValue(String date) {
    return 'Due date: $date';
  }

  @override
  String get staffTasksCreateDescriptionLabel => 'Details';

  @override
  String get staffTasksCreateDescriptionHint => 'Requirements, deliverables, or notes...';

  @override
  String get staffTasksCreateSubmitAction => 'Assign task now';

  @override
  String get staffTasksStatPending => 'Pending';

  @override
  String get staffTasksStatActive => 'In progress';

  @override
  String get staffTasksStatCompleted => 'Completed';

  @override
  String get staffTasksProgressTitle => 'Task progress';

  @override
  String staffTasksProgressSummary(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get staffTasksMeterReview => 'Review';

  @override
  String get staffTasksMeterPending => 'Pending';

  @override
  String get staffTasksChecklistTitle => 'Priority tasks';

  @override
  String get staffTasksChecklistDetailSubtitle => 'Task status';

  @override
  String get staffTasksChecklistExecutiveSubtitle => 'Track completion status across departments';

  @override
  String get staffTasksChecklistStaffSubtitle => 'Tap an active task to accept or report completion';

  @override
  String get staffTasksChecklistAllDone => 'All tasks in this list are completed';

  @override
  String staffTasksDueShort(String date) {
    return 'Due $date';
  }

  @override
  String staffTasksDepartmentMeta(String department) {
    return 'Department: $department';
  }

  @override
  String staffTasksAssignedByMeta(String name) {
    return 'Assigned by: $name';
  }

  @override
  String staffTasksDueColon(String date) {
    return 'Due: $date';
  }

  @override
  String staffTasksResultReportMeta(String note) {
    return 'Reported result: $note';
  }

  @override
  String get staffTasksActionAccept => 'Accept';

  @override
  String get staffTasksActionReportComplete => 'Report complete';

  @override
  String get staffTasksActionRequestReview => 'Request review';

  @override
  String get staffTasksOverdueBadge => 'Overdue';

  @override
  String get staffTasksFieldDepartment => 'Department';

  @override
  String get staffTasksFieldAssignedBy => 'Assigned by';

  @override
  String get staffTasksFieldAssignee => 'Assignee';

  @override
  String get staffTasksFieldCreatedAt => 'Created';

  @override
  String get staffTasksFieldDueDate => 'Due date';

  @override
  String staffTasksDueDateOverdue(String date) {
    return '$date (Overdue)';
  }

  @override
  String get staffTasksResultReportTitle => 'Reported result';

  @override
  String get staffTasksHistoryTitle => 'Activity history';

  @override
  String get rdTaskAllPriorities => 'All priorities';

  @override
  String get rdTaskPriorityNormal => 'Normal';

  @override
  String get rdTaskPriorityHigh => 'High';

  @override
  String get rdTaskPriorityUrgent => 'Urgent';

  @override
  String get rdTaskOpenInternalNotices => 'Internal notices';

  @override
  String get timekeepingTitle => 'Timekeeping';

  @override
  String get timekeepingRecordsTab => 'Attendance';

  @override
  String get timekeepingCorrectionsTab => 'Adjustments';

  @override
  String get timekeepingEmptyRecords => 'No recent timekeeping records.';

  @override
  String get timekeepingEmptyCorrections => 'No timekeeping adjustment requests yet.';

  @override
  String get timekeepingCheckIn => 'Check-in';

  @override
  String get timekeepingCheckOut => 'Check-out';

  @override
  String timekeepingWorkdayValue(String days) {
    return '$days day(s)';
  }

  @override
  String get timekeepingFinalized => 'Finalized';

  @override
  String get timekeepingIncomplete => 'Incomplete';

  @override
  String timekeepingLateMinutes(int minutes) {
    return 'Late ${minutes}m';
  }

  @override
  String timekeepingEarlyMinutes(int minutes) {
    return 'Left early ${minutes}m';
  }

  @override
  String timekeepingOvertimeMinutes(int minutes) {
    return 'OT ${minutes}m';
  }

  @override
  String get timekeepingAddCorrection => 'Request adjustment';

  @override
  String get timekeepingCorrectionTitle => 'Timekeeping Adjustment';

  @override
  String get timekeepingCorrectionDate => 'Work date';

  @override
  String get timekeepingCorrectionType => 'Adjustment type';

  @override
  String get timekeepingMissingCheckIn => 'Missing check-in';

  @override
  String get timekeepingMissingCheckOut => 'Missing check-out';

  @override
  String get timekeepingRequestedTime => 'Requested time';

  @override
  String get timekeepingCorrectionReason => 'Reason';

  @override
  String get timekeepingCorrectionSubmitted => 'Adjustment request submitted for approval.';

  @override
  String get timekeepingStatusDraft => 'Draft';

  @override
  String get timekeepingStatusExpired => 'Expired';

  @override
  String get timekeepingStatusRevoked => 'Revoked';

  @override
  String get timekeepingScheduleTitle => 'My Schedule';

  @override
  String get timekeepingScheduleEmpty => 'No assignments scheduled for this date.';

  @override
  String get timekeepingClassroomsSection => 'Assigned classes';

  @override
  String get timekeepingShiftsSection => 'Work shifts';

  @override
  String get timekeepingReplacementsSection => 'Cover / replacements';

  @override
  String get timekeepingDutiesSection => 'Duties';

  @override
  String get timekeepingCoveringBadge => 'Covering';

  @override
  String get timekeepingDayOffBadge => 'Off day';

  @override
  String get timekeepingQuotaSufficient => 'Staffed';

  @override
  String get timekeepingQuotaShortage => 'Shortage';

  @override
  String get timekeepingQuotaSurplus => 'Surplus';

  @override
  String timekeepingReplacingLabel(String name) {
    return 'Covering for $name';
  }

  @override
  String get timekeepingTimesheetsTitle => 'Monthly Timesheets';

  @override
  String get timekeepingTimesheetsEmpty => 'No timesheets published yet.';

  @override
  String timekeepingTimesheetPeriod(String period) {
    return 'Period $period';
  }

  @override
  String timekeepingTimesheetTotalDays(String days) {
    return 'Total: $days workdays';
  }

  @override
  String timekeepingTimesheetRevision(int revision) {
    return 'Revision #$revision';
  }

  @override
  String get timekeepingTimesheetDisputed => 'Disputed';

  @override
  String get timekeepingTimesheetConfirmed => 'Confirmed';

  @override
  String get timekeepingTimesheetConfirmAction => 'Confirm';

  @override
  String get timekeepingTimesheetDisputeAction => 'Report issue';

  @override
  String get timekeepingTimesheetConfirmTitle => 'Confirm timesheet?';

  @override
  String timekeepingTimesheetConfirmMessage(String period) {
    return 'Confirm that your recorded workdays for $period are accurate?';
  }

  @override
  String get timekeepingTimesheetDisputeTitle => 'Report timesheet issue';

  @override
  String get timekeepingTimesheetDisputeLabel => 'Details to review';

  @override
  String get timekeepingTimesheetDisputeConfirmTitle => 'Send feedback to HR?';

  @override
  String timekeepingTimesheetDisputeConfirmMessage(String period) {
    return 'Your feedback for period $period will be sent to HR for review.';
  }

  @override
  String get timekeepingTimesheetResponded => 'Timesheet response submitted.';

  @override
  String timekeepingTimesheetShowDays(int count) {
    return 'View $count days';
  }

  @override
  String get timekeepingTimesheetYourNote => 'Your feedback';

  @override
  String get timekeepingNoticesTitle => 'Internal Notices';

  @override
  String get timekeepingNoticesEmpty => 'No internal notices yet.';

  @override
  String get timekeepingNoticeCategoryShift => 'Shift';

  @override
  String get timekeepingNoticeCategoryMeeting => 'Meeting';

  @override
  String get timekeepingNoticeCategoryGeneral => 'General';

  @override
  String get timekeepingNoticeCategoryDirective => 'Directive';

  @override
  String get timekeepingNoticePriorityUrgent => 'Urgent';

  @override
  String get timekeepingNoticePriorityHigh => 'Important';

  @override
  String get timekeepingNoticeLocation => 'Location';

  @override
  String get timekeepingNoticeEventTime => 'Event time';

  @override
  String get timekeepingLoadMore => 'Load more';

  @override
  String get timekeepingRoleAll => 'Whole school';

  @override
  String get timekeepingRoleTeacher => 'Teachers';

  @override
  String get timekeepingRolePrincipal => 'Principal\'s office';

  @override
  String get timekeepingRoleHr => 'HR';

  @override
  String get timekeepingRoleAccountant => 'Accounting';

  @override
  String get timekeepingRoleChef => 'Kitchen / Nutrition';

  @override
  String get timekeepingRoleGuard => 'Security';

  @override
  String get timekeepingRoleParent => 'Parents';

  @override
  String get timekeepingRoleAdmin => 'Admin';

  @override
  String get timekeepingSourceBiometric => 'Biometric device';

  @override
  String get timekeepingSourceManual => 'Manual';

  @override
  String get timekeepingSourceCorrection => 'Correction';

  @override
  String get timekeepingSourceMerged => 'Merged';

  @override
  String rdTkDayDetailTitle(String dateLabel) {
    return 'Workday $dateLabel';
  }

  @override
  String get rdTkDayNoRecord => 'No timekeeping record for this date yet.';

  @override
  String get rdTkDayOffOrLeave => 'Day off / No scheduled shift.';

  @override
  String get rdTkDayIncompleteHint =>
      'Missing check-in/out or discrepancy detected — you can submit an adjustment request.';

  @override
  String get rdTkQuickExplainBtn => 'Request adjustment for this day';

  @override
  String get rdTkAdjSectionTitle => 'Attendance adjustment requests';

  @override
  String get rdTkAdjSaveDraftBtn => 'Save draft';

  @override
  String get rdTkAdjSubmitBtn => 'Submit for approval';

  @override
  String get rdTkAdjEditBtn => 'Edit request';

  @override
  String get rdTkAdjCancelBtn => 'Cancel request';

  @override
  String get rdTkAdjCancelReasonLabel => 'Cancellation reason';

  @override
  String rdTkAdjCompare(String oldTime, String newTime) {
    return 'Recorded: $oldTime → Proposed: $newTime';
  }

  @override
  String get rdTkAdjStatusDraft => 'Draft';

  @override
  String get rdTkScheduleWeekPrev => 'Previous week';

  @override
  String get rdTkScheduleWeekNext => 'Next week';

  @override
  String get rdTkScheduleMainBadge => 'Primary schedule';

  @override
  String get rdTkScheduleSubBadge => 'Substitute duty';

  @override
  String get rdTkScheduleShiftDetailTitle => 'Shift details';

  @override
  String get rdTkScheduleSchoolNotices => 'Staff notices';

  @override
  String tkLiveCalendarTitle(int month, int year) {
    return 'Live attendance summary $month/$year';
  }

  @override
  String tkLiveCalendarSummary(String totalCong, int standardDays, int presentDays, String hours) {
    return 'Workdays: $totalCong/$standardDays · Present ${presentDays}d · Hours ${hours}h';
  }

  @override
  String tkLiveCalendarLeaves(String paidLeave, String unpaidLeave) {
    return 'Paid leave: ${paidLeave}d · Unpaid leave: ${unpaidLeave}d';
  }

  @override
  String get studentsSwitchChild => 'Choose child';

  @override
  String get studentsNoChildren => 'This account is not linked to any student. Please contact the school.';

  @override
  String get studentsLoadChildrenError => 'Could not load your children';

  @override
  String get teacherHomeTitle => 'Today';

  @override
  String get teacherHomeNotificationsTooltip => 'Notifications';

  @override
  String teacherHomeNotificationsUnread(int count) {
    return 'Notifications ($count unread)';
  }

  @override
  String get teacherHomeQuickActionsTitle => 'Quick actions';

  @override
  String get teacherHomeQuickAttendance => 'Attendance';

  @override
  String get teacherHomeQuickCare => 'Care book';

  @override
  String get teacherHomeQuickPickups => 'Pickups';

  @override
  String get teacherHomeQuickAnnouncement => 'Class notice';

  @override
  String get teacherHomeQuickMenu => 'Menu';

  @override
  String get teacherHomeQuickTimekeeping => 'Timekeeping';

  @override
  String get teacherHomeClassOverviewTitle => 'Class overview';

  @override
  String get teacherHomeOpenAttendance => 'Attendance';

  @override
  String teacherHomeTotalStudents(int count) {
    return 'Total: $count';
  }

  @override
  String teacherHomeNotRecordedCount(int count) {
    return 'Not recorded: $count';
  }

  @override
  String get teacherHomePickupTitle => 'Pickups today';

  @override
  String get teacherHomePickupDeparted => 'Picked up';

  @override
  String get teacherHomePickupWaiting => 'Waiting';

  @override
  String teacherHomePickupPresentSummary(int present, int total) {
    return 'Present today: $present/$total students';
  }

  @override
  String get teacherHomePendingLeavesTitle => 'Pending leave requests';

  @override
  String teacherHomePendingLeavesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending requests (view only)',
      one: '1 pending request (view only)',
    );
    return '$_temp0';
  }

  @override
  String get teacherHomeNoPendingLeaves => 'No pending leave requests for this class.';

  @override
  String get teacherHomeDietaryAlertsTitle => 'Class dietary alerts';

  @override
  String get teacherHomeOpenMenu => 'View menu';

  @override
  String teacherHomeDietaryAlertsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students with allergy / medical alerts',
      one: '1 student with allergy / medical alert',
    );
    return '$_temp0';
  }

  @override
  String get teacherHomeNoDietaryAlerts => 'No dietary alerts in this class.';

  @override
  String get teacherHomeTasksTitle => 'Action items';

  @override
  String get teacherHomeNoTasks => 'No operational action items right now.';

  @override
  String get teacherHomeRoleLabel => 'Teacher';

  @override
  String teacherHomeEyebrow(String date) {
    return '$date · Teacher';
  }

  @override
  String get teacherHomeSubtitle => 'Track attendance, daily care, and pickups today';

  @override
  String get teacherHomeTodayAttendanceEyebrow => 'TODAY\'S ATTENDANCE';

  @override
  String teacherHomePresentCountLabel(int present, int total) {
    return '$present/$total present';
  }

  @override
  String get teacherHomePresentSuffix => 'present';

  @override
  String teacherHomeStudentsFraction(int recorded, int total) {
    return '$recorded/$total recorded';
  }

  @override
  String teacherHomeStudentsCountChip(int count) {
    return '$count recorded';
  }

  @override
  String get teacherHomeCompleteBadge => 'Full';

  @override
  String get teacherHomeAttendanceCompleted => 'Attendance completed for today';

  @override
  String get teacherHomeNoStudentsYet => 'No students assigned to this class yet';

  @override
  String get teacherHomeChecklistTitle => 'Today\'s checklist';

  @override
  String teacherHomeChecklistRemaining(int count) {
    return '$count tasks remaining';
  }

  @override
  String get teacherHomeChecklistAttendanceTitle => 'Morning attendance';

  @override
  String teacherHomeChecklistAttendanceSubtitle(int recorded, int total) {
    return '$recorded/$total recorded';
  }

  @override
  String get teacherHomeChecklistAttendanceFallback => 'Open class attendance sheet';

  @override
  String get teacherHomeChecklistCareTitle => 'Log daily care';

  @override
  String get teacherHomeChecklistCareSubtitle => 'Update meals, naps, and activities for parents';

  @override
  String get teacherHomeChecklistPickupTitle => 'Confirm pickups';

  @override
  String get teacherHomeChecklistPickupFallback => 'Verify authorized pickers and hand over safely';

  @override
  String get teacherHomeTagDone => 'Done';

  @override
  String teacherHomeTagRemaining(int count) {
    return '$count left';
  }

  @override
  String get teacherHomeTagTodo => 'To do';

  @override
  String get teacherHomeTagOpen => 'Open';

  @override
  String teacherHomeTagWaiting(int count) {
    return '$count waiting';
  }

  @override
  String get teacherHomeQuickSectionTitle => 'Quick actions';

  @override
  String get teacherHomeQuickClassMenu => 'Class menu';

  @override
  String get teacherHomeQuickLeaveRequests => 'Leave requests';

  @override
  String get teacherHomeQuickStudentList => 'Students';

  @override
  String get teacherHomeQuickWorkSchedule => 'Schedule';

  @override
  String get teacherHomePickupVerifyHint => 'Verify the picker\'s identity before handover';

  @override
  String get teacherHomePendingLeavesNotice =>
      'The Principal approves leave requests; view here to plan class attendance.';

  @override
  String get teacherHomeDietaryLoadFailed => 'Allergy alerts failed · Tap to reload';

  @override
  String teacherHomeDietaryLoadFailedWithError(String error) {
    return '$error Please reload before mealtime.';
  }

  @override
  String get teacherHomeNoDietaryAlertsSubtitle => 'No active allergy alerts recorded';

  @override
  String get teacherHomeDietaryCheckPortions => 'Double-check meal portions today.';

  @override
  String teacherHomeDietaryAvoid(String allergens) {
    return 'Avoid: $allergens';
  }

  @override
  String get teacherHomeDietaryDetailsLabel => 'Affected students';

  @override
  String get teacherHomeOperationalFallbackTitle => 'Operational reminder';

  @override
  String get teacherHomeOperationalFallbackBody => 'Review today\'s classroom tasks.';

  @override
  String get teacherHomeOperationalOpenAction => 'Open';

  @override
  String teacherHomeDietaryHighDangerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Severe allergy: $count students',
      one: 'Severe allergy: 1 student',
    );
    return '$_temp0';
  }

  @override
  String get tuitionTitle => 'Tuition';

  @override
  String get tuitionDetailTitle => 'Invoice details';

  @override
  String get tuitionSummaryDueLabel => 'Balance due';

  @override
  String get tuitionSummaryAllPaid => 'Paid in full';

  @override
  String tuitionSummaryUnpaidCount(int count) {
    return '$count unpaid invoices';
  }

  @override
  String get tuitionReadOnlyNotice =>
      'Tuition details are read-only. Please contact the school office for payment instructions.';

  @override
  String get tuitionEmptyTitle => 'No tuition invoices';

  @override
  String get tuitionEmptyMessage => 'Your child\'s tuition invoices will appear here once issued by the school.';

  @override
  String tuitionPeriod(String period) {
    return 'Period $period';
  }

  @override
  String get tuitionPeriodLabel => 'Billing period';

  @override
  String get tuitionTotalAmount => 'Total';

  @override
  String get tuitionPaidAmount => 'Paid';

  @override
  String get tuitionRemainingAmount => 'Remaining';

  @override
  String get tuitionDueDate => 'Due date';

  @override
  String get tuitionBreakdownTitle => 'Fee breakdown';

  @override
  String get tuitionBaseFee => 'Base tuition';

  @override
  String get tuitionMealFee => 'Meal fee';

  @override
  String get tuitionBusFee => 'Bus fee';

  @override
  String get tuitionExtraFee => 'Extra fee';

  @override
  String get tuitionDiscount => 'Discount';

  @override
  String get tuitionPaymentsTitle => 'Payment history';

  @override
  String get tuitionPaymentsEmpty => 'No payments yet';

  @override
  String get tuitionTapToViewReceipt => 'Tap to view receipt';

  @override
  String get tuitionAdjustmentsTitle => 'Invoice adjustments';

  @override
  String get tuitionAdjustmentsEmpty => 'No adjustments for this invoice.';

  @override
  String get tuitionAdjustmentDiscount => 'Discount';

  @override
  String get tuitionAdjustmentSurcharge => 'Surcharge';

  @override
  String get tuitionAdjustmentRefund => 'Refund';

  @override
  String get tuitionReceiptTitle => 'Payment receipt';

  @override
  String get tuitionReceiptNumber => 'Receipt number';

  @override
  String get tuitionReceiptPaidAt => 'Paid at';

  @override
  String get tuitionReceiptMethod => 'Method';

  @override
  String get tuitionReceiptTxnRef => 'Transaction ref';

  @override
  String get tuitionReceiptAmount => 'Amount paid';

  @override
  String get tuitionReceiptStudent => 'Student';

  @override
  String get tuitionReceiptClass => 'Class';

  @override
  String get tuitionMethodCash => 'Cash';

  @override
  String get tuitionMethodBankTransfer => 'Bank transfer';

  @override
  String get tuitionMethodEwallet => 'E-wallet';

  @override
  String get tuitionMethodOther => 'Other';

  @override
  String get tuitionStatusOverdue => 'Overdue';

  @override
  String get tuitionHeroEyebrow => 'School finance';

  @override
  String get tuitionHeroTitle => 'Tuition overview';

  @override
  String get tuitionHeroSubtitle => 'Remaining on filtered invoices';

  @override
  String get tuitionHeroNeedsReconcile => 'Balance due';

  @override
  String get tuitionHeroSettled => 'All settled';

  @override
  String get tuitionStatTotal => 'Total invoices';

  @override
  String get tuitionStatUnpaid => 'Unpaid';

  @override
  String get tuitionStatPaid => 'Paid';

  @override
  String tuitionFilterAllCount(int count) {
    return 'All ($count)';
  }

  @override
  String tuitionFilterUnpaidCount(int count) {
    return 'Unpaid ($count)';
  }

  @override
  String tuitionFilterPaidCount(int count) {
    return 'Paid ($count)';
  }

  @override
  String get tuitionInvoiceListHeader => 'Invoice list';

  @override
  String get tuitionEmptyFilterTitle => 'No matching invoices';

  @override
  String get tuitionEmptyFilterMessage => 'Try another status or clear the filter to view all invoices.';

  @override
  String get tuitionGuideSectionHeader => 'Guide & fee breakdown';

  @override
  String tuitionBreakdownAccordionTitle(String period) {
    return 'Fee breakdown ($period)';
  }

  @override
  String tuitionBreakdownTotalSubtitle(String amount) {
    return 'Total $amount';
  }

  @override
  String get tuitionPaymentGuideTitle => 'Payment & receipt guide';

  @override
  String get tuitionPaymentGuideSubtitle => 'Read-only lookup; reconcile directly with accounting';

  @override
  String get tuitionDueDateNoteTitle => 'Due dates & digital receipts';

  @override
  String get tuitionDueDateNoteSubtitle => 'Updates after the school confirms receipt';

  @override
  String get tuitionDueDateNoteBody =>
      'Tap any invoice in the list to view full payment history, adjustments, and official payment receipts.';

  @override
  String get tuitionCopyReceiptNumber => 'Copy receipt number';

  @override
  String get tuitionCopyTxnRef => 'Copy transaction reference';

  @override
  String get rdTuitionAllPeriods => 'All periods';

  @override
  String get rdTuitionPaidAmount => 'Paid';

  @override
  String get tuitionTransferMemoLabel => 'Suggested transfer memo';

  @override
  String get tuitionCopyTransferMemo => 'Copy transfer memo';

  @override
  String tuitionCopiedTransferMemo(String memo) {
    return 'Copied transfer memo: $memo';
  }
}
