import 'package:equatable/equatable.dart';

/// Phân đoạn trong Tab 2 (Phân công lớp / Ca trực & Thay thế / Chuyển lớp).
enum HrStaffingSegment { classrooms, shifts, transfers }

sealed class HrStaffingEvent extends Equatable {
  const HrStaffingEvent();

  @override
  List<Object?> get props => const [];
}

/// Nhóm sự kiện tải, làm mới hoặc đổi ngày điều phối nhân sự (`restartable` chung).
sealed class HrStaffingLoadEvent extends HrStaffingEvent {
  const HrStaffingLoadEvent();
}

final class HrStaffingStarted extends HrStaffingLoadEvent {
  const HrStaffingStarted({this.date});

  final DateTime? date;

  @override
  List<Object?> get props => [date];
}

final class HrStaffingRefreshed extends HrStaffingLoadEvent {
  const HrStaffingRefreshed();
}

final class HrStaffingDateChanged extends HrStaffingLoadEvent {
  const HrStaffingDateChanged(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

/// Nhóm sự kiện cập nhật tab và xóa phản hồi giao diện đồng bộ của Tab Điều phối.
sealed class HrStaffingUiStateEvent extends HrStaffingEvent {
  const HrStaffingUiStateEvent();
}

final class HrStaffingSegmentChanged extends HrStaffingUiStateEvent {
  const HrStaffingSegmentChanged(this.segment);

  final HrStaffingSegment segment;

  @override
  List<Object?> get props => [segment];
}

/// Nhóm thao tác phân công giáo viên lớp học (`sequential` chung).
sealed class HrStaffingClassroomMutationEvent extends HrStaffingEvent {
  const HrStaffingClassroomMutationEvent();
}

final class HrHomeroomAssigned extends HrStaffingClassroomMutationEvent {
  const HrHomeroomAssigned({required this.classroomId, this.teacherId});

  final String classroomId;
  final String? teacherId;

  @override
  List<Object?> get props => [classroomId, teacherId];
}

final class HrClassroomStaffAssigned extends HrStaffingClassroomMutationEvent {
  const HrClassroomStaffAssigned({
    required this.classroomId,
    this.homeroomTeacherId,
    this.supportTeacherIds = const [],
    this.requiredTeachers = 1,
    this.teachingWeekdays = const [1, 2, 3, 4, 5],
  });

  final String classroomId;
  final String? homeroomTeacherId;
  final List<String> supportTeacherIds;
  final int requiredTeachers;
  final List<int> teachingWeekdays;

  @override
  List<Object?> get props => [classroomId, homeroomTeacherId, supportTeacherIds, requiredTeachers, teachingWeekdays];
}

/// Nhóm thao tác tạo/hủy ca trực & người thay thế (`sequential` chung).
sealed class HrStaffingScheduleMutationEvent extends HrStaffingEvent {
  const HrStaffingScheduleMutationEvent();
}

final class HrShiftCreated extends HrStaffingScheduleMutationEvent {
  const HrShiftCreated({
    required this.employeeId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.weekdays,
    required this.validFrom,
    required this.validUntil,
  });

  final String employeeId;
  final String name;
  final String startTime;
  final String endTime;
  final List<int> weekdays;
  final String validFrom;
  final String validUntil;

  @override
  List<Object?> get props => [employeeId, name, startTime, endTime, weekdays, validFrom, validUntil];
}

final class HrShiftCancelled extends HrStaffingScheduleMutationEvent {
  const HrShiftCancelled(this.shiftId);

  final String shiftId;

  @override
  List<Object?> get props => [shiftId];
}

final class HrReplacementCreated extends HrStaffingScheduleMutationEvent {
  const HrReplacementCreated({
    required this.date,
    required this.kind,
    required this.absentEmployeeId,
    required this.replacementEmployeeId,
    this.classroomId,
    this.shiftId,
    this.note = '',
  });

  final String date;
  final String kind;
  final String absentEmployeeId;
  final String replacementEmployeeId;
  final String? classroomId;
  final String? shiftId;
  final String note;

  @override
  List<Object?> get props => [date, kind, absentEmployeeId, replacementEmployeeId, classroomId, shiftId, note];
}

final class HrReplacementCancelled extends HrStaffingScheduleMutationEvent {
  const HrReplacementCancelled(this.replacementId);

  final String replacementId;

  @override
  List<Object?> get props => [replacementId];
}

final class HrStudentSearchChanged extends HrStaffingEvent {
  const HrStudentSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class HrStudentTransferHistoryRequested extends HrStaffingEvent {
  const HrStudentTransferHistoryRequested(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class HrStudentTransferred extends HrStaffingEvent {
  const HrStudentTransferred({
    required this.studentId,
    required this.toClassroomId,
    required this.reason,
    this.effectiveDate,
    this.idempotencyKey,
  });

  final String studentId;
  final String toClassroomId;
  final String reason;
  final String? effectiveDate;

  /// Khóa `Idempotency-Key` ghim theo phiên modal chuyển lớp để retry không tạo giao dịch đúp.
  final String? idempotencyKey;

  @override
  List<Object?> get props => [studentId, toClassroomId, reason, effectiveDate, idempotencyKey];
}

final class HrStaffingFeedbackCleared extends HrStaffingUiStateEvent {
  const HrStaffingFeedbackCleared();
}

final class HrTeacherContinuityRequested extends HrStaffingEvent {
  const HrTeacherContinuityRequested({this.date});

  final DateTime? date;

  @override
  List<Object?> get props => [date];
}

final class HrTeacherContinuityReconciled extends HrStaffingEvent {
  const HrTeacherContinuityReconciled({this.classroomId, this.autoPromoteSupport = false});

  final String? classroomId;
  final bool autoPromoteSupport;

  @override
  List<Object?> get props => [classroomId, autoPromoteSupport];
}

final class HrStudentRfidCardUpdated extends HrStaffingEvent {
  const HrStudentRfidCardUpdated({required this.studentId, required this.attendanceCardId});

  final String studentId;
  final String attendanceCardId;

  @override
  List<Object?> get props => [studentId, attendanceCardId];
}
