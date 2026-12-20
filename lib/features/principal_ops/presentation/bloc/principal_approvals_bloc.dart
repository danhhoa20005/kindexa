import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_approvals_event_state.dart';

export 'principal_approvals_event_state.dart';

/// BLoC Trung tâm Phê duyệt hợp nhất cho Hiệu trưởng & Phó Hiệu trưởng.
///
/// SECURITY: Không dùng cập nhật lạc quan — luôn chờ server xác nhận,
/// kiểm cổng `TenantModules` theo từng nguồn con để tránh phát sinh 403 thừa (`HN9-010`),
/// xử lý 403/409 trung thực và tải lại hàng đợi sau mọi thao tác duyệt/từ chối.
class PrincipalApprovalsBloc extends Bloc<PrincipalApprovalsEvent, PrincipalApprovalsState> {
  PrincipalApprovalsBloc(this._repo) : super(const PrincipalApprovalsState()) {
    on<ApprovalsScopeEvent>(_onScopeChanged, transformer: restartable());
    on<ApprovalsViewQueryEvent>(_onViewQueryChanged, transformer: restartable());
    on<PayrollApprovalEvent>(
      (e, emit) => _run(
        () => switch (e) {
          PayrollConfirmed(:final id) => _repo.confirmPayroll(id),
          PayrollReopened(:final id, :final reason) => _repo.reopenPayroll(id: id, reason: reason),
        },
        emit,
        principalOnly: true,
      ),
      transformer: sequential(),
    );
    on<FinanceRequestApprovalEvent>(_onFinanceRequestApproval, transformer: sequential());
    on<AccountingPeriodToggled>(_onTogglePeriod, transformer: sequential());
    on<HrApprovalEvent>(_onHrApproval, transformer: sequential());
    on<KitchenApprovalEvent>(_onKitchenApproval, transformer: sequential());
    on<VpParentStudentApprovalEvent>(_onVpParentStudentApproval, transformer: sequential());
  }

  final PrincipalOpsRepository _repo;
  int _loadGen = 0;
  Cancellation? _loadCancel;
  Object? _recoverySegment;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  void _cancelInFlight() {
    _loadCancel?.cancel();
    _loadCancel = null;
    _loadGen++;
  }

  PrincipalApprovalsState _loadingState({
    LoadStatus status = LoadStatus.loading,
    String? month,
    bool clearMonthScoped = false,
    PrincipalApprovalSegment? principalSegment,
    VicePrincipalApprovalSegment? vpSegment,
  }) => state.copyWith(
    status: status,
    month: month,
    payrolls: clearMonthScoped ? const [] : null,
    clearAccountingPeriod: clearMonthScoped,
    principalSegment: principalSegment,
    vpSegment: vpSegment,
    clearFailure: true,
    clearPartialFailure: true,
    clearSubmitFailure: true,
  );

  Future<void> _onScopeChanged(ApprovalsScopeEvent event, Emitter<PrincipalApprovalsState> emit) async {
    _cancelInFlight();
    final scoped = _resolveScopedState(state, event);
    if (scoped.hasNoEnabledSegments) {
      emit(scoped.copyWith(status: LoadStatus.empty));
      return;
    }
    emit(scoped.copyWith(status: LoadStatus.loading));
    await _loadActive(emit);
  }

