import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../../nutrition/domain/usecases/nutrition_usecases.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';
import '../../domain/entities/care_entities.dart';
import '../../domain/usecases/daily_care_usecases.dart';

part 'teacher_care_event.dart';
part 'teacher_care_state.dart';

/// Soạn & gửi sổ chăm sóc lớp theo ngày cho giáo viên.
///
/// NOTE: Bản nháp nằm trong BLoC (bộ nhớ) — trang nằm trong tab shell
/// (indexedStack) nên chuyển tab không mất nháp. Nháp chưa lưu của lớp/ngày
/// khác được cất trong [TeacherCareState.stashedDrafts] để quay lại vẫn còn.
/// SECURITY: không ghi nháp xuống đĩa (có thể chứa thông tin sức khỏe trẻ).
class TeacherCareBloc extends Bloc<TeacherCareEvent, TeacherCareState> {
  TeacherCareBloc({
    required GetClassCareReports getReports,
    required SaveClassCareReport saveReport,
    required GetClassStudents getStudents,
    GetClassroomDietaryAlerts? getDietaryAlerts,
    String Function()? today,
    DateTime Function()? now,
  }) : _getReports = getReports,
       _saveReport = saveReport,
       _getStudents = getStudents,
       _getDietaryAlerts = getDietaryAlerts,
       _today = today ?? SchoolTime.todayKey,
       _now = now ?? DateTime.now,
       super(const TeacherCareState()) {
    on<TeacherCareClassChanged>(_onClassChanged, transformer: restartable());
    on<TeacherCareRefreshed>(_onRefreshed, transformer: restartable());
    on<TeacherCareDateChanged>(_onDateChanged);
    on<TeacherCareFieldChanged>(_onFieldChanged);
    on<TeacherCareNoteChanged>(_onNoteChanged);
    on<TeacherCareDraftDiscarded>(_onDiscarded);
    on<TeacherCareSubmitted>(_onSubmitted, transformer: droppable());
  }

  final GetClassCareReports _getReports;
  final SaveClassCareReport _saveReport;
  final GetClassStudents _getStudents;
  final GetClassroomDietaryAlerts? _getDietaryAlerts;
  final String Function() _today;
  final DateTime Function() _now;
  Cancellation? _cancellation;
  bool _loadDietaryAlerts = true;
  int _classGeneration = 0;
  int _scopeGeneration = 0;
  int _loadGeneration = 0;

  static const _maxStudentPages = 10;

  Future<void> _onClassChanged(TeacherCareClassChanged event, Emitter<TeacherCareState> emit) async {
    if (event.classroomId == state.classroomId && state.status.hasContent) return;
    if (state.classroomId != null && (state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite)) return;
    _loadDietaryAlerts = event.loadDietaryAlerts;
    _classGeneration++;
    _scopeGeneration++;
    _cancellation?.cancel();
    final stash = state.stashWithCurrent();
    final dateKey = state.dateKey ?? _today();
    emit(
      TeacherCareState(
        classroomId: event.classroomId,
        dateKey: dateKey,
        status: LoadStatus.loading,
        stashedDrafts: stash,
      ),
    );
    await _load(emit);
  }

  Future<void> _onRefreshed(TeacherCareRefreshed event, Emitter<TeacherCareState> emit) async {
    if (state.classroomId == null) return;
    emit(state.copyWith(status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading));
    await _load(emit);
  }

  Future<void> _load(Emitter<TeacherCareState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final classroomId = state.classroomId;
    if (classroomId == null) return;
    final classGen = _classGeneration;
    final loadGen = ++_loadGeneration;
    final reportsFuture = _getReports(classroomId, cancellation: cancellation);
    final studentsFuture = _loadStudents(classroomId, cancellation);
    final alertsFuture = _loadDietaryAlertsForClass(classroomId, cancellation);
    final reports = await reportsFuture;
    final students = await studentsFuture;
    final alertsState = await alertsFuture;
    final scopeChanged = state.classroomId != classroomId || _classGeneration != classGen || _loadGeneration != loadGen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;
    if (reports.failureOrNull is CancelledFailure) return;
    _emitLoadedState(emit: emit, reports: reports, students: students, alertsState: alertsState);
  }

  void _emitLoadedState({
    required Emitter<TeacherCareState> emit,
    required Result<List<ClassCareReport>> reports,
    required Result<List<StudentSummary>> students,
    required (ClassroomDietaryAlerts?, Failure?) alertsState,
  }) {
    final studentsState = students.fold(
      (f) => (state.students, f is CancelledFailure ? null : f),
      (list) => (list, null as Failure?),
    );
    reports.fold(
      (failure) => emit(
        state.copyWith(
          status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure,
          failure: () => failure,
          students: studentsState.$1,
          studentsFailure: () => studentsState.$2,
          dietaryAlerts: () => alertsState.$1,
          dietaryAlertsFailure: () => alertsState.$2,
        ),
      ),
      (list) {
        final wasUnknownWrite =
            state.hasUnknownWrite ||
            state.submitFailure is TimeoutFailure ||
            state.submitFailure is NetworkFailure ||
            state.submitFailure is MalformedResponseFailure;
        final next = state.copyWith(
          status: LoadStatus.success,
          reports: list,
          failure: () => null,
          students: studentsState.$1,
          studentsFailure: () => studentsState.$2,
          dietaryAlerts: () => alertsState.$1,
          dietaryAlertsFailure: () => alertsState.$2,
          submitStatus: wasUnknownWrite ? SubmitStatus.idle : state.submitStatus,
          submitFailure: wasUnknownWrite ? () => null : null,
          lastUpdated: _now(),
        );
        // Bảo toàn bản nháp hiện tại khi tải lại sau lỗi timeout/mất mạng: nếu PUT trước đó đã lên server,
        // `base.sameContentAs(draft)` là true nên `isDirty` tự về false; nếu server mới chỉ có bản lưu đầu ngày,
        // toàn bộ nội dung cô giáo vừa soạn thêm được giữ nguyên không bị ghi đè mất.
        emit(next.withDraftFor(next.dateKey!, keepDirty: true));
      },
    );
  }

