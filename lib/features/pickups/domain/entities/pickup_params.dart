import 'package:equatable/equatable.dart';

/// Tham số phụ huynh đăng ký lịch đón mới (`POST /pickups`).
class CreatePickupParams extends Equatable {
  const CreatePickupParams({
    required this.studentId,
    required this.pickerId,
    required this.pickupDate,
    this.expectedPickupTime = '',
    this.note = '',
  });

  final String studentId;
  final String pickerId;
  final String pickupDate;
  final String expectedPickupTime;
  final String note;

  @override
  List<Object?> get props => [studentId, pickerId, pickupDate, expectedPickupTime, note];
}

/// Tham số giáo viên xác nhận lịch đón đã đăng ký (`PATCH /pickups/:id/confirm`).
class ConfirmPickupParams extends Equatable {
  const ConfirmPickupParams({
    required this.pickupId,
    this.confirmationNote = '',
    this.photoCompared = false,
    this.vehicleCompared = false,
    this.forceAbsentHandover = false,
  });

  final String pickupId;
  final String confirmationNote;
  final bool photoCompared;
  final bool vehicleCompared;
  final bool forceAbsentHandover;

  @override
  List<Object?> get props => [pickupId, confirmationNote, photoCompared, vehicleCompared, forceAbsentHandover];
}

/// Tham số giáo viên bàn giao trực tiếp tại lớp (`POST /pickups/direct-handover`).
class DirectHandoverParams extends Equatable {
  const DirectHandoverParams({
    required this.studentId,
    required this.pickupDate,
    this.pickerId = '',
    this.pickerKey = '',
    this.note = '',
    this.forceAbsentHandover = false,
  });

  final String studentId;
  final String pickupDate;
  final String pickerId;
  final String pickerKey;
  final String note;
  final bool forceAbsentHandover;

  @override
  List<Object?> get props => [studentId, pickupDate, pickerId, pickerKey, note, forceAbsentHandover];
}

/// Bộ lọc danh sách trả trẻ của giáo viên (mặc định `all` hiển thị toàn bộ học sinh lớp).
enum PickupRosterFilter { all, waiting, unmarked, departed, absent }
