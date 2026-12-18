import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/attendance_entities.dart';
import '../repositories/attendance_repository.dart';

class GetStudentAttendance {
  const GetStudentAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<AttendanceRecord>>> call(
    String studentId, {
    required String startDateKey,
    required String endDateKey,
    Cancellation? cancellation,
  }) async {
    final result = await _repository.getStudentAttendance(
      studentId,
      startDateKey: startDateKey,
      endDateKey: endDateKey,
      cancellation: cancellation,
    );
    // NOTE: sắp xếp mới nhất trước theo dateKey để UI không phụ thuộc thứ tự server.
    return result.map((list) => [...list]..sort((a, b) => b.dateKey.compareTo(a.dateKey)));
  }
}

class GetClassAttendance {
  const GetClassAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<AttendanceRecord>>> call(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) => _repository.getClassAttendance(classroomId, dateKey: dateKey, cancellation: cancellation);
}

/// Lưu điểm danh theo diff: bulk cho dòng tạo mới, PUT TUẦN TỰ cho dòng cập nhật (`AUD-07`).
///
/// SECURITY/NOTE:
/// - Không retry thao tác ghi; kiểm tra `cancellation` và `isScopeValid` TRƯỚC mỗi HTTP request.
/// - Request đã gửi đi bị ngắt bởi Timeout/Mất mạng/Hủy giữa chừng ⇒ [RowSaveStatus.unknown] (phải đối soát lại).
/// - Các dòng còn lại chưa từng gửi HTTP request ⇒ [RowSaveStatus.notAttempted] (giữ bản nháp, không phát sinh request mới).
/// - Đối chiếu `id`, `studentId`, `classroomId`, `dateKey` và chống trùng `studentId` trong phản hồi từ server.
class SaveClassAttendance {
  const SaveClassAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<AttendanceSaveOutcome> call({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> changes,
    Cancellation? cancellation,
    bool Function()? isScopeValid,
  }) async {
    final snapshotChanges = List<AttendanceChange>.unmodifiable(changes);
    final results = <RowSaveResult>[];
    final creates = snapshotChanges.where((c) => c.isCreate).toList(growable: false);
    final updates = snapshotChanges.where((c) => !c.isCreate).toList(growable: false);
    Failure? abortFailure;

    bool isAborted() => (cancellation?.isCancelled ?? false) || (isScopeValid != null && !isScopeValid());

    if (creates.isNotEmpty) {
      if (isAborted()) {
        for (final c in creates) {
          results.add(
            RowSaveResult(
              studentId: c.studentId,
              status: RowSaveStatus.notAttempted,
              failure: const CancelledFailure(),
            ),
          );
        }
        abortFailure = const CancelledFailure();
      } else {
        final createdRows = await _create(
          classroomId: classroomId,
          dateKey: dateKey,
          creates: creates,
          cancellation: cancellation,
        );
        results.addAll(createdRows);
        final firstCreateFailure = createdRows
            .firstWhere((r) => r.failure != null, orElse: () => createdRows.first)
            .failure;
        if (firstCreateFailure != null && _shouldAbortRemainingWrites(firstCreateFailure)) {
          abortFailure = firstCreateFailure;
        }
      }
    }

    for (var i = 0; i < updates.length; i++) {
      final change = updates[i];
      if (abortFailure != null || isAborted()) {
        abortFailure ??= const CancelledFailure();
        results.add(
          RowSaveResult(studentId: change.studentId, status: RowSaveStatus.notAttempted, failure: abortFailure),
        );
        continue;
      }
      final recordId = change.recordId?.trim() ?? '';
      if (recordId.isEmpty) {
        results.add(
          RowSaveResult(
            studentId: change.studentId,
            status: RowSaveStatus.failed,
            failure: const ValidationFailure(code: 'EMPTY_RECORD_ID'),
          ),
        );
        continue;
      }
      final result = await _repository.update(
        recordId,
        status: change.status,
        note: change.note,
        cancellation: cancellation,
      );
      result.fold(
        (f) {
          // Request đã được dispatch lên transport nên cả CancelledFailure giữa chừng cũng là unknown outcome!
          results.add(RowSaveResult(studentId: change.studentId, status: _dispatchedFailedStatus(f), failure: f));
          if (_shouldAbortRemainingWrites(f)) abortFailure = f;
        },
        (updated) {
          final validScope =
              updated.id == recordId &&
              updated.studentId == change.studentId &&
              updated.dateKey == dateKey &&
              (updated.classroomId.isEmpty || updated.classroomId == classroomId);
          if (!validScope) {
            const contractErr = MalformedResponseFailure(message: 'Attendance update response scope mismatch');
            results.add(RowSaveResult(studentId: change.studentId, status: RowSaveStatus.failed, failure: contractErr));
            abortFailure = contractErr;
          } else {
            results.add(RowSaveResult(studentId: change.studentId, status: RowSaveStatus.saved));
          }
        },
      );
    }
    return AttendanceSaveOutcome(results);
  }

  static bool _shouldAbortRemainingWrites(Failure f) =>
      f is TimeoutFailure ||
      f is NetworkFailure ||
      f is MaintenanceFailure ||
      f is CancelledFailure ||
      f is MalformedResponseFailure ||
      f.isSessionInvalidated;

  Future<List<RowSaveResult>> _create({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> creates,
    Cancellation? cancellation,
  }) async {
    final result = await _repository.createBulk(
      classroomId: classroomId,
      dateKey: dateKey,
      changes: creates,
      cancellation: cancellation,
    );
    return result.fold(
      (f) => [
        for (final c in creates) RowSaveResult(studentId: c.studentId, status: _dispatchedFailedStatus(f), failure: f),
      ],
      (created) {
        final requestedIds = {for (final c in creates) c.studentId};
        final seenCreatedIds = <String>{};
        for (final r in created) {
          final validRecord =
              r.id.isNotEmpty &&
              requestedIds.contains(r.studentId) &&
              r.dateKey == dateKey &&
              (r.classroomId.isEmpty || r.classroomId == classroomId) &&
              seenCreatedIds.add(r.studentId);
          if (!validRecord) {
            const err = MalformedResponseFailure(
              message: 'Attendance bulk create response scope or duplicate mismatch',
            );
            return [
              for (final c in creates)
                RowSaveResult(studentId: c.studentId, status: RowSaveStatus.failed, failure: err),
            ];
          }
        }
        return [
          for (final c in creates)
            RowSaveResult(
              studentId: c.studentId,
              status: seenCreatedIds.contains(c.studentId) ? RowSaveStatus.saved : RowSaveStatus.alreadyExists,
            ),
        ];
      },
    );
  }

  static RowSaveStatus _dispatchedFailedStatus(Failure f) =>
      (f is TimeoutFailure || f is NetworkFailure || f is CancelledFailure || f is MalformedResponseFailure)
      ? RowSaveStatus.unknown
      : RowSaveStatus.failed;
}
