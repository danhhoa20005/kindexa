import 'package:equatable/equatable.dart';

import '../../../students/domain/entities/student.dart';
import '../../domain/entities/attendance_entities.dart';

/// Một dòng trên màn điểm danh lớp: học sinh + bản ghi server (nếu có) + bản nháp.
///
/// NOTE: [record] là sự thật từ server; [draftStatus]/[draftNote] là thao tác
/// cục bộ chưa lưu. Không bao giờ coi bản nháp là đã lưu (không optimistic).
class AttendanceRow extends Equatable {
  const AttendanceRow({required this.student, this.record, this.draftStatus, this.draftNote = '', this.leaveNotice});

  /// Khởi tạo bản nháp bằng dữ liệu server.
  factory AttendanceRow.fromServer(
    StudentSummary student,
    AttendanceRecord? record, {
    AttendanceLeaveNotice? leaveNotice,
  }) => AttendanceRow(
    student: student,
    record: record,
    draftStatus: record?.status,
    draftNote: record?.note ?? '',
    leaveNotice: leaveNotice,
  );

  final StudentSummary student;
  final AttendanceRecord? record;
  final AttendanceStatus? draftStatus;
  final String draftNote;
  final AttendanceLeaveNotice? leaveNotice;

  String get studentId => student.id;

  /// Có thay đổi cần lưu. Chỉ tính khi đã chọn trạng thái hợp lệ.
  bool get isDirty {
    final status = draftStatus;
    if (status == null) return false;
    final saved = record;
    if (saved == null) return true;
    return status != saved.status || draftNote.trim() != saved.note.trim();
  }

  AttendanceChange? toChange() {
    if (!isDirty) return null;
    return AttendanceChange(studentId: studentId, recordId: record?.id, status: draftStatus!, note: draftNote.trim());
  }

  AttendanceRow withDraft({AttendanceStatus? status, bool clearStatus = false, String? note}) => AttendanceRow(
    student: student,
    record: record,
    draftStatus: clearStatus ? null : (status ?? draftStatus),
    draftNote: note ?? draftNote,
    leaveNotice: leaveNotice,
  );

  @override
  List<Object?> get props => [student, record, draftStatus, draftNote, leaveNotice];
}
