import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/hr_ops/presentation/pages/hr_attendance_biometrics_page.dart';
import '../../features/hr_ops/presentation/pages/hr_home_page.dart';
import '../../features/hr_ops/presentation/pages/hr_payroll_comms_page.dart';
import '../../features/hr_ops/presentation/pages/hr_staffing_page.dart';
import '../../features/settings/presentation/pages/account_page.dart';
import '../navigation/role_nav_registry.dart';
import '../router/app_paths.dart';
import 'role_shell_scaffold.dart';
import 'tenant_module_gate.dart';

/// Shell Nhân sự (HR) 5 tab: Nhân sự / Phân công / Chấm công / Lương / Menu.
StatefulShellRoute hrShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) {
      final session = watchAuthSessionForShell(context);
      final visible = RoleNavRegistry.visibleDestinations(
        role: UserRole.hr,
        user: session?.user,
        tenant: session?.tenant,
      );
      return RoleShellScaffold(
        shell: shell,
        destinations: RoleNavRegistry.shellDestinations(context.l10n, visible),
        visibleBranchIndices: [for (final d in visible) d.branchIndex],
      );
    },
    branches: [
      _branch(AppPaths.hrHome, const TenantModuleGate(anyOf: RoleNavRegistry.hrHomeModules, child: HrHomePage())),
      _branch(
        AppPaths.hrStaffing,
        const TenantModuleGate(anyOf: RoleNavRegistry.hrStaffingModules, child: HrStaffingPage()),
      ),
      _branch(
        AppPaths.hrAttendance,
        const TenantModuleGate(anyOf: RoleNavRegistry.hrAttendanceModules, child: HrAttendanceBiometricsPage()),
      ),
      // HN-027-M3: Tab Bảng công & Nội bộ mở khi trường bật `hr` hoặc `timekeeping` (đồng bộ RoleNavRegistry).
      _branch(
        AppPaths.hrPayroll,
        const TenantModuleGate(anyOf: RoleNavRegistry.hrPayrollModules, child: HrPayrollCommsPage()),
      ),
      _branch(AppPaths.hrAccount, const AccountPage()),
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
