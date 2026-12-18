import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/teacher_care_page.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_allergy_callout.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_preview_sheet.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_sent_banner.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/sleep_time_helper.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/teacher_care_fields_section.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/teacher_care_students_section.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:school_mobile/l10n/gen/app_localizations_vi.dart';

class _MockGetReports extends Mock implements GetClassCareReports {}

class _MockSaveReport extends Mock implements SaveClassCareReport {}

class _MockGetStudents extends Mock implements GetClassStudents {}

class _MockGetAlerts extends Mock implements GetClassroomDietaryAlerts {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherCareBloc extends MockBloc<TeacherCareEvent, TeacherCareState> implements TeacherCareBloc {}

class _MockStudentDailyReportBloc extends MockBloc<StudentDailyReportEvent, StudentDailyReportState>
    implements StudentDailyReportBloc {}

Widget _app(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

const _alerts = ClassroomDietaryAlerts(
  classroomName: 'Lớp Mầm 1',
  count: 1,
  blockedAllergens: ['Sữa bò'],
  alerts: [
    StudentDietaryAlert(
      studentId: 's1',
      studentName: 'Bé Nam',
      allergies: [StudentAllergyItem(allergen: 'Sữa bò', severity: 'severe')],
      medicalNote: 'Không dùng sữa công thức thường',
    ),
  ],
);

void main() {
  late _MockGetReports getReports;
  late _MockSaveReport saveReport;
  late _MockGetStudents getStudents;
  late _MockGetAlerts getAlerts;

  setUpAll(() {
    registerFallbackValue(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-12-03'));
  });

  setUp(() {
    getReports = _MockGetReports();
    saveReport = _MockSaveReport();
    getStudents = _MockGetStudents();
    getAlerts = _MockGetAlerts();
    when(() => getReports(any(), cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success([]));
    when(
      () => getStudents(
        classroomId: any(named: 'classroomId'),
        page: any(named: 'page'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(StudentPage(items: [], page: 1, total: 0, hasMore: false)));
  });

  blocTest<TeacherCareBloc, TeacherCareState>(
    'T03/T16: TeacherCareBloc tải cảnh báo dị ứng cùng sổ lớp',
    build: () {
      when(() => getAlerts('c1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(_alerts));
      return TeacherCareBloc(
        getReports: getReports,
        saveReport: saveReport,
        getStudents: getStudents,
        getDietaryAlerts: getAlerts,
        today: () => '2026-12-03',
      );
    },
    act: (bloc) => bloc.add(const TeacherCareClassChanged('c1')),
    verify: (bloc) {
      expect(bloc.state.dietaryAlerts, _alerts);
      expect(bloc.state.dietaryAlertsFailure, isNull);
    },
  );

  blocTest<TeacherCareBloc, TeacherCareState>(
    'T03/T16: TeacherCareBloc ghi nhận dietaryAlertsFailure khi lỗi mạng (không nuốt lỗi)',
    build: () {
      when(() => getAlerts('c1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      return TeacherCareBloc(
        getReports: getReports,
        saveReport: saveReport,
        getStudents: getStudents,
        getDietaryAlerts: getAlerts,
        today: () => '2026-12-03',
      );
    },
    act: (bloc) => bloc.add(const TeacherCareClassChanged('c1')),
    verify: (bloc) {
      expect(bloc.state.dietaryAlerts, isNull);
      expect(bloc.state.dietaryAlertsFailure, isA<NetworkFailure>());
    },
  );

  testWidgets(
    'T03/T16: CareAllergyCallout hiện cảnh báo đỏ + Thử lại khi lỗi và cảnh báo đối chiếu khi unverifiedSource',
    (tester) async {
      var retried = false;
      await tester.pumpWidget(_app(CareAllergyCallout(failure: const NetworkFailure(), onRetry: () => retried = true)));
      await tester.pumpAndSettle();

      expect(find.text('Không tải được cảnh báo dị ứng lớp'), findsOneWidget);
      expect(find.textContaining('Không có trẻ nào'), findsNothing);
      await tester.tap(find.text('Thử lại'));
      expect(retried, isTrue);

      // Khi nutrition=OFF (unverifiedSource = true, alerts == null, failure == null) -> hiện cảnh báo đối chiếu hồ sơ!
      await tester.pumpWidget(_app(CareAllergyCallout(unverifiedSource: true, onRetry: () {})));
      await tester.pumpAndSettle();
      expect(
        find.text('Chưa tải được nguồn dị ứng tự động — vui lòng đối chiếu hồ sơ sức khỏe của bé trước giờ ăn.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('T-07: Sổ lớp VI/EN để trống cả bốn mục, chỉ ghi nội dung giáo viên nhập', (tester) async {
    final vi = AppLocalizationsVi();
    // Kiểm tra không dư dấu " · " khi recordedByName trống (08:30 UTC = 15:30 giờ trường VN).
    final sentUtc = DateTime.utc(2026, 12, 3, 8, 30);
    expect(formatCareSentBanner(vi, sentAt: sentUtc, recordedByName: '  '), 'Gửi lúc 15:30');
    expect(formatCareSentBanner(vi, sentAt: sentUtc, recordedByName: 'Cô Lan'), 'Đã gửi lúc 15:30 · Cô Lan');

    for (final lang in ['vi', 'en']) {
      final controllers = {for (final field in CareField.values) field: TextEditingController()};
      for (final ctrl in controllers.values) {
        addTearDown(ctrl.dispose);
      }
      final changes = <CareField, String>{};
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: TeacherCareFieldsSection(
              controllers: controllers,
              submitting: false,
              dietaryAlerts: null,
              dietaryAlertsFailure: null,
              onRetryAlerts: () {},
              onFieldChanged: (field, text) => changes[field] = text,
              onPickSleepTime: () {},
            ),
          ),
          locale: Locale(lang),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ActionChip), findsOneWidget);
      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
      expect(controllers.values.every((c) => c.text.isEmpty), isTrue);
      final meals = find.byWidgetPredicate((w) => w is TextField && w.controller == controllers[CareField.meals]);
      await tester.enterText(meals, 'Cháo yến mạch');
      expect(changes, {CareField.meals: 'Cháo yến mạch'});
      expect(tester.widget<TextField>(meals).maxLength, kCareFieldMaxLength);
    }
  });

  testWidgets(
    'T-08: điều hướng /teacher/care?studentId=s1 tự mở StudentDailyReportSheet kèm danh tính, dị ứng & giờ gửi',
    (tester) async {
      final classBloc = _MockClassSelectorBloc();
      final careBloc = _MockTeacherCareBloc();
      final personalBloc = _MockStudentDailyReportBloc();

      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 2)],
          selectedId: 'c1',
        ),
      );
      when(() => careBloc.state).thenReturn(
        const TeacherCareState(
          classroomId: 'c1',
          dateKey: '2026-12-03',
          status: LoadStatus.success,
          students: [
            StudentSummary(
              id: 's1',
              fullName: 'Bé Nam',
              studentCode: 'HS01',
              classroomId: 'c1',
              className: 'Lớp Mầm 1',
            ),
          ],
          dietaryAlerts: _alerts,
          draft: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-03'),
          baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-03'),
        ),
      );
      when(() => personalBloc.state).thenReturn(
        StudentDailyReportState(
          studentId: 's1',
          dateKey: '2026-12-03',
          status: LoadStatus.success,
          existing: StudentDailyReport(
            id: 'dr1',
            dateKey: '2026-12-03',
            content: const CareContent(meals: 'Uống sữa hạt'),
            recordedByName: 'Cô Mai',
            sentAt: DateTime.utc(2026, 12, 3, 4, 20),
          ),
        ),
      );

      if (sl.isRegistered<StudentDailyReportBloc>()) {
        await sl.unregister<StudentDailyReportBloc>();
      }
      sl.registerFactory<StudentDailyReportBloc>(() => personalBloc);
      addTearDown(() async {
        if (sl.isRegistered<StudentDailyReportBloc>()) {
          await sl.unregister<StudentDailyReportBloc>();
        }
      });

      final router = GoRouter(
        initialLocation: '${AppPaths.teacherCare}?studentId=s1',
        routes: [
          GoRoute(
            path: AppPaths.teacherCare,
            builder: (_, state) => MultiBlocProvider(
              providers: [
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherCareBloc>.value(value: careBloc),
              ],
              child: TeacherCareView(
                initialStudentId: state.uri.queryParameters['studentId'],
                initialDateKey: state.uri.queryParameters['date'],
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Sheet nhật ký riêng tự động mở đúng Bé Nam • HS01 • Lớp Mầm 1 • 03/12/2026 + cảnh báo dị ứng + metadata đã lưu.
      expect(find.text('Nhật ký riêng · Bé Nam'), findsOneWidget);
      expect(find.text('Bé Nam • HS01 • Lớp Mầm 1 • 03/12/2026'), findsOneWidget);
      expect(find.text('Đã gửi lúc 11:20 · Cô Mai'), findsOneWidget);
      final sheetScrollable = find
          .descendant(of: find.byType(DraggableScrollableSheet), matching: find.byType(Scrollable))
          .first;
      await tester.scrollUntilVisible(find.text('Dị ứng: Sữa bò').last, 150, scrollable: sheetScrollable);
      expect(find.text('Dị ứng: Sữa bò'), findsAtLeastNWidgets(1));
      expect(find.text('Ăn hết suất'), findsNothing);
    },
  );

  testWidgets('PT-06: danh sách 35 trẻ dùng CustomScrollView + SliverList.builder và semantics nút gắn tên đầy đủ', (
    tester,
  ) async {
    final classBloc = _MockClassSelectorBloc();
    final careBloc = _MockTeacherCareBloc();
    final students35 = [
      for (var i = 1; i <= 35; i++)
        StudentSummary(
          id: 's$i',
          fullName: 'Bé Học Sinh $i',
          studentCode: 'HS${i.toString().padLeft(2, '0')}',
          classroomId: 'c1',
        ),
    ];

    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Lớp Lá 1', studentCount: 35)],
        selectedId: 'c1',
      ),
    );
    final s0 = TeacherCareState(
      classroomId: 'c1',
      dateKey: '2026-12-03',
      status: LoadStatus.success,
      students: students35,
      draft: const CareReportDraft(classroomId: 'c1', dateKey: '2026-12-03'),
      baseline: const CareReportDraft(classroomId: 'c1', dateKey: '2026-12-03'),
    );
    final s1 = s0.copyWith(
      draft: () => const CareReportDraft(
        classroomId: 'c1',
        dateKey: '2026-12-03',
        content: CareContent(activities: 'Vẽ tranh mùa xuân'),
      ),
    );
    whenListen(careBloc, Stream<TeacherCareState>.fromIterable([s1]), initialState: s0);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherCareBloc>.value(value: careBloc),
          ],
          child: const TeacherCareView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CustomScrollView), findsOneWidget);
    final customScrollable = find
        .descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(find.byTooltip('Lưu ý riêng cho Bé Học Sinh 1'), 220, scrollable: customScrollable);
    await tester.pumpAndSettle();

    expect(find.byType(SliverList), findsOneWidget);
    // SliverList chỉ mount các dòng trong viewport + cacheExtent, không mount hết cả 35 thẻ cùng lúc!
    expect(find.byType(StudentCareTile).evaluate().length, greaterThan(0));
    expect(find.byType(StudentCareTile).evaluate().length, lessThan(35));
    expect(find.byTooltip('Lưu ý riêng cho Bé Học Sinh 1'), findsOneWidget);
    expect(find.byTooltip('Nhật ký chăm sóc riêng của Bé Học Sinh 1'), findsOneWidget);
  });

  testWidgets('T16/T19: huy hiệu dị ứng hiện trong danh sách trẻ và màn xem trước sổ', (tester) async {
    const students = [StudentSummary(id: 's1', fullName: 'Bé Nam', studentCode: 'HS01')];
    await tester.pumpWidget(
      _app(
        TeacherCareStudentsSection(
          students: students,
          notes: const {'s1': 'Ăn hết khẩu phần riêng'},
          studentsFailure: null,
          dietaryAlertsByStudent: {'s1': _alerts.alerts.first},
          onRetryStudents: () {},
          onEditNote: (_) {},
          onOpenPersonalReport: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dị ứng: Sữa bò'), findsOneWidget);
    expect(find.byTooltip('Lưu ý riêng cho Bé Nam'), findsOneWidget);
    expect(find.byTooltip('Nhật ký chăm sóc riêng của Bé Nam'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => showCarePreviewSheet(
              ctx,
              className: 'Lớp Mầm 1',
              draft: const CareReportDraft(
                classroomId: 'c1',
                dateKey: '2026-12-03',
                content: CareContent(meals: 'Cháo cá hồi'),
                notes: {'s1': 'Uống sữa hạt riêng'},
              ),
              students: students,
              dietaryAlerts: _alerts,
            ),
            child: const Text('Mở xem trước'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở xem trước'));
    await tester.pumpAndSettle();

    expect(find.text('Lớp có 1 trẻ cần lưu ý dị ứng/y tế'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dị ứng: Sữa bò'),
      200,
      scrollable: find.descendant(of: find.byType(DraggableScrollableSheet), matching: find.byType(Scrollable)),
    );
    expect(find.text('Dị ứng: Sữa bò'), findsOneWidget);
  });

  test('T17: formatSleepDuration từ chối end <= start và định dạng chuẩn HH:mm – HH:mm (X giờ Y phút)', () {
    expect(formatSleepDuration(const TimeOfDay(hour: 14, minute: 0), const TimeOfDay(hour: 14, minute: 0)), isNull);
    expect(formatSleepDuration(const TimeOfDay(hour: 14, minute: 30), const TimeOfDay(hour: 12, minute: 0)), isNull);
    expect(
      formatSleepDuration(const TimeOfDay(hour: 12, minute: 0), const TimeOfDay(hour: 14, minute: 15)),
      '12:00 – 14:15 (2 giờ 15 phút)',
    );
  });
}
