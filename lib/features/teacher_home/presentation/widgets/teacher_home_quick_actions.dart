import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../teacher_home_routes.dart';
import 'teacher_home_sections.dart';

/// Khối "Thao tác nhanh" tinh gọn 1 hàng 3 mục trên màn hình Hôm nay của Giáo viên (`T-03`),
/// không lặp lại khối Đón trả ngay phía trên và đẩy các tiện ích phụ về Menu.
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
        AppSectionHeader(title: l10n.teacherHomeQuickSectionTitle, topPadding: AppSpacing.sm),
        HnQuickTileGrid(items: enabledItems, columns: 3),
      ],
    );
  }
}
