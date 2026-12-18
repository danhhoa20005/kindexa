part of 'staff_leave_form_bloc.dart';

/// Trạng thái form tạo đơn nghỉ phép giáo viên.
final class StaffLeaveFormState extends Equatable {
  const StaffLeaveFormState({
    this.employeeStatus = LoadStatus.initial,
    this.employee,
    this.employeeFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
  });

  final LoadStatus employeeStatus;
  final StaffEmployeeInfo? employee;
  final Failure? employeeFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;

  bool get hasUnknownWrite =>
      submitStatus == SubmitStatus.failure &&
      (submitFailure is TimeoutFailure || submitFailure is NetworkFailure || submitFailure is MalformedResponseFailure);

  StaffLeaveFormState copyWith({
    LoadStatus? employeeStatus,
    StaffEmployeeInfo? employee,
    Failure? employeeFailure,
    bool clearEmployeeFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
  }) {
    return StaffLeaveFormState(
      employeeStatus: employeeStatus ?? this.employeeStatus,
      employee: employee ?? this.employee,
      employeeFailure: clearEmployeeFailure ? null : (employeeFailure ?? this.employeeFailure),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    );
  }

  @override
  List<Object?> get props => [employeeStatus, employee, employeeFailure, submitStatus, submitFailure];
}
