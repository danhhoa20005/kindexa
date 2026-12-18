import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_directory_event.dart';
import 'hr_directory_state.dart';

export 'hr_directory_event.dart';
export 'hr_directory_state.dart';

/// BLoC quản lý Hồ sơ nhân sự & Tài khoản nội bộ (Tab 1 của shell HR).
class HrDirectoryBloc extends Bloc<HrDirectoryEvent, HrDirectoryState> {
  HrDirectoryBloc(this._repo) : super(const HrDirectoryState()) {
    on<HrDirectoryLoadEvent>(_onLoadScope, transformer: restartable());
    on<HrDirectoryUiStateEvent>(_onUiStateChanged);
    on<HrEmployeeSaved>(_onEmployeeSaved, transformer: sequential());
    on<HrEmployeeResigned>(_onEmployeeResigned, transformer: sequential());
    on<HrEmployeeHistoryRequested>(_onHistoryRequested, transformer: restartable());
    on<HrAccountsSyncRequested>(_onAccountsSync, transformer: droppable());
    on<HrAccountCreated>(_onAccountCreated, transformer: sequential());
    on<HrAccountUpdated>(_onAccountUpdated, transformer: sequential());
    on<HrAccountRoleChanged>(_onAccountRoleChanged, transformer: sequential());
    on<HrAccountDeactivated>(_onAccountDeactivated, transformer: sequential());
  }

  final HrOpsRepository _repo;
  int _loadGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _historyCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _historyCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoadScope(HrDirectoryLoadEvent event, Emitter<HrDirectoryState> emit) {
    return switch (event) {
      HrDirectoryStarted() => _fetchAll(emit, refreshing: false),
      HrDirectoryRefreshed() => _fetchAll(emit, refreshing: true),
    };
  }

  void _onUiStateChanged(HrDirectoryUiStateEvent event, Emitter<HrDirectoryState> emit) {
    final nextState = switch (event) {
      HrDirectorySegmentChanged(:final segment) => state.copyWith(segment: segment),
      HrDirectorySearchChanged(:final query, :final resetFilters) =>
        resetFilters
            ? state.copyWith(searchQuery: '', accountSearchQuery: '', statusFilter: 'all', clearDepartmentFilter: true)
            : (state.segment == HrDirectorySegment.accounts
                  ? state.copyWith(accountSearchQuery: query)
                  : state.copyWith(searchQuery: query)),
      HrDirectoryStatusFilterChanged(:final status) => state.copyWith(statusFilter: status),
      HrDirectoryDepartmentFilterChanged(:final departmentId) => state.copyWith(
        departmentFilter: departmentId,
        clearDepartmentFilter: departmentId == null || departmentId.isEmpty,
      ),
      HrDirectoryPrivacyToggled() => state.copyWith(privacyRevealed: !state.privacyRevealed),
      HrDirectoryPrivacyHidden() => state.copyWith(privacyRevealed: false),
      HrDirectoryFeedbackCleared() => state.copyWith(
        submitStatus: SubmitStatus.idle,
        clearActionFailure: true,
        clearActionMessage: true,
      ),
    };
    emit(nextState);
  }

