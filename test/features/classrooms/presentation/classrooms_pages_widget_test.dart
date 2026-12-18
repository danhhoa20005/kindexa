import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_monthly_attendance_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/class_students_page.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/student_detail_page.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/class_students_list.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_growth_sheet.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_monthly_attendance_sheet.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_vaccination_sheet.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/teacher_student_form_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockClassStudentsBloc extends MockBloc<ClassStudentsEvent, ClassStudentsState> implements ClassStudentsBloc {}

class _MockStudentDetailBloc extends MockBloc<StudentDetailEvent, StudentDetailState> implements StudentDetailBloc {}

class _MockTeacherStudentFormBloc extends MockBloc<TeacherStudentFormEvent, TeacherStudentFormState>
    implements TeacherStudentFormBloc {}

class _MockMonthlyAttBloc extends MockBloc<StudentMonthlyAttendanceEvent, StudentMonthlyAttendanceState>
    implements StudentMonthlyAttendanceBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const ClassStudentsRefreshed());
    registerFallbackValue(const StudentDetailMutationCleared());
    registerFallbackValue(
      const StudentGrowthUpsertSubmitted(UpsertGrowthRecordInput(month: '2026-12', weightKg: 15, heightCm: 98)),
    );
    registerFallbackValue(const StudentVaccinationAddSubmitted(CreateVaccinationInput(vaccineName: 'Cúm mùa')));
    registerFallbackValue(const TeacherStudentFormCreateStarted(classroomId: 'c1'));
    registerFallbackValue(
      const TeacherStudentFormCreatePreviewRequested(
        input: CreateStudentInput(classroomId: 'c1', fullName: 'Bé A', birthDateIso: '2023-05-01', gender: 'male'),
      ),
    );
    registerFallbackValue(const StudentMonthlyAttendanceStarted(studentId: 's1'));
  });

  testWidgets(
    'ClassStudentsView hiển thị thanh tìm kiếm, chip dị ứng/y tế, ưu tiên Điểm danh primary & Thêm HS outlined',
    (tester) async {
      final classBloc = _MockClassSelectorBloc();
      final studentsBloc = _MockClassStudentsBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 12)],
          selectedId: 'c1',
        ),
      );
      when(() => studentsBloc.state).thenReturn(
        ClassStudentsState(
          classroomId: 'c1',
          status: LoadStatus.success,
          students: const [StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01')],
          attendanceByStudent: const {
            's1': AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
          },
          dietaryFlagsByStudent: const {
            's1': ClassroomStudentDietFlag(allergensSummary: 'Hải sản', hasMedicalNote: true),
          },
          hasMore: true,
          total: 12,
          lastUpdated: DateTime(2026, 11, 30, 8),
        ),
      );

      await tester.pumpWidget(
        _wrap(
          MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<ClassStudentsBloc>.value(value: studentsBloc),
            ],
            child: const ClassStudentsView(),
          ),
        ),
      );

      expect(find.text('Danh sách lớp'), findsOneWidget);
      expect(find.text('Mầm 1'), findsOneWidget);
      expect(find.text('Điểm danh lớp'), findsOneWidget);
      expect(find.text('Thêm học sinh'), findsOneWidget);

      // T-04: Điểm danh lớp là primary, Thêm học sinh là outlined.
      final attBtn = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Điểm danh lớp'));
      final addBtn = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Thêm học sinh'));
      expect(attBtn.variant, AppButtonVariant.primary);
      expect(addBtn.variant, AppButtonVariant.outlined);

      expect(find.text('Bé Gia Hân'), findsOneWidget);
      expect(find.text('Dị ứng: Hải sản'), findsOneWidget);
      expect(find.text('Lưu ý y tế'), findsOneWidget);

      final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Tải thêm học sinh'), 200, scrollable: listScrollable);
      await tester.ensureVisible(find.text('Tải thêm học sinh'));
      await tester.pumpAndSettle();
      expect(find.text('Tải thêm học sinh'), findsOneWidget);
      clearInteractions(studentsBloc);
      await tester.tap(find.text('Tải thêm học sinh'));
      verify(() => studentsBloc.add(const ClassStudentsNextPageRequested())).called(1);
    },
  );

  testWidgets(
    'T-04: ClassStudentsView hiển thị độc lập cả dietaryFailure lẫn attendanceFailure và ẩn số ĐD khi attendance=OFF',
    (tester) async {
      final authBloc = _MockAuthBloc();
      final classBloc = _MockClassSelectorBloc();
      final studentsBloc = _MockClassStudentsBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 10)],
          selectedId: 'c1',
        ),
      );
      when(() => studentsBloc.state).thenReturn(
        const ClassStudentsState(
          classroomId: 'c1',
          status: LoadStatus.success,
          students: [StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01')],
          total: 10,
          dietaryFailure: ServerFailure(message: 'Lỗi dị ứng'),
          attendanceFailure: NetworkFailure(),
        ),
      );

      // 1) Cả hai nguồn lỗi khi cả hai module bật -> hiển thị đồng thời 2 banner độc lập!
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: 't1',
              username: 'teacher',
              role: UserRole.teacher,
              rawRole: 'teacher',
              fullName: 'Cô Mai',
            ),
            tenant: Tenant(
              id: 'tn1',
              code: 'HN',
              name: 'Kindexa',
              status: 'active',
              enabledModules: ['students', 'classrooms', 'attendance', 'nutrition'],
              moduleGateConfigured: true,
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        _wrap(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<ClassStudentsBloc>.value(value: studentsBloc),
            ],
            child: const ClassStudentsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa tải được danh sách dị ứng của lớp'), findsOneWidget);
      expect(find.text('Chưa tải được điểm danh hôm nay'), findsOneWidget);
      expect(find.text('Thử lại'), findsNWidgets(2));
      await tester.tap(find.text('Thử lại').first);
      verify(() => studentsBloc.add(any(that: isA<ClassStudentsRefreshed>()))).called(1);

      // 2) Khi attendance=OFF -> HnStatStrip chỉ giữ Sĩ số, ẩn thanh lọc & chip điểm danh từng dòng.
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: 't1',
              username: 'teacher',
              role: UserRole.teacher,
              rawRole: 'teacher',
              fullName: 'Cô Mai',
            ),
            tenant: Tenant(
              id: 'tn1',
              code: 'HN',
              name: 'Kindexa',
              status: 'active',
              enabledModules: ['students', 'classrooms', 'nutrition'],
              moduleGateConfigured: true,
            ),
          ),
        ),
      );
      whenListen(authBloc, const Stream<AuthState>.empty(), initialState: authBloc.state);

      await tester.pumpWidget(
        _wrap(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<ClassStudentsBloc>.value(value: studentsBloc),
            ],
            child: const ClassStudentsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sĩ số'), findsOneWidget);
      expect(find.text('Có mặt'), findsNothing);
      expect(find.text('Chưa ĐD'), findsNothing);
      expect(find.byType(ClassStudentsFilterBar), findsNothing);
      expect(find.text('Chưa ghi nhận'), findsNothing);
    },
  );

  testWidgets('ClassStudentsView ẩn nút Thêm học sinh khi module students của trường bị tắt', (tester) async {
    final authBloc = _MockAuthBloc();
    final classBloc = _MockClassSelectorBloc();
    final studentsBloc = _MockClassStudentsBloc();
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(
            id: 't1',
            username: 'teacher',
            role: UserRole.teacher,
            rawRole: 'teacher',
            fullName: 'Cô Nguyễn Thị Mai',
          ),
          tenant: Tenant(
            id: 'tn1',
            code: 'HN',
            name: 'Kindexa',
            status: 'active',
            enabledModules: ['attendance', 'classrooms'],
            moduleGateConfigured: true,
          ),
        ),
      ),
    );
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 12)],
        selectedId: 'c1',
      ),
    );
    when(() => studentsBloc.state).thenReturn(const ClassStudentsState(classroomId: 'c1', status: LoadStatus.empty));

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<ClassStudentsBloc>.value(value: studentsBloc),
          ],
          child: const ClassStudentsView(),
        ),
      ),
    );

    expect(find.text('Điểm danh lớp'), findsOneWidget);
    expect(find.text('Thêm học sinh'), findsNothing);
  });

  testWidgets(
    'T-04: StudentDetailView ưu tiên Dị ứng -> Liên hệ khẩn cấp & người đón -> Điểm danh 30 ngày -> Thông tin cơ bản (BHYT che) -> Cân đo/Tiêm chủng/Chuyển lớp & deep-link ?studentId=',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final detailBloc = _MockStudentDetailBloc();
      when(() => detailBloc.state).thenReturn(
        StudentDetailState(
          studentId: 's1',
          status: LoadStatus.success,
          detail: StudentDetail(
            summary: const StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01', className: 'Mầm 1'),
            healthInsuranceCode: 'DN47912345678',
            bloodType: 'O+',
            allergies: const ['Hải sản', 'Đậu phộng'],
            diseaseNote: 'Hen nhẹ',
            emergencyContactName: 'Bà Ngoại Thu',
            emergencyContactPhone: '0988777666',
            emergencyContactRelationship: 'grandmother',
            parents: const [
              StudentParentContact(
                fullName: 'Chị Nguyễn Lan',
                phone: '0909111222',
                relationship: 'Mẹ',
                isPrimary: true,
              ),
            ],
            authorizedPickers: const [
              AuthorizedPicker(id: 'p1', fullName: 'Nguyễn Văn Bố', phone: '0901234567', relationship: 'Bố'),
            ],
            growthRecords: [
              GrowthRecord(
                id: 'g1',
                date: DateTime(2026, 11, 1),
                month: '2026-11',
                heightCm: 98.5,
                weightKg: 15.2,
                bmi: 15.7,
                nutritionStatus: 'Bình thường',
              ),
            ],
            vaccinations: [
              VaccinationRecord(
                id: 'v1',
                name: 'Cúm mùa (mũi 1)',
                doseNumber: 1,
                date: DateTime(2026, 10, 15),
                status: 'completed',
                facility: 'VNVC Quận 1',
              ),
            ],
          ),
          transferStatus: LoadStatus.success,
          transferHistory: [
            StudentTransferRecord(
              id: 'tr1',
              fromClassName: 'Nhà trẻ 1',
              toClassName: 'Mầm 1',
              schoolYear: '2026-2027',
              reason: 'Lên lớp theo độ tuổi',
              effectiveDate: DateTime(2026, 9, 5),
            ),
          ],
          attendanceStatus: LoadStatus.success,
          attendanceRecords: const [
            AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
          ],
          lastUpdated: DateTime(2026, 11, 30, 8),
        ),
      );

      String? navigatedCareUri;
      final router = GoRouter(
        initialLocation: '/teacher/students/s1',
        routes: [
          GoRoute(
            path: '/teacher/students/:id',
            builder: (_, _) =>
                BlocProvider<StudentDetailBloc>.value(value: detailBloc, child: const StudentDetailView()),
          ),
          GoRoute(
            path: AppPaths.teacherCare,
            builder: (_, state) {
              navigatedCareUri = state.uri.toString();
              return Scaffold(body: Text('CARE:${state.uri}'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // (1) Danh tính + lớp hiện tại + các nút hành động.
      expect(find.text('Mầm 1 • HS01'), findsOneWidget);
      expect(find.text('Sổ chăm sóc riêng của bé'), findsOneWidget);
      expect(find.text('Xem lịch điểm danh theo tháng'), findsOneWidget);
      expect(find.text('Cập nhật hồ sơ'), findsOneWidget);
      expect(find.text('Nhắn tin phụ huynh'), findsOneWidget);

      // (2) Cảnh báo dị ứng & bệnh nền trên đầu, trước (3) Liên hệ khẩn cấp & người đón.
      expect(find.text('Cảnh báo dị ứng & bệnh nền'), findsOneWidget);
      expect(find.text('Hải sản'), findsOneWidget);
      expect(find.text('Liên hệ khẩn cấp & người đón'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Cảnh báo dị ứng & bệnh nền')).dy,
        lessThan(tester.getTopLeft(find.text('Liên hệ khẩn cấp & người đón')).dy),
      );

      // (3) Liên hệ khẩn cấp (kèm mối quan hệ) + Phụ huynh + Người đón.
      final detailScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      expect(find.textContaining('Bà Ngoại Thu'), findsOneWidget);
      expect(find.text('0988777666'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Chị Nguyễn Lan'), 150, scrollable: detailScrollable);
      expect(find.text('Liên hệ chính'), findsOneWidget);
      expect(find.text('0909111222'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Nguyễn Văn Bố'), 150, scrollable: detailScrollable);
      expect(find.text('0901234567'), findsOneWidget);

      // (4) Điểm danh 30 ngày gần nhất nằm trên (5) Thông tin cơ bản.
      await tester.scrollUntilVisible(find.text('Điểm danh 30 ngày gần nhất'), 150, scrollable: detailScrollable);
      await tester.scrollUntilVisible(find.text('Thông tin cơ bản'), 150, scrollable: detailScrollable);
      expect(
        tester.getTopLeft(find.text('Điểm danh 30 ngày gần nhất')).dy,
        lessThan(tester.getTopLeft(find.text('Thông tin cơ bản')).dy),
      );

      // (5) Mã BHYT mặc định che, bấm mắt mới hiện đầy đủ.
      await tester.scrollUntilVisible(find.text('********5678'), 150, scrollable: detailScrollable);
      expect(find.text('********5678'), findsOneWidget);
      expect(find.text('DN47912345678'), findsNothing);
      await tester.ensureVisible(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();
      expect(find.text('DN47912345678'), findsOneWidget);

      // (6) Cân đo -> Tiêm chủng -> Lịch sử chuyển lớp + xác nhận xóa.
      await tester.scrollUntilVisible(find.byTooltip('Xóa bản ghi cân đo?'), 180, scrollable: detailScrollable);
      expect(find.text('Bình thường'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Xóa bản ghi cân đo?'));
      await tester.tap(find.byTooltip('Xóa bản ghi cân đo?'));
      await tester.pumpAndSettle();
      expect(find.text('Xóa chỉ số cân đo tháng 2026-11 của bé Bé Gia Hân?'), findsOneWidget);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      verify(() => detailBloc.add(const StudentGrowthDeleteRequested('g1'))).called(1);

      await tester.scrollUntilVisible(find.byTooltip('Xóa mũi tiêm chủng?'), 180, scrollable: detailScrollable);
      expect(find.text('Cúm mùa (mũi 1)'), findsOneWidget);
      expect(find.text('Đã tiêm'), findsOneWidget);
      expect(find.text('Cơ sở tiêm: VNVC Quận 1'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Xóa mũi tiêm chủng?'));
      await tester.tap(find.byTooltip('Xóa mũi tiêm chủng?'));
      await tester.pumpAndSettle();
      expect(find.text('Xóa mũi tiêm Cúm mùa (mũi 1) của bé Bé Gia Hân?'), findsOneWidget);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      verify(() => detailBloc.add(const StudentVaccinationDeleteRequested('v1'))).called(1);

      await tester.scrollUntilVisible(find.text('Nhà trẻ 1 → Mầm 1'), 180, scrollable: detailScrollable);
      expect(find.text('Nhà trẻ 1 → Mầm 1'), findsOneWidget);

      // Cuộn ngược lên đầu và kiểm tra nút "Sổ chăm sóc riêng của bé" đi tới /teacher/care?studentId=s1.
      await tester.scrollUntilVisible(find.text('Sổ chăm sóc riêng của bé'), -300, scrollable: detailScrollable);
      await tester.ensureVisible(find.text('Sổ chăm sóc riêng của bé'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sổ chăm sóc riêng của bé'));
      await tester.pumpAndSettle();
      expect(navigatedCareUri, '/teacher/care?studentId=s1');
    },
  );

  testWidgets('StudentDetailView hiển thị AppErrorState đúng ngữ cảnh khi 403/404', (tester) async {
    final detailBloc = _MockStudentDetailBloc();
    when(() => detailBloc.state).thenReturn(
      const StudentDetailState(
        studentId: 's_other',
        status: LoadStatus.failure,
        failure: ForbiddenFailure(message: 'Ngoài lớp phụ trách'),
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<StudentDetailBloc>.value(value: detailBloc, child: const StudentDetailView())),
    );

    expect(find.text('Ngoài lớp phụ trách'), findsOneWidget);
    expect(find.text('Nhắn tin phụ huynh'), findsNothing);
  });

  testWidgets('Các bottom sheet Cân đo, Tiêm chủng, Sửa HS và Lịch điểm danh tháng kiểm tra hợp lệ và bước Xem trước', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final detailBloc = _MockStudentDetailBloc();
    final formBloc = _MockTeacherStudentFormBloc();
    final monthlyBloc = _MockMonthlyAttBloc();
    final detail = StudentDetail(
      summary: StudentSummary(id: 's1', fullName: 'Bé Gia Hân', birthDate: DateTime(2023, 5, 10)),
      bloodType: 'A',
      notes: 'Ngoan',
    );
    when(() => detailBloc.state)
        .thenReturn(StudentDetailState(studentId: 's1', status: LoadStatus.success, detail: detail));
    when(() => formBloc.state).thenReturn(
      TeacherStudentFormState(
        mode: TeacherStudentFormMode.edit,
        step: TeacherStudentFormStep.preview,
        studentId: 's1',
        initialDetail: detail,
        editDraft: const UpdateStudentTeacherInput(healthInsuranceCode: 'BHYT12345', bloodType: 'A', notes: 'Ngoan'),
        submitStatus: SubmitStatus.failure,
        submitFailure: const ValidationFailure(message: 'Mã BHYT không hợp lệ'),
      ),
    );
    when(() => monthlyBloc.state).thenReturn(
      StudentMonthlyAttendanceState(
        studentId: 's1',
        month: DateTime(2026, 11),
        status: LoadStatus.success,
        records: const [AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-11-12', rawStatus: 'present')],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => showStudentGrowthSheet(ctx, detail: detail, bloc: detailBloc),
                  child: const Text('Mở cân đo'),
                ),
                TextButton(
                  onPressed: () => showStudentVaccinationSheet(ctx, detail: detail, bloc: detailBloc),
                  child: const Text('Mở tiêm chủng'),
                ),
                TextButton(
                  onPressed: () => showTeacherStudentFormSheet(ctx, existingDetail: detail, bloc: formBloc),
                  child: const Text('Mở sửa HS'),
                ),
                TextButton(
                  onPressed: () => showStudentMonthlyAttendanceSheet(
                    ctx,
                    studentId: 's1',
                    studentName: 'Bé Gia Hân',
                    bloc: monthlyBloc,
                  ),
                  child: const Text('Mở lịch tháng'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở cân đo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '2026-11');
    await tester.enterText(find.byType(TextField).at(1), '1');
    await tester.enterText(find.byType(TextField).at(2), '200');
    await tester.ensureVisible(find.text('Xem trước'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem trước'));
    await tester.pumpAndSettle();
    expect(find.textContaining('BMI hợp lệ'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '15.4');
    await tester.ensureVisible(find.byType(TextField).at(2));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(2), '99');
    await tester.ensureVisible(find.text('Xem trước'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem trước'));
    await tester.pumpAndSettle();
    expect(find.text('Xác nhận lưu chỉ số cân đo'), findsOneWidget);
    await tester.ensureVisible(find.text('Lưu'));
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    verify(() => detailBloc.add(any(that: isA<StudentGrowthUpsertSubmitted>()))).called(1);
    Navigator.of(tester.element(find.text('Xác nhận lưu chỉ số cân đo'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở tiêm chủng'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Sởi - Quai bị - Rubella');
    await tester.enterText(find.byType(TextField).at(1), '2');
    await tester.ensureVisible(find.text('Xem trước'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem trước'));
    await tester.pumpAndSettle();
    expect(find.text('Xác nhận lưu mũi tiêm cho bé Bé Gia Hân'), findsOneWidget);
    await tester.ensureVisible(find.text('Lưu'));
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    verify(() => detailBloc.add(any(that: isA<StudentVaccinationAddSubmitted>()))).called(1);
    Navigator.of(tester.element(find.text('Xác nhận lưu mũi tiêm cho bé Bé Gia Hân'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở sửa HS'));
    await tester.pumpAndSettle();
    expect(find.text('Xem trước thông tin học sinh'), findsOneWidget);
    expect(find.text('Mã BHYT không hợp lệ'), findsOneWidget);
    Navigator.of(tester.element(find.text('Xem trước thông tin học sinh'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở lịch tháng'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tháng trước'), findsOneWidget);
    await tester.tap(find.byTooltip('Tháng trước'));
    await tester.pumpAndSettle();
    verify(() => monthlyBloc.add(StudentMonthlyAttendanceMonthChanged(DateTime(2026, 10)))).called(1);
  });
}
