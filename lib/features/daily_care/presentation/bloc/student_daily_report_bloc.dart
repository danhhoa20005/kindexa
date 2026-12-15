import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/care_entities.dart';
import '../../domain/usecases/daily_care_usecases.dart';

part 'student_daily_report_event.dart';
part 'student_daily_report_state.dart';

/// Nhật ký riêng của một trẻ trong một ngày (bottom sheet của giáo viên).
class StudentDailyReportBloc extends Bloc<StudentDailyReportEvent, StudentDailyReportState> {
  StudentDailyReportBloc({required GetStudentDailyReports getReports, required SaveStudentDailyReport saveReport})
    : _getReports = getReports,
      _saveReport = saveReport,
      super(const StudentDailyReportState()) {
    on<StudentDailyReportStarted>(_onStarted, transformer: restartable());
    on<StudentDailyReportSubmitted>(_onSubmitted, transformer: droppable());
  }

  final GetStudentDailyReports _getReports;
  final SaveStudentDailyReport _saveReport;
  Cancellation? _cancellation;
  int _generation = 0;

  Future<void> _onStarted(StudentDailyReportStarted event, Emitter<StudentDailyReportState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final gen = ++_generation;
    final sameScope = state.studentId == event.studentId && state.dateKey == event.dateKey;
    final preserveSubmit = (sameScope || state.studentId == null) && state.submitFailure != null;
    emit(
      StudentDailyReportState(
        studentId: event.studentId,
        dateKey: event.dateKey,
        status: LoadStatus.loading,
        existing: sameScope ? state.existing : null,
        submitStatus: preserveSubmit ? state.submitStatus : SubmitStatus.idle,
        submitFailure: preserveSubmit ? state.submitFailure : null,
      ),
    );
    final result = await _getReports(event.studentId, cancellation: cancellation);
    final scopeChanged = state.studentId != event.studentId || state.dateKey != event.dateKey || _generation != gen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, failure: () => failure));
      },
      (reports) {
        StudentDailyReport? existing;
        for (final r in reports) {
          if (r.dateKey == event.dateKey) existing = r;
        }
        emit(
          state.copyWith(
            status: LoadStatus.success,
            existing: () => existing,
            failure: () => null,
            submitStatus: SubmitStatus.idle,
            submitFailure: () => null,
          ),
        );
      },
    );
  }

  Future<void> _onSubmitted(StudentDailyReportSubmitted event, Emitter<StudentDailyReportState> emit) async {
    final studentId = state.studentId;
    final dateKey = state.dateKey;
    if (studentId == null ||
        dateKey == null ||
        state.submitStatus == SubmitStatus.submitting ||
        state.hasUnknownWrite) {
      return;
    }
    final gen = _generation;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, submitFailure: () => null));
    final result = await _saveReport(studentId: studentId, dateKey: dateKey, content: event.content);
    final scopeChanged = state.studentId != studentId || state.dateKey != dateKey || _generation != gen;
    if (emit.isDone || isClosed || scopeChanged) return;
    result.fold(
      (failure) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: () => failure)),
      (message) => emit(state.copyWith(submitStatus: SubmitStatus.success, submitMessage: () => message)),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _cancellation?.cancel();
    return super.close();
  }
}
