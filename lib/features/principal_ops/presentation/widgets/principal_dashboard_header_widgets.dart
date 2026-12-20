import 'package:flutter/material.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_rolling_banner.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import 'principal_approval_labels.dart';

/// Biểu ngữ cảnh báo chế độ khẩn cấp đang kích hoạt tại cổng trường (**Lucian #072**).
class EmergencyActiveBanner extends StatelessWidget {
  const EmergencyActiveBanner({super.key, required this.emergency, required this.busy, required this.onResolve});

  final EmergencyModeInfo emergency;
  final bool busy;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = emergency.activatedByName.isNotEmpty
        ? '${l10n.prinActivatedByLabel(emergency.activatedByName)}'
              '${emergency.activatedAt != null ? ' · ${Formatters.dateTime(emergency.activatedAt)}' : ''}'
        : null;

    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.emergency_rounded,
      title: l10n.prinEmergencyBannerTitle(emergency.title),
      message: emergency.instructions,
      details: details,
      detailsLabel: l10n.prinActivationDetailsLabel,
      action: AppButton(
        label: l10n.prinEndEmergencyBtn,
        icon: Icons.verified_user_outlined,
        variant: AppButtonVariant.danger,
        loading: busy,
        onPressed: busy ? null : onResolve,
      ),
    );
  }
}

/// Dải thông báo ưu tiên điều hành (**Lucian #073**, `autoRotate: false`) tổng hợp từ `PrincipalAlerts`.
class PrincipalUrgentRollingBanner extends StatelessWidget {
  const PrincipalUrgentRollingBanner({
    super.key,
    required this.alerts,
    required this.isVicePrincipal,
    required this.onOpenApprovals,
    required this.onOpenOperations,
  });

  final PrincipalAlerts alerts;
  final bool isVicePrincipal;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenOperations;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final messages = <LucianBannerMessage>[
      if (alerts.openSecurityIncidents > 0)
        LucianBannerMessage(
          tag: l10n.prinTagSecurity,
          title: l10n.prinRollingSecurityTitle(alerts.openSecurityIncidents),
          subtitle: l10n.prinRollingSecuritySub,
          tone: StatusTone.warning,
          onTap: onOpenOperations,
        ),
      if (alerts.missingTeacherTotal > 0)
        LucianBannerMessage(
          tag: l10n.prinTagHr,
          title: l10n.prinRollingHrTitle(alerts.missingTeacherTotal),
          subtitle: l10n.prinRollingHrSub,
          tone: StatusTone.danger,
          onTap: onOpenOperations,
        ),
      if (alerts.mealDiscrepanciesCount > 0)
        LucianBannerMessage(
          tag: l10n.prinTagKitchen,
          title: l10n.prinRollingKitchenTitle(alerts.mealDiscrepanciesCount),
          subtitle: l10n.prinRollingKitchenSub,
          tone: StatusTone.warning,
          onTap: onOpenApprovals,
        ),
      for (final item in alerts.overdueItems)
        if (!isVicePrincipal || (item.type != 'payroll' && item.type != 'refund' && item.type != 'expense'))
          LucianBannerMessage(
            tag: l10n.prinTagOverdue,
            title: PrincipalApprovalLabels.overdueHeadline(item),
            subtitle: l10n.prinRollingOverdueSub(item.daysOverdue),
            tone: StatusTone.warning,
            onTap: onOpenApprovals,
          ),
    ];

    if (messages.isEmpty) return const SizedBox.shrink();
    return LucianRollingBanner(messages: messages, autoRotate: false, onTapAll: onOpenApprovals);
  }
}

/// Lưới tác vụ điều hành nhanh 3 cột chuẩn Kindexa ([HnQuickTileGrid]).
class PrincipalQuickActionsRow extends StatelessWidget {
  const PrincipalQuickActionsRow({
    super.key,
    required this.onOpenTasks,
    required this.onOpenClassAnnouncements,
    required this.onOpenNotifications,
    required this.onSendDirective,
    this.onOpenApprovals,
    this.onOpenOperations,
    this.onOpenReports,
    this.pendingApprovalsCount = 0,
    this.showInternalDirective = true,
  });

  final VoidCallback onOpenTasks;
  final VoidCallback onOpenClassAnnouncements;
  final VoidCallback onOpenNotifications;
  final VoidCallback onSendDirective;
  final VoidCallback? onOpenApprovals;
  final VoidCallback? onOpenOperations;
  final VoidCallback? onOpenReports;
  final int pendingApprovalsCount;
  final bool showInternalDirective;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    final items = <HnQuickTileItem>[
      if (onOpenApprovals != null)
        HnQuickTileItem(
          label: l10n.navApprovals,
          icon: Icons.fact_check_rounded,
          imageAsset: HoaNangKitAssets.moduleAttendance,
          tintContainer: wBg,
          tintForeground: wFg,
          badge: pendingApprovalsCount > 0 ? '$pendingApprovalsCount' : null,
          onTap: onOpenApprovals!,
        ),
      if (onOpenOperations != null)
        HnQuickTileItem(
          label: l10n.navOperations,
          icon: Icons.school_rounded,
          imageAsset: HoaNangKitAssets.moduleSchool,
          tintContainer: sBg,
          tintForeground: sFg,
          onTap: onOpenOperations!,
        ),
      if (onOpenReports != null)
        HnQuickTileItem(
          label: l10n.navReports,
          icon: Icons.bar_chart_rounded,
          imageAsset: HoaNangKitAssets.moduleAnalytics,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: onOpenReports!,
        ),
      if (isTenantModuleEnabled(context, TenantModules.reports))
        HnQuickTileItem(
          label: l10n.prinQuickAssignTasks,
          icon: Icons.assignment_ind_rounded,
          imageAsset: HoaNangKitAssets.moduleTasks,
          tintContainer: pBg,
          tintForeground: pFg,
          onTap: onOpenTasks,
        ),
      if (isAnyTenantModuleEnabled(context, TenantModules.announcementsAnyOf))
        HnQuickTileItem(
          label: l10n.prinQuickClassNotices,
          icon: Icons.campaign_rounded,
          imageAsset: HoaNangKitAssets.moduleAnnouncements,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: onOpenClassAnnouncements,
        ),
      if (showInternalDirective)
        HnQuickTileItem(
          label: l10n.prinQuickInternalDirective,
          icon: Icons.record_voice_over_rounded,
          imageAsset: HoaNangKitAssets.moduleInternalNews,
          tintContainer: dBg,
          tintForeground: dFg,
          onTap: onSendDirective,
        )
      else if (isTenantModuleEnabled(context, TenantModules.notifications))
        HnQuickTileItem(
          label: l10n.prinQuickNotifications,
          icon: Icons.notifications_active_rounded,
          imageAsset: HoaNangKitAssets.moduleNotifications,
          tintContainer: context.semantic.warningContainer,
          tintForeground: context.semantic.warning,
          onTap: onOpenNotifications,
        ),
    ];

    return HnQuickTileGrid(items: items);
  }
}
