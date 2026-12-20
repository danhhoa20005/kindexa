import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:school_mobile/features/auth/presentation/widgets/login_form.dart';
import 'package:school_mobile/features/auth/presentation/widgets/onboarding_pill_button.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.parent, Brightness.light),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  testWidgets('C02/FR-014: OnboardingPage có nút Bỏ qua >= 48dp ở slide 1-2 và tự ẩn khóa chạm ở trang cuối Bắt đầu', (
    tester,
  ) async {
    var skipped = false;
    await tester.pumpWidget(_app(OnboardingPage(onCompleted: () => skipped = true)));
    await tester.pumpAndSettle();

    final skipBtn = find.byType(OnboardingSkipPillButton);
    expect(skipBtn, findsOneWidget);
    final skipSize = tester.getSize(skipBtn);
    expect(skipSize.width, greaterThanOrEqualTo(48));
    expect(skipSize.height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect(skipped, isTrue);

    var finished = false;
    await tester.pumpWidget(_app(OnboardingPage(onCompleted: () => finished = true)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ qua').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();

    expect(find.text('Bỏ qua').hitTestable(), findsNothing);
    expect(find.text('Bắt đầu'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    expect(finished, isTrue);
  });

  testWidgets('C03: LoginForm hiện lỗi nội tuyến từng ô khi bỏ trống và tự xóa lỗi khi nhập', (tester) async {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state)
        .thenReturn(const AuthState(status: AuthStatus.unauthenticated, requiresSchoolCode: true));

    await tester.pumpWidget(
      _app(
        Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider<AuthBloc>.value(value: authBloc, child: const LoginForm()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập tên đăng nhập'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
    verifyNever(() => authBloc.add(const AuthLoginRequested(username: '', password: '', schoolCode: '')));

    await tester.enterText(find.byType(TextField).at(0), 'phuhuynh1');
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập tên đăng nhập'), findsNothing);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
  });
}
