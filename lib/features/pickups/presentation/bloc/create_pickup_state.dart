part of 'create_pickup_bloc.dart';

final class CreatePickupState extends Equatable {
  const CreatePickupState({
    this.studentId,
    this.loadStatus = LoadStatus.initial,
    this.pickers = const [],
    this.loadFailure,
    this.selectedPickerId,
    this.initialPickerId,
    this.pickupDate = '',
    this.initialDate = '',
    this.expectedPickupTime,
    this.note = '',
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.createdRecord,
  });

  final String? studentId;
  final LoadStatus loadStatus;
  final List<AuthorizedPicker> pickers;
  final Failure? loadFailure;
  final String? selectedPickerId;
  final String? initialPickerId;
  final String pickupDate;
  final String initialDate;
  final String? expectedPickupTime;
  final String note;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final PickupRecord? createdRecord;

  static bool isUnknownWriteFailure(Failure? failure) =>
      failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;

  bool get hasUnknownWrite => submitStatus == SubmitStatus.failure && isUnknownWriteFailure(submitFailure);

  /// Có dữ liệu người dùng đã chỉnh sửa chưa gửi (dùng cho PopScope cảnh báo bỏ nháp).
  bool get isDirty =>
      loadStatus == LoadStatus.success &&
      submitStatus != SubmitStatus.success &&
      (note.trim().isNotEmpty ||
          expectedPickupTime != null ||
          (initialDate.isNotEmpty && pickupDate != initialDate) ||
          (selectedPickerId != null && selectedPickerId != initialPickerId));

  bool get canSubmit =>
      loadStatus == LoadStatus.success &&
      (selectedPickerId?.isNotEmpty ?? false) &&
      pickupDate.isNotEmpty &&
      note.trim().length <= kPickupNoteMaxLength &&
      submitStatus != SubmitStatus.submitting &&
      !hasUnknownWrite;

  CreatePickupState copyWith({
    LoadStatus? loadStatus,
    List<AuthorizedPicker>? pickers,
    Failure? Function()? loadFailure,
    String? Function()? selectedPickerId,
    String? Function()? initialPickerId,
    String? pickupDate,
    String? initialDate,
    String? Function()? expectedPickupTime,
    String? note,
    SubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
    PickupRecord? Function()? createdRecord,
  }) {
    return CreatePickupState(
      studentId: studentId,
      loadStatus: loadStatus ?? this.loadStatus,
      pickers: pickers ?? this.pickers,
      loadFailure: loadFailure == null ? this.loadFailure : loadFailure(),
      selectedPickerId: selectedPickerId == null ? this.selectedPickerId : selectedPickerId(),
      initialPickerId: initialPickerId == null ? this.initialPickerId : initialPickerId(),
      pickupDate: pickupDate ?? this.pickupDate,
      initialDate: initialDate ?? this.initialDate,
      expectedPickupTime: expectedPickupTime == null ? this.expectedPickupTime : expectedPickupTime(),
      note: note ?? this.note,
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
      createdRecord: createdRecord == null ? this.createdRecord : createdRecord(),
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    loadStatus,
    pickers,
    loadFailure,
    selectedPickerId,
    initialPickerId,
    pickupDate,
    initialDate,
    expectedPickupTime,
    note,
    submitStatus,
    submitFailure,
    createdRecord,
  ];
}
