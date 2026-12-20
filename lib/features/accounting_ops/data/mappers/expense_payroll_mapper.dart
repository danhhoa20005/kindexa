import '../../../../core/network/api_response.dart';
import '../../domain/entities/expense_payroll_entities.dart';

/// Mapper DTO → Domain cho chi mua sắm, chi vận hành và bảng lương tháng.
///
/// SECURITY (HN-014): Mọi trường tiền tệ dùng `requireMoney`/`optionalMoney`.
abstract final class ExpensePayrollMapper {
  static double _nonNegativeWorkDays(JsonMap json, String key, [double fallback = 0]) {
    final v = json[key];
    if (v == null) return fallback;
    if (v is num) {
      final d = v.toDouble();
      return (!d.isFinite || d < 0) ? fallback : d;
    }
    if (v is String) {
      final trimmed = v.trim();
      if (trimmed.isEmpty) return fallback;
      final parsed = double.tryParse(trimmed);
      return (parsed == null || !parsed.isFinite || parsed < 0) ? fallback : parsed;
    }
    return fallback;
  }

  static AccountantSalaryConfigEntry salaryConfigFromJson(JsonMap json) {
    final cfg = json.obj('salaryConfig');
    return AccountantSalaryConfigEntry(
      employeeId: json.id('_id') ?? json.strOr('id'),
      employeeCode: json.strOr('employeeCode'),
      fullName: json.strOr('fullName'),
      position: json.strOr('position'),
      departmentName: json.strOr('departmentName'),
      campus: json.strOr('campus'),
      baseSalary: cfg?.optionalNonNegativeMoney('baseSalary', 0) ?? json.optionalNonNegativeMoney('baseSalary', 0),
      positionAllowance:
          cfg?.optionalNonNegativeMoney('positionAllowance', 0) ??
          json.optionalNonNegativeMoney('positionAllowance', 0),
      lunchAllowance:
          cfg?.optionalNonNegativeMoney('lunchAllowance', 0) ?? json.optionalNonNegativeMoney('lunchAllowance', 0),
      standardWorkDays: cfg?.intOr('standardWorkDays', 26) ?? json.intOr('standardWorkDays', 26),
    );
  }

  static ExpenseOrderItem expenseOrderFromJson(JsonMap json) => ExpenseOrderItem(
    id: json.str('_id') ?? json.strOr('id'),
    orderCode: json.strOr('orderCode'),
    supplierName: json.strOr('supplierName'),
    totalAmount: json.requireNonNegativeMoney('totalAmount'),
    paidAmount: json.optionalNonNegativeMoney('paidAmount'),
    orderDate: json.dateTime('orderDate'),
    status: json.strOr('status', 'unknown'),
  );

  static PurchaseExpenseRecord purchaseExpenseFromJson(JsonMap json) => PurchaseExpenseRecord(
    id: json.str('_id') ?? json.strOr('id'),
    orderId: json.id('orderId') ?? '',
    orderCode: json.strOr('orderCode'),
    supplierName: json.strOr('supplierName'),
    amount: json.requireNonNegativeMoney('amount'),
    paidAt: json.dateTime('paidAt'),
    method: json.strOr('method', 'cash'),
    transactionRef: json.strOr('transactionRef'),
    documentNumber: json.strOr('documentNumber'),
    note: json.strOr('note'),
    recordedByName: json.strOr('recordedByName'),
  );

  static PurchaseExpensePageData purchaseExpensePageFromJson(JsonMap root) {
    final items = root.objList('data').map(purchaseExpenseFromJson).toList(growable: false);
    final summary = root.obj('summary');
    return PurchaseExpensePageData(
      items: items,
      count: summary?.intOr('count') ?? items.length,
      total: summary?.optionalNonNegativeMoney('total') ?? 0,
    );
  }

  static OperatingExpenseRequestItem operatingRequestFromJson(JsonMap json) => OperatingExpenseRequestItem(
    id: json.str('_id') ?? json.strOr('id'),
    category: json.strOr('category', 'other'),
    payee: json.strOr('payee'),
    description: json.strOr('description'),
    amount: json.requireNonNegativeMoney('amount'),
    status: json.strOr('status', 'pending'),
    requestedByName: json.strOr('requestedByName'),
    reviewedByName: json.strOr('reviewedByName'),
    reviewedAt: json.dateTime('reviewedAt'),
    reviewNote: json.strOr('reviewNote'),
    paidByName: json.strOr('paidByName'),
    paidAt: json.dateTime('paidAt'),
    createdAt: json.dateTime('createdAt'),
  );