  Future<(ClassroomDietaryAlerts?, Failure?)> _loadDietaryAlertsForClass(
    String classroomId,
    Cancellation cancellation,
  ) async {
    final getAlerts = _getDietaryAlerts;
    if (getAlerts == null || !_loadDietaryAlerts) return (null, null);
    final result = await getAlerts(classroomId, cancellation: cancellation);
    return result.fold((failure) {
      if (failure is CancelledFailure) return (state.dietaryAlerts, null);
      if (failure is ForbiddenFailure && failure.code == 'MODULE_DISABLED_BY_SUPERADMIN') {
        return (null, null);
      }
      return (state.dietaryAlerts, failure);
    }, (data) => (data, null));
  }

  Future<Result<List<StudentSummary>>> _loadStudents(String classroomId, Cancellation cancellation) async {
    final all = <StudentSummary>[];
    for (var page = 1; page <= _maxStudentPages; page++) {
      if (cancellation.isCancelled || isClosed) return const Result.failure(CancelledFailure());
      final result = await _getStudents(classroomId: classroomId, page: page, cancellation: cancellation);
      final failure = result.failureOrNull;
      if (failure != null) return Result.failure(failure);
      final value = result.valueOrNull!;
      all.addAll(value.items);
      if (!value.hasMore) break;
    }
    return Result.success(List.unmodifiable(all));
  }

  void _onDateChanged(TeacherCareDateChanged event, Emitter<TeacherCareState> emit) {
    if (state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    if (state.classroomId == null || event.dateKey == state.dateKey) return;
    // NOTE: không cho chọn ngày tương lai (backend trả 422).
    if (event.dateKey.compareTo(_today()) > 0) return;
    _scopeGeneration++;
    final stashed = state.copyWith(stashedDrafts: state.stashWithCurrent(), dateKey: event.dateKey);
    emit(
      stashed
          .withDraftFor(event.dateKey, keepDirty: false)
          .copyWith(submitStatus: state.hasUnknownWrite ? state.submitStatus : SubmitStatus.idle),
    );
  }

  void _onFieldChanged(TeacherCareFieldChanged event, Emitter<TeacherCareState> emit) {
    if (state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    final draft = state.draft;
    if (draft == null) return;
    emit(
      state.copyWith(
        draft: () => draft.copyWith(content: draft.content.withField(event.field, event.value)),
        submitStatus: state.hasUnknownWrite ? state.submitStatus : SubmitStatus.idle,
      ),
    );
  }

  void _onNoteChanged(TeacherCareNoteChanged event, Emitter<TeacherCareState> emit) {
    if (state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    final draft = state.draft;
    if (draft == null) return;
    // SECURITY: chỉ nhận studentId thuộc danh sách lớp đang chọn.
    if (!state.students.any((s) => s.id == event.studentId)) return;
    final notes = Map<String, String>.of(draft.notes);
    if (event.note.isEmpty) {
      notes.remove(event.studentId);
    } else {
      notes[event.studentId] = event.note;
    }
    emit(
      state.copyWith(
        draft: () => draft.copyWith(notes: Map.unmodifiable(notes)),
        submitStatus: state.hasUnknownWrite ? state.submitStatus : SubmitStatus.idle,
      ),
    );
  }

  void _onDiscarded(TeacherCareDraftDiscarded event, Emitter<TeacherCareState> emit) {
    if (state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    emit(
      state.copyWith(
        draft: () => state.baseline,
        submitStatus: state.hasUnknownWrite ? state.submitStatus : SubmitStatus.idle,
      ),
    );
  }

  Future<void> _onSubmitted(TeacherCareSubmitted event, Emitter<TeacherCareState> emit) async {
    final current = state.draft;
    if (current == null || state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    final classroomId = current.classroomId;
    final dateKey = current.dateKey;
    final scopeGen = _scopeGeneration;

    // NOTE: chỉ gửi lưu ý của trẻ đang thuộc lớp (server 422 nếu khác lớp).
    final known = {for (final s in state.students) s.id};
    final draft = known.isEmpty
        ? current
        : current.copyWith(
            notes: {
              for (final e in current.notes.entries)
                if (known.contains(e.key)) e.key: e.value,
            },
          );
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, submitFailure: () => null, submitMessage: () => null));
    final result = await _saveReport(draft);
    final scopeChanged = state.classroomId != classroomId || state.dateKey != dateKey || _scopeGeneration != scopeGen;
    if (emit.isDone || isClosed || scopeChanged) return;

    result.fold((failure) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: () => failure)), (
      message,
    ) {
      final stash = Map<String, CareReportDraft>.of(state.stashedDrafts)..remove(draftKey(draft));
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          submitMessage: () => message,
          stashedDrafts: Map.unmodifiable(stash),
          baseline: () => current,
        ),
      );
    });
    if (result.isSuccess && !isClosed) add(const TeacherCareRefreshed());
  }

  @override
  Future<void> close() {
    _classGeneration++;
    _scopeGeneration++;
    _loadGeneration++;
    _cancellation?.cancel();
    return super.close();
  }
}

/// Khóa nháp theo lớp + ngày.
String draftKey(CareReportDraft d) => '${d.classroomId}|${d.dateKey}';
