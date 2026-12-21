import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/shell/home_widget_sync.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/platform/home_screen_widget_service.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/utils/care_note_severity.dart';
import 'package:school_mobile/core/widgets/home_quick_action.dart';
import 'package:school_mobile/core/widgets/lucian_inline_alert.dart';
import 'package:school_mobile/core/widgets/lucian_jelly_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_live_capsule.dart';
import 'package:school_mobile/core/widgets/lucian_sliding_frame_picker.dart';
import 'package:school_mobile/core/widgets/lucian_sliding_pill_shelf.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcement_form_page.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/student_attendance_history_sheet.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/teacher_attendance_overview.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_safety_dialog.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_content_card.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_quick_preset_sheet.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/student_note_sheet.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_today_ribbon.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/quick_add_authorized_picker_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/data/mappers/teacher_home_mapper.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockParentHomeBloc extends MockBloc<ParentHomeEvent, ParentHomeState> implements ParentHomeBloc {}

class _MockTeacherHomeBloc extends MockBloc<TeacherHomeEvent, TeacherHomeState> implements TeacherHomeBloc {}

class _MockParentAttendanceBloc extends MockBloc<ParentAttendanceEvent, ParentAttendanceState>
    implements ParentAttendanceBloc {}

class _MockChatThreadBloc extends MockBloc<ChatThreadEvent, ChatThreadState> implements ChatThreadBloc {}

class _MockAnnouncementFormBloc extends MockBloc<AnnouncementFormEvent, AnnouncementFormState>
    implements AnnouncementFormBloc {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockChatModerationRepo extends Mock implements ChatRepository, ChatSafetyModerationRepository {}

class _RecordingWidgetService implements HomeScreenWidgetService {
  final List<HomeWidgetSnapshot> snapshots = <HomeWidgetSnapshot>[];
  int clearCalls = 0;

  @override
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot) async {
    snapshots.add(snapshot);
  }

  @override
  Future<void> clear() async {
    clearCalls++;
    snapshots.clear();
  }

  @override
  Future<bool> isPinSupported() async => true;

  @override
  Future<bool> requestPinWidget(HomeWidgetKind kind) async => true;
}

AuthState _parentAuth() => const AuthState(
  status: AuthStatus.authenticated,
  session: AuthSession(
    user: AuthUser(id: 'p-1', username: 'ph_test', role: UserRole.parent, rawRole: 'parent', fullName: 'Phụ huynh QA'),
    tenant: Tenant(id: 't-1', code: 'QA-A', name: 'Mầm non QA A', status: 'active'),
  ),
);

