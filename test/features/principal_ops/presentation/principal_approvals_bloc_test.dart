import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

const _samplePayroll = PayrollApprovalItem(
  id: 'pay-1',
  employeeCode: 'GV001',
  employeeName: 'Cô Mai',
  departmentName: 'Chuyên môn',
  payrollRole: 'teacher',
  month: 12,
  year: 2026,
  grossSalary: 12000000,
  netSalary: 11200000,
  status: 'reviewed',
  employeeUserId: 'u-teacher-1',
);

const _sampleMenu = WeeklyMenuApprovalItem(
  id: 'menu-1',
  className: 'Mầm 1',
  schoolYear: '2026-2027',
  weekNumber: 49,
  status: 'pending_approval',
  createdById: 'u-chef',
  createdByName: 'Bếp trưởng Hùng',
);

void main() {
  late _MockPrincipalOpsRepo repo;

  setUp(() {
    repo = _MockPrincipalOpsRepo();
  });

  group('PrincipalApprovalsBloc', () {
    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'loads finance queues for principal and confirms payroll without optimistic update',
      build: () {
        when(() => repo.getPayrolls(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_samplePayroll]));
        when(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));
        when(() => repo.confirmPayroll('pay-1'))
            .thenAnswer((_) async => const Result.success('Đã xác nhận bảng lương'));
        return PrincipalApprovalsBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const ApprovalsStarted(isVicePrincipal: false, month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PayrollConfirmed('pay-1'));
      },
      expect: () => [
        isA<PrincipalApprovalsState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'loaded', LoadStatus.success)
            .having((s) => s.payrolls.length, 'payrolls', 1),
        isA<PrincipalApprovalsState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
        isA<PrincipalApprovalsState>()
            .having((s) => s.submitStatus, 'success', SubmitStatus.success)
            .having((s) => s.feedbackMessage, 'msg', 'Đã xác nhận bảng lương'),
        isA<PrincipalApprovalsState>().having((s) => s.status, 'reloaded', LoadStatus.success),
      ],
      verify: (_) {
        verify(() => repo.confirmPayroll('pay-1')).called(1);
        verify(() => repo.getPayrolls(month: 12, year: 2026, cancellation: any(named: 'cancellation'))).called(2);
      },
    );

    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'handles 403 self-approval failure cleanly and reloads queue',
      build: () {
        when(() => repo.confirmPayroll('pay-self')).thenAnswer(
          (_) async => const Result.failure(ForbiddenFailure(message: 'Không được tự duyệt phiếu lương của mình.')),
        );
        when(() => repo.getPayrolls(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));
        return PrincipalApprovalsBloc(repo);
      },
      seed: () => const PrincipalApprovalsState(status: LoadStatus.success, month: '2026-12'),
      act: (bloc) => bloc.add(const PayrollConfirmed('pay-self')),
      expect: () => [
        isA<PrincipalApprovalsState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
        isA<PrincipalApprovalsState>()
            .having((s) => s.submitStatus, 'failure', SubmitStatus.failure)
            .having((s) => s.submitFailure, '403', isA<ForbiddenFailure>()),
        isA<PrincipalApprovalsState>().having((s) => s.status, 'reloaded', LoadStatus.success),
      ],
      verify: (_) {
        verify(() => repo.getPayrolls(month: 12, year: 2026, cancellation: any(named: 'cancellation'))).called(1);
      },
    );

    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'strictly gates vice_principal away from finance/payroll endpoints and allows Level-1 procurement review',
      build: () {
        when(() => repo.getPendingMenus(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleMenu]));
        when(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.reviewProcurementRequest(id: 'proc-1', status: 'approved', rejectionReason: '', level: 1))
            .thenAnswer((_) async => const Result.success('Đã duyệt đề xuất mua sắm cấp 1'));
        return PrincipalApprovalsBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const ApprovalsStarted(isVicePrincipal: true, month: '2026-12'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PayrollConfirmed('pay-1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ProcurementRequestReviewed(id: 'proc-1', status: 'approved'));
      },
      expect: () => [
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'loading', LoadStatus.loading)
            .having((s) => s.isVicePrincipal, 'vp', isTrue),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.menus.length, 'menus', 1),
        isA<PrincipalApprovalsState>()
            .having((s) => s.submitStatus, 'blocked', SubmitStatus.failure)
            .having((s) => s.submitFailure, 'forbidden', isA<ForbiddenFailure>()),
        isA<PrincipalApprovalsState>().having((s) => s.submitStatus, 'submitting l1', SubmitStatus.submitting),
        isA<PrincipalApprovalsState>()
            .having((s) => s.submitStatus, 'l1 approved', SubmitStatus.success)
            .having((s) => s.feedbackMessage, 'msg', 'Đã duyệt đề xuất mua sắm cấp 1'),
        isA<PrincipalApprovalsState>().having((s) => s.status, 'reloaded', LoadStatus.success),
      ],
      verify: (_) {
        verify(() => repo.getPendingMenus(cancellation: any(named: 'cancellation'))).called(2);
        verify(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation'))).called(2);
        verify(() => repo.reviewProcurementRequest(id: 'proc-1', status: 'approved', rejectionReason: '', level: 1))
            .called(1);
        verifyNever(
          () => repo.getPayrolls(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        );
        verifyNever(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')));
        verifyNever(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')));
        verifyNever(() => repo.confirmPayroll(any()));
      },
    );

    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'handles 409 version conflict on timekeeping correction and reloads HR queue',
      build: () {
        when(() => repo.approveTimekeepingCorrection(id: 'tc1', version: 2, reviewNote: '')).thenAnswer(
          (_) async => const Result.failure(ConflictFailure(message: 'Phiếu đã thay đổi, vui lòng tải lại')),
        );
        when(() => repo.getStaffLeaveRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getPendingTimekeepingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        return PrincipalApprovalsBloc(repo);
      },
      seed: () =>
          const PrincipalApprovalsState(status: LoadStatus.success, principalSegment: PrincipalApprovalSegment.hr),
      act: (bloc) => bloc.add(const TimekeepingCorrectionReviewed(id: 'tc1', version: 2, approved: true)),
      expect: () => [
        isA<PrincipalApprovalsState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
        isA<PrincipalApprovalsState>()
            .having((s) => s.submitStatus, 'failure', SubmitStatus.failure)
            .having((s) => s.submitFailure, '409', isA<ConflictFailure>())
            .having((s) => s.writeRecoveryFailure, 'recovery', isA<ConflictFailure>()),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'reloaded', LoadStatus.success)
            .having((s) => s.writeRecoveryFailure, 'kept until user refresh', isA<ConflictFailure>()),
      ],
      verify: (_) {
        verify(() => repo.getPendingTimekeepingCorrections(cancellation: any(named: 'cancellation'))).called(1);
      },
    );

    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'clears persistent writeRecoveryFailure when user triggers ApprovalsRefreshed',
      build: () {
        when(() => repo.getStaffLeaveRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getPendingTimekeepingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        return PrincipalApprovalsBloc(repo);
      },
      seed: () => const PrincipalApprovalsState(
        status: LoadStatus.success,
        principalSegment: PrincipalApprovalSegment.hr,
        writeRecoveryFailure: TimeoutFailure(message: 'Quá hạn kết nối', isMutation: true),
      ),
      act: (bloc) => bloc.add(const ApprovalsRefreshed()),
      expect: () => [
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'refreshing', LoadStatus.refreshing)
            .having((s) => s.writeRecoveryFailure, 'preserved while refreshing', isA<TimeoutFailure>()),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'loaded', LoadStatus.success)
            .having((s) => s.writeRecoveryFailure, 'cleared after all endpoints succeed', isNull),
      ],
    );
  });
}