  Future<void> _fetchAll(Emitter<HrDirectoryState> emit, {required bool refreshing}) async {
    final gen = ++_loadGen;
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    emit(
      state.copyWith(
        status: refreshing ? LoadStatus.refreshing : LoadStatus.loading,
        clearFailure: true,
        clearPartialFailure: true,
      ),
    );
    final (empRes, deptRes, accRes) = await (
      _repo.getEmployees(cancellation: c),
      _repo.getDepartments(cancellation: c),
      _repo.getInternalAccounts(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;

    final primaryFailure = empRes.failureOrNull ?? accRes.failureOrNull;
    if (empRes is Err<List<HrEmployee>> && accRes is Err<List<InternalAccount>>) {
      if (primaryFailure is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: primaryFailure));
      return;
    }

    final partial = [
      empRes.failureOrNull,
      deptRes.failureOrNull,
      accRes.failureOrNull,
    ].where((f) => f != null && f is! CancelledFailure).firstOrNull;

    emit(
      state.copyWith(
        status: LoadStatus.success,
        employees: empRes.valueOrNull ?? state.employees,
        departments: deptRes.valueOrNull ?? state.departments,
        accounts: accRes.valueOrNull ?? state.accounts,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onEmployeeSaved(HrEmployeeSaved event, Emitter<HrDirectoryState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    if (event.employeeId != null) {
      final target = event.existingTarget ?? state.employees.where((e) => e.id == event.employeeId).firstOrNull;
      if (target != null) {
        final restriction = HrHierarchyGuard.employeeRestrictionReason(
          position: target.position,
          payrollRole: target.payrollRole,
          linkedRole: target.linkedRole,
          linkedUserId: target.linkedUserId,
        );
        if (restriction != null) {
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.failure,
              actionFailure: ForbiddenFailure(message: restriction),
            ),
          );
          return;
        }
      }
    }
    if (!HrHierarchyGuard.canHrAssignEmployeePosition(event.input.position)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: ForbiddenFailure(message: PureL10n.pHrGuardBlocPositionForbidden()),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = event.employeeId == null
        ? await _repo.createEmployee(event.input)
        : await _repo.updateEmployee(event.employeeId!, event.input);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          actionMessage: event.employeeId == null ? PureL10n.pHrEmployeeCreated() : PureL10n.pHrEmployeeUpdated(),
        ),
      );
      await _fetchAll(emit, refreshing: true);
    });
  }

  Future<void> _onEmployeeResigned(HrEmployeeResigned event, Emitter<HrDirectoryState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    final reason = HrHierarchyGuard.employeeRestrictionReason(
      position: event.employee.position,
      payrollRole: event.employee.payrollRole,
      linkedRole: event.employee.linkedRole,
      linkedUserId: event.employee.linkedUserId,
      currentUserId: event.currentUserId,
      forResign: true,
    );
    if (reason != null) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: ForbiddenFailure(message: reason),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.resignEmployee(event.employee.id, reason: event.reason);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          actionMessage: PureL10n.pHrEmployeeResigned(event.employee.fullName),
        ),
      );
      await _fetchAll(emit, refreshing: true);
    });
  }

  Future<void> _onHistoryRequested(HrEmployeeHistoryRequested event, Emitter<HrDirectoryState> emit) async {
    _historyCancel?.cancel();
    final c = _historyCancel = Cancellation();
    emit(state.copyWith(historyStatus: LoadStatus.loading, historyEntries: const []));
    final res = await _repo.getEmployeeHistory(event.employeeId, cancellation: c);
    if (emit.isDone || c.isCancelled) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(historyStatus: LoadStatus.failure, actionFailure: f));
      },
      (items) => emit(
        state.copyWith(historyStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success, historyEntries: items),
      ),
    );
  }

  Future<void> _onAccountsSync(HrAccountsSyncRequested event, Emitter<HrDirectoryState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.syncStaffAccounts();
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      syncRes,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: syncRes.message));
      await _fetchAll(emit, refreshing: true);
    });
  }

  Future<void> _onAccountCreated(HrAccountCreated event, Emitter<HrDirectoryState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    if (!HrHierarchyGuard.canHrAssignRole(event.input.role, position: event.input.position)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: ForbiddenFailure(message: PureL10n.pHrGuardBlocCreateAccountForbidden()),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.createInternalAccount(event.input);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      acc,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrAccountCreated(acc.username)));
      await _fetchAll(emit, refreshing: true);
    });
  }

  Future<void> _onAccountUpdated(HrAccountUpdated event, Emitter<HrDirectoryState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    final blocked = HrHierarchyGuard.accountRestrictionReason(
      targetId: event.account.id,
      targetRole: event.account.role,
      targetPosition: event.account.position,
      currentUserId: event.currentUserId,
    );
    if (blocked != null) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: ForbiddenFailure(message: blocked),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.updateInternalAccount(event.account.id, event.input);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      acc,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrAccountUpdated(acc.username)));
      await _fetchAll(emit, refreshing: true);
    });
  }

  Future<void> _onAccountRoleChanged(HrAccountRoleChanged event, Emitter<HrDirectoryState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    final blocked = HrHierarchyGuard.accountRestrictionReason(
      targetId: event.account.id,
      targetRole: event.account.role,
      targetPosition: event.account.position,
      currentUserId: event.currentUserId,
    );
    if (blocked != null || !HrHierarchyGuard.canHrAssignRole(event.role, position: event.position)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: ForbiddenFailure(message: blocked ?? PureL10n.pHrGuardBlocAssignRoleForbidden()),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.updateInternalAccountRole(
      event.account.id,
      role: event.role,
      position: event.position,
      releaseClassroomAssignments: event.releaseClassroomAssignments,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      acc,
    ) async {
      emit(
        state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrAccountRoleChanged(acc.username)),
      );
      await _fetchAll(emit, refreshing: true);
    });
  }

  Future<void> _onAccountDeactivated(HrAccountDeactivated event, Emitter<HrDirectoryState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    final blocked = HrHierarchyGuard.accountRestrictionReason(
      targetId: event.account.id,
      targetRole: event.account.role,
      targetPosition: event.account.position,
      currentUserId: event.currentUserId,
    );
    if (blocked != null) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: ForbiddenFailure(message: blocked),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.deactivateInternalAccount(event.account.id);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      acc,
    ) async {
      emit(
        state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrAccountDeactivated(acc.username)),
      );
      await _fetchAll(emit, refreshing: true);
    });
  }
}
