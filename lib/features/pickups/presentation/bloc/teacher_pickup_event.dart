part of 'teacher_pickup_bloc.dart';

/// Yêu cầu bàn giao trẻ sau khi giáo viên đã chọn người đón và xác minh danh tính.
class TeacherHandoverRequest extends Equatable {
  const TeacherHandoverRequest({
    required this.studentId,
    required this.studentName,
    required this.identityVerified,
    this.scheduledPickupId,
    this.pickerId = '',
    this.pickerKey = '',
    this.confirmationNote = '',
    this.photoCompared = false,
    this.vehicleCompared = false,
    this.forceAbsentHandover = false,
    this.skipAfternoonSnack = false,
  });

  final String studentId;
  final String studentName;

  /// Bắt buộc tích "Đã đối chiếu danh tính người đón".
  final bool identityVerified;

  /// Có giá trị khi xác nhận lịch `scheduled` có sẵn (`PATCH /pickups/:id/confirm`).
  final String? scheduledPickupId;
  final String pickerId;
  final String pickerKey;
  final String confirmationNote;
  final bool photoCompared;
  final bool vehicleCompared;

  /// Chỉ đặt `true` sau khi server trả 409 vắng mặt và giáo viên xác nhận tường minh.
  final bool forceAbsentHandover;

  /// Đón về sớm trước bữa xế chiều — tự động báo Nhà bếp giảm suất ăn xế (`b10ccab4`).
  final bool skipAfternoonSnack;

  TeacherHandoverRequest copyWith({bool? forceAbsentHandover, bool? skipAfternoonSnack}) => TeacherHandoverRequest(
    studentId: studentId,
    studentName: studentName,
    identityVerified: identityVerified,
    scheduledPickupId: scheduledPickupId,
    pickerId: pickerId,
    pickerKey: pickerKey,
    confirmationNote: confirmationNote,
    photoCompared: photoCompared,
    vehicleCompared: vehicleCompared,
    forceAbsentHandover: forceAbsentHandover ?? this.forceAbsentHandover,
    skipAfternoonSnack: skipAfternoonSnack ?? this.skipAfternoonSnack,
  );

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    identityVerified,
    scheduledPickupId,
    pickerId,
    pickerKey,
    confirmationNote,
    photoCompared,
    vehicleCompared,
    forceAbsentHandover,
    skipAfternoonSnack,
  ];
}

sealed class TeacherPickupEvent extends Equatable {
  const TeacherPickupEvent();

  @override
  List<Object?> get props => [];
}

final class TeacherPickupClassChanged extends TeacherPickupEvent {
  const TeacherPickupClassChanged(this.classroomId);

  final String classroomId;

  @override
  List<Object?> get props => [classroomId];
}

final class TeacherPickupDateChanged extends TeacherPickupEvent {
  const TeacherPickupDateChanged(this.dateKey);

  final String dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class TeacherPickupRefreshed extends TeacherPickupEvent {
  const TeacherPickupRefreshed();
}

final class TeacherPickupFilterChanged extends TeacherPickupEvent {
  const TeacherPickupFilterChanged(this.filter);

  final PickupRosterFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class TeacherPickupSearchChanged extends TeacherPickupEvent {
  const TeacherPickupSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TeacherPickupHandoverSubmitted extends TeacherPickupEvent {
  const TeacherPickupHandoverSubmitted(this.request);

  final TeacherHandoverRequest request;

  @override
  List<Object?> get props => [request];
}

/// Giáo viên hủy hộp thoại xác nhận bàn giao ngoại lệ (trẻ vắng mặt).
final class TeacherPickupAbsentConfirmationDismissed extends TeacherPickupEvent {
  const TeacherPickupAbsentConfirmationDismissed();
}

/// Hoàn tác bàn giao nhầm trong ngày (bắt buộc có lý do).
final class TeacherPickupUndoRequested extends TeacherPickupEvent {
  const TeacherPickupUndoRequested({required this.pickupId, required this.reason});

  final String pickupId;
  final String reason;

  @override
  List<Object?> get props => [pickupId, reason];
}

/// Giáo viên xác nhận tường minh đã kiểm tra thực tế sau khi sổ lớp tải lại thành công (`KX-03`).
final class TeacherPickupPendingWriteAcknowledged extends TeacherPickupEvent {
  const TeacherPickupPendingWriteAcknowledged();
}
