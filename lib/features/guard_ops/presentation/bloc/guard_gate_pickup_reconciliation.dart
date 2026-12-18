part of 'guard_gate_pickup_bloc.dart';

/// Đối soát theo phạm vi thao tác gốc; thay đổi lớp/ngày không được làm mất khóa chưa xác minh.
extension _GuardGateRecovery on GuardGatePickupBloc {
  Future<void> _hydratePendingMarkerOnce(Emitter<GuardGatePickupState> emit) async {
    if (_hydratedMarker) return;
    _hydratedMarker = true;
    final tracker = _pendingTracker;
    if (tracker == null || state.unknownOutcome || state.pendingWrite != null) return;
    final marker = await tracker.read(PendingWriteDomain.guardPickup);
    if (marker == null || emit.isDone) return;
    final kind = switch (marker.operationKind) {
      'undo' => GuardPendingWriteKind.undo,
      'arrival' => GuardPendingWriteKind.arrival,
      'otp' => GuardPendingWriteKind.otp,
      _ => GuardPendingWriteKind.handover,
    };
    final actionLabel = switch (kind) {
      GuardPendingWriteKind.undo => PureL10n.pGuardActionUndoHandover(),
      GuardPendingWriteKind.arrival => PureL10n.pGuardActionRecordArrival(''),
      GuardPendingWriteKind.otp => PureL10n.pGuardActionRequestOtp(),
      GuardPendingWriteKind.handover => PureL10n.pGuardActionConfirmHandover(),
    };
    emit(
      state.copyWith(
        unknownOutcome: true,
        unknownOutcomeMessage: PureL10n.pGuardUnknownOutcomeMsg(actionLabel),
        pendingWrite: GuardPendingWrite(
          kind: kind,
          dateKey: marker.scopeKey.isNotEmpty ? marker.scopeKey : SchoolTime.todayKey(_clock()),
          classroomId: marker.classroomId,
          studentId: marker.targetId,
          pickupId: marker.secondaryId,
        ),
      ),
    );
  }

  Future<void> _persistPendingWrite(GuardPendingWrite pending) async {
    await _pendingTracker?.record(
      domain: PendingWriteDomain.guardPickup,
      operationKind: pending.kind.name,
      targetId: pending.studentId,
      secondaryId: pending.pickupId,
      classroomId: pending.classroomId,
      scopeKey: pending.dateKey,
    );
  }

  Future<void> _clearPersistedPendingWrite() async {
    await _pendingTracker?.clear(PendingWriteDomain.guardPickup);
  }

  Failure? _rosterScopeFailure(GuardPickupRoster? roster, String classroomId, String dateKey) {
    if (roster == null) return null;
    if (roster.classroomId != classroomId || roster.pickupDate != dateKey) {
      return const MalformedResponseFailure(message: 'Guard pickup roster scope mismatch');
    }
    return null;
  }

  bool _rejectWrite(
    Emitter<GuardGatePickupState> emit,
    String actionLabel, {
    String? expectedDateKey,
    bool requireRoster = true,
  }) {
    if (state.isSubmitting) return true;
    if (_rejectWhenOutcomeUnknown(emit, actionLabel)) return true;
    final today = SchoolTime.todayKey(_clock());
    final wrongDate =
        state.isReadOnlyDate(today) ||
        (expectedDateKey != null && (expectedDateKey != today || expectedDateKey != state.dateKey));
    final allowed = requireRoster ? state.canMutate(today) : state.canMutateGate(today);
    if (!wrongDate && allowed) return false;
    emit(
      state.copyWith(
        todayKey: today,
        submitStatus: SubmitStatus.failure,
        submitFailure: wrongDate
            ? const ValidationFailure(code: 'PICKUP_READ_ONLY_DATE')
            : const ConflictFailure(code: 'GUARD_ROSTER_RELOAD_REQUIRED'),
      ),
    );
    emit(state.copyWith(submitStatus: SubmitStatus.idle));
    return true;
  }

  GuardPendingWrite _pendingFor(GuardPendingWriteKind kind, {String studentId = '', String pickupId = ''}) {
    var targetStudent = studentId;
    var classroomId = state.selectedClassroomId;
    for (final item in state.roster?.items ?? const <GuardPickupRosterItem>[]) {
      if (pickupId.isNotEmpty && (item.confirmedPickupId == pickupId || item.scheduledPickup?.id == pickupId)) {
        targetStudent = item.studentId;
      }
    }
    final records = [
      ...state.scheduledPickups,
      if (state.qrResult?.pickup != null) state.qrResult!.pickup!,
      if (state.verifiedOtpPickup != null) state.verifiedOtpPickup!,
    ];
    for (final record in records) {
      if (pickupId.isNotEmpty && record.id == pickupId) {
        targetStudent = record.studentId;
        if (record.classroomId.isNotEmpty) classroomId = record.classroomId;
      }
    }
    return GuardPendingWrite(
      kind: kind,
      dateKey: _effectiveDateKey(),
      classroomId: classroomId,
      studentId: targetStudent,
      pickupId: pickupId,
    );
  }

