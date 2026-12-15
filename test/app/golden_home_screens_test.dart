import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/hoa_nang_kit_assets.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/pages/parent_home_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/pages/teacher_home_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

import 'golden_test_helpers.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentHomeBloc extends MockBloc<ParentHomeEvent, ParentHomeState> implements ParentHomeBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherHomeBloc extends MockBloc<TeacherHomeEvent, TeacherHomeState> implements TeacherHomeBloc {}

const _parentSession = AuthSession(
  user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Ba mẹ Minh Anh'),
  tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Trường Mầm non Kindexa - Cơ sở A', status: 'active'),
);

const _teacherSession = AuthSession(
  user: AuthUser(id: 't1', username: 'teacher', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan Phương'),
  tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Trường Mầm non Kindexa - Cơ sở A', status: 'active'),
);

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Minh Anh', className: 'Lớp Mầm 1', classroomId: 'c1');
const _child2 = StudentSummary(id: 'stu-2', fullName: 'Bé Gia Bảo', className: 'Lớp Chồi 2', classroomId: 'c2');

Future<void> _loadBundledNunito() async {
  final loader = FontLoader('Nunito');
  for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Nunito-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  try {
    final iconBytes = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(iconBytes))).load();
  } on Object {
    // Fallback an toàn nếu SDK test bundle không chứa MaterialIcons.
  }
}

/// Bọc màn Home kèm thanh điều hướng đáy nổi hốc lõm trượt mượt (Lucian #041).
Widget _dockedFrame({
  required Widget child,
  required RoleTheme role,
  required Brightness brightness,
  required List<LucianNotchedNavItem> destinations,
  int selectedIndex = 0,
}) {
  final theme = AppTheme.build(role, brightness);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: child,
      bottomNavigationBar: LucianNotchedNavBar(items: destinations, selectedIndex: selectedIndex, onSelected: (_) {}),
    ),
  );
}

