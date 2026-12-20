import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_drilldown_repository.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_ops_repository.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_audit_detail_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_directory_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_quick_action_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_timetable_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_today_ops_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_shared_widgets.dart';

class _MockOpsRepo extends Mock implements HrOpsRepository {}

class _MockDrilldownRepo extends Mock implements HrDrilldownRepository {}

class _RecordingBlocObserver extends BlocObserver {
  final List<Object> errors = <Object>[];

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(bloc, error, stackTrace);
  }
}

const _emptyStaffing = StaffingOverview(
  date: '2026-12-03',
  totalClassrooms: 0,
  missingTeacherTotal: 0,
  uncoveredShifts: 0,
  activeReplacements: 0,
);
const _emptyLeaveOverview = LeaveOverviewReport(year: 2026, date: '2026-12-03', missingTeacherTotal: 0);
const _emptyBiometric = BiometricOverview(
  schoolName: 'Kindexa',
  totalDevices: 0,
  totalSlotCapacity: 0,
  activeStaffCount: 0,
  activeStudentCount: 0,
  activeWithCodeCount: 0,
  withBiometricFaceCount: 0,
  storedOnDevicesCount: 0,
  unmatchedOnDevicesCount: 0,
);

void main() {
  late _MockOpsRepo opsRepo;
  late _MockDrilldownRepo drillRepo;
  late _RecordingBlocObserver observer;
  late BlocObserver previousObserver;

  setUp(() {
    opsRepo = _MockOpsRepo();
    drillRepo = _MockDrilldownRepo();
    previousObserver = Bloc.observer;
    observer = _RecordingBlocObserver();
    Bloc.observer = observer;
  });

  tearDown(() {
    Bloc.observer = previousObserver;
  });

  group('UX-04 Mid-flight close & restartable superseding safety (hr_ops)', () {
    test('HrTodayOpsBloc đóng giữa chừng khi 6 API vận hành ngày đang chờ không ném StateError', () async {
      final uncaught = <Object>[];
      await runZonedGuarded(() async {
        final dailyC = Completer<Result<DailyTimekeepingReport>>();
        final staffingC = Completer<Result<StaffingOverview>>();
        final leaveOvC = Completer<Result<LeaveOverviewReport>>();
        final leaveReqC = Completer<Result<List<HrLeaveRequestItem>>>();
        final corrC = Completer<Result<List<PendingCorrectionItem>>>();
        final payrollC = Completer<Result<HrMonthlyTimesheetSummaryReport>>();

        when(() => opsRepo.getDailyTimekeeping('2026-12-03', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => dailyC.future);
        when(
          () => opsRepo.getStaffing(
            date: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => staffingC.future);
        when(
          () => opsRepo.getLeaveOverview(
            year: 2026,
            date: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => leaveOvC.future);
        when(() => opsRepo.getLeaveRequests(year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => leaveReqC.future);
        when(() => opsRepo.getPendingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => corrC.future);
        when(() => opsRepo.getMonthlyTimesheetReport(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => payrollC.future);

        final bloc = HrTodayOpsBloc(opsRepo, clock: () => DateTime(2026, 12, 3, 8));
        bloc.add(const HrTodayOpsStarted());
        await Future<void>.delayed(Duration.zero);

        await bloc.close();

        dailyC.complete(const Result.success(DailyTimekeepingReport(date: '2026-12-03')));
        staffingC.complete(const Result.success(_emptyStaffing));
        leaveOvC.complete(const Result.success(_emptyLeaveOverview));
        leaveReqC.complete(const Result.success([]));
        corrC.complete(const Result.success([]));
        payrollC.complete(const Result.success(HrMonthlyTimesheetSummaryReport(month: 12, year: 2026)));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
    });

    test('HrTimetableBloc đóng giữa chừng và bị thay thế bởi restartable() không ném StateError', () async {
      final uncaught = <Object>[];
      late HrTimetableBloc bloc;
      await runZonedGuarded(() async {
        final slowFirst = Completer<Result<HrTimetableReport>>();
        final fastSecond = Completer<Result<HrTimetableReport>>();

        when(
          () => drillRepo.getStaffingTimetable(
            startDate: '2026-12-03',
            days: 7,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => slowFirst.future);
        when(
          () => drillRepo.getStaffingTimetable(
            startDate: '2026-12-10',
            days: 7,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => fastSecond.future);

        bloc = HrTimetableBloc(drillRepo, initialStartDate: DateTime(2026, 12, 3));
        bloc.add(HrTimetableStarted(startDate: DateTime(2026, 12, 3)));
        await Future<void>.delayed(Duration.zero);

        // Sự kiện cùng kiểu HrTimetableStarted thay thế sự kiện trước đó qua restartable()
        bloc.add(HrTimetableStarted(startDate: DateTime(2026, 12, 10)));
        await Future<void>.delayed(Duration.zero);

        fastSecond.complete(
          const Result.success(
            HrTimetableReport(
              startDate: '2026-12-10',
              daysCount: 7,
              dates: ['2026-12-10'],
              days: [HrTimetableDay(date: '2026-12-10', weekday: 4, shortages: 0)],
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        // Yêu cầu cũ hoàn thành trễ sau khi bị restartable() thay thế
        slowFirst.complete(
          const Result.success(
            HrTimetableReport(
              startDate: '2026-12-03',
              daysCount: 7,
              dates: ['2026-12-03'],
              days: [HrTimetableDay(date: '2026-12-03', weekday: 4, shortages: 2)],
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.selectedDateKey, '2026-12-10');

      // Tiếp tục kiểm tra đóng giữa chừng khi đang tải lại
      await runZonedGuarded(() async {
        final refreshC = Completer<Result<HrTimetableReport>>();
        when(
          () => drillRepo.getStaffingTimetable(
            startDate: '2026-12-10',
            days: 7,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => refreshC.future);
        bloc.add(const HrTimetableRefreshed());
        await Future<void>.delayed(Duration.zero);
        await bloc.close();

        refreshC.complete(const Result.success(HrTimetableReport(startDate: '2026-12-10', daysCount: 7)));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
    });

    test('HrAuditDetailBloc & HrQuickActionBloc đóng giữa chừng khi sheet thoát sớm hoàn tất sạch', () async {
      final uncaught = <Object>[];
      await runZonedGuarded(() async {
        final detailC = Completer<Result<HrAuditDetail>>();
        final historyC = Completer<Result<HrAuditPage>>();
        final empC = Completer<Result<HrEmployee>>();
        final empHistC = Completer<Result<List<EmployeeHistoryEntry>>>();

        when(() => drillRepo.getAuditDetail(source: 'security', id: 'au-1')).thenAnswer((_) => detailC.future);
        when(() => opsRepo.getAuditLogs(category: any(named: 'category'), page: 1)).thenAnswer((_) => historyC.future);
        when(() => drillRepo.getEmployeeById('emp-1')).thenAnswer((_) => empC.future);
        when(() => opsRepo.getEmployeeHistory('emp-1')).thenAnswer((_) => empHistC.future);

        final auditBloc = HrAuditDetailBloc(drillRepo, opsRepo);
        final quickBloc = HrQuickActionBloc(opsRepo, drillRepo);

        auditBloc
          ..add(const HrAuditDetailRequested(source: 'security', id: 'au-1'))
          ..add(const HrAuditHistoryRequested());
        quickBloc.add(const HrQuickEmployeeProfileRequested('emp-1'));
        await Future<void>.delayed(Duration.zero);

        await auditBloc.close();
        await quickBloc.close();

        detailC.complete(
          const Result.success(
            HrAuditDetail(
              id: 'au-1',
              source: 'security',
              category: 'leave',
              operation: 'change',
              action: 'EMPLOYEE_LEAVE_APPROVED',
              actorName: 'HT',
              actorRole: 'principal',
            ),
          ),
        );
        historyC.complete(const Result.success(HrAuditPage(total: 0, page: 1, pageSize: 20, rows: [])));
        empC.complete(
          const Result.success(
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
        empHistC.complete(const Result.success([]));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
    });

    test('HrAttendanceBloc, HrDirectoryBloc, HrPayrollCommsBloc & HrStaffingBloc đóng giữa chừng an toàn', () async {
      final uncaught = <Object>[];
      await runZonedGuarded(() async {
        final dailyC = Completer<Result<DailyTimekeepingReport>>();
        final corrC = Completer<Result<List<PendingCorrectionItem>>>();
        final liveC = Completer<Result<List<LiveScanEvent>>>();
        final leaveOvC = Completer<Result<LeaveOverviewReport>>();
        final leaveReqC = Completer<Result<List<HrLeaveRequestItem>>>();
        final bioC = Completer<Result<BiometricOverview>>();
        final devC = Completer<Result<List<BiometricDevice>>>();
        final unmappedC = Completer<Result<List<UnmappedScanEvent>>>();
        final empC = Completer<Result<List<HrEmployee>>>();
        final deptC = Completer<Result<List<HrDepartment>>>();
        final accC = Completer<Result<List<InternalAccount>>>();
        final payrollC = Completer<Result<HrMonthlyTimesheetSummaryReport>>();
        final internalC = Completer<Result<HrInternalOverview>>();
        final optsC = Completer<Result<List<HrAuditCategoryOption>>>();
        final auditC = Completer<Result<HrAuditPage>>();
        final staffingC = Completer<Result<StaffingOverview>>();
        final classC = Completer<Result<List<ClassroomOption>>>();
        final candC = Completer<Result<List<TeacherCandidate>>>();
        final stuC = Completer<Result<List<HrStudentItem>>>();

        when(() => opsRepo.getDailyTimekeeping(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => dailyC.future);
        when(() => opsRepo.getPendingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => corrC.future);
        when(() => opsRepo.getLiveScanEvents(cancellation: any(named: 'cancellation'))).thenAnswer((_) => liveC.future);
        when(
          () => opsRepo.getLeaveOverview(
            year: any(named: 'year'),
            date: any(named: 'date'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => leaveOvC.future);
        when(
          () => opsRepo.getLeaveRequests(
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => leaveReqC.future);
        when(() => opsRepo.getBiometricOverview(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => bioC.future);
        when(() => opsRepo.getBiometricDevices(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => devC.future);
        when(() => opsRepo.getUnmappedEvents(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => unmappedC.future);
        when(
          () => opsRepo.getEmployees(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => empC.future);
        when(() => opsRepo.getDepartments(cancellation: any(named: 'cancellation'))).thenAnswer((_) => deptC.future);
        when(() => opsRepo.getInternalAccounts(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => accC.future);
        when(
          () => opsRepo.getMonthlyTimesheetReport(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => payrollC.future);
        when(() => opsRepo.getInternalOverview(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => internalC.future);
        when(() => opsRepo.getAuditOptions(cancellation: any(named: 'cancellation'))).thenAnswer((_) => optsC.future);
        when(
          () => opsRepo.getAuditLogs(
            category: any(named: 'category'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => auditC.future);
        when(
          () => opsRepo.getStaffing(
            date: any(named: 'date'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => staffingC.future);
        when(() => opsRepo.getClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer((_) => classC.future);
        when(() => opsRepo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) => candC.future);
        when(
          () => opsRepo.searchStudents(
            search: any(named: 'search'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => stuC.future);

        final attBloc = HrAttendanceBloc(opsRepo, initialDate: DateTime(2026, 12, 3));
        final dirBloc = HrDirectoryBloc(opsRepo);
        final payrollBloc = HrPayrollCommsBloc(opsRepo, initialMonth: const HrPayrollMonth(year: 2026, month: 12));
        final staffingBloc = HrStaffingBloc(opsRepo, initialDate: DateTime(2026, 12, 3));

        attBloc.add(const HrAttendanceStarted());
        dirBloc.add(const HrDirectoryStarted());
        payrollBloc.add(const HrPayrollCommsStarted());
        staffingBloc.add(const HrStaffingStarted());
        await Future<void>.delayed(Duration.zero);

        await attBloc.close();
        await dirBloc.close();
        await payrollBloc.close();
        await staffingBloc.close();

        dailyC.complete(const Result.success(DailyTimekeepingReport(date: '2026-12-03')));
        corrC.complete(const Result.success([]));
        liveC.complete(const Result.success([]));
        leaveOvC.complete(const Result.success(_emptyLeaveOverview));
        leaveReqC.complete(const Result.success([]));
        bioC.complete(const Result.success(_emptyBiometric));
        devC.complete(const Result.success([]));
        unmappedC.complete(const Result.success([]));
        empC.complete(const Result.success([]));
        deptC.complete(const Result.success([]));
        accC.complete(const Result.success([]));
        payrollC.complete(const Result.success(HrMonthlyTimesheetSummaryReport(month: 12, year: 2026)));
        internalC.complete(const Result.success(HrInternalOverview()));
        optsC.complete(const Result.success([]));
        auditC.complete(const Result.success(HrAuditPage(total: 0, page: 1, pageSize: 20, rows: [])));
        staffingC.complete(const Result.success(_emptyStaffing));
        classC.complete(const Result.success([]));
        candC.complete(const Result.success([]));
        stuC.complete(const Result.success([]));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
    });
  });

  group('UX-03 HrStatusDisplay localization safeguards', () {
    test('dịch mã biến động hồ sơ, nguồn kiểm toán, đối tượng máy chấm công và fallback an toàn', () {
      expect(HrStatusDisplay.employeeHistoryAction('EMPLOYEE_CREATED'), (
        'Khởi tạo hồ sơ',
        'Tạo mới',
        StatusTone.success,
      ));
      expect(HrStatusDisplay.employeeHistoryAction('EMPLOYEE_UPDATED'), (
        'Cập nhật hồ sơ',
        'Cập nhật',
        StatusTone.info,
      ));
      expect(HrStatusDisplay.employeeHistoryAction('EMPLOYEE_RESIGNED'), (
        'Đánh dấu nghỉ việc',
        'Nghỉ việc',
        StatusTone.warning,
      ));
      expect(HrStatusDisplay.auditSourceLabel('security'), 'Bảo mật & phân quyền');
      expect(HrStatusDisplay.auditSourceLabel('payroll'), 'Bảng lương');
      expect(HrStatusDisplay.biometricSubjectLabel('EMPLOYEE'), 'Nhân sự');
      expect(HrStatusDisplay.biometricSubjectLabel('STUDENT'), 'Học sinh');
      expect(HrStatusDisplay.employeeStatus('unknown_code'), ('Không xác định', StatusTone.neutral));
      expect(HrStatusDisplay.accountStatus('unknown_code'), ('Không xác định', StatusTone.neutral));
    });
  });
}
