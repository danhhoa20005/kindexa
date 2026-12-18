import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../domain/entities/principal_report_entities.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Báo cáo An ninh cổng & Nhật ký kiểm toán nhân sự (chỉ Hiệu trưởng) dùng **Lucian #044**.
class ReportsSecurityAuditSection extends StatelessWidget {
  const ReportsSecurityAuditSection({super.key, this.guardReport, required this.hrAudit});

  final GuardSummaryReport? guardReport;
  final List<HrAuditEntry> hrAudit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinGateSecurityReportHeader, topPadding: AppSpacing.xs),
        if (guardReport == null)
          PrincipalEmptyQueueCard(message: l10n.prinEmptyGateSecurityReport)
        else
          PrincipalKpiGrid(
            items: [
              PrincipalKpiData(
                label: l10n.prinKpiGateCrossings,
                value: l10n.prinGateInOutValue(guardReport!.arrivals, guardReport!.departures),
                icon: Icons.door_front_door_rounded,
                tone: StatusTone.primary,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiPickupHandovers,
                value: '${guardReport!.pickups}',
                subtitle: l10n.prinOtpPickupsSub(guardReport!.otpPickups),
                icon: Icons.verified_user_outlined,
                tone: StatusTone.info,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiVisitorsDeliveries,
                value: l10n.prinVisitorsDeliveriesVal(guardReport!.visitors, guardReport!.deliveries),
                subtitle: l10n.prinShiftHandoversSub(guardReport!.handovers),
                icon: Icons.local_shipping_outlined,
                tone: StatusTone.neutral,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiSecurityIncidents,
                value: '${guardReport!.incidents}',
                subtitle: l10n.prinEmergencyCountSub(guardReport!.emergencyIncidents),
                icon: Icons.warning_amber_rounded,
                tone: guardReport!.incidents > 0 ? StatusTone.danger : StatusTone.success,
              ),
            ],
          ),
        AppSectionHeader(title: l10n.prinHrAuditLogHeader(hrAudit.length), topPadding: AppSpacing.md),
        if (hrAudit.isEmpty)
          PrincipalEmptyQueueCard(message: l10n.prinEmptyHrAuditLog)
        else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final entry in hrAudit.take(15))
                LucianAccordionItem(
                  title: PrincipalApprovalLabels.auditAction(entry.action),
                  subtitle:
                      '${entry.actorName} (${PrincipalApprovalLabels.roleLabel(entry.actorRole)})'
                      '${entry.occurredAt != null ? ' · ${Formatters.dateTime(entry.occurredAt)}' : ''}',
                  trailingBadge: AppStatusChip(
                    label: PrincipalApprovalLabels.auditCategory(entry.category),
                    tone: StatusTone.neutral,
                    dense: true,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrincipalKeyValueRow(
                        label: l10n.prinFieldAuditSource,
                        value: PrincipalApprovalLabels.auditSource(entry.source),
                      ),
                      if (entry.reason.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(entry.reason, style: theme.textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
