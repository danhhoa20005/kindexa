import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/parent_care_book_page.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/teacher_care_page.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/student_daily_report_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockCareRepo extends Mock implements DailyCareRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherCareBloc extends MockBloc<TeacherCareEvent, TeacherCareState> implements TeacherCareBloc {}

class _MockStudentDailyReportBloc extends MockBloc<StudentDailyReportEvent, StudentDailyReportState>
    implements StudentDailyReportBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentCareBloc extends MockBloc<ParentCareEvent, ParentCareState> implements ParentCareBloc {}

const _student = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Lớp Mầm 1');
const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 15);

void main() {
  setUpAll(() {
    registerFallbackValue(const TeacherCareRefreshed());
    registerFallbackValue(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-12-05'));
    registerFallbackValue(const CareReportDraft(classroomId: 'c1', dateKey: '2026-12-05'));
  });

  blocTest<TeacherCareBloc, TeacherCareState>(
    'B-02: TeacherCareBloc coi NetworkFailure khi lưu là unknown-write và xóa submitFailure sau khi đối soát server',
    build: () {
      final careRepo = _MockCareRepo();
      final studentRepo = _MockStudentRepo();
      when(() => careRepo.saveClassCareReport(any())).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(() => careRepo.getClassCareReports('c1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([
          ClassCareReport(
            id: 'rep-1',
            classroomId: 'c1',
            dateKey: '2026-12-05',
            content: CareContent(meals: 'Bé ăn hết suất'),
          ),
        ]),
      );
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(StudentPage(items: [_student], page: 1, hasMore: false, total: 1)),
      );
      return TeacherCareBloc(
        getReports: GetClassCareReports(careRepo),
        saveReport: SaveClassCareReport(careRepo),
        getStudents: GetClassStudents(studentRepo),
        today: () => '2026-12-05',
        now: () => DateTime(2026, 12, 5, 11),
      );
    },
    seed: () => const TeacherCareState(
      classroomId: 'c1',
      dateKey: '2026-12-05',
      status: LoadStatus.success,
      students: [_student],
      draft: CareReportDraft(
        classroomId: 'c1',
        dateKey: '2026-12-05',
        content: CareContent(meals: 'Bé ăn hết suất'),
      ),
      baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-05'),
    ),
    act: (b) async {
      b.add(const TeacherCareSubmitted());
      await Future<void>.delayed(Duration.zero);
      b.add(const TeacherCareRefreshed());
    },
    wait: const Duration(milliseconds: 30),
    verify: (b) {
      expect(b.state.submitStatus, SubmitStatus.idle);
      expect(b.state.submitFailure, isNull);
      expect(b.state.isDirty, isFalse);
    },
  );

  testWidgets('B-02: TeacherCareView và StudentDailyReportSheet hiển thị AppUnknownWriteState khi NetworkFailure', (
    tester,
  ) async {
    final classBloc = _MockClassBloc();
    final careBloc = _MockTeacherCareBloc();
    final personalBloc = _MockStudentDailyReportBloc();

    when(() => classBloc.state)
        .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));
    when(() => careBloc.state).thenReturn(
      const TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-12-05',
        status: LoadStatus.success,
        students: [_student],
        draft: CareReportDraft(
          classroomId: 'c1',
          dateKey: '2026-12-05',
          content: CareContent(meals: 'Bé ăn hết suất'),
        ),
        baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-05'),
        submitStatus: SubmitStatus.failure,
        submitFailure: NetworkFailure(),
      ),
    );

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

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => careBloc.add(const TeacherCareRefreshed())).called(1);

    when(() => personalBloc.state).thenReturn(
      const StudentDailyReportState(
        studentId: 's1',
        dateKey: '2026-12-05',
        status: LoadStatus.success,
        submitStatus: SubmitStatus.failure,
        submitFailure: NetworkFailure(),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () => showStudentDailyReportSheet(
                ctx,
                studentId: 's1',
                studentName: 'Bé Gia Hân',
                dateKey: '2026-12-05',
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

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
  });

  testWidgets(
    'P-04 & PT-06: ParentCareBookView gắn đúng ngày cho thanh tiến độ, không tính mục lớp thành cá nhân, xếp cá nhân trước lớp và dùng CustomScrollView + SliverList',
    (tester) async {
      final childBloc = _MockChildSelectorBloc();
      final careBloc = _MockParentCareBloc();
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_student], selectedId: 's1'));
      when(() => careBloc.state).thenReturn(
        ParentCareState(
          studentId: 's1',
          classroomId: 'c1',
          status: LoadStatus.success,
          filterDateKey: '2026-11-29',
          filterInitialized: true,
          personalReports: const [
            StudentDailyReport(
              id: 'dr-1',
              dateKey: '2026-11-29',
              content: CareContent(meals: 'Bé chỉ ăn nửa bát cháo'),
              recordedByName: 'Cô Lan',
            ),
          ],
          classReports: [
            ClassCareReport(
              id: 'cr-1',
              classroomId: 'c1',
              className: 'Lớp Mầm 1',
              dateKey: '2026-11-29',
              content: const CareContent(
                activities: 'Hoạt động xếp hình',
                meals: 'Cả lớp ăn hết suất',
                sleep: 'Ngủ 120 phút',
                health: 'Ổn định',
              ),
              studentNotes: const [StudentCareNote(studentId: 's1', note: 'Lưu ý: Bé ho nhẹ buổi chiều')],
              recordedByName: 'Cô Mai',
              sentAt: DateTime.utc(2026, 11, 29, 4, 0),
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

      // 1. Tiêu đề thanh tiến độ gắn đúng ngày 29/11/2026 và CHỈ đếm 1/4 mục cá nhân (không đếm 4 mục lớp!).
      expect(find.text('Ghi nhận ngày 29/11/2026'), findsOneWidget);
      expect(find.text('Nhật ký riêng: 1/4 mục'), findsOneWidget);
      expect(find.text('Đã có sổ lớp'), findsOneWidget);
      expect(find.text('4/4 mục'), findsNothing);

      // 2. Cuộn ảo hóa bằng CustomScrollView + SliverList kèm ValueKey(day.dateKey).
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.byType(SliverList), findsOneWidget);
      expect(find.byKey(const ValueKey('2026-11-29')), findsOneWidget);

      // 3. Thứ tự hiển thị: Lưu ý riêng -> Nhật ký riêng của bé -> Thông tin chung của lớp.
      final noteY = tester.getTopLeft(find.text('Lưu ý: Bé ho nhẹ buổi chiều')).dy;
      final personalY = tester.getTopLeft(find.text('Nhật ký riêng của bé')).dy;
      expect(noteY, lessThan(personalY));

      final scroll = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(find.text('Sổ lớp'), 150, scrollable: scroll);
      await tester.pumpAndSettle();
      final personalAfterScrollY = tester.getTopLeft(find.text('Nhật ký riêng của bé')).dy;
      final classAfterScrollY = tester.getTopLeft(find.text('Sổ lớp')).dy;
      expect(personalAfterScrollY, lessThan(classAfterScrollY));
      expect(find.textContaining('Cô Mai gửi lúc'), findsOneWidget);
    },
  );
}
