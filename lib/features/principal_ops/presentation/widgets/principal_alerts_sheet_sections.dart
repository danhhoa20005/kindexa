import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_approval_labels.dart';

/// Các khối danh mục cảnh báo con cho sheet Cảnh báo điều hành (`PR06`).
class AlertsSecurityBlock extends StatelessWidget {
  const AlertsSecurityBlock({super.key, required this.incidents, required this.onTapIncident});

  final List<SecurityIncidentItem> incidents;
  final ValueChanged<SecurityIncidentItem> onTapIncident;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinAlertsSecHeader(incidents.length), topPadding: AppSpacing.xs),
        HnGroupedCard(
          children: [
            for (final inc in incidents)
              HnGroupedRow(
                title: '${inc.location} · ${PrincipalApprovalLabels.securityIncidentCategory(inc.category)}',
                subtitle: '${inc.description} (${inc.reportedByName})',
                icon: Icons.shield_outlined,
                tintContainer: inc.severity == 'emergency' ? dBg : wBg,
                tintForeground: inc.severity == 'emergency' ? dFg : wFg,
                trailing: AppStatusChip(
                  label: inc.severity == 'emergency' ? l10n.prinPriorityUrgent : l10n.prinStatusOpenShort,
                  tone: inc.severity == 'emergency' ? StatusTone.danger : StatusTone.warning,
                  dense: true,
                ),
                showChevron: true,
                onTap: () => onTapIncident(inc),
              ),
          ],
        ),
      ],
    );
  }
}

class AlertsHrBlock extends StatelessWidget {
  const AlertsHrBlock({super.key, required this.shortages, required this.duties, this.onOpenHr});

  final List<TeacherShortageAlert> shortages;
  final List<UncoveredDutyAlert> duties;
  final VoidCallback? onOpenHr;

  @override
  Widget build(BuildContext context) {
    if (shortages.isEmpty && duties.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinAlertsHrHeader(shortages.length + duties.length), topPadding: AppSpacing.sm),
        HnGroupedCard(
          children: [
            for (final s in shortages)
              HnGroupedRow(
                title: l10n.prinAlertShortageTitle(s.className),
                subtitle: l10n.prinAlertShortageSubtitle(s.presentTeachers, s.requiredTeachers, s.missingTeachers),
                icon: Icons.person_off_outlined,
                tintContainer: dBg,
                tintForeground: dFg,
                showChevron: onOpenHr != null,
                onTap: onOpenHr,
              ),
            for (final d in duties)
              HnGroupedRow(
                title: l10n.prinAlertUncoveredShiftTitle(d.shiftType),
                subtitle: '${d.employeeName} · ${d.time}',
                icon: Icons.schedule_rounded,
                tintContainer: wBg,
                tintForeground: wFg,
                showChevron: onOpenHr != null,
                onTap: onOpenHr,
              ),
          ],
        ),
      ],
    );
  }
}

class AlertsKitchenBlock extends StatelessWidget {
  const AlertsKitchenBlock({
    super.key,
    required this.alerts,
    required this.showCritical,
    required this.showWarning,
    this.onOpenKitchen,
  });

  final PrincipalAlerts alerts;
  final bool showCritical;
  final bool showWarning;
  final VoidCallback? onOpenKitchen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final rows = <Widget>[
      if (showCritical) ...[
        for (final h in alerts.heldInspections)
          HnGroupedRow(
            title: l10n.prinAlertHeldInspectionTitle(PrincipalApprovalLabels.mealType(h.mealType)),
            subtitle: l10n.prinDateAndInspector(Formatters.dateKeyDisplay(h.mealDateKey), h.inspectorName),
            icon: Icons.gpp_bad_outlined,
            tintContainer: dBg,
            tintForeground: dFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
        for (final w in alerts.menuWarnings)
          HnGroupedRow(
            title: l10n.prinAlertAllergyTitle(w.studentName),
            subtitle: l10n.prinAlertAllergyDish(
              w.dishName,
              w.allergenMatched.isNotEmpty ? w.allergenMatched : w.diseaseMatched,
            ),
            icon: Icons.warning_amber_rounded,
            tintContainer: dBg,
            tintForeground: dFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
      ],
      if (showWarning) ...[
        for (final d in alerts.mealDiscrepancies)
          HnGroupedRow(
            title: l10n.prinAlertDiscrepancyTitle(d.className),
            subtitle: d.message,
            icon: Icons.restaurant_outlined,
            tintContainer: wBg,
            tintForeground: wFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
        for (final item in alerts.nearExpiryItems)
          HnGroupedRow(
            title: l10n.prinAlertNearExpiryTitle(item.ingredientName),
            subtitle: l10n.prinQtyUnitExpColon(item.quantity, item.unit, Formatters.date(item.expiryDate)),
            icon: Icons.inventory_2_outlined,
            tintContainer: wBg,
            tintForeground: wFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
        for (final req in alerts.pendingKitchenRequests)
          HnGroupedRow(
            title: l10n.prinAlertPendingKitchenReqTitle(req.title),
            subtitle: PrincipalApprovalLabels.kitchenRequestType(req.requestType),
            icon: Icons.soup_kitchen_outlined,
            tintContainer: wBg,
            tintForeground: wFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
      ],
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinAlertsKitchenHeader(rows.length), topPadding: AppSpacing.sm),
        HnGroupedCard(children: rows),
      ],
    );
  }
}

class AlertsPickupBlock extends StatelessWidget {
  const AlertsPickupBlock({super.key, required this.classes, this.onOpenAttendance});

  final List<PickupClassAlert> classes;
  final VoidCallback? onOpenAttendance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinAlertsPickupHeader(classes.length), topPadding: AppSpacing.sm),
        HnGroupedCard(
          children: [
            for (final c in classes)
              HnGroupedRow(
                title: c.className,
                subtitle: l10n.prinPickupClassSummary(c.atSchool, c.pickedUp, c.absent),
                icon: Icons.family_restroom_rounded,
                tintContainer: iBg,
                tintForeground: iFg,
                trailing: AppStatusChip(label: l10n.prinCountChildren(c.atSchool), tone: StatusTone.info, dense: true),
                showChevron: onOpenAttendance != null,
                onTap: onOpenAttendance,
              ),
          ],
        ),
      ],
    );
  }
}

class AlertsOverdueBlock extends StatelessWidget {
  const AlertsOverdueBlock({super.key, required this.items, this.onOpenApprovals});

  final List<OverdueAlertItem> items;
  final VoidCallback? onOpenApprovals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinAlertsOverdueHeader(items.length), topPadding: AppSpacing.sm),
        HnGroupedCard(
          children: [
            for (final o in items)
              HnGroupedRow(
                title: PrincipalApprovalLabels.overdueHeadline(o),
                subtitle: o.dueDate != null
                    ? l10n.prinDueDateLabel(Formatters.date(o.dueDate))
                    : (o.createdAt != null ? l10n.prinCreatedDateLabel(Formatters.date(o.createdAt)) : null),
                icon: Icons.schedule_rounded,
                tintContainer: dBg,
                tintForeground: dFg,
                trailing: AppStatusChip(
                  label: l10n.prinOverdueDaysShort(o.daysOverdue),
                  tone: StatusTone.danger,
                  dense: true,
                ),
                showChevron: onOpenApprovals != null,
                onTap: onOpenApprovals,
              ),
          ],
        ),
        if (onOpenApprovals != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              label: l10n.prinOpenApprovalCenterBtn,
              icon: Icons.fact_check_outlined,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: onOpenApprovals,
            ),
          ),
        ],
      ],
    );
  }
}
