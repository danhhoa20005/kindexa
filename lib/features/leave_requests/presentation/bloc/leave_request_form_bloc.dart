import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/usecases/leave_request_usecases.dart';

part 'leave_request_form_event.dart';
part 'leave_request_form_state.dart';

/// Gửi đơn xin nghỉ mới. Dùng `droppable()` để chặn bấm đúp gửi trùng.
class LeaveRequestFormBloc extends Bloc<LeaveRequestFormEvent, LeaveRequestFormState> {
  LeaveRequestFormBloc(this._submit, {GetLeaveRequests? getLeaveRequests})
    : _getLeaveRequests = getLeaveRequests,
      super(const LeaveRequestFormState()) {
    on<LeaveRequestSubmitted>(_onSubmitted, transformer: droppable());
    on<LeaveRequestFormUnknownWriteCleared>(_onUnknownCleared, transformer: droppable());
  }

  final SubmitLeaveRequest _submit;
  final GetLeaveRequests? _getLeaveRequests;
  LeaveRequestDraft? _lastDraft;

  Future<void> _onSubmitted(LeaveRequestSubmitted event, Emitter<LeaveRequestFormState> emit) async {
    if (state.status == SubmitStatus.submitting || state.status == SubmitStatus.success) return;
    _lastDraft = event.draft;
    emit(const LeaveRequestFormState(status: SubmitStatus.submitting));
    final result = await _submit(event.draft);
    if (emit.isDone) return;
    result.fold((failure) => emit(LeaveRequestFormState(status: SubmitStatus.failure, failure: failure)), (_) {
      _lastDraft = null;
      emit(const LeaveRequestFormState(status: SubmitStatus.success));
    });
  }

  Future<void> _onUnknownCleared(LeaveRequestFormUnknownWriteCleared event, Emitter<LeaveRequestFormState> emit) async {
    final getLeaveRequests = _getLeaveRequests;
    final draft = _lastDraft;
    if (getLeaveRequests == null || draft == null) {
      emit(const LeaveRequestFormState());
      return;
    }
    final prevFailure = state.failure;
    emit(const LeaveRequestFormState(status: SubmitStatus.submitting));
    final res = await getLeaveRequests(studentId: draft.studentId);
    if (emit.isDone) return;
    res.fold((_) => emit(LeaveRequestFormState(status: SubmitStatus.failure, failure: prevFailure)), (items) {
      final startKey = SchoolTime.dateKey(LeaveRequestDraft.dateOnly(draft.startDate));
      final endKey = SchoolTime.dateKey(LeaveRequestDraft.dateOnly(draft.endDate));
      final targetReason = draft.reason.trim();
      final exists = items.any(
        (item) =>
            item.status != 'cancelled' &&
            item.startDate == startKey &&
            item.endDate == endKey &&
            item.reason.trim() == targetReason,
      );
      _lastDraft = null;
      if (exists) {
        emit(const LeaveRequestFormState(status: SubmitStatus.success));
      } else {
        emit(const LeaveRequestFormState());
      }
    });
  }
}