void main() {
  late _MockAuthBloc authBloc;
  late _MockChildSelectorBloc childBloc;
  late _MockParentHomeBloc parentHomeBloc;
  late _MockClassSelectorBloc classBloc;
  late _MockTeacherHomeBloc teacherHomeBloc;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadBundledNunito();
    registerFallbackValue(const ParentHomeStarted(studentId: 'stu-1'));
  });

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    childBloc = _MockChildSelectorBloc();
    parentHomeBloc = _MockParentHomeBloc();
    classBloc = _MockClassSelectorBloc();
    teacherHomeBloc = _MockTeacherHomeBloc();

    sl.registerFactory<ParentHomeBloc>(() => parentHomeBloc);
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(status: LoadStatus.success, children: [_child, _child2], selectedId: 'stu-1'),
    );
    when(() => parentHomeBloc.state).thenReturn(
      ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'c1',
        unreadCount: 2,
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 12, 1, 0, 35)),
        ),
        todayPickup: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayPickupStatus(
            status: 'scheduled',
            pickerName: 'Ông Nội',
            pickerRelationship: 'Ông',
            expectedPickupTime: '16:30',
          ),
        ),
        personalCare: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayPersonalCare(
            dateKey: '2026-12-01',
            meals: 'Ăn hết suất cháo yến mạch',
            sleep: 'Ngủ sâu 90 phút',
            health: 'Bình thường',
            activities: 'Vẽ tranh màu nước',
          ),
        ),
        classCare: HomeSectionState(
          status: LoadStatus.success,
          data: TodayClassCare(
            dateKey: '2026-12-01',
            className: 'Lớp Mầm 1',
            meals: 'Cả lớp ăn ngoan bữa trưa',
            sleep: 'Giờ ngủ trưa yên tĩnh',
            activities: 'Góc nghệ thuật mùa xuân',
            privateNote: 'Bé vui vẻ, uống đủ nước ấm sau giờ ra chơi.',
            recordedByName: 'Cô Lan Phương',
            sentAt: DateTime.utc(2026, 12, 1, 4, 15),
          ),
        ),
        care: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayCareSummary(
            dateKey: '2026-12-01',
            meals: 'Ăn hết suất cháo yến mạch',
            sleep: 'Ngủ sâu 90 phút',
            health: 'Bình thường',
            activities: 'Vẽ tranh màu nước',
          ),
        ),
        announcements: const HomeSectionState(
          status: LoadStatus.success,
          data: [HomeAnnouncementItem(id: 'a1', title: 'Hội chợ xuân Kindexa', content: 'Thông báo')],
        ),
        menu: const HomeSectionState(status: LoadStatus.empty),
        tuition: const HomeSectionState(status: LoadStatus.empty),
        lastUpdated: DateTime.utc(2026, 12, 1, 4, 15),
      ),
    );
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [
          Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 24),
          Classroom(id: 'c2', name: 'Lớp Chồi 2', studentCount: 22),
        ],
        selectedId: 'c1',
      ),
    );
    when(() => teacherHomeBloc.state).thenReturn(
      TeacherHomeState(
        classroomId: 'c1',
        unreadCount: 3,
        classOverview: const SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Lớp Mầm 1',
            totalStudents: 24,
            present: 20,
            late: 1,
            absent: 1,
            absentPermission: 0,
          ),
        ),
        pickup: const SectionSlice(
          status: LoadStatus.success,
          data: PickupOverview(
            totalStudents: 24,
            presentCount: 21,
            departedCount: 4,
            waitingCount: 17,
            unmarkedCount: 2,
            absentCount: 1,
          ),
        ),
        todayCare: SectionSlice(
          status: LoadStatus.success,
          data: TodayCareOverview(
            hasSentClassReport: true,
            filledCommonCount: 4,
            studentNotesCount: 3,
            recordedByName: 'Cô Lan Phương',
            sentAt: DateTime.utc(2026, 12, 1, 4, 10),
          ),
        ),
        pendingLeaves: const SectionSlice(
          status: LoadStatus.success,
          data: [
            PendingLeaveItem(
              id: 'l1',
              studentName: 'Bé Gia Huy',
              classroomId: 'c1',
              startDate: '2026-12-01',
              endDate: '2026-12-02',
              reason: 'Sốt nhẹ',
            ),
            PendingLeaveItem(
              id: 'l2',
              studentName: 'Bé Bảo Ngọc',
              classroomId: 'c1',
              startDate: '2026-12-01',
              endDate: '2026-12-01',
              reason: 'Việc gia đình',
            ),
          ],
        ),
        dietaryAlerts: const SectionSlice(
          status: LoadStatus.success,
          data: DietaryAlertsOverview(
            classroomName: 'Lớp Mầm 1',
            count: 1,
            blockedAllergens: ['Đậu phộng'],
            alerts: [
              StudentDietaryAlert(studentId: 's1', studentName: 'Bé Gia Huy', allergens: ['Đậu phộng']),
            ],
          ),
        ),
        operationalAlerts: const SectionSlice(status: LoadStatus.empty),
        lastUpdated: DateTime.utc(2026, 12, 1, 4),
      ),
    );
  });

  tearDown(sl.reset);

  const parentDestinations = [
    LucianNotchedNavItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Trang chủ'),
    LucianNotchedNavItem(icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book, label: 'Sổ bé'),
    LucianNotchedNavItem(icon: Icons.directions_walk_outlined, selectedIcon: Icons.directions_walk, label: 'Đón trẻ'),
    LucianNotchedNavItem(icon: Icons.chat_bubble_outline, selectedIcon: Icons.chat_bubble, label: 'Tin nhắn'),
    LucianNotchedNavItem(icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded, label: 'Menu'),
  ];

  const teacherDestinations = [
    LucianNotchedNavItem(icon: Icons.today_outlined, selectedIcon: Icons.today_rounded, label: 'Hôm nay'),
    LucianNotchedNavItem(icon: Icons.groups_outlined, selectedIcon: Icons.groups_rounded, label: 'Lớp học'),
    LucianNotchedNavItem(
      icon: Icons.volunteer_activism_outlined,
      selectedIcon: Icons.volunteer_activism,
      label: 'Chăm sóc',
    ),
    LucianNotchedNavItem(icon: Icons.chat_bubble_outline, selectedIcon: Icons.chat_bubble, label: 'Tin nhắn'),
    LucianNotchedNavItem(icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded, label: 'Menu'),
  ];

  DateTime morningClock() => DateTime.utc(2026, 12, 1, 1, 30);

  Future<void> precacheHomePngs(WidgetTester tester) async {
    final ctx = tester.element(find.byType(Scaffold).first);
    await tester.runAsync(() async {
      for (final asset in const [
        HoaNangKitAssets.appIconRounded,
        HoaNangKitAssets.glassAppIconTransparent,
        HoaNangKitAssets.bgLightCartoon,
        HoaNangKitAssets.bgDarkCartoon,
        HoaNangKitAssets.mascotGlass,
        HoaNangKitAssets.mascotWave,
        HoaNangKitAssets.mascotReading,
        HoaNangKitAssets.glassFullBody,
        HoaNangKitAssets.stickerHills,
        HoaNangKitAssets.patternFlower,
        HoaNangKitAssets.patternSprout,
        HoaNangKitAssets.moduleSchool,
        HoaNangKitAssets.moduleAttendance,
        HoaNangKitAssets.moduleCalendar,
        HoaNangKitAssets.moduleFees,
        HoaNangKitAssets.moduleGrowth,
        HoaNangKitAssets.moduleHealth,
        HoaNangKitAssets.moduleLearning,
        HoaNangKitAssets.moduleMeal,
        HoaNangKitAssets.moduleMessages,
        HoaNangKitAssets.moduleNotifications,
        HoaNangKitAssets.stickerBook,
        HoaNangKitAssets.expSleep,
      ]) {
        await precacheImage(AssetImage(asset), ctx);
      }
    });
  }

  testWidgets('Golden: ParentHome Green & Sunshine Light mode (390x844 @2x, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
        ],
        child: _dockedFrame(
          child: ParentHomePage(clock: morningClock),
          role: RoleTheme.parent,
          brightness: Brightness.light,
          destinations: parentDestinations,
        ),
      ),
    );
    await precacheHomePngs(tester);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenAssetPath('parent_home_light.png')));
  });

  testWidgets('Golden: ParentHome Green & Sunshine Dark mode (390x844 @2x, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
        ],
        child: _dockedFrame(
          child: ParentHomePage(clock: morningClock),
          role: RoleTheme.parent,
          brightness: Brightness.dark,
          destinations: parentDestinations,
        ),
      ),
    );
    await precacheHomePngs(tester);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenAssetPath('parent_home_dark.png')));
  });

  testWidgets('Golden: TeacherHome Green & Sunshine Light mode (390x844 @2x, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ClassSelectorBloc>.value(value: classBloc),
          BlocProvider<TeacherHomeBloc>.value(value: teacherHomeBloc),
        ],
        child: _dockedFrame(
          child: TeacherHomeView(now: DateTime.utc(2026, 12, 1, 1, 30)),
          role: RoleTheme.teacher,
          brightness: Brightness.light,
          destinations: teacherDestinations,
        ),
      ),
    );
    await precacheHomePngs(tester);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenAssetPath('teacher_home_light.png')));
  });

  testWidgets('Golden: TeacherHome Green & Sunshine Dark mode (390x844 @2x, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ClassSelectorBloc>.value(value: classBloc),
          BlocProvider<TeacherHomeBloc>.value(value: teacherHomeBloc),
        ],
        child: _dockedFrame(
          child: TeacherHomeView(now: DateTime.utc(2026, 12, 1, 1, 30)),
          role: RoleTheme.teacher,
          brightness: Brightness.dark,
          destinations: teacherDestinations,
        ),
      ),
    );
    await precacheHomePngs(tester);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenAssetPath('teacher_home_dark.png')));
  });
}
