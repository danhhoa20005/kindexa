import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/hoa_nang_kit_assets.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

import 'golden_test_helpers.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

const _teacherSession = AuthSession(
  user: AuthUser(
    id: 't1',
    username: 'teacher_lan',
    role: UserRole.teacher,
    rawRole: 'teacher',
    fullName: 'Cô Lan Phương',
    phone: '0907654321',
    email: 'lanphuong@kindexa.vn',
    position: 'teacher',
  ),
  tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Trường Mầm non Kindexa - Cơ sở A', status: 'active'),
);

const _teacherDestinations = [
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

Future<void> _loadFonts() async {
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

void main() {
  late _MockAuthBloc authBloc;
  late _MockSettingsBloc settingsBloc;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  setUp(() {
    authBloc = _MockAuthBloc();
    settingsBloc = _MockSettingsBloc();
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  Future<void> precacheMenuPngs(WidgetTester tester) async {
    final ctx = tester.element(find.byType(Scaffold).first);
    await tester.runAsync(() async {
      for (final asset in const [
        HoaNangKitAssets.moduleAllergyAlert,
        HoaNangKitAssets.moduleAnalytics,
        HoaNangKitAssets.moduleAnnouncements,
        HoaNangKitAssets.moduleAppUpdate,
        HoaNangKitAssets.moduleAttendance,
        HoaNangKitAssets.moduleCalendar,
        HoaNangKitAssets.moduleCareHistory,
        HoaNangKitAssets.moduleDevicesLogout,
        HoaNangKitAssets.moduleDiagnostics,
        HoaNangKitAssets.moduleFeedback,
        HoaNangKitAssets.moduleFees,
        HoaNangKitAssets.moduleGateSecurity,
        HoaNangKitAssets.moduleGrowth,
        HoaNangKitAssets.moduleHaptics,
        HoaNangKitAssets.moduleHealth,
        HoaNangKitAssets.moduleInternalNews,
        HoaNangKitAssets.moduleLanguage,
        HoaNangKitAssets.moduleLearning,
        HoaNangKitAssets.moduleLeave,
        HoaNangKitAssets.moduleMeal,
        HoaNangKitAssets.moduleMessages,
        HoaNangKitAssets.moduleNotifications,
        HoaNangKitAssets.modulePayroll,
        HoaNangKitAssets.modulePickup,
        HoaNangKitAssets.modulePrivacyLegal,
        HoaNangKitAssets.moduleProfile,
        HoaNangKitAssets.moduleProfileEdit,
        HoaNangKitAssets.moduleSchool,
        HoaNangKitAssets.moduleSettings,
        HoaNangKitAssets.moduleStaffLeave,
        HoaNangKitAssets.moduleSupport,
        HoaNangKitAssets.moduleTasks,
        HoaNangKitAssets.moduleTextSize,
        HoaNangKitAssets.moduleTimekeeping,
        HoaNangKitAssets.moduleTimesheets,
        HoaNangKitAssets.stickerBook,
        HoaNangKitAssets.stickerHeart,
        HoaNangKitAssets.stickerStar,
        HoaNangKitAssets.stickerSun,
        HoaNangKitAssets.mascotSearching,
        HoaNangKitAssets.glassBadge,
        HoaNangKitAssets.glassHorizontal,
        HoaNangKitAssets.logoHorizontalDark,
        HoaNangKitAssets.logoWordmarkLight,
        HoaNangKitAssets.logoWordmarkDark,
      ]) {
        await precacheImage(AssetImage(asset), ctx);
      }
    });
  }

  Widget buildMenuFrame(Brightness brightness) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(RoleTheme.teacher, brightness),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: const AccountPage(),
          bottomNavigationBar: LucianNotchedNavBar(items: _teacherDestinations, selectedIndex: 4, onSelected: (_) {}),
        ),
      ),
    );
  }

  testWidgets('Golden: Facebook Menu Teacher Light mode (390x844 @2x, Nunito)', tags: const ['golden'], (tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildMenuFrame(Brightness.light));
    await precacheMenuPngs(tester);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenAssetPath('menu_teacher_light.png')));
  });

  testWidgets('Golden: Facebook Menu Teacher Dark mode (390x844 @2x, Nunito)', tags: const ['golden'], (tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildMenuFrame(Brightness.dark));
    await precacheMenuPngs(tester);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenAssetPath('menu_teacher_dark.png')));
  });
}
