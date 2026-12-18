import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/profile_request_form_page.dart';
import 'presentation/pages/profile_requests_page.dart';

export '../../app/router/app_paths.dart' show ProfileRequestsPaths;

/// Route toàn màn hình của feature `profile_requests`.
List<RouteBase> profileRequestsRoutes() => [
  GoRoute(path: ProfileRequestsPaths.list, builder: (_, _) => const ProfileRequestsPage()),
  GoRoute(
    path: ProfileRequestsPaths.create,
    builder: (_, state) => ProfileRequestFormPage(focusPickers: state.uri.queryParameters['section'] == 'pickers'),
  ),
];
