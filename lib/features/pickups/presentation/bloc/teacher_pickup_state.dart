part of 'teacher_pickup_bloc.dart';

/// Loại thao tác bàn giao/hoàn tác của giáo viên đang chờ đối soát hậu điều kiện (`KX-02`).
enum TeacherPendingPickupKind {
  confirm,
  direct,
  undo;

  static TeacherPendingPickupKind? fromWire(String? raw) {
    for (final kind in TeacherPendingPickupKind.values) {
      if (kind.name == raw) return kind;
    }
    return null;
  }
}

/// Dấu vết thao tác bàn giao/hoàn tác đang chờ xác minh trên đúng `(classroomId, pickupDate, studentId, pickupId)`.
final class TeacherPendingPickupWrite extends Equatable {
  const TeacherPendingPickupWrite({
    required this.kind,
    required this.classroomId,
    required this.pickupDate,
    this.studentId = '',
    this.pickupId = '',
  });

  final TeacherPendingPickupKind kind;
  final String classroomId;
  final String pickupDate;
  final String studentId;
  final String pickupId;

  @override
  List<Object?> get props => [kind, classroomId, pickupDate, studentId, pickupId];
}

final class TeacherPickupState extends Equatable {
  const TeacherPickupState({
    this.classroomId,
    this.selectedDate = '',
    this.status = LoadStatus.initial,
    this.classRoster,
    this.filter = PickupRosterFilter.all,
    this.searchQuery = '',
    this.failure,
    this.lastUpdated,
    this.actionStatus = SubmitStatus.idle,
    this.actionFailure,
    this.actionMessage,
    this.pendingAbsentRequest,
    this.absentConflictMessage,
    this.pendingWrite,
    this.needsVerificationReload = false,
    this.pendingWriteReadSucceeded = false,
    this.conflictReloaded = false,
    this.reconciledWriteNotCommitted = false,
  });

  final String? classroomId;

  /// Ngày đang xem `yyyy-MM-dd` (rỗng = mặc định ngày hôm nay).
  final String selectedDate;
  final LoadStatus status;
  final PickupClassRoster? classRoster;
  final PickupRosterFilter filter;
  final String searchQuery;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus actionStatus;
  final Failure? actionFailure;
  final String? actionMessage;

  /// Yêu cầu đang chờ giáo viên xác nhận bàn giao ngoại lệ khi server trả 409 vắng.
  final TeacherHandoverRequest? pendingAbsentRequest;
  final String? absentConflictMessage;

  /// Ý định bàn giao/hoàn tác bất biến chưa xác minh hậu điều kiện (`KX-02`, `KX-03`).
  final TeacherPendingPickupWrite? pendingWrite;

  /// `true` khi lỗi mạng/timeout/phản hồi hỏng trên thao tác bàn giao/hoàn tác — cần đối soát hậu điều kiện.
  final bool needsVerificationReload;

  /// `true` khi GET đúng lớp/ngày đã trả 200 OK nhưng hậu điều kiện chưa xuất hiện (cho phép giáo viên xác nhận thủ công).
  final bool pendingWriteReadSucceeded;

  /// `true` khi 409 không phải ngoại lệ vắng (vd: đã bàn giao trên thiết bị khác) và roster tự tải lại.
  final bool conflictReloaded;

  /// `true` khi lần tải đối soát xác nhận thao tác ghi chưa được server ghi nhận và đã tự gỡ khóa an toàn.
  final bool reconciledWriteNotCommitted;

  bool get hasPendingWrite => needsVerificationReload || pendingWrite != null;

  /// Khóa ngày hiệu lực `yyyy-MM-dd` đang xem (giữ nguyên nhãn ngày của `classRoster` khi đã bước qua nửa đêm).
  String effectiveDateKey([String? fallbackToday]) {
    if (selectedDate.isNotEmpty) return selectedDate;
    final rosterDate = classRoster?.pickupDate ?? '';
    if (rosterDate.isNotEmpty) return rosterDate;
    return fallbackToday ?? SchoolTime.todayKey();
  }

  /// `true` khi `classRoster` đang giữ dữ liệu của ngày cũ so với ngày hiện tại của trường (`UTC+7`, `HN9-005`).
  bool isStaleRosterDate([String? todayKey]) {
    final today = todayKey ?? SchoolTime.todayKey();
    return classRoster != null && classRoster!.pickupDate.isNotEmpty && classRoster!.pickupDate != today;
  }

  /// `true` khi giáo viên chọn ngày khác hôm nay HOẶC dữ liệu mặc định "hôm nay" đã bước qua nửa đêm chưa tải lại.
  bool isReadOnlyDate([String? todayKey]) {
    final today = todayKey ?? SchoolTime.todayKey();
    return (selectedDate.isNotEmpty && selectedDate != today) || isStaleRosterDate(today);
  }

  /// Điều kiện bất biến cho phép thao tác bàn giao, hoàn tác và xác thực mã đón (`HN9-002`, `HN9-005`, `KX-02`).
  bool canMutate([String? todayKey]) {
    final today = todayKey ?? SchoolTime.todayKey();
    return classroomId != null &&
        classroomId!.isNotEmpty &&
        classRoster != null &&
        status.hasContent &&
        status != LoadStatus.loading &&
        actionStatus != SubmitStatus.submitting &&
        !hasPendingWrite &&
        !isReadOnlyDate(today);
  }

  List<PickupRosterItem> get roster => classRoster?.roster ?? const [];
  PickupRosterSummary get summary => classRoster?.summary ?? const PickupRosterSummary();

