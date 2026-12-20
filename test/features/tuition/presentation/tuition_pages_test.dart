import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_detail_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_list_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_receipt_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_detail_page.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_list_page.dart';
import 'package:school_mobile/features/tuition/presentation/widgets/tuition_cards.dart';
import 'package:school_mobile/features/tuition/presentation/widgets/tuition_receipt_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockTuitionListBloc extends MockBloc<TuitionListEvent, TuitionListState> implements TuitionListBloc {}

class _MockTuitionDetailBloc extends MockBloc<TuitionDetailEvent, TuitionDetailState> implements TuitionDetailBloc {}

class _MockTuitionReceiptBloc extends MockBloc<TuitionReceiptEvent, TuitionReceiptState>
    implements TuitionReceiptBloc {}

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');

final _invoice = TuitionInvoice(
  id: 'inv-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
  period: '11-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  additionalItems: const [AdditionalFeeItem(name: 'Ngoại khóa', amount: 200000)],
  discount: 100000,
  totalAmount: 4400000,
  paidAmount: 2000000,
  status: 'partial',
  dueDate: DateTime.utc(2026, 11, 25),
);

final _payment = TuitionPayment(
  id: 'pay-1',
  invoiceId: 'inv-1',
  receiptNumber: 'PT-202611-0001',
  amount: 2000000,
  method: 'bank_transfer',
  paidAt: DateTime.utc(2026, 11, 20, 3),
);

final _receipt = TuitionReceipt(
  receiptNumber: 'PT-202611-0001',
  amount: 2000000,
  method: 'bank_transfer',
  txnRef: 'VCB-99887766',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
  period: '11-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 300000,
  additionalItems: const [AdditionalFeeItem(name: 'Đồng phục mùa đông', amount: 200000)],
  discount: 100000,
  paidAt: DateTime.utc(2026, 11, 20, 3),
);

Widget _wrap(Widget child, {required ChildSelectorBloc childBloc}) {
  return BlocProvider<ChildSelectorBloc>.value(
    value: childBloc,
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: child,
    ),
  );
}

