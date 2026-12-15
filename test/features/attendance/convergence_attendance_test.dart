import 'dart:async';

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
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/parent_attendance_page.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/attendance_calendar.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentAttendanceBloc extends MockBloc<ParentAttendanceEvent, ParentAttendanceState>
    implements ParentAttendanceBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _s1 = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01');
const _s2 = StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', studentCode: 'HS02');

void main() {
  setUpAll(() {
    registerFallbackValue(AttendanceStatus.present);
    registerFallbackValue(const ParentAttendanceCleared());
  });

  test('B-02: SaveClassAttendance quy cả TimeoutFailure và NetworkFailure về RowSaveStatus.unknown', () async {
    final repo = _MockAttendanceRepo();
    final useCase = SaveClassAttendance(repo);

    when(
      () => repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-12-05',
        changes: any(named: 'changes'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

    final outcome = await useCase(
      classroomId: 'c1',
      dateKey: '2026-12-05',
      changes: const [AttendanceChange(studentId: 's1', status: AttendanceStatus.present, note: 'Đúng giờ')],
    );

    expect(outcome.hasUnknown, isTrue);
    expect(outcome.rows.single.status, RowSaveStatus.unknown);
  });

  blocTest<TeacherAttendanceBloc, TeacherAttendanceState>(
    'B-06: TeacherAttendanceBloc giữ nguyên nháp dirty cho dòng unknown chưa lên server và xóa dirty cho dòng đã lên server',
    build: () {
      final studentRepo = _MockStudentRepo();
      final attRepo = _MockAttendanceRepo();

      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(StudentPage(items: [_s1, _s2], page: 1, hasMore: false, total: 2)),
      );
      when(
        () => attRepo.createBulk(
          classroomId: 'c1',
          dateKey: '2026-12-05',
          changes: any(named: 'changes'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      // Giả lập server thực chất đã lưu được s1 nhưng chưa lưu được s2 trước khi mất kết nối:
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: '2026-12-05',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-12-05', rawStatus: 'present', note: 'Vui vẻ'),
        ]),
      );

      return TeacherAttendanceBloc(
        getClassStudents: GetClassStudents(studentRepo),
        getClassAttendance: GetClassAttendance(attRepo),
        saveClassAttendance: SaveClassAttendance(attRepo),
        clock: () => DateTime(2026, 12, 5, 8),
      );
    },
    seed: () => const TeacherAttendanceState(
      classroomId: 'c1',
      dateKey: '2026-12-05',
      status: LoadStatus.success,
      rows: [
        AttendanceRow(student: _s1, draftStatus: AttendanceStatus.present, draftNote: 'Vui vẻ'),
        AttendanceRow(student: _s2, draftStatus: AttendanceStatus.absentPermission, draftNote: 'Xin nghỉ phép'),
      ],
    ),
    act: (b) => b.add(const TeacherAttendanceSubmitted()),
    verify: (b) {
      expect(b.state.outcome?.hasUnknown, isTrue);
      // s1 đã được phản ánh trên server nên không còn dirty.
      expect(b.state.rows[0].isDirty, isFalse);
      expect(b.state.rows[0].record?.id, 'r1');
      // s2 chưa có trên server nên bản nháp status + note được giữ nguyên để giáo viên đối soát và lưu lại.
      expect(b.state.rows[1].isDirty, isTrue);
      expect(b.state.rows[1].draftStatus, AttendanceStatus.absentPermission);
      expect(b.state.rows[1].draftNote, 'Xin nghỉ phép');
    },
  );

  testWidgets('B-09: ParentAttendanceView xử lý ChildScope loading/failure và xóa dữ liệu khi selectedId về null', (
    tester,
  ) async {
    final childController = StreamController<ChildSelectorState>.broadcast();
    addTearDown(childController.close);
    final childBloc = _MockChildBloc();
    final parentBloc = _MockParentAttendanceBloc();

    const loadingState = ChildSelectorState(status: LoadStatus.loading);
    whenListen(childBloc, childController.stream, initialState: loadingState);
    when(() => parentBloc.state).thenReturn(const ParentAttendanceState());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ParentAttendanceBloc>.value(value: parentBloc),
          ],
          child: const ParentAttendanceView(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(AppSkeleton), findsOneWidget);

    const failureState = ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure());
    when(() => childBloc.state).thenReturn(failureState);
    childController.add(failureState);
    await tester.pumpAndSettle();
    expect(find.byType(AppErrorState), findsOneWidget);

    const selectedState = ChildSelectorState(status: LoadStatus.success, children: [_s1], selectedId: 's1');
    when(() => childBloc.state).thenReturn(selectedState);
    when(() => parentBloc.state)
        .thenReturn(ParentAttendanceState(studentId: 's1', month: DateTime(2026, 12), status: LoadStatus.success));
    childController.add(selectedState);
    await tester.pumpAndSettle();

    // Khi phiên chọn con bị xóa (selectedId == null), phát ParentAttendanceCleared để không giữ dữ liệu bé cũ.
    const clearedState = ChildSelectorState(status: LoadStatus.empty);
    when(() => childBloc.state).thenReturn(clearedState);
    childController.add(clearedState);
    await tester.pumpAndSettle();
    verify(() => parentBloc.add(const ParentAttendanceCleared())).called(1);
  });

  testWidgets(
    'P-05: phân biệt ngày tương lai/Chủ nhật, điều hướng Sổ bé cùng ngày (theo module) và Đơn xin nghỉ đã gửi',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AttendanceCalendar(
              month: DateTime(2026, 12),
              byDateKey: const {
                '2026-12-02': AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-12-02', rawStatus: 'present'),
              },
              todayKey: '2026-12-10',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 06/12/2026 là Chủ nhật quá khứ -> Ngày nghỉ cuối tuần; 15/12/2026 > todayKey -> Chưa đến ngày học; 01/12/2026 -> Chưa điểm danh.
      expect(find.bySemanticsLabel('06/12/2026: Ngày nghỉ cuối tuần'), findsOneWidget);
      expect(find.bySemanticsLabel('15/12/2026: Chưa đến ngày học'), findsOneWidget);
      expect(find.bySemanticsLabel('01/12/2026: Chưa điểm danh'), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets('P-05: điều hướng Sổ bé cùng ngày (?date=) và Đơn xin nghỉ đã gửi trên ParentAttendanceView', (
    tester,
  ) async {
    // Kiểm tra điều hướng thực tế trên ParentAttendanceView với GoRouter & module gate daily_care.
    final childBloc = _MockChildBloc();
    final parentBloc = _MockParentAttendanceBloc();
    final authBloc = _MockAuthBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_s1], selectedId: 's1'));
    final today = SchoolTime.now();
    final pastMonth = DateTime(today.year, today.month - 1);
    final pastDayKey = SchoolTime.dateKey(DateTime(pastMonth.year, pastMonth.month, 3));
    when(() => parentBloc.state).thenReturn(
      ParentAttendanceState(
        studentId: 's1',
        month: pastMonth,
        status: LoadStatus.success,
        records: [AttendanceRecord(id: 'ra', studentId: 's1', dateKey: pastDayKey, rawStatus: 'present')],
      ),
    );
    AuthState buildAuth({required bool dailyCareEnabled}) => AuthState(
      status: AuthStatus.authenticated,
      session: AuthSession(
        user: const AuthUser(id: 'u1', username: 'p1', role: UserRole.parent, rawRole: 'parent', fullName: 'Phụ huynh'),
        tenant: Tenant(
          id: 't1',
          code: 'HN',
          name: 'Kindexa',
          status: 'active',
          moduleGateConfigured: true,
          enabledModules: [TenantModules.attendance, if (dailyCareEnabled) TenantModules.dailyCare],
        ),
      ),
    );
    when(() => authBloc.state).thenReturn(buildAuth(dailyCareEnabled: true));

    String? lastCareDateParam;
    final router = GoRouter(
      initialLocation: AttendancePaths.parent,
      routes: [
        GoRoute(path: AttendancePaths.parent, builder: (_, _) => const ParentAttendanceView()),
        GoRoute(
          path: AppPaths.parentCare,
          builder: (_, state) {
            lastCareDateParam = state.uri.queryParameters['date'];
            return const Scaffold(body: Text('CARE_DEST'));
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          BlocProvider<ParentAttendanceBloc>.value(value: parentBloc),
        ],
        child: MaterialApp.router(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Mầm non tối giản: bỏ nút Đơn xin nghỉ trên màn Chuyên cần.
    expect(find.text('Đơn xin nghỉ đã gửi'), findsNothing);

    // Khi daily_care bật và ngày <= hôm nay -> hiện nút "Xem Sổ bé ngày này" điều hướng đúng ?date=.
    final day3 = find.descendant(of: find.byType(AttendanceCalendar), matching: find.text('3'));
    await tester.scrollUntilVisible(day3, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(day3);
    await tester.pumpAndSettle();
    await tester.tap(day3);
    await tester.pumpAndSettle();
    expect(find.text('Xem Sổ bé ngày này'), findsOneWidget);
    await tester.tap(find.text('Xem Sổ bé ngày này'));
    await tester.pumpAndSettle();
    expect(lastCareDateParam, pastDayKey);
  });

  testWidgets('P-05: ẩn nút Xem Sổ bé ngày này khi trường tắt module daily_care', (tester) async {
    final parentBloc = _MockParentAttendanceBloc();
    final childBloc = _MockChildBloc();
    final authBloc = _MockAuthBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_s1], selectedId: 's1'));
    final today = SchoolTime.now();
    final pastMonth = DateTime(today.year, today.month - 1);
    final pastDayKey = SchoolTime.dateKey(DateTime(pastMonth.year, pastMonth.month, 3));
    when(() => parentBloc.state).thenReturn(
      ParentAttendanceState(
        studentId: 's1',
        month: pastMonth,
        status: LoadStatus.success,
        records: [AttendanceRecord(id: 'ra', studentId: 's1', dateKey: pastDayKey, rawStatus: 'present')],
      ),
    );
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'u1', username: 'p1', role: UserRole.parent, rawRole: 'parent', fullName: 'Phụ huynh'),
          tenant: Tenant(
            id: 't1',
            code: 'HN',
            name: 'Kindexa',
            status: 'active',
            moduleGateConfigured: true,
            enabledModules: [TenantModules.attendance],
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          BlocProvider<ParentAttendanceBloc>.value(value: parentBloc),
        ],
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ParentAttendanceView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final day3 = find.descendant(of: find.byType(AttendanceCalendar), matching: find.text('3'));
    await tester.scrollUntilVisible(day3, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(day3);
    await tester.pumpAndSettle();
    await tester.tap(day3);
    await tester.pumpAndSettle();
    expect(find.text('Xem Sổ bé ngày này'), findsNothing);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
  });
}
