part of 'accountant_cashbook_bloc.dart';

/// Phân mục hiển thị trên Tab Sổ quỹ & Đối soát.
enum CashbookSegment { ledger, audit }

/// Sự kiện cho BLoC Sổ quỹ, Đối soát cuối ngày và Nhật ký kiểm toán lương (`AC09`, `AC11`).
sealed class AccountantCashbookEvent extends Equatable {
  const AccountantCashbookEvent();

  @override
  List<Object?> get props => const [];
}

final class AccountantCashbookStarted extends AccountantCashbookEvent {
  const AccountantCashbookStarted({this.month, this.includePayrollAudit = true});

  final AccountingMonth? month;
  final bool includePayrollAudit;

  @override
  List<Object?> get props => [month, includePayrollAudit];
}

final class AccountantCashbookMonthChanged extends AccountantCashbookEvent {
  const AccountantCashbookMonthChanged(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}

final class AccountantCashbookSegmentChanged extends AccountantCashbookEvent {
  const AccountantCashbookSegmentChanged(this.segment);

  final CashbookSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class AccountantCashbookRefreshed extends AccountantCashbookEvent {
  const AccountantCashbookRefreshed();
}

final class AccountantCashbookMoreEntriesLoaded extends AccountantCashbookEvent {
  const AccountantCashbookMoreEntriesLoaded();
}

final class AccountantAuditMoreLoaded extends AccountantCashbookEvent {
  const AccountantAuditMoreLoaded();
}

final class AccountantReconciliationSaved extends AccountantCashbookEvent {
  const AccountantReconciliationSaved(this.input);

  final DailyReconciliationInput input;

  @override
  List<Object?> get props => [input];
}
