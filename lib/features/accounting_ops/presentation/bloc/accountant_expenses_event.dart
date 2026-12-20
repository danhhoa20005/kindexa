part of 'accountant_expenses_bloc.dart';

/// 3 phân mục chính trong Tab Chi phí & Bảng lương.
enum ExpensesSegment { payroll, purchase, operating }

/// Sự kiện cho BLoC Bảng lương, Chi mua sắm và Chi vận hành.
sealed class AccountantExpensesEvent extends Equatable {
  const AccountantExpensesEvent();

  @override
  List<Object?> get props => const [];
}

/// Nhóm sự kiện khởi tạo hoặc chuyển tháng kế toán (`restartable` chung).
sealed class AccountantExpensesScopeLoadEvent extends AccountantExpensesEvent {
  const AccountantExpensesScopeLoadEvent();
}

final class AccountantExpensesStarted extends AccountantExpensesScopeLoadEvent {
  const AccountantExpensesStarted({this.month});

  final AccountingMonth? month;

  @override
  List<Object?> get props => [month];
}

final class AccountantExpensesMonthChanged extends AccountantExpensesScopeLoadEvent {
  const AccountantExpensesMonthChanged(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}

/// Nhóm sự kiện giao diện đồng bộ của Tab Chi phí & Bảng lương.
sealed class AccountantExpensesUiEvent extends AccountantExpensesEvent {
  const AccountantExpensesUiEvent();
}

final class AccountantExpensesSegmentChanged extends AccountantExpensesUiEvent {
  const AccountantExpensesSegmentChanged(this.segment);

  final ExpensesSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class AccountantSalaryRevealToggled extends AccountantExpensesUiEvent {
  const AccountantSalaryRevealToggled();
}

final class AccountantSalaryHidden extends AccountantExpensesUiEvent {
  const AccountantSalaryHidden();
}

final class AccountantExpensesRefreshed extends AccountantExpensesEvent {
  const AccountantExpensesRefreshed();
}

/// Nhóm sự kiện ghi bảng lương (`droppable` chung + khóa ghi dùng chung `_writeInFlight`).
sealed class AccountantPayrollWriteEvent extends AccountantExpensesEvent {
  const AccountantPayrollWriteEvent();
}

final class AccountantPayrollAdjusted extends AccountantPayrollWriteEvent {
  const AccountantPayrollAdjusted(this.input);

  final PayrollAdjustmentInput input;

  @override
  List<Object?> get props => [input];
}

/// Chuyển phiếu lương `draft → reviewed` (chờ Hiệu trưởng xác nhận).
final class AccountantPayrollMarkedReviewed extends AccountantPayrollWriteEvent {
  const AccountantPayrollMarkedReviewed(this.payrollId);

  final String payrollId;

  @override
  List<Object?> get props => [payrollId];
}

/// Ghi nhận chi lương `confirmed → paid` sau khi Hiệu trưởng đã xác nhận.
final class AccountantPayrollMarkedPaid extends AccountantPayrollWriteEvent {
  const AccountantPayrollMarkedPaid(this.input);

  final PayrollPayInput input;

  @override
  List<Object?> get props => [input];
}

/// Kế toán lập/cập nhật bảng lương nháp tháng (`POST /hr/payroll/generate` — `7bdc44cd`).
final class AccountantPayrollGenerated extends AccountantPayrollWriteEvent {
  const AccountantPayrollGenerated();
}

/// Kế toán cập nhật định mức lương hợp đồng một nhân sự (`PATCH /timekeeping/payroll-salary-configs/:employeeId`).
final class AccountantSalaryConfigUpdated extends AccountantPayrollWriteEvent {
  const AccountantSalaryConfigUpdated(this.input);

  final UpdateSalaryConfigInput input;

  @override
  List<Object?> get props => [input];
}

/// Tải danh sách định mức lương hợp đồng nhân sự (`GET /timekeeping/payroll-salary-configs`).
final class AccountantSalaryConfigsRequested extends AccountantExpensesEvent {
  const AccountantSalaryConfigsRequested();
}

/// Nhóm sự kiện chi mua sắm, đề xuất chi vận hành, giải ngân và đối soát (`droppable` chung).
sealed class AccountantExpenseDisburseWriteEvent extends AccountantExpensesEvent {
  const AccountantExpenseDisburseWriteEvent();
}

final class AccountantPurchaseExpenseRecorded extends AccountantExpenseDisburseWriteEvent {
  const AccountantPurchaseExpenseRecorded(this.input);

  final RecordPurchaseExpenseInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantOperatingRequestCreated extends AccountantExpenseDisburseWriteEvent {
  const AccountantOperatingRequestCreated(this.input);

  final CreateOperatingRequestInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantOperatingExpenseRecorded extends AccountantExpenseDisburseWriteEvent {
  const AccountantOperatingExpenseRecorded(this.input);

  final RecordOperatingExpenseInput input;

  @override
  List<Object?> get props => [input];
}

/// Gửi lại đúng yêu cầu chi có `Idempotency-Key` đã đóng băng sau khi tải đối soát thành công (`KX-01`).
final class AccountantExpensesPendingWriteRetried extends AccountantExpenseDisburseWriteEvent {
  const AccountantExpensesPendingWriteRetried();
}

/// Xác nhận đã đối soát sổ thực tế sau khi khôi phục dấu vết từ lần đóng tiến trình (`KX-03`).
final class AccountantExpensesRestoredMarkerReconciled extends AccountantExpenseDisburseWriteEvent {
  const AccountantExpensesRestoredMarkerReconciled();
}
