import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/pending_write_marker_tracker.dart';
import '../../../../core/utils/vietnamese_search.dart';
import '../../domain/entities/pickup_entities.dart';
import '../../domain/usecases/pickup_usecases.dart';

part 'teacher_pickup_event.dart';
part 'teacher_pickup_state.dart';

enum _PendingPickupResolution { none, unresolved, committed, notCommitted }

/// Màn bàn giao trả trẻ của giáo viên (`/teacher/pickups`, `KX-02`, `KX-03`).
///
/// SECURITY:
/// - TUYỆT ĐỐI KHÔNG optimistic update! Danh sách trẻ chỉ đổi sau khi server trả OK và tải lại roster.
/// - Giữ nguyên `pendingWrite` theo `(classroomId, pickupDate, studentId, pickupId, kind)` xuyên đổi lớp/ngày
///   và xuyên đóng tiến trình; chỉ mở khóa khi roster đúng lớp/ngày chứng minh hậu điều kiện đã hoàn tất.
class TeacherPickupBloc extends Bloc<TeacherPickupEvent, TeacherPickupState> {
  TeacherPickupBloc({
    required GetPickupClassRoster getRoster,
    required ConfirmPickup confirmPickup,
    required DirectHandover directHandover,
    required UndoHandover undoHandover,
    ScopedPendingWriteTracker? pendingWriteTracker,
    String Function()? today,
    DateTime Function()? now,
  }) : _getRoster = getRoster,
       _confirmPickup = confirmPickup,
       _directHandover = directHandover,
       _undoHandover = undoHandover,
       _pendingTracker = pendingWriteTracker,
       _today = today ?? SchoolTime.todayKey,
       _now = now ?? DateTime.now,
       super(const TeacherPickupState()) {
    on<TeacherPickupClassChanged>(_onClassChanged, transformer: restartable());
    on<TeacherPickupDateChanged>(_onDateChanged, transformer: restartable());
    on<TeacherPickupRefreshed>(_onRefreshed, transformer: restartable());
    on<TeacherPickupFilterChanged>(_onFilterChanged);
    on<TeacherPickupSearchChanged>(_onSearchChanged);
    on<TeacherPickupHandoverSubmitted>(_onHandoverSubmitted, transformer: droppable());
    on<TeacherPickupAbsentConfirmationDismissed>(_onAbsentConfirmationDismissed);
    on<TeacherPickupUndoRequested>(_onUndoRequested, transformer: droppable());
    on<TeacherPickupPendingWriteAcknowledged>(_onPendingWriteAcknowledged, transformer: droppable());
  }

  final GetPickupClassRoster _getRoster;
  final ConfirmPickup _confirmPickup;
  final DirectHandover _directHandover;
  final UndoHandover _undoHandover;
  final ScopedPendingWriteTracker? _pendingTracker;
  final String Function() _today;
  final DateTime Function() _now;
  Cancellation? _cancellation;
  int _generation = 0;
  int _loadGeneration = 0;
  bool _writeInFlight = false;
  bool _hydratedMarker = false;

  Future<void> _hydratePendingMarkerOnce(Emitter<TeacherPickupState> emit) async {
    if (_hydratedMarker) return;
    _hydratedMarker = true;
    final tracker = _pendingTracker;
    if (tracker == null || state.pendingWrite != null) return;
    final marker = await tracker.read(PendingWriteDomain.teacherPickup);
    if (marker == null || emit.isDone || isClosed) return;
    final kind = TeacherPendingPickupKind.fromWire(marker.operationKind) ?? TeacherPendingPickupKind.direct;
    final restored = TeacherPendingPickupWrite(
      kind: kind,
      classroomId: marker.classroomId,
      pickupDate: marker.scopeKey.isNotEmpty ? marker.scopeKey : _today(),
      studentId: marker.targetId,
      pickupId: marker.secondaryId,
    );
    emit(state.copyWith(pendingWrite: () => restored, needsVerificationReload: true));
  }