  Future<void> _onViewQueryChanged(ApprovalsViewQueryEvent event, Emitter<PrincipalApprovalsState> emit) async {
    if (state.hasNoEnabledSegments) {
      _cancelInFlight();
      if (event is ApprovalsRefreshed) {
        emit(state.copyWith(status: LoadStatus.empty, clearFailure: true, clearPartialFailure: true));
      } else if (event is ApprovalsMonthChanged) {
        emit(_loadingState(status: LoadStatus.empty, month: event.month, clearMonthScoped: true));
      }
      return;
    }
    switch (event) {
      case ApprovalsRefreshed():
        final prevRecovery = state.writeRecoveryFailure;
        final matchesOrigin =
            _recoverySegment == null ||
            _recoverySegment == (state.isVicePrincipal ? state.vpSegment : state.principalSegment);
        emit(_loadingState(status: LoadStatus.refreshing));
        await _loadActive(emit, restoreRecoveryOnFailure: prevRecovery, clearRecoveryOnFullSuccess: matchesOrigin);
      case ApprovalsMonthChanged(:final month):
        final prevRecovery = state.writeRecoveryFailure;
        emit(_loadingState(month: month, clearMonthScoped: true));
        await _loadActive(emit, restoreRecoveryOnFailure: prevRecovery, clearRecoveryOnFullSuccess: false);
      case PrincipalSegmentChanged(:final segment):
        final prevRecovery = state.writeRecoveryFailure;
        final allowed = state.allowedPrincipalSegments;
        final nextSeg = allowed.contains(segment) ? segment : allowed.first;
        emit(_loadingState(principalSegment: nextSeg));
        await _loadActive(
          emit,
          restoreRecoveryOnFailure: prevRecovery,
          clearRecoveryOnFullSuccess: _recoverySegment == null || _recoverySegment == nextSeg,
        );
      case VicePrincipalSegmentChanged(:final segment):
        final prevRecovery = state.writeRecoveryFailure;
        final allowed = state.allowedVpSegments;
        final nextSeg = allowed.contains(segment) ? segment : allowed.first;
        emit(_loadingState(vpSegment: nextSeg));
        await _loadActive(
          emit,
          restoreRecoveryOnFailure: prevRecovery,
          clearRecoveryOnFullSuccess: _recoverySegment == null || _recoverySegment == nextSeg,
        );
    }
  }

  Future<void> _onFinanceRequestApproval(FinanceRequestApprovalEvent event, Emitter<PrincipalApprovalsState> emit) {
    return _run(
      () => switch (event) {
        OperatingExpenseReviewed(:final id, :final decision, :final reviewNote) => _repo.reviewOperatingExpense(
          id: id,
          decision: decision,
          reviewNote: reviewNote,
        ),
        RefundRequestReviewed(:final id, :final decision, :final reviewNote) => _repo.reviewRefundRequest(
          id: id,
          decision: decision,
          reviewNote: reviewNote,
        ),
      },
      emit,
      principalOnly: true,
    );
  }

  Future<void> _onTogglePeriod(AccountingPeriodToggled e, Emitter<PrincipalApprovalsState> emit) {
    final m = state.month.isNotEmpty ? state.month : _currentMonth();
    return _run(
      () => e.close
          ? _repo.closeAccountingPeriod(month: m, reason: e.reason)
          : _repo.reopenAccountingPeriod(month: m, reason: e.reason),
      emit,
      principalOnly: true,
    );
  }

  Future<void> _onHrApproval(HrApprovalEvent event, Emitter<PrincipalApprovalsState> emit) {
    return _run(
      () => switch (event) {
        StaffLeaveReviewed(:final id, :final approved, :final rejectionReason) => _repo.reviewStaffLeave(
          id: id,
          approved: approved,
          rejectionReason: rejectionReason,
        ),
        TimekeepingCorrectionReviewed(:final id, :final version, :final approved, :final reviewNote) =>
          approved
              ? _repo.approveTimekeepingCorrection(id: id, version: version, reviewNote: reviewNote)
              : _repo.rejectTimekeepingCorrection(id: id, version: version, reviewNote: reviewNote),
      },
      emit,
    );
  }

  Future<void> _onKitchenApproval(KitchenApprovalEvent event, Emitter<PrincipalApprovalsState> emit) {
    return switch (event) {
      MenuReviewed(:final id, :final approved, :final noteOrReason) => _run(
        () => approved ? _repo.approveMenu(id: id, note: noteOrReason) : _repo.returnMenu(id: id, reason: noteOrReason),
        emit,
      ),
      KitchenRequestReviewed(:final id, :final status, :final notes) => _run(
        () => _repo.reviewKitchenRequest(id: id, status: status, approvalNotes: notes),
        emit,
      ),
      ProcurementRequestReviewed(:final id, :final status, :final rejectionReason) => _run(
        () => _repo.reviewProcurementRequest(
          id: id,
          status: status,
          rejectionReason: rejectionReason,
          level: state.isVicePrincipal ? 1 : 2,
        ),
        emit,
      ),
    };
  }

