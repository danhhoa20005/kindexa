part of 'parent_pickup_bloc.dart';

final class ParentPickupState extends Equatable {
  const ParentPickupState({
    this.studentId,
    this.selectedDate,
    this.todayKey = '',
    this.status = LoadStatus.initial,
    this.authorizedPickers = const [],
    this.allAuthorizedPickers = const [],
    this.hasVerifiedPickers = false,
    this.records = const [],
    this.pickersFailure,
    this.recordsFailure,
    this.cancelStatus = SubmitStatus.idle,
    this.cancellingId,
    this.cancelFailure,
    this.cancelMessage,
    this.pickerSaveStatus = SubmitStatus.idle,
    this.pickerSaveFailure,
    this.pickerSaveMessage,
    this.lastUpdated,
    this.hasLoadedOnce = false,
  });

  final String? studentId;

  /// Ngày đang xem (`null` = mặc định hôm nay).
  final String? selectedDate;
  final String todayKey;
  final LoadStatus status;
  final List<AuthorizedPicker> authorizedPickers;
  final List<AuthorizedPicker> allAuthorizedPickers;
  final bool hasVerifiedPickers;
  final List<PickupRecord> records;
  final Failure? pickersFailure;
  final Failure? recordsFailure;
  final SubmitStatus cancelStatus;
  final String? cancellingId;
  final Failure? cancelFailure;
  final String? cancelMessage;
  final SubmitStatus pickerSaveStatus;
  final Failure? pickerSaveFailure;
  final String? pickerSaveMessage;
  final DateTime? lastUpdated;
  final bool hasLoadedOnce;

  Failure? get failure => recordsFailure ?? pickersFailure;

  String get effectiveDateKey => selectedDate ?? todayKey;

  static bool isUnknownWriteFailure(Failure? failure) =>
      failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;

  bool get isCancelling => cancelStatus == SubmitStatus.submitting;

  bool get isSavingPicker => pickerSaveStatus == SubmitStatus.submitting;

  bool get hasUnknownCancel => cancelStatus == SubmitStatus.failure && isUnknownWriteFailure(cancelFailure);

  bool get hasUnknownPickerSave => pickerSaveStatus == SubmitStatus.failure && isUnknownWriteFailure(pickerSaveFailure);

  bool get isCancelLocked => isCancelling || hasUnknownCancel || isSavingPicker || hasUnknownPickerSave;

  /// Lịch "Hôm nay / Sắp tới": lịch đang hiệu lực (`scheduled`) từ hôm nay trở đi.
  List<PickupRecord> get upcomingRecords => records
      .where((r) => r.isScheduled && (todayKey.isEmpty || r.pickupDate.compareTo(todayKey) >= 0))
      .toList(growable: false);

  /// Lịch sử: đã bàn giao, đã hủy hoặc các ngày trước hôm nay (sắp xếp ngày mới nhất trước).
  List<PickupRecord> get historyRecords =>
      records
          .where((r) => !(r.isScheduled && (todayKey.isEmpty || r.pickupDate.compareTo(todayKey) >= 0)))
          .toList(growable: false)
        ..sort((a, b) {
          final dateCmp = b.pickupDate.compareTo(a.pickupDate);
          if (dateCmp != 0) return dateCmp;
          final aTime = a.confirmedAt?.millisecondsSinceEpoch ?? 0;
          final bTime = b.confirmedAt?.millisecondsSinceEpoch ?? 0;
          return bTime.compareTo(aTime);
        });

  ParentPickupState copyWith({
    String? Function()? selectedDate,
    String? todayKey,
    LoadStatus? status,
    List<AuthorizedPicker>? authorizedPickers,
    List<AuthorizedPicker>? allAuthorizedPickers,
    bool? hasVerifiedPickers,
    List<PickupRecord>? records,
    Failure? Function()? pickersFailure,
    Failure? Function()? recordsFailure,
    SubmitStatus? cancelStatus,
    String? Function()? cancellingId,
    Failure? Function()? cancelFailure,
    String? Function()? cancelMessage,
    SubmitStatus? pickerSaveStatus,
    Failure? Function()? pickerSaveFailure,
    String? Function()? pickerSaveMessage,
    DateTime? lastUpdated,
    bool? hasLoadedOnce,
  }) {
    return ParentPickupState(
      studentId: studentId,
      selectedDate: selectedDate == null ? this.selectedDate : selectedDate(),
      todayKey: todayKey ?? this.todayKey,
      status: status ?? this.status,
      authorizedPickers: authorizedPickers ?? this.authorizedPickers,
      allAuthorizedPickers: allAuthorizedPickers ?? this.allAuthorizedPickers,
      hasVerifiedPickers: hasVerifiedPickers ?? this.hasVerifiedPickers,
      records: records ?? this.records,
      pickersFailure: pickersFailure == null ? this.pickersFailure : pickersFailure(),
      recordsFailure: recordsFailure == null ? this.recordsFailure : recordsFailure(),
      cancelStatus: cancelStatus ?? this.cancelStatus,
      cancellingId: cancellingId == null ? this.cancellingId : cancellingId(),
      cancelFailure: cancelFailure == null ? this.cancelFailure : cancelFailure(),
      cancelMessage: cancelMessage == null ? this.cancelMessage : cancelMessage(),
      pickerSaveStatus: pickerSaveStatus ?? this.pickerSaveStatus,
      pickerSaveFailure: pickerSaveFailure == null ? this.pickerSaveFailure : pickerSaveFailure(),
      pickerSaveMessage: pickerSaveMessage == null ? this.pickerSaveMessage : pickerSaveMessage(),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    selectedDate,
    todayKey,
    status,
    authorizedPickers,
    allAuthorizedPickers,
    hasVerifiedPickers,
    records,
    pickersFailure,
    recordsFailure,
    cancelStatus,
    cancellingId,
    cancelFailure,
    cancelMessage,
    pickerSaveStatus,
    pickerSaveFailure,
    pickerSaveMessage,
    lastUpdated,
    hasLoadedOnce,
  ];
}
