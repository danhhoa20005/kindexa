import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/accounting_period.dart';
import 'accountant_alerts_sheet.dart';
import 'accountant_pending_tx_sheet.dart';
import 'accountant_quick_report_sheet.dart';

/// Khối điều hành nhanh tinh gọn cho màn hình Tổng quan Kế toán (`AC01`):
/// chỉ giữ các sheet đối soát chuyên biệt 1 chạm, loại bỏ lưới điều hướng trùng thanh tab đáy.
class AccountantHomeQuickSections extends StatelessWidget {
  const AccountantHomeQuickSections({super.key, required this.month});

  final AccountingMonth month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    final drilldownRows = <Widget>[
      HnGroupedRow(
        title: l10n.acctPendingTxTitle,
        subtitle: l10n.acctPendingTxSubtitle,
        icon: Icons.pending_actions_rounded,
        imageAsset: HoaNangKitAssets.moduleFees,
        tintContainer: wBg,
        tintForeground: wFg,
        showChevron: true,
        onTap: () => showAccountantPendingTransactionsSheet(context, month: month),
      ),
      HnGroupedRow(
        title: l10n.acctAlertsTitle,
        subtitle: l10n.acctAlertsSubtitle,
        icon: Icons.warning_amber_rounded,
        imageAsset: HoaNangKitAssets.moduleAllergyAlert,
        tintContainer: dBg,
        tintForeground: dFg,
        showChevron: true,
        onTap: () => showAccountantFinancialAlertsSheet(context, month: month),
      ),
      HnGroupedRow(
        title: l10n.acctQuickReportTitle,
        subtitle: l10n.acctQuickReportSubtitle,
        icon: Icons.bar_chart_rounded,
        imageAsset: HoaNangKitAssets.moduleAnalytics,
        tintContainer: iBg,
        tintForeground: iFg,
        showChevron: true,
        onTap: () => showAccountantQuickReportSheet(context, month: month),
      ),
      HnGroupedRow(
        title: l10n.acctStudentTuitionLookupTitle,
        subtitle: l10n.acctStudentTuitionLookupSubtitle,
        icon: Icons.person_search_outlined,
        imageAsset: HoaNangKitAssets.moduleProfile,
        tintContainer: sBg,
        tintForeground: sFg,
        showChevron: true,
        onTap: () => context.go(AppPaths.accountantTuition),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.acctSectionControlQuick, topPadding: AppSpacing.sm),
        HnGroupedCard(children: drilldownRows),
      ],
    );
  }
}
