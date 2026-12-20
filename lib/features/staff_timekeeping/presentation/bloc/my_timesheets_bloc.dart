import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/repositories/staff_timekeeping_repository.dart';
import '../../domain/usecases/staff_timekeeping_usecases.dart';

part 'my_timesheets_event.dart';
part 'my_timesheets_state.dart';

/// BLoC bảng công tháng (`GET /hr/internal/my-timesheets` + `PATCH .../respond`).
class MyTimesheetsBloc extends Bloc<MyTimesheetsEvent, MyTimesheetsState> {
  MyTimesheetsBloc({
    required GetMyTimesheets getMyTimesheets,
    required RespondTimesheet respondTimesheet,
    StaffTimekeepingRepository? repository,
    DateTime Function()? clock,
  }) : _getMyTimesheets = getMyTimesheets,
       _respondTimesheet = respondTimesheet,
       _repository = repository,
       _clock = clock ?? DateTime.now,
       super(const MyTimesheetsState()) {
    on<MyTimesheetsLoaded>(_onLoad, transformer: restartable());
    on<MyTimesheetsRefreshed>(_onRefresh, transformer: restartable());
    on<MyTimesheetsLoadMore>(_onLoadMore, transformer: droppable());
    on<TimesheetResponded>(_onRespond, transformer: droppable());
    on<MyTimesheetCalendarLoaded>(_onLoadCalendar, transformer: restartable());
  }

  final GetMyTimesheets _getMyTimesheets;
  final RespondTimesheet _respondTimesheet;
  final StaffTimekeepingRepository? _repository;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  Cancellation? _loadMoreCancellation;
  Cancellation? _calendarCancellation;
  int _generation = 0;

