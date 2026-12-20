import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_directory_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_today_ops_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/pages/hr_home_page.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_daily_attendance_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_home_triage_card.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_leave_overview_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_payroll_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_shared_widgets.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockDirectoryBloc extends MockBloc<HrDirectoryEvent, HrDirectoryState> implements HrDirectoryBloc {}

class _MockTodayOpsBloc extends MockBloc<HrTodayOpsEvent, HrTodayOpsState> implements HrTodayOpsBloc {}

class _MockPayrollCommsBloc extends MockBloc<HrPayrollCommsEvent, HrPayrollCommsState> implements HrPayrollCommsBloc {}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: child,
  );
}

void main() {
  late _MockDirectoryBloc dirBloc;
  late _MockPayrollCommsBloc payrollBloc;

  setUpAll(() {
    registerFallbackValue(const HrDirectoryPrivacyToggled());
    registerFallbackValue(const HrDirectorySearchChanged('', resetFilters: true));
    registerFallbackValue(const HrPayrollSalaryRevealToggled());
  });

  setUp(() {
    dirBloc = _MockDirectoryBloc();
    payrollBloc = _MockPayrollCommsBloc();
  });

  testWidgets('HrHomeView (HR03) ẩn hoàn toàn CCCD/STK/lương khỏi thẻ danh sách và che SĐT/Email bằng PrivacyMask', (
    tester,
  ) async {
    const teacher = HrEmployee(
      id: 'emp-1',
      employeeCode: 'GV01',
      fullName: 'Cô Hồng Nhung',
      position: 'teacher',
      payrollRole: 'teacher',
      status: 'active',
      phone: '0901234567',
      email: 'nhung@hoanang.vn',
      idCard: '079095001234',
      bankName: 'VCB',
      bankAccountNumber: '007100999888',
      baseSalary: 9500000,
    );
    const principal = HrEmployee(
      id: 'emp-ht',
      employeeCode: 'HT01',
      fullName: 'Cô Hiệu Trưởng',
      position: 'principal',
      payrollRole: 'principal',
      status: 'active',
      linkedRole: 'principal',
    );

    when(() => dirBloc.state).thenReturn(
      const HrDirectoryState(status: LoadStatus.success, privacyRevealed: false, employees: [teacher, principal]),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrDirectoryBloc>.value(
          value: dirBloc,
          child: const HrHomeView(currentUserIdOverride: 'u-hr'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // SĐT & Email công việc được che bằng PrivacyMask
    expect(find.text('090****567'), findsOneWidget);
    expect(find.text('nh***@hoanang.vn'), findsOneWidget);
    // HR03 Privacy Fix: CCCD, Ngân hàng/STK và Lương cơ bản bị gỡ khỏi thẻ danh sách vận hành
    expect(find.text('CCCD'), findsNothing);
    expect(find.text('Ngân hàng'), findsNothing);
    expect(find.text('Lương cơ bản'), findsNothing);
    expect(find.text('********1234'), findsNothing);
    expect(find.text('0901234567'), findsNothing);
    expect(find.text('079095001234'), findsNothing);

    // Chạm vào thẻ mở hồ sơ điều hành an toàn (HR03) — không lộ CCCD/ngân hàng/lương
    await tester.scrollUntilVisible(find.text('Cô Hồng Nhung'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Cô Hồng Nhung'));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin công tác'), findsOneWidget);
    expect(find.text('Chế độ bảo vệ quyền riêng tư'), findsOneWidget);
    expect(find.text('079095001234'), findsNothing);
    expect(find.text('007100999888'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Nút Hiện thông tin nhạy cảm gửi sự kiện toggle
    await tester.scrollUntilVisible(
      find.text('Hiện thông tin nhạy cảm'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Hiện thông tin nhạy cảm'));
    verify(() => dirBloc.add(const HrDirectoryPrivacyToggled())).called(1);

    // Hồ sơ Hiệu trưởng có thông báo giới hạn phân quyền HR
    await tester.scrollUntilVisible(find.text('Cô Hiệu Trưởng'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('HR không có quyền thay đổi hồ sơ Hiệu trưởng'), findsOneWidget);

    // Biểu đồ cơ cấu nhân sự mặc định đóng gọn, bấm 1 chạm mở rộng đầy đủ
    final hrAnalytics = find.byKey(const ValueKey('hr_analytics_collapsible'));
    await tester.scrollUntilVisible(hrAnalytics, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(hrAnalytics);
    await tester.pumpAndSettle();
    await tester.tap(hrAnalytics);
    await tester.pumpAndSettle();
    expect(find.text('Phân bổ nhân sự theo khối'), findsOneWidget);
  });

  testWidgets('HrHomeView hiện SĐT/Email khi privacyRevealed=true nhưng vẫn không lộ CCCD/STK/lương trên danh sách', (
    tester,
  ) async {
    const teacher = HrEmployee(
      id: 'emp-1',
      employeeCode: 'GV01',
      fullName: 'Cô Hồng Nhung',
      position: 'teacher',
      payrollRole: 'teacher',
      status: 'active',
      phone: '0901234567',
      email: 'nhung@hoanang.vn',
      idCard: '079095001234',
      bankName: 'VCB',
      bankAccountNumber: '007100999888',
      baseSalary: 9500000,
    );
    when(() => dirBloc.state)
        .thenReturn(const HrDirectoryState(status: LoadStatus.success, privacyRevealed: true, employees: [teacher]));

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrDirectoryBloc>.value(
          value: dirBloc,
          child: const HrHomeView(currentUserIdOverride: 'u-hr'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0901234567'), findsOneWidget);
    expect(find.text('nhung@hoanang.vn'), findsOneWidget);
    expect(find.text('079095001234'), findsNothing);
    expect(find.text('007100999888'), findsNothing);
    expect(find.text('Ẩn thông tin nhạy cảm'), findsOneWidget);
  });

  testWidgets(
    'HrHomeView (HR01) hiển thị ảnh chụp vận hành ngày, phân biệt Chưa có dữ liệu công và cảnh báo tải thiếu',
    (tester) async {
      final opsBloc = _MockTodayOpsBloc();
      when(() => dirBloc.state).thenReturn(
        const HrDirectoryState(
          status: LoadStatus.success,
          employees: [
            HrEmployee(
              id: 'e1',
              employeeCode: 'GV01',
              fullName: 'Cô Lan',
              position: 'teacher',
              payrollRole: 'teacher',
              status: 'active',
            ),
            HrEmployee(
              id: 'e2',
              employeeCode: 'GV02',
              fullName: 'Cô Mai',
              position: 'teacher',
              payrollRole: 'teacher',
              status: 'active',
            ),
          ],
        ),
      );
      when(() => opsBloc.state).thenReturn(
        const HrTodayOpsState(
          status: LoadStatus.success,
          snapshot: HrTodayOpsSnapshot(
            dateKey: '2026-12-03',
            payrollMonth: HrPayrollMonth(year: 2026, month: 12),
            attendanceLoaded: true,
            checkedInCount: 1,
            totalAttendanceRows: 2,
            staffingLoaded: true,
            staffingOverview: StaffingOverview(
              date: '2026-12-03',
              totalClassrooms: 4,
              missingTeacherTotal: 1,
              uncoveredShifts: 1,
              activeReplacements: 0,
            ),
            leaveLoaded: true,
            approvedLeaveTodayCount: 0,
            pendingLeaveCount: 2,
            correctionsLoaded: true,
            pendingCorrectionsCount: 1,
            payrollLoaded: false,
            partialFailureLabels: ['Bảng lương tháng'],
          ),
        ),
      );

      await tester.pumpWidget(
        _wrap(
          MultiBlocProvider(
            providers: [
              BlocProvider<HrDirectoryBloc>.value(value: dirBloc),
              BlocProvider<HrTodayOpsBloc>.value(value: opsBloc),
            ],
            child: const HrHomeView(currentUserIdOverride: 'u-hr'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đã chấm công'), findsOneWidget);
      expect(find.text('Nghỉ phép'), findsOneWidget);
      expect(find.text('Chưa có dữ liệu công'), findsOneWidget);
      expect(find.text('Vắng mặt'), findsNothing);
      expect(find.text('Một phần dữ liệu hôm nay chưa tải được'), findsOneWidget);
      expect(find.textContaining('Bảng lương tháng'), findsWidgets);
      expect(find.textContaining('Chờ Hiệu trưởng duyệt: 2 đơn nghỉ · 1 bù công'), findsOneWidget);
      expect(find.text('Lịch làm việc 7 ngày'), findsOneWidget);
      expect(find.text('Phê duyệt'), findsNothing);
      expect(find.text('Từ chối'), findsNothing);
    },
  );

  testWidgets('HrPayrollTab hiển thị Bảng chấm công tháng và KHÔNG hiển thị tiền lương hay nút lập/duyệt/chi lương', (
    tester,
  ) async {
    const tsRow = HrMonthlyTimesheetRow(
      employeeId: 'e1',
      employeeCode: 'GV01',
      fullName: 'Cô Hồng Nhung',
      departmentName: 'Chuyên môn',
      position: 'teacher',
      actualPresentDays: 25,
      paidLeaveDays: 1,
      totalCong: 26,
      workCong: 25,
      normalHours: 200,
      overtimeHours: 4,
      lateCount: 1,
      totalLateMinutes: 10,
      missingCheckoutCount: 0,
    );
    const state = HrPayrollCommsState(
      month: HrPayrollMonth(year: 2026, month: 12),
      status: LoadStatus.success,
      monthlyTimesheetReport: HrMonthlyTimesheetSummaryReport(
        month: 12,
        year: 2026,
        standardWorkDays: 26,
        totalEmployees: 1,
        activeWorkers: 1,
        totalCong: 26,
        totalAlerts: 1,
        rows: [tsRow],
      ),
    );
    when(() => payrollBloc.state).thenReturn(state);

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrPayrollCommsBloc>.value(
          value: payrollBloc,
          child: const Scaffold(
            body: SingleChildScrollView(child: HrPayrollTab(state: state)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tách quyền Bảng công & Lương'), findsOneWidget);
    expect(find.textContaining('Cô Hồng Nhung'), findsOneWidget);
    expect(find.textContaining('Muộn 1 lần (10p)'), findsOneWidget);
    // Phân tách vai trò (7bdc44cd): HR không có trường lương, không có nút tạo/duyệt/đối soát/chi lương
    expect(find.text('Tạo bảng lương nháp'), findsNothing);
    expect(find.text('Xác nhận bảng lương'), findsNothing);
    expect(find.text('Xác nhận chi lương'), findsNothing);
    expect(find.text('Điều chỉnh lương'), findsNothing);
  });

  testWidgets('HrHomeView hiển thị thẻ Cần xử lý hôm nay trên bộ chuyển danh bạ và AppFilterEmptyState khi lọc rỗng', (
    tester,
  ) async {
    when(() => dirBloc.state)
        .thenReturn(const HrDirectoryState(status: LoadStatus.success, searchQuery: 'không khớp', employees: []));

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrDirectoryBloc>.value(
          value: dirBloc,
          child: const HrHomeView(currentUserIdOverride: 'u-hr'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cần xử lý hôm nay'), findsOneWidget);
    expect(find.text('Chấm công & đơn nghỉ'), findsOneWidget);
    expect(find.text('Phân công lớp'), findsOneWidget);

    final triageTop = tester.getTopLeft(find.byType(HrTodayTriageCard)).dy;
    final tabsTop = tester.getTopLeft(find.byType(HnSegmentedTabs<HrDirectorySegment>)).dy;
    expect(triageTop, lessThan(tabsTop));

    await tester.scrollUntilVisible(find.text('Xóa bộ lọc'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    await tester.tap(find.text('Xóa bộ lọc'));
    verify(() => dirBloc.add(const HrDirectorySearchChanged('', resetFilters: true))).called(1);
  });

  test('HrStatusDisplay dịch đầy đủ leaveStatus cancelled, payrollStatus đồng bộ và adjustmentTypeLabel', () {
    expect(HrStatusDisplay.leaveStatus('cancelled'), ('Đã hủy', StatusTone.neutral));
    expect(HrStatusDisplay.payrollStatus('draft').$1, 'Bản nháp');
    expect(HrStatusDisplay.payrollStatus('reviewed').$1, 'Đã đối soát');
    expect(HrStatusDisplay.payrollStatus('confirmed').$1, 'Đã xác nhận');
    expect(HrStatusDisplay.payrollStatus('paid').$1, 'Đã chi trả');
    expect(HrStatusDisplay.adjustmentTypeLabel('MISSING_CHECK_IN'), 'Thiếu giờ vào');
    expect(HrStatusDisplay.adjustmentTypeLabel('MISSING_CHECK_OUT'), 'Thiếu giờ ra');
    expect(HrStatusDisplay.adjustmentTypeLabel('LATE_CHECK_IN'), 'Đi muộn');
    expect(HrStatusDisplay.adjustmentTypeLabel('EARLY_CHECK_OUT'), 'Về sớm');
    expect(HrStatusDisplay.adjustmentTypeLabel('MANUAL_ADJUSTMENT'), 'Điều chỉnh công');
  });

  testWidgets('HrLeaveOverviewTab & HrDailyAttendanceTab ở chế độ chỉ xem — không có nút Phê duyệt / Từ chối', (
    tester,
  ) async {
    final attState = HrAttendanceState(
      date: DateTime(2026, 12, 3),
      status: LoadStatus.success,
      pendingCorrections: const [
        PendingCorrectionItem(
          id: 'corr-1',
          employeeName: 'Cô Lan',
          workDate: null,
          adjustmentType: 'MISSING_CHECK_IN',
          requestedTime: '07:15',
          reason: 'Quên quẹt mặt',
          status: 'PENDING',
        ),
      ],
      leaveOverview: const LeaveOverviewReport(
        year: 2026,
        date: '2026-12-03',
        missingTeacherTotal: 0,
        employees: [
          EmployeeLeaveSummary(
            employeeId: 'e1',
            employeeCode: 'GV01',
            fullName: 'Cô Lan',
            payrollRole: 'teacher',
            approvedDays: 2,
            pendingDays: 1,
          ),
        ],
      ),
      leaveRequests: const [
        HrLeaveRequestItem(
          id: 'lr-1',
          employeeId: 'e1',
          employeeCode: 'GV01',
          employeeName: 'Cô Lan',
          leaveType: 'annual',
          totalDays: 1,
          reason: 'Việc gia đình',
          status: 'pending',
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                HrDailyAttendanceTab(state: attState),
                HrLeaveOverviewTab(state: attState),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hiệu trưởng phê duyệt đơn nghỉ phép'), findsOneWidget);
    expect(find.textContaining('Thiếu giờ vào'), findsOneWidget);
    expect(find.textContaining('MISSING_CHECK_IN'), findsNothing);
    expect(find.text('Duyệt 2 ngày · Chờ 1 ngày'), findsOneWidget);
    expect(find.textContaining('2d'), findsNothing);
    expect(find.byType(AppSearchBar), findsNWidgets(2));
    expect(find.text('Duyệt'), findsNothing);
    expect(find.text('Từ chối'), findsNothing);
    expect(find.text('Phê duyệt'), findsNothing);

    // Lọc tìm kiếm client-side không khớp hiển thị AppFilterEmptyState ("Xóa bộ lọc")
    await tester.enterText(find.byType(AppSearchBar).first, 'zzzz-khong-co');
    await tester.pumpAndSettle();
    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    expect(find.text('Xóa bộ lọc'), findsOneWidget);
  });
}
