part of 'nutrition_bloc.dart';

/// Sự kiện tải thực đơn tuần, dị ứng bé/lớp và vận hành suất ăn (với giáo viên).
sealed class NutritionEvent extends Equatable {
  const NutritionEvent();

  @override
  List<Object?> get props => [];
}

final class NutritionRequested extends NutritionEvent {
  const NutritionRequested({this.classroomId, this.studentId, required this.isTeacher});

  final String? classroomId;
  final String? studentId;
  final bool isTeacher;

  @override
  List<Object?> get props => [classroomId, studentId, isTeacher];
}

final class NutritionRefreshed extends NutritionEvent {
  const NutritionRefreshed({this.classroomId, this.studentId, required this.isTeacher});

  final String? classroomId;
  final String? studentId;
  final bool isTeacher;

  @override
  List<Object?> get props => [classroomId, studentId, isTeacher];
}

final class NutritionMenuSelected extends NutritionEvent {
  const NutritionMenuSelected(this.menuId);

  final String menuId;

  @override
  List<Object?> get props => [menuId];
}

/// Giáo viên đổi ngày xem thông tin suất ăn & lịch sử giao nhận.
final class NutritionServingDateSelected extends NutritionEvent {
  const NutritionServingDateSelected(this.dateKey);

  final String dateKey;

  @override
  List<Object?> get props => [dateKey];
}

/// Tải lại riêng trạng thái nhận suất ăn của ngày đang chọn (giáo viên).
final class NutritionMealServingRefreshed extends NutritionEvent {
  const NutritionMealServingRefreshed({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}

/// Giáo viên xác nhận nhận suất ăn hôm nay của lớp (server-confirmed, `droppable()`).
final class NutritionMealReceiptSubmitted extends NutritionEvent {
  const NutritionMealReceiptSubmitted({required this.count, this.note = ''});

  final int count;
  final String note;

  @override
  List<Object?> get props => [count, note];
}

/// Đặt lại trạng thái gửi xác nhận suất ăn khi mở mới hoặc đóng sheet.
final class NutritionMealReceiptStatusCleared extends NutritionEvent {
  const NutritionMealReceiptStatusCleared();
}

/// Tải danh sách phiếu báo cắt suất ăn của lớp hiện tại (`GET /nutrition/meal-cancellations`).
final class NutritionMealCancellationsLoaded extends NutritionEvent {
  const NutritionMealCancellationsLoaded();
}

/// Nhóm sự kiện thao tác báo Bếp của giáo viên (`report-morning`, tạo/hủy `meal-cancellations`).
sealed class NutritionTeacherKitchenActionEvent extends NutritionEvent {
  const NutritionTeacherKitchenActionEvent();
}

final class NutritionMorningReportConfirmed extends NutritionTeacherKitchenActionEvent {
  const NutritionMorningReportConfirmed();
}

final class NutritionMealCancellationCreated extends NutritionTeacherKitchenActionEvent {
  const NutritionMealCancellationCreated(this.params);

  final CreateClassMealCancellationParams params;

  @override
  List<Object?> get props => [params];
}

final class NutritionMealCancellationRevoked extends NutritionTeacherKitchenActionEvent {
  const NutritionMealCancellationRevoked(this.cancellationId);

  final String cancellationId;

  @override
  List<Object?> get props => [cancellationId];
}
