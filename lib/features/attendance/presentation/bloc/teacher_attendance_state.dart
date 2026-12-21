part of 'teacher_attendance_bloc.dart';

/// Bộ lọc hiển thị danh sách điểm danh lớp (chỉ lọc UI, KHÔNG ảnh hưởng `pendingChanges`/lưu).
enum TeacherAttendanceFilter { all, unmarked, present, late, absent, absentPermission }

/// Lát cắt dữ liệu riêng từng dòng để `context.select` chỉ dựng lại đúng học sinh vừa đổi trạng thái.
final class TeacherAttendanceRowSlice extends Equatable {
  const TeacherAttendanceRowSlice({required this.row, required this.enabled, this.rowResult});

  final AttendanceRow row;
  final bool enabled;
  final RowSaveResult? rowResult;

  @override
  List<Object?> get props => [row, enabled, rowResult];
}

final class TeacherAttendanceState extends Equatable {
  const TeacherAttendanceState({
    this.classroomId,
    this.dateKey,
    this.status = LoadStatus.initial,
    this.rows = const [],
    this.searchQuery = '',
    this.filter = TeacherAttendanceFilter.all,
    this.bulkUndoSnapshot,
    this.failure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.rowResults = const {},
    this.outcome,
    this.submitSeq = 0,
  });

  final String? classroomId;

  /// Ngày đang điểm danh `YYYY-MM-DD`.
  final String? dateKey;
  final LoadStatus status;
  final List<AttendanceRow> rows;

  /// Từ khóa tìm theo tên hoặc mã học sinh (đã trim, không phân biệt hoa thường khi lọc).
  final String searchQuery;
  final TeacherAttendanceFilter filter;

  /// Bản chụp trạng thái nháp trước thao tác chọn nhanh "Có mặt" để hoàn tác 1 chạm trước khi lưu.
  final Map<String, AttendanceStatus?>? bulkUndoSnapshot;

  /// Lỗi tải (hoặc lỗi tải lại sau khi lưu) — hiện SnackBar khi đã có dữ liệu.
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;

  /// Kết quả lỗi theo học sinh của lần lưu gần nhất (chỉ dòng không thành công).
  final Map<String, RowSaveResult> rowResults;
  final AttendanceSaveOutcome? outcome;

  /// Tăng mỗi lần lưu xong để listener phát hiện kết quả mới.
  final int submitSeq;

  /// Kết quả của lần lưu gần nhất (đồng danh thuận tiện cho kiểm tra trạng thái unknown-write).
  AttendanceSaveOutcome? get lastOutcome => outcome;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;
  bool get isDirty => rows.any((r) => r.isDirty);
  int get dirtyCount => rows.where((r) => r.isDirty).length;
  int get unmarkedCount => rows.where((r) => r.draftStatus == null).length;
  List<AttendanceChange> get pendingChanges => rows.map((r) => r.toChange()).whereType<AttendanceChange>().toList();

  static bool isArrivedStatus(AttendanceStatus? s) => s == AttendanceStatus.present || s == AttendanceStatus.late;

  static bool isAbsentStatus(AttendanceStatus? s) =>
      s == AttendanceStatus.absent || s == AttendanceStatus.absentPermission;

  static int _sortBucket(AttendanceStatus? s) {
    if (isAbsentStatus(s)) return 0;
    if (s == null) return 1;
    return 2;
  }

  List<AttendanceRow> get visibleRows {
    final q = searchQuery.trim().toLowerCase();
    final indexed = <(int, AttendanceRow)>[
      for (var i = 0; i < rows.length; i++)
        if (_matchesFilter(rows[i], filter) && _matchesQuery(rows[i], q)) (i, rows[i]),
    ];
    indexed.sort((a, b) {
      final bucketCmp = _sortBucket(a.$2.draftStatus).compareTo(_sortBucket(b.$2.draftStatus));
      if (bucketCmp != 0) return bucketCmp;
      return a.$1.compareTo(b.$1);
    });
    return [for (final entry in indexed) entry.$2];
  }

