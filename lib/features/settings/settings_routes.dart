import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import '../auth/domain/entities/auth_entities.dart';
import 'presentation/pages/privacy_page.dart';
import 'presentation/pages/support_page.dart';
import 'presentation/pages/terms_page.dart';

/// Đường dẫn của feature tài khoản/cài đặt (dùng cho `context.push`).
abstract final class SettingsPaths {
  static const parentPrivacy = '/parent/privacy';
  static const teacherPrivacy = '/teacher/privacy';

  static String privacyFor(UserRole role) => AppPaths.forRole(role, '/privacy');
  static String termsFor(UserRole role) => AppPaths.forRole(role, '/terms');
  static String supportFor(UserRole role) => AppPaths.forRole(role, '/support');
}

/// Route toàn màn hình của feature `settings` cho tất cả 7 vai trò được hỗ trợ.
List<RouteBase> settingsRoutes() => [
  for (final role in AppPaths.supportedRoles) ...[
    GoRoute(path: SettingsPaths.privacyFor(role), builder: (_, _) => const PrivacyPage()),
    GoRoute(path: SettingsPaths.termsFor(role), builder: (_, _) => const TermsPage()),
    GoRoute(path: SettingsPaths.supportFor(role), builder: (_, _) => const SupportPage()),
  ],
];
