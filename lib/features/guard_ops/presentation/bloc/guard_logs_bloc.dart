import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_logs_event.dart';
part 'guard_logs_state.dart';

/// BLoC điều phối Tab 3 — **Khách ra vào & Giao nhận hàng NCC** (`/guard/logs`).
class GuardLogsBloc extends Bloc<GuardLogsEvent, GuardLogsState> {
  GuardLogsBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const GuardLogsState()) {
    on<GuardLogsLoaded>(_onLoaded, transformer: restartable());
    on<GuardLogsRefreshed>(_onRefreshed, transformer: droppable());
    on<GuardLogsSegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<GuardVisitorCreated>(_onCreateVisitor, transformer: droppable());
    on<GuardVisitorCheckedOut>(_onCheckoutVisitor, transformer: droppable());
    on<GuardDeliveryCreated>(_onCreateDelivery, transformer: droppable());
    on<GuardDeliveryCheckedOut>(_onCheckoutDelivery, transformer: droppable());
    on<GuardLogsFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final GuardOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(GuardLogsLoaded event, Emitter<GuardLogsState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    final dateChanged = state.dateKey.isNotEmpty && state.dateKey != targetDate;
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        dateKey: targetDate,
        visitors: dateChanged ? const [] : state.visitors,
        deliveries: dateChanged ? const [] : state.deliveries,
        clearFailure: true,
        clearPartialFailure: true,
      ),
    );
    await _fetchAll(emit, targetDate, dateChanged: dateChanged);
  }

  Future<void> _onRefreshed(GuardLogsRefreshed event, Emitter<GuardLogsState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    if (state.status.hasContent) emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    await _fetchAll(emit, targetDate);
  }

  Future<void> _fetchAll(Emitter<GuardLogsState> emit, String dateKey, {bool dateChanged = false}) async {
    final epoch = ++_loadEpoch;
    _loadCancel?.cancel();
    final cancellation = _loadCancel = Cancellation();

    final (visitorsRes, ordersRes, deliveriesRes) = await (
      _repo.getVisitors(dateKey: dateKey, cancellation: cancellation),
      _repo.getExpectedOrders(cancellation: cancellation),
      _repo.getDeliveries(dateKey: dateKey, cancellation: cancellation),
    ).wait;
    if (emit.isDone || cancellation.isCancelled || epoch != _loadEpoch) return;

    final visitors = visitorsRes.valueOrNull;
    final deliveries = deliveriesRes.valueOrNull;
    if (visitors == null && deliveries == null) {
      final failure =
          visitorsRes.failureOrNull ??
          deliveriesRes.failureOrNull ??
          UnknownFailure(message: PureL10n.pGuardErrLoadLogs());
      if (failure is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      return;
    }

    final partial = [
      visitorsRes.failureOrNull,
      ordersRes.failureOrNull,
      deliveriesRes.failureOrNull,
    ].where((f) => f != null && f is! CancelledFailure).firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        visitors: visitors ?? (dateChanged ? const [] : state.visitors),
        expectedOrders: ordersRes.valueOrNull ?? state.expectedOrders,
        deliveries: deliveries ?? (dateChanged ? const [] : state.deliveries),
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: _clock(),
        clearFailure: true,
        clearUnknownOutcome: visitorsRes.isSuccess && deliveriesRes.isSuccess,
      ),
    );
  }

  void _emitWriteFailure(Emitter<GuardLogsState> emit, Failure failure) {
    final isUnknown = failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: failure,
        unknownOutcome: isUnknown ? true : state.unknownOutcome,
      ),
    );
  }

  Future<void> _onCreateVisitor(GuardVisitorCreated event, Emitter<GuardLogsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting || state.unknownOutcome) return;
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.createVisitor(event.params);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f), (visitor) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pGuardFeedbackVisitorCheckedIn(visitor.fullName),
        ),
      );
      await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onCheckoutVisitor(GuardVisitorCheckedOut event, Emitter<GuardLogsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting || state.unknownOutcome) return;
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.checkoutVisitor(event.visitorId);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f), (visitor) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pGuardFeedbackVisitorCheckedOut(visitor.fullName),
        ),
      );
      await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onCreateDelivery(GuardDeliveryCreated event, Emitter<GuardLogsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting || state.unknownOutcome) return;
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.createDelivery(event.params);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f), (delivery) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pGuardFeedbackDeliveryCheckedIn(delivery.supplierName),
        ),
      );
      await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onCheckoutDelivery(GuardDeliveryCheckedOut event, Emitter<GuardLogsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting || state.unknownOutcome) return;
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.checkoutDelivery(event.deliveryId);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f), (delivery) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pGuardFeedbackDeliveryCheckedOut(delivery.supplierName),
        ),
      );
      await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
