import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../mappers/expense_payroll_mapper.dart';

/// Nguồn dữ liệu từ xa cho Bảng lương, Chi mua sắm và Chi vận hành.
class AccountingExpensesDatasource {
  AccountingExpensesDatasource(this._client, {String Function()? idempotencyKeyGenerator})
    : _nextKey = idempotencyKeyGenerator ?? generateIdempotencyKey;

  final ApiClient _client;
  final String Function() _nextKey;

  Map<String, String> _idempotencyHeader([String? pinnedKey]) {
    final trimmed = pinnedKey?.trim();
    return {'Idempotency-Key': (trimmed != null && trimmed.isNotEmpty) ? trimmed : _nextKey()};
  }

  Future<PayrollMonthSummary> getPayrollByMonth({
    required int month,
    required int year,
    Cancellation? cancellation,
  }) async {
    final body = await _client.get(
      ApiEndpoints.hrPayroll,
      query: {'month': month, 'year': year},
      cancellation: cancellation,
    );
    return ExpensePayrollMapper.payrollMonthSummaryFromJson(requireDataMap(body));
  }

  /// Kế toán tính/cập nhật bảng lương nháp tháng (`POST /hr/payroll/generate` — `7bdc44cd`).
  Future<String> generateMonthlyPayroll({required int month, required int year}) async {
    final body = await _client.post(ApiEndpoints.hrPayrollGenerate, body: {'month': month, 'year': year});
    return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pAcctPayrollGeneratedSuccess());
  }

  /// Kế toán tra cứu định mức lương hợp đồng toàn trường (`GET /timekeeping/payroll-salary-configs`).
  Future<List<AccountantSalaryConfigEntry>> getSalaryConfigs({Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.payrollSalaryConfigs, cancellation: cancellation);
    return requireDataList(body).map(ExpensePayrollMapper.salaryConfigFromJson).toList(growable: false);
  }

  /// Kế toán cập nhật định mức lương hợp đồng một nhân sự (`PATCH /timekeeping/payroll-salary-configs/:employeeId`).
  Future<void> updateSalaryConfig(UpdateSalaryConfigInput input) async {
    await _client.patch(
      ApiEndpoints.payrollSalaryConfigByEmployee(input.employeeId),
      body: {
        'baseSalary': input.baseSalary,
        'positionAllowance': input.positionAllowance,
        'lunchAllowance': input.lunchAllowance,
        'standardWorkDays': input.standardWorkDays,
      },
    );
  }

  Future<PayrollRecord> updatePayrollAdjustments(PayrollAdjustmentInput input) async {
    final body = await _client.patch(
      ApiEndpoints.hrPayrollAdjustments(input.payrollId),
      body: {
        'allowances': {'other': input.otherAllowance},
        'deductions': {
          'insurance': input.insuranceDeduction,
          'advancePayment': input.advancePayment,
          'other': input.otherDeduction,
        },
        'insuranceConfirmed': input.insuranceConfirmed,
        'insuranceBasisNote': input.insuranceBasisNote.trim(),
        'note': input.note.trim(),
      },
    );
    return ExpensePayrollMapper.payrollFromJson(requireDataMap(body));
  }

  /// Kế toán chuyển bảng lương nháp sang `reviewed` (chờ Hiệu trưởng xác nhận).
  Future<PayrollRecord> markPayrollReviewed(String payrollId) async {
    final body = await _client.patch(ApiEndpoints.hrPayrollStatus(payrollId), body: {'status': 'reviewed'});
    return ExpensePayrollMapper.payrollFromJson(requireDataMap(body));
  }

  /// Kế toán ghi nhận chi trả bảng lương đã xác nhận (`confirmed → paid`).
  Future<PayrollRecord> markPayrollPaid(PayrollPayInput input) async {
    final body = await _client.patch(
      ApiEndpoints.hrPayrollStatus(input.payrollId),
      body: {
        'status': 'paid',
        'paidDate': input.paidDate,
        'paymentMethod': input.paymentMethod,
        'paymentReference': input.paymentReference.trim(),
      },
    );
    return ExpensePayrollMapper.payrollFromJson(requireDataMap(body));
  }

  /// SECURITY: Luôn dùng `GET /finance/expense-orders` (KHÔNG gọi `/procurement/orders`).
  Future<List<ExpenseOrderItem>> getExpenseOrders({Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.financeExpenseOrders, cancellation: cancellation);
    return requireDataList(body).map(ExpensePayrollMapper.expenseOrderFromJson).toList(growable: false);
  }

  Future<PurchaseExpensePageData> getPurchaseExpenses(
    String periodKey, {
    int page = 1,
    Cancellation? cancellation,
  }) async {
    final body = await _client.get(
      ApiEndpoints.financeExpenses,
      query: {'period': periodKey, 'page': page},
      cancellation: cancellation,
    );
    return ExpensePayrollMapper.purchaseExpensePageFromJson(requireMap(body));
  }

  /// SECURITY: Luôn gửi header `Idempotency-Key` (ghim cố định theo phiên modal) trên `POST /finance/expenses`.
  Future<void> recordPurchaseExpense(RecordPurchaseExpenseInput input) async {
    await _client.post(
      ApiEndpoints.financeExpenses,
      headers: _idempotencyHeader(input.idempotencyKey),
      body: {
        'orderId': input.orderId,
        'amount': input.amount,
        'paidAt': input.paidAt,
        'method': input.method,
        'documentNumber': input.documentNumber.trim(),
        if (input.transactionRef.trim().isNotEmpty) 'transactionRef': input.transactionRef.trim(),
        if (input.note.trim().isNotEmpty) 'note': input.note.trim(),
      },
    );
  }

  Future<List<OperatingExpenseRequestItem>> getOperatingExpenseRequests({
    String status = 'all',
    int page = 1,
    Cancellation? cancellation,
  }) async {
    final cleanStatus = status.trim().toLowerCase();
    // Backend `operatingExpenseController.js:28-29` chỉ nhận `active` hoặc `all`.
    final wireStatus = cleanStatus == 'all' ? 'all' : 'active';
    final body = await _client.get(
      ApiEndpoints.operatingExpenseRequests,
      query: {'status': wireStatus, 'page': page},
      cancellation: cancellation,
    );
    final items = requireDataList(body).map(ExpensePayrollMapper.operatingRequestFromJson).toList(growable: false);
    if (cleanStatus != 'all' && cleanStatus != 'active' && cleanStatus.isNotEmpty) {
      return items.where((e) => e.status == cleanStatus).toList(growable: false);
    }
    return items;
  }

  /// SECURITY: Luôn gửi header `Idempotency-Key` (ghim cố định theo phiên modal) trên `POST /finance/operating-expense-requests`.
  Future<void> createOperatingExpenseRequest(CreateOperatingRequestInput input) async {
    await _client.post(
      ApiEndpoints.operatingExpenseRequests,
      headers: _idempotencyHeader(input.idempotencyKey),
      body: {
        'category': input.category,
        'payee': input.payee.trim(),
        'description': input.description.trim(),
        'amount': input.amount,
      },
    );
  }

  Future<OperatingExpensePageData> getOperatingExpenses(
    String monthKey, {
    int page = 1,
    Cancellation? cancellation,
  }) async {
    final body = await _client.get(
      ApiEndpoints.operatingExpenses,
      query: {'month': monthKey, 'page': page},
      cancellation: cancellation,
    );
    return ExpensePayrollMapper.operatingExpensePageFromJson(requireMap(body));
  }

  /// SECURITY: Luôn gửi header `Idempotency-Key` (ghim cố định theo phiên modal) trên `POST /finance/operating-expenses`.
  Future<void> recordOperatingExpense(RecordOperatingExpenseInput input) async {
    await _client.post(
      ApiEndpoints.operatingExpenses,
      headers: _idempotencyHeader(input.idempotencyKey),
      body: {
        'requestId': input.requestId,
        'paidAt': input.paidAt,
        'method': input.method,
        'documentNumber': input.documentNumber.trim(),
        if (input.transactionRef.trim().isNotEmpty) 'transactionRef': input.transactionRef.trim(),
        if (input.note.trim().isNotEmpty) 'note': input.note.trim(),
      },
    );
  }
}
