import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_dashboard_entities.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_home_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/approval_finance_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_dashboard_sections.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockDashboardBloc extends MockBloc<PrincipalDashboardEvent, PrincipalDashboardState>
    implements PrincipalDashboardBloc {}

ExecutiveSummary _summaryFor({required bool isVp}) => ExecutiveSummary(
  workspaceMode: isVp ? 'vice_principal' : 'principal',
  selectedMonth: '2026-12',
  today: '2026-12-03',
  actorName: isVp ? 'Cô Hương' : 'Cô Thảo',
  actorPositionLabel: isVp ? 'Phó Hiệu trưởng' : 'Hiệu trưởng',
  campus: 'Cơ sở chính',
  students: const StudentAttendanceOverview(
    totalEnrolled: 120,
    totalClassrooms: 6,
    totalCapacity: 150,
    occupancyRate: 80,
    attendedToday: 112,
    presentToday: 110,
    lateToday: 2,
    excusedAbsentToday: 5,
    unexcusedAbsentToday: 3,
    notCheckedInToday: 0,
    pickedUpToday: 12,
    atSchoolWaitingPickup: 100,
    todayAttendanceRate: 93,
    classesCompletedAttendance: 6,
    classesWithDailyCare: 5,
  ),
  hr: HrPayrollOverview(
    totalStaff: 24,
    activeStaffCount: 22,
    checkedInStaffToday: 21,
    lateStaffToday: 0,
    shortageClassCount: 0,
    missingTeacherTotal: 0,
    pendingLeaveCount: 2,
    payrollTotalNet: isVp ? null : 185000000,
    payrollPendingCount: isVp ? null : 3,
    payrollPendingAmount: isVp ? null : 28000000,
  ),
  finance: isVp
      ? null
      : const FinanceOverview(
          month: '2026-12',
          period: '12-2026',
          totalBilled: 450000000,
          totalCollected: 380000000,
          totalRemaining: 70000000,
          overdueDebt: 12000000,
          collectionRate: 84,
          tuitionIncome: 380000000,
          totalOutflow: 210000000,
          netCashflow: 170000000,
        ),
  boarding: const BoardingOverview(
    activeMenuName: 'Thực đơn Tuần 49',
    hasApprovedMenuToday: true,
    plannedMealsToday: 112,
    cookedMealsToday: 112,
    deliveredMealsToday: 112,
    receivedMealsToday: 112,
    mealDiscrepanciesCount: 0,
    storedSamplesCount: 4,
    heldInspectionsCount: 0,
    isSample24hComplete: true,
    allergyStudentCount: 3,
    nearExpiryCount: 0,
  ),
);

Widget _pumpApp({required AuthBloc authBloc, required PrincipalDashboardBloc dashBloc}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: authBloc),
      BlocProvider<PrincipalDashboardBloc>.value(value: dashBloc),
    ],
    child: const PrincipalHomeView(),
  ),
);

