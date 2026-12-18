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
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/student_detail_page.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_growth_sheet.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_vaccination_sheet.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/teacher_student_form_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockClassroomRepo extends Mock implements ClassroomRepository {}

class _MockStudentDetailBloc extends MockBloc<StudentDetailEvent, StudentDetailState> implements StudentDetailBloc {}

class _MockTeacherStudentFormBloc extends MockBloc<TeacherStudentFormEvent, TeacherStudentFormState>
    implements TeacherStudentFormBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const StudentDetailMutationCleared());
    registerFallbackValue(const StudentDetailRefreshed());
    registerFallbackValue(const TeacherStudentFormCreateStarted(classroomId: 'c1'));
    registerFallbackValue(const TeacherStudentFormUnknownWriteCleared());
    registerFallbackValue(
      const TeacherStudentFormCreatePreviewRequested(
        input: CreateStudentInput(classroomId: 'c1', fullName: 'Bé A', birthDateIso: '2024-05-10', gender: 'male'),
      ),
    );
  });

  testWidgets('B-03: StudentVaccinationSheet chuyển birthDate UTC 17:00Z sang giờ trường nên không lệch lùi 1 ngày', (
    tester,
  ) async {
    final detailBloc = _MockStudentDetailBloc();
    // 2024-05-09T17:00:00Z chính là 2024-05-10 00:00:00 tại Asia/Ho_Chi_Minh!
    final utcDetail = StudentDetail(
      summary: StudentSummary(id: 's1', fullName: 'Bé An', birthDate: DateTime.utc(2024, 5, 9, 17)),
    );
    when(() => detailBloc.state)
        .thenReturn(StudentDetailState(studentId: 's1', status: LoadStatus.success, detail: utcDetail));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () => showStudentVaccinationSheet(ctx, detail: utcDetail, bloc: detailBloc),
              child: const Text('Mở sổ tiêm'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở sổ tiêm'));
    await tester.pumpAndSettle();

    // Bấm chọn ngày tiêm → firstDate phải là 2024-05-10 (KHÔNG PHẢI 2024-05-09).
    await tester.tap(find.byIcon(Icons.event_outlined));
    await tester.pumpAndSettle();

    final picker = tester.widget<CalendarDatePicker>(find.byType(CalendarDatePicker));
    expect(picker.firstDate, DateTime(2024, 5, 10));
  });

  group('B-07: TeacherStudentFormBloc & TeacherStudentFormSheet kiểm tra SĐT phụ huynh', () {
    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'nhập tên phụ huynh nhưng để trống số điện thoại bị từ chối với invalidParentContact',
      build: () {
        final repo = _MockStudentRepo();
        return TeacherStudentFormBloc(
          createStudent: CreateStudent(repo),
          updateStudent: UpdateStudentByTeacher(repo),
          clock: () => DateTime(2026, 12, 5, 9),
        );
      },
      act: (b) {
        b
          ..add(const TeacherStudentFormCreateStarted(classroomId: 'c1', classroomName: 'Mầm 1'))
          ..add(
            const TeacherStudentFormCreatePreviewRequested(
              input: CreateStudentInput(
                classroomId: 'c1',
                fullName: 'Bé Nguyễn An',
                birthDateIso: '2023-05-10',
                gender: 'male',
                parents: [StudentParentContact(fullName: 'Chị Lan', phone: '', relationship: 'Mẹ', isPrimary: true)],
              ),
            ),
          );
      },
      verify: (b) {
        expect(b.state.step, TeacherStudentFormStep.editing);
        expect(b.state.validationError, TeacherStudentValidationError.invalidParentContact);
      },
    );

    testWidgets('TeacherStudentFormSheet hiển thị lỗi trực tiếp trên ô số điện thoại khi nhập tên mà bỏ trống SĐT', (
      tester,
    ) async {
      final repo = _MockStudentRepo();
      final formBloc = TeacherStudentFormBloc(
        createStudent: CreateStudent(repo),
        updateStudent: UpdateStudentByTeacher(repo),
        clock: () => DateTime(2026, 12, 5, 9),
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
                onPressed: () =>
                    showTeacherStudentFormSheet(ctx, classroomId: 'c1', classroomName: 'Mầm 1', bloc: formBloc),
                child: const Text('Thêm học sinh'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Thêm học sinh'));
      await tester.pumpAndSettle();

      final sheetScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.enterText(find.widgetWithText(TextField, 'Họ và tên bé'), 'Bé Nguyễn An');

      final parentNameField = find.widgetWithText(TextField, 'Họ tên người liên hệ');
      await tester.scrollUntilVisible(parentNameField, 250, scrollable: sheetScrollable);
      await tester.enterText(parentNameField, 'Chị Nguyễn Lan');
      await tester.pump();

      await tester.tap(find.text('Xem trước'));
      await tester.pumpAndSettle();

      // Phải báo lỗi inline ngay trên ô Số điện thoại (không chuyển sang bước preview).
      expect(formBloc.state.step, TeacherStudentFormStep.editing);
      expect(find.text('Vui lòng nhập thông tin này'), findsWidgets);
    });
  });

  group('B-08: Chặn gọi sub-call và ẩn lỗi khi module attendance/nutrition bị tắt', () {
    blocTest<ClassStudentsBloc, ClassStudentsState>(
      'ClassStudentsBloc bỏ qua điểm danh/dị ứng khi module tắt và không hiện lỗi nếu trả MODULE_DISABLED_BY_SUPERADMIN',
      build: () {
        final studentRepo = _MockStudentRepo();
        final attRepo = _MockAttendanceRepo();
        final classRepo = _MockClassroomRepo();

        when(
          () => studentRepo.getClassStudents(
            classroomId: 'c1',
            search: '',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            StudentPage(
              items: [StudentSummary(id: 's1', fullName: 'Bé An')],
              page: 1,
              hasMore: false,
              total: 1,
            ),
          ),
        );
        when(
          () => attRepo.getClassAttendance(
            'c2',
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));
        when(
          () => studentRepo.getClassStudents(
            classroomId: 'c2',
            search: '',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            StudentPage(
              items: [StudentSummary(id: 's2', fullName: 'Bé Bình')],
              page: 1,
              hasMore: false,
              total: 1,
            ),
          ),
        );

        return ClassStudentsBloc(
          getClassStudents: GetClassStudents(studentRepo),
          getClassAttendance: GetClassAttendance(attRepo),
          getDietaryAlerts: GetClassroomDietaryAlertMap(classRepo),
          clock: () => DateTime(2026, 12, 5, 8),
        );
      },
      act: (b) async {
        // Khi cờ tắt: không gọi getClassAttendance và getClassroomDietaryAlertMap cho c1.
        b.add(const ClassStudentsScopeChanged('c1', attendanceEnabled: false, nutritionEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        // Khi cờ bật nhưng backend trả 403 MODULE_DISABLED_BY_SUPERADMIN cho c2: coi là rỗng, attendanceFailure == null.
        b.add(const ClassStudentsScopeChanged('c2', attendanceEnabled: true, nutritionEnabled: false));
      },
      wait: const Duration(milliseconds: 30),
      verify: (b) {
        expect(b.state.classroomId, 'c2');
        expect(b.state.status, LoadStatus.success);
        expect(b.state.attendanceFailure, isNull);
        expect(b.state.attendanceByStudent, isEmpty);
      },
    );

    blocTest<StudentDetailBloc, StudentDetailState>(
      'StudentDetailBloc bỏ qua getStudentAttendance khi attendanceEnabled=false và xử lý êm 403 MODULE_DISABLED_BY_SUPERADMIN',
      build: () {
        final studentRepo = _MockStudentRepo();
        final attRepo = _MockAttendanceRepo();

        when(() => studentRepo.getStudentDetail(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
          (inv) async => Result.success(
            StudentDetail(
              summary: StudentSummary(id: inv.positionalArguments.first as String, fullName: 'Bé An'),
            ),
          ),
        );
        when(
          () => attRepo.getStudentAttendance(
            's2',
            startDateKey: any(named: 'startDateKey'),
            endDateKey: any(named: 'endDateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));

        return StudentDetailBloc(
          getStudentDetail: GetStudentDetail(studentRepo),
          getStudentAttendance: GetStudentAttendance(attRepo),
          clock: () => DateTime(2026, 12, 5, 8),
        );
      },
      act: (b) async {
        b.add(const StudentDetailStarted('s1', attendanceEnabled: false, nutritionEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b.add(const StudentDetailStarted('s2', attendanceEnabled: true, nutritionEnabled: true));
      },
      wait: const Duration(milliseconds: 30),
      verify: (b) {
        expect(b.state.studentId, 's2');
        expect(b.state.attendanceStatus, LoadStatus.empty);
        expect(b.state.attendanceFailure, isNull);
      },
    );
  });

  testWidgets(
    'B-02: StudentDetailView, StudentGrowthSheet, StudentVaccinationSheet và TeacherStudentFormSheet hiện AppUnknownWriteState',
    (tester) async {
      final detailBloc = _MockStudentDetailBloc();
      final formBloc = _MockTeacherStudentFormBloc();
      const detail = StudentDetail(
        summary: StudentSummary(id: 's1', fullName: 'Bé An', className: 'Mầm 1'),
      );

      when(() => detailBloc.state).thenReturn(
        const StudentDetailState(
          studentId: 's1',
          status: LoadStatus.success,
          detail: detail,
          mutationStatus: SubmitStatus.failure,
          mutationFailure: TimeoutFailure(isMutation: true),
        ),
      );

      // 1. StudentDetailView (xóa cân đo / mũi tiêm gặp TimeoutFailure)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<StudentDetailBloc>.value(value: detailBloc, child: const StudentDetailView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);

      // 2. StudentGrowthSheet gặp NetworkFailure
      when(() => detailBloc.state).thenReturn(
        const StudentDetailState(
          studentId: 's1',
          status: LoadStatus.success,
          detail: detail,
          mutationStatus: SubmitStatus.failure,
          mutationFailure: NetworkFailure(),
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
                onPressed: () => showStudentGrowthSheet(ctx, detail: detail, bloc: detailBloc),
                child: const Text('Mở cân đo'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở cân đo'));
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      Navigator.of(tester.element(find.byType(AppUnknownWriteState))).pop();
      await tester.pumpAndSettle();

      // 3. StudentVaccinationSheet gặp TimeoutFailure
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () => showStudentVaccinationSheet(ctx, detail: detail, bloc: detailBloc),
                child: const Text('Mở tiêm chủng'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở tiêm chủng'));
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      Navigator.of(tester.element(find.byType(AppUnknownWriteState))).pop();
      await tester.pumpAndSettle();

      // 4. TeacherStudentFormSheet gặp TimeoutFailure
      when(() => formBloc.state).thenReturn(
        const TeacherStudentFormState(
          mode: TeacherStudentFormMode.edit,
          step: TeacherStudentFormStep.preview,
          studentId: 's1',
          initialDetail: detail,
          editDraft: UpdateStudentTeacherInput(notes: 'Cần theo dõi thêm'),
          submitStatus: SubmitStatus.failure,
          submitFailure: TimeoutFailure(isMutation: true),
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
                onPressed: () => showTeacherStudentFormSheet(ctx, existingDetail: detail, bloc: formBloc),
                child: const Text('Sửa HS'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sửa HS'));
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
    },
  );
}