  int countForFilter(TeacherAttendanceFilter target) => switch (target) {
    TeacherAttendanceFilter.all => rows.length,
    TeacherAttendanceFilter.unmarked => unmarkedCount,
    TeacherAttendanceFilter.present => rows.where((r) => isArrivedStatus(r.draftStatus)).length,
    TeacherAttendanceFilter.late => rows.where((r) => r.draftStatus == AttendanceStatus.late).length,
    TeacherAttendanceFilter.absent => rows.where((r) => isAbsentStatus(r.draftStatus)).length,
    TeacherAttendanceFilter.absentPermission =>
      rows.where((r) => r.draftStatus == AttendanceStatus.absentPermission).length,
  };

  TeacherAttendanceRowSlice? rowSliceFor(String studentId) {
    for (final r in rows) {
      if (r.studentId == studentId) {
        return TeacherAttendanceRowSlice(
          row: r,
          enabled: !isSubmitting && !(outcome?.hasUnknown ?? false),
          rowResult: rowResults[studentId],
        );
      }
    }
    return null;
  }

  static bool _matchesFilter(AttendanceRow r, TeacherAttendanceFilter f) => switch (f) {
    TeacherAttendanceFilter.all => true,
    TeacherAttendanceFilter.unmarked => r.draftStatus == null,
    TeacherAttendanceFilter.present => isArrivedStatus(r.draftStatus),
    TeacherAttendanceFilter.late => r.draftStatus == AttendanceStatus.late,
    TeacherAttendanceFilter.absent => isAbsentStatus(r.draftStatus),
    TeacherAttendanceFilter.absentPermission => r.draftStatus == AttendanceStatus.absentPermission,
  };

  static bool _matchesQuery(AttendanceRow r, String q) {
    if (q.isEmpty) return true;
    return VietnameseSearch.contains(r.student.fullName, q) || VietnameseSearch.contains(r.student.studentCode, q);
  }

  bool isScope(String classroomId, String dateKey) => this.classroomId == classroomId && this.dateKey == dateKey;

  TeacherAttendanceState updateRow(
    String studentId,
    AttendanceRow Function(AttendanceRow) update, {
    bool dropFromBulkUndo = false,
  }) {
    final nextResults = rowResults.containsKey(studentId)
        ? (Map<String, RowSaveResult>.of(rowResults)..remove(studentId))
        : rowResults;
    Map<String, AttendanceStatus?>? nextUndo = bulkUndoSnapshot;
    var clearUndo = false;
    if (dropFromBulkUndo && nextUndo != null && nextUndo.containsKey(studentId)) {
      final copy = Map<String, AttendanceStatus?>.of(nextUndo)..remove(studentId);
      if (copy.isEmpty) {
        clearUndo = true;
      } else {
        nextUndo = copy;
      }
    }
    return copyWith(
      rows: [for (final r in rows) r.studentId == studentId ? update(r) : r],
      rowResults: nextResults,
      bulkUndoSnapshot: nextUndo,
      clearBulkUndoSnapshot: clearUndo,
    );
  }

  TeacherAttendanceState copyWith({
    LoadStatus? status,
    List<AttendanceRow>? rows,
    String? searchQuery,
    TeacherAttendanceFilter? filter,
    Map<String, AttendanceStatus?>? bulkUndoSnapshot,
    bool clearBulkUndoSnapshot = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Map<String, RowSaveResult>? rowResults,
    AttendanceSaveOutcome? outcome,
    bool clearOutcome = false,
    int? submitSeq,
  }) {
    return TeacherAttendanceState(
      classroomId: classroomId,
      dateKey: dateKey,
      status: status ?? this.status,
      rows: rows ?? this.rows,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      bulkUndoSnapshot: clearBulkUndoSnapshot ? null : (bulkUndoSnapshot ?? this.bulkUndoSnapshot),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      submitStatus: submitStatus ?? this.submitStatus,
      rowResults: rowResults ?? this.rowResults,
      outcome: clearOutcome ? null : (outcome ?? this.outcome),
      submitSeq: submitSeq ?? this.submitSeq,
    );
  }

  @override
  List<Object?> get props => [
    classroomId,
    dateKey,
    status,
    rows,
    searchQuery,
    filter,
    bulkUndoSnapshot,
    failure,
    lastUpdated,
    submitStatus,
    rowResults,
    outcome,
    submitSeq,
  ];
}
