import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/app/theme/app_tokens.dart';
import 'package:school_mobile/core/config/app_build_info.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/theme/app_text_scale.dart';
import 'package:school_mobile/core/widgets/lucian_day_night_toggle.dart';
import 'package:school_mobile/core/widgets/lucian_stretchy_switch.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/privacy_page.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_header.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

const _tenant = Tenant(id: 't1', code: 'KINDEXA-A', name: 'Mầm non Kindexa A', status: 'active');
const _parentSession = AuthSession(
  user: AuthUser(
    id: 'p1',
    username: 'parent',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Chị Trần Thị Ngọc',
    phone: '0901234567',
    email: 'ngoc@example.com',
  ),
  tenant: _tenant,
);
const _teacherSession = AuthSession(
  user: AuthUser(
    id: 't1',
    username: 'teacher',
    role: UserRole.teacher,
    rawRole: 'teacher',
    fullName: 'Cô Nguyễn Thị Mai',
    phone: '0907654321',
    email: 'nguyenthimai.giaovien@hoanang-school.edu.vn',
  ),
  tenant: _tenant,
);

void main() {
  late _MockAuthBloc authBloc;
  late _MockSettingsBloc settingsBloc;

  setUp(() {
    authBloc = _MockAuthBloc();
    settingsBloc = _MockSettingsBloc();
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  Widget wrap(Widget child, {ThemeData? theme, double textScale = 1.0, Size? size}) {
    final app = MaterialApp(
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: child,
      ),
    );
    if (size == null && textScale == 1.0) return app;
    return MediaQuery(
      data: MediaQueryData(size: size ?? const Size(390, 844), textScaler: TextScaler.linear(textScale)),
      child: app,
    );
  }

  testWidgets(
    'P-12: AccountPage phụ huynh phân 4 nhóm việc rõ ràng (0 lặp Lối tắt của bạn / 0 lặp thẻ Tài khoản), hỗ trợ và xác nhận đăng xuất',
    (tester) async {
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

      await tester.pumpWidget(wrap(const AccountPage()));
      await tester.pumpAndSettle();

      expect(find.text('Chị Trần Thị Ngọc'), findsOneWidget);
      expect(find.text('parent'), findsOneWidget);
      // SECURITY (Khoa 0d45b0d): SĐT và email mặc định che trên dải tinh gọn, bấm nút mắt để hiện.
      expect(find.text('090****567'), findsOneWidget);
      expect(find.text('ng***@example.com'), findsOneWidget);
      expect(find.text('0901234567'), findsNothing);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();
      expect(find.text('0901234567'), findsOneWidget);
      expect(find.text('ngoc@example.com'), findsOneWidget);
      expect(find.text('Mầm non Kindexa A (KINDEXA-A)'), findsOneWidget);

      // Không còn dải "Lối tắt của bạn" hay tiêu đề kép "Tất cả lối tắt" gây rối mắt.
      expect(find.byType(FacebookQuickShortcutRail), findsNothing);
      expect(find.text('Lối tắt của bạn'), findsNothing);
      expect(find.text('Tất cả lối tắt'), findsNothing);

      // 4 nhóm công việc phụ huynh rõ ràng, tối giản 0 mô tả phụ rườm rà.
      expect(find.text('Sinh hoạt và học tập'), findsOneWidget);
      expect(find.text('Điểm danh tháng'), findsOneWidget);
      expect(find.text('Ngày đi học & chuyên cần tháng'), findsNothing);

      await tester.scrollUntilVisible(find.text('Thông tin của bé'), 200);
      expect(find.text('Thông tin của bé'), findsOneWidget);
      expect(find.text('Hồ sơ bé'), findsOneWidget);
      expect(find.text('Yêu cầu cập nhật hồ sơ'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Tài chính'), 200);
      expect(find.text('Tài chính'), findsOneWidget);
      expect(find.text('Học phí'), findsOneWidget);
      expect(find.text('Khoản thu, biên lai & lịch sử đóng'), findsNothing);

      await tester.scrollUntilVisible(find.text('Trao đổi và hỗ trợ'), 200);
      expect(find.text('Trao đổi và hỗ trợ'), findsOneWidget);
      expect(find.text('Góp ý nhà trường'), findsOneWidget);
      expect(find.text('Thông báo'), findsOneWidget);

      // Không hiện mục của giáo viên.
      expect(find.text('Chấm công giáo viên'), findsNothing);
      expect(find.text('Phiếu lương'), findsNothing);

      // Mặc định ban đầu cả 3 khối Cài đặt ứng dụng / Tài khoản & bảo mật / Hỗ trợ & pháp lý đều đóng gọn.
      expect(find.text('Ngôn ngữ'), findsNothing);
      expect(find.text('Rung phản hồi'), findsNothing);
      expect(find.text('Đổi mật khẩu'), findsNothing);
      expect(find.text('Quyền riêng tư'), findsNothing);
      expect(find.text('Điều khoản sử dụng'), findsNothing);

      // Bấm "Cài đặt ứng dụng" mới trải xuống; tùy chọn Giao diện tối đã ẩn hoàn toàn; đổi ngôn ngữ qua bottom sheet.
      final prefsHeader = find.text('Cài đặt ứng dụng');
      if (prefsHeader.evaluate().isEmpty) {
        await tester.scrollUntilVisible(prefsHeader, 120);
      }
      await tester.ensureVisible(prefsHeader);
      await tester.pumpAndSettle();
      await tester.tap(prefsHeader);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Ngôn ngữ'), 200);
      await tester.ensureVisible(find.text('Ngôn ngữ'));
      await tester.pumpAndSettle();
      expect(find.text('Giao diện'), findsNothing);
      expect(find.text('Tối'), findsNothing);
      await tester.tap(find.text('Ngôn ngữ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      verify(() => settingsBloc.add(const SettingsLocaleChanged('en'))).called(1);

      // Chạm bật/tắt rung phản hồi.
      await tester.scrollUntilVisible(find.text('Rung phản hồi'), 200);
      await tester.ensureVisible(find.text('Rung phản hồi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rung phản hồi'));
      verify(() => settingsBloc.add(const SettingsHapticsToggled(false))).called(1);

      // Bấm "Tài khoản & bảo mật" và "Hỗ trợ & pháp lý" mới trải xuống từng khối riêng biệt.
      final securityHeader = find.text('Tài khoản & bảo mật');
      await tester.scrollUntilVisible(securityHeader, 200);
      await tester.ensureVisible(securityHeader);
      await tester.pumpAndSettle();
      expect(securityHeader, findsOneWidget);
      expect(find.text('Đổi mật khẩu'), findsNothing);
      await tester.tap(securityHeader);
      await tester.pumpAndSettle();
      expect(find.text('Hồ sơ cá nhân'), findsOneWidget);
      expect(find.text('Đổi mật khẩu'), findsOneWidget);

      final legalHeader = find.text('Hỗ trợ & pháp lý');
      await tester.scrollUntilVisible(legalHeader, 200);
      await tester.ensureVisible(legalHeader);
      await tester.pumpAndSettle();
      expect(legalHeader, findsOneWidget);
      expect(find.text('Quyền riêng tư'), findsNothing);
      await tester.tap(legalHeader);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Hỗ trợ & liên hệ nhà trường'), 200);
      await tester.ensureVisible(find.text('Hỗ trợ & liên hệ nhà trường'));
      await tester.pumpAndSettle();
      expect(find.text('Quyền riêng tư'), findsOneWidget);
      expect(find.text('Điều khoản sử dụng'), findsOneWidget);
      await tester.tap(find.text('Hỗ trợ & liên hệ nhà trường'));
      await tester.pumpAndSettle();
      expect(find.text('Đơn vị: Mầm non Kindexa A (KINDEXA-A)'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();

      // Đăng xuất phải qua hộp thoại xác nhận.
      await tester.scrollUntilVisible(find.text('Phiên bản ${AppBuildInfo.displayVersion}'), 200);
      await tester.ensureVisible(find.text('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(find.text('Phiên bản ${AppBuildInfo.displayVersion}'), findsOneWidget);
      await tester.tap(find.text('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(find.text('Bạn có chắc muốn đăng xuất khỏi thiết bị này?'), findsOneWidget);
      verifyNever(() => authBloc.add(const AuthLogoutRequested()));

      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Đăng xuất')),
      );
      await tester.pumpAndSettle();
      verify(() => authBloc.add(const AuthLogoutRequested())).called(1);
    },
  );

  testWidgets(
    'T-12: AccountPage giáo viên chia chuẩn 4 nhóm công việc (Lớp học -> Chăm sóc -> Phối hợp trường -> Chấm công cá nhân)',
    (tester) async {
      when(() => authBloc.state)
          .thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

      await tester.pumpWidget(wrap(const AccountPage()));
      await tester.pumpAndSettle();

      expect(find.text('Cô Nguyễn Thị Mai'), findsOneWidget);
      // 1. Công việc lớp học luôn nằm ngay đầu trang trên màn hình đầu tiên.
      expect(find.text('Công việc lớp học'), findsOneWidget);
      expect(find.text('Điểm danh lớp'), findsOneWidget);
      expect(find.text('Đón trả trẻ'), findsOneWidget);
      expect(find.text('Đơn xin nghỉ học sinh'), findsOneWidget);
      expect(find.text('Thông báo lớp'), findsOneWidget);

      // 2. Chăm sóc & bữa ăn.
      await tester.scrollUntilVisible(find.text('Chăm sóc & bữa ăn'), 200);
      expect(find.text('Thực đơn & Dị ứng lớp'), findsOneWidget);
      expect(find.text('Lịch sử chăm sóc'), findsOneWidget);

      // 3. Phối hợp nhà trường (tách riêng khỏi chấm công cá nhân).
      await tester.scrollUntilVisible(find.text('Phối hợp nhà trường'), 200);
      expect(find.text('Nhiệm vụ Ban Giám hiệu'), findsOneWidget);
      expect(find.text('Thông báo nội bộ'), findsOneWidget);
      expect(find.text('Thông báo'), findsOneWidget);

      // 4. Chấm công & chế độ cá nhân mặc định đóng gọn trên Menu Giáo viên, bấm mới trải xuống đủ 5 mục.
      final personalHrHeader = find.text('Chấm công & chế độ cá nhân');
      await tester.scrollUntilVisible(personalHrHeader, 200);
      await tester.ensureVisible(personalHrHeader);
      await tester.pumpAndSettle();
      expect(find.text('Chấm công giáo viên'), findsNothing);
      await tester.tap(personalHrHeader);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Phiếu lương'), 200);
      expect(find.text('Chấm công giáo viên'), findsOneWidget);
      expect(find.text('Lịch làm việc'), findsOneWidget);
      expect(find.text('Bảng công cần xác nhận'), findsOneWidget);
      expect(find.text('Xin nghỉ cá nhân'), findsOneWidget);
      expect(find.text('Phiếu lương'), findsOneWidget);
      expect(find.text('Học phí'), findsNothing);
    },
  );

  testWidgets(
    'PT-02 & T-12: Tìm kiếm trên Menu tìm được cả tab thanh đáy & mục bảo mật, đóng mở accordion và 0 tràn ở 320dp/200%',
    (tester) async {
      when(() => authBloc.state)
          .thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

      await tester.pumpWidget(wrap(const AccountPage(), theme: AppTheme.build(RoleTheme.teacher, Brightness.light)));
      await tester.pumpAndSettle();

      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Giới thiệu Kindexa'), findsNothing);
      expect(find.text('Bộ nhận diện Kindexa'), findsNothing);

      // Tìm kiếm trên thanh đầu trang Menu bao gồm cả đích đến thanh tab (Lớp học, Chăm sóc, Tin nhắn) & mục bảo mật.
      await tester.tap(find.byTooltip('Tìm trong Menu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'tin nhắn');
      await tester.pumpAndSettle();
      expect(find.text('Tin nhắn'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'lớp học');
      await tester.pumpAndSettle();
      expect(find.text('Lớp học'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'mật khẩu');
      await tester.pumpAndSettle();
      expect(find.text('Đổi mật khẩu'), findsWidgets);

      await tester.tap(find.byTooltip('Đóng tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('Công việc lớp học'), findsOneWidget);

      // Mặc định đóng gọn, bấm mới trải xuống & bấm lần nữa đóng lại (mục Giao diện tối luôn ẩn).
      final prefsFinder = find.text('Cài đặt ứng dụng');
      await tester.scrollUntilVisible(prefsFinder, 250);
      await tester.ensureVisible(prefsFinder);
      await tester.pumpAndSettle();
      expect(find.text('Giao diện'), findsNothing);
      expect(find.text('Cỡ chữ'), findsNothing);
      await tester.tap(prefsFinder);
      await tester.pumpAndSettle();
      expect(find.text('Giao diện'), findsNothing);
      expect(find.text('Cỡ chữ'), findsOneWidget);
      await tester.tap(prefsFinder);
      await tester.pumpAndSettle();
      expect(find.text('Cỡ chữ'), findsNothing);

      // 320dp + phóng chữ 200% + bấm mở mắt hiện email dài không tràn khung.
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        wrap(
          const AccountPage(),
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          textScale: 2.0,
          size: const Size(320, 800),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();
      expect(find.text('nguyenthimai.giaovien@hoanang-school.edu.vn'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('PT-02: Menu phụ huynh tìm thấy Sổ bé/Đón trẻ/Tin nhắn khi tìm kiếm và ẩn nhóm rỗng khi tắt module', (
    tester,
  ) async {
    const gatedSession = AuthSession(
      user: AuthUser(id: 'p1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
      tenant: Tenant(
        id: 't1',
        code: 'HN',
        name: 'Kindexa',
        status: 'active',
        moduleGateConfigured: true,
        enabledModules: [TenantModules.dailyCare, TenantModules.notifications],
      ),
    );
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: gatedSession));

    await tester.pumpWidget(wrap(const AccountPage(), theme: AppTheme.build(RoleTheme.parent, Brightness.light)));
    await tester.pumpAndSettle();

    // Khi finance, students, pickups & feedback tắt -> nhóm "Tài chính" và "Thông tin của bé" rỗng nên bị ẩn hoàn toàn!
    expect(find.text('Tài chính'), findsNothing);
    expect(find.text('Thông tin của bé'), findsNothing);

    // Mở tìm kiếm: tìm được Sổ bé (đang bật), nhưng KHÔNG lộ Đón trẻ hay Tin nhắn (đang tắt)!
    await tester.tap(find.byTooltip('Tìm trong Menu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sổ bé');
    await tester.pumpAndSettle();
    expect(find.text('Sổ bé'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'đón trẻ');
    await tester.pumpAndSettle();
    expect(find.text('Đón trẻ'), findsNothing);

    await tester.enterText(find.byType(TextField), 'tin nhắn');
    await tester.pumpAndSettle();
    expect(find.text('Tin nhắn'), findsNothing);
  });

  testWidgets(
    'AccountPage phân nhóm công việc chuẩn và tìm được phân hệ chính cho cả 5 vai trò vận hành (Hiệu trưởng, Bếp, Kế toán, HR, Bảo vệ)',
    (tester) async {
      final cases = <(UserRole, String, String, String, String)>[
        (UserRole.principal, 'principal', 'Điều hành & truyền thông trường', 'Giao việc các bộ phận', 'Phê duyệt'),
        (UserRole.chef, 'chef', 'Phối hợp nhà trường', 'Thông báo nội bộ', 'Thực đơn'),
        (UserRole.accountant, 'accountant', 'Phối hợp nhà trường', 'Nhiệm vụ Ban Giám hiệu', 'Sổ quỹ'),
        (UserRole.hr, 'hr', 'Phối hợp nhà trường', 'Nhiệm vụ Ban Giám hiệu', 'Phân công'),
        (UserRole.guard, 'guard', 'Phối hợp nhà trường', 'Nhiệm vụ Ban Giám hiệu', 'Trực cổng'),
      ];
      for (final (role, rawRole, expectedSection, expectedItem, expectedTabSearch) in cases) {
        when(() => authBloc.state).thenReturn(
          AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(
                id: rawRole,
                username: rawRole,
                role: role,
                rawRole: rawRole,
                fullName: 'Nhân sự $rawRole',
              ),
              tenant: _tenant,
            ),
          ),
        );
        await tester.pumpWidget(
          wrap(AccountPage(key: ValueKey(rawRole)), theme: AppTheme.build(RoleTheme.teacher, Brightness.light)),
        );
        await tester.pumpAndSettle();
        expect(find.text(expectedSection), findsOneWidget);
        expect(find.text(expectedItem), findsOneWidget);
        expect(find.text('Chấm công & chế độ cá nhân'), findsOneWidget);
        if (role == UserRole.chef) {
          // Bếp đã có tab Nhiệm vụ cố định dưới thanh đáy nên không lặp lại trên Menu.
          expect(find.text('Nhiệm vụ Ban Giám hiệu'), findsNothing);
        }

        await tester.tap(find.byTooltip('Tìm trong Menu'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), expectedTabSearch.toLowerCase());
        await tester.pumpAndSettle();
        expect(find.text(expectedTabSearch), findsOneWidget);
        await tester.tap(find.byTooltip('Đóng tìm kiếm'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('PrivacyPage hiển thị đầy đủ thông tin bảo mật trung thực', (tester) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

    await tester.pumpWidget(wrap(const PrivacyPage()));
    await tester.pumpAndSettle();

    expect(find.text('Quyền riêng tư'), findsOneWidget);
    expect(find.text('Dữ liệu lưu trên thiết bị'), findsOneWidget);
    expect(find.text('Dữ liệu nhạy cảm không lưu xuống đĩa'), findsOneWidget);
    expect(find.text('Kiểm soát quyền truy cập'), findsOneWidget);
  });

  testWidgets(
    'CA-03, CA-05 & CA-02: Teacher catalog đồng nhất 14 đầu việc 4 nhóm (0 trộn Tài khoản), OS 200% TextScaler composition, Search constraints & fallback Kiểm tra cập nhật',
    (tester) async {
      when(() => authBloc.state)
          .thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

      late List<String> flatTitles;
      late List<String> sectionTitles;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (ctx) {
              flatTitles = FacebookAllShortcutsCatalog.forRole(ctx, UserRole.teacher).map((e) => e.title).toList();
              sectionTitles = [
                for (final s in FacebookAllShortcutsCatalog.teacherSections(ctx)) ...s.items.map((e) => e.title),
              ];
              return const AccountPage();
            },
          ),
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          textScale: 2.0,
          size: const Size(390, 844),
        ),
      );
      await tester.pumpAndSettle();

      expect(flatTitles.length, 14);
      expect(flatTitles, sectionTitles);
      expect(flatTitles.first, 'Điểm danh lớp');

      // Thanh tìm kiếm khi mở có prefixIconConstraints 48x48, suffixIconConstraints 0x0 khi rỗng và 48x48 khi có chữ.
      await tester.tap(find.byTooltip('Tìm trong Menu'));
      await tester.pumpAndSettle();
      var textField = tester.widget<TextField>(find.byType(TextField));
      expect(
        textField.decoration?.prefixIconConstraints,
        const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
      );
      expect(textField.decoration?.suffixIconConstraints, const BoxConstraints.tightFor(width: 0, height: 0));

      await tester.enterText(find.byType(TextField), 'lương');
      await tester.pumpAndSettle();
      textField = tester.widget<TextField>(find.byType(TextField));
      expect(
        textField.decoration?.suffixIconConstraints,
        const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
      );
      await tester.tap(find.byTooltip('Đóng tìm kiếm'));
      await tester.pumpAndSettle();

      // Mở khối Cài đặt ứng dụng -> Bottom sheet chọn cỡ chữ nhân tiếp với OS 200% TextScaler (clamp 0.85..2.4).
      final prefsHeader = find.text('Cài đặt ứng dụng');
      await tester.scrollUntilVisible(prefsHeader, 250);
      await tester.ensureVisible(prefsHeader);
      await tester.pumpAndSettle();
      await tester.tap(prefsHeader);
      await tester.pumpAndSettle();

      final textSizeRow = find.text('Cỡ chữ');
      await tester.scrollUntilVisible(textSizeRow, 250);
      await tester.ensureVisible(textSizeRow);
      await tester.pumpAndSettle();
      await tester.tap(textSizeRow);
      await tester.pumpAndSettle();

      final aaTexts = tester.widgetList<Text>(find.text('Aa')).where((t) => t.textScaler != null).toList();
      expect(aaTexts.length, 3);
      expect(aaTexts[0].textScaler!.scale(14) / 14, closeTo(2.0 * AppTextScale.small.factor, 0.01));
      expect(aaTexts[1].textScaler!.scale(14) / 14, closeTo(2.0 * AppTextScale.medium.factor, 0.01));
      expect(aaTexts[2].textScaler!.scale(14) / 14, closeTo(2.0 * AppTextScale.large.factor, 0.01));
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();

      // Mở khối Hỗ trợ & pháp lý -> Fallback khi chạy test độc lập không cung cấp AppUpdateBloc.
      final legalHeader = find.text('Hỗ trợ & pháp lý');
      await tester.scrollUntilVisible(legalHeader, 250);
      await tester.ensureVisible(legalHeader);
      await tester.pumpAndSettle();
      await tester.tap(legalHeader);
      await tester.pumpAndSettle();

      final updateRow = find.text('Kiểm tra cập nhật');
      await tester.scrollUntilVisible(updateRow, 250);
      await tester.ensureVisible(updateRow);
      await tester.pumpAndSettle();
      await tester.tap(updateRow);
      await tester.pumpAndSettle();
      expect(find.text('Bạn đang sử dụng phiên bản mới nhất (${AppBuildInfo.displayVersion}).'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'AccountPreferencesCard ẩn hoàn toàn tùy chọn Giao diện tối, mặc định Sáng và dùng LucianStretchySwitch cho Rung phản hồi',
    (tester) async {
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

      await tester.pumpWidget(wrap(const AccountPage()));
      await tester.pumpAndSettle();

      final prefsHeader = find.text('Cài đặt ứng dụng');
      await tester.scrollUntilVisible(prefsHeader, 200);
      await tester.ensureVisible(prefsHeader);
      await tester.pumpAndSettle();
      await tester.tap(prefsHeader);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Rung phản hồi'), 200);
      await tester.ensureVisible(find.text('Rung phản hồi'));
      await tester.pumpAndSettle();

      expect(find.text('Giao diện'), findsNothing);
      expect(find.text('Tối'), findsNothing);
      expect(find.text('Theo hệ thống'), findsNothing);
      expect(find.byType(LucianDayNightToggle), findsNothing);
      expect(Theme.of(tester.element(find.byType(AccountPage))).brightness, Brightness.light);

      final switches = find.byType(LucianStretchySwitch);
      expect(switches, findsOneWidget);

      await tester.tap(switches);
      await tester.pump(const Duration(seconds: 5));
      verify(() => settingsBloc.add(const SettingsHapticsToggled(false))).called(1);
    },
  );
}
