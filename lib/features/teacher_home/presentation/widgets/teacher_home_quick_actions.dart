import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../teacher_home_routes.dart';
import 'teacher_home_sections.dart';

/// Khối "Thao tác nhanh" giới hạn tối đa 6 nghiệp vụ lớp học (`T-03`),
/// khớp `1:1` cấu hình phân hệ với `RouteGuard` và tách riêng công việc cá nhân sang Menu.
class TeacherQuickActionsSection extends StatelessWidget {
  const TeacherQuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final act = context.activityColors;

    final allItems = <(HnQuickTileItem, List<String>)>[
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickAttendance,
          icon: Icons.event_available_rounded,
          imageAsset: AppAssets.featureAttendance,
          tintContainer: act.care.container,
          tintForeground: act.care.foreground,
          onTap: () => pushFromTeacherHome(context, TeacherHomePaths.attendance),
        ),
        const [TenantModules.attendance],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickPickups,
          icon: Icons.directions_walk_rounded,
          imageAsset: AppAssets.featurePickup,
          tintContainer: act.sleep.container,
          tintForeground: act.sleep.foreground,
          onTap: () => pushFromTeacherHome(context, TeacherHomePaths.pickups),
        ),
        const [TenantModules.pickups],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickCare,
          icon: Icons.volunteer_activism_rounded,
          imageAsset: AppAssets.featureDailyCare,
          tintContainer: act.meal.container,
          tintForeground: act.meal.foreground,
          onTap: () => context.go(TeacherHomePaths.careTab),
        ),
        const [TenantModules.dailyCare],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickClassMenu,
          icon: Icons.restaurant_menu_rounded,
          imageAsset: HoaNangKitAssets.moduleMeal,
          tintContainer: act.meal.container,
          tintForeground: act.meal.foreground,
          onTap: () => pushFromTeacherHome(context, TeacherHomePaths.menu),
        ),
        const [TenantModules.nutrition],
      ),
      (
        HnQuickTileItem(
          label: l10n.teacherHomeQuickAnnouncement,
          icon: Icons.campaign_rounded,
          imageAsset: AppAssets.featureAnnouncements,
          tintContainer: act.learning.container,
          tintForeground: act.learning.foreground,
          onTap: () => pushFromTeacherHome(context, TeacherHomePaths.announcementNew),
        ),
        TenantModules.announcementsAnyOf,
      ),
    ];

    final enabledItems = [
      for (final (tile, modules) in allItems)
        if (isAnyTenantModuleEnabled(context, modules)) tile,
    ];
    if (enabledItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.teacherHomeQuickSectionTitle, topPadding: AppSpacing.md),
        HnQuickTileGrid(items: enabledItems, columns: 3),
      ],
    );
  }
}
