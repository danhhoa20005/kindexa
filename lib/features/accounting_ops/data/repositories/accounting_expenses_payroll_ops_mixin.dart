import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import 'accounting_ops_base.dart';

/// Mixin triển khai nhóm nghiệp vụ Bảng lương, Chi mua hàng & Chi vận hành của Kế toán.
mixin AccountingExpensesPayrollOpsMixin on AccountingOpsBaseRepository {
  @override
  Future<Result<PayrollMonthSummary>> getPayrollByMonth({
    required int month,
    required int year,
    Cancellation? cancellation,
  }) {
    return guardResult(() => expensesSource.getPayrollByMonth(month: month, year: year, cancellation: cancellation));
  }

  @override
  Future<Result<String>> generateMonthlyPayroll({required int month, required int year}) {
    return guardResult(() => expensesSource.generateMonthlyPayroll(month: month, year: year));
  }

  @override
  Future<Result<List<AccountantSalaryConfigEntry>>> getSalaryConfigs({Cancellation? cancellation}) {
    return guardResult(() => expensesSource.getSalaryConfigs(cancellation: cancellation));
  }

  @override
  Future<Result<void>> updateSalaryConfig(UpdateSalaryConfigInput input) {
    return guardResult(() => expensesSource.updateSalaryConfig(input));
  }

  @override
  Future<Result<PayrollRecord>> updatePayrollAdjustments(PayrollAdjustmentInput input) {
    return guardResult(() => expensesSource.updatePayrollAdjustments(input));
  }

  @override
  Future<Result<PayrollRecord>> markPayrollReviewed(String payrollId) {
    return guardResult(() => expensesSource.markPayrollReviewed(payrollId));
  }

  @override
  Future<Result<PayrollRecord>> markPayrollPaid(PayrollPayInput input) {
    return guardResult(() => expensesSource.markPayrollPaid(input));
  }

  @override
  Future<Result<List<ExpenseOrderItem>>> getExpenseOrders({Cancellation? cancellation}) {
    return guardResult(() => expensesSource.getExpenseOrders(cancellation: cancellation));
  }

  @override
  Future<Result<PurchaseExpensePageData>> getPurchaseExpenses(
    String periodKey, {
    int page = 1,
    Cancellation? cancellation,
  }) {
    return guardResult(() => expensesSource.getPurchaseExpenses(periodKey, page: page, cancellation: cancellation));
  }

  @override
  Future<Result<void>> recordPurchaseExpense(RecordPurchaseExpenseInput input) {
    return guardResult(() => expensesSource.recordPurchaseExpense(input));
  }

  @override
  Future<Result<List<OperatingExpenseRequestItem>>> getOperatingExpenseRequests({
    String status = 'all',
    int page = 1,
    Cancellation? cancellation,
  }) {
    return guardResult(
      () => expensesSource.getOperatingExpenseRequests(status: status, page: page, cancellation: cancellation),
    );
  }

  @override
  Future<Result<void>> createOperatingExpenseRequest(CreateOperatingRequestInput input) {
    return guardResult(() => expensesSource.createOperatingExpenseRequest(input));
  }

  @override
  Future<Result<OperatingExpensePageData>> getOperatingExpenses(
    String monthKey, {
    int page = 1,
    Cancellation? cancellation,
  }) {
    return guardResult(() => expensesSource.getOperatingExpenses(monthKey, page: page, cancellation: cancellation));
  }

  @override
  Future<Result<void>> recordOperatingExpense(RecordOperatingExpenseInput input) {
    return guardResult(() => expensesSource.recordOperatingExpense(input));
  }
}