  Future<void> _onVpParentStudentApproval(VpParentStudentApprovalEvent event, Emitter<PrincipalApprovalsState> emit) {
    return _run(
      () => switch (event) {
        VpStudentLeaveReviewed(:final id, :final decision, :final reviewNote) => _repo.reviewStudentLeave(
          id: id,
          decision: decision,
          reviewNote: reviewNote,
        ),
        VpFeedbackResponded(:final id, :final response, :final status) => _repo.respondParentFeedback(
          id: id,
          response: response,
          status: status,
        ),
        VpProfileChangeReviewed(:final id, :final decision, :final reviewNote) => _repo.reviewProfileChangeRequest(
          id: id,
          decision: decision,
          reviewNote: reviewNote,
        ),
      },
      emit,
    );
  }

  bool _isStale(
    Cancellation c,
    int gen, {
    required bool isVp,
    required bool gate,
    required Set<String> modules,
    String? month,
    PrincipalApprovalSegment? principalSeg,
    VicePrincipalApprovalSegment? vpSeg,
  }) =>
      c.isCancelled ||
      gen != _loadGen ||
      state.isVicePrincipal != isVp ||
      state.moduleGateConfigured != gate ||
      !_sameModuleSet(state.enabledModules, modules) ||
      (month != null && state.month.isNotEmpty && state.month != month) ||
      (principalSeg != null && state.principalSegment != principalSeg) ||
      (vpSeg != null && state.vpSegment != vpSeg);

