import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../../domain/repositories/hr_drilldown_repository.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_quick_action_event.dart';
import 'hr_quick_action_state.dart';

export 'hr_quick_action_event.dart';
export 'hr_quick_action_state.dart';

/// BLoC gọn nhẹ cho các tác vụ drill-down độc lập: xem hồ sơ/lịch sử nhân sự (`HR03`)
/// và điều động thay thế nhanh từ đơn nghỉ phép đã duyệt (`HR07`) hoặc màn thiếu nhân sự (`HR09`).
class HrQuickActionBloc extends Bloc<HrQuickActionEvent, HrQuickActionState> {
  HrQuickActionBloc(this._opsRepo, this._drilldownRepo) : super(const HrQuickActionState()) {
    on<HrQuickEmployeeProfileRequested>(_onProfileRequested, transformer: restartable());
    on<HrQuickReplacementDataRequested>(_onReplacementDataRequested, transformer: restartable());
    on<HrQuickReplacementSubmitted>(_onReplacementSubmitted, transformer: sequential());
    on<HrQuickActionFeedbackCleared>(
      (_, emit) =>
          emit(state.copyWith(submitStatus: SubmitStatus.idle, clearActionFailure: true, clearActionMessage: true)),
    );
  }

  final HrOpsRepository _opsRepo;
  final HrDrilldownRepository _drilldownRepo;

  Future<void> _onProfileRequested(HrQuickEmployeeProfileRequested e, Emitter<HrQuickActionState> emit) async {
    emit(state.copyWith(profileStatus: LoadStatus.loading, clearFailure: true));
    final (empRes, histRes) = await (
      _drilldownRepo.getEmployeeById(e.employeeId),
      _opsRepo.getEmployeeHistory(e.employeeId),
    ).wait;
    if (emit.isDone) return;
    if (empRes is Err<HrEmployee> && histRes is Err<List<EmployeeHistoryEntry>>) {
      emit(state.copyWith(profileStatus: LoadStatus.failure, failure: empRes.failure));
      return;
    }
    emit(
      state.copyWith(
        profileStatus: LoadStatus.success,
        employee: empRes.valueOrNull ?? state.employee,
        history: histRes.valueOrNull ?? state.history,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onReplacementDataRequested(HrQuickReplacementDataRequested e, Emitter<HrQuickActionState> emit) async {
    emit(state.copyWith(replacementDataStatus: LoadStatus.loading, clearFailure: true));
    final (staffingRes, empRes) = await (
      _opsRepo.getStaffing(date: e.dateKey),
      _opsRepo.getEmployees(status: 'active'),
    ).wait;
    if (emit.isDone) return;
    if (staffingRes is Err<StaffingOverview> || empRes is Err<List<HrEmployee>>) {
      emit(
        state.copyWith(
          replacementDataStatus: LoadStatus.failure,
          failure: staffingRes.failureOrNull ?? empRes.failureOrNull,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        replacementDataStatus: LoadStatus.success,
        staffingOverview: staffingRes.valueOrNull ?? state.staffingOverview,
        activeEmployees: empRes.valueOrNull ?? state.activeEmployees,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onReplacementSubmitted(HrQuickReplacementSubmitted e, Emitter<HrQuickActionState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _opsRepo.createReplacement(
      date: e.date,
      kind: e.kind,
      absentEmployeeId: e.absentEmployeeId,
      replacementEmployeeId: e.replacementEmployeeId,
      classroomId: e.classroomId,
      shiftId: e.shiftId,
      note: e.note,
    );
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)),
      (_) => emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrReplacementAssigned())),
    );
  }
}
