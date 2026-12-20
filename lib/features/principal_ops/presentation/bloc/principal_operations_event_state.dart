import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';

/// Các phân hệ con của tab Điều hành trường (`/principal/operations`).
enum PrincipalOpsSegment { classes, parents, security }

/// Sự kiện tab Điều hành trường.
sealed class PrincipalOperationsEvent extends Equatable {
  const PrincipalOperationsEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm sự kiện tải, làm mới hoặc chuyển phân mục tab Điều hành trường (`restartable` chung).
sealed class OperationsLoadScopeEvent extends PrincipalOperationsEvent {
  const OperationsLoadScopeEvent();
}

final class OperationsStarted extends OperationsLoadScopeEvent {
  const OperationsStarted();
}

final class OperationsRefreshed extends OperationsLoadScopeEvent {
  const OperationsRefreshed();
}

final class OperationsSegmentChanged extends OperationsLoadScopeEvent {
  const OperationsSegmentChanged(this.segment);

  final PrincipalOpsSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class OperationsStudentFilterChanged extends PrincipalOperationsEvent {
  const OperationsStudentFilterChanged({this.classroomId, this.clearClassroom = false, this.search});

  final String? classroomId;
  final bool clearClassroom;
  final String? search;

  @override
  List<Object?> get props => [classroomId, clearClassroom, search];
}

/// Nhóm thao tác tạo lớp, phân công chủ nhiệm, đổi trạng thái & chuyển lớp học sinh (`sequential` chung).
sealed class OpsClassStudentWriteEvent extends PrincipalOperationsEvent {
  const OpsClassStudentWriteEvent();
}

final class ClassroomCreated extends OpsClassStudentWriteEvent {
  const ClassroomCreated({
    required this.name,
    required this.ageGroup,
    required this.maxSize,
    required this.schoolYear,
    this.fullName = '',
    this.campus = '',
  });

  final String name;
  final String ageGroup;
  final int maxSize;
  final String schoolYear;
  final String fullName;
  final String campus;

  @override
  List<Object?> get props => [name, ageGroup, maxSize, schoolYear, fullName, campus];
}

final class HomeroomTeacherAssigned extends OpsClassStudentWriteEvent {
  const HomeroomTeacherAssigned({required this.classroomId, this.teacherId});

  final String classroomId;
  final String? teacherId;

  @override
  List<Object?> get props => [classroomId, teacherId];
}

final class StudentStatusChanged extends OpsClassStudentWriteEvent {
  const StudentStatusChanged({required this.studentId, required this.status, this.reason = ''});

  final String studentId;
  final String status;
  final String reason;

  @override
  List<Object?> get props => [studentId, status, reason];
}

final class StudentTransferred extends OpsClassStudentWriteEvent {
  const StudentTransferred({
    required this.studentId,
    required this.toClassroomId,
    required this.reason,
    this.idempotencyKey,
  });

  final String studentId;
  final String toClassroomId;
  final String reason;

  /// Khóa `Idempotency-Key` ghim theo phiên modal chuyển lớp để retry không tạo giao dịch đúp.
  final String? idempotencyKey;

  @override
  List<Object?> get props => [studentId, toClassroomId, reason, idempotencyKey];
}

/// Nhóm thao tác duyệt hồ sơ/nghỉ phép/góp ý phụ huynh & xử lý sự cố/khẩn cấp cổng (`sequential` chung).
sealed class OpsReviewAndSecurityWriteEvent extends PrincipalOperationsEvent {
  const OpsReviewAndSecurityWriteEvent();
}

final class OpsStudentLeaveReviewed extends OpsReviewAndSecurityWriteEvent {
  const OpsStudentLeaveReviewed({required this.id, required this.decision, this.reviewNote = ''});

  final String id;
  final String decision;
  final String reviewNote;

  @override
  List<Object?> get props => [id, decision, reviewNote];
}

final class OpsFeedbackResponded extends OpsReviewAndSecurityWriteEvent {
  const OpsFeedbackResponded({required this.id, required this.response, this.status = 'responded'});

  final String id;
  final String response;
  final String status;

  @override
  List<Object?> get props => [id, response, status];
}

final class OpsProfileChangeReviewed extends OpsReviewAndSecurityWriteEvent {
  const OpsProfileChangeReviewed({required this.id, required this.decision, this.reviewNote = ''});

  final String id;
  final String decision;
  final String reviewNote;

