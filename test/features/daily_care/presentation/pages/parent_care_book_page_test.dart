import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/parent_care_book_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentCareBloc extends MockBloc<ParentCareEvent, ParentCareState> implements ParentCareBloc {}

const _child = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Lớp Mầm 1');

void main() {
  late _MockChildSelectorBloc childBloc;
  late _MockParentCareBloc careBloc;

  setUpAll(() {
    registerFallbackValue(const ParentCareRefreshed());
    registerFallbackValue(const ParentCareFilterChanged(null));
    registerFallbackValue(const ChildSelectorRefreshed());
  });

  setUp(() {
    childBloc = _MockChildSelectorBloc();
    careBloc = _MockParentCareBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 's1'));
  });

  Widget buildApp() => MaterialApp(
    theme: AppTheme.build(RoleTheme.parent, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ChildSelectorBloc>.value(value: childBloc),
        BlocProvider<ParentCareBloc>.value(value: careBloc),
      ],
      child: const ParentCareBookView(),
    ),
  );

  testWidgets('hiển thị sổ lớp, lưu ý riêng của bé, lỗi nguồn độc lập và KHÔNG hiển thị ảnh', (tester) async {
    when(() => careBloc.state).thenReturn(
      const ParentCareState(
        studentId: 's1',
        classroomId: 'c1',
        status: LoadStatus.success,
        classReports: [
          ClassCareReport(
            id: 'r1',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            dateKey: '2026-11-30',
            content: CareContent(activities: 'Tập vẽ', meals: 'Ăn hết bát', sleep: 'Ngủ 2h', health: 'Tốt'),
            studentNotes: [StudentCareNote(studentId: 's1', studentName: 'Bé Gia Hân', note: 'Con rất ngoan')],
            recordedByName: 'Cô Mai',
          ),
        ],
        personalFailure: ServerFailure(statusCode: 500),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Bé Gia Hân'), findsOneWidget);
    expect(find.text('Tập vẽ'), findsOneWidget);
    expect(find.text('Ăn hết bát'), findsOneWidget);
    expect(find.text('Con rất ngoan'), findsOneWidget);
    expect(find.text('Không tải được nhật ký riêng của bé'), findsOneWidget);
    // Cho phép icon UI PNG nội bộ (AssetImage), tuyệt đối KHÔNG hiển thị ảnh chụp/mạng (NetworkImage).
    final nonAssetImages = tester.widgetList<Image>(find.byType(Image)).where((img) => img.image is! AssetImage);
    expect(nonAssetImages, isEmpty);
  });

  testWidgets('P-04: hôm nay trống hiện thông báo trung thực kèm nút 1 chạm chuyển sang Lịch sử (không mượn hôm qua)', (
    tester,
  ) async {
    when(() => careBloc.state).thenReturn(
      const ParentCareState(
        studentId: 's1',
        classroomId: 'c1',
        status: LoadStatus.success,
        filterDateKey: '2026-11-30',
        filterInitialized: true,
        classReports: [
          ClassCareReport(
            id: 'r-prev',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            dateKey: '2026-11-29',
            content: CareContent(meals: 'Bữa ăn hôm qua'),
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ParentCareBloc>.value(value: careBloc),
          ],
          child: ParentCareBookView(clock: () => DateTime(2026, 11, 30, 10)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hôm nay'), findsOneWidget);
    expect(find.text('Hôm qua'), findsOneWidget);
    expect(find.text('Chọn ngày'), findsOneWidget);
    expect(find.text('Lịch sử'), findsOneWidget);
    expect(find.text('Hôm nay chưa có sổ'), findsOneWidget);
    expect(find.text('Bữa ăn hôm qua'), findsNothing);

    await tester.tap(find.text('Xem lịch sử'));
    verify(() => careBloc.add(const ParentCareFilterChanged(null))).called(1);
  });
}
