part of 'parent_pickup_bloc.dart';

sealed class ParentPickupEvent extends Equatable {
  const ParentPickupEvent();

  @override
  List<Object?> get props => [];
}

/// Mở trang hoặc phụ huynh đổi con.
final class ParentPickupStudentChanged extends ParentPickupEvent {
  const ParentPickupStudentChanged({required this.studentId, this.pickupDate, this.force = false});

  final String studentId;

  /// `null` = mặc định hôm nay theo API `GET /pickups?studentId=<id>`.
  final String? pickupDate;
  final bool force;

  @override
  List<Object?> get props => [studentId, pickupDate, force];
}

/// Đổi ngày xem lịch đón (`null` = hôm nay).
final class ParentPickupDateChanged extends ParentPickupEvent {
  const ParentPickupDateChanged(this.pickupDate);

  final String? pickupDate;

  @override
  List<Object?> get props => [pickupDate];
}

final class ParentPickupRefreshed extends ParentPickupEvent {
  const ParentPickupRefreshed();
}

/// Hủy một lịch đón đang ở trạng thái `scheduled`.
final class ParentPickupCancelRequested extends ParentPickupEvent {
  const ParentPickupCancelRequested({required this.pickupId, required this.reason});

  final String pickupId;
  final String reason;

  @override
  List<Object?> get props => [pickupId, reason];
}

/// Phụ huynh thêm nhanh người đón ủy quyền gửi nhà trường phê duyệt (`POST /pickups` `save_authorized_pickers`).
final class ParentPickupAuthorizedPickerAdded extends ParentPickupEvent {
  const ParentPickupAuthorizedPickerAdded(this.picker);

  final AuthorizedPickerDraftItem picker;

  @override
  List<Object?> get props => [picker];
}
