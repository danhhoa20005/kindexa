part of 'accountant_pending_queue_bloc.dart';

/// Trạng thái hàng đợi giao dịch cần xử lý (`AC05`) và tổng hợp cảnh báo tài chính (`AC10`).
final class AccountantPendingQueueState extends Equatable {
  AccountantPendingQueueState({
    AccountingMonth? month,
    this.status = LoadStatus.initial,
    this.transactions = const [],
    this.alerts = const [],
    this.periodInfo,
    this.failedSources = const [],
    this.failure,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final LoadStatus status;
  final List<AccountantTransactionItem> transactions;
  final List<FinancialAlertItem> alerts;
  final AccountingPeriodInfo? periodInfo;
  final List<String> failedSources;
  final Failure? failure;
  final DateTime? lastUpdated;

  /// SECURITY (`BIZ-03`): Fail-closed — chỉ mở thao tác ghi sổ khi kỳ kế toán xác nhận rõ `open`.
  bool get isPeriodClosed => !(periodInfo?.isOpen ?? false);
  bool get hasPartialFailures => failedSources.isNotEmpty;

  AccountantPendingQueueState copyWith({
    AccountingMonth? month,
    LoadStatus? status,
    List<AccountantTransactionItem>? transactions,
    List<FinancialAlertItem>? alerts,
    AccountingPeriodInfo? periodInfo,
    bool clearPeriodInfo = false,
    List<String>? failedSources,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return AccountantPendingQueueState(
      month: month ?? this.month,
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      alerts: alerts ?? this.alerts,
      periodInfo: clearPeriodInfo ? null : (periodInfo ?? this.periodInfo),
      failedSources: failedSources ?? this.failedSources,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [month, status, transactions, alerts, periodInfo, failedSources, failure, lastUpdated];
}
