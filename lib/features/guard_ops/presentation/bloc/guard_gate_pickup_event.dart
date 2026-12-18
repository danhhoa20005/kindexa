part of 'guard_gate_pickup_bloc.dart';

/// Phân đoạn hiển thị của Tab 2 — Cổng đón trẻ, QR & OTP.
enum GuardGateSegment { classroomRoster, gateArrival, qrAndOtp }

/// Sự kiện của [GuardGatePickupBloc].
sealed class GuardGatePickupEvent extends Equatable {
  const GuardGatePickupEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardGateStarted extends GuardGatePickupEvent {
  const GuardGateStarted({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class GuardGateRefreshed extends GuardGatePickupEvent {
  const GuardGateRefreshed();
}

/// Kiểm tra ngày trường khi resume hoặc timer qua nửa đêm; không đổi lựa chọn lịch sử.
final class GuardGateClockChecked extends GuardGatePickupEvent {
  const GuardGateClockChecked();
}

/// Nhóm sự kiện cập nhật trạng thái giao diện đồng bộ của Tab Cổng đón trẻ.
sealed class GuardGateUiStateEvent extends GuardGatePickupEvent {
  const GuardGateUiStateEvent();
}

final class GuardGateSegmentChanged extends GuardGateUiStateEvent {
  const GuardGateSegmentChanged(this.segment);

  final GuardGateSegment segment;

  @override
  List<Object?> get props => [segment];
}

/// Bảo vệ xác nhận tường minh đã kiểm tra thực tế tại cổng sau khi đối soát không thấy bản ghi hoặc OTP treo (`KX-03`).
final class GuardGatePendingWriteAcknowledged extends GuardGateUiStateEvent {
  const GuardGatePendingWriteAcknowledged();
}

final class GuardGateClassroomSelected extends GuardGatePickupEvent {
  const GuardGateClassroomSelected(this.classroomId);

  final String classroomId;

  @override
  List<Object?> get props => [classroomId];
}

final class GuardGateStudentSearchChanged extends GuardGatePickupEvent {
  const GuardGateStudentSearchChanged(this.query, {this.loadMore = false});

  final String query;
  final bool loadMore;

  @override
  List<Object?> get props => [query, loadMore];
}

/// Ghi nhận bé đến cổng — luôn cố định `direction: 'arrival'` ở tầng data.
final class GuardGateArrivalRecorded extends GuardGatePickupEvent {
  const GuardGateArrivalRecorded({
    required this.studentId,
    required this.studentName,
    this.method = 'manual',
    this.note = '',
  });

  final String studentId;
  final String studentName;
  final String method;
  final String note;

  @override
  List<Object?> get props => [studentId, studentName, method, note];
}

/// Nhóm sự kiện bàn giao trẻ (xác nhận lịch đón, bàn giao trực tiếp, hoàn tác bàn giao — `droppable` chung).
sealed class GuardGateHandoverWriteEvent extends GuardGatePickupEvent {
  const GuardGateHandoverWriteEvent({this.expectedDateKey});

  final String? expectedDateKey;

  @override
  List<Object?> get props => [expectedDateKey];
}

/// Xác nhận bàn giao theo lịch đón đã đăng ký (`PATCH /pickups/:id/confirm`).
final class GuardGatePickupConfirmed extends GuardGateHandoverWriteEvent {
  const GuardGatePickupConfirmed({
    super.expectedDateKey,
    required this.pickupId,
    required this.identityVerified,
    required this.requiresPhoto,
    this.photoCompared = false,
    required this.requiresVehicle,
    this.vehicleCompared = false,
    this.confirmationNote = '',
    this.forceAbsentHandover = false,
  });

  final String pickupId;
  final bool identityVerified;
  final bool requiresPhoto;
  final bool photoCompared;
  final bool requiresVehicle;
  final bool vehicleCompared;
  final String confirmationNote;
  final bool forceAbsentHandover;

  @override
  List<Object?> get props => [
    ...super.props,
    pickupId,
    identityVerified,
    requiresPhoto,
    photoCompared,
    requiresVehicle,
    vehicleCompared,
    confirmationNote,
    forceAbsentHandover,
  ];
}

/// Bàn giao trả trẻ trực tiếp (`POST /pickups/direct-handover`) với đối chiếu bắt buộc.
final class GuardGateDirectHandoverSubmitted extends GuardGateHandoverWriteEvent {
  const GuardGateDirectHandoverSubmitted({
    super.expectedDateKey,
    required this.studentId,
    required this.studentName,
    required this.identityVerified,
    required this.requiresPhoto,
    this.photoCompared = false,
    required this.requiresVehicle,
    this.vehicleCompared = false,
    this.pickerKey = '',
    this.pickerId = '',
    this.pickerFullName = '',
    this.pickerPhone = '',
    this.pickerRelationship = '',
    this.otpId = '',
    this.note = '',
    this.forceAbsentHandover = false,
  });

  final String studentId;
  final String studentName;
  final bool identityVerified;
  final bool requiresPhoto;
  final bool photoCompared;
  final bool requiresVehicle;
  final bool vehicleCompared;
  final String pickerKey;
  final String pickerId;
  final String pickerFullName;
  final String pickerPhone;
  final String pickerRelationship;
  final String otpId;
  final String note;
  final bool forceAbsentHandover;

  @override
  List<Object?> get props => [
    ...super.props,
    studentId,
    studentName,
    identityVerified,
    requiresPhoto,
    photoCompared,
    requiresVehicle,
    vehicleCompared,
    pickerKey,
    pickerId,
    pickerFullName,
    pickerPhone,
    pickerRelationship,
    otpId,
    note,
    forceAbsentHandover,
  ];
}

final class GuardGateUndoHandoverSubmitted extends GuardGateHandoverWriteEvent {
  const GuardGateUndoHandoverSubmitted({required this.pickupId, required this.reason, super.expectedDateKey});

  final String pickupId;
  final String reason;

  @override
  List<Object?> get props => [...super.props, pickupId, reason];
}

final class GuardGateQrResolved extends GuardGatePickupEvent {
  const GuardGateQrResolved(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class GuardGateQrCleared extends GuardGateUiStateEvent {
  const GuardGateQrCleared();
}

final class GuardGateOtpRequested extends GuardGatePickupEvent {
  const GuardGateOtpRequested(this.params);

  final GuardRequestOtpParams params;

  @override
  List<Object?> get props => [params];
}

final class GuardGateOtpVerified extends GuardGatePickupEvent {
  const GuardGateOtpVerified({required this.challengeId, required this.otp});

  final String challengeId;
  final String otp;

  @override
  List<Object?> get props => [challengeId, otp];
}

final class GuardGateOtpReset extends GuardGateUiStateEvent {
  const GuardGateOtpReset();
}

final class GuardGateFeedbackCleared extends GuardGateUiStateEvent {
  const GuardGateFeedbackCleared();
}
