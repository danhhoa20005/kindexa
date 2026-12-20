import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/accounting_ops/data/repositories/accounting_ops_repository_impl.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_detail_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_detail_repository.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_invoice_detail_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_pending_queue_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_quick_report_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_expenses_payroll_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_alerts_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_invoice_detail_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_pending_tx_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_quick_report_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_student_tuition_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_tx_detail_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_status_helpers.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/cashbook_audit_view.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/payroll_action_sheets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/reconciliation_history_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_bulk_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_receipt_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockAccountingOpsRepo extends Mock implements AccountingOpsRepository {}

class _MockAccountingDetailRepo extends Mock implements AccountingDetailRepository {}

const _dec2026 = AccountingMonth(year: 2026, month: 12);
const _jan2027 = AccountingMonth(year: 2027, month: 1);

const _openPeriod = AccountingPeriodInfo(
  month: '2026-12',
  status: 'open',
  revision: 2,
  sourceChanged: true,
  history: [
    PeriodHistoryItem(action: 'close', actorName: 'HT Lan', reason: 'Chốt kỳ cuối tháng', revision: 1),
    PeriodHistoryItem(action: 'reopen', actorName: 'HT Lan', reason: '', revision: 2),
  ],
);

const _closedPeriod = AccountingPeriodInfo(month: '2026-12', status: 'closed', revision: 3);

const _classA = FinanceClassroom(id: 'cls-a', name: 'Lớp Mầm 1');
const _classB = FinanceClassroom(id: 'cls-b', name: 'Lớp Chồi 2');

final _overdueInvoice = AccountantInvoice(
  id: 'inv-overdue',
  studentId: 'stu-1',
  studentName: 'Bé Trần Minh Khôi',
  classroomId: 'cls-a',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 200000,
  extraFee: 150000,
  additionalItems: const [FeeItemLine(name: 'Học phẩm', amount: 50000)],
  discount: 100000,
  totalAmount: 4600000,
  paidAmount: 2000000,
  status: 'partial',
  dueDate: DateTime.utc(2024, 5, 1),
  note: 'Thu đợt 1',
);

final _paidInvoice = AccountantInvoice(
  id: 'inv-paid',
  studentId: 'stu-2',
  studentName: 'Bé Lê Bảo Ngọc',
  classroomId: 'cls-b',
  className: 'Lớp Chồi 2',
  period: '12-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 4300000,
  paidAmount: 4300000,
  status: 'paid',
  dueDate: DateTime.utc(2028, 12, 25),
);

final _sampleSchedule = FeeScheduleEntry(
  id: 'sch-1',
  period: '12-2026',
  classroomId: 'cls-a',
  classroomName: 'Lớp Mầm 1',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 200000,
  extraFee: 100000,
  additionalItems: const [FeeItemLine(name: 'Năng khiếu', amount: 150000)],
  discount: 50000,
  dueDate: DateTime.utc(2026, 12, 25),
  note: 'Biểu phí chuẩn',
);

final _samplePayment = InvoicePaymentRecord(
  id: 'pay-1',
  invoiceId: 'inv-overdue',
  receiptNumber: 'BL-2026-001',
  amount: 2000000,
  method: 'bank_transfer',
  paidAt: DateTime.utc(2026, 12, 5, 8, 30),
  txnRef: 'FT263409988',
  note: 'Chuyển khoản đợt 1',
);

final _sampleReceipt = InvoiceReceiptDetail(
  receiptNumber: 'BL-2026-001',
  amount: 2000000,
  method: 'bank_transfer',
  studentName: 'Bé Trần Minh Khôi',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  invoiceId: 'inv-overdue',
  totalAmount: 4600000,
  paidAmount: 2000000,
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 200000,
  extraFee: 150000,
  discount: 100000,
  paidAt: DateTime.utc(2026, 12, 5, 8, 30),
  txnRef: 'FT263409988',
);

final _approvedRefund = TuitionRefundEntry(
  id: 'rf-1',
  invoiceId: 'inv-overdue',
  studentName: 'Bé Trần Minh Khôi',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  invoicePaidAmount: 2000000,
  amount: 350000,
  reason: 'Hoàn tiền ăn ngày nghỉ phép có xác nhận',
  status: 'approved',
  requestedByName: 'KT Minh',
  reviewedByName: 'HT Lan',
  reviewedAt: DateTime.utc(2026, 12, 6),
);

const _draftPayroll = PayrollRecord(
  id: 'pr-draft',
  employeeId: 'emp-1',
  employeeCode: 'GV-01',
  employeeName: 'Cô Hồng Nhung',
  departmentName: 'Khối Mầm',
  position: 'Giáo viên chủ nhiệm',
  payrollRole: 'teacher',
  month: 12,
  year: 2026,
  baseSalary: 9500000,
  standardWorkDays: 26,
  actualWorkDays: 26,
  paidLeaveDays: 0,
  unpaidLeaveDays: 0,
  overtimeMinutes: 60,
  overtimePay: 150000,
  positionAllowance: 500000,
  lunchAllowance: 650000,
  otherAllowance: 200000,
  insuranceDeduction: 997500,
  advancePayment: 300000,
  otherDeduction: 50000,
  insuranceConfirmed: false,
  deductionShortfall: 100000,
  grossSalary: 11000000,
  netSalary: 9652500,
  status: 'draft',
  note: 'Cần xác nhận BHXH',
);

const _confirmedPayroll = PayrollRecord(
  id: 'pr-conf',
  employeeId: 'emp-2',
  employeeCode: 'GV-02',
  employeeName: 'Cô Thu Thảo',
  departmentName: 'Khối Chồi',
  month: 12,
  year: 2026,
  baseSalary: 10000000,
  standardWorkDays: 26,
  actualWorkDays: 25,
  paidLeaveDays: 1,
  unpaidLeaveDays: 0,
  overtimeMinutes: 0,
  overtimePay: 0,
  positionAllowance: 500000,
  lunchAllowance: 650000,
  otherAllowance: 0,
  insuranceDeduction: 1050000,
  advancePayment: 0,
  otherDeduction: 0,
  insuranceConfirmed: true,
  insuranceBasisNote: 'HĐLĐ 2026 · BHXH 10.5%',
  deductionShortfall: 0,
  grossSalary: 11150000,
  netSalary: 10100000,
  status: 'confirmed',
);

final _sampleOrder = ExpenseOrderItem(
  id: 'ord-1',
  orderCode: 'PO-2026-12',
  supplierName: 'Thực phẩm Sạch Hoa Nắng',
  totalAmount: 8500000,
  paidAmount: 3500000,
  orderDate: DateTime.utc(2026, 12, 3),
  status: 'delivered',
);

final _samplePurchaseRecord = PurchaseExpenseRecord(
  id: 'pexp-1',
  orderId: 'ord-1',
  orderCode: 'PO-2026-12',
  supplierName: 'Thực phẩm Sạch Hoa Nắng',
  amount: 3500000,
  method: 'bank_transfer',
  documentNumber: 'PC-2026-88',
  paidAt: DateTime.utc(2026, 12, 4, 9, 15),
  transactionRef: 'UNC-8899',
  note: 'Thanh toán đợt 1',
  recordedByName: 'KT Minh',
);

final _approvedOpRequest = OperatingExpenseRequestItem(
  id: 'opreq-1',
  category: 'utilities',
  payee: 'Điện lực TP.HCM',
  description: 'Tiền điện tháng 12/2026',
  amount: 4200000,
  status: 'approved',
  requestedByName: 'KT Minh',
  reviewedByName: 'HT Lan',
  reviewNote: 'Đồng ý chi theo hóa đơn VAT',
  reviewedAt: DateTime.utc(2026, 12, 7),
);

