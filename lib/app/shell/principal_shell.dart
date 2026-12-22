import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/principal_ops/presentation/pages/principal_approvals_page.dart';
import '../../features/principal_ops/presentation/pages/principal_home_page.dart';
import '../../features/principal_ops/presentation/pages/principal_operations_page.dart';
import '../../features/principal_ops/presentation/pages/principal_reports_page.dart';
import '../../features/principal_ops/presentation/widgets/principal_sync_scope.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../navigation/role_nav_registry.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Ban Giám hiệu (Hiệu trưởng / Phó Hiệu trưởng):
/// Tổng quan / Phê duyệt / Điều hành / Báo cáo / Menu.
StatefulShellRoute principalShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final session = watchAuthSessionForShell(context);
      final visible = RoleNavRegistry.visibleDestinations(
        role: UserRole.principal,
        user: session?.user,
        tenant: session?.tenant,
      );
      return PrincipalSyncHost(
        activeBranchIndex: shell.currentIndex,
        child: RoleShellScaffold(
          shell: shell,
          destinations: RoleNavRegistry.shellDestinations(context.l10n, visible),
          visibleBranchIndices: [for (final d in visible) d.branchIndex],
        ),
      );
    },
    branches: [
      _branch(AppPaths.principalHome, const PrincipalHomePage()),
      _branch(
        AppPaths.principalApprovals,
        TenantModuleGate(
          anyOfForUser: (u) => RoleNavRegistry.approvalsModulesFor(user: u),
          child: const PrincipalApprovalsPage(),
        ),
      ),
      _branch(
        AppPaths.principalOperations,
        const TenantModuleGate(anyOf: RoleNavRegistry.principalOperationsModules, child: PrincipalOperationsPage()),
      ),
      _branch(
        AppPaths.principalReports,
        const TenantModuleGate(anyOf: RoleNavRegistry.principalReportsModules, child: PrincipalReportsPage()),
      ),
      _branch(AppPaths.principalAccount, const AccountPage()),
    ],
  );
}

StatefulShellBranch _branch(String path, Widget page) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (_, state) => NoTransitionPage(key: state.pageKey, child: page),
    ),
  ],
);
