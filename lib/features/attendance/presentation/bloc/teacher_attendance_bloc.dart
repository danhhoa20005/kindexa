import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/vietnamese_search.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';
import 'attendance_row.dart';

part 'teacher_attendance_event.dart';
part 'teacher_attendance_state.dart';

/// Điểm danh lớp theo ngày (giáo viên).
///
/// - Tải: `restartable` + [Cancellation]; response khác phạm vi (lớp, ngày) bị bỏ.
/// - Lưu: `droppable` (chặn double submit), bulk cho dòng mới + PUT tuần tự có truyền
///   [_submitCancellation] (`AUD-07`), luôn tải lại từ server sau khi lưu. Không optimistic, không retry ghi.
class TeacherAttendanceBloc extends Bloc<TeacherAttendanceEvent, TeacherAttendanceState> {
  TeacherAttendanceBloc({
    required GetClassStudents getClassStudents,
    required GetClassAttendance getClassAttendance,
    required SaveClassAttendance saveClassAttendance,
    AttendanceLeaveLookup? leaveLookup,
    DateTime Function()? clock,
  }) : _getStudents = getClassStudents,
       _getAttendance = getClassAttendance,
       _save = saveClassAttendance,
       _leaveLookup = leaveLookup,
       _clock = clock ?? DateTime.now,
       super(const TeacherAttendanceState()) {
    on<TeacherAttendanceLoadEvent>(_onLoad, transformer: restartable());
    on<TeacherAttendanceStatusChanged>(_onStatus);
    on<TeacherAttendanceNoteChanged>(_onNote);
    on<TeacherAttendanceSearchChanged>(_onSearchChanged);
    on<TeacherAttendanceFilterChanged>(_onFilterChanged);
    on<TeacherAttendanceAllPresentMarked>(_onAllPresent);
    on<TeacherAttendanceBulkMarkUndone>(_onBulkMarkUndone);
    on<TeacherAttendanceSubmitted>(_onSubmit, transformer: droppable());
  }

  static const _maxPages = 20;

  final GetClassStudents _getStudents;
  final GetClassAttendance _getAttendance;
  final SaveClassAttendance _save;
  final AttendanceLeaveLookup? _leaveLookup;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  Cancellation? _submitCancellation;
  int _generation = 0;

