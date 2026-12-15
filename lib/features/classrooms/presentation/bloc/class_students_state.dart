part of 'class_students_bloc.dart';

/// Bộ lọc trạng thái điểm danh hôm nay trên danh sách lớp.
enum AttendanceStatusFilter { all, present, late, absent, absentPermission, notRecorded }

final class ClassStudentsState extends Equatable {
  const ClassStudentsState({
    this.classroomId,
    this.status = LoadStatus.initial,
    this.students = const [],
    this.attendanceByStudent = const {},
    this.dietaryFlagsByStudent = const {},
    this.search = '',
    this.filter = AttendanceStatusFilter.all,
    this.page = 1,
    this.hasMore = false,
    this.total = 0,
    this.isLoadingMore = false,
    this.createForbidden = false,
    this.failure,
    this.attendanceFailure,
    this.dietaryFailure,
    this.loadMoreFailure,
    this.lastUpdated,
  });

  final String? classroomId;
  final LoadStatus status;
  final List<StudentSummary> students;
  final Map<String, AttendanceRecord> attendanceByStudent;
  final Map<String, ClassroomStudentDietFlag> dietaryFlagsByStudent;
  final String search;
  final AttendanceStatusFilter filter;
  final int page;
  final bool hasMore;
  final int total;
  final bool isLoadingMore;
  final bool createForbidden;
  final Failure? failure;
  final Failure? attendanceFailure;
  final Failure? dietaryFailure;
  final Failure? loadMoreFailure;
  final DateTime? lastUpdated;

  AttendanceRecord? attendanceFor(String studentId) => attendanceByStudent[studentId];

  ClassroomStudentDietFlag? dietFlagFor(String studentId) => dietaryFlagsByStudent[studentId];

  static int _sortBucket(AttendanceStatus? s) {
    if (s == AttendanceStatus.absent || s == AttendanceStatus.absentPermission) return 0;
    if (s == null) return 1;
    return 2;
  }

  List<StudentSummary> get visibleStudents {
    final base = filter == AttendanceStatusFilter.all
        ? students
        : students.where((s) => _matches(s.id, filter)).toList(growable: false);
    if (attendanceByStudent.isEmpty || base.length <= 1) return base;
    final indexed = <(int, StudentSummary)>[for (var i = 0; i < base.length; i++) (i, base[i])];
    indexed.sort((a, b) {
      final bucketA = _sortBucket(attendanceByStudent[a.$2.id]?.status);
      final bucketB = _sortBucket(attendanceByStudent[b.$2.id]?.status);
      if (bucketA != bucketB) return bucketA.compareTo(bucketB);
      return a.$1.compareTo(b.$1);
    });
    return [for (final e in indexed) e.$2];
  }

  int countFor(AttendanceStatusFilter target) {
    if (target == AttendanceStatusFilter.all) return students.length;
    return students.where((s) => _matches(s.id, target)).length;
  }

  bool _matches(String studentId, AttendanceStatusFilter target) {
    final status = attendanceByStudent[studentId]?.status;
    return switch (target) {
      AttendanceStatusFilter.all => true,
      AttendanceStatusFilter.present => status == AttendanceStatus.present || status == AttendanceStatus.late,
      AttendanceStatusFilter.late => status == AttendanceStatus.late,
      AttendanceStatusFilter.absent => status == AttendanceStatus.absent || status == AttendanceStatus.absentPermission,
      AttendanceStatusFilter.absentPermission => status == AttendanceStatus.absentPermission,
      AttendanceStatusFilter.notRecorded => status == null,
    };
  }

  ClassStudentsState copyWith({
    LoadStatus? status,
    List<StudentSummary>? students,
    Map<String, AttendanceRecord>? attendanceByStudent,
    Map<String, ClassroomStudentDietFlag>? dietaryFlagsByStudent,
    String? search,
    AttendanceStatusFilter? filter,
    int? page,
    bool? hasMore,
    int? total,
    bool? isLoadingMore,
    bool? createForbidden,
    Failure? failure,
    bool clearFailure = false,
    Failure? attendanceFailure,
    bool clearAttendanceFailure = false,
    Failure? dietaryFailure,
    bool clearDietaryFailure = false,
    Failure? loadMoreFailure,
    bool clearLoadMoreFailure = false,
    DateTime? lastUpdated,
  }) {
    return ClassStudentsState(
      classroomId: classroomId,
      status: status ?? this.status,
      students: students ?? this.students,
      attendanceByStudent: attendanceByStudent ?? this.attendanceByStudent,
      dietaryFlagsByStudent: dietaryFlagsByStudent ?? this.dietaryFlagsByStudent,
      search: search ?? this.search,
      filter: filter ?? this.filter,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      createForbidden: createForbidden ?? this.createForbidden,
      failure: clearFailure ? null : (failure ?? this.failure),
      attendanceFailure: clearAttendanceFailure ? null : (attendanceFailure ?? this.attendanceFailure),
      dietaryFailure: clearDietaryFailure ? null : (dietaryFailure ?? this.dietaryFailure),
      loadMoreFailure: clearLoadMoreFailure ? null : (loadMoreFailure ?? this.loadMoreFailure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    classroomId,
    status,
    students,
    attendanceByStudent,
    dietaryFlagsByStudent,
    search,
    filter,
    page,
    hasMore,
    total,
    isLoadingMore,
    createForbidden,
    failure,
    attendanceFailure,
    dietaryFailure,
    loadMoreFailure,
    lastUpdated,
  ];
}
