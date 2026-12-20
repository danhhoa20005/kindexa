import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_detail_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_detail_repository.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_invoice_detail_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_pending_queue_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_quick_report_bloc.dart';

class _MockOpsRepo extends Mock implements AccountingOpsRepository {}

class _MockDetailRepo extends Mock implements AccountingDetailRepository {}

const _month = AccountingMonth(year: 2026, month: 12);

void main() {
  late _MockOpsRepo opsRepo;
  late _MockDetailRepo detailRepo;

  setUp(() {
    opsRepo = _MockOpsRepo();
    detailRepo = _MockDetailRepo();
  });

  group('AC01 AccountantOverviewBloc zero-masking bug fix', () {
    blocTest<AccountantOverviewBloc, AccountantOverviewState>(
      'giữ nguyên từng lỗi nguồn khi chỉ 1/6 lệnh thành công và KHÔNG ép null thành 0',
      build: () {
        when(() => opsRepo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));
        when(() => opsRepo.getFinanceReport('12-2026', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi finance')));
        when(() => opsRepo.getProcurementOverview('12-2026', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi procurement')));
        when(
          () => opsRepo.getDebtReport(
            periodKey: '12-2026',
            limit: 20,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi debt')));
        when(() => opsRepo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi payroll')));
        when(() => opsRepo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi summary')));
        return AccountantOverviewBloc(opsRepo, initialMonth: _month);
      },
      act: (bloc) => bloc.add(const AccountantOverviewStarted(month: _month)),
      verify: (bloc) {
        final s = bloc.state;
        expect(s.status, LoadStatus.success);
        expect(s.periodInfo?.month, '2026-12');
        expect(s.periodFailure, isNull);
        expect(s.financeReportFailure, isA<NetworkFailure>());
        expect(s.summaryFailure, isA<NetworkFailure>());
        expect(s.debtFailure, isA<NetworkFailure>());
        expect(s.procurementFailure, isA<NetworkFailure>());
        expect(s.payrollFailure, isA<NetworkFailure>());
        expect(s.hasPartialFailures, isTrue);
        expect(s.resolvedTotalBilled, isNull);
        expect(s.resolvedTotalPaid, isNull);
        expect(s.resolvedTotalRemaining, isNull);
        expect(s.resolvedTotalOutflow, isNull);
        expect(s.resolvedOverdueDebt, isNull);
      },
    );
  });

  group('AC09 & AC11 AccountantCashbookBloc pagination', () {
    blocTest<AccountantCashbookBloc, AccountantCashbookState>(
      'tải thêm bút toán sổ quỹ trang 2 và nhật ký kiểm toán lương trang 2',
      build: () {
        const entry1 = CashbookLedgerEntry(
          id: 'e-1',
          source: 'tuition',
          direction: 'in',
          amount: 2000000,
          method: 'cash',
          party: 'Bé An',
        );
        const entry2 = CashbookLedgerEntry(
          id: 'e-2',
          source: 'purchase',
          direction: 'out',
          amount: 500000,
          method: 'bank_transfer',
          party: 'PO-01',
        );
        const log1 = PayrollAuditLogEntry(
          id: 'a-1',
          source: 'payroll',
          category: 'payroll',
          operation: 'change',
          actorName: 'KT Lan',
          actorRole: 'accountant',
          action: 'reviewed',
        );
        const log2 = PayrollAuditLogEntry(
          id: 'a-2',
          source: 'payroll',
          category: 'payroll',
          operation: 'change',
          actorName: 'KT Lan',
          actorRole: 'accountant',
          action: 'paid',
        );
        when(
          () => opsRepo.getCashbook(
            fromDateKey: '2026-12-01',
            toDateKey: '2026-12-31',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            CashbookSnapshot(
              entries: [entry1],
              daily: [],
              overall: CashMethodTotals.empty,
              totalEntries: 2,
              page: 1,
              totalPages: 2,
            ),
          ),
        );
        when(
          () => opsRepo.getCashbook(
            fromDateKey: '2026-12-01',
            toDateKey: '2026-12-31',
            page: 2,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            CashbookSnapshot(
              entries: [entry2],
              daily: [],
              overall: CashMethodTotals.empty,
              totalEntries: 2,
              page: 2,
              totalPages: 2,
            ),
          ),
        );
        when(() => opsRepo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'skip')));
        when(() => opsRepo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));
        when(() => opsRepo.getPayrollAuditLogs(page: 1, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(PayrollAuditPageData(items: [log1], page: 1, pageSize: 1, total: 2)),
        );
        when(() => opsRepo.getPayrollAuditLogs(page: 2, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(PayrollAuditPageData(items: [log2], page: 2, pageSize: 1, total: 2)),
        );
        return AccountantCashbookBloc(opsRepo, initialMonth: _month);
      },
      act: (bloc) async {
        bloc.add(const AccountantCashbookStarted(month: _month));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc
          ..add(const AccountantCashbookMoreEntriesLoaded())
          ..add(const AccountantAuditMoreLoaded());
      },
      wait: const Duration(milliseconds: 60),
      verify: (bloc) {
        expect(bloc.state.cashbook?.entries.map((e) => e.id).toList(), ['e-1', 'e-2']);
        expect(bloc.state.hasMoreEntries, isFalse);
        expect(bloc.state.auditLogs.map((e) => e.id).toList(), ['a-1', 'a-2']);
        expect(bloc.state.hasMoreAudit, isFalse);
      },
    );

    blocTest<AccountantCashbookBloc, AccountantCashbookState>(
      'AC11 XN-KT1: includePayrollAudit=false bỏ qua gọi /hr/audit và ForbiddenFailure không tạo cảnh báo partialFailure',
      build: () {
        when(
          () => opsRepo.getCashbook(
            fromDateKey: '2026-12-01',
            toDateKey: '2026-12-31',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            CashbookSnapshot(
              entries: [],
              daily: [],
              overall: CashMethodTotals.empty,
              totalEntries: 0,
              page: 1,
              totalPages: 1,
            ),
          ),
        );
        when(() => opsRepo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure(message: 'skip')));
        when(() => opsRepo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));
        when(() => opsRepo.getPayrollAuditLogs(page: 1, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure(message: 'RBAC /hr/audit')));
        return AccountantCashbookBloc(opsRepo, initialMonth: _month);
      },
      act: (bloc) async {
        bloc.add(const AccountantCashbookStarted(month: _month, includePayrollAudit: false));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verifyNever(
          () => opsRepo.getPayrollAuditLogs(
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        );
        bloc.add(const AccountantCashbookStarted(month: _month, includePayrollAudit: true));
      },
      wait: const Duration(milliseconds: 40),
      verify: (bloc) {
        expect(bloc.state.payrollAuditAvailable, isFalse);
        expect(bloc.state.auditLogs, isEmpty);
      },
    );
  });

  group('AC03/AC04 AccountantInvoiceDetailBloc & AC05/AC10/AC12 companion BLoCs', () {
    blocTest<AccountantInvoiceDetailBloc, AccountantInvoiceDetailState>(
      'AC03 & AC04 tải song song điều chỉnh, thanh toán và hồ sơ học phí nhiều kỳ',
      build: () {
        when(() => detailRepo.getInvoiceAdjustments('inv-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            InvoiceAdjustmentRecord(
              id: 'adj-1',
              invoiceId: 'inv-1',
              type: 'discount',
              amount: 200000,
              reason: 'Ưu đãi',
            ),
          ]),
        );
        when(() => opsRepo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            InvoicePaymentRecord(
              id: 'p-1',
              invoiceId: 'inv-1',
              receiptNumber: 'PT-01',
              amount: 2000000,
              method: 'cash',
            ),
          ]),
        );
        when(() => detailRepo.getStudentTuition('stu-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            AccountantInvoice(
              id: 'inv-1',
              studentId: 'stu-1',
              studentName: 'Bé Gia Hân',
              classroomId: 'cls-1',
              className: 'Mầm 1',
              period: '12-2026',
              tuitionBase: 3000000,
              mealFee: 1000000,
              busFee: 0,
              extraFee: 0,
              discount: 0,
              totalAmount: 4000000,
              paidAmount: 2000000,
              status: 'partial',
            ),
          ]),
        );
        return AccountantInvoiceDetailBloc(opsRepo, detailRepo);
      },
      act: (bloc) async {
        bloc.add(const AccountantInvoiceDetailLoaded('inv-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const AccountantStudentTuitionLoaded('stu-1'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.adjustments, hasLength(1));
        expect(bloc.state.payments, hasLength(1));
        expect(bloc.state.studentInvoices, hasLength(1));
        expect(bloc.state.studentTotalRemaining, 2000000);
      },
    );

    blocTest<AccountantPendingQueueBloc, AccountantPendingQueueState>(
      'AC05 & AC10 gom đủ hàng đợi chờ giải ngân và cảnh báo trung tính từ dữ liệu thật',
      build: () {
        when(() => opsRepo.getRefundRequests(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            TuitionRefundEntry(
              id: 'rf-1',
              invoiceId: 'inv-1',
              studentName: 'Bé An',
              className: 'Mầm 1',
              period: '12-2026',
              invoicePaidAmount: 3000000,
              amount: 500000,
              reason: 'Nghỉ sớm',
              status: 'approved',
              requestedByName: 'KT Lan',
            ),
          ]),
        );
        when(() => opsRepo.getExpenseOrders(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            ExpenseOrderItem(
              id: 'po-1',
              orderCode: 'PO-01',
              supplierName: 'Thực phẩm Sạch',
              totalAmount: 5000000,
              paidAmount: 2000000,
            ),
          ]),
        );
        when(
          () => opsRepo.getOperatingExpenseRequests(
            status: 'approved',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([
            OperatingExpenseRequestItem(
              id: 'op-1',
              category: 'utilities',
              payee: 'EVN',
              description: 'Điện T12',
              amount: 3000000,
              status: 'approved',
              requestedByName: 'KT Lan',
            ),
          ]),
        );
        when(() => opsRepo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => const Result.success(
                PayrollMonthSummary(
                  totalEmployees: 1,
                  totalNet: 9000000,
                  salaryReviewCount: 1,
                  payrolls: [
                    PayrollRecord(
                      id: 'pr-1',
                      employeeId: 'e1',
                      employeeCode: 'GV01',
                      employeeName: 'Cô Mai',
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
                      lunchAllowance: 0,
                      otherAllowance: 0,
                      insuranceDeduction: 1000000,
                      advancePayment: 0,
                      otherDeduction: 0,
                      insuranceConfirmed: true,
                      deductionShortfall: 100000,
                      grossSalary: 10000000,
                      netSalary: 9000000,
                      status: 'confirmed',
                    ),
                  ],
                ),
              ),
            );
        when(
          () => opsRepo.getCashbook(
            fromDateKey: '2026-12-01',
            toDateKey: '2026-12-31',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            CashbookSnapshot(
              entries: [
                CashbookLedgerEntry(
                  id: 'c-1',
                  source: 'tuition',
                  direction: 'in',
                  amount: 1000000,
                  method: 'bank_transfer',
                  party: 'Bé An',
                  issue: 'Thiếu mã giao dịch',
                ),
              ],
              daily: [],
              overall: CashMethodTotals.empty,
              totalEntries: 1,
            ),
          ),
        );
        when(() => opsRepo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async =>
              const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'closed', sourceChanged: true)),
        );
        when(
          () => opsRepo.getDebtReport(
            periodKey: '12-2026',
            limit: 50,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            DebtReportData(items: [], totalInvoices: 2, totalDebt: 5000000, overdueDebt: 2000000),
          ),
        );
        when(() => opsRepo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            AccountingSummaryReport(
              month: '2026-12',
              period: '12-2026',
              billed: 50000000,
              paidToDate: 45000000,
              remaining: 5000000,
              overdue: 2000000,
              payrollCount: 1,
              payrollTotalNet: 9000000,
              tuitionIncome: 45000000,
              tuitionRefundOutflow: 0,
              purchaseOutflow: 0,
              operatingOutflow: 0,
              payrollOutflow: 0,
              recordedNet: 45000000,
              reconciliationDifference: 1,
            ),
          ),
        );
        return AccountantPendingQueueBloc(opsRepo);
      },
      act: (bloc) => bloc.add(const AccountantPendingQueueLoaded(_month)),
      verify: (bloc) {
        expect(bloc.state.transactions, hasLength(5));
        expect(bloc.state.alerts.map((a) => a.id).toSet(), {
          'overdue-debt',
          'cashbook-issues',
          'cashbook-reconciliation',
          'period-source-changed',
          'payroll-review-flags',
        });
        for (final a in bloc.state.alerts) {
          expect(a.title.toLowerCase(), isNot(contains('gian lận')));
          expect(a.detail.toLowerCase(), isNot(contains('gian lận')));
        }
      },
    );

    blocTest<AccountantQuickReportBloc, AccountantQuickReportState>(
      'AC12 tải so sánh 3 tháng và chi tiết báo cáo định kỳ đã lưu',
      build: () {
        for (final mk in const ['2026-12', '2026-11', '2026-10']) {
          when(() => opsRepo.getAccountingSummary(mk, cancellation: any(named: 'cancellation'))).thenAnswer(
            (_) async => Result.success(
              AccountingSummaryReport(
                month: mk,
                period: '${mk.substring(5)}-${mk.substring(0, 4)}',
                billed: 50000000,
                paidToDate: 40000000,
                remaining: 10000000,
                overdue: 0,
                payrollCount: 5,
                payrollTotalNet: 30000000,
                tuitionIncome: 40000000,
                tuitionRefundOutflow: 0,
                purchaseOutflow: 5000000,
                operatingOutflow: 2000000,
                payrollOutflow: 30000000,
                recordedNet: 3000000,
              ),
            ),
          );
        }
        when(() => opsRepo.getFinanceReport('12-2026', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'skip')));
        const report = SavedPeriodicReport(
          id: 'rep-1',
          reportType: 'finance',
          period: 'monthly',
          periodValue: '12-2026',
          generatedByName: 'KT Lan',
          status: 'draft',
          data: {'totalPaid': 40000000},
        );
        when(() => detailRepo.getSavedReports(limit: 20, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([report]));
        when(() => detailRepo.getSavedReportDetail('rep-1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(report));
        return AccountantQuickReportBloc(opsRepo, detailRepo);
      },
      act: (bloc) async {
        bloc.add(const AccountantQuickReportLoaded(_month));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const AccountantSavedReportDetailLoaded('rep-1'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.comparisons, hasLength(3));
        expect(bloc.state.savedReports, hasLength(1));
        expect(bloc.state.selectedReport?.id, 'rep-1');
      },
    );
  });
}
