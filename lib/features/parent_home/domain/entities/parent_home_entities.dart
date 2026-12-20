import 'package:equatable/equatable.dart';

/// Tóm tắt điểm danh hôm nay của bé cho trang chủ phụ huynh.
class TodayAttendance extends Equatable {
  const TodayAttendance({
    this.status,
    this.checkInTime,
    this.checkOutTime,
    this.note = '',
    this.recordedByName = '',
    this.attendanceMethod = 'manual',
    this.skipAfternoonSnack = false,
  });

  /// present | late | absent | absent_permission | null.
  final String? status;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String note;
  final String recordedByName;
  final String attendanceMethod;
  final bool skipAfternoonSnack;

  bool get isRfidCheckIn => attendanceMethod == 'card' || attendanceMethod == 'rfid';
  bool get isDeviceCheckIn => attendanceMethod == 'biometric' || attendanceMethod == 'device';

  @override
  List<Object?> get props => [
    status,
    checkInTime,
    checkOutTime,
    note,
    recordedByName,
    attendanceMethod,
    skipAfternoonSnack,
  ];
}

/// Nhật ký chăm sóc riêng của bé trong ngày (`GET /students/:id/daily-reports`).
///
/// NOTE: Tuyệt đối không sao chép nội dung từ báo cáo lớp sang đối tượng này (`P-01`).
class TodayPersonalCare extends Equatable {
  const TodayPersonalCare({
    required this.dateKey,
    this.meals = '',
    this.sleep = '',
    this.activities = '',
    this.health = '',
    this.recordedByName = '',
    this.sentAt,
  });

  /// Ngày nghiệp vụ `yyyy-MM-dd` theo giờ trường (`Asia/Ho_Chi_Minh`).
  final String dateKey;
  final String meals;
  final String sleep;
  final String activities;
  final String health;
  final String recordedByName;
  final DateTime? sentAt;

  bool get hasContent => meals.isNotEmpty || sleep.isNotEmpty || activities.isNotEmpty || health.isNotEmpty;

  @override
  List<Object?> get props => [dateKey, meals, sleep, activities, health, recordedByName, sentAt];
}

/// Báo cáo chăm sóc chung của lớp kèm lưu ý riêng gắn đúng `studentId` (`GET /class-communication/care-reports`).
class TodayClassCare extends Equatable {
  const TodayClassCare({
    required this.dateKey,
    this.className = '',
    this.meals = '',
    this.sleep = '',
    this.activities = '',
    this.health = '',
    this.privateNote = '',
    this.recordedByName = '',
    this.sentAt,
  });

  /// Ngày nghiệp vụ `yyyy-MM-dd` theo giờ trường (`Asia/Ho_Chi_Minh`).
  final String dateKey;
  final String className;
  final String meals;
  final String sleep;
  final String activities;
  final String health;
  final String privateNote;
  final String recordedByName;
  final DateTime? sentAt;

  bool get hasSharedContent => meals.isNotEmpty || sleep.isNotEmpty || activities.isNotEmpty || health.isNotEmpty;

  bool get hasContent => hasSharedContent || privateNote.isNotEmpty;

  @override
  List<Object?> get props => [
    dateKey,
    className,
    meals,
    sleep,
    activities,
    health,
    privateNote,
    recordedByName,
    sentAt,
  ];
}

/// Trạng thái lịch đón & bàn giao hôm nay của bé (`GET /pickups?studentId=...&pickupDate=...`).
class TodayPickupStatus extends Equatable {
  const TodayPickupStatus({
    required this.status,
    this.confirmedAt,
    this.pickerName = '',
    this.pickerRelationship = '',
    this.confirmedByName = '',
    this.expectedPickupTime = '',
  });

  /// `scheduled | confirmed | cancelled`.
  final String status;
  final DateTime? confirmedAt;
  final String pickerName;
  final String pickerRelationship;
  final String confirmedByName;
  final String expectedPickupTime;

  bool get isConfirmed => status == 'confirmed';
  bool get isScheduled => status == 'scheduled';

  @override
  List<Object?> get props => [status, confirmedAt, pickerName, pickerRelationship, confirmedByName, expectedPickupTime];
}

/// Tóm tắt sổ chăm sóc hôm nay của lớp kèm lưu ý riêng của bé (giữ tương thích hợp đồng cũ).
class TodayCareSummary extends Equatable {
  const TodayCareSummary({
    required this.dateKey,
    this.activities = '',
    this.meals = '',
    this.sleep = '',
    this.health = '',
    this.privateNote = '',
    this.recordedByName = '',
    this.sentAt,
  });

  final String dateKey;
  final String activities;
  final String meals;
  final String sleep;
  final String health;
  final String privateNote;
  final String recordedByName;
  final DateTime? sentAt;

  bool get hasContent =>
      activities.isNotEmpty || meals.isNotEmpty || sleep.isNotEmpty || health.isNotEmpty || privateNote.isNotEmpty;

  @override
  List<Object?> get props => [dateKey, activities, meals, sleep, health, privateNote, recordedByName, sentAt];
}

/// Tóm tắt các món chính trong thực đơn hôm nay.
class TodayMenuSummary extends Equatable {
  const TodayMenuSummary({
    this.breakfast = '',
    this.lunch = '',
    this.afternoonSnack = '',
    this.dinner = '',
    this.totalCalories = 0,
    this.className = '',
    this.isWeekPublished = true,
  });

  final String breakfast;
  final String lunch;
  final String afternoonSnack;
  final String dinner;
  final int totalCalories;
  final String className;
  final bool isWeekPublished;

  bool get hasDishes => breakfast.isNotEmpty || lunch.isNotEmpty || afternoonSnack.isNotEmpty || dinner.isNotEmpty;

  @override
  List<Object?> get props => [breakfast, lunch, afternoonSnack, dinner, totalCalories, className, isWeekPublished];
}

/// Tổng hợp học phí còn phải đóng của bé (chỉ đọc).
class TuitionDueSummary extends Equatable {
  const TuitionDueSummary({
    required this.totalRemaining,
    required this.unpaidCount,
    required this.totalInvoices,
    this.nearestDueDate,
  });

  final int totalRemaining;
  final int unpaidCount;
  final int totalInvoices;
  final DateTime? nearestDueDate;

  bool get hasDue => unpaidCount > 0 && totalRemaining > 0;

  @override
  List<Object?> get props => [totalRemaining, unpaidCount, totalInvoices, nearestDueDate];
}

/// Thông báo lớp mới nhất hiển thị rút gọn trên trang chủ.
class HomeAnnouncementItem extends Equatable {
  const HomeAnnouncementItem({
    required this.id,
    required this.title,
    required this.content,
    this.className = '',
    this.createdByName = '',
    this.publishedAt,
  });

  final String id;
  final String title;
  final String content;
  final String className;
  final String createdByName;
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [id, title, content, className, createdByName, publishedAt];
}