  Future<void> _onLoad(MyTimesheetsLoaded event, Emitter<MyTimesheetsState> emit) {
    return _fetchFirstPage(isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(MyTimesheetsRefreshed event, Emitter<MyTimesheetsState> emit) {
    return _fetchFirstPage(isRefresh: true, emit: emit);
  }

  Future<void> _fetchFirstPage({required bool isRefresh, required Emitter<MyTimesheetsState> emit}) async {
    _activeCancellation?.cancel();
    _loadMoreCancellation?.cancel();
    final cancellation = _activeCancellation = Cancellation();
    final generation = ++_generation;

    final hasContent = state.items.isNotEmpty;
    final keepResponding = state.respondStatus == SubmitStatus.submitting;
    final keepUnknownWrite = !keepResponding && state.hasUnknownWrite;
    emit(
      state.copyWith(
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        loadingMore: false,
        clearFailure: true,
        respondStatus: keepResponding
            ? SubmitStatus.submitting
            : (keepUnknownWrite ? state.respondStatus : SubmitStatus.idle),
        clearRespondingId: !keepResponding && !keepUnknownWrite,
        clearRespondFailure: !keepResponding && !keepUnknownWrite,
      ),
    );

    final result = await _getMyTimesheets(page: 1, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(state.copyWith(status: LoadStatus.success, failure: failure));
        } else {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
      },
      (pageData) {
        emit(
          state.copyWith(
            status: (pageData.items.isEmpty && state.calendarSummary == null) ? LoadStatus.empty : LoadStatus.success,
            items: pageData.items,
            page: pageData.page,
            hasMore: pageData.hasMore,
            loadingMore: false,
            clearFailure: true,
            respondStatus: keepResponding ? state.respondStatus : SubmitStatus.idle,
            clearRespondingId: !keepResponding,
            clearRespondFailure: !keepResponding,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  Future<void> _onLoadMore(MyTimesheetsLoadMore event, Emitter<MyTimesheetsState> emit) async {
    if (!state.hasMore || state.loadingMore || state.status != LoadStatus.success) return;
    final generation = _generation;
    _loadMoreCancellation?.cancel();
    final cancellation = _loadMoreCancellation = Cancellation();
    emit(state.copyWith(loadingMore: true, clearFailure: true));
    final result = await _getMyTimesheets(page: state.page + 1, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(loadingMore: false, failure: failure));
      },
      (pageData) {
        final seen = {for (final item in state.items) item.id};
        emit(
          state.copyWith(
            items: [...state.items, ...pageData.items.where((item) => seen.add(item.id))],
            page: pageData.page,
            hasMore: pageData.hasMore,
            loadingMore: false,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  Future<void> _onRespond(TimesheetResponded event, Emitter<MyTimesheetsState> emit) async {
    if (state.respondStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    if (event.status == 'disputed' && event.note.trim().isEmpty) {
      emit(
        state.copyWith(
          respondStatus: SubmitStatus.failure,
          respondFailure: const ValidationFailure(code: 'NOTE_REQUIRED'),
        ),
      );
      return;
    }
    emit(state.copyWith(respondStatus: SubmitStatus.submitting, respondingId: event.id, clearRespondFailure: true));

    final result = await _respondTimesheet(
      id: event.id,
      status: event.status,
      note: event.note,
      version: event.version,
    );
    if (emit.isDone) return;

    await result.fold(
      (failure) async {
        if (failure is ConflictFailure) {
          await _reloadAfterConflict(failure, emit);
          return;
        }
        emit(state.copyWith(respondStatus: SubmitStatus.failure, clearRespondingId: true, respondFailure: failure));
      },
      (updated) async {
        final nextItems = state.items.map((item) => item.id == updated.id ? updated : item).toList(growable: false);
        emit(
          state.copyWith(
            items: nextItems,
            respondStatus: SubmitStatus.success,
            clearRespondingId: true,
            clearRespondFailure: true,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  /// Khi phản hồi bảng công gặp HTTP 409 (phiên bản `__v` cũ), tự động tải lại danh sách
  /// để đồng bộ revision mới nhất từ server trước khi cho phép người dùng thao tác lại (S03).
  Future<void> _reloadAfterConflict(ConflictFailure failure, Emitter<MyTimesheetsState> emit) async {
    _activeCancellation?.cancel();
    _loadMoreCancellation?.cancel();
    final cancellation = _activeCancellation = Cancellation();
    final generation = ++_generation;
    final conflictPrompt = PureL10n.pCoreTimesheetConflict();
    final conflictError = ConflictFailure(code: failure.code ?? 'TIMESHEET_CONFLICT', message: conflictPrompt);

    final reloaded = await _getMyTimesheets(page: 1, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;

    reloaded.fold(
      (_) => emit(
        state.copyWith(respondStatus: SubmitStatus.failure, clearRespondingId: true, respondFailure: conflictError),
      ),
      (pageData) => emit(
        state.copyWith(
          status: pageData.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          items: pageData.items,
          page: pageData.page,
          hasMore: pageData.hasMore,
          loadingMore: false,
          clearFailure: true,
          respondStatus: SubmitStatus.failure,
          clearRespondingId: true,
          respondFailure: conflictError,
          lastUpdated: _clock(),
        ),
      ),
    );
  }

  Future<void> _onLoadCalendar(MyTimesheetCalendarLoaded event, Emitter<MyTimesheetsState> emit) async {
    final repo = _repository;
    if (repo == null) return;
    _calendarCancellation?.cancel();
    final c = _calendarCancellation = Cancellation();
    final res = await repo.getMyTimesheetCalendar(month: event.month, year: event.year, cancellation: c);
    if (c.isCancelled || emit.isDone) return;
    res.fold((_) {}, (summary) {
      if (summary == null) return;
      emit(
        state.copyWith(
          calendarSummary: summary,
          status: state.status == LoadStatus.empty ? LoadStatus.success : state.status,
          lastUpdated: state.lastUpdated ?? _clock(),
        ),
      );
    });
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    _loadMoreCancellation?.cancel();
    _calendarCancellation?.cancel();
    return super.close();
  }
}
