import 'package:equatable/equatable.dart';

/// Một đơn xin nghỉ học của học sinh (`/attendance/leave-requests`).
class LeaveRequest extends Equatable {
  const LeaveRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.classroomId,
    this.className = '',
    this.requesterId = '',
    this.requesterName = '',
    this.reviewNote = '',
    this.reviewerName = '',
    this.reviewedAt,
    this.createdAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String? classroomId;
  final String className;
  final String requesterId;
  final String requesterName;

  /// Ngày nghiệp vụ `yyyy-MM-dd`.
  final String startDate;

  /// Ngày nghiệp vụ `yyyy-MM-dd`.
  final String endDate;
  final String reason;

  /// pending | approved | rejected | cancelled.
  final String status;
  final String reviewNote;
  final String reviewerName;
  final DateTime? reviewedAt;
  final DateTime? createdAt;

  bool get hasReview => reviewNote.trim().isNotEmpty || reviewerName.trim().isNotEmpty;

  /// Khóa tháng `yyyy-MM` trích từ [startDate].
  String get startMonthKey => startDate.length >= 7 ? startDate.substring(0, 7) : '';

  /// Khóa tháng `yyyy-MM` trích từ [endDate] (dự phòng về [startMonthKey] nếu rỗng).
  String get endMonthKey => endDate.length >= 7 ? endDate.substring(0, 7) : startMonthKey;

  /// Kiểm tra đơn nghỉ có giao với tháng `yyyy-MM` hay không.
  bool matchesMonth(String monthKey) {
    final trimmed = monthKey.trim();
    if (trimmed.isEmpty) return true;
    final startM = startMonthKey;
    if (startM.isEmpty) return false;
    final endM = endMonthKey.isEmpty ? startM : endMonthKey;
    return startM.compareTo(trimmed) <= 0 && trimmed.compareTo(endM) <= 0;
  }

  /// Kiểm tra khoảng ngày nghỉ `[startDate, endDate]` có bao phủ `dateKey` (`yyyy-MM-dd`) hay không.
  bool coversDateKey(String dateKey) {
    final trimmed = dateKey.trim();
    if (trimmed.isEmpty || startDate.isEmpty) return false;
    final effectiveEnd = endDate.isEmpty ? startDate : endDate;
    return startDate.compareTo(trimmed) <= 0 && trimmed.compareTo(effectiveEnd) <= 0;
  }

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    classroomId,
    className,
    requesterId,
    requesterName,
    startDate,
    endDate,
    reason,
    status,
    reviewNote,
    reviewerName,
    reviewedAt,
    createdAt,
  ];
}

/// Dữ liệu tạo đơn xin nghỉ mới của phụ huynh.
class LeaveRequestDraft extends Equatable {
  const LeaveRequestDraft({
    required this.studentId,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  static const reasonMin = 5;
  static const reasonMax = 500;
  static const maxSchoolDays = 60;

  final String studentId;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;

  static DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

  /// Chọn mặc định hôm nay nếu là T2–T6, hoặc Thứ Hai kế tiếp nếu rơi vào cuối tuần.
  static DateTime defaultSchoolDay(DateTime today) {
    final day = dateOnly(today);
    if (day.weekday == DateTime.saturday) return DateTime(day.year, day.month, day.day + 2);
    if (day.weekday == DateTime.sunday) return DateTime(day.year, day.month, day.day + 1);
    return day;
  }

  static bool isValidDateOrder(DateTime start, DateTime end) => !dateOnly(end).isBefore(dateOnly(start));

  /// Đếm số ngày học (Thứ Hai – Thứ Sáu) trong khoảng `[start, end]`, khớp backend `getWeekdayDateKeys`.
  static int countSchoolWeekdays(DateTime start, DateTime end) {
    final s = DateTime.utc(start.year, start.month, start.day);
    final e = DateTime.utc(end.year, end.month, end.day);
    if (e.isBefore(s)) return 0;
    final totalDays = e.difference(s).inDays + 1;
    final fullWeeks = totalDays ~/ 7;
    var count = fullWeeks * 5;
    final remainder = totalDays % 7;
    for (var i = 0; i < remainder; i++) {
      final weekday = s.add(Duration(days: fullWeeks * 7 + i)).weekday;
      if (weekday >= DateTime.monday && weekday <= DateTime.friday) count++;
    }
    return count;
  }

  /// Backend yêu cầu khoảng nghỉ có ít nhất 1 ngày học Thứ Hai – Thứ Sáu.
  static bool hasSchoolWeekday(DateTime start, DateTime end) => countSchoolWeekdays(start, end) > 0;

  /// Backend giới hạn tối đa 60 ngày học (Thứ Hai – Thứ Sáu) cho một đơn.
  static bool isWithinMaxSchoolDays(DateTime start, DateTime end) => countSchoolWeekdays(start, end) <= maxSchoolDays;

  static bool isValidReason(String value) {
    final length = value.trim().length;
    return length >= reasonMin && length <= reasonMax;
  }

  bool isValidFor(DateTime today) {
    final todayOnly = dateOnly(today);
    final startOnly = dateOnly(startDate);
    final schoolDays = countSchoolWeekdays(startDate, endDate);
    return studentId.isNotEmpty &&
        !startOnly.isBefore(todayOnly) &&
        isValidDateOrder(startDate, endDate) &&
        schoolDays > 0 &&
        schoolDays <= maxSchoolDays &&
        isValidReason(reason);
  }

  @override
  List<Object?> get props => [studentId, startDate, endDate, reason];
}