  bool _matchesPendingPickup(GuardPickupRecord record, GuardPendingWrite pending) {
    final identityMatches =
        record.id.isNotEmpty &&
        record.studentId.isNotEmpty &&
        record.pickupDate == pending.dateKey &&
        (pending.pickupId.isEmpty || record.id == pending.pickupId) &&
        (pending.studentId.isEmpty || record.studentId == pending.studentId) &&
        (record.classroomId.isEmpty || pending.classroomId.isEmpty || record.classroomId == pending.classroomId);
    if (!identityMatches) return false;
    // KX-04: Kiểm hậu điều kiện trạng thái kết quả theo hợp đồng API thật, không báo thành công chỉ theo ID.
    return switch (pending.kind) {
      GuardPendingWriteKind.handover => record.isConfirmed,
      GuardPendingWriteKind.undo => record.status == 'scheduled' || record.status == 'cancelled',
      GuardPendingWriteKind.arrival || GuardPendingWriteKind.otp => false,
    };
  }

  bool _pickupOutcomeVerified(GuardPickupRoster roster, List<GuardPickupRecord> pickups, GuardPendingWrite pending) {
    if (pickups.any(
      (record) =>
          record.pickupDate != pending.dateKey ||
          (record.classroomId.isNotEmpty && record.classroomId != pending.classroomId),
    )) {
      return false;
    }
    return roster.items.any((item) {
      final target =
          (pending.studentId.isNotEmpty && item.studentId == pending.studentId) ||
          (pending.pickupId.isNotEmpty &&
              (item.confirmedPickupId == pending.pickupId || item.scheduledPickup?.id == pending.pickupId));
      if (!target) return false;
      final matchingRecords = pickups.where((record) => record.id == pending.pickupId);
      if (pending.kind == GuardPendingWriteKind.undo) {
        return !item.departed && !matchingRecords.any((record) => record.isConfirmed);
      }
      return item.departed &&
          (item.confirmedPickupId?.isNotEmpty ?? false) &&
          (pending.pickupId.isEmpty || item.confirmedPickupId == pending.pickupId) &&
          !matchingRecords.any((record) => !record.isConfirmed);
    });
  }

  Future<void> _reconcilePendingWrite(Emitter<GuardGatePickupState> emit, Cancellation cancellation) async {
    final pending = state.pendingWrite;
    if (!state.unknownOutcome || pending == null || cancellation.isCancelled) return;
    // OTP request chưa có read receipt trong contract: roster không chứng minh kết quả gửi mã.
    if (pending.kind == GuardPendingWriteKind.otp) return;
    var verified = false;
    var readSucceeded = false;
    GuardPickupRoster? reconciledRoster;
    List<GuardPickupRecord>? reconciledPickups;
    List<GuardGateEvent>? reconciledArrivals;
    if (pending.kind == GuardPendingWriteKind.arrival) {
      final result = await _repo.getGateEvents(dateKey: pending.dateKey, cancellation: cancellation);
      readSucceeded = result.isSuccess;
      verified =
          result.valueOrNull?.any(
            (entry) => entry.studentId == pending.studentId && entry.gateDate == pending.dateKey && entry.isArrival,
          ) ??
          false;
      reconciledArrivals = result.valueOrNull;
    } else if (pending.classroomId.isNotEmpty) {
      final (rosterResult, pickupsResult) = await (
        _repo.getPickupRoster(
          classroomId: pending.classroomId,
          pickupDate: pending.dateKey,
          cancellation: cancellation,
        ),
        _repo.getScheduledPickups(
          classroomId: pending.classroomId,
          pickupDate: pending.dateKey,
          cancellation: cancellation,
        ),
      ).wait;
      final roster = rosterResult.valueOrNull;
      if (roster != null &&
          pickupsResult.isSuccess &&
          _rosterScopeFailure(roster, pending.classroomId, pending.dateKey) == null) {
        readSucceeded = true;
        verified = _pickupOutcomeVerified(roster, pickupsResult.valueOrNull!, pending);
        reconciledRoster = roster;
        reconciledPickups = pickupsResult.valueOrNull;
      }
    } else {
      final pickupsResult = await _repo.getScheduledPickups(pickupDate: pending.dateKey, cancellation: cancellation);
      readSucceeded = pickupsResult.isSuccess;
    }
    if (emit.isDone || cancellation.isCancelled || !identical(state.pendingWrite, pending)) return;
    final sameDate = state.dateKey == pending.dateKey;
    final sameRoster = sameDate && state.selectedClassroomId == pending.classroomId;
    if (!verified) {
      if (readSucceeded && !state.pendingWriteReadSucceeded) {
        emit(
          state.copyWith(
            pendingWriteReadSucceeded: true,
            roster: sameRoster ? reconciledRoster : null,
            scheduledPickups: sameRoster ? reconciledPickups : null,
            clearRosterFailure: sameRoster && reconciledRoster != null,
            gateEvents: sameDate ? reconciledArrivals : null,
          ),
        );
      }
      return;
    }
    await _clearPersistedPendingWrite();
    if (emit.isDone || cancellation.isCancelled || !identical(state.pendingWrite, pending)) return;
    emit(
      state.copyWith(
        clearUnknownOutcome: true,
        clearSubmitFailure: true,
        submitStatus: SubmitStatus.idle,
        roster: sameRoster ? reconciledRoster : null,
        scheduledPickups: sameRoster ? reconciledPickups : null,
        clearRosterFailure: sameRoster && reconciledRoster != null,
        gateEvents: sameDate ? reconciledArrivals : null,
      ),
    );
  }
}
