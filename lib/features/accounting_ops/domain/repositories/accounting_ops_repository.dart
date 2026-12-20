import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/accounting_inputs.dart';
import '../entities/accounting_period.dart';
import '../entities/cashbook_audit_entities.dart';
import '../entities/expense_payroll_entities.dart';
import '../entities/tuition_ops_entities.dart';

/// Hợp đồng truy cập dữ liệu nghiệp vụ Kế toán Tài chính & Bảng lương.
///
/// SECURITY:
/// - Chỉ dùng `/finance/classrooms` (KHÔNG gọi `/classrooms` hay `/students`).
/// - Chỉ dùng `/finance/expense-orders` và `/finance/procurement-overview` (KHÔNG gọi `/procurement/*`).
/// - Mọi thao tác chi/thu tiền gửi kèm header `Idempotency-Key`.
/// - Nhật ký HR luôn truyền `category: 'payroll'`.
abstract interface class AccountingOpsRepository {
  // ── Tổng quan & Kỳ kế toán ──────────────────────────────────────────────────
  Future<Result<AccountingPeriodInfo>> getAccountingPeriod(String monthKey, {Cancellation? cancellation});
  Future<Result<FinanceReportSummary>> getFinanceReport(String periodKey, {Cancellation? cancellation});
  Future<Result<ProcurementOverview>> getProcurementOverview(String periodKey, {Cancellation? cancellation});
  Future<Result<AccountingSummaryReport>> getAccountingSummary(String monthKey, {Cancellation? cancellation});
  Future<Result<List<FinanceClassroom>>> getFinanceClassrooms({Cancellation? cancellation});

  // ── Học phí, Hóa đơn, Biểu phí, Công nợ & Hoàn phí ─────────────────────────
  Future<Result<InvoicePageData>> getInvoices({
    required String periodKey,
    String? classroomId,
    String? status,
    String? search,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  });

  Future<Result<void>> recordPayment(RecordPaymentInput input);
  Future<Result<void>> adjustInvoice(InvoiceAdjustmentInput input);
  Future<Result<List<InvoicePaymentRecord>>> getInvoicePayments(String invoiceId, {Cancellation? cancellation});
  Future<Result<InvoiceReceiptDetail>> getPaymentReceipt(String paymentId, {Cancellation? cancellation});
  Future<Result<BulkTuitionPreview>> previewBulkTuition(BulkTuitionInput input);
  Future<Result<String>> createBulkTuition(BulkTuitionInput input);

  Future<Result<DebtReportData>> getDebtReport({
    required String periodKey,
    String? classroomId,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  });
  Future<Result<DebtRemindResult>> sendDebtReminders({
    required String periodKey,
    String? classroomId,
    bool overdueOnly = false,
  });

  Future<Result<List<FeeScheduleEntry>>> getFeeSchedules(String periodKey, {Cancellation? cancellation});
  Future<Result<FeeScheduleEntry>> saveFeeSchedule(FeeScheduleInput input);
  Future<Result<void>> deleteFeeSchedule(String scheduleId);

  Future<Result<List<TuitionRefundEntry>>> getRefundRequests({String? invoiceId, Cancellation? cancellation});
  Future<Result<void>> createRefundRequest(CreateRefundInput input);
  Future<Result<void>> payRefundRequest(PayRefundInput input);

  // ── Bảng lương & Chi phí ────────────────────────────────────────────────────
  Future<Result<PayrollMonthSummary>> getPayrollByMonth({
    required int month,
    required int year,
    Cancellation? cancellation,
  });
  Future<Result<String>> generateMonthlyPayroll({required int month, required int year});
  Future<Result<List<AccountantSalaryConfigEntry>>> getSalaryConfigs({Cancellation? cancellation});
  Future<Result<void>> updateSalaryConfig(UpdateSalaryConfigInput input);
  Future<Result<PayrollRecord>> updatePayrollAdjustments(PayrollAdjustmentInput input);
  Future<Result<PayrollRecord>> markPayrollReviewed(String payrollId);
  Future<Result<PayrollRecord>> markPayrollPaid(PayrollPayInput input);

  Future<Result<List<ExpenseOrderItem>>> getExpenseOrders({Cancellation? cancellation});
  Future<Result<PurchaseExpensePageData>> getPurchaseExpenses(
    String periodKey, {
    int page = 1,
    Cancellation? cancellation,
  });
  Future<Result<void>> recordPurchaseExpense(RecordPurchaseExpenseInput input);

  Future<Result<List<OperatingExpenseRequestItem>>> getOperatingExpenseRequests({
    String status = 'all',
    int page = 1,
    Cancellation? cancellation,
  });
  Future<Result<void>> createOperatingExpenseRequest(CreateOperatingRequestInput input);
  Future<Result<OperatingExpensePageData>> getOperatingExpenses(
    String monthKey, {
    int page = 1,
    Cancellation? cancellation,
  });
  Future<Result<void>> recordOperatingExpense(RecordOperatingExpenseInput input);

  // ── Sổ quỹ, Đối soát & Nhật ký lương ────────────────────────────────────────
  Future<Result<CashbookSnapshot>> getCashbook({
    required String fromDateKey,
    required String toDateKey,
    int page = 1,
    Cancellation? cancellation,
  });
  Future<Result<String>> saveDailyReconciliation(DailyReconciliationInput input);
  Future<Result<PayrollAuditPageData>> getPayrollAuditLogs({int page = 1, Cancellation? cancellation});
}
