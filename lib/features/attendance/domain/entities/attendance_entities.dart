import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';

/// Trạng thái điểm danh hợp lệ theo hợp đồng API (`present|late|absent|absent_permission`).
///
/// NOTE: Giá trị lạ từ backend được giữ ở [AttendanceRecord.rawStatus] để hiển thị
/// "Không xác định" và KHÔNG bao giờ được gửi ngược lên server.
enum AttendanceStatus {
  present('present'),
  late('late'),
  absent('absent'),
  absentPermission('absent_permission');

  const AttendanceStatus(this.apiValue);

  final String apiValue;

  static AttendanceStatus? tryParse(String? raw) {
    for (final s in values) {
      if (s.apiValue == raw) return s;
    }
    return null;
  }
}

/// Một bản ghi điểm danh đã có trên server.
class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.dateKey,
    required this.rawStatus,
    this.classroomId = '',
    this.studentName = '',
    this.checkInTime,
    this.checkOutTime,
    this.pickerName = '',
    this.note = '',
    this.recordedByName = '',
    this.attendanceMethod = 'manual',
    this.skipAfternoonSnack = false,
  });

  final String id;
  final String studentId;
  final String classroomId;
  final String studentName;

  /// Ngày nghiệp vụ `YYYY-MM-DD` (attendanceDateKey).
  final String dateKey;
  final String rawStatus;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String pickerName;
  final String note;
  final String recordedByName;
  final String attendanceMethod;
  final bool skipAfternoonSnack;

  AttendanceStatus? get status => AttendanceStatus.tryParse(rawStatus);

  @override
  List<Object?> get props => [
    id,
    studentId,
    classroomId,
    studentName,
    dateKey,
    rawStatus,
    checkInTime,
    checkOutTime,
    pickerName,
    note,
    recordedByName,
    attendanceMethod,
    skipAfternoonSnack,
  ];
}

/// Tổng hợp số ngày theo trạng thái trong một khoảng.
class AttendanceTally extends Equatable {
  const AttendanceTally({this.present = 0, this.late = 0, this.absent = 0, this.absentPermission = 0});

  factory AttendanceTally.from(Iterable<AttendanceRecord> records) {
    var p = 0, l = 0, a = 0, ap = 0;
    for (final r in records) {
      switch (r.status) {
        case AttendanceStatus.present:
          p++;
        case AttendanceStatus.late:
          l++;
        case AttendanceStatus.absent:
          a++;
        case AttendanceStatus.absentPermission:
          ap++;
        case null:
          break;
      }
    }
    return AttendanceTally(present: p, late: l, absent: a, absentPermission: ap);
  }

  final int present;
  final int late;
  final int absent;
  final int absentPermission;

  @override
  List<Object?> get props => [present, late, absent, absentPermission];
}

/// Một dòng cần lưu: học sinh + trạng thái/ghi chú mới.
///
/// [recordId] null ⇒ chưa có bản ghi ⇒ tạo mới qua bulk; ngược lại ⇒ PUT.
class AttendanceChange extends Equatable {
  const AttendanceChange({required this.studentId, required this.status, this.note = '', this.recordId});

  final String studentId;
  final String? recordId;
  final AttendanceStatus status;
  final String note;

  bool get isCreate => recordId == null;

  @override
  List<Object?> get props => [studentId, recordId, status, note];
}

/// Kết quả lưu của từng dòng (`AUD-07`).
enum RowSaveStatus {
  saved,
  failed,

  /// Server bỏ qua vì học sinh đã có bản ghi (người khác vừa điểm danh).
  alreadyExists,

  /// Request đã được gửi đi nhưng gặp Timeout/Mất mạng/Hủy giữa chừng ⇒ chưa rõ server đã ghi hay chưa ⇒ phải tải lại.
  unknown,

  /// Chưa gửi HTTP request cho dòng này (do phiên đăng nhập kết thúc, đổi phạm vi hoặc dừng vòng lặp sau lỗi mạng trước đó).
  notAttempted,
}

class RowSaveResult extends Equatable {
  const RowSaveResult({required this.studentId, required this.status, this.failure});

  final String studentId;
  final RowSaveStatus status;
  final Failure? failure;

  bool get isOk => status == RowSaveStatus.saved;

  @override
  List<Object?> get props => [studentId, status, failure];
}

/// Kết quả tổng hợp một lần lưu điểm danh.
class AttendanceSaveOutcome extends Equatable {
  const AttendanceSaveOutcome(this.rows);

  final List<RowSaveResult> rows;

  bool get allSucceeded => rows.isNotEmpty && rows.every((r) => r.isOk);
  bool get hasUnknown => rows.any((r) => r.status == RowSaveStatus.unknown);
  bool get hasNotAttempted => rows.any((r) => r.status == RowSaveStatus.notAttempted);
  int get savedCount => rows.where((r) => r.isOk).length;
  int get notAttemptedCount => rows.where((r) => r.status == RowSaveStatus.notAttempted).length;
  int get failedCount => rows.length - savedCount;

  @override
  List<Object?> get props => [rows];
}

/// Tóm tắt đơn xin nghỉ đang hiệu lực của học sinh trong ngày điểm danh (đã duyệt hoặc chờ BGH duyệt).
class AttendanceLeaveNotice extends Equatable {
  const AttendanceLeaveNotice({required this.studentId, required this.status, required this.reason});

  final String studentId;
  final String status;
  final String reason;

  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';

  @override
  List<Object?> get props => [studentId, status, reason];
}

/// Port tra cứu đơn xin nghỉ theo lớp và ngày (được nối ở Composition Root để tránh phụ thuộc vòng giữa feature).
typedef AttendanceLeaveLookup = Future<Map<String, AttendanceLeaveNotice>> Function({
  required String classroomId,
  required String dateKey,
  Cancellation? cancellation,
});
