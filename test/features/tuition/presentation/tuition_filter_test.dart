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
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_list_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_list_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockTuitionBloc extends MockBloc<TuitionListEvent, TuitionListState> implements TuitionListBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

void main() {
  late _MockTuitionBloc tuitionBloc;
  late _MockChildBloc childBloc;

  setUp(() async {
    await sl.reset();
    tuitionBloc = _MockTuitionBloc();
    childBloc = _MockChildBloc();
    sl.registerFactory<TuitionListBloc>(() => tuitionBloc);
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Lớp Mầm 1')],
        selectedId: 's1',
      ),
    );
  });

  tearDown(sl.reset);

  testWidgets('P10: TuitionListPage lọc Chưa đóng / Đã đóng và hiện AppFilterEmptyState khi rỗng', (tester) async {
    when(() => tuitionBloc.state).thenReturn(
      const TuitionListState(
        status: LoadStatus.success,
        studentId: 's1',
        invoices: [
          TuitionInvoice(
            id: 'inv1',
            studentId: 's1',
            period: '12-2026',
            totalAmount: 3500000,
            paidAmount: 0,
            status: 'unpaid',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ChildSelectorBloc>.value(value: childBloc, child: const TuitionListPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Đã đóng (0)'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Đã đóng (0)'));
    await tester.pumpAndSettle();

    expect(find.text('Không có hóa đơn phù hợp bộ lọc'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Xóa bộ lọc'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();

    expect(find.text('Không có hóa đơn phù hợp bộ lọc'), findsNothing);
  });

  testWidgets('STT 30 & P-09: TuitionListPage định dạng kỳ MM/YYYY, mặc định kỳ nợ và có chip Tất cả các kỳ', (
    tester,
  ) async {
    when(() => tuitionBloc.state).thenReturn(
      const TuitionListState(
        status: LoadStatus.success,
        studentId: 's1',
        invoices: [
          TuitionInvoice(
            id: 'inv2',
            studentId: 's1',
            period: '2026-11',
            totalAmount: 4000000,
            paidAmount: 4000000,
            status: 'paid',
          ),
          TuitionInvoice(
            id: 'inv1',
            studentId: 's1',
            period: '2026-12',
            totalAmount: 4500000,
            paidAmount: 1500000,
            status: 'partial',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ChildSelectorBloc>.value(value: childBloc, child: const TuitionListPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tất cả các kỳ'), findsOneWidget);
    expect(find.text('12/2026'), findsOneWidget);
    expect(find.text('11/2026'), findsOneWidget);
    expect(find.text('Tổng phải đóng'), findsOneWidget);
    expect(find.text('Đã đóng'), findsOneWidget);
    expect(find.text('Tổng số tiền còn phải đóng'), findsOneWidget);
    // Mặc định chọn kỳ còn nợ (12/2026 -> còn lại 3.000.000).
    expect(find.textContaining('3.000.000'), findsWidgets);

    // Chọn kỳ 11/2026 -> chỉ còn hóa đơn Kỳ 11/2026.
    await tester.tap(find.text('11/2026'));
    await tester.pumpAndSettle();
    final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Kỳ 11/2026'), 180, scrollable: listScrollable);
    expect(find.textContaining('Đã đóng:'), findsWidgets);
    expect(find.text('Kỳ 11/2026'), findsOneWidget);
    expect(find.text('Kỳ 12/2026'), findsNothing);

    // Kết hợp chọn trạng thái Chưa đóng (0) trong kỳ 11/2026 -> rỗng và ẩn tổng hợp.
    await tester.ensureVisible(find.text('Chưa đóng (0)'));
    await tester.tap(find.text('Chưa đóng (0)'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Không có hóa đơn phù hợp bộ lọc'), 150, scrollable: listScrollable);
    expect(find.text('Không có hóa đơn phù hợp bộ lọc'), findsOneWidget);

    // C-06: Chọn lại Tất cả các kỳ + lọc Đã đóng (1) -> tổng hợp 3 số tiền phản ánh đúng tập đã lọc (4.000.000, còn lại 0).
    await tester.scrollUntilVisible(find.text('Tất cả các kỳ'), -200, scrollable: listScrollable);
    await tester.tap(find.text('Tất cả các kỳ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đã đóng (1)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('4.000.000'), findsWidgets);
    expect(find.textContaining('3.000.000'), findsNothing);
    await tester.scrollUntilVisible(find.text('Còn lại theo bộ lọc'), -160, scrollable: listScrollable);
    expect(find.text('Đã hoàn tất các khoản học phí'), findsNothing);
    expect(find.text('1 hóa đơn chưa đóng đủ'), findsOneWidget);
  });
}