void main() {
  late _MockChildSelectorBloc childBloc;
  late _MockTuitionListBloc listBloc;
  late _MockTuitionDetailBloc detailBloc;
  late _MockTuitionReceiptBloc receiptBloc;

  setUpAll(() {
    registerFallbackValue(const TuitionListStarted('stu-1'));
    registerFallbackValue(const TuitionDetailStarted(invoiceId: 'inv-1'));
    registerFallbackValue(const TuitionReceiptStarted('pay-1'));
  });

  setUp(() async {
    await sl.reset();
    childBloc = _MockChildSelectorBloc();
    listBloc = _MockTuitionListBloc();
    detailBloc = _MockTuitionDetailBloc();
    receiptBloc = _MockTuitionReceiptBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    sl
      ..registerFactory<TuitionListBloc>(() => listBloc)
      ..registerFactory<TuitionDetailBloc>(() => detailBloc)
      ..registerFactory<TuitionReceiptBloc>(() => receiptBloc);
  });

  tearDown(() async => sl.reset());

  testWidgets('TuitionListPage hiển thị tổng còn phải đóng, danh sách hóa đơn và KHÔNG có nút thanh toán', (
    tester,
  ) async {
    when(() => listBloc.state).thenReturn(
      TuitionListState(
        status: LoadStatus.success,
        studentId: 'stu-1',
        invoices: [_invoice],
        lastUpdated: DateTime.utc(2026, 11, 30, 4),
      ),
    );

    await tester.pumpWidget(_wrap(const TuitionListPage(), childBloc: childBloc));
    await tester.pumpAndSettle();

    expect(find.text('Còn phải đóng'), findsOneWidget);
    final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Kỳ 11-2026'), 180, scrollable: listScrollable);
    expect(find.text('Kỳ 11-2026'), findsOneWidget);
    expect(find.text('Thanh toán một phần'), findsOneWidget);
    expect(find.text('Quá hạn'), findsOneWidget);
    // SECURITY: chỉ đọc — không có nút thanh toán.
    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('Thanh toán ngay'), findsNothing);
  });

  testWidgets('TuitionInvoiceCard chỉ hiển thị chip Quá hạn khi hóa đơn còn nợ và quá hạn', (tester) async {
    final paidOverdueDate = TuitionInvoice(
      id: 'inv-paid',
      studentId: 'stu-1',
      period: '10-2026',
      totalAmount: 4000000,
      paidAmount: 4000000,
      status: 'paid',
      dueDate: DateTime.utc(2026, 10, 20),
    );
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Column(
            children: [
              TuitionInvoiceCard(invoice: _invoice, onTap: () {}, now: DateTime.utc(2026, 11, 30, 4)),
              TuitionInvoiceCard(invoice: paidOverdueDate, onTap: () {}, now: DateTime.utc(2026, 11, 30, 4)),
            ],
          ),
        ),
        childBloc: childBloc,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quá hạn'), findsOneWidget);
    expect(find.text('Đã thanh toán'), findsOneWidget);
  });

  testWidgets('TuitionDetailPage hiển thị chi tiết khoản và chạm payment mở bottom sheet biên lai', (tester) async {
    when(() => detailBloc.state).thenReturn(
      TuitionDetailState(
        status: LoadStatus.success,
        invoiceId: 'inv-1',
        studentId: 'stu-1',
        invoice: _invoice,
        paymentsStatus: LoadStatus.success,
        payments: [_payment],
        adjustmentsStatus: LoadStatus.empty,
        lastUpdated: DateTime.utc(2026, 11, 30, 4),
      ),
    );
    when(() => receiptBloc.state)
        .thenReturn(TuitionReceiptState(status: LoadStatus.success, paymentId: 'pay-1', receipt: _receipt));

    await tester.pumpWidget(
      _wrap(
        TuitionDetailPage(invoiceId: 'inv-1', initialInvoice: _invoice),
        childBloc: childBloc,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Học phí cơ bản'), findsOneWidget);
    expect(find.text('Ngoại khóa'), findsOneWidget);
    expect(find.text('Quá hạn'), findsOneWidget);

    final receiptLink = find.text('Chạm để xem biên lai');
    await tester.scrollUntilVisible(receiptLink, 300);
    await tester.ensureVisible(receiptLink);
    await tester.pumpAndSettle();
    await tester.tap(receiptLink);
    await tester.pumpAndSettle();

    expect(find.text('Biên lai thu tiền'), findsOneWidget);
    expect(find.text('VCB-99887766'), findsOneWidget);
    expect(find.text('Xe đưa đón'), findsOneWidget);
    expect(find.text('Đồng phục mùa đông'), findsOneWidget);
    // Khi receipt.totalAmount và paidAmount == null -> hiển thị "—" thay vì "0 ₫"!
    expect(find.text('—'), findsNWidgets(2));
  });

  testWidgets('P-09: TuitionReceiptSheetBody định dạng kỳ MM/YYYY và hiện "—" khi totalAmount/paidAmount null', (
    tester,
  ) async {
    final nullReceipt = TuitionReceipt(
      receiptNumber: 'PT-202612-0009',
      amount: 1500000,
      method: 'cash',
      period: '2026-12',
      paidAt: DateTime.utc(2026, 12, 1, 3),
      totalAmount: null,
      paidAmount: null,
    );
    when(() => receiptBloc.state)
        .thenReturn(TuitionReceiptState(status: LoadStatus.success, paymentId: 'pay-9', receipt: nullReceipt));

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: BlocProvider<TuitionReceiptBloc>.value(
            value: receiptBloc,
            child: const TuitionReceiptSheetBody(paymentId: 'pay-9'),
          ),
        ),
        childBloc: childBloc,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('12/2026'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.textContaining('0 ₫'), findsNothing);
  });
}