  @override
  List<Object?> get props => [id, decision, reviewNote];
}

final class SecurityIncidentAcknowledged extends OpsReviewAndSecurityWriteEvent {
  const SecurityIncidentAcknowledged(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class SecurityIncidentClosed extends OpsReviewAndSecurityWriteEvent {
  const SecurityIncidentClosed({required this.id, required this.resolutionNote});

  final String id;
  final String resolutionNote;

  @override
  List<Object?> get props => [id, resolutionNote];
}

final class OpsEmergencyResolved extends OpsReviewAndSecurityWriteEvent {
  const OpsEmergencyResolved({required this.id, required this.resolutionNote});

  final String id;
  final String resolutionNote;

  @override
  List<Object?> get props => [id, resolutionNote];
}

final class OpsTeacherContinuityLoaded extends PrincipalOperationsEvent {
  const OpsTeacherContinuityLoaded();
}

final class OpsTeacherContinuityReconciled extends OpsReviewAndSecurityWriteEvent {
  const OpsTeacherContinuityReconciled({this.autoPromoteSupport = true});

  final bool autoPromoteSupport;

  @override
  List<Object?> get props => [autoPromoteSupport];
}

/// Trạng thái tab Điều hành trường.
class PrincipalOperationsState extends Equatable {
  const PrincipalOperationsState({
    this.status = LoadStatus.initial,
    this.segment = PrincipalOpsSegment.classes,
    this.classrooms = const [],
    this.teacherCandidates = const [],
    this.students = const [],
    this.selectedClassroomId,
    this.searchQuery = '',
    this.studentLeaves = const [],
    this.parentFeedbacks = const [],
    this.profileChanges = const [],
    this.guardDashboard,
    this.incidents = const [],
    this.activeEmergency,
    this.continuitySummary,
    this.failure,
    this.partialFailure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.feedbackMessage,
    this.actionTick = 0,
  });

  final LoadStatus status;
  final PrincipalOpsSegment segment;
  final List<PrincipalClassroom> classrooms;
  final List<TeacherCandidate> teacherCandidates;
  final List<PrincipalStudent> students;
  final String? selectedClassroomId;
  final String searchQuery;
  final List<StudentLeaveItem> studentLeaves;
  final List<ParentFeedbackItem> parentFeedbacks;
  final List<ProfileChangeRequestItem> profileChanges;
  final GuardLiveDashboard? guardDashboard;
  final List<SecurityIncidentItem> incidents;
  final EmergencyModeInfo? activeEmergency;
  final PrincipalTeacherContinuitySummary? continuitySummary;
  final Failure? failure;
  final Failure? partialFailure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? feedbackMessage;
  final int actionTick;

  PrincipalOperationsState copyWith({
    LoadStatus? status,
    PrincipalOpsSegment? segment,
    List<PrincipalClassroom>? classrooms,
    List<TeacherCandidate>? teacherCandidates,
    List<PrincipalStudent>? students,
    String? selectedClassroomId,
    bool clearSelectedClassroom = false,
    String? searchQuery,
    List<StudentLeaveItem>? studentLeaves,
    List<ParentFeedbackItem>? parentFeedbacks,
    List<ProfileChangeRequestItem>? profileChanges,
    GuardLiveDashboard? guardDashboard,
    List<SecurityIncidentItem>? incidents,
    EmergencyModeInfo? activeEmergency,
    bool clearEmergency = false,
    PrincipalTeacherContinuitySummary? continuitySummary,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    String? feedbackMessage,
    int? actionTick,
  }) => PrincipalOperationsState(
    status: status ?? this.status,
    segment: segment ?? this.segment,
    classrooms: classrooms ?? this.classrooms,
    teacherCandidates: teacherCandidates ?? this.teacherCandidates,
    students: students ?? this.students,
    selectedClassroomId: clearSelectedClassroom ? null : (selectedClassroomId ?? this.selectedClassroomId),
    searchQuery: searchQuery ?? this.searchQuery,
    studentLeaves: studentLeaves ?? this.studentLeaves,
    parentFeedbacks: parentFeedbacks ?? this.parentFeedbacks,
    profileChanges: profileChanges ?? this.profileChanges,
    guardDashboard: guardDashboard ?? this.guardDashboard,
    incidents: incidents ?? this.incidents,
    activeEmergency: clearEmergency ? null : (activeEmergency ?? this.activeEmergency),
    continuitySummary: continuitySummary ?? this.continuitySummary,
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    feedbackMessage: feedbackMessage ?? this.feedbackMessage,
    actionTick: actionTick ?? this.actionTick,
  );

  @override
  List<Object?> get props => [
    status,
    segment,
    classrooms,
    teacherCandidates,
    students,
    selectedClassroomId,
    searchQuery,
    studentLeaves,
    parentFeedbacks,
    profileChanges,
    guardDashboard,
    incidents,
    activeEmergency,
    continuitySummary,
    failure,
    partialFailure,
    lastUpdated,
    submitStatus,
    submitFailure,
    feedbackMessage,
    actionTick,
  ];
}