  Future<void> _loadActive(
    Emitter<PrincipalApprovalsState> emit, {
    Failure? restoreRecoveryOnFailure,
    bool clearRecoveryOnFullSuccess = true,
  }) async {
    _loadCancel?.cancel();
    if (state.hasNoEnabledSegments) {
      _loadCancel = null;
      emit(state.copyWith(status: LoadStatus.empty, clearFailure: true, clearPartialFailure: true));
      return;
    }
    final c = _loadCancel = Cancellation();
    final gen = ++_loadGen;
    final gate = state.moduleGateConfigured;
    final modules = state.enabledModules;
    if (state.isVicePrincipal) {
      await _loadVp(
        emit,
        c: c,
        gen: gen,
        gate: gate,
        modules: modules,
        restoreRecovery: restoreRecoveryOnFailure,
        clearRecoveryOnFullSuccess: clearRecoveryOnFullSuccess,
      );
      return;
    }
    switch (state.principalSegment) {
      case PrincipalApprovalSegment.finance:
        final m = state.month.isNotEmpty ? state.month : _currentMonth();
        final p = m.split('-');
        final hrOn = state.isModuleEnabled(TenantModules.hr);
        final finOn = state.isModuleEnabled(TenantModules.finance);
        final payOn = hrOn || finOn;
        final (r0, r1, r2, r3) = await (
          payOn
              ? _repo.getPayrolls(
                  month: int.tryParse(p.last) ?? SchoolTime.now().month,
                  year: int.tryParse(p.first) ?? SchoolTime.now().year,
                  cancellation: c,
                )
              : Future<Result<List<PayrollApprovalItem>>?>.value(),
          finOn
              ? _repo.getOperatingExpenseRequests(cancellation: c)
              : Future<Result<List<OperatingExpenseApprovalItem>>?>.value(),
          finOn ? _repo.getRefundRequests(cancellation: c) : Future<Result<List<RefundApprovalItem>>?>.value(),
          finOn ? _repo.getAccountingPeriod(m, cancellation: c) : Future<Result<AccountingPeriodInfo>?>.value(),
        ).wait;
        if (emit.isDone ||
            _isStale(
              c,
              gen,
              isVp: false,
              gate: gate,
              modules: modules,
              month: m,
              principalSeg: PrincipalApprovalSegment.finance,
            )) {
          return;
        }
        _emitBatch(
          emit,
          [?r0, ?r1, ?r2, ?r3],
          () => state.copyWith(
            payrolls: payOn ? (r0?.valueOrNull ?? state.payrolls) : const [],
            operatingExpenses: finOn ? (r1?.valueOrNull ?? state.operatingExpenses) : const [],
            refunds: finOn ? (r2?.valueOrNull ?? state.refunds) : const [],
            accountingPeriod: finOn ? (r3?.valueOrNull ?? state.accountingPeriod) : null,
            clearAccountingPeriod: !finOn,
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
          clearRecoveryOnFullSuccess: clearRecoveryOnFullSuccess,
        );
      case PrincipalApprovalSegment.hr:
        final hrOn = state.isModuleEnabled(TenantModules.hr);
        final tkOn = state.isModuleEnabled(TenantModules.timekeeping);
        final (r0, r1) = await (
          hrOn ? _repo.getStaffLeaveRequests(cancellation: c) : Future<Result<List<StaffLeaveApprovalItem>>?>.value(),
          tkOn
              ? _repo.getPendingTimekeepingCorrections(cancellation: c)
              : Future<Result<List<TimekeepingCorrectionItem>>?>.value(),
        ).wait;
        if (emit.isDone ||
            _isStale(c, gen, isVp: false, gate: gate, modules: modules, principalSeg: PrincipalApprovalSegment.hr)) {
          return;
        }
        _emitBatch(
          emit,
          [?r0, ?r1],
          () => state.copyWith(
            staffLeaves: hrOn ? (r0?.valueOrNull ?? state.staffLeaves) : const [],
            timekeepingCorrections: tkOn ? (r1?.valueOrNull ?? state.timekeepingCorrections) : const [],
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
          clearRecoveryOnFullSuccess: clearRecoveryOnFullSuccess,
        );
      case PrincipalApprovalSegment.kitchen:
        final nutriOn = state.isModuleEnabled(TenantModules.nutrition);
        final procOn = state.isModuleEnabled(TenantModules.procurement);
        final (r0, r1, r2) = await (
          nutriOn ? _repo.getPendingMenus(cancellation: c) : Future<Result<List<WeeklyMenuApprovalItem>>?>.value(),
          nutriOn
              ? _repo.getKitchenRequests(cancellation: c)
              : Future<Result<List<KitchenRequestApprovalItem>>?>.value(),
          procOn
              ? _repo.getProcurementRequests(cancellation: c)
              : Future<Result<List<ProcurementRequestApprovalItem>>?>.value(),
        ).wait;
        if (emit.isDone ||
            _isStale(
              c,
              gen,
              isVp: false,
              gate: gate,
              modules: modules,
              principalSeg: PrincipalApprovalSegment.kitchen,
            )) {
          return;
        }
        _emitBatch(
          emit,
          [?r0, ?r1, ?r2],
          () => state.copyWith(
            menus: nutriOn ? (r0?.valueOrNull ?? state.menus) : const [],
            kitchenRequests: nutriOn ? (r1?.valueOrNull ?? state.kitchenRequests) : const [],
            procurementRequests: procOn ? (r2?.valueOrNull ?? state.procurementRequests) : const [],
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
          clearRecoveryOnFullSuccess: clearRecoveryOnFullSuccess,
        );
    }
  }

  Future<void> _loadVp(
    Emitter<PrincipalApprovalsState> emit, {
    required Cancellation c,
    required int gen,
    required bool gate,
    required Set<String> modules,
    Failure? restoreRecovery,
    bool clearRecoveryOnFullSuccess = true,
  }) async {
    switch (state.vpSegment) {
      case VicePrincipalApprovalSegment.menus:
        final nutriOn = state.isModuleEnabled(TenantModules.nutrition);
        final procOn = state.isModuleEnabled(TenantModules.procurement);
        if (!nutriOn && !procOn) return;
        final (r0, r1) = await (
          nutriOn ? _repo.getPendingMenus(cancellation: c) : Future<Result<List<WeeklyMenuApprovalItem>>?>.value(),
          procOn
              ? _repo.getProcurementRequests(cancellation: c)
              : Future<Result<List<ProcurementRequestApprovalItem>>?>.value(),
        ).wait;
        if (emit.isDone ||
            _isStale(c, gen, isVp: true, gate: gate, modules: modules, vpSeg: VicePrincipalApprovalSegment.menus)) {
          return;
        }
        final vpProcurements = (r1?.valueOrNull ?? state.procurementRequests)
            .where((e) => e.status == 'pending')
            .toList(growable: false);
        _emitBatch(
          emit,
          [?r0, ?r1],
          () => state.copyWith(
            menus: nutriOn ? (r0?.valueOrNull ?? state.menus) : const [],
            procurementRequests: procOn ? vpProcurements : const [],
          ),
          restoreRecoveryOnFailure: restoreRecovery,
          clearRecoveryOnFullSuccess: clearRecoveryOnFullSuccess,
        );
      case VicePrincipalApprovalSegment.leaves:
        final hrOn = state.isModuleEnabled(TenantModules.hr);
        final attOn = state.isModuleEnabled(TenantModules.attendance);
        final (r0, r1) = await (
          hrOn ? _repo.getStaffLeaveRequests(cancellation: c) : Future<Result<List<StaffLeaveApprovalItem>>?>.value(),
          attOn
              ? _repo.getStudentLeaveRequests(status: 'pending', cancellation: c)
              : Future<Result<List<StudentLeaveItem>>?>.value(),
        ).wait;
        if (emit.isDone ||
            _isStale(c, gen, isVp: true, gate: gate, modules: modules, vpSeg: VicePrincipalApprovalSegment.leaves)) {
          return;
        }
        _emitBatch(
          emit,
          [?r0, ?r1],
          () => state.copyWith(
            staffLeaves: hrOn ? (r0?.valueOrNull ?? state.staffLeaves) : const [],
            studentLeaves: attOn ? (r1?.valueOrNull ?? state.studentLeaves) : const [],
          ),
          restoreRecoveryOnFailure: restoreRecovery,
          clearRecoveryOnFullSuccess: clearRecoveryOnFullSuccess,
        );
      case VicePrincipalApprovalSegment.parents:
        final fbOn = state.isModuleEnabled(TenantModules.feedback);
        final profileOn =
            state.isModuleEnabled(TenantModules.students) || fbOn || state.isModuleEnabled(TenantModules.pickups);
        final (r0, r1) = await (
          fbOn
              ? _repo.getParentFeedback(status: 'pending', cancellation: c)
              : Future<Result<List<ParentFeedbackItem>>?>.value(),
          profileOn
              ? _repo.getProfileChangeRequests(status: 'pending', cancellation: c)
              : Future<Result<List<ProfileChangeRequestItem>>?>.value(),
        ).wait;
        if (emit.isDone ||
            _isStale(c, gen, isVp: true, gate: gate, modules: modules, vpSeg: VicePrincipalApprovalSegment.parents)) {
          return;
        }
        _emitBatch(
          emit,
          [?r0, ?r1],
          () => state.copyWith(
            parentFeedbacks: fbOn ? (r0?.valueOrNull ?? state.parentFeedbacks) : const [],
            profileChanges: profileOn ? (r1?.valueOrNull ?? state.profileChanges) : const [],
          ),
          restoreRecoveryOnFailure: restoreRecovery,
          clearRecoveryOnFullSuccess: clearRecoveryOnFullSuccess,
        );
    }
  }

  void _emitBatch(
    Emitter<PrincipalApprovalsState> emit,
    List<Result<Object?>> results,
    PrincipalApprovalsState Function() onSuccess, {
    Failure? restoreRecoveryOnFailure,
    bool clearRecoveryOnFullSuccess = true,
  }) {
    if (emit.isDone || results.isEmpty) return;
    final failures = results.map((r) => r.failureOrNull).whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;
    if (results.every((r) => !r.isSuccess)) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: failures.firstOrNull,
          writeRecoveryFailure: restoreRecoveryOnFailure ?? state.writeRecoveryFailure,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = failures.firstOrNull;
    final shouldClearRecovery = partial == null && clearRecoveryOnFullSuccess;
    if (shouldClearRecovery) _recoverySegment = null;
    emit(
      onSuccess().copyWith(
        status: LoadStatus.success,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        clearWriteRecoveryFailure: shouldClearRecovery,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _run(
    Future<Result<String>> Function() action,
    Emitter<PrincipalApprovalsState> emit, {
    bool principalOnly = false,
  }) async {
    if (state.submitStatus == SubmitStatus.submitting || state.writeRecoveryFailure != null) return;
    if (principalOnly && state.isVicePrincipal) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: ForbiddenFailure(message: PureL10n.pPrinVpNoFinanceApproval()),
          actionTick: state.actionTick + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearWriteRecoveryFailure: true),
    );
    final res = await action();
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: value, actionTick: state.actionTick + 1),
        );
        await _loadActive(emit);
      case Err(:final failure):
        final isRecovery =
            failure is TimeoutFailure ||
            failure is NetworkFailure ||
            failure is MalformedResponseFailure ||
            failure is ConflictFailure;
        if (isRecovery) {
          _recoverySegment = state.isVicePrincipal ? state.vpSegment : state.principalSegment;
        } else {
          _recoverySegment = null;
        }
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.failure,
            submitFailure: failure,
            writeRecoveryFailure: isRecovery ? failure : null,
            clearWriteRecoveryFailure: !isRecovery,
            actionTick: state.actionTick + 1,
          ),
        );
        if (failure is ForbiddenFailure || failure is ConflictFailure) {
          await _loadActive(emit, clearRecoveryOnFullSuccess: false);
        }
    }
  }
}

