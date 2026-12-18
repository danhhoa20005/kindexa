import 'package:flutter/material.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_readable_text.dart';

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

    final sem = context.semantic;
    final pills = <Widget>[
      if (canPickup)
        _QuickActionPill(
          key: const ValueKey('parent_hero_pill_pickup'),
          label: l10n.parentHomeQuickPickups,
          icon: Icons.directions_walk_rounded,
          bg: sem.successContainer,
          fg: sem.success,
          onTap: () => onSwitchTab(AppPaths.parentPickup),
        ),
      if (canAttendance)
        _QuickActionPill(
          key: const ValueKey('parent_hero_pill_attendance'),
          label: l10n.parentHomeQuickAttendance,
          icon: Icons.event_available_rounded,
          bg: sem.infoContainer,
          fg: sem.info,
          onTap: () => onNavigate(AttendancePaths.parent),
        ),
      if (canAttendance)
        _QuickActionPill(
          key: const ValueKey('parent_hero_pill_leave'),
          label: l10n.parentHomeQuickLeave,
          icon: Icons.edit_calendar_rounded,
          bg: context.activityColors.sleep.container,
          fg: context.activityColors.sleep.foreground,
          onTap: () => onNavigate(LeaveRequestsPaths.parentList),
        ),
    ];

    if (pills.length == 1) return pills.single;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < 280 || MediaQuery.textScalerOf(context).scale(16) > 20;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final pill in pills) ...[if (pill != pills.first) const SizedBox(height: AppSpacing.sm), pill],
            ],
          );
        }
        return Row(
          children: [
            for (final pill in pills) ...[
              if (pill != pills.first) const SizedBox(width: AppSpacing.xs),
              Expanded(child: pill),
            ],
          ],
        );
      },
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    super.key,
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const radius = AppRadius.buttonRadius;
    return Semantics(
      button: true,
      label: label,
      child: AppPressScale(
        onTap: onTap,
        pressedScale: 0.96,
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: Border.all(color: Color.lerp(bg, fg, 0.28)!, width: AppSizes.borderWidth),
            boxShadow: [BoxShadow(color: Color.lerp(bg, fg, 0.44)!, offset: const Offset(0, 3))],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                AppHaptics.selection();
                onTap();
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 168;
                    final text = AppReadableText(
                      label,
                      textAlign: TextAlign.center,
                      style: (compact ? theme.textTheme.labelMedium : theme.textTheme.labelLarge)?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w800,
                      ),
                    );
                    final symbol = Icon(icon, size: 20, color: fg);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.xs),
                      child: compact
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                symbol,
                                const SizedBox(height: AppSpacing.xxs),
                                text,
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                symbol,
                                const SizedBox(width: 6),
                                Flexible(child: text),
                              ],
                            ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