  Future<void> _onClassChanged(TeacherPickupClassChanged event, Emitter<TeacherPickupState> emit) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone || isClosed) return;
    if (event.classroomId == state.classroomId && state.status.hasContent) return;
    _generation++;
    _cancellation?.cancel();
    // KX-02: Thay đổi lớp chỉ đổi phạm vi đang xem, TUYỆT ĐỐI KHÔNG xóa pendingWrite / needsVerificationReload.
    emit(
      state.copyWith(
        classroomId: () => event.classroomId,
        status: LoadStatus.loading,
        classRoster: () => null,
        searchQuery: '',
        failure: () => null,
        actionFailure: () => null,
        actionMessage: () => null,
        pendingAbsentRequest: () => null,
        absentConflictMessage: () => null,
        conflictReloaded: false,
        pendingWriteReadSucceeded: false,
        reconciledWriteNotCommitted: false,
      ),
    );
    await _load(emit);
  }

  Future<void> _onDateChanged(TeacherPickupDateChanged event, Emitter<TeacherPickupState> emit) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone || isClosed) return;
    final nextDate = event.dateKey.trim();
    if (nextDate.isEmpty) return;
    final today = _today();
    final alreadyLoadedForDate =
        nextDate == state.effectiveDateKey(today) &&
        state.classRoster != null &&
        !state.isStaleRosterDate(today) &&
        !state.hasPendingWrite &&
        state.status != LoadStatus.initial;
    if (alreadyLoadedForDate) return;
    _generation++;
    _cancellation?.cancel();
    // KX-02: Đổi ngày xem lịch sử không được xóa khóa đối soát của thao tác đang chờ.
    emit(
      state.copyWith(
        selectedDate: nextDate,
        status: LoadStatus.loading,
        classRoster: () => null,
        failure: () => null,
        pendingAbsentRequest: () => null,
        absentConflictMessage: () => null,
        conflictReloaded: false,
        pendingWriteReadSucceeded: false,
        reconciledWriteNotCommitted: false,
      ),
    );
    await _load(emit);
  }

  Future<void> _onRefreshed(TeacherPickupRefreshed event, Emitter<TeacherPickupState> emit) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone || isClosed || state.classroomId == null) return;
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        reconciledWriteNotCommitted: false,
      ),
    );
    await _load(emit);
  }

  Future<void> _load(Emitter<TeacherPickupState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final classroomId = state.classroomId;
    if (classroomId == null) return;
    final scopeGen = _generation;
    final loadGen = ++_loadGeneration;
    final targetDate = state.selectedDate.isNotEmpty ? state.selectedDate : _today();
    final result = await _getRoster(classroomId: classroomId, pickupDate: targetDate, cancellation: cancellation);
    final scopeChanged = state.classroomId != classroomId || _generation != scopeGen || _loadGeneration != loadGen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;
    if (result.failureOrNull is CancelledFailure) return;

    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure,
          failure: () => failure,
        ),
      ),
      (roster) async {
        if (roster.classroomId != classroomId || roster.pickupDate != targetDate) {
          emit(
            state.copyWith(
              status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure,
              failure: () => const MalformedResponseFailure(message: 'Pickup roster scope mismatch'),
            ),
          );
          return;
        }
        final resolution = await _resolvePendingVerification(viewedRoster: roster, cancellation: cancellation);
        if (emit.isDone || isClosed || cancellation.isCancelled || _loadGeneration != loadGen) return;
        final committed = resolution == _PendingPickupResolution.committed;
        final legacyNoMarkerCleared = resolution == _PendingPickupResolution.notCommitted && state.pendingWrite == null;
        final autoUnlock = committed || legacyNoMarkerCleared;
        final readOkUnverified = resolution == _PendingPickupResolution.notCommitted && state.pendingWrite != null;
        emit(
          state.copyWith(
            status: roster.roster.isEmpty ? LoadStatus.empty : LoadStatus.success,
            classRoster: () => roster,
            failure: () => null,
            lastUpdated: _now(),
            pendingWrite: autoUnlock ? () => null : null,
            needsVerificationReload: autoUnlock ? false : state.needsVerificationReload,
            pendingWriteReadSucceeded: autoUnlock ? false : (readOkUnverified ? true : state.pendingWriteReadSucceeded),
            actionStatus: autoUnlock ? SubmitStatus.idle : state.actionStatus,
            actionFailure: autoUnlock ? () => null : null,
            reconciledWriteNotCommitted: legacyNoMarkerCleared,
          ),
        );
      },
    );
  }

  Future<_PendingPickupResolution> _resolvePendingVerification({
    required PickupClassRoster viewedRoster,
    required Cancellation cancellation,
  }) async {
    final pending = state.pendingWrite;
    if (pending == null) {
      return state.needsVerificationReload ? _PendingPickupResolution.notCommitted : _PendingPickupResolution.none;
    }
    if (pending.classroomId.isEmpty) {
      return !identical(pending, state.pendingWrite)
          ? _PendingPickupResolution.unresolved
          : _PendingPickupResolution.notCommitted;
    }
    PickupClassRoster? targetRoster;
    if (viewedRoster.classroomId == pending.classroomId && viewedRoster.pickupDate == pending.pickupDate) {
      targetRoster = viewedRoster;
    } else {
      final res = await _getRoster(
        classroomId: pending.classroomId,
        pickupDate: pending.pickupDate,
        cancellation: cancellation,
      );
      final loaded = res.valueOrNull;
      if (loaded != null && loaded.classroomId == pending.classroomId && loaded.pickupDate == pending.pickupDate) {
        targetRoster = loaded;
      }
    }
    if (targetRoster == null || !identical(pending, state.pendingWrite)) {
      return _PendingPickupResolution.unresolved;
    }
    final verified = _isPendingPostConditionMet(targetRoster, pending);
    if (verified) {
      await _pendingTracker?.clear(PendingWriteDomain.teacherPickup);
      return _PendingPickupResolution.committed;
    }
    return _PendingPickupResolution.notCommitted;
  }

  Future<void> _onPendingWriteAcknowledged(
    TeacherPickupPendingWriteAcknowledged event,
    Emitter<TeacherPickupState> emit,
  ) async {
    if (_writeInFlight || state.actionStatus == SubmitStatus.submitting || !state.hasPendingWrite) return;
    final canAck =
        state.pendingWriteReadSucceeded ||
        (state.pendingWrite != null && state.pendingWrite!.classroomId.isEmpty && state.status.hasContent);
    if (!canAck) return;
    await _pendingTracker?.clear(PendingWriteDomain.teacherPickup);
    if (emit.isDone || isClosed) return;
    emit(
      state.copyWith(
        pendingWrite: () => null,
        needsVerificationReload: false,
        pendingWriteReadSucceeded: false,
        actionStatus: SubmitStatus.idle,
        actionFailure: () => null,
        reconciledWriteNotCommitted: true,
      ),
    );
  }

  bool _isPendingPostConditionMet(PickupClassRoster roster, TeacherPendingPickupWrite pending) {
    if (roster.classroomId != pending.classroomId || roster.pickupDate != pending.pickupDate) return false;
    return switch (pending.kind) {
      TeacherPendingPickupKind.confirm => roster.roster.any(
        (item) =>
            (pending.studentId.isEmpty || item.studentId == pending.studentId) &&
            item.departed &&
            (item.confirmedPickupId == pending.pickupId || item.confirmedPickup?.id == pending.pickupId),
      ),
      TeacherPendingPickupKind.direct => roster.roster.any(
        (item) =>
            item.studentId == pending.studentId &&
            item.departed &&
            ((item.confirmedPickupId?.isNotEmpty ?? false) || (item.confirmedPickup?.isConfirmed ?? false)),
      ),
      TeacherPendingPickupKind.undo =>
        pending.studentId.isNotEmpty
            ? roster.roster.any(
                (item) =>
                    item.studentId == pending.studentId &&
                    !item.departed &&
                    item.confirmedPickupId != pending.pickupId &&
                    item.confirmedPickup?.id != pending.pickupId,
              )
            : (roster.roster.isNotEmpty &&
                  !roster.roster.any(
                    (item) =>
                        item.confirmedPickupId == pending.pickupId || item.confirmedPickup?.id == pending.pickupId,
                  )),
    };
  }

  void _onFilterChanged(TeacherPickupFilterChanged event, Emitter<TeacherPickupState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onSearchChanged(TeacherPickupSearchChanged event, Emitter<TeacherPickupState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onAbsentConfirmationDismissed(
    TeacherPickupAbsentConfirmationDismissed event,
    Emitter<TeacherPickupState> emit,
  ) {
    emit(state.copyWith(pendingAbsentRequest: () => null, absentConflictMessage: () => null));
  }

  Future<void> _onHandoverSubmitted(TeacherPickupHandoverSubmitted event, Emitter<TeacherPickupState> emit) async {
    if (_writeInFlight || !state.canMutate(_today())) return;
    final req = event.request;
    if (!req.identityVerified) {
      emit(
        state.copyWith(
          actionStatus: SubmitStatus.failure,
          actionFailure: () => const ValidationFailure(code: 'PICKUP_IDENTITY_REQUIRED'),
          conflictReloaded: false,
        ),
      );
      return;
    }

    final classroomId = state.classroomId!;
    final scopeGen = _generation;
    final pickupDate = state.classRoster?.pickupDate.isNotEmpty == true ? state.classRoster!.pickupDate : _today();
    final isScheduledConfirm = req.scheduledPickupId != null && req.scheduledPickupId!.isNotEmpty;

    // PT-P0-05: Đối chiếu studentId, trạng thái đã bàn giao, lịch đặt trước và người đón ủy quyền
    // ngay trên classRoster đang hoạt động trước khi ghi pendingWrite hoặc gọi API.
    if (state.classRoster != null) {
      final rosterStudent = state.findStudent(req.studentId);
      if (rosterStudent == null) {
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.failure,
            actionFailure: () => const ValidationFailure(code: 'PICKUP_STUDENT_OUT_OF_SCOPE'),
            conflictReloaded: false,
          ),
        );
        return;
      }
      if (rosterStudent.departed) {
        emit(
          state.copyWith(
            actionStatus: SubmitStatus.failure,
            actionFailure: () => const ConflictFailure(code: 'PICKUP_ALREADY_DEPARTED'),
            conflictReloaded: true,
          ),
        );
        if (!isClosed) add(const TeacherPickupRefreshed());
        return;
      }
      if (isScheduledConfirm) {
        final activeSched = rosterStudent.scheduledPickup;
        if (activeSched != null && (activeSched.id != req.scheduledPickupId || !activeSched.isScheduled)) {
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.failure,
              actionFailure: () => const ConflictFailure(code: 'PICKUP_SCHEDULE_STALE'),
              conflictReloaded: true,
            ),
          );
          if (!isClosed) add(const TeacherPickupRefreshed());
          return;
        }
      } else {
        final hasAuthorizedOption = rosterStudent.pickerOptions.any(
          (opt) =>
              (req.pickerKey.isNotEmpty && opt.key == req.pickerKey) ||
              (req.pickerId.isNotEmpty && opt.pickerId == req.pickerId),
        );
        if (!hasAuthorizedOption) {
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.failure,
              actionFailure: () => const ValidationFailure(code: 'PICKUP_PICKER_NOT_AUTHORIZED'),
              conflictReloaded: false,
            ),
          );
          return;
        }
      }
    }

    final pending = TeacherPendingPickupWrite(
      kind: isScheduledConfirm ? TeacherPendingPickupKind.confirm : TeacherPendingPickupKind.direct,
      classroomId: classroomId,
      pickupDate: pickupDate,
      studentId: req.studentId,
      pickupId: req.scheduledPickupId ?? '',
    );

    _writeInFlight = true;
    await _pendingTracker?.record(
      domain: PendingWriteDomain.teacherPickup,
      operationKind: pending.kind.name,
      targetId: pending.studentId,
      secondaryId: pending.pickupId,
      classroomId: pending.classroomId,
      scopeKey: pending.pickupDate,
    );
    if (emit.isDone || isClosed) {
      _writeInFlight = false;
      return;
    }

    emit(
      state.copyWith(
        actionStatus: SubmitStatus.submitting,
        actionFailure: () => null,
        actionMessage: () => null,
        pendingAbsentRequest: () => null,
        absentConflictMessage: () => null,
        conflictReloaded: false,
        pendingWriteReadSucceeded: false,
        reconciledWriteNotCommitted: false,
      ),
    );

    try {
      final Result<String?> result;
      if (isScheduledConfirm) {
        result = await _confirmPickup(
          ConfirmPickupParams(
            pickupId: req.scheduledPickupId!,
            confirmationNote: req.confirmationNote,
            photoCompared: req.photoCompared,
            vehicleCompared: req.vehicleCompared,
            forceAbsentHandover: req.forceAbsentHandover,
          ),
        );
      } else {
        result = await _directHandover(
          DirectHandoverParams(
            studentId: req.studentId,
            pickupDate: pickupDate,
            pickerId: req.pickerId,
            pickerKey: req.pickerKey,
            note: req.confirmationNote,
            forceAbsentHandover: req.forceAbsentHandover,
            skipAfternoonSnack: req.skipAfternoonSnack,
          ),
        );
      }
      if (emit.isDone || isClosed) return;
      final scopeChanged = state.classroomId != classroomId || _generation != scopeGen;

      await result.fold(
        (failure) async {
          if (_requiresAbsentException(req, failure)) {
            await _pendingTracker?.clear(PendingWriteDomain.teacherPickup);
            if (emit.isDone || isClosed) return;
            emit(
              state.copyWith(
                actionStatus: SubmitStatus.idle,
                pendingAbsentRequest: () => scopeChanged ? null : req,
                absentConflictMessage: () => scopeChanged ? null : AppLocale.serverMessageOr(failure.message, ''),
                actionFailure: () => null,
                conflictReloaded: false,
              ),
            );
            return;
          }
          final isConflict = failure is ConflictFailure;
          final unknownOutcome =
              failure is NetworkFailure || failure is TimeoutFailure || failure is MalformedResponseFailure;
          if (!unknownOutcome && !state.hasPendingWrite) {
            await _pendingTracker?.clear(PendingWriteDomain.teacherPickup);
          }
          if (emit.isDone || isClosed) return;
          // KX-02: Dù giáo viên đã chuyển lớp/ngày lúc request đang bay, kết quả chưa rõ VẪN PHẢI gắn pendingWrite.
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.failure,
              actionFailure: () => failure,
              pendingWrite: unknownOutcome ? () => pending : null,
              needsVerificationReload: state.needsVerificationReload || unknownOutcome,
              conflictReloaded: isConflict && !scopeChanged,
            ),
          );
          if (isConflict && !scopeChanged && !isClosed) add(const TeacherPickupRefreshed());
        },
        (message) async {
          await _pendingTracker?.clear(PendingWriteDomain.teacherPickup);
          if (emit.isDone || isClosed) return;
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.success,
              actionMessage: () => message,
              pendingWrite: () => null,
              needsVerificationReload: false,
              conflictReloaded: false,
            ),
          );
          if (!scopeChanged && !isClosed) add(const TeacherPickupRefreshed());
        },
      );
    } finally {
      _writeInFlight = false;
    }
  }

  /// Chỉ phân loại 409 là ngoại lệ trẻ vắng khi mã/thông điệp từ server thực sự
  /// đề cập tới trạng thái điểm danh vắng.
  bool _requiresAbsentException(TeacherHandoverRequest req, Failure failure) {
    if (failure is! ConflictFailure || req.forceAbsentHandover) return false;
    final code = (failure.code ?? '').toUpperCase();
    if (code == 'ABSENT_HANDOVER' || code.contains('ABSENT')) return true;
    final msg = (failure.message ?? '').toLowerCase();
    return msg.contains('vắng') || msg.contains('nghỉ có phép') || msg.contains('absent') || msg.contains('điểm danh');
  }

  Future<void> _onUndoRequested(TeacherPickupUndoRequested event, Emitter<TeacherPickupState> emit) async {
    if (_writeInFlight || !state.canMutate(_today())) return;
    final classroomId = state.classroomId!;
    final scopeGen = _generation;
    final pickupDate = state.classRoster?.pickupDate.isNotEmpty == true ? state.classRoster!.pickupDate : _today();
    var targetStudentId = '';
    for (final item in state.roster) {
      if (item.confirmedPickupId == event.pickupId || item.confirmedPickup?.id == event.pickupId) {
        targetStudentId = item.studentId;
        break;
      }
    }
    final pending = TeacherPendingPickupWrite(
      kind: TeacherPendingPickupKind.undo,
      classroomId: classroomId,
      pickupDate: pickupDate,
      studentId: targetStudentId,
      pickupId: event.pickupId,
    );

    _writeInFlight = true;
    await _pendingTracker?.record(
      domain: PendingWriteDomain.teacherPickup,
      operationKind: pending.kind.name,
      targetId: pending.studentId,
      secondaryId: pending.pickupId,
      classroomId: pending.classroomId,
      scopeKey: pending.pickupDate,
    );
    if (emit.isDone || isClosed) {
      _writeInFlight = false;
      return;
    }

    emit(
      state.copyWith(
        actionStatus: SubmitStatus.submitting,
        actionFailure: () => null,
        actionMessage: () => null,
        conflictReloaded: false,
        pendingWriteReadSucceeded: false,
        reconciledWriteNotCommitted: false,
      ),
    );
    try {
      final result = await _undoHandover(pickupId: event.pickupId, reason: event.reason);
      if (emit.isDone || isClosed) return;
      final scopeChanged = state.classroomId != classroomId || _generation != scopeGen;

      await result.fold(
        (failure) async {
          final isConflict = failure is ConflictFailure;
          final unknownOutcome =
              failure is NetworkFailure || failure is TimeoutFailure || failure is MalformedResponseFailure;
          if (!unknownOutcome && !state.hasPendingWrite) {
            await _pendingTracker?.clear(PendingWriteDomain.teacherPickup);
          }
          if (emit.isDone || isClosed) return;
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.failure,
              actionFailure: () => failure,
              pendingWrite: unknownOutcome ? () => pending : null,
              needsVerificationReload: state.needsVerificationReload || unknownOutcome,
              conflictReloaded: isConflict && !scopeChanged,
            ),
          );
          if (isConflict && !scopeChanged && !isClosed) add(const TeacherPickupRefreshed());
        },
        (message) async {
          await _pendingTracker?.clear(PendingWriteDomain.teacherPickup);
          if (emit.isDone || isClosed) return;
          emit(
            state.copyWith(
              actionStatus: SubmitStatus.success,
              actionMessage: () => message,
              pendingWrite: () => null,
              needsVerificationReload: false,
              conflictReloaded: false,
            ),
          );
          if (!scopeChanged && !isClosed) add(const TeacherPickupRefreshed());
        },
      );
    } finally {
      _writeInFlight = false;
    }
  }

  @override
  Future<void> close() {
    _generation++;
    _loadGeneration++;
    _cancellation?.cancel();
    return super.close();
  }
}
