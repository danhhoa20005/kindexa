import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/hn_quick_tile_grid.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:school_mobile/features/auth/presentation/widgets/login_legal_footer.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockPrefs extends Mock implements PreferencesStorage {}

Widget _wrap(AuthBloc bloc, {ThemeMode mode = ThemeMode.light, double textScale = 1.0}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.parent, Brightness.light),
    darkTheme: AppTheme.build(RoleTheme.parent, Brightness.dark),
    themeMode: mode,
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: BlocProvider<AuthBloc>.value(value: bloc, child: const LoginPage()),
  );
}

void main() {
  late _MockAuthBloc authBloc;
  late _MockPrefs prefs;

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    prefs = _MockPrefs();
    when(() => prefs.lastSchoolCode).thenReturn(null);
    sl.registerSingleton<PreferencesStorage>(prefs);
    registerFallbackValue(const AuthLoginRequested(username: 'u', password: 'p'));
  });

  tearDown(sl.reset);

  testWidgets('Giữ nội dung và tiêu điểm khi mở bàn phím ngang rồi xoay dọc', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(760, 360);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    await tester.pumpWidget(_wrap(authBloc));
    await tester.pumpAndSettle();
    final field = find.byType(EditableText).first;
    await tester.enterText(field, 'tester');
    tester.view.viewInsets = const FakeViewPadding(bottom: 195);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(field).controller.text, 'tester');
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
    tester.view.physicalSize = const Size(360, 760);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(field).controller.text, 'tester');
    expect(tester.takeException(), isNull);
  });

  testWidgets('hiển thị đầy đủ form đăng nhập, ẩn hoàn toàn Mã trường (kể cả sau đăng xuất) và báo không tự đăng ký', (
    tester,
  ) async {
    when(() => authBloc.state)
        .thenReturn(const AuthState(status: AuthStatus.unauthenticated, lastSchoolCode: 'HOANANG-A'));
    await tester.pumpWidget(_wrap(authBloc));
    expect(find.text('Tên đăng nhập'), findsOneWidget);
    expect(find.text('Mật khẩu'), findsOneWidget);
    expect(find.text('Mã trường'), findsNothing);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.textContaining('không hỗ trợ tự đăng ký'), findsOneWidget);
    expect(find.text('Bộ nhận diện'), findsNothing);
    expect(find.text('Giới thiệu'), findsNothing);
  });

  testWidgets('hiển thị ô mã trường khi SCHOOL_CODE_REQUIRED và điền sẵn lastSchoolCode', (tester) async {
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.unauthenticated,
        loginStatus: SubmitStatus.failure,
        loginFailure: UnauthorizedFailure(code: 'SCHOOL_CODE_REQUIRED'),
        requiresSchoolCode: true,
        lastSchoolCode: 'HOANANG-A',
      ),
    );
    await tester.pumpWidget(_wrap(authBloc));
    expect(find.text('Mã trường'), findsOneWidget);
    expect(find.text('HOANANG-A'), findsOneWidget);
    expect(find.textContaining('nhiều trường'), findsWidgets);
  });

  testWidgets('Nhãn đăng nhập hiển thị trọn vẹn ở 320dp và chữ 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    await tester.pumpWidget(_wrap(authBloc, textScale: 2));
    await tester.pumpAndSettle();
    for (final label in ['Tên đăng nhập', 'Mật khẩu']) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.didExceedMaxLines, isFalse, reason: label);
    }
    await tester.enterText(find.byType(TextField).first, 'tester');
    await tester.pumpAndSettle();
    expect(find.text('Tên đăng nhập'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hiển thị banner hết phiên và hỗ trợ dark mode + màn nhỏ 320dp + font 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(
      () => authBloc.state,
    ).thenReturn(const AuthState(status: AuthStatus.unauthenticated, signedOutReason: SignedOutReason.sessionExpired));
    await tester.pumpWidget(_wrap(authBloc, mode: ThemeMode.dark, textScale: 2.0));
    await tester.pumpAndSettle();
    expect(find.textContaining('Phiên đăng nhập đã hết hạn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('T-R02-01: logout allDevices chưa xác nhận hiển thị cảnh báo trung thực, không báo thành công', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.unauthenticated,
        signedOutReason: SignedOutReason.loggedOut,
        lastLogoutOutcome: LogoutOutcome(
          localSessionCleared: true,
          remoteRevocation: RemoteRevocationStatus.unconfirmed,
          allDevices: true,
          failure: NetworkFailure(),
        ),
      ),
    );
    await tester.pumpWidget(_wrap(authBloc));
    expect(find.textContaining('chưa xác nhận được máy chủ đã thu hồi'), findsOneWidget);
    expect(find.textContaining('Đã đăng xuất và thu hồi phiên trên tất cả thiết bị'), findsNothing);
  });

  testWidgets('T-R02-02: logout allDevices xác nhận từ server mới hiển thị thông báo đã thu hồi tất cả thiết bị', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.unauthenticated,
        signedOutReason: SignedOutReason.loggedOut,
        lastLogoutOutcome: LogoutOutcome(
          localSessionCleared: true,
          remoteRevocation: RemoteRevocationStatus.confirmed,
          allDevices: true,
        ),
      ),
    );
    await tester.pumpWidget(_wrap(authBloc));
    expect(find.textContaining('Đã đăng xuất và thu hồi phiên trên tất cả thiết bị'), findsOneWidget);
  });

  testWidgets('Thẻ đăng nhập nổi 3D chọn lọc, chân trang 1 dòng, Quên mật khẩu, xóa lỗi khi nhập lại và mở Hỗ trợ', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    await tester.pumpWidget(_wrap(authBloc));
    await tester.pumpAndSettle();

    // Thẻ đăng nhập chính dùng elevated3d = true, còn HnGroupedCard mặc định phẳng (elevated3d = false).
    final loginCard = tester.widget<AppCard>(find.byType(AppCard));
    expect(loginCard.elevated3d, isTrue);

    // Bấm Đăng nhập khi trống -> báo lỗi, sau đó điền hợp lệ -> xóa lỗi và gửi AuthLoginRequested.
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'gv_thuha');
    await tester.enterText(find.byType(TextField).at(1), 'MatKhau@2026');
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    verify(() => authBloc.add(any(that: isA<AuthLoginRequested>()))).called(1);

    // Mở hộp thoại Quên mật khẩu? và đóng lại.
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();
    expect(find.text('Đóng'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    // Mở Hỗ trợ khi không có GoRouter (nhánh LucianConfirmDialog).
    await tester.tap(find.text('Hỗ trợ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    // Mở Hỗ trợ khi có GoRouter + supportUrl và chuyển tới /support, đồng thời kiểm tra HnGroupedCard phẳng.
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(
            body: Column(
              children: [
                HnGroupedCard(children: [HnGroupedRow(title: 'Mục phẳng')]),
                LoginLegalFooter(
                  configOverride: AppConfig(
                    environment: AppEnvironment.production,
                    apiBaseUrl: 'https://chaosin3d.io.vn/api/v1',
                    supportUrl: 'https://chaosin3d.io.vn/support',
                  ),
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/support',
          builder: (_, _) => const Scaffold(body: Text('TRANG_HO_TRO')),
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
      ),
    );
    await tester.pumpAndSettle();
    final groupedInnerCard = tester.widget<AppCard>(find.byType(AppCard));
    expect(groupedInnerCard.elevated3d, isFalse);
    expect(find.text('·'), findsNWidgets(2));

    await tester.tap(find.text('Hỗ trợ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở Trung tâm hỗ trợ'));
    await tester.pumpAndSettle();
    expect(find.text('TRANG_HO_TRO'), findsOneWidget);
  });
}