void main() {
  for (final vp in [false, true]) {
    testWidgets('Hàng đợi khớp tổng dự phòng nhân sự, phó hiệu trưởng = $vp', (tester) async {
      final auth = _MockAuthBloc();
      final dashboard = _MockDashboardBloc();
      when(() => auth.state).thenReturn(const AuthState());
      when(() => dashboard.state).thenReturn(
        PrincipalDashboardState(
          status: LoadStatus.success,
          summary: _summaryFor(isVp: vp),
        ),
      );
      await tester.pumpWidget(_pumpApp(authBloc: auth, dashBloc: dashboard));
      await tester.pumpAndSettle();
      expect(find.text('Hiện không có hồ sơ tồn đọng cần phê duyệt.'), findsNothing);
      expect(find.text('Đơn nghỉ phép nhân sự'), findsOneWidget);
      expect(find.text('Bảng lương chờ duyệt'), vp ? findsNothing : findsOneWidget);
      expect(find.text('2 hồ sơ'), findsOneWidget);
      expect(find.text('3 hồ sơ'), vp ? findsNothing : findsOneWidget);
      expect(find.text('93%'), findsOneWidget);
      expect(find.text('Chờ đón'), findsOneWidget);
    });
  }

  testWidgets('PrincipalHomeView shows executive finance KPIs and active emergency banner for Principal', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    final dashBloc = _MockDashboardBloc();

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(
            id: 'p1',
            username: 'principal',
            role: UserRole.principal,
            rawRole: 'principal',
            fullName: 'Cô Thảo',
            position: 'principal',
          ),
          tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
        ),
      ),
    );
    when(() => dashBloc.state).thenReturn(
      PrincipalDashboardState(
        status: LoadStatus.success,
        month: '2026-12',
        summary: _summaryFor(isVp: false),
        activeEmergency: const EmergencyModeInfo(
          id: 'em-1',
          level: 'security',
          title: 'Kiểm soát cổng chính',
          instructions: 'Đóng cổng phụ và kiểm tra thẻ đón.',
          status: 'active',
          activatedByName: 'Bảo vệ Sơn',
        ),
      ),
    );

    await tester.pumpWidget(_pumpApp(authBloc: authBloc, dashBloc: dashBloc));
    await tester.pump();

    expect(find.text('Tổng quan điều hành'), findsOneWidget);
    expect(find.textContaining('KHẨN CẤP: Kiểm soát cổng chính'), findsOneWidget);
    expect(find.text('Kết thúc khẩn cấp'), findsOneWidget);

    // Fast-First Mobile: KPI chuyên sâu mặc định đóng gọn, nằm DƯỚI Hàng đợi cần xử lý và mở rộng 1 chạm
    expect(find.byType(ExecutiveKpiOverviewSection), findsNothing);
    final kpiCollapsible = find.byKey(const ValueKey('principal_kpi_collapsible'));
    final approvalsTop = tester.getTopLeft(find.byType(PrincipalApprovalsAndAlertsSection)).dy;
    final collapsibleTop = tester.getTopLeft(kpiCollapsible).dy;
    expect(approvalsTop, lessThan(collapsibleTop));

    await tester.ensureVisible(kpiCollapsible);
    await tester.pumpAndSettle();
    await tester.tap(kpiCollapsible);
    await tester.pumpAndSettle();

    expect(find.byType(ExecutiveKpiOverviewSection), findsOneWidget);
    expect(find.text('Tài chính & Quỹ lương'), findsOneWidget);
    expect(find.text('Thu học phí tháng'), findsOneWidget);
    expect(find.text('Quỹ lương thực lĩnh'), findsOneWidget);
  });

  testWidgets('PrincipalHomeView shows Vice Principal banner and hides executive finance/payroll KPIs', (tester) async {
    final authBloc = _MockAuthBloc();
    final dashBloc = _MockDashboardBloc();

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(
            id: 'vp1',
            username: 'vice_principal',
            role: UserRole.principal,
            rawRole: 'principal',
            fullName: 'Cô Hương',
            position: 'vice_principal',
          ),
          tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
        ),
      ),
    );
    when(() => dashBloc.state).thenReturn(
      PrincipalDashboardState(status: LoadStatus.success, month: '2026-12', summary: _summaryFor(isVp: true)),
    );

    await tester.pumpWidget(_pumpApp(authBloc: authBloc, dashBloc: dashBloc));
    await tester.pump();

    expect(find.text('Không gian Phó Hiệu trưởng — Chuyên môn & Bán trú'), findsOneWidget);
    // Mặc định thu gọn trên Mobile, bấm 1 chạm mở rộng KPI chuyên môn nhưng vẫn ẩn KPI tài chính/lương
    final kpiCollapsible = find.byKey(const ValueKey('principal_kpi_collapsible'));
    await tester.ensureVisible(kpiCollapsible);
    await tester.pumpAndSettle();
    await tester.tap(kpiCollapsible);
    await tester.pumpAndSettle();

    expect(find.text('Chuyên môn, Chăm sóc & Bán trú'), findsOneWidget);
    expect(find.text('Sĩ số đi học hôm nay'), findsOneWidget);
    expect(find.text('Bán trú & Mẫu 24h'), findsOneWidget);
    // Phải ẩn hoàn toàn KPI tài chính / quỹ lương của Hiệu trưởng
    expect(find.text('Tài chính & Quỹ lương'), findsNothing);
    expect(find.text('Thu học phí tháng'), findsNothing);
    expect(find.text('Quỹ lương thực lĩnh'), findsNothing);
  });

  testWidgets('ApprovalFinanceSection che lương thực lĩnh mặc định (PrivacyMask) và chỉ hiện khi bấm Hiện lương', (
    tester,
  ) async {
    const payroll = PayrollApprovalItem(
      id: 'pr-1',
      employeeCode: 'GV-01',
      employeeName: 'Nguyễn Thị Lan',
      departmentName: 'Khối Mầm',
      payrollRole: 'teacher',
      month: 12,
      year: 2026,
      grossSalary: 14000000,
      netSalary: 12500000,
      status: 'reviewed',
      employeeUserId: 'u-lan',
      actualWorkDays: 24,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ApprovalFinanceSection(
              month: '2026-12',
              currentUserId: 'p1',
              currentEmployeeCode: 'HT-01',
              busy: false,
              payrolls: const [payroll],
              operatingExpenses: const [],
              refunds: const [],
              onMonthChanged: (_) {},
              onTogglePeriod: (_) {},
              onConfirmPayroll: (_) {},
              onReopenPayroll: (_) {},
              onReviewExpense: (_, _) {},
              onReviewRefund: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hiện lương'), findsOneWidget);
    expect(find.textContaining('12.500.000'), findsNothing);

    await tester.tap(find.text('Hiện lương'));
    await tester.pumpAndSettle();

    expect(find.text('Ẩn lương'), findsOneWidget);
    expect(find.textContaining('12.500.000'), findsOneWidget);
  });

  testWidgets('PR01 never renders green empty alerts when alertsFailure != null and surfaces summaryFailure Retry', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    final dashBloc = _MockDashboardBloc();

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(
            id: 'p1',
            username: 'principal',
            role: UserRole.principal,
            rawRole: 'principal',
            fullName: 'Cô Thảo',
            position: 'principal',
          ),
          tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
        ),
      ),
    );
    when(() => dashBloc.state).thenReturn(
      const PrincipalDashboardState(
        status: LoadStatus.success,
        month: '2026-12',
        workCounts: PrincipalWorkCounts(leave: 1),
        summaryFailure: NetworkFailure(message: 'Không kết nối được máy chủ KPI'),
        alertsFailure: ServerFailure(message: 'Dịch vụ cảnh báo tạm gián đoạn'),
      ),
    );

    await tester.pumpWidget(_pumpApp(authBloc: authBloc, dashBloc: dashBloc));
    await tester.pump();

    expect(find.text('Chưa ghi nhận cảnh báo điều hành.'), findsNothing);
    expect(find.text('Không thể tải đầy đủ số liệu tổng quan'), findsOneWidget);
    expect(find.text('Không thể tải cảnh báo điều hành'), findsOneWidget);
    expect(find.text('Thử lại'), findsNWidgets(2));

    await tester.tap(find.text('Thử lại').first);
    verify(() => dashBloc.add(const PrincipalDashboardRefreshed())).called(1);
  });
}