String _currentMonth() {
  final now = SchoolTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}';
}

Set<String> _normalizeModules(Set<String> raw) =>
    Set<String>.unmodifiable(raw.map((e) => e.trim()).where((e) => e.isNotEmpty));

bool _sameModuleSet(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

PrincipalApprovalsState _resolveScopedState(PrincipalApprovalsState current, ApprovalsScopeEvent event) {
  final isVp = switch (event) {
    ApprovalsStarted(:final isVicePrincipal) => isVicePrincipal,
    ApprovalsModulesChanged() => current.isVicePrincipal,
  };
  final month = switch (event) {
    ApprovalsStarted(:final month) => month ?? (current.month.isNotEmpty ? current.month : _currentMonth()),
    ApprovalsModulesChanged() => current.month.isNotEmpty ? current.month : _currentMonth(),
  };
  final monthChanged = current.month.isNotEmpty && current.month != month;
  final modules = switch (event) {
    ApprovalsStarted(:final enabledModules) => _normalizeModules(enabledModules),
    ApprovalsModulesChanged(:final enabledModules) => _normalizeModules(enabledModules),
  };
  final gate = switch (event) {
    ApprovalsStarted(:final moduleGateConfigured) => moduleGateConfigured,
    ApprovalsModulesChanged(:final moduleGateConfigured) => moduleGateConfigured,
  };

  bool hasMod(String key) => !gate || modules.contains(key);
  final finOn = hasMod(TenantModules.finance);
  final hrOn = hasMod(TenantModules.hr);
  final tkOn = hasMod(TenantModules.timekeeping);
  final nutriOn = hasMod(TenantModules.nutrition);
  final procOn = hasMod(TenantModules.procurement);
  final attOn = hasMod(TenantModules.attendance);
  final fbOn = hasMod(TenantModules.feedback);
  final profileOn = hasMod(TenantModules.students) || fbOn || hasMod(TenantModules.pickups);
  final payOn = hrOn || finOn;

  final base = current.copyWith(
    isVicePrincipal: isVp,
    month: month,
    enabledModules: modules,
    moduleGateConfigured: gate,
    payrolls: (monthChanged || !payOn) ? const [] : null,
    operatingExpenses: !finOn ? const [] : null,
    refunds: !finOn ? const [] : null,
    clearAccountingPeriod: monthChanged || !finOn,
    staffLeaves: !hrOn ? const [] : null,
    timekeepingCorrections: !tkOn ? const [] : null,
    menus: !nutriOn ? const [] : null,
    kitchenRequests: !nutriOn ? const [] : null,
    procurementRequests: !procOn ? const [] : null,
    studentLeaves: !attOn ? const [] : null,
    parentFeedbacks: !fbOn ? const [] : null,
    profileChanges: !profileOn ? const [] : null,
    clearFailure: true,
    clearPartialFailure: true,
    clearSubmitFailure: true,
  );

  if (isVp) {
    final allowedVp = base.allowedVpSegments;
    if (allowedVp.isNotEmpty && !allowedVp.contains(base.vpSegment)) {
      return base.copyWith(vpSegment: allowedVp.first);
    }
    return base;
  }
  final allowedPrin = base.allowedPrincipalSegments;
  if (allowedPrin.isNotEmpty && !allowedPrin.contains(base.principalSegment)) {
    return base.copyWith(principalSegment: allowedPrin.first);
  }
  return base;
}
