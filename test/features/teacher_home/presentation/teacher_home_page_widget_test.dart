import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_kit_image.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_quick_tile_grid.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_content_card.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/pages/teacher_home_page.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_home_alert_sections.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherHomeBloc extends MockBloc<TeacherHomeEvent, TeacherHomeState> implements TeacherHomeBloc {}

AuthState _buildAuth({List<String>? enabledModules}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSession(
    user: const AuthUser(id: 't1', username: 'teacher', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan'),
    tenant: Tenant(
      id: 'tn1',
      code: 'KINDEXA-A',
      name: 'Kindexa',
      status: 'active',
      enabledModules: enabledModules ?? const [],
      moduleGateConfigured: enabledModules != null,
    ),
  ),
);

void main() {
  testWidgets(
    'TeacherHomeView hiển thị header gọn, cảnh báo dị ứng ghim đầu, tối đa 6 thao tác lớp và đơn nghỉ chỉ đối chiếu',
    (tester) async {
      final authBloc = _MockAuthBloc();
      final classBloc = _MockClassSelectorBloc();
      final homeBloc = _MockTeacherHomeBloc();

      when(() => authBloc.state).thenReturn(_buildAuth());
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
          selectedId: 'c1',
        ),
      );
      when(() => homeBloc.state).thenReturn(
        TeacherHomeState(
          classroomId: 'c1',
          unreadCount: 5,
          classOverview: const SectionSlice(
            status: LoadStatus.success,
            data: ClassOverview(
              className: 'Mầm 1',
              totalStudents: 20,
              present: 15,
              late: 2,
              absent: 1,
              absentPermission: 1,
            ),
          ),
          todayCare: const SectionSlice(status: LoadStatus.success, data: TodayCareOverview(hasSentClassReport: false)),
          pickup: const SectionSlice(status: LoadStatus.failure, failure: NetworkFailure()),
          pendingLeaves: const SectionSlice(
            status: LoadStatus.success,
            data: [
              PendingLeaveItem(
                id: 'l1',
                studentName: 'Bé Gia Hân',
                classroomId: 'c1',
                startDate: '2026-12-01',
                endDate: '2026-12-02',
                reason: 'Sốt nhẹ',
              ),
            ],
          ),
          dietaryAlerts: const SectionSlice(
            status: LoadStatus.success,
            data: DietaryAlertsOverview(
              classroomName: 'Mầm 1',
              count: 1,
              blockedAllergens: ['Đậu phộng'],
              alerts: [
                StudentDietaryAlert(studentId: 's1', studentName: 'Bé Gia Hân', allergens: ['Đậu phộng']),
              ],
            ),
          ),
          operationalAlerts: const SectionSlice(
            status: LoadStatus.success,
            data: [OperationalAlert(key: 'k1', title: 'Còn 1 bé chưa điểm danh', message: 'Đã điểm danh 19/20 bé')],
          ),
          lastUpdated: DateTime(2026, 11, 30, 8),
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
            child: TeacherHomeView(now: DateTime(2026, 11, 30, 8, 5)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Chào buổi'), findsNothing);
      expect(find.text('Mầm 1'), findsOneWidget);
      expect(find.textContaining('Sĩ số: 20'), findsOneWidget);
      // Mầm non tối giản: bỏ hộp dị ứng trên Trang chủ GV (chuyển về Nhà bếp) và bỏ chip Đi muộn / Đơn xin nghỉ.
      expect(find.byType(DietaryAlertsSection), findsNothing);
      expect(find.text('Trong đó 2 bé đi muộn'), findsNothing);
      expect(find.text('Vắng: 2'), findsOneWidget);
      expect(find.byKey(const ValueKey('teacher_dietary_notice')), findsOneWidget);
      expect(find.textContaining('1 học sinh cần lưu ý'), findsOneWidget);
      expect(find.textContaining('Đậu phộng'), findsNothing);

      // T-03: Quick actions tinh gọn 5 nghiệp vụ lớp, không có Đơn xin nghỉ / Danh sách bé / Lịch làm việc.
      final grid = tester.widget<HnQuickTileGrid>(find.byType(HnQuickTileGrid));
      expect(grid.items.length, lessThanOrEqualTo(5));
      expect(find.text('Sổ chăm sóc'), findsOneWidget);
      expect(find.text('Thông báo lớp'), findsOneWidget);
      expect(find.text('Danh sách bé'), findsNothing);
      expect(find.text('Lịch làm việc'), findsNothing);

      // T-01: Checklist tổng hợp trung thực, tối giản 1 dòng mỗi việc (bỏ mô tả phụ dài dòng).
      expect(find.text('Còn 2 việc • 1 mục chưa xác minh'), findsOneWidget);
      expect(find.text('Gửi sổ chăm sóc lớp'), findsOneWidget);
      expect(find.text('Chưa gửi báo cáo chăm sóc chung hôm nay'), findsNothing);

      await tester.scrollUntilVisible(find.text('Thử lại'), 250);
      await tester.ensureVisible(find.text('Thử lại'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thử lại'));
      verify(() => homeBloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup))).called(1);

      expect(find.text('1 đơn đang chờ BGH xem xét — đối chiếu sĩ số lớp'), findsNothing);

      await tester.scrollUntilVisible(find.text('Còn 1 bé chưa điểm danh'), 250);
      expect(find.text('Còn 1 bé chưa điểm danh'), findsOneWidget);
    },
  );

  testWidgets('Chạm nút tài khoản trên TeacherHomeTopBar mở menu an toàn không lỗi context.select', (tester) async {
    final authBloc = _MockAuthBloc();
    final classBloc = _MockClassSelectorBloc();
    final homeBloc = _MockTeacherHomeBloc();

    when(() => authBloc.state).thenReturn(_buildAuth());
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
        selectedId: 'c1',
      ),
    );
    when(() => homeBloc.state).thenReturn(
      const TeacherHomeState(
        classroomId: 'c1',
        classOverview: SectionSlice(status: LoadStatus.empty),
        todayCare: SectionSlice(status: LoadStatus.empty),
        pickup: SectionSlice(status: LoadStatus.empty),
        pendingLeaves: SectionSlice(status: LoadStatus.empty),
        dietaryAlerts: SectionSlice(status: LoadStatus.empty),
        operationalAlerts: SectionSlice(status: LoadStatus.empty),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
          ],
          child: const TeacherHomeView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tài khoản'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Hồ sơ cá nhân'), findsOneWidget);
    expect(find.text('Chấm công'), findsAtLeastNWidgets(1));
  });

  testWidgets(
    'T-03: DietaryAlertsSection ghim đầu trang và khi refresh lỗi trên dữ liệu count=0 KHÔNG ẩn sau thẻ xanh an toàn',
    (tester) async {
      final authBloc = _MockAuthBloc();
      final classBloc = _MockClassSelectorBloc();
      final homeBloc = _MockTeacherHomeBloc();

      when(() => authBloc.state).thenReturn(_buildAuth());
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
          selectedId: 'c1',
        ),
      );
      when(() => homeBloc.state).thenReturn(
        const TeacherHomeState(
          classroomId: 'c1',
          classOverview: SectionSlice(
            status: LoadStatus.success,
            data: ClassOverview(
              className: 'Mầm 1',
              totalStudents: 20,
              present: 18,
              late: 0,
              absent: 1,
              absentPermission: 1,
            ),
          ),
          todayCare: SectionSlice(
            status: LoadStatus.success,
            data: TodayCareOverview(hasSentClassReport: true, filledCommonCount: 4),
          ),
          pickup: SectionSlice(
            status: LoadStatus.success,
            data: PickupOverview(
              totalStudents: 25,
              presentCount: 1,
              departedCount: 1,
              waitingCount: 0,
              unmarkedCount: 24,
            ),
          ),
          pendingLeaves: SectionSlice(status: LoadStatus.empty),
          // Stale refresh failure trên dữ liệu cũ count == 0!
          dietaryAlerts: SectionSlice(
            status: LoadStatus.success,
            data: DietaryAlertsOverview(classroomName: 'Mầm 1', count: 0),
            failure: ServerFailure(),
          ),
          operationalAlerts: SectionSlice(status: LoadStatus.empty),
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
            child: const TeacherHomeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Không tải được cảnh báo dị ứng'), findsOneWidget);
      expect(find.textContaining('0 học sinh cần lưu ý'), findsNothing);
      expect(find.byType(DietaryAlertsSection), findsNothing);
      expect(find.byType(TeacherTodayBentoGrid), findsOneWidget);

      // T-03: Huy hiệu Đã đón về tách riêng trên thẻ sĩ số và số trẻ chưa điểm danh trên checklist đón trả.
      expect(find.text('Đã đón về: 1'), findsOneWidget);
      expect(find.text('Chưa điểm danh: 24'), findsOneWidget);

      // Kiểm chứng trực tiếp widget DietaryAlertsSection độc lập vẫn giữ cảnh báo stale-error an toàn:
      var retriedDietary = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: DietaryAlertsSection(
              slice: const SectionSlice(
                status: LoadStatus.success,
                data: DietaryAlertsOverview(classroomName: 'Mầm 1', count: 0),
                failure: ServerFailure(),
              ),
              onRetry: () => retriedDietary = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Không làm mới được cảnh báo dị ứng'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      expect(retriedDietary, isTrue);
    },
  );

  testWidgets(
    'T-01 & T-02: tự động dispatch TeacherHomeRefreshed khi quay về từ route push và khi chuyển lại tab 0 của Shell',
    (tester) async {
      final authBloc = _MockAuthBloc();
      final classBloc = _MockClassSelectorBloc();
      final homeBloc = _MockTeacherHomeBloc();

      when(() => authBloc.state).thenReturn(_buildAuth());
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
          selectedId: 'c1',
        ),
      );
      when(() => homeBloc.state).thenReturn(
        const TeacherHomeState(
          classroomId: 'c1',
          classOverview: SectionSlice(
            status: LoadStatus.success,
            data: ClassOverview(
              className: 'Mầm 1',
              totalStudents: 4,
              present: 4,
              late: 0,
              absent: 0,
              absentPermission: 0,
              hasExactHeadcount: false,
            ),
          ),
          todayCare: SectionSlice(status: LoadStatus.success, data: TodayCareOverview(hasSentClassReport: false)),
          pickup: SectionSlice(
            status: LoadStatus.success,
            data: PickupOverview(
              totalStudents: 20,
              presentCount: 0,
              departedCount: 0,
              waitingCount: 0,
              absentCount: 20,
            ),
          ),
          pendingLeaves: SectionSlice(status: LoadStatus.empty),
          dietaryAlerts: SectionSlice(
            status: LoadStatus.success,
            data: DietaryAlertsOverview(classroomName: 'Mầm 1', count: 0),
          ),
          operationalAlerts: SectionSlice(status: LoadStatus.empty),
        ),
      );

      final router = GoRouter(
        initialLocation: AppPaths.teacherHome,
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => shell,
            branches: [
              StatefulShellBranch(
                routes: [GoRoute(path: AppPaths.teacherHome, builder: (_, _) => const TeacherHomeView())],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppPaths.teacherCare,
                    builder: (ctx, _) => Scaffold(
                      body: TextButton(
                        onPressed: () => ctx.go(AppPaths.teacherHome),
                        child: const Text('Quay về Hôm nay'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/teacher/attendance',
            builder: (ctx, _) => Scaffold(
              body: TextButton(onPressed: () => ctx.pop(), child: const Text('Đóng điểm danh')),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
          ],
          child: MaterialApp.router(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Kiểm tra !hasExactHeadcount và Cả lớp nghỉ không bị coi là hoàn tất.
      expect(find.text('Đã ghi nhận 4 bé (chưa tải được tổng sĩ số)'), findsAtLeastNWidgets(1));
      expect(find.text('Cả lớp nghỉ'), findsOneWidget);

      // 1) Push sang /teacher/attendance rồi pop quay về -> tự động refresh.
      await tester.ensureVisible(find.text('Điểm danh lớp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Điểm danh lớp'));
      await tester.pumpAndSettle();
      expect(find.text('Đóng điểm danh'), findsOneWidget);
      await tester.tap(find.text('Đóng điểm danh'));
      await tester.pumpAndSettle();
      verify(() => homeBloc.add(const TeacherHomeRefreshed())).called(1);

      // 2) Chuyển sang tab /teacher/care rồi chuyển lại tab 0 (/teacher/home) -> tự động refresh.
      clearInteractions(homeBloc);
      await tester.ensureVisible(find.text('Gửi sổ chăm sóc lớp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gửi sổ chăm sóc lớp'));
      await tester.pumpAndSettle();
      expect(find.text('Quay về Hôm nay'), findsOneWidget);
      await tester.tap(find.text('Quay về Hôm nay'));
      await tester.pumpAndSettle();
      verify(() => homeBloc.add(const TeacherHomeRefreshed())).called(1);
    },
  );

  testWidgets('RoleTheme.teacher loại bỏ linh vật trang trí và hiển thị vòng tiến độ sĩ số trực quan', (tester) async {
    final authBloc = _MockAuthBloc();
    final classBloc = _MockClassSelectorBloc();
    final homeBloc = _MockTeacherHomeBloc();

    when(() => authBloc.state).thenReturn(_buildAuth());
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
        selectedId: 'c1',
      ),
    );
    when(() => homeBloc.state).thenReturn(
      const TeacherHomeState(
        classroomId: 'c1',
        classOverview: SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Mầm 1',
            totalStudents: 20,
            present: 18,
            late: 0,
            absent: 1,
            absentPermission: 0,
          ),
        ),
        todayCare: SectionSlice(status: LoadStatus.success, data: TodayCareOverview(hasSentClassReport: true)),
        pickup: SectionSlice(
          status: LoadStatus.success,
          data: PickupOverview(
            totalStudents: 20,
            presentCount: 18,
            waitingCount: 15,
            departedCount: 3,
            unmarkedCount: 1,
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
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 760, child: TeacherHomeView(now: DateTime(2026, 11, 30, 8, 5))),
                  const AppEmptyState(title: 'Danh sách trống', icon: Icons.person_search_outlined),
                  const AppErrorState(failure: NetworkFailure()),
                  const CareContentCard(
                    title: 'Hôm nay',
                    tone: StatusTone.primary,
                    headerIcon: Icons.book_outlined,
                    content: CareContent(
                      activities: 'Vẽ tranh',
                      meals: 'Ăn hết suất',
                      sleep: 'Ngủ sâu 90 phút',
                      health: 'Bình thường',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Hiển thị tỷ lệ 95% đã điểm danh (19/20) trong vòng tiến độ trực quan.
    expect(find.text('95%'), findsOneWidget);

    // Không còn bất kỳ ảnh linh vật trang trí (mascot/*) nào trong thẻ việc làm, trạng thái rỗng/lỗi hay Sổ chăm sóc.
    final renderedAssets = tester.widgetList<AppKitImage>(find.byType(AppKitImage)).map((w) => w.asset).toList();
    expect(renderedAssets.where((a) => a.contains('/mascot/')), isEmpty);
  });
}
