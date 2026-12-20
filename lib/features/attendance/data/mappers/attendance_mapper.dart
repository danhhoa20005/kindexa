import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/attendance_entities.dart';

/// Mapper DTO điểm danh — đối chiếu response thật `/attendance/student/:id`,
/// `/attendance/class/:id`, `POST /attendance/bulk`, `PUT /attendance/:id`.
abstract final class AttendanceMapper {
  static AttendanceRecord record(JsonMap json) {
    final id = json.id('_id')?.trim() ?? '';
    final studentId = json.id('studentId')?.trim() ?? '';
    final dateKey = (json.str('attendanceDateKey') ?? _dateKeyFromIso(json.str('attendDate'))).trim();
    if (id.isEmpty || studentId.isEmpty || dateKey.isEmpty) {
      throw const AppException(
        MalformedResponseFailure(message: 'Missing mandatory attendance record identifiers (_id, studentId, dateKey)'),
      );
    }
    final student = json.obj('studentId');
    return AttendanceRecord(
      id: id,
      studentId: studentId,
      classroomId: json.id('classroomId')?.trim() ?? '',
      studentName: json.str('studentName') ?? student?.str('fullName') ?? '',
      dateKey: dateKey,
      rawStatus: json.strOr('status'),
      checkInTime: json.dateTime('checkInTime'),
      checkOutTime: json.dateTime('checkOutTime'),
      pickerName: json.strOr('pickerName'),
      note: json.strOr('note'),
      recordedByName: json.strOr('recordedByName'),
      attendanceMethod: json.strOr('attendanceMethod', 'manual'),
      skipAfternoonSnack: json.boolOr('skipAfternoonSnack'),
    );
  }

  /// Body tạo mới hàng loạt; chỉ gửi giá trị enum hợp lệ.
  static JsonMap bulkBody(String classroomId, String dateKey, List<AttendanceChange> changes) => {
    'classroomId': classroomId,
    'attendDate': dateKey,
    'records': [
      for (final c in changes) {'studentId': c.studentId, 'status': c.status.apiValue, 'note': c.note.trim()},
    ],
  };

  static JsonMap updateBody(AttendanceStatus status, String note) => {'status': status.apiValue, 'note': note.trim()};

  /// Dự phòng khi thiếu attendanceDateKey: `attendDate` là mốc 00:00 giờ VN tính
  /// bằng UTC (vd `2026-11-29T17:00:00Z` ⇒ `2026-11-30`).
  static String _dateKeyFromIso(String? iso) {
    final parsed = iso == null ? null : DateTime.tryParse(iso);
    if (parsed == null) return '';
    final vn = parsed.toUtc().add(const Duration(hours: 7));
    final m = vn.month.toString().padLeft(2, '0');
    final d = vn.day.toString().padLeft(2, '0');
    return '${vn.year}-$m-$d';
  }
}
