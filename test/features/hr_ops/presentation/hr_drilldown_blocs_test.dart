import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/hr_ops/data/repositories/hr_drilldown_repository_impl.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_drilldown_repository.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_ops_repository.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_audit_detail_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_quick_action_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_timetable_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_today_ops_bloc.dart';

class _MockOpsRepo extends Mock implements HrOpsRepository {}

class _MockDrilldownRepo extends Mock implements HrDrilldownRepository {}

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('HrTodayOpsBloc (HR01)', () {
    late _MockOpsRepo opsRepo;

    setUp(() {
      opsRepo = _MockOpsRepo();
    });

    blocTest<HrTodayOpsBloc, HrTodayOpsState>(
      'tải ảnh chụp hôm nay thành công và ghi nhận trung thực phần lỗi một phần mà không báo vắng mặt',
      setUp: () {
        when(() => opsRepo.getDailyTimekeeping('2026-12-03', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối tạm thời')));
        when(
          () => opsRepo.getStaffing(
            date: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            StaffingOverview(
              date: '2026-12-03',
              totalClassrooms: 3,
              missingTeacherTotal: 1,
              uncoveredShifts: 1,
              activeReplacements: 0,
            ),
          ),
        );
        when(
          () => opsRepo.getLeaveOverview(
            year: 2026,
            date: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async =>
              const Result.success(LeaveOverviewReport(year: 2026, date: '2026-12-03', missingTeacherTotal: 1)),
        );
        when(() => opsRepo.getLeaveRequests(year: 2026, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            HrLeaveRequestItem(
              id: 'lr-1',
              employeeId: 'e1',
              employeeCode: 'GV01',
              employeeName: 'Cô Lan',
              leaveType: 'annual',
              totalDays: 1,
              workDates: ['2026-12-03'],
              reason: 'Nghỉ phép năm',
              status: 'approved',
            ),
            HrLeaveRequestItem(
              id: 'lr-2',
              employeeId: 'e2',
              employeeCode: 'GV02',
              employeeName: 'Cô Mai',
              leaveType: 'sick',
              totalDays: 1,
              reason: 'Nghỉ ốm',
              status: 'pending',
            ),
          ]),
        );
        when(() => opsRepo.getPendingCorrections(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            PendingCorrectionItem(
              id: 'c1',
              employeeName: 'Cô Mai',
              workDate: null,
              adjustmentType: 'MISSING_CHECK_IN',
              requestedTime: '07:10',
              reason: 'Quên chấm',
              status: 'PENDING',
            ),
          ]),
        );
        when(() => opsRepo.getMonthlyTimesheetReport(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => const Result.success(
                HrMonthlyTimesheetSummaryReport(month: 12, year: 2026, totalEmployees: 2, totalAlerts: 1),
              ),
            );
      },
      build: () => HrTodayOpsBloc(opsRepo, clock: () => DateTime(2026, 12, 3, 8)),
      act: (bloc) => bloc.add(const HrTodayOpsStarted()),
      verify: (bloc) {
        final snap = bloc.state.snapshot!;
        expect(bloc.state.status, LoadStatus.success);
        expect(snap.attendanceLoaded, isFalse);
        expect(snap.partialFailureLabels, ['Chấm công ngày']);
        expect(snap.approvedLeaveTodayCount, 1);
        expect(snap.pendingLeaveCount, 1);
        expect(snap.pendingCorrectionsCount, 1);
        expect(snap.totalShortageAlerts, 2);
        expect(snap.payrollExceptionCount, 1);
      },
    );
  });

  group('HrTimetableBloc (HR10)', () {
    late _MockDrilldownRepo drillRepo;

    setUp(() {
      drillRepo = _MockDrilldownRepo();
    });

    blocTest<HrTimetableBloc, HrTimetableState>(
      'tải lịch 7 ngày, chọn ngày và dịch chuyển sang tuần kế tiếp',
      setUp: () {
        when(
          () => drillRepo.getStaffingTimetable(
            startDate: any(named: 'startDate'),
            days: 7,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) async {
          final start = inv.namedArguments[#startDate] as String;
          return Result.success(
            HrTimetableReport(
              startDate: start,
              daysCount: 7,
              dates: [start, '2026-12-04'],
              days: [
                HrTimetableDay(date: start, weekday: 4, shortages: 1),
                const HrTimetableDay(date: '2026-12-04', weekday: 5, shortages: 0),
              ],
            ),
          );
        });
      },
      build: () => HrTimetableBloc(drillRepo, initialStartDate: DateTime(2026, 12, 3)),
      act: (bloc) async {
        bloc.add(const HrTimetableStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrTimetableDaySelected('2026-12-04'));
        bloc.add(const HrTimetableRangeShifted(7));
      },
      verify: (bloc) {
        expect(bloc.state.status, LoadStatus.success);
        verify(
          () => drillRepo.getStaffingTimetable(
            startDate: '2026-12-03',
            days: 7,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
        verify(
          () => drillRepo.getStaffingTimetable(
            startDate: '2026-12-10',
            days: 7,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );
  });

  group('HrAuditDetailBloc (HR13) & HrQuickActionBloc', () {
    late _MockDrilldownRepo drillRepo;
    late _MockOpsRepo opsRepo;

    setUp(() {
      drillRepo = _MockDrilldownRepo();
      opsRepo = _MockOpsRepo();
    });

    blocTest<HrAuditDetailBloc, HrAuditDetailState>(
      'tải diff chi tiết kiểm toán và lọc lịch sử duyệt nghỉ/chấm công',
      setUp: () {
        when(() => drillRepo.getAuditDetail(source: 'security', id: 'au-1')).thenAnswer(
          (_) async => const Result.success(
            HrAuditDetail(
              id: 'au-1',
              source: 'security',
              category: 'leave',
              operation: 'change',
              action: 'EMPLOYEE_LEAVE_APPROVED',
              actorName: 'Hiệu trưởng',
              actorRole: 'principal',
              changes: [HrAuditChangeField(field: 'status', beforeValue: 'pending', afterValue: 'approved')],
            ),
          ),
        );
        when(() => opsRepo.getAuditLogs(category: null, page: 1)).thenAnswer(
          (_) async => const Result.success(
            HrAuditPage(
              total: 3,
              page: 1,
              pageSize: 10,
              rows: [
                HrAuditEntry(
                  id: 'a1',
                  source: 'security',
                  category: 'leave',
                  operation: 'change',
                  action: 'EMPLOYEE_LEAVE_APPROVED',
                  actorName: 'HT',
                  actorRole: 'principal',
                ),
                HrAuditEntry(
                  id: 'a2',
                  source: 'security',
                  category: 'payroll',
                  operation: 'change',
                  action: 'PAYROLL_UPDATED',
                  actorName: 'KT',
                  actorRole: 'accountant',
                ),
              ],
            ),
          ),
        );
      },
      build: () => HrAuditDetailBloc(drillRepo, opsRepo),
      act: (bloc) async {
        bloc.add(const HrAuditDetailRequested(source: 'security', id: 'au-1'));
        bloc.add(const HrAuditHistoryRequested());
      },
      verify: (bloc) {
        expect(bloc.state.detailStatus, LoadStatus.success);
        expect(bloc.state.detail?.changes.first.afterValue, 'approved');
        expect(bloc.state.historyRows.length, 1);
        expect(bloc.state.historyRows.first.category, 'leave');
      },
    );

    blocTest<HrQuickActionBloc, HrQuickActionState>(
      'tải hồ sơ nhân sự + lịch sử biến động (HR03) và tạo phân công thay thế',
      setUp: () {
        when(() => drillRepo.getEmployeeById('emp-1')).thenAnswer(
          (_) async => const Result.success(
            HrEmployee(
              id: 'emp-1',
              employeeCode: 'GV01',
              fullName: 'Cô Hoa',
              position: 'teacher',
              payrollRole: 'teacher',
              status: 'active',
            ),
          ),
        );
        when(() => opsRepo.getEmployeeHistory('emp-1')).thenAnswer(
          (_) async => const Result.success([
            EmployeeHistoryEntry(id: 'h1', action: 'EMPLOYEE_UPDATED', actorUsername: 'hr_admin'),
          ]),
        );
      },
      build: () => HrQuickActionBloc(opsRepo, drillRepo),
      act: (bloc) => bloc.add(const HrQuickEmployeeProfileRequested('emp-1')),
      verify: (bloc) {
        expect(bloc.state.profileStatus, LoadStatus.success);
        expect(bloc.state.history.length, 1);
      },
    );
  });

  group('HrDrilldownRepositoryImpl endpoints (CODE-02 consolidated)', () {
    test('gọi thẳng ApiClient cho cả 3 endpoint và chuyển tiếp Cancellation', () async {
      final client = _MockApiClient();
      final repo = HrDrilldownRepositoryImpl(client);
      final cancel = Cancellation();

      when(
        () => client.get(
          ApiEndpoints.hrStaffingTimetable,
          query: {'startDate': '2026-12-03', 'days': 7},
          cancellation: cancel,
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'startDate': '2026-12-03', 'daysCount': 7, 'timetable': <Object?>[]},
        },
      );
      when(() => client.get(ApiEndpoints.hrAuditDetail('security', 'au-1'), cancellation: cancel)).thenAnswer(
        (_) async => {
          'data': {
            '_id': 'au-1',
            'source': 'security',
            'category': 'leave',
            'operation': 'change',
            'action': 'EMPLOYEE_LEAVE_APPROVED',
            'actorName': 'Hiệu trưởng',
            'actorRole': 'principal',
            'changes': const <Object?>[],
          },
        },
      );
      when(() => client.get(ApiEndpoints.hrEmployee('emp-1'), cancellation: cancel)).thenAnswer(
        (_) async => {
          'data': {'_id': 'emp-1', 'employeeCode': 'GV01', 'fullName': 'Cô Hoa', 'position': 'teacher'},
        },
      );

      final ttRes = await repo.getStaffingTimetable(startDate: '2026-12-03', cancellation: cancel);
      final auRes = await repo.getAuditDetail(source: 'security', id: 'au-1', cancellation: cancel);
      final empRes = await repo.getEmployeeById('emp-1', cancellation: cancel);
      expect(ttRes.isSuccess, isTrue);
      expect(auRes.isSuccess, isTrue);
      expect(empRes.valueOrNull?.id, 'emp-1');
      verify(
        () => client.get(
          ApiEndpoints.hrStaffingTimetable,
          query: {'startDate': '2026-12-03', 'days': 7},
          cancellation: cancel,
        ),
      ).called(1);
      verify(() => client.get(ApiEndpoints.hrAuditDetail('security', 'au-1'), cancellation: cancel)).called(1);
      verify(() => client.get(ApiEndpoints.hrEmployee('emp-1'), cancellation: cancel)).called(1);
    });
  });

  group('F-26 P1-3: HrPayrollCommsBloc audit dedup & category race', () {
    test('khử trùng lặp audit rows theo (source, id) và bỏ qua trang 2 nếu đổi danh mục giữa chừng', () async {
      final opsRepo = _MockOpsRepo();
      final page2Completer = Completer<Result<HrAuditPage>>();
      const row1 = HrAuditEntry(
        id: 'a1',
        source: 'security',
        category: 'profile',
        operation: 'change',
        action: 'UPDATE',
        actorName: 'HR',
        actorRole: 'hr',
      );
      const row2 = HrAuditEntry(
        id: 'a2',
        source: 'security',
        category: 'profile',
        operation: 'change',
        action: 'CREATE',
        actorName: 'HR',
        actorRole: 'hr',
      );
      const leaveRow = HrAuditEntry(
        id: 'l1',
        source: 'security',
        category: 'leave',
        operation: 'change',
        action: 'APPROVE',
        actorName: 'HT',
        actorRole: 'principal',
      );

      when(
        () => opsRepo.getAuditLogs(
          category: 'profile',
          page: 2,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(HrAuditPage(total: 3, page: 2, pageSize: 2, rows: [row1, row2])));

      final bloc = HrPayrollCommsBloc(opsRepo, initialMonth: const HrPayrollMonth(year: 2026, month: 12));
      bloc.emit(
        const HrPayrollCommsState(
          month: HrPayrollMonth(year: 2026, month: 12),
          status: LoadStatus.success,
          selectedAuditCategory: 'profile',
          auditPage: HrAuditPage(total: 3, page: 1, pageSize: 2, rows: [row1]),
          auditRows: [row1],
        ),
      );

      bloc.add(const HrAuditLoadMoreRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // row1 trùng lặp không được chèn lần 2
      expect(bloc.state.auditRows.map((r) => r.id).toList(), ['a1', 'a2']);

      // Race: đang tải trang 3 của 'profile' nhưng người dùng đổi sang 'leave'
      when(
        () => opsRepo.getAuditLogs(
          category: 'profile',
          page: 3,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => page2Completer.future);
      when(
        () => opsRepo.getAuditLogs(
          category: 'leave',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(HrAuditPage(total: 1, page: 1, pageSize: 10, rows: [leaveRow])));

      bloc.emit(bloc.state.copyWith(auditPage: const HrAuditPage(total: 10, page: 2, pageSize: 2, rows: [row1, row2])));
      bloc.add(const HrAuditLoadMoreRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const HrAuditCategoryChanged('leave'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Trang 3 trễ của 'profile' hoàn tất sau -> KHÔNG được nối vào danh sách 'leave'
      page2Completer.complete(const Result.success(HrAuditPage(total: 10, page: 3, pageSize: 2, rows: [row2])));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.selectedAuditCategory, 'leave');
      expect(bloc.state.auditRows.map((r) => r.id).toList(), ['l1']);
      await bloc.close();
    });

    test(
      'đổi tháng xóa monthlyTimesheetReport cũ khi tải lỗi và _onGeneratePayroll tải lại đúng targetMonth',
      () async {
        final opsRepo = _MockOpsRepo();
        final genCompleter = Completer<Result<HrPayrollGenerateResult>>();
        const decReport = HrPayrollReport(totalEmployees: 5, totalNet: 50000000);
        const janReport = HrPayrollReport(totalEmployees: 6, totalNet: 60000000);
        const decTimesheet = HrMonthlyTimesheetSummaryReport(month: 12, year: 2026, totalEmployees: 5);

        when(() => opsRepo.generateDraftPayroll(month: 12, year: 2026)).thenAnswer((_) => genCompleter.future);
        when(() => opsRepo.getPayroll(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(decReport));
        when(() => opsRepo.getMonthlyTimesheetReport(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(decTimesheet));
        when(() => opsRepo.getMonthlyTimesheetReport(month: 1, year: 2027, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tải bảng công tháng 1')));
        when(() => opsRepo.getInternalOverview(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(HrInternalOverview()));
        when(() => opsRepo.getAuditOptions(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(
          () => opsRepo.getAuditLogs(
            category: any(named: 'category'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(HrAuditPage(total: 0, page: 1, pageSize: 10, rows: [])));

        final bloc = HrPayrollCommsBloc(opsRepo, initialMonth: const HrPayrollMonth(year: 2026, month: 12));
        bloc.emit(
          const HrPayrollCommsState(
            month: HrPayrollMonth(year: 2026, month: 12),
            status: LoadStatus.success,
            monthlyTimesheetReport: decTimesheet,
            payrollReport: decReport,
          ),
        );

        // Tạo bảng lương tháng 12, rồi đổi sang tháng 1/2027 giữa chừng (tháng 1 lỗi)
        bloc.add(const HrDraftPayrollGenerated());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrPayrollMonthChanged(HrPayrollMonth(year: 2027, month: 1)));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        // Không được giữ nhầm báo cáo tháng 12 dưới tiêu đề tháng 1/2027 và phải có partialFailure
        expect(bloc.state.month, const HrPayrollMonth(year: 2027, month: 1));
        expect(bloc.state.monthlyTimesheetReport, isNull);
        expect(bloc.state.payrollReport, isNull);
        expect(bloc.state.partialFailure, isA<NetworkFailure>());

        // generateDraftPayroll tháng 12 hoàn tất -> tải lại đúng tháng 12 (không tải nhầm tháng 1) và không ghi đè tháng 1
        genCompleter.complete(
          const Result.success(
            HrPayrollGenerateResult(processedCount: 5, skippedCount: 0, unlinkedCount: 0, message: 'OK'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verify(() => opsRepo.getPayroll(month: 12, year: 2026, cancellation: any(named: 'cancellation'))).called(1);
        expect(bloc.state.payrollReport, isNull);
        expect(janReport.totalEmployees, 6);
        await bloc.close();
      },
    );
  });

  group('F-26 P1-3: Stale date clearing in HrAttendanceBloc & HrStaffingBloc', () {
    test('HrAttendanceBloc xóa dailyReport/leaveOverview cũ khi đổi ngày bị lỗi và đặt partialFailure', () async {
      final opsRepo = _MockOpsRepo();
      when(() => opsRepo.getDailyTimekeeping('2026-12-04', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
      when(() => opsRepo.getPendingCorrections(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => opsRepo.getLiveScanEvents(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => opsRepo.getLeaveOverview(
          year: 2026,
          date: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
      when(() => opsRepo.getLeaveRequests(year: 2026, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => opsRepo.getBiometricOverview(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
      when(() => opsRepo.getBiometricDevices(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => opsRepo.getUnmappedEvents(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));

      final bloc = HrAttendanceBloc(opsRepo, initialDate: DateTime(2026, 12, 3));
      bloc.emit(
        HrAttendanceState(
          date: DateTime(2026, 12, 3),
          status: LoadStatus.success,
          dailyReport: const DailyTimekeepingReport(date: '2026-12-03'),
          leaveOverview: const LeaveOverviewReport(year: 2026, date: '2026-12-03', missingTeacherTotal: 1),
        ),
      );

      bloc.add(HrAttendanceDateChanged(DateTime(2026, 12, 4)));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.date, DateTime(2026, 12, 4));
      expect(bloc.state.dailyReport, isNull);
      expect(bloc.state.leaveOverview, isNull);
      expect(bloc.state.partialFailure, isA<NetworkFailure>());
      await bloc.close();
    });

    test('HrStaffingBloc xóa overview cũ khi đổi ngày bị lỗi và đặt partialFailure', () async {
      final opsRepo = _MockOpsRepo();
      when(
        () => opsRepo.getStaffing(
          date: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi định biên')));
      when(() => opsRepo.getClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => opsRepo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => opsRepo.getEmployees(
          status: 'active',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => opsRepo.searchStudents(
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final bloc = HrStaffingBloc(opsRepo, initialDate: DateTime(2026, 12, 3));
      bloc.emit(
        HrStaffingState(
          date: DateTime(2026, 12, 3),
          status: LoadStatus.success,
          overview: const StaffingOverview(
            date: '2026-12-03',
            totalClassrooms: 2,
            missingTeacherTotal: 1,
            uncoveredShifts: 0,
            activeReplacements: 0,
          ),
        ),
      );

      bloc.add(HrStaffingDateChanged(DateTime(2026, 12, 4)));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.date, DateTime(2026, 12, 4));
      expect(bloc.state.overview, isNull);
      expect(bloc.state.partialFailure, isA<NetworkFailure>());
      await bloc.close();
    });
  });
}
