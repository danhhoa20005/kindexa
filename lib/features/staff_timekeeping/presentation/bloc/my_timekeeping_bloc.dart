import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/repositories/staff_timekeeping_repository.dart';
import '../../domain/usecases/staff_timekeeping_usecases.dart';

part 'my_timekeeping_adjustment_part.dart';
part 'my_timekeeping_event.dart';
part 'my_timekeeping_state.dart';

/// BLoC chấm công cá nhân (`GET /timekeeping/me`) và vòng đời đơn điều chỉnh (`/timekeeping/adjustments*`).
class MyTimekeepingBloc extends Bloc<MyTimekeepingEvent, MyTimekeepingState> {
  MyTimekeepingBloc({
    required GetMyTimekeeping getMyTimekeeping,
    required SubmitTimekeepingCorrection submitCorrection,
    StaffTimekeepingRepository? repository,
    DateTime Function()? clock,
  }) : _getMyTimekeeping = getMyTimekeeping,
       _submitCorrection = submitCorrection,
       _repository = repository,
       _clock = clock ?? DateTime.now,
       super(const MyTimekeepingState()) {
    on<MyTimekeepingLoaded>(_onLoad, transformer: restartable());
    on<MyTimekeepingRefreshed>(_onRefresh, transformer: restartable());
    on<TimekeepingCorrectionSubmitted>(_onSubmitCorrection, transformer: droppable());
    on<TimekeepingAdjustmentDraftSaved>(
      (e, emit) => _hasUnknownWrite ? Future.value() : _onSaveDraft(e, emit),
      transformer: droppable(),
    );
    on<TimekeepingAdjustmentUpdated>(
      (e, emit) => _hasUnknownWrite ? Future.value() : _onUpdateAdjustment(e, emit),
      transformer: droppable(),
    );
    on<TimekeepingAdjustmentSubmitted>(
      (e, emit) => _hasUnknownWrite ? Future.value() : _onSubmitAdjustment(e, emit),
      transformer: droppable(),
    );
    on<TimekeepingAdjustmentCancelled>(
      (e, emit) => _hasUnknownWrite ? Future.value() : _onCancelAdjustment(e, emit),
      transformer: droppable(),
    );
  }

  final GetMyTimekeeping _getMyTimekeeping;
  final SubmitTimekeepingCorrection _submitCorrection;
  final StaffTimekeepingRepository? _repository;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  int _generation = 0;

  static bool _isUnknownWriteFailure(Failure? failure) =>
      failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;

  bool get _hasUnknownWrite => _isUnknownWriteFailure(state.submitFailure);

  Future<void> _onLoad(MyTimekeepingLoaded event, Emitter<MyTimekeepingState> emit) {
    return _fetch(isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(MyTimekeepingRefreshed event, Emitter<MyTimekeepingState> emit) {
    return _fetch(isRefresh: true, emit: emit);
  }

  Future<void> _fetch({required bool isRefresh, required Emitter<MyTimekeepingState> emit}) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;
    final generation = ++_generation;

    final hasContent = !state.data.isEmpty || state.adjustments.isNotEmpty;
    final keepSubmitting = state.submitStatus == SubmitStatus.submitting;
    final keepUnknownWrite = !keepSubmitting && _hasUnknownWrite;
    emit(
      state.copyWith(
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        clearFailure: true,
        submitStatus: keepSubmitting
            ? SubmitStatus.submitting
            : (keepUnknownWrite ? state.submitStatus : SubmitStatus.idle),
        clearSubmitFailure: !keepSubmitting && !keepUnknownWrite,
      ),
    );

    final tkFuture = _getMyTimekeeping(cancellation: cancellation);
    final adjFuture = _repository?.getAdjustments(cancellation: cancellation);
    final result = await tkFuture;
    final adjResult = adjFuture == null ? null : await adjFuture;
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    final loadedAdjustments = _resolveAdjustments(adjResult, fallback: state.adjustments);
    final adjSucceeded = adjResult == null ? result.isSuccess : adjResult.isSuccess;
    final canClearSubmit = adjSucceeded && state.submitStatus != SubmitStatus.submitting;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(
            state.copyWith(
              status: LoadStatus.success,
              adjustments: loadedAdjustments,
              failure: failure,
              submitStatus: canClearSubmit ? SubmitStatus.idle : null,
              clearSubmitFailure: canClearSubmit,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: LoadStatus.failure,
              adjustments: loadedAdjustments,
              failure: failure,
              submitStatus: canClearSubmit ? SubmitStatus.idle : null,
              clearSubmitFailure: canClearSubmit,
            ),
          );
        }
      },
      (data) {
        final isEmpty = data.isEmpty && loadedAdjustments.isEmpty;
        emit(
          state.copyWith(
            status: isEmpty ? LoadStatus.empty : LoadStatus.success,
            data: data,
            adjustments: loadedAdjustments,
            clearFailure: true,
            submitStatus: canClearSubmit ? SubmitStatus.idle : null,
            clearSubmitFailure: canClearSubmit,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  Future<void> _onSubmitCorrection(TimekeepingCorrectionSubmitted event, Emitter<MyTimekeepingState> emit) async {
    if (_hasUnknownWrite) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    if (event.input.reason.trim().isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'REASON_REQUIRED'),
        ),
      );
      return;
    }

    final result = await _submitCorrection(event.input);
    if (emit.isDone) return;
    await result.fold(
      (failure) => _handleMutationFailure(failure, emit),
      (created) => _reloadAfterCorrection(created, emit),
    );
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
