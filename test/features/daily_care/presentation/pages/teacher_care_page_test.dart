import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/teacher_care_history_page.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/teacher_care_page.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/sleep_time_helper.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/student_daily_report_sheet.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherCareBloc extends MockBloc<TeacherCareEvent, TeacherCareState> implements TeacherCareBloc {}

class _MockStudentDailyReportBloc extends MockBloc<StudentDailyReportEvent, StudentDailyReportState>
    implements StudentDailyReportBloc {}

const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 2);
const _student = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01', classroomId: 'c1');

void main() {
  late _MockClassSelectorBloc classBloc;
  late _MockTeacherCareBloc careBloc;

  setUpAll(() {
    registerFallbackValue(const TeacherCareRefreshed());
    registerFallbackValue(const ClassSelectorRefreshed());
    registerFallbackValue(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-11-30'));
    registerFallbackValue(const StudentDailyReportSubmitted(CareContent()));
  });

  setUp(() {
    classBloc = _MockClassSelectorBloc();
    careBloc = _MockTeacherCareBloc();
    when(() => classBloc.state)
        .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));
  });

  Widget buildApp({Widget child = const TeacherCareView()}) => MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ClassSelectorBloc>.value(value: classBloc),
        BlocProvider<TeacherCareBloc>.value(value: careBloc),
      ],
      child: child,
    ),
  );

  testWidgets('hiển thị form 4 mục, học sinh, mở preview và yêu cầu xác nhận gửi tới đúng phụ huynh', (tester) async {
    const draft = CareReportDraft(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      content: CareContent(activities: 'Hát múa'),
      notes: {'s1': 'Bé ăn ngon'},
    );
    when(() => careBloc.state).thenReturn(
      const TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        students: [_student],
        draft: draft,
        baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.text('Xem trước'), findsOneWidget);

    await tester.tap(find.text('Xem trước'));
    await tester.pumpAndSettle();
    expect(find.text('Xem trước sổ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Bé ăn ngon'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Bé ăn ngon'), findsWidgets);

    await tester.tap(find.text('Gửi sổ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lưu ý riêng chỉ gửi tới phụ huynh của bé đó'), findsOneWidget);
  });

  testWidgets('P2-18: bấm Hoàn tác thay đổi phải hiện hộp thoại xác nhận trước khi gửi TeacherCareDraftDiscarded', (
    tester,
  ) async {
    const draft = CareReportDraft(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      content: CareContent(activities: 'Hát múa'),
    );
    when(() => careBloc.state).thenReturn(
      const TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        students: [_student],
        draft: draft,
        baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();

    expect(find.text('Hoàn tác thay đổi?'), findsOneWidget);
    expect(find.text('Bỏ các thay đổi chưa gửi của ngày này.'), findsOneWidget);
    verifyNever(() => careBloc.add(const TeacherCareDraftDiscarded()));

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    verifyNever(() => careBloc.add(const TeacherCareDraftDiscarded()));

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();
    verify(() => careBloc.add(const TeacherCareDraftDiscarded())).called(1);
  });

  testWidgets('P2-20: lỗi khi refresh hiển thị SnackBar trên TeacherCareView', (tester) async {
    const refreshing = TeacherCareState(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      status: LoadStatus.refreshing,
      students: [_student],
      draft: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
    );
    const failed = TeacherCareState(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      status: LoadStatus.success,
      students: [_student],
      draft: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      failure: ServerFailure(statusCode: 500, message: 'Không thể tải lại sổ chăm sóc'),
    );
    whenListen(careBloc, Stream<TeacherCareState>.fromIterable([refreshing, failed]), initialState: refreshing);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Không thể tải lại sổ chăm sóc'), findsOneWidget);
  });

  testWidgets('P2-18: TeacherCareView chặn rời trang khi đang dirty và hiện hộp thoại xác nhận', (tester) async {
    const draft = CareReportDraft(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      content: CareContent(meals: 'Ăn hết bát'),
    );
    when(() => careBloc.state).thenReturn(
      const TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        students: [_student],
        draft: draft,
        baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                      BlocProvider<TeacherCareBloc>.value(value: careBloc),
                    ],
                    child: const TeacherCareView(),
                  ),
                ),
              ),
              child: const Text('Mở sổ lớp'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở sổ lớp'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);
    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();

    verify(() => careBloc.add(const TeacherCareDraftDiscarded())).called(1);
    expect(find.text('Mở sổ lớp'), findsOneWidget);
  });

  testWidgets('63.4: TeacherCareView hiển thị AppUnknownWriteState yêu cầu tải lại khi TimeoutFailure', (tester) async {
    when(() => careBloc.state).thenReturn(
      const TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        students: [_student],
        draft: CareReportDraft(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          content: CareContent(meals: 'Ăn hết'),
        ),
        baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    expect(find.text('Tải lại trạng thái'), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => careBloc.add(const TeacherCareRefreshed())).called(1);
  });

  testWidgets('61 & 63: StudentDailyReportSheet có PopScope, bước Xem trước gửi phụ huynh và AppUnknownWriteState', (
    tester,
  ) async {
    final personalBloc = _MockStudentDailyReportBloc();
    when(() => personalBloc.state)
        .thenReturn(const StudentDailyReportState(studentId: 's1', dateKey: '2026-11-30', status: LoadStatus.success));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () => showStudentDailyReportSheet(
                ctx,
                studentId: 's1',
                studentName: 'Bé Gia Hân',
                dateKey: '2026-11-30',
                bloc: personalBloc,
              ),
              child: const Text('Mở nhật ký bé'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở nhật ký bé'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Bé tập vẽ hoa hướng dương');
    await tester.pumpAndSettle();

    // Bấm đóng khi có thay đổi chưa lưu → hiện hộp thoại cảnh báo PopScope.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    // Chuyển sang bước Xem trước trước khi lưu.
    await tester.tap(find.text('Xem trước'));
    await tester.pumpAndSettle();
    expect(find.text('Xem trước nội dung gửi phụ huynh'), findsOneWidget);
    expect(find.textContaining('Sổ bé của phụ huynh bé Bé Gia Hân'), findsOneWidget);

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    verify(
      () => personalBloc.add(const StudentDailyReportSubmitted(CareContent(activities: 'Bé tập vẽ hoa hướng dương'))),
    ).called(1);
  });

  testWidgets('62.1 & 62.3: TeacherCareHistoryView lọc theo ngày và báo rõ khi ngày chọn chưa có báo cáo', (
    tester,
  ) async {
    when(() => careBloc.state).thenReturn(
      TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        reports: [
          ClassCareReport(
            id: 'r1',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            dateKey: '2025-01-02',
            content: const CareContent(activities: 'Tập thể dục buổi sáng'),
            recordedByName: 'Cô Mai',
            sentAt: DateTime(2025, 1, 2, 16),
          ),
        ],
      ),
    );

    await tester.pumpWidget(buildApp(child: const TeacherCareHistoryView()));
    await tester.pumpAndSettle();

    expect(find.text('Tập thể dục buổi sáng'), findsOneWidget);

    // Chuyển ngày lùi 1 ngày (hôm qua chưa có báo cáo) → hiển thị rdCareHistoryEmptyForDate & nút Xem tất cả ngày.
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Chưa có báo cáo chăm sóc nào được lưu cho ngày đã chọn.'), findsOneWidget);
    expect(find.text('Xem tất cả ngày'), findsWidgets);

    await tester.tap(find.text('Xem tất cả ngày').first);
    await tester.pumpAndSettle();
    expect(find.text('Tập thể dục buổi sáng'), findsOneWidget);
  });

  testWidgets('UI/A11y: TeacherCareView không tràn ở màn 320dp @ 200% chữ (Dark mode) và hỗ trợ tìm bé không dấu', (
    tester,
  ) async {
    final roster = [
      const StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01', classroomId: 'c1'),
      for (var i = 2; i <= 8; i++)
        StudentSummary(id: 's$i', fullName: 'Bé Mầm Non $i', studentCode: 'HS0$i', classroomId: 'c1'),
    ];
    when(() => careBloc.state).thenReturn(
      TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        students: roster,
        dietaryAlerts: const ClassroomDietaryAlerts(
          classroomName: 'Lớp Mầm 1',
          count: 1,
          blockedAllergens: ['Tôm'],
          alerts: [
            StudentDietaryAlert(
              studentId: 's1',
              studentName: 'Bé Gia Hân',
              allergies: [StudentAllergyItem(allergen: 'Tôm', severity: 'severe')],
            ),
          ],
        ),
        draft: const CareReportDraft(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          content: CareContent(activities: 'Xếp hình gỗ', meals: 'Ăn hết suất'),
          notes: {'s1': 'Bé ăn súp gà thay cháo tôm'},
        ),
        baseline: const CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      ),
    );

    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 568), textScaler: TextScaler.linear(2.0)),
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.dark),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherCareBloc>.value(value: careBloc),
            ],
            child: const TeacherCareView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final scroll = find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('teacher_care_toggle_students')),
      220,
      scrollable: scroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('teacher_care_toggle_students')));
    await tester.pumpAndSettle();

    // Tìm nhanh không dấu sau khi mở rộng danh sách lớp đông
    final searchField = find.widgetWithText(TextField, 'Tìm tên hoặc mã học sinh...');
    await tester.scrollUntilVisible(searchField, -180, scrollable: scroll);
    await tester.enterText(searchField, 'gia han');
    await tester.pumpAndSettle();
    expect(find.text('Bé Gia Hân'), findsAtLeastNWidgets(1));
    expect(find.text('Bé Mầm Non 8'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SleepTimeRangeSheet hỗ trợ chọn nhanh khung giờ ngủ trưa phổ biến 1 chạm', (tester) async {
    String? inserted;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () async => inserted = await showSleepTimeRangeSheet(ctx),
              child: const Text('Chọn giờ ngủ'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Chọn giờ ngủ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('12:00 – 14:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chèn giờ ngủ'));
    await tester.pumpAndSettle();

    expect(inserted, '12:00 – 14:00 (2 giờ 0 phút)');
  });

  testWidgets(
    'FR-002: CareAllergyCallout và CarePreviewSheet tra tên học sinh từ danh sách lớp khi alert thiếu studentName',
    (tester) async {
      when(() => careBloc.state).thenReturn(
        const TeacherCareState(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          status: LoadStatus.success,
          students: [
            StudentSummary(id: 's1', fullName: 'Nguyễn Ngọc Bảo Hân', studentCode: 'HS01', classroomId: 'c1'),
            StudentSummary(id: 's2', fullName: 'Trần Minh Khôi', studentCode: 'HS02', classroomId: 'c1'),
          ],
          dietaryAlerts: ClassroomDietaryAlerts(
            classroomName: 'Lớp Mầm 1',
            count: 2,
            alerts: [
              StudentDietaryAlert(
                studentId: 's1',
                studentName: '',
                allergies: [StudentAllergyItem(allergen: 'Tôm', severity: 'severe')],
              ),
              StudentDietaryAlert(
                studentId: 's2',
                studentName: 'Trần Minh Khôi',
                allergies: [StudentAllergyItem(allergen: 'Sữa bò', severity: 'moderate')],
              ),
            ],
          ),
          draft: CareReportDraft(
            classroomId: 'c1',
            dateKey: '2026-11-30',
            content: CareContent(meals: 'Bé ăn hết suất súp gà'),
          ),
          baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
        ),
      );

      await tester.pumpWidget(buildApp(child: const TeacherCareView()));
      await tester.pumpAndSettle();

      // Trên màn chính Bữa ăn, bé thiếu studentName trong payload dị ứng vẫn hiện đầy đủ họ tên từ danh sách lớp.
      expect(find.text('Nguyễn Ngọc Bảo Hân'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('Xem trước'));
      await tester.pumpAndSettle();

      // Trên sheet Xem trước, tóm tắt dị ứng ghép đủ hai tên không bị dấu phẩy treo đầu dòng.
      expect(find.text('Nguyễn Ngọc Bảo Hân, Trần Minh Khôi'), findsOneWidget);
      expect(find.text(', Trần Minh Khôi'), findsNothing);
    },
  );
}
