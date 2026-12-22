part of 'accountant_tuition_bloc.dart';

/// 3 phân mục chính trong Tab Học phí & Thu tiền.
enum TuitionSegment { invoices, debtsSchedules, refunds }

/// Sự kiện cho BLoC quản lý Học phí, Công nợ, Biểu phí & Hoàn học phí.
sealed class AccountantTuitionEvent extends Equatable {
  const AccountantTuitionEvent();

  @override
  List<Object?> get props => const [];
}

/// Nhóm sự kiện khởi tạo hoặc chuyển kỳ kế toán (`restartable` chung).
sealed class AccountantTuitionScopeLoadEvent extends AccountantTuitionEvent {
  const AccountantTuitionScopeLoadEvent();
}

final class AccountantTuitionStarted extends AccountantTuitionScopeLoadEvent {
  const AccountantTuitionStarted({this.month});

  final AccountingMonth? month;

  @override
  List<Object?> get props => [month];
}

final class AccountantTuitionMonthChanged extends AccountantTuitionScopeLoadEvent {
  const AccountantTuitionMonthChanged(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}

/// Nhóm sự kiện cập nhật trạng thái giao diện đồng bộ của Tab Học phí.
sealed class AccountantTuitionUiStateEvent extends AccountantTuitionEvent {
  const AccountantTuitionUiStateEvent();
}

final class AccountantTuitionSegmentChanged extends AccountantTuitionUiStateEvent {
  const AccountantTuitionSegmentChanged(this.segment);

  final TuitionSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class AccountantTuitionRefreshed extends AccountantTuitionEvent {
  const AccountantTuitionRefreshed({
    this.clearFilters = false,
    this.loadMoreInvoices = false,
    this.loadMoreDebts = false,
  });

  final bool clearFilters;
  final bool loadMoreInvoices;
  final bool loadMoreDebts;

  @override
  List<Object?> get props => [clearFilters, loadMoreInvoices, if (loadMoreDebts) true];
}

final class AccountantTuitionClassroomChanged extends AccountantTuitionEvent {
  const AccountantTuitionClassroomChanged(this.classroomId);

  final String? classroomId;

  @override
  List<Object?> get props => [classroomId];
}

/// Nhóm sự kiện lọc danh sách hóa đơn theo trạng thái hoặc từ khóa (`restartable` chung).
sealed class AccountantTuitionInvoiceFilterEvent extends AccountantTuitionEvent {
  const AccountantTuitionInvoiceFilterEvent();
}

final class AccountantTuitionStatusFilterChanged extends AccountantTuitionInvoiceFilterEvent {
  const AccountantTuitionStatusFilterChanged(this.statusFilter);

  final String? statusFilter;

  @override
  List<Object?> get props => [statusFilter];
}

final class AccountantTuitionSearchChanged extends AccountantTuitionInvoiceFilterEvent {
  const AccountantTuitionSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Nhóm sự kiện ghi nhận thu phí, điều chỉnh, phát hành hàng loạt & nhắc nợ (`droppable` chung).
sealed class AccountantTuitionInvoiceWriteEvent extends AccountantTuitionEvent {
  const AccountantTuitionInvoiceWriteEvent();
}

final class AccountantTuitionPaymentRecorded extends AccountantTuitionInvoiceWriteEvent {
  const AccountantTuitionPaymentRecorded(this.input);

  final RecordPaymentInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionAdjusted extends AccountantTuitionInvoiceWriteEvent {
  const AccountantTuitionAdjusted(this.input);

  final InvoiceAdjustmentInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionBulkPreviewed extends AccountantTuitionEvent {
  const AccountantTuitionBulkPreviewed(this.input);

  final BulkTuitionInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionBulkCreated extends AccountantTuitionInvoiceWriteEvent {
  const AccountantTuitionBulkCreated(this.input);

  final BulkTuitionInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionBulkPreviewCleared extends AccountantTuitionUiStateEvent {
  const AccountantTuitionBulkPreviewCleared();
}

final class AccountantTuitionDebtReminded extends AccountantTuitionInvoiceWriteEvent {
  const AccountantTuitionDebtReminded({this.overdueOnly = false});

  final bool overdueOnly;

  @override
  List<Object?> get props => [overdueOnly];
}

/// Nhóm sự kiện lưu/xóa biểu phí (`droppable` chung).
sealed class AccountantTuitionFeeScheduleWriteEvent extends AccountantTuitionEvent {
  const AccountantTuitionFeeScheduleWriteEvent();
}

final class AccountantTuitionFeeScheduleSaved extends AccountantTuitionFeeScheduleWriteEvent {
  const AccountantTuitionFeeScheduleSaved(this.input);

  final FeeScheduleInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionFeeScheduleDeleted extends AccountantTuitionFeeScheduleWriteEvent {
  const AccountantTuitionFeeScheduleDeleted(this.scheduleId);

  final String scheduleId;

  @override
  List<Object?> get props => [scheduleId];
}

/// Nhóm sự kiện lập phiếu hoàn học phí & xác nhận chi hoàn (`droppable` chung).
sealed class AccountantTuitionRefundWriteEvent extends AccountantTuitionEvent {
  const AccountantTuitionRefundWriteEvent();
}

final class AccountantTuitionRefundCreated extends AccountantTuitionRefundWriteEvent {
  const AccountantTuitionRefundCreated(this.input);

  final CreateRefundInput input;

  @override
  List<Object?> get props => [input];
}

final class AccountantTuitionRefundPaid extends AccountantTuitionRefundWriteEvent {
  const AccountantTuitionRefundPaid(this.input);

  final PayRefundInput input;

  @override
  List<Object?> get props => [input];
}

/// Người dùng xác nhận gửi lại đúng yêu cầu chi hoàn học phí đã ghim `Idempotency-Key` sau GET đối soát.
final class AccountantTuitionPendingRefundRetried extends AccountantTuitionRefundWriteEvent {
  const AccountantTuitionPendingRefundRetried();
}

final class AccountantTuitionPaymentsLoaded extends AccountantTuitionEvent {
  const AccountantTuitionPaymentsLoaded(this.invoiceId);

  final String invoiceId;

  @override
  List<Object?> get props => [invoiceId];
}

final class AccountantTuitionReceiptLoaded extends AccountantTuitionEvent {
  const AccountantTuitionReceiptLoaded(this.paymentId);

  final String paymentId;

  @override
  List<Object?> get props => [paymentId];
}

/// Người dùng xác nhận gửi lại đúng yêu cầu thu tiền đã ghim sau GET đối soát.
final class AccountantTuitionPendingPaymentRetried extends AccountantTuitionInvoiceWriteEvent {
  const AccountantTuitionPendingPaymentRetried();
}

/// Người dùng xác nhận đã đối soát danh sách giao dịch thực tế sau khi khôi phục dấu vết từ lần đóng tiến trình (`KX-03`).
final class AccountantTuitionRestoredMarkerReconciled extends AccountantTuitionInvoiceWriteEvent {
  const AccountantTuitionRestoredMarkerReconciled();
}
