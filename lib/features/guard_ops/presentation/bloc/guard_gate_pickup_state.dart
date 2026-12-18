part of 'guard_gate_pickup_bloc.dart';

/// Loại thao tác cần nguồn đọc phù hợp để đối soát sau khi mất phản hồi.
enum GuardPendingWriteKind { handover, undo, arrival, otp }

/// Phạm vi bất biến của thao tác đã gửi; chỉ giữ trong RAM, không giữ thông tin người đón/OTP.
class GuardPendingWrite extends Equatable {
  const GuardPendingWrite({
    required this.kind,
    required this.dateKey,
    required this.classroomId,
    this.studentId = '',
    this.pickupId = '',
  });

  final GuardPendingWriteKind kind;
  final String dateKey;
  final String classroomId;
  final String studentId;
  final String pickupId;

  @override
  List<Object?> get props => [kind, dateKey, classroomId, studentId, pickupId];
}

/// Trạng thái Tab 2 — Cổng đón trẻ, QR & OTP (`GuardGatePickupPage`).
class GuardGatePickupState extends Equatable {
  const GuardGatePickupState({
    this.status = LoadStatus.initial,
    this.segment = GuardGateSegment.classroomRoster,
    this.dateKey = '',
    this.todayKey = '',
    this.followsToday = true,
    this.classrooms = const [],
    this.selectedClassroomId = '',
    this.roster,
    this.rosterLoading = false,
    this.rosterFailure,
    this.scheduledPickups = const [],
    this.searchQuery = '',
    this.students = const [],
    this.studentsPage = 1,
    this.studentsHasMore = false,
    this.studentsLoading = false,
    this.studentsLoadingMore = false,
    this.searchFailure,
    this.gateEvents = const [],
    this.qrResult,
    this.otpChallenge,
    this.verifiedOtpPickup,
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.unknownOutcome = false,
    this.unknownOutcomeMessage,
    this.pendingWrite,
    this.pendingWriteReadSucceeded = false,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final GuardGateSegment segment;
  final String dateKey;

  /// Ngày hiện tại của trường tại lần BLoC kiểm tra đồng hồ gần nhất; rỗng thì chưa xác minh.
  final String todayKey;
  final bool followsToday;
  final List<GuardClassroom> classrooms;
  final String selectedClassroomId;
  final GuardPickupRoster? roster;
  final bool rosterLoading;
  final Failure? rosterFailure;
  final List<GuardPickupRecord> scheduledPickups;
  final String searchQuery;
  final List<GuardStudentSummary> students;
  final int studentsPage;
  final bool studentsHasMore;
  final bool studentsLoading;
  final bool studentsLoadingMore;
  final Failure? searchFailure;
  final List<GuardGateEvent> gateEvents;
  final GuardQrResolveResult? qrResult;
  final GuardPickupOtpChallenge? otpChallenge;
  final GuardPickupRecord? verifiedOtpPickup;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;

  /// SECURITY (E07 Unknown Write): `true` khi thao tác ghi cổng/bàn giao/OTP/hoàn tác
  /// gặp timeout/mất mạng/phản hồi không hợp lệ sau khi gửi. Chỉ mở khóa sau khi
  /// nguồn đọc đúng phạm vi xác minh được kết quả; OTP chưa có read receipt thì giữ khóa.
  final bool unknownOutcome;
  final String? unknownOutcomeMessage;
  final GuardPendingWrite? pendingWrite;
  final bool pendingWriteReadSucceeded;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;

  /// Ngày lịch sử và roster ngày cũ luôn chỉ đọc, kể cả khi đồng hồ đổi trong lúc modal đang mở.
  bool isReadOnlyDate([String? currentDay]) {
    final today = currentDay ?? todayKey;
    return today.isEmpty || dateKey.isEmpty || dateKey != today || (roster != null && roster!.pickupDate != today);
  }

  /// Bất biến cho thao tác theo sổ lớp (`classroomRoster`).
  bool canMutate([String? todayKey]) => canMutateGate(todayKey) && !rosterLoading && rosterFailure == null;

  /// Bất biến cho thao tác tại cổng không phụ thuộc sổ lớp đơn lẻ (`gateArrival`, `qrAndOtp`).
  bool canMutateGate([String? todayKey]) =>
      status.hasContent && !status.isBusy && !isSubmitting && !unknownOutcome && !isReadOnlyDate(todayKey);

  GuardGatePickupState copyWith({
    LoadStatus? status,
    GuardGateSegment? segment,
    String? dateKey,
    String? todayKey,
    bool? followsToday,
    List<GuardClassroom>? classrooms,
    String? selectedClassroomId,
    GuardPickupRoster? roster,
    bool clearRoster = false,
    bool? rosterLoading,
    Failure? rosterFailure,
    bool clearRosterFailure = false,
    List<GuardPickupRecord>? scheduledPickups,
    String? searchQuery,
    List<GuardStudentSummary>? students,
    int? studentsPage,
    bool? studentsHasMore,
    bool? studentsLoading,
    bool? studentsLoadingMore,
    Failure? searchFailure,
    bool clearSearchFailure = false,
    List<GuardGateEvent>? gateEvents,
    GuardQrResolveResult? qrResult,
    bool clearQrResult = false,
    GuardPickupOtpChallenge? otpChallenge,
    bool clearOtpChallenge = false,
    GuardPickupRecord? verifiedOtpPickup,
    bool clearVerifiedOtpPickup = false,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    bool? unknownOutcome,
    String? unknownOutcomeMessage,
    GuardPendingWrite? pendingWrite,
    bool? pendingWriteReadSucceeded,
    bool clearUnknownOutcome = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => GuardGatePickupState(
    status: status ?? this.status,
    segment: segment ?? this.segment,
    dateKey: dateKey ?? this.dateKey,
    todayKey: todayKey ?? this.todayKey,
    followsToday: followsToday ?? this.followsToday,
    classrooms: classrooms ?? this.classrooms,
    selectedClassroomId: selectedClassroomId ?? this.selectedClassroomId,
    roster: clearRoster ? null : (roster ?? this.roster),
    rosterLoading: rosterLoading ?? this.rosterLoading,
    rosterFailure: clearRosterFailure ? null : (rosterFailure ?? this.rosterFailure),
    scheduledPickups: scheduledPickups ?? this.scheduledPickups,
    searchQuery: searchQuery ?? this.searchQuery,
    students: students ?? this.students,
    studentsPage: studentsPage ?? this.studentsPage,
    studentsHasMore: studentsHasMore ?? this.studentsHasMore,
    studentsLoading: studentsLoading ?? this.studentsLoading,
    studentsLoadingMore: studentsLoadingMore ?? this.studentsLoadingMore,
    searchFailure: clearSearchFailure ? null : (searchFailure ?? this.searchFailure),
    gateEvents: gateEvents ?? this.gateEvents,
    qrResult: clearQrResult ? null : (qrResult ?? this.qrResult),
    otpChallenge: clearOtpChallenge ? null : (otpChallenge ?? this.otpChallenge),
    verifiedOtpPickup: clearVerifiedOtpPickup ? null : (verifiedOtpPickup ?? this.verifiedOtpPickup),
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    unknownOutcome: clearUnknownOutcome ? false : (unknownOutcome ?? this.unknownOutcome),
    unknownOutcomeMessage: clearUnknownOutcome ? null : (unknownOutcomeMessage ?? this.unknownOutcomeMessage),
    pendingWrite: clearUnknownOutcome ? null : (pendingWrite ?? this.pendingWrite),
    pendingWriteReadSucceeded: clearUnknownOutcome
        ? false
        : (pendingWriteReadSucceeded ?? this.pendingWriteReadSucceeded),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    segment,
    dateKey,
    todayKey,
    followsToday,
    classrooms,
    selectedClassroomId,
    roster,
    rosterLoading,
    rosterFailure,
    scheduledPickups,
    searchQuery,
    students,
    studentsPage,
    studentsHasMore,
    studentsLoading,
    studentsLoadingMore,
    searchFailure,
    gateEvents,
    qrResult,
    otpChallenge,
    verifiedOtpPickup,
    failure,
    submitStatus,
    submitFailure,
    unknownOutcome,
    unknownOutcomeMessage,
    pendingWrite,
    pendingWriteReadSucceeded,
    feedbackMessage,
    lastUpdated,
  ];
}
