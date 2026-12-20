import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../bloc/principal_dashboard_bloc.dart';
import 'principal_alerts_sheet.dart';
import 'principal_attendance_drilldown_sheet.dart';
import 'principal_finance_drilldown_sheet.dart';
import 'principal_hr_drilldown_sheet.dart';
import 'principal_kitchen_drilldown_sheet.dart';

/// Dải nút tra cứu chỉ đọc theo từng phân hệ điều hành trên tab Điều hành (`PR04`: `PR06`, `PR08`–`PR11`).
class OpsModuleDrilldownStrip extends StatelessWidget {
  const OpsModuleDrilldownStrip({
    super.key,
    required this.isVicePrincipal,
    this.onIncidentMutated,
    this.showHeader = true,
  });

  final bool isVicePrincipal;
  final VoidCallback? onIncidentMutated;
  final bool showHeader;

  Future<void> _openLiveAlerts(BuildContext context) async {
    final bloc = sl<PrincipalDashboardBloc>()..add(const PrincipalDashboardLoaded());
    await showAppBottomSheet<void>(
      context,
      builder: (_) => BlocProvider<PrincipalDashboardBloc>.value(
        value: bloc,
        child: _LiveAlertsLoaderBody(isVicePrincipal: isVicePrincipal, onIncidentMutated: onIncidentMutated),
      ),
    );
    await bloc.close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    final tiles = <HnQuickTileItem>[
      HnQuickTileItem(
        label: l10n.prinTileAlerts,
        icon: Icons.notifications_active_outlined,
        imageAsset: HoaNangKitAssets.moduleAllergyAlert,
        tintContainer: dBg,
        tintForeground: dFg,
        onTap: () => _openLiveAlerts(context),
      ),
      if (isTenantModuleEnabled(context, TenantModules.attendance))
        HnQuickTileItem(
          label: l10n.prinTileAttendance,
          icon: Icons.fact_check_outlined,
          imageAsset: HoaNangKitAssets.moduleAttendance,
          tintContainer: sBg,
          tintForeground: sFg,
          onTap: () => showPrincipalAttendanceDrilldownSheet(context),
        ),
      if (isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.timekeeping]))
        HnQuickTileItem(
          label: l10n.prinTabHr,
          icon: Icons.badge_outlined,
          imageAsset: HoaNangKitAssets.moduleProfile,
          tintContainer: iBg,
          tintForeground: iFg,
          onTap: () => showPrincipalHrDrilldownSheet(context, isVicePrincipal: isVicePrincipal),
        ),
      if (!isVicePrincipal && isTenantModuleEnabled(context, TenantModules.finance))
        HnQuickTileItem(
          label: l10n.prinTabFinance,
          icon: Icons.account_balance_wallet_outlined,
          imageAsset: HoaNangKitAssets.moduleFees,
          tintContainer: pBg,
          tintForeground: pFg,
          onTap: () => showPrincipalFinanceDrilldownSheet(context, isVicePrincipal: false),
        ),
      if (isTenantModuleEnabled(context, TenantModules.nutrition))
        HnQuickTileItem(
          label: l10n.prinTileKitchenStock,
          icon: Icons.restaurant_menu_rounded,
          imageAsset: HoaNangKitAssets.moduleMeal,
          tintContainer: wBg,
          tintForeground: wFg,
          onTap: () => showPrincipalKitchenDrilldownSheet(context),
        ),
    ];

    if (!showHeader) return HnQuickTileGrid(items: tiles);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinOpsDrilldownHeader, topPadding: AppSpacing.xs),
        HnQuickTileGrid(items: tiles),
      ],
    );
  }
}

class _LiveAlertsLoaderBody extends StatelessWidget {
  const _LiveAlertsLoaderBody({required this.isVicePrincipal, this.onIncidentMutated});

  final bool isVicePrincipal;
  final VoidCallback? onIncidentMutated;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return BlocBuilder<PrincipalDashboardBloc, PrincipalDashboardState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalDashboardBloc>();
        if (state.status == LoadStatus.loading || state.status == LoadStatus.initial) {
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight, minHeight: 240),
            child: AsyncContent(
              status: LoadStatus.loading,
              onRetry: () => bloc.add(const PrincipalDashboardLoaded()),
              builder: (_) => const SizedBox.shrink(),
            ),
          );
        }
        return PrincipalAlertsSheetContent(
          isVicePrincipal: isVicePrincipal,
          alerts: state.alerts,
          alertsFailure: state.alertsFailure ?? state.failure,
          onRetry: () => bloc.add(const PrincipalDashboardRefreshed()),
          onOpenApprovals: () => context.go(AppPaths.principalApprovals),
          onOpenAttendance: () => showPrincipalAttendanceDrilldownSheet(context, initialSummary: state.summary),
          onOpenHr: () => showPrincipalHrDrilldownSheet(context, date: state.summary?.today),
          onOpenKitchen: () => showPrincipalKitchenDrilldownSheet(context, initialSummary: state.summary),
          onIncidentMutated: () {
            bloc.add(const PrincipalDashboardRefreshed());
            onIncidentMutated?.call();
          },
        );
      },
    );
  }
}
