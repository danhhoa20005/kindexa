import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../../domain/usecases/staff_payroll_usecases.dart';

part 'staff_leave_form_event.dart';
part 'staff_leave_form_state.dart';

/// BLoC tạo đơn xin nghỉ phép giáo viên.
///
/// NOTE: Backend bắt buộc truyền `employeeId` trong `POST /hr/leave-requests`;
/// BLoC tải sẵn `data.employee._id` từ `GET /hr/my-leave-requests` trước khi gửi.
class StaffLeaveFormBloc extends Bloc<StaffLeaveFormEvent, StaffLeaveFormState> {
  StaffLeaveFormBloc({
    required GetMyStaffLeaveRequests getMyLeaveRequests,
    required CreateStaffLeaveRequest createLeaveRequest,
  }) : _getMyLeaveRequests = getMyLeaveRequests,
       _createLeaveRequest = createLeaveRequest,
       super(const StaffLeaveFormState()) {
    on<StaffLeaveFormStarted>(_onStarted, transformer: restartable());
    on<StaffLeaveFormSubmitted>(_onSubmitted, transformer: droppable());
    on<StaffLeaveFormUnknownCleared>(_onUnknownCleared, transformer: droppable());
  }

  final GetMyStaffLeaveRequests _getMyLeaveRequests;
  final CreateStaffLeaveRequest _createLeaveRequest;
  Cancellation? _initCancellation;
  ({StaffLeaveType leaveType, String startKey, String endKey, String reason})? _pendingSubmission;

  Future<void> _onStarted(StaffLeaveFormStarted event, Emitter<StaffLeaveFormState> emit) async {
    _initCancellation?.cancel();
    final cancellation = Cancellation();
    _initCancellation = cancellation;

    emit(const StaffLeaveFormState(employeeStatus: LoadStatus.loading));
    final result = await _getMyLeaveRequests(cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(StaffLeaveFormState(employeeStatus: LoadStatus.failure, employeeFailure: failure));
      },
      (data) {
        if (data.employee.id.isEmpty) {
          emit(
            const StaffLeaveFormState(
              employeeStatus: LoadStatus.failure,
              employeeFailure: NotFoundFailure(code: 'EMPLOYEE_NOT_FOUND'),
            ),
          );
          return;
        }
        emit(StaffLeaveFormState(employeeStatus: LoadStatus.success, employee: data.employee));
      },
    );
  }

  ValidationFailure? _validateSubmission({
    required String employeeId,
    required String startKey,
    required String endKey,
    required String cleanReason,
  }) {
    if (employeeId.isEmpty) return const ValidationFailure(code: 'MISSING_EMPLOYEE');
    if (endKey.compareTo(startKey) < 0) return const ValidationFailure(code: 'INVALID_DATE_RANGE');
    if (cleanReason.length < 5 || cleanReason.length > 500) {
      return const ValidationFailure(code: 'INVALID_REASON_LENGTH');
    }
    return null;
  }

  Future<void> _onUnknownCleared(StaffLeaveFormUnknownCleared event, Emitter<StaffLeaveFormState> emit) async {
    if (!state.hasUnknownWrite) {
      emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true));
      return;
    }
    final pending = _pendingSubmission;
    final result = await _getMyLeaveRequests();
    if (emit.isDone) return;
    result.fold(
      (_) {
        // Vẫn chưa đối soát được với máy chủ -> giữ nguyên khóa unknownWrite, không hủy dữ liệu biểu mẫu.
      },
      (data) {
        final matched =
            pending != null &&
            data.requests.any(
              (r) =>
                  r.leaveType == pending.leaveType &&
                  r.startDate != null &&
                  SchoolTime.dateKey(r.startDate!) == pending.startKey &&
                  r.endDate != null &&
                  SchoolTime.dateKey(r.endDate!) == pending.endKey,
            );
        _pendingSubmission = null;
        emit(
          state.copyWith(
            employee: data.employee.id.isNotEmpty ? data.employee : null,
            submitStatus: matched ? SubmitStatus.success : SubmitStatus.idle,
            clearSubmitFailure: true,
          ),
        );
      },
    );
  }

  Future<void> _onSubmitted(StaffLeaveFormSubmitted event, Emitter<StaffLeaveFormState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting ||
        state.submitStatus == SubmitStatus.success ||
        state.hasUnknownWrite) {
      return;
    }
    final employeeId = state.employee?.id ?? '';
    final startKey = SchoolTime.dateKey(event.startDate);
    final endKey = SchoolTime.dateKey(event.endDate);
    final cleanReason = event.reason.trim();
    final validationError = _validateSubmission(
      employeeId: employeeId,
      startKey: startKey,
      endKey: endKey,
      cleanReason: cleanReason,
    );
    if (validationError != null) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: validationError));
      return;
    }

    _pendingSubmission = (leaveType: event.leaveType, startKey: startKey, endKey: endKey, reason: cleanReason);
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final result = await _createLeaveRequest(
      CreateStaffLeaveInput(
        employeeId: employeeId,
        leaveType: event.leaveType,
        startDate: startKey,
        endDate: endKey,
        reason: cleanReason,
      ),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) {
        final isUnknown = failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;
        if (!isUnknown) _pendingSubmission = null;
        emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure));
      },
      (_) {
        _pendingSubmission = null;
        emit(state.copyWith(submitStatus: SubmitStatus.success, clearSubmitFailure: true));
      },
    );
  }

  @override
  Future<void> close() {
    _initCancellation?.cancel();
    return super.close();
  }
}