  static OperatingExpenseRecord operatingExpenseFromJson(JsonMap json) => OperatingExpenseRecord(
    id: json.str('_id') ?? json.strOr('id'),
    category: json.strOr('category', 'other'),
    payee: json.strOr('payee'),
    description: json.strOr('description'),
    amount: json.requireNonNegativeMoney('amount'),
    paidAt: json.dateTime('paidAt'),
    method: json.strOr('method', 'cash'),
    transactionRef: json.strOr('transactionRef'),
    documentNumber: json.strOr('documentNumber'),
    approvalReference: json.strOr('approvalReference'),
    note: json.strOr('note'),
    recordedByName: json.strOr('recordedByName'),
  );

  static OperatingExpensePageData operatingExpensePageFromJson(JsonMap root) {
    final items = root.objList('data').map(operatingExpenseFromJson).toList(growable: false);
    final summary = root.obj('summary');
    return OperatingExpensePageData(
      items: items,
      count: summary?.intOr('count') ?? items.length,
      total: summary?.optionalNonNegativeMoney('total') ?? 0,
    );
  }

  static PayrollRecord payrollFromJson(JsonMap json) {
    final allowances = json.obj('allowances');
    final deductions = json.obj('deductions');
    final empObj = json.obj('employeeId');
    return PayrollRecord(
      id: json.str('_id') ?? json.strOr('id'),
      employeeId: json.id('employeeId') ?? '',
      employeeCode: json.str('employeeCode') ?? empObj?.strOr('employeeCode') ?? '',
      employeeName: json.str('employeeName') ?? empObj?.strOr('fullName') ?? '',
      departmentName: json.strOr('departmentName'),
      position: json.str('position') ?? empObj?.strOr('position') ?? '',
      payrollRole: json.strOr('payrollRole'),
      month: json.intOr('month'),
      year: json.intOr('year'),
      baseSalary: json.requireNonNegativeMoney('baseSalary'),
      standardWorkDays: json.intOr('standardWorkDays', 26),
      actualWorkDays: _nonNegativeWorkDays(json, 'actualWorkDays'),
      paidLeaveDays: _nonNegativeWorkDays(json, 'paidLeaveDays'),
      unpaidLeaveDays: _nonNegativeWorkDays(json, 'unpaidLeaveDays'),
      overtimeMinutes: json.intOr('overtimeMinutes'),
      overtimePay: json.optionalNonNegativeMoney('overtimePay'),
      positionAllowance: allowances?.optionalNonNegativeMoney('position') ?? 0,
      lunchAllowance: allowances?.optionalNonNegativeMoney('lunch') ?? 0,
      otherAllowance: allowances?.optionalNonNegativeMoney('other') ?? 0,
      insuranceDeduction: deductions?.optionalNonNegativeMoney('insurance') ?? 0,
      advancePayment: deductions?.optionalNonNegativeMoney('advancePayment') ?? 0,
      otherDeduction: deductions?.optionalNonNegativeMoney('other') ?? 0,
      insuranceConfirmed: json.boolOr('insuranceConfirmed'),
      insuranceBasisNote: json.strOr('insuranceBasisNote'),
      deductionShortfall: json.optionalNonNegativeMoney('deductionShortfall'),
      grossSalary: json.optionalNonNegativeMoney('grossSalary'),
      netSalary: json.requireNonNegativeMoney('netSalary'),
      status: json.strOr('status', 'draft'),
      paidAt: json.dateTime('paidAt'),
      paymentMethod: json.strOr('paymentMethod'),
      paymentReference: json.strOr('paymentReference'),
      note: json.strOr('note'),
    );
  }

  static PayrollMonthSummary payrollMonthSummaryFromJson(JsonMap data) {
    final payrolls = data.objList('payrolls').map(payrollFromJson).toList(growable: false);
    final summary = data.obj('summary');
    return PayrollMonthSummary(
      payrolls: payrolls,
      totalEmployees: summary?.intOr('totalEmployees') ?? payrolls.length,
      totalNet: summary?.optionalNonNegativeMoney('totalNet') ?? 0,
      salaryReviewCount: summary?.intOr('salaryReviewCount') ?? 0,
    );
  }
}
