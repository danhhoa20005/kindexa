import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_pending_queue_event.dart';
part 'accountant_pending_queue_state.dart';

typedef _QueueBundle = (
  Result<List<TuitionRefundEntry>>,
  Result<List<ExpenseOrderItem>>,
  Result<List<OperatingExpenseRequestItem>>,
  Result<PayrollMonthSummary>,
  Result<CashbookSnapshot>,
  Result<AccountingPeriodInfo>,
  Result<DebtReportData>,
  Result<AccountingSummaryReport>,
);

/// BLoC gom hàng đợi giải ngân thực tế (`AC05`) và cảnh báo tài chính trung tính (`AC10`).
class AccountantPendingQueueBloc extends Bloc<AccountantPendingQueueEvent, AccountantPendingQueueState> {
  AccountantPendingQueueBloc(this._repo) : super(AccountantPendingQueueState()) {
    on<AccountantPendingQueueLoaded>(_onLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _repo;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(AccountantPendingQueueLoaded event, Emitter<AccountantPendingQueueState> emit) async {
    final clearPeriod = event.month != state.month;
    emit(
      state.copyWith(
        month: event.month,
        status: LoadStatus.loading,
        clearPeriodInfo: clearPeriod,
        failedSources: const [],
        clearFailure: true,
      ),
    );
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final m = event.month;
    final bundle = await (
      _repo.getRefundRequests(cancellation: c),
      _repo.getExpenseOrders(cancellation: c),
      _repo.getOperatingExpenseRequests(status: 'approved', cancellation: c),
      _repo.getPayrollByMonth(month: m.month, year: m.year, cancellation: c),
      _repo.getCashbook(fromDateKey: m.fromDateKey, toDateKey: m.toDateKey, cancellation: c),
      _repo.getAccountingPeriod(m.monthKey, cancellation: c),
      _repo.getDebtReport(periodKey: m.periodKey, limit: 50, cancellation: c),
      _repo.getAccountingSummary(m.monthKey, cancellation: c),
    ).wait;
    if (emit.isDone) return;

    final next = _buildNextState(bundle);
    if (next != null) emit(next);
  }

  AccountantPendingQueueState? _buildNextState(_QueueBundle bundle) {
    final allFailures = _extractFailures(bundle);
    if (allFailures.any((f) => f is CancelledFailure)) return null;

    final failed = _collectFailedSources(bundle);
    if (failed.length == 8) {
      return state.copyWith(
        status: LoadStatus.failure,
        failedSources: List.unmodifiable(failed),
        failure: allFailures.whereType<Failure>().firstOrNull,
      );
    }
    return _composeSuccessState(bundle, failed: failed);
  }

  List<Failure?> _extractFailures(_QueueBundle b) => [
    b.$1.failureOrNull,
    b.$2.failureOrNull,
    b.$3.failureOrNull,
    b.$4.failureOrNull,
    b.$5.failureOrNull,
    b.$6.failureOrNull,
    b.$7.failureOrNull,
    b.$8.failureOrNull,
  ];

  AccountantPendingQueueState _composeSuccessState(_QueueBundle b, {required List<String> failed}) {
    final (refundRes, orderRes, opReqRes, payrollRes, cashRes, periodRes, debtRes, summaryRes) = b;
    final txs = [
      ..._mapDisbursementItems(
        refunds: refundRes.valueOrNull ?? const [],
        orders: orderRes.valueOrNull ?? const [],
        opReqs: opReqRes.valueOrNull ?? const [],
      ),
      ..._mapPayrollAndCashbookItems(payroll: payrollRes.valueOrNull, cashbook: cashRes.valueOrNull),
    ];
    final alerts = _buildAlerts(
      debt: debtRes.valueOrNull,
      cashbook: cashRes.valueOrNull,
      summary: summaryRes.valueOrNull,
      period: periodRes.valueOrNull,
      payroll: payrollRes.valueOrNull,
    );
    return state.copyWith(
      status: LoadStatus.success,
      transactions: List.unmodifiable(txs),
      alerts: List.unmodifiable(alerts),
      periodInfo: periodRes.valueOrNull,
      clearPeriodInfo: !periodRes.isSuccess,
      failedSources: List.unmodifiable(failed),
      clearFailure: true,
      lastUpdated: DateTime.now(),
    );
  }

  List<String> _collectFailedSources(_QueueBundle b) => [
    if (!b.$1.isSuccess) PureL10n.pAcctSourceRefund(),
    if (!b.$2.isSuccess) PureL10n.pAcctSourcePurchaseOrder(),
    if (!b.$3.isSuccess) PureL10n.pAcctSourceOperatingRequest(),
    if (!b.$4.isSuccess) PureL10n.pAcctSourcePayroll(),
    if (!b.$5.isSuccess) PureL10n.pAcctSourceCashbook(),
    if (!b.$6.isSuccess) PureL10n.pAcctSourcePeriod(),
    if (!b.$7.isSuccess) PureL10n.pAcctSourceTuitionDebt(),
    if (!b.$8.isSuccess) PureL10n.pAcctSourceSummary(),
  ];

  List<AccountantTransactionItem> _mapDisbursementItems({
    required List<TuitionRefundEntry> refunds,
    required List<ExpenseOrderItem> orders,
    required List<OperatingExpenseRequestItem> opReqs,
  }) => [
    for (final r in refunds.where((e) => e.canPay))
      AccountantTransactionItem(
        id: 'refund:${r.id}',
        kind: AccountantTxKind.refund,
        title: PureL10n.pAcctTxRefundApproved(),
        counterparty: r.studentName.isEmpty
            ? PureL10n.pAcctTxInvoiceNumber(r.invoiceId)
            : '${r.studentName} · ${r.className}',
        amount: r.amount,
        statusCode: r.status,
        code: r.invoiceId,
        period: r.period,
        note: r.reason,
        date: r.reviewedAt ?? r.createdAt,
        refund: r,
      ),
    for (final o in orders.where((e) => e.remainingAmount > 0))
      AccountantTransactionItem(
        id: 'po:${o.id}',
        kind: AccountantTxKind.purchaseOrder,
        title: PureL10n.pAcctTxPurchaseDelivered(),
        counterparty: o.supplierName,
        amount: o.remainingAmount,
        statusCode: o.status,
        code: o.orderCode,
        date: o.orderDate,
        purchaseOrder: o,
      ),
    for (final req in opReqs.where((e) => e.canDisburse))
      AccountantTransactionItem(
        id: 'op:${req.id}',
        kind: AccountantTxKind.operatingRequest,
        title: PureL10n.pAcctTxOperatingApproved(),
        counterparty: req.payee,
        amount: req.amount,
        statusCode: req.status,
        note: req.description,
        date: req.reviewedAt ?? req.createdAt,
        operatingRequest: req,
      ),
  ];

  List<AccountantTransactionItem> _mapPayrollAndCashbookItems({
    required PayrollMonthSummary? payroll,
    required CashbookSnapshot? cashbook,
  }) => [
    for (final p in (payroll?.payrolls ?? const <PayrollRecord>[]).where((e) => e.canMarkPaid))
      AccountantTransactionItem(
        id: 'payroll:${p.id}',
        kind: AccountantTxKind.payroll,
        title: PureL10n.pAcctTxPayrollConfirmed(),
        counterparty: '${p.employeeName} (${p.employeeCode})',
        amount: p.netSalary,
        statusCode: p.status,
        code: p.employeeCode,
        period: '${p.month}/${p.year}',
        payroll: p,
      ),
    for (final c in (cashbook?.entries ?? const <CashbookLedgerEntry>[]).where((e) => e.issue.isNotEmpty))
      AccountantTransactionItem(
        id: 'cashbook:${c.source}:${c.id}',
        kind: AccountantTxKind.cashbookEntry,
        title: PureL10n.pAcctTxCashbookReview(),
        counterparty: c.party,
        amount: c.amount,
        statusCode: 'needs_review',
        code: c.id,
        period: c.period,
        method: c.method,
        documentNumber: c.documentNumber,
        transactionRef: c.reference,
        issueWarning: c.issue,
        date: c.paidAt,
        isInflow: c.isInflow,
        cashbookEntry: c,
      ),
  ];

  List<FinancialAlertItem> _buildAlerts({
    required DebtReportData? debt,
    required CashbookSnapshot? cashbook,
    required AccountingSummaryReport? summary,
    required AccountingPeriodInfo? period,
    required PayrollMonthSummary? payroll,
  }) {
    final alerts = <FinancialAlertItem>[];
    if (debt != null && debt.overdueDebt > 0) {
      final overdueCount = debt.items.where((i) => i.overdue).length;
      final amountText = Formatters.money(debt.overdueDebt);
      alerts.add(
        FinancialAlertItem(
          id: 'overdue-debt',
          severity: FinancialAlertSeverity.high,
          category: PureL10n.pAcctSourceTuitionDebt(),
          title: PureL10n.pAcctAlertOverdueTitle(),
          detail: overdueCount > 0
              ? PureL10n.pAcctAlertOverdueDetailWithCount(amountText, overdueCount)
              : PureL10n.pAcctAlertOverdueDetail(amountText),
          target: FinancialAlertTarget.tuition,
          metricText: amountText,
        ),
      );
    }
    final issueRows = (cashbook?.entries ?? const <CashbookLedgerEntry>[]).where((e) => e.issue.isNotEmpty).toList();
    if (issueRows.isNotEmpty) {
      alerts.add(
        FinancialAlertItem(
          id: 'cashbook-issues',
          severity: FinancialAlertSeverity.high,
          category: PureL10n.pAcctAlertCashbookCategory(),
          title: PureL10n.pAcctAlertCashbookTitle(issueRows.length),
          detail: PureL10n.pAcctAlertCashbookDetail(issueRows.first.issue),
          target: FinancialAlertTarget.cashbook,
          metricText: PureL10n.pAcctAlertEntriesMetric(issueRows.length),
        ),
      );
    }
    _appendReconAndPeriodAlerts(alerts, cashbook: cashbook, summary: summary, period: period);
    _appendPayrollAlerts(alerts, payroll: payroll);
    return alerts;
  }

  void _appendReconAndPeriodAlerts(
    List<FinancialAlertItem> alerts, {
    required CashbookSnapshot? cashbook,
    required AccountingSummaryReport? summary,
    required AccountingPeriodInfo? period,
  }) {
    final diffDays = summary?.reconciliationDifference ?? 0;
    final notRecDays = summary?.reconciliationNotRecorded ?? 0;
    final staleDays = (cashbook?.daily ?? const <CashbookDaySummary>[])
        .where((d) => d.reconciliationStatus == 'stale' || d.reconciliationStatus == 'needs_review')
        .length;
    if (diffDays > 0 || staleDays > 0 || notRecDays > 0) {
      alerts.add(
        FinancialAlertItem(
          id: 'cashbook-reconciliation',
          severity: diffDays > 0 || staleDays > 0 ? FinancialAlertSeverity.high : FinancialAlertSeverity.medium,
          category: PureL10n.pAcctAlertReconCategory(),
          title: diffDays > 0 || staleDays > 0
              ? PureL10n.pAcctAlertReconDiffTitle()
              : PureL10n.pAcctAlertReconMissingTitle(),
          detail: PureL10n.pAcctAlertReconDetail(diffDays, staleDays, notRecDays),
          target: FinancialAlertTarget.cashbook,
          metricText: PureL10n.pAcctAlertDaysMetric(diffDays + staleDays + notRecDays),
        ),
      );
    }
    if (period?.sourceChanged ?? false) {
      alerts.add(
        FinancialAlertItem(
          id: 'period-source-changed',
          severity: FinancialAlertSeverity.medium,
          category: PureL10n.pAcctSourcePeriod(),
          title: PureL10n.pAcctAlertPeriodChangedTitle(),
          detail: PureL10n.pAcctAlertPeriodChangedDetail(),
          target: FinancialAlertTarget.cashbook,
          metricText: PureL10n.pAcctAlertNeedsReview(),
        ),
      );
    }
  }

  void _appendPayrollAlerts(List<FinancialAlertItem> alerts, {required PayrollMonthSummary? payroll}) {
    if (payroll == null) return;
    final shortfalls = payroll.payrolls.where((p) => p.deductionShortfall > 0).toList();
    final unconfirmedBhxh = payroll.payrolls.where((p) => p.status == 'draft' && !p.insuranceConfirmed).length;
    if (payroll.salaryReviewCount > 0 || shortfalls.isNotEmpty || unconfirmedBhxh > 0) {
      alerts.add(
        FinancialAlertItem(
          id: 'payroll-review-flags',
          severity: shortfalls.isNotEmpty ? FinancialAlertSeverity.medium : FinancialAlertSeverity.info,
          category: PureL10n.pAcctAlertPayrollCategory(),
          title: PureL10n.pAcctAlertPayrollTitle(),
          detail: PureL10n.pAcctAlertPayrollDetail(payroll.salaryReviewCount, shortfalls.length, unconfirmedBhxh),
          target: FinancialAlertTarget.expenses,
          metricText: PureL10n.pAcctAlertItemsMetric(payroll.salaryReviewCount + shortfalls.length + unconfirmedBhxh),
        ),
      );
    }
  }
}