  /// Nguồn sự thật thống nhất cho cả thẻ thống kê và chip lọc (HN-R06):
  /// phân hoạch rời nhau `waiting + unmarked + departed + absent == roster.length`.
  int get totalCount => roster.isNotEmpty ? roster.length : summary.totalStudents;
  int get presentCount => roster.isNotEmpty ? roster.where((i) => i.isPresent).length : summary.presentCount;
  int get waitingCount => roster.isNotEmpty ? countFor(PickupRosterFilter.waiting) : summary.waitingCount;
  int get unmarkedCount => countFor(PickupRosterFilter.unmarked);
  int get departedCount => roster.isNotEmpty ? countFor(PickupRosterFilter.departed) : summary.departedCount;
  int get absentCount => countFor(PickupRosterFilter.absent);

  int countFor(PickupRosterFilter target) =>
      target == PickupRosterFilter.all ? roster.length : roster.where((i) => _matchesFilter(i, target)).length;

  static int _pickupSortBucket(PickupRosterItem item) {
    if (item.departed) return 4;
    if (item.isPresent && item.hasActiveSchedule) return 0;
    if (item.isPresent) return 1;
    if (item.isUnmarked) return 2;
    return 3; // Vắng mặt (Đỏ) nằm trên nhóm Đã đón về (Xanh) ở cuối.
  }

  List<PickupRosterItem> get visibleRoster {
    final q = searchQuery.trim();
    final indexed = <(int, PickupRosterItem)>[
      for (var i = 0; i < roster.length; i++)
        if (_matchesFilter(roster[i], filter) &&
            (q.isEmpty ||
                VietnameseSearch.contains(roster[i].fullName, q) ||
                VietnameseSearch.contains(roster[i].studentCode, q) ||
                (roster[i].scheduledPickup != null &&
                    VietnameseSearch.contains(roster[i].scheduledPickup!.picker.fullName, q)) ||
                roster[i].pickerOptions.any((p) => VietnameseSearch.contains(p.fullName, q))))
          (i, roster[i]),
    ];
    indexed.sort((a, b) {
      final bucketCmp = _pickupSortBucket(a.$2).compareTo(_pickupSortBucket(b.$2));
      if (bucketCmp != 0) return bucketCmp;
      return a.$1.compareTo(b.$1);
    });
    return [for (final e in indexed) e.$2];
  }

  PickupRosterItem? findStudent(String studentId) {
    for (final item in roster) {
      if (item.studentId == studentId) return item;
    }
    return null;
  }

  static bool _matchesFilter(PickupRosterItem item, PickupRosterFilter target) => switch (target) {
    PickupRosterFilter.all => true,
    PickupRosterFilter.waiting => !item.departed && item.isPresent,
    PickupRosterFilter.unmarked => !item.departed && item.isUnmarked,
    PickupRosterFilter.departed => item.departed,
    PickupRosterFilter.absent => !item.departed && item.isAbsent,
  };

  TeacherPickupState copyWith({
    String? Function()? classroomId,
    String? selectedDate,
    LoadStatus? status,
    PickupClassRoster? Function()? classRoster,
    PickupRosterFilter? filter,
    String? searchQuery,
    Failure? Function()? failure,
    DateTime? lastUpdated,
    SubmitStatus? actionStatus,
    Failure? Function()? actionFailure,
    String? Function()? actionMessage,
    TeacherHandoverRequest? Function()? pendingAbsentRequest,
    String? Function()? absentConflictMessage,
    TeacherPendingPickupWrite? Function()? pendingWrite,
    bool? needsVerificationReload,
    bool? pendingWriteReadSucceeded,
    bool? conflictReloaded,
    bool? reconciledWriteNotCommitted,
  }) {
    return TeacherPickupState(
      classroomId: classroomId == null ? this.classroomId : classroomId(),
      selectedDate: selectedDate ?? this.selectedDate,
      status: status ?? this.status,
      classRoster: classRoster == null ? this.classRoster : classRoster(),
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      failure: failure == null ? this.failure : failure(),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      actionStatus: actionStatus ?? this.actionStatus,
      actionFailure: actionFailure == null ? this.actionFailure : actionFailure(),
      actionMessage: actionMessage == null ? this.actionMessage : actionMessage(),
      pendingAbsentRequest: pendingAbsentRequest == null ? this.pendingAbsentRequest : pendingAbsentRequest(),
      absentConflictMessage: absentConflictMessage == null ? this.absentConflictMessage : absentConflictMessage(),
      pendingWrite: pendingWrite == null ? this.pendingWrite : pendingWrite(),
      needsVerificationReload: needsVerificationReload ?? this.needsVerificationReload,
      pendingWriteReadSucceeded: pendingWriteReadSucceeded ?? this.pendingWriteReadSucceeded,
      conflictReloaded: conflictReloaded ?? this.conflictReloaded,
      reconciledWriteNotCommitted: reconciledWriteNotCommitted ?? this.reconciledWriteNotCommitted,
    );
  }

  @override
  List<Object?> get props => [
    classroomId,
    selectedDate,
    status,
    classRoster,
    filter,
    searchQuery,
    failure,
    lastUpdated,
    actionStatus,
    actionFailure,
    actionMessage,
    pendingAbsentRequest,
    absentConflictMessage,
    pendingWrite,
    needsVerificationReload,
    pendingWriteReadSucceeded,
    conflictReloaded,
    reconciledWriteNotCommitted,
  ];
}