final _sampleOperatingRecord = OperatingExpenseRecord(
  id: 'opexp-1',
  category: 'maintenance',
  payee: 'Công ty Kỹ thuật Lạnh Á Châu',
  description: 'Bảo trì máy lạnh khối Mầm',
  amount: 1800000,
  method: 'cash',
  documentNumber: 'PC-2026-90',
  approvalReference: 'QD-BGH-12',
  paidAt: DateTime.utc(2026, 12, 8, 14, 0),
  transactionRef: '',
  note: 'Đã nghiệm thu biên bản',
  recordedByName: 'KT Minh',
);

Future<void> _setViewport(WidgetTester tester, {double width = 420, double height = 1200}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _cleanupWidgetTest(WidgetTester tester, [List<BlocBase<Object?>> blocs = const []]) async {
  clearLucianPopupToasts();
  await tester.pumpWidget(const SizedBox.shrink());
  for (final b in blocs) {
    unawaited(b.close());
  }
  await tester.pump();
}

Widget _buildHarness(Widget child, {double textScale = 1.0}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, navigator) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: navigator!,
    ),
    home: Scaffold(body: child),
  );
}

void _stubDefaultTuitionRepo(_MockAccountingOpsRepo repo, {AccountingPeriodInfo period = _openPeriod}) {
  when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => Result.success(period));
  when(() => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([_classA, _classB]));
  when(
    () => repo.getInvoices(
      periodKey: any(named: 'periodKey'),
      classroomId: any(named: 'classroomId'),
      status: any(named: 'status'),
      search: any(named: 'search'),
      page: any(named: 'page'),
      limit: any(named: 'limit'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async =>
        Result.success(InvoicePageData(items: [_overdueInvoice, _paidInvoice], page: 1, total: 3, totalPages: 2)),
  );
  when(
    () => repo.getDebtReport(
      periodKey: any(named: 'periodKey'),
      classroomId: any(named: 'classroomId'),
      page: any(named: 'page'),
      limit: any(named: 'limit'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async => Result.success(
      DebtReportData(
        items: [
          DebtInvoiceItem(invoice: _overdueInvoice, remainingAmount: 2600000, overdue: true),
          DebtInvoiceItem(
            invoice: AccountantInvoice(
              id: 'inv-due-later',
              studentId: 'stu-3',
              studentName: 'Bé Phạm Gia Hân',
              classroomId: 'cls-a',
              className: 'Lớp Mầm 1',
              period: '12-2026',
              tuitionBase: 3000000,
              mealFee: 1000000,
              busFee: 0,
              extraFee: 0,
              discount: 0,
              totalAmount: 4000000,
              paidAmount: 1000000,
              status: 'partial',
              dueDate: DateTime.utc(2028, 12, 30),
            ),
            remainingAmount: 3000000,
            overdue: false,
          ),
        ],
        totalInvoices: 2,
        totalDebt: 5600000,
        overdueDebt: 2600000,
      ),
    ),
  );
  when(() => repo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => Result.success([_sampleSchedule]));
  when(
    () => repo.getRefundRequests(
      invoiceId: any(named: 'invoiceId'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => Result.success([_approvedRefund]));
}

void _stubDefaultExpensesRepo(_MockAccountingOpsRepo repo, {AccountingPeriodInfo period = _openPeriod}) {
  when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => Result.success(period));
  when(
    () => repo.getPayrollByMonth(
      month: any(named: 'month'),
      year: any(named: 'year'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async => const Result.success(
      PayrollMonthSummary(
        payrolls: [_draftPayroll, _confirmedPayroll],
        totalEmployees: 2,
        totalNet: 19752500,
        salaryReviewCount: 1,
      ),
    ),
  );
  when(() => repo.getExpenseOrders(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => Result.success([_sampleOrder]));
  when(
    () => repo.getPurchaseExpenses(
      any(),
      page: any(named: 'page'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async => Result.success(PurchaseExpensePageData(items: [_samplePurchaseRecord], count: 1, total: 3500000)),
  );
  when(
    () => repo.getOperatingExpenseRequests(
      status: any(named: 'status'),
      page: any(named: 'page'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => Result.success([_approvedOpRequest]));
  when(
    () => repo.getOperatingExpenses(
      any(),
      page: any(named: 'page'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async => Result.success(OperatingExpensePageData(items: [_sampleOperatingRecord], count: 1, total: 1800000)),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(
      const BulkTuitionInput(
        period: '12-2026',
        tuitionBase: 3200000,
        mealFee: 1100000,
        busFee: 0,
        extraFee: 0,
        discount: 0,
        dueDateKey: '2026-12-25',
      ),
    );
    registerFallbackValue(const RecordPaymentInput(invoiceId: 'inv-1', amount: 1000000, method: 'cash'));
    registerFallbackValue(
      const InvoiceAdjustmentInput(invoiceId: 'inv-1', type: 'discount', amount: 100000, reason: 'Miễn giảm'),
    );
    registerFallbackValue(
      const FeeScheduleInput(
        period: '12-2026',
        tuitionBase: 3200000,
        mealFee: 1100000,
        busFee: 0,
        extraFee: 0,
        discount: 0,
        dueDateKey: '2026-12-25',
      ),
    );
    registerFallbackValue(const CreateRefundInput(invoiceId: 'inv-1', amount: 100000, reason: 'Hoàn phí'));
    registerFallbackValue(
      const PayRefundInput(refundId: 'rf-1', paidDate: '2026-12-09', method: 'cash', documentNumber: 'PC-01'),
    );
    registerFallbackValue(
      const PayrollAdjustmentInput(
        payrollId: 'pr-draft',
        otherAllowance: 0,
        insuranceDeduction: 0,
        advancePayment: 0,
        otherDeduction: 0,
        insuranceConfirmed: true,
        insuranceBasisNote: 'BHXH 10.5%',
      ),
    );
    registerFallbackValue(
      const PayrollPayInput(
        payrollId: 'pr-conf',
        paidDate: '2026-12-09',
        paymentMethod: 'bank_transfer',
        paymentReference: 'UNC-01',
      ),
    );
    registerFallbackValue(
      const RecordPurchaseExpenseInput(
        orderId: 'ord-1',
        amount: 1000000,
        paidAt: '2026-12-09',
        method: 'bank_transfer',
        documentNumber: 'PC-02',
      ),
    );
    registerFallbackValue(
      const CreateOperatingRequestInput(
        category: 'utilities',
        payee: 'EVN',
        description: 'Điện tháng 12',
        amount: 1000000,
      ),
    );
    registerFallbackValue(
      const RecordOperatingExpenseInput(
        requestId: 'opreq-1',
        paidAt: '2026-12-09',
        method: 'cash',
        documentNumber: 'PC-03',
      ),
    );
  });

  group('BulkTuitionSheet two-step preview & creation safety', () {
    testWidgets('validates malformed amounts, missing classroom, invalid due date, preview & create', (tester) async {
      await _setViewport(tester, width: 420, height: 1300);

      final repo = _MockAccountingOpsRepo();
      _stubDefaultTuitionRepo(repo);
      when(() => repo.previewBulkTuition(any())).thenAnswer(
        (_) async => const Result.success(
          BulkTuitionPreview(
            period: '12-2026',
            perStudent: 4300000,
            studentCount: 24,
            existingCount: 2,
            totalAmount: 98500000,
            mealCreditPeriod: '11-2026',
            mealCreditStudents: 5,
            totalMealCreditDeduction: 820000,
            canCreate: true,
            byClass: [
              BulkPreviewClassStat(classroomId: 'cls-a', name: 'Lớp Mầm 1', studentCount: 24, existingCount: 2),
            ],
          ),
        ),
      );
      when(() => repo.createBulkTuition(any())).thenAnswer((_) async => const Result.success('Đã lập 24 hóa đơn'));

      final bloc = AccountantTuitionBloc(repo, initialMonth: _dec2026)..add(const AccountantTuitionStarted());

      await tester.pumpWidget(
        _buildHarness(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showBulkTuitionSheet(ctx, bloc: bloc, month: _dec2026, classrooms: const []),
              child: const Text('OpenEmptyClassBulk'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenEmptyClassBulk'));
      await tester.pumpAndSettle();

      // Switch to by-class when classrooms list is empty -> validation error
      final l10n = AppLocalizations.of(tester.element(find.byType(SwitchListTile)));
      await tester.tap(find.text(l10n.acctScopeByClass));
      await tester.pumpAndSettle();

      final step1Btn = find.text(l10n.acctStep1PreviewBtn);
      await tester.ensureVisible(step1Btn);
      await tester.tap(step1Btn);
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctErrSelectClassroom), findsOneWidget);

      // Switch back to whole school, test malformed negative/non-numeric fee
      await tester.ensureVisible(find.text(l10n.acctScopeWholeSchool));
      await tester.tap(find.text(l10n.acctScopeWholeSchool));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'invalid_money');
      await tester.ensureVisible(step1Btn);
      await tester.tap(step1Btn);
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctErrAmountsNonNegative), findsOneWidget);

      // Fix fee, break due date format
      await tester.enterText(find.byType(TextField).first, '3200000');
      await tester.enterText(find.byType(TextField).at(5), '2026-99-99');
      await tester.ensureVisible(step1Btn);
      await tester.tap(step1Btn);
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctErrDueDateFormat), findsOneWidget);

      // Close and reopen at 320dp + 200% text scale for form ergonomics check
      Navigator.of(tester.element(find.byType(SwitchListTile))).pop();
      await tester.pumpAndSettle();

      await _setViewport(tester, width: 320, height: 1400);
      await tester.pumpWidget(
        _buildHarness(
          textScale: 2.0,
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () =>
                  showBulkTuitionSheet(ctx, bloc: bloc, month: _dec2026, classrooms: const [_classA, _classB]),
              child: const Text('OpenBulkWithClasses'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenBulkWithClasses'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      Navigator.of(tester.element(find.byType(SwitchListTile))).pop();
      await tester.pumpAndSettle();

      await _setViewport(tester, width: 420, height: 1300);
      await tester.pumpWidget(
        _buildHarness(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () =>
                  showBulkTuitionSheet(ctx, bloc: bloc, month: _dec2026, classrooms: const [_classA, _classB]),
              child: const Text('OpenBulkNormal'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenBulkNormal'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.acctScopeByClass));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lớp Chồi 2'));
      await tester.tap(find.text('Lớp Chồi 2'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(SwitchListTile));
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      final previewFinder = find.text(l10n.acctStep1PreviewBtn);
      await tester.ensureVisible(previewFinder);
      await tester.tap(previewFinder);
      await tester.pumpAndSettle();

      expect(find.text(l10n.acctPreviewResultHeader), findsOneWidget);
      final createFinder = find.text(l10n.acctStep2ConfirmCreateBtn(22));
      await tester.ensureVisible(createFinder);
      await tester.tap(createFinder);
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      verify(() => repo.createBulkTuition(any())).called(1);
      await _cleanupWidgetTest(tester, [bloc]);
    });
  });

  group('AccountantTuitionView tabs, receipts, invoice detail & student multi-period history', () {
    testWidgets('exercises invoices filter/pagination, debts & schedules tab, closed-period lock & receipts', (
      tester,
    ) async {
      await _setViewport(tester, width: 640, height: 2200);

      final repo = _MockAccountingOpsRepo();
      _stubDefaultTuitionRepo(repo);
      when(
        () => repo.sendDebtReminders(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          overdueOnly: any(named: 'overdueOnly'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          DebtRemindResult(
            invoices: 2,
            notifications: 2,
            skippedToday: 0,
            unlinkedInvoices: 0,
            message: 'Đã gửi 2 nhắc nợ',
          ),
        ),
      );
      when(() => repo.deleteFeeSchedule(any())).thenAnswer((_) async => const Result.success(null));
      when(() => repo.getInvoicePayments(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success([_samplePayment]));
      when(() => repo.getPaymentReceipt(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success(_sampleReceipt));

      final bloc = AccountantTuitionBloc(repo, initialMonth: _dec2026)..add(const AccountantTuitionStarted());

      await tester.pumpWidget(_buildHarness(BlocProvider.value(value: bloc, child: const AccountantTuitionView())));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(AccountantTuitionView)));
      expect(find.text('Bé Trần Minh Khôi'), findsOneWidget);

      // Trigger load more pagination on TuitionInvoicesTab
      final loadMoreBtn = find.text(l10n.acctLoadMore);
      await tester.ensureVisible(loadMoreBtn);
      await tester.tap(loadMoreBtn);
      await tester.pumpAndSettle();

      // Filter by classroom & status -> empty result -> clear filters
      when(
        () => repo.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(InvoicePageData(items: const [])));

      await tester.ensureVisible(find.text('Lớp Mầm 1').first);
      await tester.tap(find.text('Lớp Mầm 1').first);
      await tester.pumpAndSettle();

      expect(find.text(l10n.acctNoMatchingInvoicesTitle), findsOneWidget);
      await tester.tap(find.text(l10n.acctClearFilters));
      await tester.pumpAndSettle();

      // Switch to Debts & Schedules tab
      await tester.ensureVisible(find.text(l10n.acctDebtsAndFeesTab));
      await tester.tap(find.text(l10n.acctDebtsAndFeesTab));
      await tester.pumpAndSettle();

      expect(find.text('Bé Trần Minh Khôi'), findsOneWidget);
      expect(find.text('Bé Phạm Gia Hân'), findsOneWidget);

      // Remind overdue debts dialog -> confirm
      final remindOverdue = find.text(l10n.acctRemindOverdueOnly);
      await tester.ensureVisible(remindOverdue);
      await tester.tap(remindOverdue);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.acctSendNotification));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      verify(() => repo.sendDebtReminders(periodKey: '12-2026', classroomId: null, overdueOnly: true)).called(1);

      // Delete fee schedule dialog -> confirm
      final deleteBtn = find.text(l10n.acctDelete);
      await tester.ensureVisible(deleteBtn);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.acctDeleteFeeScheduleConfirm));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      verify(() => repo.deleteFeeSchedule('sch-1')).called(1);

      // Switch to Refunds tab and open transaction detail sheet
      await tester.ensureVisible(find.text(l10n.acctRefundLabel).last);
      await tester.tap(find.text(l10n.acctRefundLabel).last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bé Trần Minh Khôi'), findsWidgets);
      await _cleanupWidgetTest(tester, [bloc]);
    });

    testWidgets('showInvoiceReceiptSheet, showAccountantInvoiceDetailSheet & student history sheet', (tester) async {
      await _setViewport(tester, width: 640, height: 1600);

      final opsRepo = _MockAccountingOpsRepo();
      final detailRepo = _MockAccountingDetailRepo();
      _stubDefaultTuitionRepo(opsRepo, period: _closedPeriod);

      when(() => opsRepo.getInvoicePayments(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success([_samplePayment]));
      when(() => opsRepo.getPaymentReceipt(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success(_sampleReceipt));
      when(() => detailRepo.getInvoiceAdjustments(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => Result.success([
          InvoiceAdjustmentRecord(
            id: 'adj-1',
            invoiceId: 'inv-overdue',
            type: 'discount',
            amount: 100000,
            reason: 'Con thương binh',
            recordedByName: 'KT Minh',
            beforeTotal: 4700000,
            afterTotal: 4600000,
            createdAt: DateTime.utc(2026, 12, 2),
          ),
        ]),
      );
      when(() => detailRepo.getStudentTuition(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success([_overdueInvoice, _paidInvoice]));

      final tuitionBloc = AccountantTuitionBloc(opsRepo, initialMonth: _dec2026);
      final detailBloc = AccountantInvoiceDetailBloc(opsRepo, detailRepo);

      var openedReceiptCount = 0;
      var selectedStudentInvoiceCount = 0;
      await tester.pumpWidget(
        _buildHarness(
          Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showInvoiceReceiptSheet(ctx, bloc: tuitionBloc, invoice: _overdueInvoice),
                  child: const Text('OpenReceiptSheet'),
                ),
                ElevatedButton(
                  onPressed: () => showAccountantInvoiceDetailSheet(
                    ctx,
                    invoice: _overdueInvoice,
                    isPeriodClosed: true,
                    detailBloc: detailBloc,
                    onCollect: () {},
                    onAdjust: () {},
                    onOpenReceipt: (_) => openedReceiptCount++,
                  ),
                  child: const Text('OpenInvoiceDetail'),
                ),
                ElevatedButton(
                  onPressed: () => showAccountantStudentTuitionSheet(
                    ctx,
                    studentId: 'stu-1',
                    studentName: 'Bé Trần Minh Khôi',
                    className: 'Lớp Mầm 1',
                    bloc: detailBloc,
                    onSelectInvoice: (_) => selectedStudentInvoiceCount++,
                  ),
                  child: const Text('OpenStudentTuition'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Receipt sheet: loads payment list -> tap card -> loads full receipt detail
      await tester.tap(find.text('OpenReceiptSheet'));
      await tester.pumpAndSettle();
      expect(find.text('BL-2026-001'), findsOneWidget);
      await tester.tap(find.text('BL-2026-001'));
      await tester.pumpAndSettle();
      expect(find.text('FT263409988'), findsWidgets);

      Navigator.of(tester.element(find.text('BL-2026-001').first)).pop();
      await tester.pumpAndSettle();

      // 2. Invoice detail sheet when period is closed -> collect & adjust buttons are disabled
      await tester.tap(find.text('OpenInvoiceDetail'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.text('Bé Trần Minh Khôi').first));
      expect(find.text(l10n.acctCollectTuitionClosed), findsOneWidget);
      expect(find.text(l10n.acctAdjustFeeClosed), findsOneWidget);
      expect(find.textContaining('Con thương binh'), findsOneWidget);

      // Tap payment row to trigger onOpenReceipt callback (pops invoice detail sheet)
      await tester.tap(find.text('BL-2026-001'));
      await tester.pumpAndSettle();
      expect(openedReceiptCount, 1);

      // 3. Student multi-period history sheet -> tap row invokes onSelectInvoice
      await tester.tap(find.text('OpenStudentTuition'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctInvoiceHistoryByPeriod), findsOneWidget);
      await tester.tap(find.text(l10n.acctPeriodBadge('12-2026')).first);
      await tester.pumpAndSettle();
      expect(selectedStudentInvoiceCount, 1);
      await _cleanupWidgetTest(tester, [tuitionBloc, detailBloc]);
    });
  });

  group('AccountantExpensesPayrollView, Payroll sheets & Expense detail sheets', () {
    testWidgets('renders payroll/purchase/operating meters, detail sheets & mark-reviewed workflow', (tester) async {
      await _setViewport(tester, width: 640, height: 2200);

      final repo = _MockAccountingOpsRepo();
      _stubDefaultExpensesRepo(repo);
      when(() => repo.markPayrollReviewed(any())).thenAnswer((_) async => const Result.success(_draftPayroll));

      final bloc = AccountantExpensesBloc(repo, initialMonth: _dec2026)..add(const AccountantExpensesStarted());

      await tester.pumpWidget(
        _buildHarness(BlocProvider.value(value: bloc, child: const AccountantExpensesPayrollView())),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(AccountantExpensesPayrollView)));
      expect(find.text(l10n.acctPayrollProgressTitle), findsOneWidget);
      expect(find.text('Cô Hồng Nhung'), findsOneWidget);

      // Tap payroll card -> opens PayrollDetailSheet with masked salary by default
      await tester.tap(find.text('Cô Hồng Nhung'));
      await tester.pumpAndSettle();
      expect(find.textContaining('***'), findsWidgets);
      Navigator.of(tester.element(find.text('Cô Hồng Nhung').last)).pop();
      await tester.pumpAndSettle();

      // Switch to Purchase segment -> renders purchase/operating breakdown meter, order card & ledger row
      await tester.tap(find.text(l10n.acctPurchaseExpensesLabel));
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctExpenseBreakdownTitle), findsOneWidget);
      expect(find.textContaining('PO-2026-12'), findsWidgets);

      // Tap recorded purchase row -> opens PurchaseExpenseDetailSheet
      final purchaseRow = find.textContaining('PC-2026-88');
      await tester.ensureVisible(purchaseRow);
      await tester.tap(purchaseRow);
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctPurchaseDetailTitle), findsOneWidget);
      Navigator.of(tester.element(find.text(l10n.acctPurchaseDetailTitle))).pop();
      await tester.pumpAndSettle();

      // Switch to Operating segment -> renders approved request & recorded operating expense row
      await tester.ensureVisible(find.text(l10n.acctOperatingExpensesLabel));
      await tester.tap(find.text(l10n.acctOperatingExpensesLabel));
      await tester.pumpAndSettle();
      expect(find.text('Điện lực TP.HCM'), findsOneWidget);

      // Tap operating request card -> opens TransactionDetailSheet
      await tester.tap(find.text('Điện lực TP.HCM'));
      await tester.pumpAndSettle();
      expect(find.text('HT Lan'), findsOneWidget);
      Navigator.of(tester.element(find.text('HT Lan'))).pop();
      await tester.pumpAndSettle();

      // Tap recorded operating expense row -> opens OperatingExpenseDetailSheet
      final opRow = find.text('Công ty Kỹ thuật Lạnh Á Châu');
      await tester.ensureVisible(opRow);
      await tester.tap(opRow);
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctOperatingDetailTitle), findsOneWidget);
      expect(find.text('QD-BGH-12'), findsOneWidget);
      await _cleanupWidgetTest(tester, [bloc]);
    });

    testWidgets('showPayrollAdjustSheet & showPayrollPaySheet enforce insurance basis & slide-confirm lock', (
      tester,
    ) async {
      await _setViewport(tester, width: 320, height: 1300);

      PayrollAdjustmentInput? capturedAdj;
      PayrollPayInput? capturedPay;

      await tester.pumpWidget(
        _buildHarness(
          Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    capturedAdj = await showPayrollAdjustSheet(ctx, record: _draftPayroll);
                  },
                  child: const Text('OpenAdjustPayroll'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    capturedPay = await showPayrollPaySheet(ctx, record: _confirmedPayroll);
                  },
                  child: const Text('OpenPayPayroll'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Adjust payroll: invalid number -> error; confirm BHXH without basis -> error; valid -> pops input
      await tester.tap(find.text('OpenAdjustPayroll'));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(tester.element(find.byType(SwitchListTile)));

      await tester.enterText(find.byType(TextField).first, 'bad_amount');
      final saveAdjBtn = find.text(l10n.acctSavePayrollAdjustBtn);
      await tester.ensureVisible(saveAdjBtn);
      await tester.tap(saveAdjBtn);
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctErrAdjustmentsNonNegative), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '250000');
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveAdjBtn);
      await tester.tap(saveAdjBtn);
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctErrInsuranceBasisRequired), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(4), 'HĐLĐ 2026 · BHXH 10.5%');
      await tester.ensureVisible(saveAdjBtn);
      await tester.tap(saveAdjBtn);
      await tester.pumpAndSettle();

      expect(capturedAdj, isNotNull);
      expect(capturedAdj!.otherAllowance, 250000);
      expect(capturedAdj!.insuranceConfirmed, isTrue);

      // 2. Pay payroll: slide confirm disabled until payment reference entered, then drag slide confirm
      await tester.tap(find.text('OpenPayPayroll'));
      await tester.pumpAndSettle();

      expect(find.text(l10n.acctSlideUnlockPayrollHint), findsOneWidget);
      final cashChip = find.text(AccountingStatusHelpers.paymentMethodLabel('cash'));
      await tester.tap(cashChip);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'PC-LUONG-12');
      await tester.pumpAndSettle();

      final slider = find.byType(LucianSlideConfirm);
      await tester.ensureVisible(slider);
      final slideWidget = tester.widget<LucianSlideConfirm>(slider);
      expect(slideWidget.enabled, isTrue);
      slideWidget.onConfirmed();
      await tester.pumpAndSettle();

      expect(capturedPay, isNotNull);
      expect(capturedPay!.paymentMethod, 'cash');
      expect(capturedPay!.paymentReference, 'PC-LUONG-12');
    });
  });

  group('ReconciliationHistory, PayrollAuditTrail, QuickReport, PendingQueue & Alerts sheets', () {
    testWidgets('renders ReconciliationHistorySheet & PayrollAuditTrailView with pagination', (tester) async {
      await _setViewport(tester, width: 640, height: 1500);

      const totalsA = CashMethodTotals(
        cashIn: 2000000,
        cashOut: 500000,
        bankIn: 5000000,
        bankOut: 1000000,
        walletIn: 0,
        walletOut: 0,
      );
      final historyEntries = [
        DailyReconciliationHistoryEntry(
          revision: 1,
          actual: totalsA,
          bookSnapshot: CashMethodTotals.empty,
          evidenceReference: 'BB-QUY-01',
          changedByName: 'KT Minh',
          note: 'Kiểm quỹ chiều',
          changeReason: 'Bổ sung biên lai thu muộn',
          changedAt: DateTime.utc(2026, 12, 9, 10, 0),
        ),
      ];
      const day = CashbookDaySummary(workDate: '2026-12-09', totals: totalsA);

      var loadMoreAuditTapped = 0;
      final auditLogs = [
        PayrollAuditLogEntry(
          id: 'aud-1',
          source: 'hr',
          category: 'payroll',
          operation: 'change',
          actorName: 'KT Minh',
          actorRole: 'accountant',
          action: 'Cập nhật khấu trừ BHXH',
          reason: 'Theo bảng đối chiếu tháng 12',
          changes: const ['insuranceConfirmed', 'insuranceBasisNote'],
          occurredAt: DateTime.utc(2026, 12, 8, 9, 0),
        ),
        PayrollAuditLogEntry(
          id: 'aud-2',
          source: 'hr',
          category: 'payroll',
          operation: 'blocked',
          actorName: 'KT Minh',
          actorRole: 'chief_accountant',
          action: 'Từ chối tự duyệt phiếu lương',
          occurredAt: DateTime.utc(2026, 12, 8, 9, 5),
        ),
      ];

      await tester.pumpWidget(
        _buildHarness(
          SingleChildScrollView(
            child: Column(
              children: [
                Builder(
                  builder: (ctx) => ElevatedButton(
                    onPressed: () => showReconciliationHistorySheet(ctx, day: day, history: historyEntries),
                    child: const Text('OpenReconHistory'),
                  ),
                ),
                PayrollAuditTrailView(
                  logs: auditLogs,
                  periodInfo: _openPeriod,
                  totalCount: 15,
                  hasMore: true,
                  onLoadMore: () => loadMoreAuditTapped++,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cập nhật khấu trừ BHXH'), findsOneWidget);
      final l10n = AppLocalizations.of(tester.element(find.byType(PayrollAuditTrailView)));
      await tester.ensureVisible(find.text(l10n.acctLoadMore));
      await tester.tap(find.text(l10n.acctLoadMore));
      await tester.pumpAndSettle();
      expect(loadMoreAuditTapped, 1);

      await tester.ensureVisible(find.text('OpenReconHistory'));
      await tester.tap(find.text('OpenReconHistory'));
      await tester.pumpAndSettle();
      expect(find.text('BB-QUY-01'), findsOneWidget);
    });

    testWidgets('QuickReportSheet, PendingTransactionsSheet & FinancialAlertsSheet full flows', (tester) async {
      await _setViewport(tester, width: 640, height: 1600);

      final opsRepo = _MockAccountingOpsRepo();
      final detailRepo = _MockAccountingDetailRepo();
      _stubDefaultTuitionRepo(opsRepo);
      _stubDefaultExpensesRepo(opsRepo);

      when(() => opsRepo.getAccountingSummary(any(), cancellation: any(named: 'cancellation'))).thenAnswer((inv) async {
        final m = inv.positionalArguments.first as String;
        if (m == '2026-10') {
          return const Result.failure(NetworkFailure());
        }
        return Result.success(
          AccountingSummaryReport(
            month: m,
            period: '12-2026',
            billed: 90000000,
            paidToDate: 75000000,
            remaining: 15000000,
            overdue: 2600000,
            payrollCount: 12,
            payrollTotalNet: 110000000,
            tuitionIncome: 75000000,
            tuitionRefundOutflow: 350000,
            purchaseOutflow: 12000000,
            operatingOutflow: 4200000,
            payrollOutflow: m == '2026-11' ? 80000000 : 40000000,
            recordedNet: m == '2026-11' ? -21550000 : 18450000,
            reconciliationMatched: 18,
            reconciliationDifference: 1,
            reconciliationNotRecorded: 2,
          ),
        );
      });
      when(() => opsRepo.getFinanceReport(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          FinanceReportSummary(
            period: '12-2026',
            totalInvoices: 25,
            totalAmount: 90000000,
            totalPaid: 75000000,
            totalRemaining: 15000000,
            paidCount: 20,
            partialCount: 3,
            unpaidCount: 2,
            byClass: [
              ClassFinanceStat(
                classroomId: 'cls-a',
                className: 'Lớp Mầm 1',
                totalStudents: 25,
                totalAmount: 90000000,
                paidAmount: 75000000,
                paidCount: 20,
              ),
            ],
          ),
        ),
      );
      final savedReport = SavedPeriodicReport(
        id: 'rep-1',
        reportType: 'finance',
        period: 'monthly',
        periodValue: '12-2026',
        generatedByName: 'KT Minh',
        status: 'published',
        generatedAt: DateTime.utc(2026, 12, 9, 8, 0),
        note: 'Báo cáo đối chiếu kỳ tháng 12',
        data: const {
          'totalInvoices': 25,
          'collectionRate': 83.33,
          'verified': true,
          'items': [1, 2, 3],
          'meta': {'k': 'v'},
          'emptyField': null,
          'label': 'Chuẩn',
        },
      );
      when(
        () => detailRepo.getSavedReports(
          reportType: any(named: 'reportType'),
          period: any(named: 'period'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success([savedReport]));
      when(() => detailRepo.getSavedReportDetail(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success(savedReport));

      final issueCashEntry = CashbookLedgerEntry(
        id: 'cb-1',
        source: 'operating',
        direction: 'out',
        amount: 1800000,
        method: 'cash',
        party: 'Công ty Kỹ thuật Lạnh Á Châu',
        paidAt: DateTime.utc(2026, 12, 8),
        documentNumber: '',
        issue: 'Thiếu số chứng từ gốc',
      );
      when(
        () => opsRepo.getCashbook(
          fromDateKey: any(named: 'fromDateKey'),
          toDateKey: any(named: 'toDateKey'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          CashbookSnapshot(
            entries: [issueCashEntry],
            daily: const [
              CashbookDaySummary(
                workDate: '2026-12-08',
                totals: CashMethodTotals.empty,
                reconciliation: DailyReconciliationInfo(
                  id: 'rec-1',
                  actual: CashMethodTotals.empty,
                  bookSnapshot: CashMethodTotals.empty,
                  evidenceReference: 'BB-01',
                  revision: 1,
                  recordedByName: 'KT Minh',
                  status: 'stale',
                ),
              ),
            ],
            overall: CashMethodTotals.empty,
            totalEntries: 1,
          ),
        ),
      );

      final quickBloc = AccountantQuickReportBloc(opsRepo, detailRepo);
      final queueBloc = AccountantPendingQueueBloc(opsRepo);

      await tester.pumpWidget(
        _buildHarness(
          Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showAccountantQuickReportSheet(ctx, month: _dec2026, bloc: quickBloc),
                  child: const Text('OpenQuickReport'),
                ),
                ElevatedButton(
                  onPressed: () => showAccountantPendingTransactionsSheet(ctx, month: _dec2026, bloc: queueBloc),
                  child: const Text('OpenPendingTx'),
                ),
                ElevatedButton(
                  onPressed: () => showAccountantFinancialAlertsSheet(ctx, month: _dec2026, bloc: queueBloc),
                  child: const Text('OpenAlerts'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Quick report sheet -> tap saved report -> renders scalar map formatting
      await tester.tap(find.text('OpenQuickReport'));
      await tester.pumpAndSettle();
      final reportCard = find.textContaining('12-2026').last;
      await tester.ensureVisible(reportCard);
      await tester.tap(reportCard);
      await tester.pumpAndSettle();
      expect(find.text('Báo cáo đối chiếu kỳ tháng 12'), findsOneWidget);
      Navigator.of(tester.element(find.text('Báo cáo đối chiếu kỳ tháng 12'))).pop();
      await tester.pumpAndSettle();

      // 2. Pending queue sheet -> filter by payroll -> open transaction detail -> toggle salary reveal
      await tester.tap(find.text('OpenPendingTx'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cô Thu Thảo'), findsOneWidget);
      await tester.tap(find.textContaining('Cô Thu Thảo'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.textContaining('Cô Thu Thảo').first));
      expect(find.text(l10n.acctRevealShow), findsOneWidget);
      await tester.tap(find.text(l10n.acctRevealShow));
      await tester.pumpAndSettle();
      expect(find.text(l10n.acctRevealHide), findsOneWidget);

      Navigator.of(tester.element(find.text(l10n.acctRevealHide))).pop();
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text(l10n.acctPendingTxTitle))).pop();
      await tester.pumpAndSettle();

      // 3. Financial alerts sheet -> verifies all 5 neutral alert categories synthesized
      await tester.tap(find.text('OpenAlerts'));
      await tester.pumpAndSettle();
      expect(queueBloc.state.alerts.length, 5);
      await _cleanupWidgetTest(tester, [quickBloc, queueBloc]);
    });
  });

  group('AccountantTuitionBloc, AccountantExpensesBloc, Repository & Helpers negative contracts', () {
    test('AccountantTuitionBloc handles overdue filter, write-recovery failure, stale preview & all events', () async {
      final repo = _MockAccountingOpsRepo();
      _stubDefaultTuitionRepo(repo);
      when(() => repo.recordPayment(any())).thenAnswer((_) async => const Result.failure(TimeoutFailure()));
      when(() => repo.adjustInvoice(any())).thenAnswer((_) async => const Result.failure(ValidationFailure()));
      when(() => repo.saveFeeSchedule(any())).thenAnswer((_) async => Result.success(_sampleSchedule));
      when(() => repo.createRefundRequest(any())).thenAnswer((_) async => const Result.success(null));
      when(() => repo.payRefundRequest(any())).thenAnswer((_) async => const Result.success(null));

      final bloc = AccountantTuitionBloc(repo, initialMonth: _dec2026);
      addTearDown(bloc.close);

      bloc.add(const AccountantTuitionStarted(month: _dec2026));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.refundableInvoices.length, 2);

      // Client-side overdue filter excludes paid/future invoices
      bloc.add(const AccountantTuitionStatusFilterChanged('overdue'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.invoices.map((e) => e.id), ['inv-overdue']);

      // Search changed
      bloc.add(const AccountantTuitionSearchChanged('Khôi'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.searchQuery, 'Khôi');

      // TimeoutFailure sets writeRecoveryFailure (unknown-write lock)
      bloc.add(
        const AccountantTuitionPaymentRecorded(
          RecordPaymentInput(invoiceId: 'inv-overdue', amount: 500000, method: 'cash', idempotencyKey: 'idem-1'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.writeRecoveryFailure, isA<TimeoutFailure>());

      // Unrelated writes cannot bypass the pending payment lock.
      bloc.add(
        const AccountantTuitionAdjusted(
          InvoiceAdjustmentInput(invoiceId: 'inv-overdue', type: 'surcharge', amount: 50000, reason: 'Phụ thu'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.writeRecoveryFailure, isA<TimeoutFailure>());
      verifyNever(() => repo.adjustInvoice(any()));
      when(() => repo.getInvoicePayments('inv-overdue', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(<InvoicePaymentRecord>[]));
      when(() => repo.recordPayment(any())).thenAnswer((_) async => const Result.success(null));
      bloc.add(const AccountantTuitionPaymentsLoaded('inv-overdue'));
      await bloc.stream.firstWhere((state) => state.pendingPaymentReadSucceeded);
      bloc.add(const AccountantTuitionPendingPaymentRetried());
      await bloc.stream.firstWhere((state) => state.submitStatus == SubmitStatus.idle);
      expect(bloc.state.writeRecoveryFailure, isNull);
      bloc.add(
        const AccountantTuitionAdjusted(
          InvoiceAdjustmentInput(invoiceId: 'inv-overdue', type: 'surcharge', amount: 50000, reason: 'Phụ thu'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.submitFailure, isA<ValidationFailure>());

      // Fee schedule saved + refund created + refund paid + month changed
      bloc.add(
        const AccountantTuitionFeeScheduleSaved(
          FeeScheduleInput(
            period: '12-2026',
            tuitionBase: 3200000,
            mealFee: 1100000,
            busFee: 0,
            extraFee: 0,
            discount: 0,
            dueDateKey: '2026-12-25',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(
        const AccountantTuitionRefundCreated(
          CreateRefundInput(invoiceId: 'inv-overdue', amount: 100000, reason: 'Hoàn phí'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(
        const AccountantTuitionRefundPaid(
          PayRefundInput(
            refundId: 'rf-1',
            paidDate: '2026-12-09',
            method: 'bank_transfer',
            documentNumber: 'PC-99',
            idempotencyKey: 'idem-rf',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(const AccountantTuitionMonthChanged(_jan2027));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.month, _jan2027);
    });

    test('AccountantExpensesBloc handles total failure, salary reveal/hide & write-recovery mutations', () async {
      final repo = _MockAccountingOpsRepo();
      when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => repo.getPayrollByMonth(
          month: any(named: 'month'),
          year: any(named: 'year'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(() => repo.getExpenseOrders(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => repo.getPurchaseExpenses(
          any(),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => repo.getOperatingExpenseRequests(
          status: any(named: 'status'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => repo.getOperatingExpenses(
          any(),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

      final bloc = AccountantExpensesBloc(repo, initialMonth: _dec2026);
      addTearDown(bloc.close);

      bloc.add(const AccountantExpensesStarted());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.status, LoadStatus.failure);
      expect(bloc.state.isPeriodClosed, isTrue); // Fail-closed invariant when period is null!

      _stubDefaultExpensesRepo(repo);
      when(() => repo.updatePayrollAdjustments(any())).thenAnswer((_) async => const Result.failure(ConflictFailure()));
      when(() => repo.markPayrollPaid(any())).thenAnswer((_) async => const Result.success(_confirmedPayroll));
      when(() => repo.recordPurchaseExpense(any())).thenAnswer((_) async => const Result.success(null));
      when(() => repo.createOperatingExpenseRequest(any())).thenAnswer((_) async => const Result.success(null));
      when(() => repo.recordOperatingExpense(any())).thenAnswer((_) async => const Result.success(null));

      bloc
        ..add(const AccountantExpensesRefreshed())
        ..add(const AccountantSalaryRevealToggled());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.salaryRevealed, isTrue);

      bloc.add(const AccountantSalaryHidden());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.salaryRevealed, isFalse);

      bloc.add(
        const AccountantPayrollAdjusted(
          PayrollAdjustmentInput(
            payrollId: 'pr-draft',
            otherAllowance: 0,
            insuranceDeduction: 997500,
            advancePayment: 0,
            otherDeduction: 0,
            insuranceConfirmed: true,
            insuranceBasisNote: 'BHXH 10.5%',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.writeRecoveryFailure, isA<ConflictFailure>());

      bloc.add(
        const AccountantPayrollMarkedPaid(
          PayrollPayInput(
            payrollId: 'pr-conf',
            paidDate: '2026-12-09',
            paymentMethod: 'bank_transfer',
            paymentReference: 'UNC-12',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(
        const AccountantPurchaseExpenseRecorded(
          RecordPurchaseExpenseInput(
            orderId: 'ord-1',
            amount: 5000000,
            paidAt: '2026-12-09',
            method: 'bank_transfer',
            documentNumber: 'PC-10',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(
        const AccountantOperatingRequestCreated(
          CreateOperatingRequestInput(
            category: 'rent',
            payee: 'Chủ mặt bằng',
            description: 'Thuê cơ sở phụ',
            amount: 15000000,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(
        const AccountantOperatingExpenseRecorded(
          RecordOperatingExpenseInput(
            requestId: 'opreq-1',
            paidAt: '2026-12-09',
            method: 'bank_transfer',
            documentNumber: 'PC-11',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      bloc.add(const AccountantExpensesMonthChanged(_jan2027));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.month, _jan2027);
    });

    test('AccountingOpsRepositoryImpl maps malformed JSON cleanly & StatusHelpers cover all branches', () async {
      final client = _MockApiClient();
      when(
        () => client.get(
          any(),
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => 'corrupt_non_map_payload');
      when(
        () => client.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
        ),
      ).thenThrow(const AppException(ConflictFailure()));

      final repo = AccountingOpsRepositoryImpl(client, idempotencyKeyGenerator: () => 'fixed-idem');
      expect((await repo.getAccountingPeriod('2026-12')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getFinanceReport('12-2026')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getProcurementOverview('12-2026')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getAccountingSummary('2026-12')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getFinanceClassrooms()).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getInvoices(periodKey: '12-2026')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getDebtReport(periodKey: '12-2026')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getFeeSchedules('12-2026')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getRefundRequests()).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getPayrollByMonth(month: 12, year: 2026)).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getExpenseOrders()).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getPurchaseExpenses('12-2026')).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getOperatingExpenseRequests()).failureOrNull, isA<MalformedResponseFailure>());
      expect((await repo.getOperatingExpenses('2026-12')).failureOrNull, isA<MalformedResponseFailure>());
      expect(
        (await repo.getCashbook(fromDateKey: '2026-12-01', toDateKey: '2026-12-31')).failureOrNull,
        isA<MalformedResponseFailure>(),
      );
      expect((await repo.getPayrollAuditLogs()).failureOrNull, isA<MalformedResponseFailure>());
      expect(
        (await repo.recordPayment(const RecordPaymentInput(invoiceId: 'inv-1', amount: 100000, method: 'cash')))
            .failureOrNull,
        isA<ConflictFailure>(),
      );

      // AccountingMonth & AccountingStatusHelpers exhaustive branch checks
      expect(AccountingMonth.tryParseMonthKey('2026-12'), _dec2026);
      expect(AccountingMonth.tryParseMonthKey('2026-13'), isNull);
      expect(AccountingMonth.tryParseMonthKey(null), isNull);
      expect(_dec2026.next(), _jan2027);
      expect(_jan2027.previous(), _dec2026);
      expect(_dec2026.fromDateKey, '2026-12-01');
      expect(_dec2026.toDateKey, '2026-12-31');

      for (final st in ['draft', 'reviewed', 'confirmed', 'paid', 'other']) {
        expect(AccountingStatusHelpers.payrollStatus(st).$1, isNotEmpty);
      }
      for (final st in ['pending', 'approved', 'paid', 'rejected', 'other']) {
        expect(AccountingStatusHelpers.requestStatus(st).$1, isNotEmpty);
      }
      for (final st in ['matched', 'difference', 'stale', 'needs_review', 'other']) {
        expect(AccountingStatusHelpers.reconciliationStatus(st).$1, isNotEmpty);
      }
      for (final m in ['cash', 'bank_transfer', 'ewallet', 'other']) {
        expect(AccountingStatusHelpers.paymentMethodLabel(m), isNotEmpty);
      }
      for (final cat in ['utilities', 'rent', 'maintenance', 'services', 'other']) {
        expect(AccountingStatusHelpers.operatingCategoryLabel(cat), isNotEmpty);
      }
      for (final src in ['tuition', 'tuition_refund', 'purchase', 'operating', 'payroll', 'other']) {
        expect(AccountingStatusHelpers.cashbookSourceLabel(src), isNotEmpty);
      }
      for (final adj in ['discount', 'surcharge', 'refund', 'other']) {
        expect(AccountingStatusHelpers.adjustmentType(adj).$1, isNotEmpty);
      }
      for (final rt in ['finance', 'hr', 'attendance', 'student', 'class', 'custom']) {
        expect(AccountingStatusHelpers.reportTypeLabel(rt), isNotEmpty);
      }
      for (final rp in ['daily', 'weekly', 'monthly', 'quarterly', 'yearly', 'custom']) {
        expect(AccountingStatusHelpers.reportPeriodLabel(rp), isNotEmpty);
      }
      for (final pa in ['close', 'reopen', '', 'lock']) {
        expect(AccountingStatusHelpers.periodActionLabel(pa).$1, isNotEmpty);
      }
      for (final ac in ['overdue_debt', 'cashbook', 'reconciliation', 'period', 'payroll', 'expenses', '', 'x']) {
        expect(AccountingStatusHelpers.alertCategoryLabel(ac), isNotEmpty);
      }
      for (final op in ['read', 'change', 'export', 'blocked', '', 'other']) {
        expect(AccountingStatusHelpers.auditOperationLabel(op), isNotEmpty);
      }
      for (final rl in [
        'admin',
        'principal',
        'vice_principal',
        'accountant',
        'hr',
        'teacher',
        'chef',
        'guard',
        '',
        'guest',
      ]) {
        expect(AccountingStatusHelpers.actorRoleLabel(rl), isNotEmpty);
      }
      expect(AccountingStatusHelpers.parseVnd('3.200.000 ₫'), 3200000);
      expect(AccountingStatusHelpers.parseVnd('   '), 0);
      expect(AccountingStatusHelpers.parseVnd('-500'), isNull);

      final cashTx = transactionItemFromCashbook(
        const CashbookLedgerEntry(
          id: 'cb-9',
          source: 'tuition',
          direction: 'in',
          amount: 4300000,
          method: 'bank_transfer',
          party: 'PH Bé Ngọc',
        ),
      );
      expect(cashTx.isInflow, isTrue);
      final refundTx = transactionItemFromRefund(_approvedRefund);
      expect(refundTx.kind, AccountantTxKind.refund);

      // Cashbook events, tuition events, inputs & entity value equality coverage
      expect(const AccountantCashbookStarted(month: _dec2026).props, [_dec2026, true]);
      expect(const AccountantCashbookStarted(month: _dec2026, includePayrollAudit: false).props, [_dec2026, false]);
      expect(const AccountantCashbookMonthChanged(_dec2026).props, [_dec2026]);
      expect(const AccountantCashbookSegmentChanged(CashbookSegment.audit).props, [CashbookSegment.audit]);
      expect(const AccountantCashbookRefreshed().props, isEmpty);
      expect(const AccountantCashbookMoreEntriesLoaded().props, isEmpty);
      expect(const AccountantAuditMoreLoaded().props, isEmpty);
      const reconInput = DailyReconciliationInput(
        workDate: '2026-12-09',
        actual: CashMethodTotals.empty,
        evidenceReference: 'BB-09',
      );
      expect(const AccountantReconciliationSaved(reconInput).props, [reconInput]);

      expect(const AccountantTuitionStarted(month: _dec2026).props, [_dec2026]);
      expect(const AccountantTuitionMonthChanged(_dec2026).props, [_dec2026]);
      expect(const AccountantTuitionSegmentChanged(TuitionSegment.refunds).props, [TuitionSegment.refunds]);
      expect(const AccountantTuitionRefreshed(clearFilters: true).props, [true, false]);
      expect(const AccountantTuitionClassroomChanged('cls-a').props, ['cls-a']);
      expect(const AccountantTuitionStatusFilterChanged('overdue').props, ['overdue']);
      expect(const AccountantTuitionSearchChanged('Khôi').props, ['Khôi']);
      expect(const AccountantTuitionBulkPreviewCleared().props, isEmpty);
      expect(const AccountantTuitionDebtReminded(overdueOnly: true).props, [true]);
      expect(const AccountantTuitionFeeScheduleDeleted('sch-1').props, ['sch-1']);
      expect(const AccountantTuitionPaymentsLoaded('inv-1').props, ['inv-1']);
      expect(const AccountantTuitionReceiptLoaded('pay-1').props, ['pay-1']);
      expect(
        const AccountantTuitionBulkPreviewed(
          BulkTuitionInput(
            period: '12-2026',
            tuitionBase: 1,
            mealFee: 1,
            busFee: 0,
            extraFee: 0,
            discount: 0,
            dueDateKey: '2026-12-25',
          ),
        ).props,
        isNotEmpty,
      );
      expect(
        const AccountantTuitionBulkCreated(
          BulkTuitionInput(
            period: '12-2026',
            tuitionBase: 1,
            mealFee: 1,
            busFee: 0,
            extraFee: 0,
            discount: 0,
            dueDateKey: '2026-12-25',
          ),
        ).props,
        isNotEmpty,
      );
      expect(
        const AccountantTuitionPaymentRecorded(RecordPaymentInput(invoiceId: 'i', amount: 1, method: 'cash')).props,
        isNotEmpty,
      );
      expect(
        const AccountantTuitionAdjusted(
          InvoiceAdjustmentInput(invoiceId: 'i', type: 'discount', amount: 1, reason: 'r'),
        ).props,
        isNotEmpty,
      );
      expect(
        const AccountantTuitionFeeScheduleSaved(
          FeeScheduleInput(
            period: '12-2026',
            tuitionBase: 1,
            mealFee: 1,
            busFee: 0,
            extraFee: 0,
            discount: 0,
            dueDateKey: '2026-12-25',
          ),
        ).props,
        isNotEmpty,
      );
      expect(
        const AccountantTuitionRefundCreated(CreateRefundInput(invoiceId: 'i', amount: 1, reason: 'r')).props,
        isNotEmpty,
      );
      expect(
        const AccountantTuitionRefundPaid(
          PayRefundInput(refundId: 'r', paidDate: '2026-12-09', method: 'cash', documentNumber: 'd'),
        ).props,
        isNotEmpty,
      );

      expect(_overdueInvoice.props, isNotEmpty);
      expect(_sampleSchedule.props, isNotEmpty);
      expect(_samplePayment.props, isNotEmpty);
      expect(_sampleReceipt.props, isNotEmpty);
      expect(_approvedRefund.props, isNotEmpty);
      expect(_sampleOrder.props, isNotEmpty);
      expect(_samplePurchaseRecord.props, isNotEmpty);
      expect(_approvedOpRequest.props, isNotEmpty);
      expect(_sampleOperatingRecord.props, isNotEmpty);
      expect(_draftPayroll.props, isNotEmpty);
      expect(_openPeriod.props, isNotEmpty);
      expect(cashTx.props, isNotEmpty);
      expect(
        const InvoiceAdjustmentRecord(id: 'a1', invoiceId: 'i1', type: 'discount', amount: 100, reason: 'r').props,
        isNotEmpty,
      );
      expect(
        const SavedPeriodicReport(
          id: 'r1',
          reportType: 'finance',
          period: 'monthly',
          periodValue: '12-2026',
          generatedByName: 'KT',
          status: 'published',
        ).props,
        isNotEmpty,
      );
      expect(
        const FinancialAlertItem(
          id: 'al-1',
          severity: FinancialAlertSeverity.high,
          category: 'debt',
          title: 't',
          detail: 'd',
          target: FinancialAlertTarget.tuition,
        ).props,
        isNotEmpty,
      );
    });
  });
}
