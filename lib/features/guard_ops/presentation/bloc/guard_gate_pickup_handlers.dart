part of 'guard_gate_pickup_bloc.dart';

/// Xử lý nhóm sự kiện bàn giao trẻ (confirm / direct-handover / undo),
/// giải mã QR và tạo/xác thực OTP đón hộ cho [GuardGatePickupBloc].
extension _GuardGateActionHandlers on GuardGatePickupBloc {
  Failure? _validateVerification({
    required bool identityVerified,
    required bool requiresPhoto,
    required bool photoCompared,
    required bool requiresVehicle,
    required bool vehicleCompared,
  }) {
    if (!identityVerified) {
      return ValidationFailure(message: PureL10n.pGuardValIdentityRequired());
    }
    if (requiresPhoto && !photoCompared) {
      return ValidationFailure(message: PureL10n.pGuardValPhotoRequired());
    }
    if (requiresVehicle && !vehicleCompared) {
      return ValidationFailure(message: PureL10n.pGuardValVehicleRequired());
    }
    return null;
  }

  bool _rejectWhenOutcomeUnknown(Emitter<GuardGatePickupState> emit, String actionLabel) {
    if (!state.unknownOutcome) return false;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: ConflictFailure(
          code: 'UNKNOWN_WRITE_OUTCOME_RECONCILE_REQUIRED',
          message: state.unknownOutcomeMessage ?? PureL10n.pGuardUnknownOutcomeMsg(actionLabel),
        ),
      ),
    );
    emit(state.copyWith(submitStatus: SubmitStatus.idle));
    return true;
  }

  Future<void> _handleHandoverWrite(GuardGateHandoverWriteEvent event, Emitter<GuardGatePickupState> emit) {
    if (state.isSubmitting) return Future<void>.value();
    return switch (event) {
      GuardGatePickupConfirmed() => _handlePickupConfirmed(event, emit),
      GuardGateDirectHandoverSubmitted() => _handleDirectHandover(event, emit),
      GuardGateUndoHandoverSubmitted() => _handleUndoHandover(event, emit),
    };
  }

  Future<void> _handlePickupConfirmed(GuardGatePickupConfirmed event, Emitter<GuardGatePickupState> emit) async {
    if (_rejectWhenOutcomeUnknown(emit, PureL10n.pGuardActionConfirmHandover())) return;
    final validationError = _validateVerification(
      identityVerified: event.identityVerified,
      requiresPhoto: event.requiresPhoto,
      photoCompared: event.photoCompared,
      requiresVehicle: event.requiresVehicle,
      vehicleCompared: event.vehicleCompared,
    );
    if (validationError != null) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: validationError));
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    if (_rejectWrite(emit, PureL10n.pGuardActionConfirmHandover(), expectedDateKey: event.expectedDateKey)) return;
    final dateKey = _effectiveDateKey();
    final pending = _pendingFor(GuardPendingWriteKind.handover, pickupId: event.pickupId);
    await _persistPendingWrite(pending);
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.confirmPickup(
      ConfirmGuardPickupParams(
        pickupId: event.pickupId,
        identityVerified: event.identityVerified,
        photoCompared: event.photoCompared,
        vehicleCompared: event.vehicleCompared,
        confirmationNote: event.confirmationNote,
        forceAbsentHandover: event.forceAbsentHandover,
      ),
    );
    if (emit.isDone) return;
    await res.fold(
      (f) async {
        await _emitWriteFailure(emit, f, PureL10n.pGuardActionConfirmHandover(), pending: pending);
        if (f is ConflictFailure && !emit.isDone) {
          await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
        }
      },
      (confirmed) async {
        if (!_matchesPendingPickup(confirmed, pending)) {
          await _emitWriteFailure(
            emit,
            const MalformedResponseFailure(),
            PureL10n.pGuardActionConfirmHandover(),
            pending: pending,
          );
          return;
        }
        await _clearPersistedPendingWrite();
        if (emit.isDone) return;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.success,
            feedbackMessage: PureL10n.pGuardFeedbackPickupConfirmed(confirmed.studentName, confirmed.picker.fullName),
            clearQrResult: true,
            clearVerifiedOtpPickup: true,
          ),
        );
        await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  Future<void> _handleDirectHandover(GuardGateDirectHandoverSubmitted event, Emitter<GuardGatePickupState> emit) async {
    if (_rejectWhenOutcomeUnknown(emit, PureL10n.pGuardActionDirectHandover(event.studentName))) return;
    final validationError = _validateVerification(
      identityVerified: event.identityVerified,
      requiresPhoto: event.requiresPhoto,
      photoCompared: event.photoCompared,
      requiresVehicle: event.requiresVehicle,
      vehicleCompared: event.vehicleCompared,
    );
    if (validationError != null) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: validationError));
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    if (_rejectWrite(
      emit,
      PureL10n.pGuardActionDirectHandover(event.studentName),
      expectedDateKey: event.expectedDateKey,
    )) {
      return;
    }
    final dateKey = _effectiveDateKey();
    final pending = _pendingFor(GuardPendingWriteKind.handover, studentId: event.studentId);
    await _persistPendingWrite(pending);
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.directHandover(
      GuardDirectHandoverParams(
        studentId: event.studentId,
        pickupDate: dateKey,
        identityVerified: event.identityVerified,
        pickerKey: event.pickerKey,
        pickerId: event.pickerId,
        pickerFullName: event.pickerFullName,
        pickerPhone: event.pickerPhone,
        pickerRelationship: event.pickerRelationship,
        photoCompared: event.photoCompared,
        vehicleCompared: event.vehicleCompared,
        otpId: event.otpId,
        note: event.note,
        forceAbsentHandover: event.forceAbsentHandover,
      ),
    );
    if (emit.isDone) return;
    await res.fold(
      (f) async {
        await _emitWriteFailure(emit, f, PureL10n.pGuardActionDirectHandover(event.studentName), pending: pending);
        if (f is ConflictFailure && !emit.isDone) {
          await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
        }
      },
      (record) async {
        if (!_matchesPendingPickup(record, pending)) {
          await _emitWriteFailure(
            emit,
            const MalformedResponseFailure(),
            PureL10n.pGuardActionDirectHandover(event.studentName),
            pending: pending,
          );
          return;
        }
        await _clearPersistedPendingWrite();
        if (emit.isDone) return;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.success,
            feedbackMessage: PureL10n.pGuardFeedbackDirectHandover(event.studentName, record.picker.fullName),
          ),
        );
        await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  Future<void> _handleUndoHandover(GuardGateUndoHandoverSubmitted event, Emitter<GuardGatePickupState> emit) async {
    if (_rejectWhenOutcomeUnknown(emit, PureL10n.pGuardActionUndoHandover())) return;
    if (event.reason.trim().isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: ValidationFailure(message: PureL10n.pGuardValUndoReasonRequired()),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    if (_rejectWrite(emit, PureL10n.pGuardActionUndoHandover(), expectedDateKey: event.expectedDateKey)) return;
    final dateKey = _effectiveDateKey();
    final pending = _pendingFor(GuardPendingWriteKind.undo, pickupId: event.pickupId);
    await _persistPendingWrite(pending);
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.undoHandover(pickupId: event.pickupId, reason: event.reason);
    if (emit.isDone) return;
    await res.fold(
      (f) async {
        await _emitWriteFailure(emit, f, PureL10n.pGuardActionUndoHandover(), pending: pending);
        if (f is ConflictFailure && !emit.isDone) {
          await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
        }
      },
      (reverted) async {
        if (!_matchesPendingPickup(reverted, pending)) {
          await _emitWriteFailure(
            emit,
            const MalformedResponseFailure(),
            PureL10n.pGuardActionUndoHandover(),
            pending: pending,
          );
          return;
        }
        await _clearPersistedPendingWrite();
        if (emit.isDone) return;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.success,
            feedbackMessage: PureL10n.pGuardFeedbackHandoverReverted(reverted.studentName),
          ),
        );
        await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  Future<void> _handleQrResolved(GuardGateQrResolved event, Emitter<GuardGatePickupState> emit) async {
    if (state.isSubmitting) return;
    final code = event.code.trim();
    if (code.isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: ValidationFailure(message: PureL10n.pGuardValQrRequired()),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearFeedback: true,
        clearQrResult: true,
      ),
    );
    final res = await _repo.resolveQrCode(code);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)),
      (result) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          qrResult: result,
          feedbackMessage: result.isPickup
              ? PureL10n.pGuardFeedbackQrValidPickup(result.pickup!.studentName)
              : PureL10n.pGuardFeedbackQrValidStudent(result.studentName),
        ),
      ),
    );
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.idle));
  }

  Future<void> _handleOtpRequested(GuardGateOtpRequested event, Emitter<GuardGatePickupState> emit) async {
    if (_rejectWrite(emit, PureL10n.pGuardActionRequestOtp(), requireRoster: false)) return;
    final pending = _pendingFor(GuardPendingWriteKind.otp, studentId: event.params.studentId);
    await _persistPendingWrite(pending);
    if (emit.isDone) return;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearFeedback: true,
        clearVerifiedOtpPickup: true,
      ),
    );
    final res = await _repo.requestPickupOtp(event.params);
    if (emit.isDone) return;
    await res.fold((f) async => _emitWriteFailure(emit, f, PureL10n.pGuardActionRequestOtp(), pending: pending), (
      challenge,
    ) async {
      await _clearPersistedPendingWrite();
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          otpChallenge: challenge,
          feedbackMessage: AppLocale.serverMessageOr(challenge.message, PureL10n.pGuardFeedbackOtpSentFallback()),
        ),
      );
    });
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.idle));
  }

  Future<void> _handleOtpVerified(GuardGateOtpVerified event, Emitter<GuardGatePickupState> emit) async {
    if (state.isSubmitting) return;
    if (_rejectWhenOutcomeUnknown(emit, PureL10n.pGuardActionVerifyOtp())) return;
    final otp = event.otp.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: ValidationFailure(message: PureL10n.pGuardValOtpSixDigits()),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    final activeChallenge = state.otpChallenge;
    final challengeMismatch = activeChallenge == null || activeChallenge.challengeId != event.challengeId;
    final challengeExpired = activeChallenge?.expiresAt != null && !_clock().isBefore(activeChallenge!.expiresAt!);
    if (challengeMismatch || challengeExpired) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'PICKUP_OTP_EXPIRED'),
          clearOtpChallenge: challengeExpired,
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    if (_rejectWrite(emit, PureL10n.pGuardActionVerifyOtp(), requireRoster: false)) return;
    final dateKey = _effectiveDateKey();
    final pending = _pendingFor(GuardPendingWriteKind.otp);
    await _persistPendingWrite(pending);
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.verifyPickupOtp(challengeId: event.challengeId, otp: otp);
    if (emit.isDone) return;
    await res.fold(
      (f) async {
        await _emitWriteFailure(emit, f, PureL10n.pGuardActionVerifyOtp(), pending: pending);
        if ((f is ConflictFailure || f is RateLimitedFailure) && !emit.isDone) {
          emit(state.copyWith(clearOtpChallenge: true));
        }
      },
      (record) async {
        await _clearPersistedPendingWrite();
        if (emit.isDone) return;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.success,
            verifiedOtpPickup: record,
            clearOtpChallenge: true,
            feedbackMessage: PureL10n.pGuardFeedbackOtpVerified(record.studentName),
          ),
        );
        await _reloadRosterAndPickups(emit, state.selectedClassroomId, dateKey);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }
}