  Future<void> _onLoad(TeacherAttendanceLoadEvent event, Emitter<TeacherAttendanceState> emit) async {
    if (event is TeacherAttendanceScopeCleared) {
      _cancellation?.cancel();
      _submitCancellation?.cancel();
      _generation++;
      emit(const TeacherAttendanceState());
      return;
    }
    final todayKey = SchoolTime.todayKey(_clock());
    final (classroomId, dateKey) = switch (event) {
      TeacherAttendanceScopeChanged(:final classroomId, :final dateKey) => (classroomId, dateKey),
      TeacherAttendanceRefreshed() => (state.classroomId, state.dateKey),
      TeacherAttendanceScopeCleared() => (null, null),
    };
    if (classroomId == null || dateKey == null) return;
    // NOTE: backend từ chối ngày tương lai — chặn sớm ở client.
    final safeKey = dateKey.compareTo(todayKey) > 0 ? todayKey : dateKey;
    final sameScope = classroomId == state.classroomId && safeKey == state.dateKey;
    if (sameScope && state.isSubmitting) return;
    final unknownDrafts = (event is TeacherAttendanceRefreshed && sameScope)
        ? {
            for (final r in state.rows)
              if (r.isDirty && state.rowResults[r.studentId]?.status == RowSaveStatus.unknown) r.studentId: r,
          }
        : const <String, AttendanceRow>{};
    emit(
      sameScope && state.status.hasContent
          ? state.copyWith(status: LoadStatus.refreshing, clearFailure: true)
          : TeacherAttendanceState(classroomId: classroomId, dateKey: safeKey, status: LoadStatus.loading),
    );
    if (!sameScope) {
      _submitCancellation?.cancel();
    }
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final result = await _fetchRows(classroomId, safeKey, cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone || !state.isScope(classroomId, safeKey)) {
      return;
    }
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure, failure: failure),
        );
      },
      (rows) {
        final mergedRows = unknownDrafts.isEmpty
            ? rows
            : [
                for (final r in rows)
                  if (unknownDrafts.containsKey(r.studentId) && !_isReflectedOnServer(r, unknownDrafts[r.studentId]))
                    _reapply(r, unknownDrafts[r.studentId])
                  else
                    r,
              ];
        emit(
          state.copyWith(
            status: _statusFor(mergedRows),
            rows: mergedRows,
            rowResults: const {},
            clearBulkUndoSnapshot: true,
            clearOutcome: true,
            clearFailure: true,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  void _onStatus(TeacherAttendanceStatusChanged event, Emitter<TeacherAttendanceState> emit) {
    if (state.isSubmitting || (state.outcome?.hasUnknown ?? false)) return;
    emit(state.updateRow(event.studentId, (r) => r.withDraft(status: event.status), dropFromBulkUndo: true));
  }

  void _onNote(TeacherAttendanceNoteChanged event, Emitter<TeacherAttendanceState> emit) {
    if (state.isSubmitting || (state.outcome?.hasUnknown ?? false)) return;
    emit(state.updateRow(event.studentId, (r) => r.withDraft(note: event.note)));
  }

  void _onSearchChanged(TeacherAttendanceSearchChanged event, Emitter<TeacherAttendanceState> emit) {
    emit(state.copyWith(searchQuery: event.query.trim()));
  }

  void _onFilterChanged(TeacherAttendanceFilterChanged event, Emitter<TeacherAttendanceState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  /// Chỉ điền "Có mặt" cho học sinh CHƯA có trạng thái trên toàn bộ `state.rows` — không ghi đè lựa chọn khác.
  void _onAllPresent(TeacherAttendanceAllPresentMarked event, Emitter<TeacherAttendanceState> emit) {
    if (state.isSubmitting || (state.outcome?.hasUnknown ?? false)) return;
    final snapshot = <String, AttendanceStatus?>{
      for (final r in state.rows)
        if (r.draftStatus == null) r.studentId: null,
    };
    if (snapshot.isEmpty) return;
    final rows = [
      for (final r in state.rows) r.draftStatus == null ? r.withDraft(status: AttendanceStatus.present) : r,
    ];
    emit(state.copyWith(rows: rows, bulkUndoSnapshot: snapshot));
  }

  /// Hoàn tác thao tác "Có mặt tất cả" về bản chụp trạng thái nháp ngay trước đó.
  void _onBulkMarkUndone(TeacherAttendanceBulkMarkUndone event, Emitter<TeacherAttendanceState> emit) {
    if (state.isSubmitting) return;
    final target = event.previousStatuses.isNotEmpty ? event.previousStatuses : state.bulkUndoSnapshot;
    if (target == null || target.isEmpty) return;
    final rows = [
      for (final r in state.rows)
        if (target.containsKey(r.studentId))
          r.withDraft(status: target[r.studentId], clearStatus: target[r.studentId] == null)
        else
          r,
    ];
    emit(state.copyWith(rows: rows, clearBulkUndoSnapshot: true));
  }

  Future<void> _onSubmit(TeacherAttendanceSubmitted event, Emitter<TeacherAttendanceState> emit) async {
    final classroomId = state.classroomId;
    final dateKey = state.dateKey;
    final changes = state.pendingChanges;
    if (classroomId == null || dateKey == null || changes.isEmpty || !state.status.hasContent) {
      return;
    }
    final submitGen = _generation;
    _submitCancellation?.cancel();
    final submitCancel = _submitCancellation = Cancellation();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, rowResults: const {}, clearFailure: true));
    final outcome = await _save(
      classroomId: classroomId,
      dateKey: dateKey,
      changes: changes,
      cancellation: submitCancel,
      isScopeValid: () => !emit.isDone && submitGen == _generation && state.isScope(classroomId, dateKey),
    );
    if (identical(_submitCancellation, submitCancel)) {
      _submitCancellation = null;
    }
    // NOTE: giáo viên đã đổi lớp/ngày hoặc đăng xuất trong lúc lưu ⇒ kết quả thuộc phạm vi cũ, bỏ qua.
    if (emit.isDone || submitGen != _generation || !state.isScope(classroomId, dateKey)) {
      if (!emit.isDone && state.isSubmitting && state.isScope(classroomId, dateKey)) {
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      }
      return;
    }
    final drafts = {for (final r in state.rows) r.studentId: r};
    _cancellation?.cancel();
    final reloadCancellation = _cancellation = Cancellation();
    final reloadGen = ++_generation;
    final reload = await _fetchRows(classroomId, dateKey, reloadCancellation);
    final preserveDraftIds = {
      for (final r in outcome.rows.where(
        (r) => r.status == RowSaveStatus.failed || r.status == RowSaveStatus.notAttempted,
      ))
        r.studentId,
    };
    final unknownIds = {for (final r in outcome.rows.where((r) => r.status == RowSaveStatus.unknown)) r.studentId};
    final nextSubmitStatus = outcome.allSucceeded ? SubmitStatus.success : SubmitStatus.failure;
    if (reloadCancellation.isCancelled ||
        reloadGen != _generation ||
        emit.isDone ||
        !state.isScope(classroomId, dateKey)) {
      if (!emit.isDone && state.isSubmitting && state.isScope(classroomId, dateKey)) {
        emit(state.copyWith(submitStatus: nextSubmitStatus, outcome: outcome, submitSeq: state.submitSeq + 1));
      }
      return;
    }
    final next = state.copyWith(
      submitStatus: nextSubmitStatus,
      outcome: outcome,
      submitSeq: state.submitSeq + 1,
      clearBulkUndoSnapshot: true,
      rowResults: {for (final r in outcome.rows.where((r) => !r.isOk)) r.studentId: r},
    );
    reload.fold(
      (failure) =>
          emit(failure is CancelledFailure ? next.copyWith(clearFailure: true) : next.copyWith(failure: failure)),
      (rows) => emit(
        next.copyWith(
          status: _statusFor(rows),
          clearFailure: true,
          lastUpdated: _clock(),
          // Giữ bản nháp cho dòng lỗi rõ ràng, dòng chưa gửi hoặc dòng unknown chưa được server phản ánh để không mất dữ liệu nhập.
          rows: [
            for (final r in rows)
              if (preserveDraftIds.contains(r.studentId))
                _reapply(r, drafts[r.studentId])
              else if (unknownIds.contains(r.studentId) && !_isReflectedOnServer(r, drafts[r.studentId]))
                _reapply(r, drafts[r.studentId])
              else
                r,
          ],
        ),
      ),
    );
  }

  bool _isReflectedOnServer(AttendanceRow fresh, AttendanceRow? draft) {
    if (draft == null || fresh.record == null || draft.draftStatus == null) return false;
    return fresh.record!.status == draft.draftStatus && fresh.record!.note.trim() == draft.draftNote.trim();
  }

  AttendanceRow _reapply(AttendanceRow fresh, AttendanceRow? draft) =>
      draft == null ? fresh : fresh.withDraft(status: draft.draftStatus, note: draft.draftNote);

  LoadStatus _statusFor(List<AttendanceRow> rows) => rows.isEmpty ? LoadStatus.empty : LoadStatus.success;

  Future<Result<List<AttendanceRow>>> _fetchRows(String classroomId, String dateKey, Cancellation? c) async {
    final (studentsResult, recordsResult, leaveMap) = await (
      _allStudents(classroomId, c),
      _getAttendance(classroomId, dateKey: dateKey, cancellation: c),
      _safeLookupLeaves(classroomId, dateKey, c),
    ).wait;
    final failure = studentsResult.failureOrNull ?? recordsResult.failureOrNull;
    if (failure != null) return Result.failure(failure);
    final byStudent = {for (final r in recordsResult.valueOrNull!) r.studentId: r};
    return Result.success([
      for (final s in studentsResult.valueOrNull!)
        AttendanceRow.fromServer(s, byStudent[s.id], leaveNotice: leaveMap[s.id]),
    ]);
  }

  Future<Map<String, AttendanceLeaveNotice>> _safeLookupLeaves(
    String classroomId,
    String dateKey,
    Cancellation? c,
  ) async {
    final lookup = _leaveLookup;
    if (lookup == null) return const {};
    try {
      return await lookup(classroomId: classroomId, dateKey: dateKey, cancellation: c);
    } on Object {
      return const {};
    }
  }

  /// Gom mọi trang học sinh của lớp (giới hạn [_maxPages] để không lặp vô hạn).
  Future<Result<List<StudentSummary>>> _allStudents(String classroomId, Cancellation? c) async {
    final all = <StudentSummary>[];
    for (var page = 1; page <= _maxPages; page++) {
      final result = await _getStudents(classroomId: classroomId, page: page, cancellation: c);
      switch (result) {
        case Err(:final failure):
          return Result.failure(failure);
        case Success(:final value):
          all.addAll(value.items);
          if (!value.hasMore || value.items.isEmpty) return Result.success(all);
      }
    }
    return Result.success(all);
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _submitCancellation?.cancel();
    return super.close();
  }
}
