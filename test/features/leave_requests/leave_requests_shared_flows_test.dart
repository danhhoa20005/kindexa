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
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/leave_requests/data/mappers/leave_request_mapper.dart';
import 'package:school_mobile/features/leave_requests/data/repositories/leave_request_repository_impl.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/leave_request_form_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/parent_leave_requests_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/teacher_leave_requests_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/widgets/leave_request_card.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockLeaveRepo extends Mock implements LeaveRequestRepository {}

class _MockLeaveListBloc extends MockBloc<LeaveRequestListEvent, LeaveRequestListState>
    implements LeaveRequestListBloc {}

class _MockLeaveFormBloc extends MockBloc<LeaveRequestFormEvent, LeaveRequestFormState>
    implements LeaveRequestFormBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');
const _classroom = Classroom(id: 'cls-1', name: 'Lớp Mầm 1', studentCount: 20);

const _pendingDec = LeaveRequest(
  id: 'lr-dec',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  requesterId: 'u-parent-1',
  requesterName: 'Chị Ngọc',
  startDate: '2026-12-05',
  endDate: '2026-12-05',
  reason: 'Bé đi khám định kỳ',
  status: 'pending',
);

const _cancelledNov = LeaveRequest(
  id: 'lr-nov',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  startDate: '2026-11-18',
  endDate: '2026-11-18',
  reason: 'Gia đình đổi lịch công tác',
  status: 'cancelled',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const LeaveRequestListStarted(studentId: 'stu-1'));
    registerFallbackValue(const LeaveRequestListRefreshed());
    registerFallbackValue(const LeaveRequestStatusFilterChanged(null));
    registerFallbackValue(const LeaveRequestMonthFilterChanged(null));
    registerFallbackValue(const LeaveRequestCancelRequested('lr-dec'));
    registerFallbackValue(
      LeaveRequestSubmitted(
        LeaveRequestDraft(
          studentId: 'stu-1',
          startDate: DateTime(2026, 12, 7),
          endDate: DateTime(2026, 12, 7),
          reason: 'Bé đi khám định kỳ',
        ),
      ),
    );
  });

  group('STT 21, 23, 59 — Data & Domain', () {
    test('Mapper trích requesterId và entity kiểm tra tháng/ngày chính xác', () {
      final mapped = LeaveRequestMapper.fromJson({
        '_id': 'lr-1',
        'studentId': 'stu-1',
        'requesterId': {'_id': 'u-99'},
        'startDate': '2026-11-30',
        'endDate': '2026-12-02',
        'reason': 'Nghỉ thăm ông bà',
        'status': 'cancelled',
      });
      expect(mapped.requesterId, 'u-99');
      expect(mapped.matchesMonth('2026-11'), isTrue);
      expect(mapped.matchesMonth('2026-12'), isTrue);
      expect(mapped.matchesMonth('2026-10'), isFalse);
      expect(mapped.coversDateKey('2026-12-01'), isTrue);
      expect(mapped.coversDateKey('2026-12-03'), isFalse);
    });

    test('Repository cancelLeaveRequest gọi PATCH và getClassAttendanceStatuses đọc map điểm danh', () async {
      final client = _MockApiClient();
      final repo = LeaveRequestRepositoryImpl(client);

      when(() => client.patch(ApiEndpoints.leaveRequestCancel('lr-1'))).thenAnswer((_) async => {'success': true});
      final cancelRes = await CancelLeaveRequest(repo)('lr-1');
      expect(cancelRes.isSuccess, isTrue);
      verify(() => client.patch(ApiEndpoints.leaveRequestCancel('lr-1'))).called(1);

      when(() => client.get(ApiEndpoints.attendanceByClass('cls-1'), query: {'date': '2026-12-05'}, cancellation: null))
          .thenAnswer(
            (_) async => {
              'data': [
                {'_id': 'att-1', 'studentId': 'stu-1', 'status': 'absent_permission'},
                {
                  '_id': 'att-2',
                  'studentId': {'_id': 'stu-2'},
                  'status': 'present',
                },
              ],
            },
          );

      final attRes = await repo.getClassAttendanceStatuses(classroomId: 'cls-1', dateKey: '2026-12-05');
      expect(attRes.valueOrNull, {'stu-1': 'absent_permission', 'stu-2': 'present'});
    });

    test('leaveCancelFailureMessage phân biệt 404/501 chưa mở API và 409 đã xử lý', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('vi'));
      expect(leaveCancelFailureMessage(l10n, const NotFoundFailure()), l10n.rdLeaveCancelNotOpenYet);
      expect(leaveCancelFailureMessage(l10n, const ModuleUnavailableFailure()), l10n.rdLeaveCancelNotOpenYet);
      expect(leaveCancelFailureMessage(l10n, const ServerFailure(statusCode: 405)), l10n.rdLeaveCancelNotOpenYet);
      expect(leaveCancelFailureMessage(l10n, const ConflictFailure()), l10n.rdLeaveCancelNoLongerAllowed);
    });
  });

  group('STT 21, 23, 59 — LeaveRequestListBloc', () {
    late _MockLeaveRepo repo;
    final fixedClock = DateTime.utc(2026, 12, 5, 2);

    setUp(() => repo = _MockLeaveRepo());

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'hủy đơn thành công tăng cancelSuccessTick và tự tải lại danh sách',
      setUp: () {
        var fetchCalls = 0;
        when(
          () => repo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          fetchCalls++;
          return Result.success(fetchCalls == 1 ? const [_pendingDec] : const [_cancelledNov]);
        });
        when(() => repo.cancelLeaveRequest('lr-dec')).thenAnswer((_) async => const Result.success(null));
      },
      build: () => LeaveRequestListBloc(
        GetLeaveRequests(repo),
        cancelLeaveRequest: CancelLeaveRequest(repo),
        canCancelPendingLeave: true,
        clock: () => fixedClock,
      ),
      act: (b) async {
        b.add(const LeaveRequestListStarted(studentId: 'stu-1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const LeaveRequestCancelRequested('lr-dec'));
      },
      wait: const Duration(milliseconds: 30),
      verify: (b) {
        expect(b.state.cancelSuccessTick, 1);
        expect(b.state.allItems, const [_cancelledNov]);
        verify(() => repo.cancelLeaveRequest('lr-dec')).called(1);
      },
    );

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'chế độ giáo viên tải kèm map điểm danh hôm nay và lọc theo tháng/trạng thái cancelled',
      setUp: () {
        when(
          () => repo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_pendingDec, _cancelledNov]));
        when(
          () => repo.getClassAttendanceStatuses(
            classroomId: 'cls-1',
            dateKey: '2026-12-05',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success({'stu-1': 'absent_permission'}));
      },
      build: () => LeaveRequestListBloc(GetLeaveRequests(repo), repository: repo, clock: () => fixedClock),
      act: (b) async {
        b.add(const LeaveRequestListStarted(classroomId: 'cls-1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const LeaveRequestMonthFilterChanged('2026-11'));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.attendanceDateKey, '2026-12-05');
        expect(b.state.attendanceByStudent['stu-1'], 'absent_permission');
        expect(b.state.attendanceFailure, isNull);
        expect(b.state.visibleItems, const [_cancelledNov]);
      },
    );

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'P-06 & T-06: canCancelPendingLeave=false chặn PATCH hủy đơn; lỗi tải điểm danh lớp được giữ trung thực trong attendanceFailure',
      setUp: () {
        when(
          () => repo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_pendingDec]));
        when(
          () => repo.getClassAttendanceStatuses(
            classroomId: 'cls-1',
            dateKey: '2026-12-05',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      },
      build: () => LeaveRequestListBloc(
        GetLeaveRequests(repo),
        cancelLeaveRequest: CancelLeaveRequest(repo),
        repository: repo,
        clock: () => fixedClock,
      ),
      act: (b) async {
        b.add(const LeaveRequestListStarted(classroomId: 'cls-1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const LeaveRequestCancelRequested('lr-dec'));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.canCancelPendingLeave, isFalse);
        expect(b.state.attendanceFailure, isA<NetworkFailure>());
        expect(b.state.attendanceByStudent, isEmpty);
        verifyNever(() => repo.cancelLeaveRequest(any()));
      },
    );
  });

  group('STT 21, 23, 59 — Widget flows', () {
    late _MockLeaveListBloc listBloc;
    late _MockChildBloc childBloc;
    late _MockClassBloc classBloc;
    late _MockAuthBloc authBloc;

    setUp(() async {
      await sl.reset();
      listBloc = _MockLeaveListBloc();
      childBloc = _MockChildBloc();
      classBloc = _MockClassBloc();
      authBloc = _MockAuthBloc();
      sl.registerFactory<LeaveRequestListBloc>(() => listBloc);
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
      when(
        () => classBloc.state,
      ).thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'cls-1'));
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: 'u-parent-1',
              username: 'parent1',
              role: UserRole.parent,
              rawRole: 'parent',
              fullName: 'Chị Ngọc',
            ),
            tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
          ),
        ),
      );
    });

    tearDown(sl.reset);

    testWidgets('ParentLeaveRequestsPage lọc tháng, chip Đã hủy và xác nhận hủy đơn chờ duyệt', (tester) async {
      tester.view.physicalSize = const Size(430, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      when(() => listBloc.state).thenReturn(
        const LeaveRequestListState(
          status: LoadStatus.success,
          studentId: 'stu-1',
          canCancelPendingLeave: true,
          allItems: [_pendingDec, _cancelledNov],
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ParentLeaveRequestsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đã hủy (1)'), findsOneWidget);
      expect(find.text('Tất cả tháng'), findsOneWidget);
      expect(find.text('12/2026'), findsOneWidget);
      expect(find.text('11/2026'), findsOneWidget);
      // Chỉ đơn pending hiện nút Hủy đơn nghỉ (1 nút duy nhất dù có 2 đơn).
      expect(find.text('Hủy đơn nghỉ'), findsOneWidget);

      await tester.ensureVisible(find.text('11/2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('11/2026'));
      verify(() => listBloc.add(const LeaveRequestMonthFilterChanged('2026-11'))).called(1);

      final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Hủy đơn nghỉ'), 200, scrollable: listScrollable);
      await tester.ensureVisible(find.text('Hủy đơn nghỉ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hủy đơn nghỉ'));
      await tester.pumpAndSettle();

      expect(find.text('Xác nhận hủy đơn xin nghỉ'), findsOneWidget);
      expect(find.textContaining('Bé Gia Hân'), findsWidgets);
      expect(find.textContaining('Bé đi khám định kỳ'), findsWidgets);

      await tester.tap(find.widgetWithText(FilledButton, 'Hủy đơn nghỉ'));
      await tester.pumpAndSettle();
      verify(() => listBloc.add(const LeaveRequestCancelRequested('lr-dec'))).called(1);
    });

    testWidgets('TeacherLeaveRequestsPage đối chiếu điểm danh hôm nay và giữ nghiêm quy tắc 59.4', (tester) async {
      when(() => listBloc.state).thenReturn(
        const LeaveRequestListState(
          status: LoadStatus.success,
          classroomId: 'cls-1',
          allItems: [_pendingDec, _cancelledNov],
          attendanceDateKey: '2026-12-05',
          attendanceByStudent: {'stu-1': 'absent_permission'},
        ),
      );

      await tester.pumpWidget(
        BlocProvider<ClassSelectorBloc>.value(
          value: classBloc,
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const TeacherLeaveRequestsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Điểm danh trong ngày: Vắng'), findsOneWidget);
      expect(find.text('Mở điểm danh lớp'), findsOneWidget);
      expect(find.textContaining('Đã hủy'), findsWidgets);
      // 59.4: Tuyệt đối không có nút duyệt / từ chối / hủy đơn trên màn giáo viên.
      expect(find.text('Duyệt'), findsNothing);
      expect(find.text('Từ chối'), findsNothing);
      expect(find.text('Hủy đơn nghỉ'), findsNothing);
    });

    testWidgets(
      'P-06: canCancelPendingLeave=false ẩn nút Hủy đơn và hiện hướng dẫn liên hệ trường; Form có ValueKey(child.id) và sheet kiểm tra trước gửi',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => listBloc.state).thenReturn(
          const LeaveRequestListState(status: LoadStatus.success, studentId: 'stu-1', allItems: [_pendingDec]),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ParentLeaveRequestsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hủy đơn nghỉ'), findsNothing);
        final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
        await tester.scrollUntilVisible(
          find.textContaining('liên hệ giáo viên lớp hoặc văn phòng'),
          200,
          scrollable: listScrollable,
        );
        expect(find.textContaining('liên hệ giáo viên lớp hoặc văn phòng'), findsOneWidget);
        verifyNever(() => listBloc.add(any(that: isA<LeaveRequestCancelRequested>())));

        // Kiểm tra LeaveRequestFormPage: ValueKey(child.id) + sheet xem lại trước gửi.
        final formBloc = _MockLeaveFormBloc();
        when(() => formBloc.state).thenReturn(const LeaveRequestFormState());
        sl.registerFactory<LeaveRequestFormBloc>(() => formBloc);

        await tester.pumpWidget(
          BlocProvider<ChildSelectorBloc>.value(
            value: childBloc,
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const LeaveRequestFormPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('stu-1')), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'Bé đi khám sức khỏe định kỳ cùng mẹ');
        await tester.pump();
        await tester.ensureVisible(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();

        // Chưa gửi ngay — phải mở bottom sheet kiểm tra trước khi gửi.
        verifyNever(() => formBloc.add(any()));
        expect(find.text('Kiểm tra đơn xin nghỉ trước khi gửi'), findsOneWidget);
        expect(find.text('Bé Gia Hân'), findsOneWidget);
        expect(find.text('Lớp Mầm 1'), findsWidgets);
        expect(find.textContaining('1 ngày'), findsOneWidget);
        expect(find.text('Bé đi khám sức khỏe định kỳ cùng mẹ'), findsWidgets);

        await tester.tap(find.text('Xác nhận gửi đơn'));
        await tester.pumpAndSettle();
        verify(() => formBloc.add(any(that: isA<LeaveRequestSubmitted>()))).called(1);
      },
    );

    testWidgets(
      'T-06: TeacherLeaveRequestsPage cảnh báo đơn đã duyệt chưa đồng bộ / lệch điểm danh, báo lỗi điểm danh trung thực, lọc tháng và tự refresh khi quay về từ điểm danh',
      (tester) async {
        const approvedUnmarked = LeaveRequest(
          id: 'lr-app-1',
          studentId: 'stu-1',
          studentName: 'Bé Gia Hân',
          classroomId: 'cls-1',
          startDate: '2026-12-05',
          endDate: '2026-12-05',
          reason: 'Xin nghỉ phép khám răng',
          status: 'approved',
        );
        const approvedMismatch = LeaveRequest(
          id: 'lr-app-2',
          studentId: 'stu-2',
          studentName: 'Bé Minh Khôi',
          classroomId: 'cls-1',
          startDate: '2026-12-05',
          endDate: '2026-12-05',
          reason: 'Gia đình có việc bận',
          status: 'approved',
        );

        when(() => listBloc.state).thenReturn(
          const LeaveRequestListState(
            status: LoadStatus.success,
            classroomId: 'cls-1',
            allItems: [approvedUnmarked, approvedMismatch, _cancelledNov],
            attendanceDateKey: '2026-12-05',
            attendanceByStudent: {'stu-2': 'present'},
          ),
        );

        final router = GoRouter(
          initialLocation: LeaveRequestsPaths.teacherList,
          routes: [
            GoRoute(path: LeaveRequestsPaths.teacherList, builder: (_, _) => const TeacherLeaveRequestsPage()),
            GoRoute(
              path: AttendancePaths.teacher,
              builder: (ctx, _) => Scaffold(
                body: ElevatedButton(onPressed: () => ctx.pop(), child: const Text('BACK_FROM_ATT')),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          BlocProvider<ClassSelectorBloc>.value(
            value: classBloc,
            child: MaterialApp.router(
              theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Có thanh lọc tháng, cảnh báo đơn đã duyệt chưa chấm (stu-1) và lệch trạng thái Có mặt (stu-2).
        expect(find.text('12/2026'), findsOneWidget);
        expect(find.text('11/2026'), findsOneWidget);
        expect(find.textContaining('cần đối chiếu và ghi nhận Nghỉ có phép'), findsOneWidget);
        expect(find.textContaining('điểm danh đang ghi: Có mặt'), findsOneWidget);
        expect(find.text('Duyệt'), findsNothing);
        expect(find.text('Từ chối'), findsNothing);

        // Mở điểm danh lớp rồi quay về -> tự động phát LeaveRequestListRefreshed.
        await tester.tap(find.text('Mở điểm danh lớp').first);
        await tester.pumpAndSettle();
        expect(find.text('BACK_FROM_ATT'), findsOneWidget);
        await tester.tap(find.text('BACK_FROM_ATT'));
        await tester.pumpAndSettle();
        verify(() => listBloc.add(const LeaveRequestListRefreshed())).called(1);
      },
    );

    testWidgets(
      'T-06: TeacherLeaveRequestsPage khi tải điểm danh lỗi hiện ptUpLeaveAttLoadFailed, không giả vờ chưa chấm',
      (tester) async {
        const approvedUnmarked = LeaveRequest(
          id: 'lr-app-1',
          studentId: 'stu-1',
          studentName: 'Bé Gia Hân',
          classroomId: 'cls-1',
          startDate: '2026-12-05',
          endDate: '2026-12-05',
          reason: 'Xin nghỉ phép khám răng',
          status: 'approved',
        );
        when(() => listBloc.state).thenReturn(
          const LeaveRequestListState(
            status: LoadStatus.success,
            classroomId: 'cls-1',
            allItems: [approvedUnmarked],
            attendanceDateKey: '2026-12-05',
            attendanceFailure: NetworkFailure(),
          ),
        );
        await tester.pumpWidget(
          BlocProvider<ClassSelectorBloc>.value(
            value: classBloc,
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const TeacherLeaveRequestsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Chưa tải được điểm danh hôm nay để đối chiếu.'), findsOneWidget);
        expect(find.textContaining('cần đối chiếu và ghi nhận Nghỉ có phép'), findsNothing);
      },
    );
  });
}