AuthState _teacherAuth() => const AuthState(
  status: AuthStatus.authenticated,
  session: AuthSession(
    user: AuthUser(
      id: 't-1',
      username: 'gv_test',
      role: UserRole.teacher,
      rawRole: 'teacher',
      fullName: 'Giáo viên QA',
    ),
    tenant: Tenant(id: 't-1', code: 'QA-A', name: 'Mầm non QA A', status: 'active'),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
    registerFallbackValue(const ConfirmPickupParams(pickupId: 'p1'));
    registerFallbackValue(const DirectHandoverParams(studentId: 's1', pickupDate: '2026-12-20', pickerId: 'pk1'));
    registerFallbackValue(const SaveAuthorizedPickersParams(studentId: 's1', authorizedPickers: []));
  });

  tearDown(() async {
    if (sl.isRegistered<HomeScreenWidgetService>()) {
      sl.unregister<HomeScreenWidgetService>();
    }
  });

  group('PT-P0-02 & PT-P0-03 — Home Widget Scope Isolation & Child Data Privacy', () {
    testWidgets(
      'PT-P0-02/03: Đổi bé A->B hoặc mất liên kết không bao giờ ghép dữ liệu cũ và không lưu PII trẻ ra đĩa',
      (tester) async {
        final service = _RecordingWidgetService();
        sl.registerSingleton<HomeScreenWidgetService>(service);

        final authBloc = _MockAuthBloc();
        final childBloc = _MockChildSelectorBloc();
        final homeBloc = _MockParentHomeBloc();

        const childA = StudentSummary(id: 'stu-a', fullName: 'Bé Giả Định A', className: 'Lớp Mầm A');
        const childB = StudentSummary(id: 'stu-b', fullName: 'Bé Giả Định B', className: 'Lớp Chồi B');

        final childCtrl = StreamController<ChildSelectorState>.broadcast();
        final homeCtrl = StreamController<ParentHomeState>.broadcast();
        addTearDown(() async {
          await childCtrl.close();
          await homeCtrl.close();
        });

        var currentChildState = const ChildSelectorState(
          status: LoadStatus.success,
          children: [childA, childB],
          selectedId: 'stu-a',
        );
        final currentHomeState = ParentHomeState(
          studentId: 'stu-a',
          attendance: HomeSectionState(
            status: LoadStatus.success,
            data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 12, 20, 0, 35)),
          ),
          todayPickup: const HomeSectionState(
            status: LoadStatus.success,
            data: TodayPickupStatus(status: 'scheduled', pickerName: 'Người Đón A', expectedPickupTime: '16:30'),
          ),
          personalCare: const HomeSectionState(
            status: LoadStatus.success,
            data: TodayPersonalCare(dateKey: '2026-12-20', meals: 'Ăn cháo riêng A', sleep: 'Ngủ 90 phút A'),
          ),
          classCare: const HomeSectionState(
            status: LoadStatus.success,
            data: TodayClassCare(dateKey: '2026-12-20', meals: 'Cả lớp ăn súp chung'),
          ),
        );

        when(() => authBloc.state).thenReturn(_parentAuth());
        when(() => childBloc.state).thenAnswer((_) => currentChildState);
        whenListen(childBloc, childCtrl.stream);
        when(() => homeBloc.state).thenAnswer((_) => currentHomeState);
        whenListen(homeBloc, homeCtrl.stream);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ChildSelectorBloc>.value(value: childBloc),
                BlocProvider<ParentHomeBloc>.value(value: homeBloc),
              ],
              child: const ParentHomeWidgetSyncListener(child: SizedBox()),
            ),
          ),
        );
        await tester.pump();

        // PT-P0-03: Mặc định gói ghi xuống đĩa không chứa tên bé, lớp, tên người đón hay nội dung ăn/ngủ.
        expect(service.snapshots, isNotEmpty);
        final diskPayloadA = service.snapshots.last.toChannelMap().values.join(' | ');
        expect(diskPayloadA, isNot(contains('Bé Giả Định A')));
        expect(diskPayloadA, isNot(contains('Lớp Mầm A')));
        expect(diskPayloadA, isNot(contains('Người Đón A')));
        expect(diskPayloadA, isNot(contains('Ăn cháo riêng A')));
        expect(diskPayloadA, isNot(contains('Cả lớp ăn súp chung')));

        // PT-P0-02: Người dùng đổi sang Bé B trong khi ParentHomeBloc vẫn đang giữ state của stu-a.
        final countBeforeSwitch = service.snapshots.length;
        final clearsBeforeSwitch = service.clearCalls;
        currentChildState = const ChildSelectorState(
          status: LoadStatus.success,
          children: [childA, childB],
          selectedId: 'stu-b',
        );
        childCtrl.add(currentChildState);
        await tester.pump();

        // Phải xóa/trung hòa snapshot cũ ngay khi lệch scope, tuyệt đối không đẩy snapshot ghép Bé B với stu-a.
        for (final s in service.snapshots) {
          final raw = s.toChannelMap().values.join(' | ');
          expect(raw.contains('Bé Giả Định B') && raw.contains('Người Đón A'), isFalse);
        }
        expect(service.clearCalls > clearsBeforeSwitch || service.snapshots.length == countBeforeSwitch, isTrue);

        // Thu hồi liên kết bé (selected == null) -> bắt buộc clear() ngay lập tức.
        final clearsBeforeRevoke = service.clearCalls;
        currentChildState = const ChildSelectorState(status: LoadStatus.empty, children: []);
        childCtrl.add(currentChildState);
        await tester.pump();
        expect(service.clearCalls, greaterThan(clearsBeforeRevoke));
        expect(service.snapshots, isEmpty);
      },
    );

    testWidgets('PT-P0-02/03: Giáo viên đổi lớp hoặc mất phân công lớp xóa sạch widget và không lộ sĩ số/lớp ra đĩa', (
      tester,
    ) async {
      final service = _RecordingWidgetService();
      sl.registerSingleton<HomeScreenWidgetService>(service);

      final authBloc = _MockAuthBloc();
      final classBloc = _MockClassSelectorBloc();
      final homeBloc = _MockTeacherHomeBloc();

      final classCtrl = StreamController<ClassSelectorState>.broadcast();
      addTearDown(classCtrl.close);

      const room1 = Classroom(id: 'cls-1', name: 'Lớp Lá 1', studentCount: 25);
      var currentClassState = const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [room1],
        selectedId: 'cls-1',
      );

      when(() => authBloc.state).thenReturn(_teacherAuth());
      when(() => classBloc.state).thenAnswer((_) => currentClassState);
      whenListen(classBloc, classCtrl.stream);
      when(() => homeBloc.state).thenReturn(
        const TeacherHomeState(
          classroomId: 'cls-1',
          classOverview: SectionSlice(
            status: LoadStatus.success,
            data: ClassOverview(
              className: 'Lớp Lá 1',
              totalStudents: 25,
              present: 22,
              late: 0,
              absent: 3,
              absentPermission: 0,
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
            ],
            child: const TeacherHomeWidgetSyncListener(child: SizedBox()),
          ),
        ),
      );
      await tester.pump();

      expect(service.snapshots, isNotEmpty);
      final diskPayload = service.snapshots.last.toChannelMap().values.join(' | ');
      expect(diskPayload, isNot(contains('Lớp Lá 1')));
      expect(diskPayload, isNot(contains('22/25')));

      // Mất phân công lớp -> clear() ngay lập tức.
      currentClassState = const ClassSelectorState(status: LoadStatus.empty, classrooms: []);
      classCtrl.add(currentClassState);
      await tester.pump();
      expect(service.clearCalls, greaterThan(0));
    });
  });

  group('PT-P0-04 & PT-P1-02 — Cảnh báo dị ứng sốc phản vệ / lỗi tải fail-closed ghim đầu mức Danger', () {
    testWidgets('Anaphylaxis và lỗi tải dietaryAlerts hiển thị mức Danger và đứng TRÊN thẻ điểm danh', (tester) async {
      final parsed = TeacherHomeMapper.dietaryAlerts({
        'classroomName': 'Lớp Mầm 1',
        'count': 1,
        'blockedAllergens': ['Đậu phộng'],
        'data': [
          {
            'studentId': 's-allergy-1',
            'studentName': 'Bé Giả Định Dị Ứng',
            'allergies': [
              {'allergen': 'Đậu phộng', 'severity': 'anaphylaxis', 'note': 'Sốc phản vệ'},
            ],
          },
        ],
      });

      final authBloc = _MockAuthBloc();
      final homeBloc = _MockTeacherHomeBloc();
      when(() => authBloc.state).thenReturn(_teacherAuth());

      final stateAnaphylaxis = TeacherHomeState(
        classroomId: 'cls-1',
        classOverview: const SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Lớp Mầm 1',
            totalStudents: 24,
            present: 21,
            late: 0,
            absent: 1,
            absentPermission: 0,
          ),
        ),
        dietaryAlerts: SectionSlice(status: LoadStatus.success, data: parsed),
      );
      when(() => homeBloc.state).thenReturn(stateAnaphylaxis);

      final theme = AppTheme.build(RoleTheme.teacher, Brightness.light);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
              ],
              child: TeacherTodayBentoGrid(state: stateAnaphylaxis, onRetryOverview: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dietaryFinder = find.byKey(const ValueKey('teacher_dietary_notice'));
      expect(dietaryFinder, findsOneWidget);
      final dangerBg = tester.element(dietaryFinder).semantic.dangerContainer;
      final dietaryAction = tester.widget<HomeQuickAction>(dietaryFinder);
      expect(dietaryAction.bg, dangerBg);

      final dietaryTopY = tester.getTopLeft(dietaryFinder).dy;
      final attendanceHeroTopY = tester.getTopLeft(find.textContaining('21/24')).dy;
      expect(dietaryTopY, lessThan(attendanceHeroTopY));

      // Khi tải dietaryAlerts lỗi (failure != null) cũng phải tô đỏ Danger fail-closed và đứng trên đầu.
      final stateFailed = TeacherHomeState(
        classroomId: 'cls-1',
        classOverview: stateAnaphylaxis.classOverview,
        dietaryAlerts: const SectionSlice(status: LoadStatus.failure, failure: NetworkFailure()),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
              ],
              child: TeacherTodayBentoGrid(state: stateFailed, onRetryOverview: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final failedAction = tester.widget<HomeQuickAction>(find.byKey(const ValueKey('teacher_dietary_notice')));
      expect(failedAction.bg, dangerBg);
    });
  });

  group('PT-P0-05 — TeacherPickupBloc chặn bàn giao ngoài scope / đã về / người đón thu hồi', () {
    const roster = PickupClassRoster(
      classroomId: 'c1',
      classroomName: 'Lớp Mầm 1',
      pickupDate: '2026-12-20',
      summary: PickupRosterSummary(totalStudents: 2, presentCount: 2, departedCount: 1, waitingCount: 1),
      roster: [
        PickupRosterItem(
          studentId: 's1',
          fullName: 'Bé Chờ Đón',
          attendanceStatus: 'present',
          isPresentToday: true,
          pickerOptions: [PickupOption(key: 'picker:pk1', pickerId: 'pk1', fullName: 'Mẹ Hợp Lệ', relationship: 'Mẹ')],
        ),
        PickupRosterItem(
          studentId: 's2',
          fullName: 'Bé Đã Về',
          attendanceStatus: 'present',
          isPresentToday: true,
          departed: true,
          confirmedPickupId: 'cp2',
        ),
      ],
    );

    test('Chặn học sinh ngoài lớp, học sinh đã bàn giao và người đón đã bị thu hồi trước khi gọi API', () async {
      final repo = _MockPickupRepo();
      final bloc = TeacherPickupBloc(
        getRoster: GetPickupClassRoster(repo),
        confirmPickup: ConfirmPickup(repo),
        directHandover: DirectHandover(repo),
        undoHandover: UndoHandover(repo),
        today: () => '2026-12-20',
      );
      addTearDown(bloc.close);

      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: '2026-12-20',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(roster));

      bloc.add(const TeacherPickupClassChanged('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // 1. Học sinh lớp khác
      bloc.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 's-other-class',
            studentName: 'Bé Lớp Khác',
            identityVerified: true,
            pickerId: 'pk1',
            pickerKey: 'picker:pk1',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.actionStatus, SubmitStatus.failure);

      // 2. Học sinh đã bàn giao (departed == true)
      bloc.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 's2',
            studentName: 'Bé Đã Về',
            identityVerified: true,
            pickerId: 'pk1',
            pickerKey: 'picker:pk1',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.actionStatus, SubmitStatus.failure);

      // 3. Người đón đã thu hồi (không còn trong pickerOptions)
      bloc.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 's1',
            studentName: 'Bé Chờ Đón',
            identityVerified: true,
            pickerId: 'pk-revoked',
            pickerKey: 'picker:pk-revoked',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.actionStatus, SubmitStatus.failure);

      verifyNever(() => repo.directHandover(any()));
      verifyNever(() => repo.confirmPickup(any()));
    });

    testWidgets('HandoverPickerPhotoCard có nút tải lại ảnh và tự bỏ tích photoCompared khi tải lại', (tester) async {
      const itemWithPhoto = PickupRosterItem(
        studentId: 's1',
        fullName: 'Bé Giả Định',
        attendanceStatus: 'present',
        isPresentToday: true,
        scheduledPickup: PickupRecord(
          id: 'sp1',
          studentId: 's1',
          pickupDate: '2026-12-20',
          status: 'scheduled',
          picker: PickerInfo(
            pickerId: 'pk1',
            fullName: 'Mẹ Giả Định',
            relationship: 'Mẹ',
            hasPhoto: true,
            photoUrl: 'https://example.com/picker.jpg',
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: const Scaffold(body: HandoverVerificationSheet(item: itemWithPhoto)),
        ),
      );
      await tester.pumpAndSettle();

      final retryBtn = find.byKey(const ValueKey('handover_photo_retry_button'));
      expect(retryBtn, findsOneWidget);

      final photoCheckFinder = find.widgetWithText(CheckboxListTile, 'Đã đối chiếu ảnh người đón');
      await tester.ensureVisible(photoCheckFinder);
      await tester.tap(photoCheckFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<CheckboxListTile>(photoCheckFinder).value, isTrue);

      await tester.ensureVisible(retryBtn);
      await tester.tap(retryBtn);
      await tester.pumpAndSettle();
      expect(tester.widget<CheckboxListTile>(photoCheckFinder).value, isFalse);
    });
  });

  group('PT-P0-06 — Cập nhật người đón ủy quyền an toàn, bảo toàn người cũ/thu hồi & chặn thiếu định danh', () {
    test('ParentPickupBloc chặn ghi đè khi hồ sơ lỗi, giữ nguyên bản ghi đã thu hồi và chặn trùng người đón', () async {
      final pickupRepo = _MockPickupRepo();
      final studentRepo = _MockStudentRepo();

      // Case A: getStudentDetail lỗi -> không được phép POST danh sách rỗng làm mất người đón cũ.
      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => pickupRepo.getPickups(
          studentId: 's1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final blocFail = ParentPickupBloc(
        getPickups: GetStudentPickups(pickupRepo),
        getStudentDetail: GetStudentDetail(studentRepo),
        cancelPickup: CancelPickup(pickupRepo),
        saveAuthorizedPickers: SaveParentAuthorizedPickers(pickupRepo),
        today: () => '2026-12-20',
      );
      addTearDown(blocFail.close);

      blocFail.add(const ParentPickupStudentChanged(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      blocFail.add(
        const ParentPickupAuthorizedPickerAdded(
          AuthorizedPickerDraftItem(fullName: 'Bà Ngoại Mới', phone: '0911222333', relationship: 'Bà'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      verifyNever(() => pickupRepo.saveParentAuthorizedPickers(any()));

      // Case B: Hồ sơ có 1 người đón active + 1 người đón đã thu hồi (isActive: false).
      SaveAuthorizedPickersParams? capturedParams;
      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          StudentDetail(
            summary: StudentSummary(id: 's1', fullName: 'Bé Giả Định'),
            authorizedPickers: [
              AuthorizedPicker(id: 'pk-active', fullName: 'Mẹ Minh', phone: '0901112222', relationship: 'Mẹ'),
              AuthorizedPicker(
                id: 'pk-revoked',
                fullName: 'Chú Cũ',
                phone: '0909998888',
                relationship: 'Chú',
                isActive: false,
              ),
            ],
          ),
        ),
      );
      when(() => pickupRepo.saveParentAuthorizedPickers(any())).thenAnswer((inv) async {
        capturedParams = inv.positionalArguments.first as SaveAuthorizedPickersParams;
        return const Result.success('Đã gửi duyệt');
      });

      final blocOk = ParentPickupBloc(
        getPickups: GetStudentPickups(pickupRepo),
        getStudentDetail: GetStudentDetail(studentRepo),
        cancelPickup: CancelPickup(pickupRepo),
        saveAuthorizedPickers: SaveParentAuthorizedPickers(pickupRepo),
        today: () => '2026-12-20',
      );
      addTearDown(blocOk.close);

      blocOk.add(const ParentPickupStudentChanged(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Thử thêm trùng người đón active (Mẹ Minh - 0901112222) -> phải bị chặn.
      blocOk.add(
        const ParentPickupAuthorizedPickerAdded(
          AuthorizedPickerDraftItem(fullName: 'Mẹ Minh', phone: '0901112222', relationship: 'Mẹ'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verifyNever(() => pickupRepo.saveParentAuthorizedPickers(any()));

      // Thêm người đón mới hợp lệ -> bảo toàn cả pk-active (true) và pk-revoked (false).
      blocOk.add(
        const ParentPickupAuthorizedPickerAdded(
          AuthorizedPickerDraftItem(fullName: 'Ông Nội', phone: '0912333444', relationship: 'Ông'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(capturedParams, isNotNull);
      expect(capturedParams!.authorizedPickers, hasLength(3));
      final revokedSent = capturedParams!.authorizedPickers.firstWhere((p) => p.id == 'pk-revoked');
      expect(revokedSent.isActive, isFalse);
    });

    testWidgets('QuickAddAuthorizedPickerSheet chặn thêm người đón bỏ trống cả SĐT lẫn CCCD', (tester) async {
      AuthorizedPickerDraftItem? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async => result = await showQuickAddAuthorizedPickerSheet(ctx),
                child: const Text('OpenQuickAdd'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenQuickAdd'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Cô Út Không SĐT');
      await tester.tap(find.text('Lưu & Gửi duyệt người đón'));
      await tester.pump();

      expect(result, isNull);
      expect(find.byType(QuickAddAuthorizedPickerSheet), findsOneWidget);
    });
  });

  group('PT-P2-01 — StudentAttendanceHistorySheet không dùng shrinkWrap:true', () {
    testWidgets('StudentAttendanceHistorySheet cuộn sạch với 0 ListView shrinkWrap:true', (tester) async {
      final attBloc = _MockParentAttendanceBloc();
      when(() => attBloc.state).thenReturn(
        const ParentAttendanceState(
          status: LoadStatus.success,
          records: [
            AttendanceRecord(
              id: 'r1',
              studentId: 's1',
              dateKey: '2026-12-20',
              rawStatus: 'present',
              attendanceMethod: 'card',
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: BlocProvider<ParentAttendanceBloc>.value(
              value: attBloc,
              child: const StudentAttendanceHistorySheet(
                student: StudentSummary(id: 's1', fullName: 'Bé Giả Định', studentCode: 'HS01'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final shrinkWrapLists = tester.widgetList<ListView>(find.byType(ListView)).where((lv) => lv.shrinkWrap).toList();
      expect(shrinkWrapLists, isEmpty);
    });

    test(
      'ParentAttendanceBloc chế độ rollingDays:30 truy vấn đúng 30 ngày gần nhất thay vì chỉ tháng hiện hành',
      () async {
        final repo = _MockAttendanceRepo();
        String? capturedStart;
        String? capturedEnd;
        when(
          () => repo.getStudentAttendance(
            's1',
            startDateKey: any(named: 'startDateKey'),
            endDateKey: any(named: 'endDateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) async {
          capturedStart = inv.namedArguments[#startDateKey] as String?;
          capturedEnd = inv.namedArguments[#endDateKey] as String?;
          return const Result.success([]);
        });

        final bloc = ParentAttendanceBloc(
          GetStudentAttendance(repo),
          clock: () => DateTime.utc(2026, 12, 3, 2), // 09:00 ngày 03/12/2026 giờ trường
        );
        addTearDown(bloc.close);

        bloc.add(const ParentAttendanceStarted('s1', rollingDays: 30));
        await Future<void>.delayed(const Duration(milliseconds: 25));

        expect(capturedStart, '2026-11-04');
        expect(capturedEnd, '2026-12-03');
      },
    );
  });

  group('PT-P1-09, PT-P1-10, PT-P1-11 — 320x568 @ 200% + Bàn phím mở + Tên dài 95 ký tự + Semantics', () {
    testWidgets('QuickAddAuthorizedPickerSheet & HandoverVerificationSheet không overflow ở 320x568@200% + keyboard', (
      tester,
    ) async {
      const longChildName =
          'Bé Nguyễn Trần Hoàng Phương Thảo Linh Ngọc Khuê — Khu Phố 8 Phường Bình Thọ Thành Phố Thủ Đức';
      const longPickerName =
          'Bà Ngoại Nguyễn Thị Tuyết Mai Hương Thảo — Tổ Dân Phố 12 Đường Võ Văn Ngân Thành Phố Thủ Đức';
      expect(longChildName.length, greaterThanOrEqualTo(85));
      expect(longPickerName.length, greaterThanOrEqualTo(85));

      const itemLong = PickupRosterItem(
        studentId: 's-long',
        fullName: longChildName,
        attendanceStatus: 'present',
        isPresentToday: true,
        scheduledPickup: PickupRecord(
          id: 'sp-long',
          studentId: 's-long',
          pickupDate: '2026-12-20',
          expectedPickupTime: '16:45',
          status: 'scheduled',
          picker: PickerInfo(
            pickerId: 'pk-long',
            fullName: longPickerName,
            relationship: 'grandmother',
            phone: '0901234567',
            vehicleType: 'car',
            vehiclePlate: '51K-888.99',
          ),
        ),
      );

      final semanticsHandle = tester.ensureSemantics();
      try {
        for (final locale in const [Locale('vi'), Locale('en')]) {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 568),
                textScaler: TextScaler.linear(2),
                viewInsets: EdgeInsets.only(bottom: 220),
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                home: const Scaffold(body: HandoverVerificationSheet(item: itemLong)),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 568),
                textScaler: TextScaler.linear(2),
                viewInsets: EdgeInsets.only(bottom: 220),
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: AppTheme.build(RoleTheme.parent, Brightness.light),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                home: const Scaffold(body: QuickAddAuthorizedPickerSheet()),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      } finally {
        semanticsHandle.dispose();
      }
    });
  });

  group('PT-P0-08 & PT-P1-06 — Chat Moderation 501 Honesty Guard', () {
    test(
      'Khi server trả 501 cho /chat/blocks, ChatThreadBloc đánh dấu moderationSupported=false và không gọi lặp',
      () async {
        final chatRepo = _MockChatModerationRepo();
        when(() => chatRepo.getConversation('conv-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            Conversation(
              id: 'conv-1',
              otherUserId: 'u-other',
              otherName: 'Cô Giáo Giả Định',
              studentId: 's-1',
              studentName: 'Bé Giả Định',
              className: 'Lớp Mầm 1',
            ),
          ),
        );
        when(
          () => chatRepo.getMessages(
            'conv-1',
            before: any(named: 'before'),
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(MessageBatch(items: [], hasMore: false)));
        when(() => chatRepo.getBlockedUserIds(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.failure(ModuleUnavailableFailure(code: 'MODULE_NOT_IMPLEMENTED_IN_PHASE_1A')),
        );

        final bloc = ChatThreadBloc(
          getConversation: GetConversation(chatRepo),
          getMessages: GetMessages(chatRepo),
          sendMessage: SendMessage(chatRepo),
          editMessage: EditMessage(chatRepo),
          deleteMessage: DeleteMessage(chatRepo),
          markRead: MarkConversationRead(chatRepo),
          chatRepository: chatRepo,
          pollInterval: const Duration(hours: 1),
        );
        addTearDown(bloc.close);

        bloc.add(const ChatThreadStarted(conversationId: 'conv-1', myUserId: 'u-me'));
        await Future<void>.delayed(const Duration(milliseconds: 25));

        expect(bloc.state.moderationSupported, isFalse);

        // Refresh lần 2 không gọi lại GET /chat/blocks (đã xác nhận 501).
        bloc.add(const ChatThreadRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 25));
        verify(() => chatRepo.getBlockedUserIds(cancellation: any(named: 'cancellation'))).called(1);
      },
    );

    testWidgets(
      'showChatSafetyDialog ẩn nút Report/Block giả khi moderationSupported=false và giữ mẫu báo cáo ẩn PII',
      (tester) async {
        final bloc = _MockChatThreadBloc();
        when(() => bloc.state)
            .thenReturn(const ChatThreadState(conversationId: 'conv-1', myUserId: 'u-me', moderationSupported: false));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () =>
                      showChatSafetyDialog(ctx, bloc: bloc, targetMessageId: 'msg-1', counterpartUserId: 'u-other'),
                  child: const Text('OpenSafety'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OpenSafety'));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey<String>('chat.safety.submitReport')), findsNothing);
        expect(find.byKey(const ValueKey<String>('chat.safety.toggleBlock')), findsNothing);
        expect(find.byKey(const ValueKey<String>('chat.safety.copyTemplate')), findsOneWidget);
      },
    );
  });

  group('Latent Audit Fixes — SchoolTime UTC+7 Wall Clock & TeacherAttendanceState Failure Preservation', () {
    test('SchoolTime.fromSchoolWallClock tạo đúng thời điểm UTC độc lập múi giờ máy và hiển thị lại đúng giờ VN', () {
      final instant = SchoolTime.fromSchoolWallClock(2026, 12, 21, 9, 30);
      expect(instant.isUtc, isTrue);
      expect(instant.toIso8601String(), '2026-12-21T02:30:00.000Z');
      expect(Formatters.dateTime(instant, 'vi'), '09:30 21/12/2026');
    });

    test(
      'TeacherAttendanceState.copyWith giữ nguyên failure khi đổi search/filter và chỉ xóa khi clearFailure=true',
      () {
        const err = NetworkFailure();
        const failed = TeacherAttendanceState(status: LoadStatus.failure, failure: err);

        final afterSearch = failed.copyWith(searchQuery: 'An');
        expect(afterSearch.status, LoadStatus.failure);
        expect(afterSearch.failure, err);

        final afterFilter = failed.copyWith(filter: TeacherAttendanceFilter.unmarked);
        expect(afterFilter.status, LoadStatus.failure);
        expect(afterFilter.failure, err);

        final cleared = failed.copyWith(status: LoadStatus.loading, clearFailure: true);
        expect(cleared.failure, isNull);
      },
    );
  });

  group('Web Parity Parent & Teacher Upgrades — Care Severity, Quick Templates & Kitchen Shortcut', () {
    test('ParsedCareNote tương thích hai chiều với định dạng Web [Mức độ: Nhẹ | Trung bình | Nghiêm trọng]', () {
      const plain = 'Sáng nay bé ngoan.';
      final pPlain = ParsedCareNote.parse(plain);
      expect(pPlain.severity, CareNoteSeverity.mild);
      expect(pPlain.displayBody, plain);
      expect(ParsedCareNote.serialize(severity: CareNoteSeverity.mild, body: plain), plain);

      final pMedium = ParsedCareNote.parse('[Mức độ: Trung bình] Bé ăn chậm hơn mọi ngày.');
      expect(pMedium.severity, CareNoteSeverity.medium);
      expect(pMedium.displayBody, 'Bé ăn chậm hơn mọi ngày.');
      expect(
        ParsedCareNote.serialize(severity: CareNoteSeverity.medium, body: '[Mức độ: Nhẹ] Bé ăn chậm hơn mọi ngày.'),
        '[Mức độ: Trung bình] Bé ăn chậm hơn mọi ngày.',
      );

      final pSevere = ParsedCareNote.parse('[Mức độ: Nghiêm trọng] Bé sốt 38.5 độ, nhờ gia đình đón sớm.');
      expect(pSevere.severity, CareNoteSeverity.severe);
      expect(pSevere.displayBody, 'Bé sốt 38.5 độ, nhờ gia đình đón sớm.');
      expect(
        ParsedCareNote.serialize(severity: CareNoteSeverity.severe, body: 'Bé sốt 38.5 độ, nhờ gia đình đón sớm.'),
        '[Mức độ: Nghiêm trọng] Bé sốt 38.5 độ, nhờ gia đình đón sớm.',
      );
    });

    testWidgets(
      'ParentTodayRibbonSection & CarePrivateNoteBox tách sạch [Mức độ: Nghiêm trọng] và đổi sang cảnh báo đỏ Danger',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    ParentTodayRibbonSection(
                      attendance: const HomeSectionState(status: LoadStatus.empty),
                      personalCare: const HomeSectionState(status: LoadStatus.empty),
                      classCare: const HomeSectionState(
                        status: LoadStatus.success,
                        data: TodayClassCare(
                          dateKey: '2026-12-21',
                          privateNote: '[Mức độ: Nghiêm trọng] Bé sốt nhẹ buổi trưa, cô đang chườm ấm.',
                        ),
                      ),
                      showAttendance: false,
                      showCare: true,
                      onSeeDetail: () {},
                      onAttendanceTap: () {},
                      onCareTap: () {},
                      onRetryAttendance: () {},
                    ),
                    const CarePrivateNoteBox(
                      note: StudentCareNote(studentId: 's1', note: '[Mức độ: Trung bình] Bé ăn ít rau buổi trưa.'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('[Mức độ:'), findsNothing);
        expect(find.text('Bé sốt nhẹ buổi trưa, cô đang chườm ấm.'), findsOneWidget);
        expect(find.text('Bé ăn ít rau buổi trưa.'), findsOneWidget);
        final inlineAlert = tester.widget<LucianInlineAlert>(find.byType(LucianInlineAlert));
        expect(inlineAlert.tone, LucianAlertTone.danger);
      },
    );

    testWidgets(
      'showStudentNoteSheet chọn mức Quan trọng đóng gói đúng chuẩn Web và showCareQuickPresetSheet chèn nhanh 1 chạm',
      (tester) async {
        String? savedNote;
        String? pickedPreset;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        savedNote = await showStudentNoteSheet(
                          ctx,
                          studentName: 'Bé Giả Định',
                          initialNote: '[Mức độ: Trung bình] Bé ho nhẹ.',
                        );
                      },
                      child: const Text('OPEN_NOTE_SHEET'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        pickedPreset = await showCareQuickPresetSheet(ctx, field: CareField.meals);
                      },
                      child: const Text('OPEN_PRESET_SHEET'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_NOTE_SHEET'));
        await tester.pumpAndSettle();
        expect(find.text('Bé ho nhẹ.'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey<String>('care.note.severity.severe')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lưu'));
        await tester.pumpAndSettle();
        expect(savedNote, '[Mức độ: Nghiêm trọng] Bé ho nhẹ.');

        await tester.tap(find.text('OPEN_PRESET_SHEET'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('care.preset.meals.0')));
        await tester.pumpAndSettle();
        expect(pickedPreset, isNotNull);
        expect(pickedPreset, contains('ăn ngon miệng'));
      },
    );

    testWidgets(
      'ChatComposer mở khay Mẫu nhắn nhanh 1 chạm cho Phụ huynh & Giáo viên, AnnouncementForm & Attendance Báo bếp hoạt động sạch ở 320x568@200%',
      (tester) async {
        final sent = <String>[];
        var openedKitchen = false;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(size: Size(320, 568), textScaler: TextScaler.linear(2), disableAnimations: true),
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      TeacherAttendanceOverview(
                        state: const TeacherAttendanceState(classroomId: 'c1', dateKey: '2026-12-21'),
                        onMarkAllPresent: () {},
                        onUndoBulkDraft: () {},
                        onSearchChanged: (_) {},
                        onFilterChanged: (_) {},
                        onOpenKitchenMeals: () => openedKitchen = true,
                      ),
                      ChatComposer(
                        sending: false,
                        conversationId: 'conv-quick-1',
                        enableQuickTemplates: true,
                        onSubmit: sent.add,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey<String>('teacher_att_open_kitchen_meals')));
        await tester.pump();
        expect(openedKitchen, isTrue);

        final toggle = find.byKey(const ValueKey<String>('chat.composer.quickTemplatesToggle'));
        await tester.ensureVisible(toggle);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey<String>('chat.composer.quickTemplatesPanel')), findsOneWidget);

        final firstQuick = find.byKey(const ValueKey<String>('chat.composer.quickItem.0'));
        await tester.ensureVisible(firstQuick);
        await tester.tap(firstQuick);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey<String>('chat.composer.quickTemplatesPanel')), findsNothing);

        // Kiểm tra AnnouncementFormView điền mẫu soạn nhanh 1 chạm
        final classBloc = _MockClassSelectorBloc();
        final annBloc = _MockAnnouncementFormBloc();
        when(() => classBloc.state).thenReturn(
          const ClassSelectorState(
            status: LoadStatus.success,
            classrooms: [Classroom(id: 'c1', name: 'Lớp Mầm 1')],
            selectedId: 'c1',
          ),
        );
        when(() => annBloc.state).thenReturn(const AnnouncementFormState());

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: MultiBlocProvider(
              providers: [
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<AnnouncementFormBloc>.value(value: annBloc),
              ],
              child: const AnnouncementFormView(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('announcement.quickTemplatesBtn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('announcement.tpl.warmth')));
        await tester.pumpAndSettle();
        expect(find.textContaining('chuyển mùa'), findsWidgets);
      },
    );

    testWidgets(
      'Lucian UX/UI Mobile Elements (#416, #039, #015, #459): Light/Dark switch, 375px + 320dp@200%, phím mũi tên & Reduced Motion',
      (tester) async {
        final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);
        addTearDown(themeMode.dispose);
        var jellyIdx = 0;
        var shelfTopic = 0;
        var pickedRow = -1;
        var pickedFrame = -1;
        var capsuleActionCount = 0;

        Widget buildHarness({double textScale = 1.0, bool reduceMotion = false}) {
          return ValueListenableBuilder<ThemeMode>(
            valueListenable: themeMode,
            builder: (_, mode, _) => MaterialApp(
              theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
              darkTheme: AppTheme.build(RoleTheme.teacher, Brightness.dark),
              themeMode: mode,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
              builder: (ctx, child) => MediaQuery(
                data: MediaQuery.of(ctx)
                    .copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reduceMotion),
                child: child!,
              ),
              home: StatefulBuilder(
                builder: (ctx, setLocal) => Scaffold(
                  body: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LucianJellyTabs(
                          selectedIndex: jellyIdx,
                          onSelected: (i) => setLocal(() => jellyIdx = i),
                          panelChild: Text('Panel-$jellyIdx'),
                          items: const [
                            LucianJellyTabItem(label: 'Hôm nay', itemKey: ValueKey<String>('j0')),
                            LucianJellyTabItem(label: 'Hôm qua', itemKey: ValueKey<String>('j1')),
                            LucianJellyTabItem(label: 'Lịch sử', itemKey: ValueKey<String>('j2')),
                          ],
                        ),
                        LucianSlidingPillShelf(
                          headerTitle: 'Mẫu nhắn nhanh',
                          selectedTopicIndex: shelfTopic,
                          onTopicSelected: (i) => setLocal(() => shelfTopic = i),
                          topics: const [
                            LucianPillShelfTopic(
                              label: 'Ăn ngủ',
                              icon: Icons.restaurant_outlined,
                              accentColor: Colors.green,
                              accentContainerColor: Color(0xFFE6F4EA),
                              topicKey: ValueKey<String>('st0'),
                            ),
                            LucianPillShelfTopic(
                              label: 'Sức khỏe',
                              icon: Icons.healing_outlined,
                              accentColor: Colors.orange,
                              accentContainerColor: Color(0xFFFFF3E0),
                              topicKey: ValueKey<String>('st1'),
                            ),
                          ],
                          rows: const [
                            LucianPillShelfRow(
                              title: 'Bé ăn hết suất trưa',
                              subtitle: 'Báo phụ huynh',
                              rowKey: ValueKey<String>('sr0'),
                            ),
                          ],
                          onRowSelected: (i) => setLocal(() => pickedRow = i),
                        ),
                        LucianSlidingFramePicker(
                          options: const [
                            LucianFrameOption(
                              title: 'Đồ dùng đầu tuần',
                              subtitle: 'Quần áo dự phòng',
                              badge: 'Phổ biến',
                              icon: Icons.backpack_outlined,
                              accentColor: Colors.green,
                              accentContainerColor: Color(0xFFE6F4EA),
                              optionKey: ValueKey<String>('fp0'),
                            ),
                            LucianFrameOption(
                              title: 'Giữ ấm giao mùa',
                              subtitle: 'Áo khoác mỏng',
                              icon: Icons.checkroom_outlined,
                              accentColor: Colors.orange,
                              accentContainerColor: Color(0xFFFFF3E0),
                              optionKey: ValueKey<String>('fp1'),
                            ),
                          ],
                          onSelected: (i) => setLocal(() => pickedFrame = i),
                        ),
                        LucianLiveCapsule(
                          progress: 0.75,
                          primaryMetric: 'Có mặt 15/20',
                          expandedDetail: 'Vắng: 5 · Chưa điểm danh: 0',
                          actionLabel: 'Suất ăn & Báo bếp',
                          actionKey: const ValueKey<String>('lc_action'),
                          onActionPressed: () => setLocal(() => capsuleActionCount++),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        // 1. Mobile 375px Light -> Dark switch + full spring animation + keyboard arrows
        await tester.binding.setSurfaceSize(const Size(375, 812));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(buildHarness());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Chuyển tab #416 bằng chạm + phím mũi tên
        await tester.tap(find.byKey(const ValueKey<String>('j1')));
        await tester.pumpAndSettle();
        expect(jellyIdx, 1);
        expect(find.text('Panel-1'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();

        // Đổi trực tiếp sang Dark theme khi trang đang mở
        themeMode.value = ThemeMode.dark;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Chuyển chủ đề #039 + chạm chọn dòng gợi ý
        await tester.tap(find.byKey(const ValueKey<String>('st1')));
        await tester.pumpAndSettle();
        expect(shelfTopic, 1);
        await tester.tap(find.byKey(const ValueKey<String>('sr0')));
        await tester.pumpAndSettle();
        expect(pickedRow, 0);

        // Chọn thẻ #015 có khung trượt sáng
        final fp1 = find.byKey(const ValueKey<String>('fp1'));
        await tester.ensureVisible(fp1);
        await tester.tap(fp1);
        await tester.pumpAndSettle();
        expect(pickedFrame, 1);

        // Bung chi tiết #459 Dynamic Island + chạm nút hành động Báo bếp
        final metric = find.text('Có mặt 15/20');
        await tester.ensureVisible(metric);
        await tester.tap(metric);
        await tester.pumpAndSettle();
        expect(find.textContaining('Vắng: 5'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey<String>('lc_action')));
        await tester.pumpAndSettle();
        expect(capsuleActionCount, 1);

        // 2. Màn cực hẹp 320x568 @ 200% font + prefers-reduced-motion: 0 tràn khung
        await tester.binding.setSurfaceSize(const Size(320, 568));
        await tester.pumpWidget(buildHarness(textScale: 2.0, reduceMotion: true));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
