import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_states.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/unsupported_role_page.dart';
import '../../features/settings/presentation/pages/brand_kit_page.dart';
import '../../features/settings/presentation/pages/privacy_page.dart';
import '../../features/settings/presentation/pages/support_page.dart';
import '../../features/settings/presentation/pages/terms_page.dart';
import '../navigation/role_nav_registry.dart';
import '../shell/accountant_shell.dart';
import '../shell/chef_shell.dart';
import '../shell/guard_shell.dart';
import '../shell/hr_shell.dart';
import '../shell/parent_shell.dart';
import '../shell/principal_shell.dart';
import '../shell/teacher_shell.dart';
import '../shell/tenant_module_gate.dart';
import 'app_paths.dart';
import 'feature_routes.dart';
import 'route_guard.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Tạo GoRouter lắng nghe [AuthBloc] để chuyển hướng theo phiên.
///
/// NOTE: Truyền [refreshListenable] từ widget chủ sở hữu (ví dụ `SchoolApp`)
/// để chủ sở hữu giải phóng stream subscription trong `dispose()`.
GoRouter createRouter(
  AuthBloc authBloc, {
  Listenable? refreshListenable,
  bool Function()? needsOnboarding,
  VoidCallback? onOnboardingCompleted,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppPaths.splash,
    refreshListenable: refreshListenable ?? StreamListenable(authBloc.stream),
    redirect: (context, state) => resolveRedirect(
      authBloc.state,
      state.matchedLocation,
      needsOnboarding: needsOnboarding?.call() ?? false,
      chatEnabled: isBuildChatEnabled(),
    ),
    errorBuilder: (context, state) {
      final l10n = context.l10n;
      final session = authBloc.state.session;
      final role = authBloc.state.role;
      final fallbackPath = role == null
          ? AppPaths.login
          : RoleNavRegistry.firstVisiblePath(
              role: role,
              user: session?.user,
              tenant: session?.tenant,
              chatEnabled: isBuildChatEnabled(),
            );
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appName)),
        body: AppEmptyState(
          icon: Icons.explore_off_outlined,
          title: l10n.commonNotFoundRoute,
          action: AppButton(label: l10n.commonBackHome, expand: false, onPressed: () => context.go(fallbackPath)),
        ),
      );
    },
    routes: [
      GoRoute(path: AppPaths.splash, builder: (_, _) => const SplashPage()),
      GoRoute(
        path: AppPaths.onboarding,
        builder: (context, _) => OnboardingPage(
          onCompleted: () {
            onOnboardingCompleted?.call();
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppPaths.login);
            }
          },
        ),
      ),
      if (kDebugMode) GoRoute(path: AppPaths.brandKit, builder: (_, _) => const BrandKitPage()),
      GoRoute(path: AppPaths.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: AppPaths.privacy, builder: (_, _) => const PrivacyPage()),
      GoRoute(path: AppPaths.terms, builder: (_, _) => const TermsPage()),
      GoRoute(path: AppPaths.support, builder: (_, _) => const SupportPage()),
      GoRoute(path: AppPaths.unsupportedRole, builder: (_, _) => const UnsupportedRolePage()),
      GoRoute(
        path: AppPaths.moduleUnavailable,
        builder: (context, _) {
          final session = authBloc.state.session;
          final role = authBloc.state.role;
          final fallbackPath = role == null
              ? AppPaths.login
              : RoleNavRegistry.firstVisiblePath(
                  role: role,
                  user: session?.user,
                  tenant: session?.tenant,
                  chatEnabled: isBuildChatEnabled(),
                );
          return ModuleUnavailableView(
            title: context.l10n.appName,
            onBackHome: () => context.canPop() ? context.pop() : context.go(fallbackPath),
          );
        },
      ),
      GoRoute(path: AppPaths.changePassword, builder: (_, _) => const ChangePasswordPage()),
      parentShellRoute(),
      teacherShellRoute(),
      principalShellRoute(),
      chefShellRoute(),
      accountantShellRoute(),
      hrShellRoute(),
      guardShellRoute(),
      ...featureRoutes(),
    ],
  );
}

/// Chuyển Stream của BLoC thành Listenable cho `GoRouter.refreshListenable`.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}
