import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/domain/repositories/staff_payroll_repository.dart';
import 'package:school_mobile/features/staff_payroll/domain/usecases/staff_payroll_usecases.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_list_bloc.dart';

class _MockRepo extends Mock implements StaffPayrollRepository {}

final _now = DateTime(2026, 11, 30, 9, 0);
const _emp = StaffEmployeeInfo(id: 'emp1', fullName: 'Cô Mai', employeeCode: 'NV01');
const _slip = PayrollSlip(
  id: 'p1',
  month: 11,
  year: 2026,
  baseSalary: 9500000,
  netSalary: 11230000,
  actualWorkDays: 26,
  standardWorkDays: 26,
  status: 'paid',
);
const _leaveReq = StaffLeaveRequest(
  id: 'lr1',
  leaveType: StaffLeaveType.annual,
  reason: 'Nghỉ phép năm gia đình',
  status: 'pending',
);

void main() {
  late _MockRepo repo;

  setUpAll(
    () => registerFallbackValue(
      const CreateStaffLeaveInput(
        employeeId: 'e1',
        leaveType: StaffLeaveType.annual,
        startDate: '2026-12-01',
        endDate: '2026-12-01',
        reason: 'Lý do mẫu đủ dài',
      ),
    ),
  );
  setUp(() => repo = _MockRepo());

  group('MyPayrollBloc', () {
    MyPayrollBloc build() => MyPayrollBloc(GetMyPayroll(repo), clock: () => _now);

    blocTest<MyPayrollBloc, MyPayrollState>(
      'có phiếu lương → success',
      setUp: () => when(() => repo.getMyPayroll(month: 11, year: 2026, cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => const Result.success(MyPayrollData(employee: _emp, payroll: _slip, month: 11, year: 2026)),
          ),
      build: build,
      act: (b) => b.add(const MyPayrollRequested(month: 11, year: 2026)),
      expect: () => [
        const MyPayrollState(status: LoadStatus.loading, month: 11, year: 2026),
        MyPayrollState(
          status: LoadStatus.success,
          month: 11,
          year: 2026,
          employee: _emp,
          payroll: _slip,
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<MyPayrollBloc, MyPayrollState>(
      'payroll == null → empty và giữ nguyên tháng/năm',
      setUp: () =>
          when(() => repo.getMyPayroll(month: 4, year: 2026, cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.success(MyPayrollData(employee: _emp, month: 4, year: 2026))),
      build: build,
      act: (b) => b.add(const MyPayrollRequested(month: 4, year: 2026)),
      expect: () => [
        const MyPayrollState(status: LoadStatus.loading, month: 4, year: 2026),
        MyPayrollState(status: LoadStatus.empty, month: 4, year: 2026, employee: _emp, lastUpdated: _now),
      ],
    );
  });

  group('StaffLeaveListBloc', () {
    blocTest<StaffLeaveListBloc, StaffLeaveListState>(
      'tải danh sách thành công',
      setUp: () =>
          when(() => repo.getMyLeaveRequests(cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.success(MyStaffLeaveData(employee: _emp, requests: [_leaveReq]))),
      build: () => StaffLeaveListBloc(GetMyStaffLeaveRequests(repo), clock: () => _now),
      act: (b) => b.add(const StaffLeaveListLoaded()),
      expect: () => [
        const StaffLeaveListState(status: LoadStatus.loading),
        StaffLeaveListState(status: LoadStatus.success, employee: _emp, requests: const [_leaveReq], lastUpdated: _now),
      ],
    );
  });

  group('StaffLeaveFormBloc', () {
    StaffLeaveFormBloc build() => StaffLeaveFormBloc(
      getMyLeaveRequests: GetMyStaffLeaveRequests(repo),
      createLeaveRequest: CreateStaffLeaveRequest(repo),
    );

    blocTest<StaffLeaveFormBloc, StaffLeaveFormState>(
      'lý do dưới 5 ký tự → lỗi INVALID_REASON_LENGTH, không gọi API',
      build: build,
      seed: () => const StaffLeaveFormState(employeeStatus: LoadStatus.success, employee: _emp),
      act: (b) => b.add(
        StaffLeaveFormSubmitted(
          leaveType: StaffLeaveType.annual,
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 1),
          reason: 'abc',
        ),
      ),
      expect: () => [
        const StaffLeaveFormState(
          employeeStatus: LoadStatus.success,
          employee: _emp,
          submitStatus: SubmitStatus.failure,
          submitFailure: ValidationFailure(code: 'INVALID_REASON_LENGTH'),
        ),
      ],
      verify: (_) => verifyNever(() => repo.createLeaveRequest(any(), cancellation: any(named: 'cancellation'))),
    );

    blocTest<StaffLeaveFormBloc, StaffLeaveFormState>(
      'gửi đơn hợp lệ truyền đúng employeeId và chống bấm đúp (droppable)',
      setUp: () =>
          when(() => repo.createLeaveRequest(any(), cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 25));
            return const Result.success(_leaveReq);
          }),
      build: build,
      seed: () => const StaffLeaveFormState(employeeStatus: LoadStatus.success, employee: _emp),
      act: (b) {
        final ev = StaffLeaveFormSubmitted(
          leaveType: StaffLeaveType.sick,
          startDate: DateTime(2026, 12, 2),
          endDate: DateTime(2026, 12, 3),
          reason: 'Nghỉ khám bệnh theo lịch hẹn bác sĩ',
        );
        b
          ..add(ev)
          ..add(ev);
      },
      wait: const Duration(milliseconds: 60),
      verify: (_) {
        final captured = verify(() => repo.createLeaveRequest(captureAny(), cancellation: any(named: 'cancellation')))
            .captured;
        expect(captured.length, 1);
        final input = captured.single as CreateStaffLeaveInput;
        expect(input.employeeId, 'emp1');
        expect(input.leaveType, StaffLeaveType.sick);
        expect(input.startDate, '2026-12-02');
        expect(input.endDate, '2026-12-03');
      },
    );

    blocTest<StaffLeaveFormBloc, StaffLeaveFormState>(
      'STATE-03: bỏ qua submit sau khi đã SubmitStatus.success',
      build: build,
      seed: () => const StaffLeaveFormState(
        employeeStatus: LoadStatus.success,
        employee: _emp,
        submitStatus: SubmitStatus.success,
      ),
      act: (b) => b.add(
        StaffLeaveFormSubmitted(
          leaveType: StaffLeaveType.sick,
          startDate: DateTime(2026, 12, 2),
          endDate: DateTime(2026, 12, 3),
          reason: 'Nghỉ khám bệnh theo lịch hẹn bác sĩ',
        ),
      ),
      expect: () => const <StaffLeaveFormState>[],
      verify: (_) => verifyNever(() => repo.createLeaveRequest(any(), cancellation: any(named: 'cancellation'))),
    );

    test('unknownWrite (MalformedResponseFailure/NetworkFailure) giữ khóa khi offline và mở khóa/success khi đối soát server', () async {
      when(() => repo.createLeaveRequest(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

      final bloc = build();
      addTearDown(bloc.close);
      bloc.emit(const StaffLeaveFormState(employeeStatus: LoadStatus.success, employee: _emp));

      bloc.add(
        StaffLeaveFormSubmitted(
          leaveType: StaffLeaveType.sick,
          startDate: DateTime(2026, 12, 2),
          endDate: DateTime(2026, 12, 3),
          reason: 'Nghỉ khám bệnh theo lịch hẹn bác sĩ',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.hasUnknownWrite, isTrue);

      // Chặn gửi lặp trong khi chưa đối soát.
      bloc.add(
        StaffLeaveFormSubmitted(
          leaveType: StaffLeaveType.sick,
          startDate: DateTime(2026, 12, 2),
          endDate: DateTime(2026, 12, 3),
          reason: 'Nghỉ khám bệnh theo lịch hẹn bác sĩ',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verify(() => repo.createLeaveRequest(any(), cancellation: any(named: 'cancellation'))).called(1);

      // Đối soát khi vẫn offline -> giữ nguyên khóa hasUnknownWrite.
      when(() => repo.getMyLeaveRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      bloc.add(const StaffLeaveFormUnknownCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.hasUnknownWrite, isTrue);

      // Đối soát khi online và server xác nhận chưa có đơn -> mở khóa về idle để giữ nguyên dữ liệu form.
      when(() => repo.getMyLeaveRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(MyStaffLeaveData(employee: _emp, requests: [])));
      bloc.add(const StaffLeaveFormUnknownCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.hasUnknownWrite, isFalse);
      expect(bloc.state.submitStatus, SubmitStatus.idle);
    });
  });
}
