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
    this.skipAfternoonSnack = false,
  });

  final String studentId;
  final String pickupDate;
  final String pickerId;
  final String pickerKey;
  final String note;
  final bool forceAbsentHandover;
  final bool skipAfternoonSnack;

  @override
  List<Object?> get props => [
    studentId,
    pickupDate,
    pickerId,
    pickerKey,
    note,
    forceAbsentHandover,
    skipAfternoonSnack,
  ];
}

/// Bộ lọc danh sách trả trẻ của giáo viên (mặc định `all` hiển thị toàn bộ học sinh lớp).
enum PickupRosterFilter { all, waiting, unmarked, departed, absent }

/// Dữ liệu nháp một người đón ủy quyền gửi qua `POST /pickups` (`mode: 'save_authorized_pickers'`).
///
/// SECURITY: Khi giữ lại người đón cũ đã có [id] (`_id`), để [identityCard] = `null` để backend
/// tự động bảo toàn CCCD gốc trên hồ sơ mà không lưu/gửi lại CCCD thô từ client.
class AuthorizedPickerDraftItem extends Equatable {
  const AuthorizedPickerDraftItem({
    this.id = '',
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.identityCard,
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String phone;
  final String relationship;
  final String? identityCard;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;
  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    fullName,
    phone,
    relationship,
    identityCard,
    photoUrl,
    vehicleType,
    vehiclePlate,
    isActive,
  ];
}

/// Tham số phụ huynh lưu & gửi duyệt danh sách người đón ủy quyền (`POST /pickups`).
class SaveAuthorizedPickersParams extends Equatable {
  const SaveAuthorizedPickersParams({required this.studentId, required this.authorizedPickers});

  final String studentId;
  final List<AuthorizedPickerDraftItem> authorizedPickers;

  @override
  List<Object?> get props => [studentId, authorizedPickers];
}
