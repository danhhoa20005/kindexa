import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import 'hr_staffing_event.dart';

/// Trạng thái phân công giáo viên, ca trực, dạy thay & chuyển lớp học sinh (Tab 2 HR).
class HrStaffingState extends Equatable {
  const HrStaffingState({
    required this.date,
    this.segment = HrStaffingSegment.classrooms,
    this.status = LoadStatus.initial,
    this.submitStatus = SubmitStatus.idle,
    this.overview,
    this.classrooms = const [],
    this.teacherCandidates = const [],
    this.activeEmployees = const [],
    this.students = const [],
    this.studentSearch = '',
    this.studentsLoading = false,
    this.transferHistoryStatus = LoadStatus.initial,
    this.transferHistory = const [],
    this.continuityReport,
    this.failure,
    this.partialFailure,
    this.actionFailure,
    this.actionMessage,
    this.lastUpdated,
  });

  final DateTime date;
  final HrStaffingSegment segment;
  final LoadStatus status;
  final SubmitStatus submitStatus;
  final StaffingOverview? overview;
  final List<ClassroomOption> classrooms;
  final List<TeacherCandidate> teacherCandidates;
  final List<HrEmployee> activeEmployees;
  final List<HrStudentItem> students;
  final String studentSearch;
  final bool studentsLoading;
  final LoadStatus transferHistoryStatus;
  final List<StudentTransferRecord> transferHistory;
  final HrTeacherContinuityReport? continuityReport;
  final Failure? failure;
  final Failure? partialFailure;
  final Failure? actionFailure;
  final String? actionMessage;
  final DateTime? lastUpdated;

  HrStaffingState copyWith({
    DateTime? date,
    HrStaffingSegment? segment,
    LoadStatus? status,
    SubmitStatus? submitStatus,
    StaffingOverview? overview,
    bool clearOverview = false,
    List<ClassroomOption>? classrooms,
    List<TeacherCandidate>? teacherCandidates,
    List<HrEmployee>? activeEmployees,
    List<HrStudentItem>? students,
    String? studentSearch,
    bool? studentsLoading,
    LoadStatus? transferHistoryStatus,
    List<StudentTransferRecord>? transferHistory,
    HrTeacherContinuityReport? continuityReport,
    bool clearContinuityReport = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    String? actionMessage,
    bool clearActionMessage = false,
    DateTime? lastUpdated,
  }) => HrStaffingState(
    date: date ?? this.date,
    segment: segment ?? this.segment,
    status: status ?? this.status,
    submitStatus: submitStatus ?? this.submitStatus,
    overview: clearOverview ? null : (overview ?? this.overview),
    classrooms: classrooms ?? this.classrooms,
    teacherCandidates: teacherCandidates ?? this.teacherCandidates,
    activeEmployees: activeEmployees ?? this.activeEmployees,
    students: students ?? this.students,
    studentSearch: studentSearch ?? this.studentSearch,
    studentsLoading: studentsLoading ?? this.studentsLoading,
    transferHistoryStatus: transferHistoryStatus ?? this.transferHistoryStatus,
    transferHistory: transferHistory ?? this.transferHistory,
    continuityReport: clearContinuityReport ? null : (continuityReport ?? this.continuityReport),
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    actionMessage: clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    date,
    segment,
    status,
    submitStatus,
    overview,
    classrooms,
    teacherCandidates,
    activeEmployees,
    students,
    studentSearch,
    studentsLoading,
    transferHistoryStatus,
    transferHistory,
    continuityReport,
    failure,
    partialFailure,
    actionFailure,
    actionMessage,
    lastUpdated,
  ];
}
