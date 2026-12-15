import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_mobile/app/shell/role_shell_scaffold.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/async_content.dart';
import 'package:school_mobile/core/widgets/hn_management_layout.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/core/widgets/lucian_unsaved_bar.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_status_hero.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_home_alert_sections.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _app({
  required Widget child,
  double textScale = 1.0,
  Locale locale = const Locale('vi'),
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: AppTheme.build(RoleTheme.parent, brightness),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Scaffold(body: child),
  ),
);

void main() {
  group('HN-022 Adaptive Navigation, Landscape Rail & Touch Targets', () {
    testWidgets('LucianNotchedNavBar không tràn ở màn hẹp 320dp + chữ 200% và xử lý ẩn tab động an toàn', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const items5 = [
        LucianNotchedNavItem(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
        LucianNotchedNavItem(label: 'Sổ bé', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded),
        LucianNotchedNavItem(
          label: 'Đón trẻ',
          icon: Icons.directions_walk_outlined,
          selectedIcon: Icons.directions_walk,
        ),
        LucianNotchedNavItem(
          label: 'Tin nhắn',
          icon: Icons.chat_bubble_outline,
          selectedIcon: Icons.chat_bubble,
          badgeCount: 5,
        ),
        LucianNotchedNavItem(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
            child: Scaffold(
              body: const SizedBox.expand(),
              bottomNavigationBar: LucianNotchedNavBar(items: items5, selectedIndex: 3, onSelected: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Ẩn động từ 5 tab xuống 2 tab (HN-019) khi selectedIndex trước đó = 3 không được RangeError.
      final items2 = [items5.first, items5.last];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
            child: Scaffold(
              body: const SizedBox.expand(),
              bottomNavigationBar: LucianNotchedNavBar(items: items2, selectedIndex: 1, onSelected: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('RoleShellScaffold NavigationRail không tràn dọc ở landscape 852x393 + chữ 200%', (tester) async {
      tester.view.physicalSize = const Size(852, 393);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/a',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => RoleShellScaffold(
              shell: shell,
              destinations: const [
                ShellDestination(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
                ShellDestination(label: 'Sổ bé', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded),
                ShellDestination(label: 'Đón trẻ', icon: Icons.directions_walk, selectedIcon: Icons.directions_walk),
                ShellDestination(
                  label: 'Tin nhắn',
                  icon: Icons.chat_bubble_outline,
                  selectedIcon: Icons.chat_bubble,
                  badgeCount: 2,
                ),
                ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
              ],
            ),
            branches: [
              for (final p in const ['/a', '/b', '/c', '/d', '/e'])
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: p,
                      builder: (_, _) => Center(child: Text(p)),
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LucianUnsavedBar và TeacherHome alert CTAs đạt vùng chạm tối thiểu >= 48dp', (tester) async {
      await tester.pumpWidget(
        _app(
          child: Column(
            children: [
              LucianUnsavedBar(visible: true, label: 'Thay đổi chưa lưu', saveLabel: 'Lưu', onSave: () {}),
              DietaryAlertsSection(
                slice: const SectionSlice(
                  status: LoadStatus.success,
                  data: DietaryAlertsOverview(
                    classroomName: 'Lớp Lá',
                    count: 1,
                    blockedAllergens: ['Đậu phộng'],
                    alerts: [
                      StudentDietaryAlert(studentId: 's1', studentName: 'Bé An', allergens: ['Đậu phộng']),
                    ],
                  ),
                ),
                onRetry: () {},
              ),
              OperationalAlertsSection(
                slice: const SectionSlice(
                  status: LoadStatus.success,
                  data: [
                    OperationalAlert(key: 'k1', title: 'Chưa điểm danh', message: 'Cần cập nhật', type: 'attendance'),
                  ],
                ),
                onRetry: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final saveSize = tester.getSize(find.widgetWithText(FilledButton, 'Lưu'));
      expect(saveSize.height, greaterThanOrEqualTo(48));

      final menuBtnSize = tester.getSize(find.widgetWithText(TextButton, 'Xem thực đơn'));
      expect(menuBtnSize.height, greaterThanOrEqualTo(48));

      final openActionSize = tester.getSize(find.widgetWithText(TextButton, 'Mở xử lý'));
      expect(openActionSize.height, greaterThanOrEqualTo(48));
    });
  });

  group('HN-024 & HN-025 Home Safety UI & LastUpdatedLabel Stale Indicator', () {
    testWidgets('ParentTodayStatusHero chỉ dùng HnHeroTone.mint khi status == present; lạ/rỗng/null về info', (
      tester,
    ) async {
      Future<HnHeroTone> renderTone(String? status) async {
        await tester.pumpWidget(
          _app(
            child: ParentTodayStatusHero(
              attendance: HomeSectionState<TodayAttendance>(
                status: LoadStatus.success,
                data: TodayAttendance(status: status),
              ),
              onTap: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final card = tester.widget<HnStatusHeroCard>(find.byType(HnStatusHeroCard));
        return card.tone;
      }

      expect(await renderTone('present'), HnHeroTone.mint);
      expect(await renderTone('late'), HnHeroTone.mint);
      expect(await renderTone('absent'), HnHeroTone.danger);
      expect(await renderTone('absent_permission'), HnHeroTone.danger);
      expect(await renderTone(null), HnHeroTone.info);
      expect(await renderTone(''), HnHeroTone.info);
      expect(await renderTone('unrecognized_code'), HnHeroTone.info);
    });

    testWidgets('TeacherTodayBentoGrid hiển thị thông điệp trung thực khi lớp có 0 học sinh (không báo Đã hoàn tất)', (
      tester,
    ) async {
      const emptyOverview = ClassOverview(
        className: 'Lớp Mới',
        totalStudents: 0,
        present: 0,
        late: 0,
        absent: 0,
        absentPermission: 0,
      );
      const teacherState = TeacherHomeState(
        classroomId: 'c1',
        classOverview: SectionSlice<ClassOverview>(status: LoadStatus.success, data: emptyOverview),
      );

      await tester.pumpWidget(
        _app(
          child: SingleChildScrollView(
            child: TeacherTodayBentoGrid(state: teacherState, onRetryOverview: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lớp chưa có danh sách học sinh hôm nay'), findsAtLeastNWidgets(1));
      expect(find.text('Đã hoàn tất điểm danh hôm nay'), findsNothing);
    });

    testWidgets('DietaryAlertsSection dùng copy trung thực khi 0 cảnh báo dị ứng', (tester) async {
      await tester.pumpWidget(
        _app(
          child: DietaryAlertsSection(
            slice: const SectionSlice(
              status: LoadStatus.success,
              data: DietaryAlertsOverview(classroomName: 'Lớp Lá', count: 0),
            ),
            onRetry: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không có cảnh báo dị ứng đang ghi nhận'), findsOneWidget);
      expect(find.textContaining('an toàn cho các bé'), findsNothing);
    });

    testWidgets('LastUpdatedLabel hiện nhãn dữ liệu có thể cũ khi quá 15 phút và ẩn khi còn mới', (tester) async {
      final now = DateTime.utc(2026, 12, 3, 5, 0);
      final fresh = DateTime.utc(2026, 12, 3, 4, 55); // 5 phút trước (11:55 giờ trường)
      final stale = DateTime.utc(2026, 12, 3, 4, 30); // 30 phút trước (11:30 giờ trường)

      await tester.pumpWidget(
        _app(
          child: LastUpdatedLabel(time: fresh, now: now),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('11:55'), findsOneWidget);
      expect(find.textContaining('Có thể đã cũ'), findsNothing);

      await tester.pumpWidget(
        _app(
          child: LastUpdatedLabel(time: stale, now: now),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('11:30'), findsOneWidget);
      expect(find.textContaining('Có thể đã cũ'), findsOneWidget);
    });
  });
}
