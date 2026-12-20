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
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/pages/parent_home_page.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_hero_quick_pills.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_daily_sections.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_quick_access.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_status_hero.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_today_ribbon.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentHomeBloc extends MockBloc<ParentHomeEvent, ParentHomeState> implements ParentHomeBloc {}

const _session = AuthSession(
  user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
  tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Mầm non Kindexa A', status: 'active'),
);

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');
const _child2 = StudentSummary(id: 'stu-2', fullName: 'Bé Minh Khôi', className: 'Lớp Chồi 2', classroomId: 'cls-2');

Widget _wrap({required AuthBloc authBloc, required ChildSelectorBloc childBloc}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: authBloc),
      BlocProvider<ChildSelectorBloc>.value(value: childBloc),
    ],
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: const ParentHomePage(),
    ),
  );
}

void main() {
  late _MockAuthBloc authBloc;
  late _MockChildSelectorBloc childBloc;
  late _MockParentHomeBloc homeBloc;

  setUpAll(() {
    registerFallbackValue(const ParentHomeStarted(studentId: 'stu-1'));
    registerFallbackValue(const ChildSelectorStarted());
  });

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    childBloc = _MockChildSelectorBloc();
    homeBloc = _MockParentHomeBloc();
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _session));
    sl.registerFactory<ParentHomeBloc>(() => homeBloc);
  });

  tearDown(() async => sl.reset());

  testWidgets(
    'P01-A, P-02, P-03: tách bạch nhật ký riêng 2x2 vs báo cáo lớp, ưu tiên học phí đến hạn và tinh gọn QuickAccess',
    (tester) async {
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
      when(() => homeBloc.state).thenReturn(
        ParentHomeState(
          studentId: 'stu-1',
          classroomId: 'cls-1',
          unreadCount: 3,
          attendance: HomeSectionState(
            status: LoadStatus.success,
            data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 11, 30, 0, 35)),
          ),
          personalCare: const HomeSectionState(
            status: LoadStatus.success,
            data: TodayPersonalCare(dateKey: '2026-11-30', meals: 'Bỏ bữa trưa'),
          ),
          classCare: HomeSectionState(
            status: LoadStatus.success,
            data: TodayClassCare(
              dateKey: '2026-11-30',
              className: 'Lớp Mầm 1',
              meals: 'Lớp ăn hết suất',
              activities: 'Vẽ tranh',
              privateNote: 'Lưu ý: Bé hơi mệt cần theo dõi',
              recordedByName: 'Cô Mai',
              sentAt: DateTime.utc(2026, 11, 30, 3, 15),
            ),
          ),
          menu: const HomeSectionState(status: LoadStatus.failure, failure: NetworkFailure()),
          tuition: HomeSectionState(
            status: LoadStatus.success,
            data: TuitionDueSummary(
              totalRemaining: 2500000,
              unpaidCount: 1,
              totalInvoices: 1,
              nearestDueDate: DateTime.utc(2026, 12, 10),
            ),
          ),
          announcements: const HomeSectionState(
            status: LoadStatus.success,
            data: [HomeAnnouncementItem(id: 'a1', title: 'Lịch dã ngoại tháng 12', content: 'Chuẩn bị mũ nón')],
          ),
          lastUpdated: DateTime.utc(2026, 11, 30, 4),
        ),
      );

      await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
      await tester.pumpAndSettle();

      // Header gọn: Bé • Lớp • Trường/Cơ sở.
      expect(find.text('Bé Gia Hân'), findsOneWidget);
      expect(find.textContaining('Lớp Mầm 1 • Mầm non Kindexa A'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.byKey(const ValueKey('parent_hero_pill_pickup')), findsOneWidget);
      expect(find.byKey(const ValueKey('parent_hero_pill_attendance')), findsOneWidget);

      // P-03: Học phí đến hạn (hasDue == true) nổi ngay dưới Hero điểm danh và KHÔNG có nút thanh toán.
      final mainScroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(find.textContaining('2.500.000'), 180, scrollable: mainScroll);
      await tester.pumpAndSettle();
      final tuitionTop = tester.getTopLeft(find.textContaining('2.500.000')).dy;

      // P01-A & P-03: Lưu ý riêng nằm TRÊN lưới cá nhân 2x2; cá nhân ghi "Bỏ bữa trưa", mục chưa ghi báo rõ.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('parent_personal_care_grid')),
        180,
        scrollable: mainScroll,
      );
      await tester.pumpAndSettle();
      final noteRect = tester.getRect(find.text('Lưu ý: Bé hơi mệt cần theo dõi'));
      final gridRect = tester.getRect(find.byKey(const ValueKey('parent_personal_care_grid')));
      expect(noteRect.top, lessThan(gridRect.top));
      expect(find.text('Bỏ bữa trưa'), findsOneWidget);
      expect(find.text('Chưa có ghi nhận riêng cho bé'), findsNWidgets(3));

      await tester.scrollUntilVisible(find.text('Sổ lớp'), 180, scrollable: mainScroll);
      await tester.pumpAndSettle();
      expect(find.text('Sổ lớp'), findsOneWidget);
      expect(find.textContaining('Cô Mai gửi lúc'), findsOneWidget);
      expect(find.text('Lớp ăn hết suất'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Lịch dã ngoại tháng 12'), 180, scrollable: mainScroll);
      await tester.pumpAndSettle();
      expect(find.text('Lịch dã ngoại tháng 12'), findsOneWidget);
      expect(tuitionTop, lessThan(tester.getTopLeft(find.text('Lịch dã ngoại tháng 12')).dy + 400));

      // Trang chủ Phụ huynh tối giản: ẩn khối Truy cập nhanh trùng lặp, không có nút Thanh toán hay Xin nghỉ.
      expect(find.byType(ParentHomeQuickAccess), findsNothing);
      expect(find.text('Thanh toán'), findsNothing);
    },
  );

  testWidgets(
    'P01-B, P01-D, P01-E, P01-I: chỉ có báo cáo lớp không giả cá nhân; lỗi từng nguồn & stale refresh hiện rõ',
    (tester) async {
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
      when(() => homeBloc.state).thenReturn(
        const ParentHomeState(
          studentId: 'stu-1',
          classroomId: 'cls-1',
          attendance: HomeSectionState(
            status: LoadStatus.success,
            data: TodayAttendance(status: 'present'),
          ),
          personalCare: HomeSectionState(status: LoadStatus.empty),
          classCare: HomeSectionState(
            status: LoadStatus.success,
            data: TodayClassCare(dateKey: '2026-11-30', meals: 'Lớp ăn giỏi', sleep: 'Lớp ngủ sâu'),
            failure: NetworkFailure(),
          ),
          menu: HomeSectionState(status: LoadStatus.empty),
          tuition: HomeSectionState(status: LoadStatus.empty),
          announcements: HomeSectionState(status: LoadStatus.empty),
        ),
      );

      await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
      await tester.pumpAndSettle();

      // P01-B & Calm UX: Không có nhật ký riêng -> không giả mạo sổ lớp thành cá nhân và gom gọn 1 thẻ êm dịu
      // thay vì lặp 4 hộp rỗng gây lo lắng; đẩy thẻ Thông tin chung của lớp lên trước.
      final mainScroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(find.text('Sổ lớp'), 180, scrollable: mainScroll);
      await tester.pumpAndSettle();
      expect(find.text('Chưa làm mới được mục này — đang hiển thị dữ liệu trước đó.'), findsOneWidget);
      expect(find.text('Sổ lớp'), findsOneWidget);
      expect(find.text('Lớp ăn giỏi'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('parent_personal_care_calm_empty')),
        180,
        scrollable: mainScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa có ghi nhận riêng cho bé'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Sổ lớp')).dy,
        lessThan(tester.getTopLeft(find.byKey(const ValueKey('parent_personal_care_calm_empty'))).dy),
      );
    },
  );

  testWidgets(
    'P-02: nhiều con (>= 2) tách riêng chạm mở Hồ sơ bé và nút Đổi bé (>= 48dp); phân biệt Lịch đón vs Đã đón về',
    (tester) async {
      String? latestLocation;
      when(() => childBloc.state).thenReturn(
        const ChildSelectorState(status: LoadStatus.success, children: [_child, _child2], selectedId: 'stu-1'),
      );
      when(() => homeBloc.state).thenReturn(
        ParentHomeState(
          studentId: 'stu-1',
          classroomId: 'cls-1',
          attendance: HomeSectionState(
            status: LoadStatus.success,
            data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 11, 30, 0, 30)),
          ),
          todayPickup: const HomeSectionState(
            status: LoadStatus.success,
            data: TodayPickupStatus(status: 'scheduled', pickerName: 'Ông Ngoại', expectedPickupTime: '16:45'),
          ),
          personalCare: const HomeSectionState(status: LoadStatus.empty),
          classCare: const HomeSectionState(status: LoadStatus.empty),
          menu: const HomeSectionState(status: LoadStatus.empty),
          tuition: const HomeSectionState(status: LoadStatus.empty),
          announcements: const HomeSectionState(status: LoadStatus.empty),
        ),
      );

      final router = GoRouter(
        initialLocation: '/parent/home',
        routes: [
          GoRoute(path: '/parent/home', builder: (_, _) => const ParentHomePage()),
          GoRoute(
            path: '/parent/profile',
            builder: (_, state) {
              latestLocation = state.uri.toString();
              return const Scaffold(body: Text('Màn hình hồ sơ bé'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp.router(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Lịch đón dự kiến KHÔNG ĐƯỢC báo "Đã đón về".
      expect(find.text('Đã đón về'), findsNothing);
      expect(find.text('Có mặt'), findsOneWidget);
      expect(find.textContaining('Lịch đón hôm nay: Ông Ngoại (16:45)'), findsOneWidget);

      // Nút Đổi bé >= 48dp mở bộ chọn bé.
      final switchBtn = find.byKey(const ValueKey('parent_switch_child_button'));
      expect(switchBtn, findsOneWidget);
      expect(tester.getSize(switchBtn).height, greaterThanOrEqualTo(48));
      await tester.tap(switchBtn);
      await tester.pumpAndSettle();
      expect(find.text('Bé Minh Khôi'), findsOneWidget);
      Navigator.of(tester.element(find.text('Bé Minh Khôi'))).pop();
      await tester.pumpAndSettle();

      // Chạm vùng thông tin bé vẫn mở trực tiếp /parent/profile kể cả khi có >= 2 con.
      await tester.tap(find.byKey(const ValueKey('parent_child_profile_tap')));
      await tester.pumpAndSettle();
      expect(latestLocation, '/parent/profile');
      expect(find.text('Màn hình hồ sơ bé'), findsOneWidget);
    },
  );

  testWidgets('Nhật ký sức khỏe không trỏ sang hồ sơ khi trường chỉ mở sổ chăm sóc', (tester) async {
    when(() => authBloc.state).thenReturn(
      AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: _session.user,
          tenant: const Tenant(
            id: 't1',
            code: 'HN',
            name: 'Mầm non',
            status: 'active',
            moduleGateConfigured: true,
            enabledModules: [TenantModules.dailyCare],
          ),
        ),
      ),
    );
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    when(() => homeBloc.state).thenReturn(
      const ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'cls-1',
        classCare: HomeSectionState(status: LoadStatus.empty),
        care: HomeSectionState(status: LoadStatus.empty),
        announcements: HomeSectionState(status: LoadStatus.empty),
        personalCare: HomeSectionState(
          status: LoadStatus.success,
          data: TodayPersonalCare(dateKey: '2026-12-01', health: 'Bình thường'),
        ),
      ),
    );
    await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
    await tester.pumpAndSettle();
    final ribbon = tester.widget<ParentTodayRibbonSection>(find.byType(ParentTodayRibbonSection));
    expect(ribbon.onHealthTap, isNull);
    expect(find.text('Bình thường'), findsOneWidget);
    expect(find.byKey(const ValueKey('parent_hero_pill_leave')), findsNothing);
  });

  testWidgets('Có giờ về không có nghĩa là người dự kiến đã đón bé', (tester) async {
    for (final status in ['scheduled', 'cancelled']) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: ParentTodayStatusHero(
              attendance: HomeSectionState(
                status: LoadStatus.success,
                data: TodayAttendance(status: 'present', checkOutTime: DateTime.utc(2026, 12, 1, 9, 20)),
              ),
              todayPickup: HomeSectionState(
                status: LoadStatus.success,
                data: TodayPickupStatus(status: status, pickerName: 'Người dự kiến', expectedPickupTime: '16:45'),
              ),
              showPickup: true,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đã đón về'), findsOneWidget);
      expect(find.textContaining('Người dự kiến'), findsNothing);
      expect(find.textContaining('Giờ về: 16:20'), findsOneWidget);
    }
  });

  testWidgets('FR-012: trạng thái Có mặt không có checkInTime không bao giờ hiện câu mâu thuẫn chưa điểm danh', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Scaffold(
          body: ParentTodayStatusHero(
            attendance: const HomeSectionState(
              status: LoadStatus.success,
              data: TodayAttendance(status: 'present'),
            ),
            todayPickup: const HomeSectionState(status: LoadStatus.empty),
            showPickup: true,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Có mặt'), findsOneWidget);
    expect(find.text('Hôm nay chưa có điểm danh.'), findsNothing);
  });

  testWidgets('P-02: chỉ hiện Đã đón về khi server xác nhận bàn giao và cảnh báo khi nguồn pickup lỗi', (tester) async {
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    when(() => homeBloc.state).thenReturn(
      ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'cls-1',
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 11, 30, 0, 30)),
        ),
        todayPickup: HomeSectionState(
          status: LoadStatus.success,
          data: TodayPickupStatus(
            status: 'confirmed',
            pickerName: 'Bố Minh',
            confirmedAt: DateTime.utc(2026, 11, 30, 9, 45),
          ),
          failure: const NetworkFailure(),
        ),
        personalCare: const HomeSectionState(status: LoadStatus.empty),
        classCare: const HomeSectionState(status: LoadStatus.empty),
        menu: const HomeSectionState(status: LoadStatus.empty),
        tuition: const HomeSectionState(status: LoadStatus.empty),
        announcements: const HomeSectionState(status: LoadStatus.empty),
      ),
    );

    await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
    await tester.pumpAndSettle();

    expect(find.text('Đã đón về'), findsOneWidget);
    expect(find.textContaining('Bố Minh đón lúc'), findsOneWidget);
    expect(find.text('Chưa xác minh được trạng thái bàn giao hôm nay'), findsOneWidget);
  });

  testWidgets('hỗ trợ 320dp + Dark Mode + phóng chữ 200% không tràn khung (tự co lưới về 1 cột)', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(status: LoadStatus.success, children: [_child, _child2], selectedId: 'stu-1'),
    );
    when(() => homeBloc.state).thenReturn(
      ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'cls-1',
        unreadCount: 2,
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 11, 30, 0, 35)),
        ),
        personalCare: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayPersonalCare(
            dateKey: '2026-11-30',
            activities: 'Vẽ tranh sáng tạo',
            meals: 'Ăn hết suất',
            sleep: 'Ngủ ngon',
            health: 'Cần theo dõi dị ứng phấn hoa khi ra sân',
          ),
        ),
        announcements: const HomeSectionState(
          status: LoadStatus.success,
          data: [HomeAnnouncementItem(id: 'a1', title: 'Hội chợ xuân Kindexa', content: 'Thứ Sáu tuần này')],
        ),
      ),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: const ParentHomePage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bé Gia Hân'), findsOneWidget);
  });

  testWidgets('ChildSelectorBloc empty → hiển thị AppEmptyState studentsNoChildren', (tester) async {
    when(() => childBloc.state).thenReturn(const ChildSelectorState(status: LoadStatus.empty));
    when(() => homeBloc.state).thenReturn(const ParentHomeState());

    await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
    await tester.pumpAndSettle();

    expect(find.text('Tài khoản chưa liên kết học sinh. Liên hệ nhà trường.'), findsOneWidget);
  });

  testWidgets('ChildSelectorBloc failure → hiển thị AppErrorState và thử lại gọi ChildSelectorStarted', (tester) async {
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure()));
    when(() => homeBloc.state).thenReturn(const ParentHomeState());

    await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thử lại'));
    verify(() => childBloc.add(const ChildSelectorStarted())).called(1);
  });

  testWidgets('ParentHeroQuickPills điều hướng đúng route và tôn trọng TenantModules', (tester) async {
    String? switchedTab;
    String? pushedPath;

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: ParentHeroQuickPills(
              onSwitchTab: (path) => switchedTab = path,
              onNavigate: (path) => pushedPath = path,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('parent_hero_pill_pickup')));
    await tester.tap(find.byKey(const ValueKey('parent_hero_pill_attendance')));
    expect(switchedTab, AppPaths.parentPickup);
    expect(pushedPath, '/parent/attendance');
    final leave = find.byKey(const ValueKey('parent_hero_pill_leave'));
    expect(tester.getSize(leave).height, greaterThanOrEqualTo(48));
    await tester.tap(leave);
    expect(pushedPath, LeaveRequestsPaths.parentList);

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
          tenant: Tenant(
            id: 't1',
            code: 'KINDEXA-A',
            name: 'Mầm non Kindexa A',
            status: 'active',
            moduleGateConfigured: true,
            enabledModules: [TenantModules.pickups],
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: ParentHeroQuickPills(
              onSwitchTab: (path) => switchedTab = path,
              onNavigate: (path) => pushedPath = path,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('parent_hero_pill_pickup')), findsOneWidget);
    expect(find.byKey(const ValueKey('parent_hero_pill_attendance')), findsNothing);
    expect(leave, findsNothing);
  });

  testWidgets('C-04 + CA-04: MenuHomeSection tách tuần chưa công bố vs ngày rỗng và giữ nguyên thẻ khi refreshing', (
    tester,
  ) async {
    Widget wrapSection(HomeSectionState<TodayMenuSummary> section) {
      return MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Scaffold(
          body: MenuHomeSection(section: section, onTap: () {}, onRetry: () {}),
        ),
      );
    }

    await tester.pumpWidget(wrapSection(const HomeSectionState(status: LoadStatus.empty)));
    await tester.pumpAndSettle();
    expect(find.text('Thực đơn tuần chưa được công bố'), findsOneWidget);

    await tester.pumpWidget(
      wrapSection(
        const HomeSectionState(
          status: LoadStatus.success,
          data: TodayMenuSummary(className: 'Lớp Mầm 1', isWeekPublished: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hôm nay chưa có thực đơn.'), findsOneWidget);

    await tester.pumpWidget(
      wrapSection(
        const HomeSectionState(
          status: LoadStatus.refreshing,
          data: TodayMenuSummary(breakfast: 'Phở gà', lunch: 'Cơm cá hồi', totalCalories: 720),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Phở gà'), findsOneWidget);
    expect(find.text('Cơm cá hồi'), findsOneWidget);
    expect(find.text('Xem tất cả'), findsOneWidget);
  });
}
