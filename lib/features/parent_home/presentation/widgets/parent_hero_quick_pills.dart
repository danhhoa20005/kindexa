import 'package:flutter/material.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/home_quick_action.dart';

/// Điểm danh và xin nghỉ cùng phụ thuộc vào phân hệ điểm danh của trường.
class ParentHeroQuickPills extends StatelessWidget {
  const ParentHeroQuickPills({super.key, required this.onNavigate, required this.onSwitchTab});

  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canPickup = isTenantModuleEnabled(context, TenantModules.pickups);
    final canAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
    if (!canPickup && !canAttendance) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final tactile = context.tactile;
    final pills = <Widget>[
      if (canPickup)
        HomeQuickAction(
          vertical: true,
          key: const ValueKey('parent_hero_pill_pickup'),
          label: l10n.parentHomeQuickPickups,
          icon: Icons.directions_walk_rounded,
          bg: scheme.surface,
          fg: scheme.onSurface,
          iconColor: scheme.onPrimaryContainer,
          iconBg: scheme.primaryContainer,
          borderColor: tactile.outlineSubtle,
          onTap: () => onSwitchTab(AppPaths.parentPickup),
        ),
      if (canAttendance)
        HomeQuickAction(
          vertical: true,
          key: const ValueKey('parent_hero_pill_attendance'),
          label: l10n.parentHomeQuickAttendance,
          icon: Icons.event_available_rounded,
          bg: scheme.surface,
          fg: scheme.onSurface,
          iconColor: scheme.onPrimaryContainer,
          iconBg: scheme.primaryContainer,
          borderColor: tactile.outlineSubtle,
          onTap: () => onNavigate(AttendancePaths.parent),
        ),
      if (canAttendance)
        HomeQuickAction(
          vertical: true,
          key: const ValueKey('parent_hero_pill_leave'),
          label: l10n.parentHomeQuickLeave,
          icon: Icons.edit_calendar_rounded,
          bg: scheme.surface,
          fg: scheme.onSurface,
          iconColor: scheme.onPrimaryContainer,
          iconBg: scheme.primaryContainer,
          borderColor: tactile.outlineSubtle,
          onTap: () => onNavigate(LeaveRequestsPaths.parentList),
        ),
    ];

    return HomeActionRow(actions: pills);
  }
}
