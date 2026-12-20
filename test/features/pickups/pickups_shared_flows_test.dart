import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/notifications/data/mappers/notifications_mapper.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_mapper.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/create_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/parent_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/pickup_record_card.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

class _MockCreatePickupBloc extends MockBloc<CreatePickupEvent, CreatePickupState> implements CreatePickupBloc {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

const _child = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Lớp Mầm 1');
const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 20);

void main() {
  setUpAll(() {
    registerFallbackValue(const DirectHandoverParams(studentId: 's1', pickupDate: '2026-12-05', pickerId: 'pk1'));
    registerFallbackValue(const ChildSelected('s1'));
  });

  group('STT 28, 29, 33, 68, 69 — Enum translation & TeacherPickupBloc date history', () {
    test('formatPickerRelationLabel và formatPickerVehicleLabel dịch đúng mã tiếng Anh sang vi/en', () {
      expect(formatPickerRelationLabel('grandparent', 'vi'), 'Ông / Bà');
      expect(formatPickerRelationLabel('grandmother', 'en'), 'Grandmother');
      expect(formatPickerRelationLabel('Người thân khác', 'vi'), 'Người thân khác');
      expect(formatPickerRelationLabel('father', 'vi'), 'Bố');
      expect(formatPickerRelationLabel('mother', 'vi'), 'Mẹ');
      expect(formatPickerRelationLabel('father', 'en'), 'Father');
      expect(formatPickerRelationLabel('paternal_grandfather', 'vi'), 'Ông nội');
      expect(formatPickerVehicleLabel('motorbike', 'vi'), 'Xe máy');
      expect(formatPickerVehicleLabel('car', 'en'), 'Car');
    });

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'TeacherPickupDateChanged tải roster ngày quá khứ và khóa mọi thao tác bàn giao/hoàn tác',
      build: () {
        final repo = _MockPickupRepo();
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: '2026-12-04',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupClassRoster(
              classroomId: 'c1',
              classroomName: 'Lớp Mầm 1',
              pickupDate: '2026-12-04',
              summary: PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
              roster: [PickupRosterItem(studentId: 's1', fullName: 'Bé Gia Hân', attendanceStatus: 'present')],
            ),
          ),
        );
        return TeacherPickupBloc(
          getRoster: GetPickupClassRoster(repo),
          confirmPickup: ConfirmPickup(repo),
          directHandover: DirectHandover(repo),
          undoHandover: UndoHandover(repo),
          today: () => '2026-12-05',
          now: () => DateTime(2026, 12, 5, 16),
        );
      },
      seed: () => const TeacherPickupState(classroomId: 'c1', status: LoadStatus.success),
      act: (b) async {
        b.add(const TeacherPickupDateChanged('2026-12-04'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b.add(
          const TeacherPickupHandoverSubmitted(
            TeacherHandoverRequest(studentId: 's1', studentName: 'Bé Gia Hân', identityVerified: true, pickerId: 'pk1'),
          ),
        );
      },
      verify: (b) {
        expect(b.state.selectedDate, '2026-12-04');
        expect(b.state.isReadOnlyDate('2026-12-05'), isTrue);
        expect(b.state.actionStatus, SubmitStatus.idle);
      },
    );
  });

  group('STT 28, 29, 33, 68, 69 — Widget flows', () {
    testWidgets('ParentPickupView dịch quan hệ father/mother, hiện huy hiệu xác minh, xe và tên học sinh', (
      tester,
    ) async {
      final childBloc = _MockChildBloc();
      final pickupBloc = _MockParentPickupBloc();
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 's1'));
      when(() => pickupBloc.state).thenReturn(
        const ParentPickupState(
          studentId: 's1',
          todayKey: '2026-12-05',
          status: LoadStatus.success,
          authorizedPickers: [
            AuthorizedPicker(
              id: 'pk1',
              fullName: 'Anh Trần Văn Hùng',
              relationship: 'father',
              phone: '0909111222',
              vehicleType: 'car',
              vehiclePlate: '51A-123.45',
            ),
          ],
          records: [
            PickupRecord(
              id: 'rec-1',
              studentId: 's1',
              studentName: 'Bé Gia Hân',
              pickupDate: '2026-12-05',
              picker: PickerInfo(pickerId: 'pk1', fullName: 'Anh Trần Văn Hùng', relationship: 'father'),
              status: 'scheduled',
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ParentPickupBloc>.value(value: pickupBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ParentPickupView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Học sinh: Bé Gia Hân'), findsOneWidget);
      expect(find.text('Anh Trần Văn Hùng (Bố)'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Đã trường xác minh'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Đã trường xác minh'), findsOneWidget);
      expect(find.text('Bố · 0909111222'), findsOneWidget);
      expect(find.text('Phương tiện: Ô tô - 51A-123.45'), findsOneWidget);
    });

    testWidgets('CreatePickupView hiển thị thẻ hướng dẫn đăng ký người đón mới và dịch relationship', (tester) async {
      final childBloc = _MockChildBloc();
      final createBloc = _MockCreatePickupBloc();
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 's1'));
      when(() => createBloc.state).thenReturn(
        const CreatePickupState(studentId: 's1', loadStatus: LoadStatus.empty, pickers: [], pickupDate: '2026-12-05'),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<CreatePickupBloc>.value(value: createBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CreatePickupView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có người đón trong danh sách?'), findsOneWidget);
      expect(find.text('Yêu cầu thêm người đón'), findsOneWidget);
    });

    testWidgets('TeacherPickupView ở ngày quá khứ hiện banner chỉ đọc và ẩn nút bàn giao/hoàn tác', (tester) async {
      final classBloc = _MockClassBloc();
      final pickupBloc = _MockTeacherPickupBloc();
      when(() => classBloc.state)
          .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));
      when(() => pickupBloc.state).thenReturn(
        const TeacherPickupState(
          classroomId: 'c1',
          selectedDate: '2020-01-15',
          status: LoadStatus.success,
          classRoster: PickupClassRoster(
            classroomId: 'c1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: '2020-01-15',
            summary: PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
            roster: [
              PickupRosterItem(
                studentId: 's1',
                fullName: 'Bé Gia Hân',
                attendanceStatus: 'present',
                isPresentToday: true,
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const TeacherPickupView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đang xem lịch sử. Chỉ bàn giao hoặc hoàn tác trong hôm nay.'), findsOneWidget);
      expect(find.text('Bàn giao'), findsNothing);
      expect(find.text('Hoàn tác'), findsNothing);
    });

    testWidgets('HandoverVerificationSheet có nút Xác minh mã OTP đón bé gọi callback chọn sẵn học sinh', (
      tester,
    ) async {
      var otpTriggered = false;
      const item = PickupRosterItem(
        studentId: 's1',
        fullName: 'Bé Gia Hân',
        attendanceStatus: 'present',
        isPresentToday: true,
        pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Chị Ngọc', relationship: 'mother')],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: HandoverVerificationSheet(item: item, onVerifyOtp: () => otpTriggered = true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mẹ'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Xác minh mã OTP đón bé'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Xác minh mã OTP đón bé'));
      await tester.pumpAndSettle();

      expect(otpTriggered, isTrue);
    });

    testWidgets(
      'P-07 & PT-02: thứ tự 4 mục Đón trẻ, confirmationNote + huy hiệu OTP khi đã bàn giao, khóa module profileRequests, ChildScope trên CreatePickupView & chi tiết OTP trên NotificationsPage',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // 1. Mapper đọc confirmationNote.
        final mapped = PickupMapper.record({
          '_id': 'rec-otp',
          'studentId': 's1',
          'pickupDate': '2026-12-04',
          'status': 'confirmed',
          'authorizationMethod': 'otp',
          'confirmationNote': 'Đã đối chiếu CCCD ông nội tại cổng chính',
          'picker': {'fullName': 'Ông Nội Hùng', 'relationship': 'grandfather'},
        });
        expect(mapped.confirmationNote, 'Đã đối chiếu CCCD ông nội tại cổng chính');

        // 2. Thứ tự 4 khối trên ParentPickupView + huy hiệu OTP + confirmationNote + gating profileRequestsAnyOf.
        final childBloc = _MockChildBloc();
        final pickupBloc = _MockParentPickupBloc();
        final authBloc = _MockAuthBloc();
        const child2 = StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', classroomId: 'c2', className: 'Chồi 1');
        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(status: LoadStatus.success, children: [_child, child2], selectedId: 's1'),
        );
        when(() => authBloc.state).thenReturn(
          const AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(
                id: 'u1',
                username: 'p1',
                role: UserRole.parent,
                rawRole: 'parent',
                fullName: 'Chị Ngọc',
                linkedStudentIds: ['s1', 's2'],
              ),
              tenant: Tenant(
                id: 't1',
                code: 'HN',
                name: 'Kindexa',
                status: 'active',
                moduleGateConfigured: true,
                // Tắt cả feedback và pickups -> ẩn lối vào /parent/profile-requests/new.
                enabledModules: [TenantModules.notifications],
              ),
            ),
          ),
        );
        when(() => pickupBloc.state).thenReturn(
          ParentPickupState(
            studentId: 's1',
            todayKey: '2026-12-05',
            status: LoadStatus.success,
            authorizedPickers: const [
              AuthorizedPicker(id: 'pk1', fullName: 'Chị Ngọc', relationship: 'mother', phone: '0909'),
            ],
            records: [
              const PickupRecord(
                id: 'today-sched',
                studentId: 's1',
                pickupDate: '2026-12-05',
                picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Ngọc', relationship: 'mother'),
                status: 'scheduled',
              ),
              mapped,
            ],
          ),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<ParentPickupBloc>.value(value: pickupBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ParentPickupView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final y1 = tester.getTopLeft(find.text('Lịch đón và bàn giao')).dy;
        final y2 = tester.getTopLeft(find.text('Đăng ký người đón')).dy;
        final y3 = tester.getTopLeft(find.text('Lịch sử bàn giao gần đây')).dy;
        final y4 = tester.getTopLeft(find.text('Người được phép đón')).dy;
        expect(y1, lessThan(y2));
        expect(y2, lessThan(y3));
        expect(y3, lessThan(y4));

        expect(find.text('Đã xác minh OTP'), findsOneWidget);
        expect(find.text('Ghi chú bàn giao: Đã đối chiếu CCCD ông nội tại cổng chính'), findsOneWidget);
        // Khi profileRequestsAnyOf tắt -> không hiện nút Yêu cầu đổi danh sách đón.
        expect(find.text('Yêu cầu đổi danh sách đón'), findsNothing);
      },
    );

    testWidgets('PT-02: CreatePickupView bọc ChildScope hiển thị skeleton khi ChildSelectorBloc đang tải', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final childBloc = _MockChildBloc();
      final createBloc = _MockCreatePickupBloc();
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated));
      when(() => createBloc.state).thenReturn(const CreatePickupState());
      when(() => childBloc.state).thenReturn(const ChildSelectorState(status: LoadStatus.loading));

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<CreatePickupBloc>.value(value: createBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CreatePickupView(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(AppSkeleton), findsOneWidget);
    });

    testWidgets(
      'P-07 & PT-02: NotificationsPage đồng bộ con liên kết (s2) và mở chi tiết đọc mã OTP khi có otpChallengeId',
      (tester) async {
        const child2 = StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', classroomId: 'c2', className: 'Lá 1');
        final authBloc = _MockAuthBloc();
        final childBloc = _MockChildBloc();
        when(() => authBloc.state).thenReturn(
          const AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(
                id: 'u1',
                username: 'p1',
                role: UserRole.parent,
                rawRole: 'parent',
                fullName: 'Chị Ngọc',
                linkedStudentIds: ['s1', 's2'],
              ),
              tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
            ),
          ),
        );
        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(status: LoadStatus.success, children: [_child, child2], selectedId: 's1'),
        );
        final otpNotif = NotificationsMapper.item({
          '_id': 'n-otp',
          'title': 'Mã OTP xác nhận đón hộ',
          'message': 'Mã xác nhận đón Bé Minh Khôi là 482910 (hiệu lực 5 phút).',
          'link': '/pickups',
          'isRead': true,
          'metadata': {'studentId': 's2', 'otpChallengeId': 'ch-99'},
        });
        expect(otpNotif.metadata['otpChallengeId'], 'ch-99');

        final notifBloc = _MockNotificationsBloc();
        when(() => notifBloc.state)
            .thenReturn(NotificationsState(status: LoadStatus.success, items: [otpNotif], unreadCount: 0));

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<NotificationsBloc>.value(value: notifBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const NotificationsView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Mã OTP xác nhận đón hộ'));
        await tester.pumpAndSettle();

        verify(() => childBloc.add(const ChildSelected('s2'))).called(1);
        expect(find.text('Đóng'), findsOneWidget);
        expect(find.textContaining('482910'), findsNWidgets(2));
      },
    );
  });
}
