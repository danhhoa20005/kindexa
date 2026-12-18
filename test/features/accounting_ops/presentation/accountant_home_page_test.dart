import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_cashbook_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_expenses_payroll_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_home_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_overview_sections.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_shared_widgets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_status_helpers.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/payroll_tab.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockOverviewBloc extends MockBloc<AccountantOverviewEvent, AccountantOverviewState>
    implements AccountantOverviewBloc {}

class _MockTuitionBloc extends MockBloc<AccountantTuitionEvent, AccountantTuitionState>
    implements AccountantTuitionBloc {}

class _MockExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

class _MockCashbookBloc extends MockBloc<AccountantCashbookEvent, AccountantCashbookState>
    implements AccountantCashbookBloc {}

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
  late _MockOverviewBloc overviewBloc;

  setUpAll(() {
    registerFallbackValue(const AccountantOverviewStarted());
    registerFallbackValue(const AccountantTuitionRefreshed());
    registerFallbackValue(const AccountantTuitionRefreshed(clearFilters: true));
    registerFallbackValue(const AccountantExpensesRefreshed());
    registerFallbackValue(const AccountantCashbookRefreshed());
  });

  setUp(() async {
    await sl.reset();
    overviewBloc = _MockOverviewBloc();
    sl.registerFactory<AccountantOverviewBloc>(() => overviewBloc);
  });

  tearDown(() async => sl.reset());

  testWidgets('Tác vụ kế toán xuống hàng ở 320dp, chữ 200% và vẫn bấm được cả hai nút', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final actions = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(size: Size(320, 844), textScaler: TextScaler.linear(2)),
            child: SingleChildScrollView(
              child: AccountantTriageStrip(
                state: AccountantOverviewState(),
                onFindTuition: () => actions.add('tuition'),
                onOpenCommitments: () => actions.add('expenses'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final label in ['Find tuition', 'Expenses & Payroll']) {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(actions, ['tuition', 'expenses']);
  });

  testWidgets('AccountantHomePage hiển thị 4 KPI, tỷ lệ thu theo lớp, mua sắm và cảnh báo kỳ đã khóa', (tester) async {
    const month = AccountingMonth(year: 2026, month: 12);
    when(() => overviewBloc.state).thenReturn(
      AccountantOverviewState(
        month: month,
        status: LoadStatus.success,
        periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'closed', revision: 1),
        financeReport: const FinanceReportSummary(
          period: '12-2026',
          totalInvoices: 20,
          totalAmount: 80000000,
          totalPaid: 60000000,
          totalRemaining: 20000000,
          paidCount: 15,
          partialCount: 3,
          unpaidCount: 2,
          byClass: [
            ClassFinanceStat(
              classroomId: 'cls-1',
              className: 'Lớp Mầm 1',
              totalStudents: 20,
              totalAmount: 80000000,
              paidAmount: 60000000,
              paidCount: 15,
            ),
          ],
        ),
        procurement: const ProcurementOverview(
          period: '12-2026',
          pendingEstimate: 5000000,
          orderedCommitment: 12000000,
          requestCount: 2,
          orderCount: 3,
        ),
        accountingSummary: const AccountingSummaryReport(
          month: '2026-12',
          period: '12-2026',
          billed: 80000000,
          paidToDate: 60000000,
          remaining: 20000000,
          overdue: 5000000,
          payrollCount: 10,
          payrollTotalNet: 95000000,
          tuitionIncome: 60000000,
          tuitionRefundOutflow: 0,
          purchaseOutflow: 8000000,
          operatingOutflow: 4000000,
          payrollOutflow: 95000000,
          recordedNet: -47000000,
        ),
        lastUpdated: DateTime.utc(2026, 12, 3, 4),
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<AccountantOverviewBloc>.value(value: overviewBloc, child: const AccountantHomeView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tổng quan tài chính'), findsOneWidget);
    expect(find.text('Tháng 12/2026'), findsOneWidget);
    expect(find.text('Kỳ kế toán đã khóa'), findsNWidgets(2));
    expect(find.text('Cần xử lý'), findsOneWidget);
    expect(find.text('Tìm học phí'), findsOneWidget);
    expect(find.text('Tổng phải thu'), findsOneWidget);
    expect(find.text('Đã thu học phí'), findsOneWidget);
    expect(find.text('Công nợ còn lại'), findsOneWidget);
    expect(find.text('Tổng chi & Lương'), findsOneWidget);

    // Dải "Cần xử lý" phải hiển thị TRÊN lưới FinanceKpiGrid & Nhiệm vụ BGH truy cập 1 chạm từ TopBar
    final triageTop = tester.getTopLeft(find.byType(AccountantTriageStrip)).dy;
    final kpiTop = tester.getTopLeft(find.byType(FinanceKpiGrid)).dy;
    expect(triageTop, lessThan(kpiTop));
    expect(find.byTooltip('Nhiệm vụ Ban Giám hiệu'), findsOneWidget);

    // Biểu đồ & thu theo lớp mặc định thu gọn, mở rộng đầy đủ trong 1 chạm
    expect(find.text('Lớp Mầm 1'), findsNothing);
    final analyticsCollapsible = find.byKey(const ValueKey('accountant_analytics_collapsible'));
    await tester.scrollUntilVisible(analyticsCollapsible, 250);
    await tester.ensureVisible(analyticsCollapsible);
    await tester.pumpAndSettle();
    await tester.tap(analyticsCollapsible);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Lớp Mầm 1'), 250);
    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.textContaining('75%'), findsOneWidget);
  });

  testWidgets('PayrollTab che lương mặc định bằng PrivacyMask và KHÔNG hiển thị nút duyệt confirmed (Hiệu trưởng)', (
    tester,
  ) async {
    const reviewedPayroll = PayrollRecord(
      id: 'pr-rev',
      employeeId: 'e1',
      employeeCode: 'GV01',
      employeeName: 'Cô Hồng Nhung',
      month: 12,
      year: 2026,
      baseSalary: 10000000,
      standardWorkDays: 26,
      actualWorkDays: 26,
      paidLeaveDays: 0,
      unpaidLeaveDays: 0,
      overtimeMinutes: 0,
      overtimePay: 0,
      positionAllowance: 500000,
      lunchAllowance: 700000,
      otherAllowance: 0,
      insuranceDeduction: 1050000,
      advancePayment: 0,
      otherDeduction: 0,
      insuranceConfirmed: true,
      insuranceBasisNote: 'BHXH 10.5%',
      deductionShortfall: 0,
      grossSalary: 11200000,
      netSalary: 10150000,
      status: 'reviewed',
    );
    const confirmedPayroll = PayrollRecord(
      id: 'pr-conf',
      employeeId: 'e2',
      employeeCode: 'GV02',
      employeeName: 'Cô Lan Anh',
      month: 12,
      year: 2026,
      baseSalary: 10000000,
      standardWorkDays: 26,
      actualWorkDays: 26,
      paidLeaveDays: 0,
      unpaidLeaveDays: 0,
      overtimeMinutes: 0,
      overtimePay: 0,
      positionAllowance: 0,
      lunchAllowance: 700000,
      otherAllowance: 0,
      insuranceDeduction: 1050000,
      advancePayment: 0,
      otherDeduction: 0,
      insuranceConfirmed: true,
      insuranceBasisNote: 'BHXH 10.5%',
      deductionShortfall: 0,
      grossSalary: 10700000,
      netSalary: 9650000,
      status: 'confirmed',
    );

    final state = AccountantExpensesState(
      month: const AccountingMonth(year: 2026, month: 12),
      status: LoadStatus.success,
      salaryRevealed: false,
      periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'open'),
      payrollSummary: const PayrollMonthSummary(
        payrolls: [reviewedPayroll, confirmedPayroll],
        totalEmployees: 2,
        totalNet: 19800000,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SingleChildScrollView(
            child: PayrollTab(
              state: state,
              onToggleReveal: () {},
              onAutoHide: () {},
              onAdjustPayroll: (_) {},
              onMarkReviewed: (_) {},
              onMarkPaid: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Lương được che mặc định
    expect(find.text('***.***.*** ₫'), findsWidgets);
    expect(find.text('Hiện lương'), findsOneWidget);
    // Phiếu reviewed hiển thị nhãn đồng bộ "Đã đối soát", KHÔNG có nút xác nhận của Hiệu trưởng
    expect(find.text('Đã đối soát'), findsOneWidget);
    expect(find.text('Xác nhận bảng lương'), findsNothing);
    // Phiếu confirmed có nút chi lương của Kế toán
    expect(find.text('Xác nhận chi lương'), findsOneWidget);
  });

  test(
    'AccountingStatusHelpers.payrollStatus đồng bộ nhãn chuẩn Bản nháp / Đã đối soát / Đã xác nhận / Đã chi trả',
    () {
      expect(AccountingStatusHelpers.payrollStatus('draft').$1, 'Bản nháp');
      expect(AccountingStatusHelpers.payrollStatus('reviewed').$1, 'Đã đối soát');
      expect(AccountingStatusHelpers.payrollStatus('confirmed').$1, 'Đã xác nhận');
      expect(AccountingStatusHelpers.payrollStatus('paid').$1, 'Đã chi trả');
    },
  );

  testWidgets('AccountantTuitionView hiển thị AppUnknownWriteState bền vững và AppFilterEmptyState Xóa bộ lọc', (
    tester,
  ) async {
    final tuitionBloc = _MockTuitionBloc();
    when(() => tuitionBloc.state).thenReturn(
      AccountantTuitionState(
        month: const AccountingMonth(year: 2026, month: 12),
        status: LoadStatus.success,
        searchQuery: 'Không tồn tại',
        invoices: const [],
        submitStatus: SubmitStatus.failure,
        submitFailure: const TimeoutFailure(message: 'Hết thời gian chờ', isMutation: true),
        writeRecoveryFailure: const TimeoutFailure(message: 'Hết thời gian chờ', isMutation: true),
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<AccountantTuitionBloc>.value(value: tuitionBloc, child: const AccountantTuitionView())),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    expect(find.text('Tải lại trạng thái'), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => tuitionBloc.add(const AccountantTuitionRefreshed())).called(1);

    await tester.ensureVisible(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    await tester.tap(find.text('Xóa bộ lọc'));
    verify(() => tuitionBloc.add(const AccountantTuitionRefreshed(clearFilters: true))).called(1);
  });

  testWidgets('AccountantExpensesPayrollView & AccountantCashbookView hiển thị banner khôi phục bền vững', (
    tester,
  ) async {
    final expBloc = _MockExpensesBloc();
    when(() => expBloc.state).thenReturn(
      AccountantExpensesState(
        month: const AccountingMonth(year: 2026, month: 12),
        status: LoadStatus.success,
        writeRecoveryFailure: const ConflictFailure(message: 'Bảng lương đã thay đổi'),
      ),
    );
    await tester.pumpWidget(
      _wrap(BlocProvider<AccountantExpensesBloc>.value(value: expBloc, child: const AccountantExpensesPayrollView())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppConflictState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => expBloc.add(const AccountantExpensesRefreshed())).called(1);

    final cashBloc = _MockCashbookBloc();
    when(() => cashBloc.state).thenReturn(
      AccountantCashbookState(
        month: const AccountingMonth(year: 2026, month: 12),
        status: LoadStatus.success,
        writeRecoveryFailure: const NetworkFailure(message: 'Mất kết nối máy chủ'),
      ),
    );
    await tester.pumpWidget(
      _wrap(BlocProvider<AccountantCashbookBloc>.value(value: cashBloc, child: const AccountantCashbookView())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => cashBloc.add(const AccountantCashbookRefreshed())).called(1);
  });

  testWidgets('AC01 KHÔNG che lỗi thành 0 đ khi sub-request thất bại — hiện Chưa tải được và banner Thử lại', (
    tester,
  ) async {
    const month = AccountingMonth(year: 2026, month: 12);
    when(() => overviewBloc.state).thenReturn(
      AccountantOverviewState(
        month: month,
        status: LoadStatus.success,
        periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'open'),
        financeReportFailure: const NetworkFailure(message: 'Lỗi mạng báo cáo học phí'),
        summaryFailure: const NetworkFailure(message: 'Lỗi mạng tổng hợp'),
        debtFailure: const NetworkFailure(message: 'Lỗi mạng công nợ'),
        procurementFailure: const NetworkFailure(message: 'Lỗi mạng mua sắm'),
        payrollFailure: const NetworkFailure(message: 'Lỗi mạng lương'),
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<AccountantOverviewBloc>.value(value: overviewBloc, child: const AccountantHomeView())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Chưa tải được'), findsWidgets);
    expect(find.text('0 ₫'), findsNothing);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.text('Giao dịch cần xử lý'), findsOneWidget);
    expect(find.text('Cảnh báo tài chính'), findsOneWidget);
    expect(find.text('Báo cáo nhanh'), findsOneWidget);
    expect(find.text('Tra cứu học phí trẻ'), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    verify(() => overviewBloc.add(const AccountantOverviewRefreshed())).called(1);
  });
}
