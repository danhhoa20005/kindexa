import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_alerts_sheet_sections.dart';
import 'principal_incident_detail_sheet.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet tổng hợp Cảnh báo điều hành ưu tiên (`PR06`) phân nhóm theo danh mục & mức độ.
Future<void> showPrincipalOperationalAlertsSheet(
  BuildContext context, {
  required bool isVicePrincipal,
  PrincipalAlerts? alerts,
  Failure? alertsFailure,
  VoidCallback? onRetry,
  VoidCallback? onOpenApprovals,
  VoidCallback? onOpenAttendance,
  VoidCallback? onOpenHr,
  VoidCallback? onOpenKitchen,
  VoidCallback? onIncidentMutated,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => PrincipalAlertsSheetContent(
      isVicePrincipal: isVicePrincipal,
      alerts: alerts,
      alertsFailure: alertsFailure,
      onRetry: onRetry,
      onOpenApprovals: onOpenApprovals,
      onOpenAttendance: onOpenAttendance,
      onOpenHr: onOpenHr,
      onOpenKitchen: onOpenKitchen,
      onIncidentMutated: onIncidentMutated,
    ),
  );
}

enum _AlertCategory { all, security, hr, kitchen, pickup, overdue }

enum _AlertSeverity { all, critical, warning }

/// Nội dung sheet Cảnh báo điều hành ưu tiên (`PR06`), tái sử dụng cho cả Home và Operations.
class PrincipalAlertsSheetContent extends StatefulWidget {
  const PrincipalAlertsSheetContent({
    super.key,
    required this.isVicePrincipal,
    this.alerts,
    this.alertsFailure,
    this.onRetry,
    this.onOpenApprovals,
    this.onOpenAttendance,
    this.onOpenHr,
    this.onOpenKitchen,
    this.onIncidentMutated,
  });

  final bool isVicePrincipal;
  final PrincipalAlerts? alerts;
  final Failure? alertsFailure;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenApprovals;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenHr;
  final VoidCallback? onOpenKitchen;
  final VoidCallback? onIncidentMutated;

  @override
  State<PrincipalAlertsSheetContent> createState() => _PrincipalAlertsSheetContentState();
}

class _PrincipalAlertsSheetContentState extends State<PrincipalAlertsSheetContent> {
  _AlertCategory _category = _AlertCategory.all;
  _AlertSeverity _severity = _AlertSeverity.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    final alerts = widget.alerts;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.prinAlertsSheetTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (alerts != null && alerts.date.isNotEmpty)
                        Text(
                          l10n.prinDateLabel(Formatters.dateKeyDisplay(alerts.date)),
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.alertsFailure != null) ...[
                    AppNoticeBanner(
                      tone: StatusTone.danger,
                      title: l10n.prinAlertsLoadError,
                      message: failureMessage(l10n, widget.alertsFailure!),
                      actionLabel: widget.onRetry != null ? l10n.commonRetry : null,
                      onAction: widget.onRetry == null
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              widget.onRetry!();
                            },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (alerts == null && widget.alertsFailure == null)
                    PrincipalEmptyQueueCard(message: l10n.prinAlertsEmptyToday)
                  else if (alerts != null) ...[
                    _buildFilters(l10n),
                    const SizedBox(height: AppSpacing.sm),
                    ..._buildSections(l10n, alerts),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(AppLocalizations l10n) {
    final cats = [
      (_AlertCategory.all, l10n.prinFilterAll),
      (_AlertCategory.security, l10n.prinOpsTabSecurity),
      (_AlertCategory.hr, l10n.prinTabHr),
      (_AlertCategory.kitchen, l10n.prinFilterKitchen),
      (_AlertCategory.pickup, l10n.prinFilterPickup),
      (_AlertCategory.overdue, l10n.prinFilterOverdue),
    ];
    final sevs = [
      (_AlertSeverity.all, l10n.prinFilterAllLevels),
      (_AlertSeverity.critical, l10n.prinPriorityUrgent),
      (_AlertSeverity.warning, l10n.prinTileAlerts),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            for (final (cat, label) in cats)
              AppFilterChip(
                label: label,
                selected: _category == cat,
                onSelected: (_) => setState(() => _category = cat),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (sev, label) in sevs)
              AppFilterChip(
                label: label,
                selected: _severity == sev,
                onSelected: (_) => setState(() => _severity = sev),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildSections(AppLocalizations l10n, PrincipalAlerts alerts) {
    final widgets = <Widget>[];
    final showCritical = _severity == _AlertSeverity.all || _severity == _AlertSeverity.critical;
    final showWarning = _severity == _AlertSeverity.all || _severity == _AlertSeverity.warning;

    if (_category == _AlertCategory.all || _category == _AlertCategory.security) {
      final incidents = alerts.securityIncidents.where((inc) {
        final isCrit = inc.severity == 'emergency' || inc.severity == 'serious';
        return (isCrit && showCritical) || (!isCrit && showWarning);
      }).toList();
      if (incidents.isNotEmpty) {
        widgets.add(AlertsSecurityBlock(incidents: incidents, onTapIncident: _openIncident));
      }
    }

    if ((_category == _AlertCategory.all || _category == _AlertCategory.hr) &&
        (alerts.teacherShortages.isNotEmpty || alerts.uncoveredDuties.isNotEmpty)) {
      if (showCritical || showWarning) {
        widgets.add(
          AlertsHrBlock(
            shortages: showCritical ? alerts.teacherShortages : const [],
            duties: showWarning ? alerts.uncoveredDuties : const [],
            onOpenHr: _closeThen(widget.onOpenHr),
          ),
        );
      }
    }

    if (_category == _AlertCategory.all || _category == _AlertCategory.kitchen) {
      final hasKitchen =
          alerts.heldInspections.isNotEmpty ||
          alerts.mealDiscrepancies.isNotEmpty ||
          alerts.nearExpiryItems.isNotEmpty ||
          alerts.menuWarnings.isNotEmpty ||
          alerts.pendingKitchenRequests.isNotEmpty;
      if (hasKitchen) {
        widgets.add(
          AlertsKitchenBlock(
            alerts: alerts,
            showCritical: showCritical,
            showWarning: showWarning,
            onOpenKitchen: _closeThen(widget.onOpenKitchen),
          ),
        );
      }
    }

    if ((_category == _AlertCategory.all || _category == _AlertCategory.pickup) && showWarning) {
      final waiting = alerts.pickupClasses.where((c) => c.atSchool > 0).toList();
      if (waiting.isNotEmpty) {
        widgets.add(AlertsPickupBlock(classes: waiting, onOpenAttendance: _closeThen(widget.onOpenAttendance)));
      }
    }

    if (_category == _AlertCategory.all || _category == _AlertCategory.overdue) {
      final overdue = alerts.overdueItems.where((o) {
        if (widget.isVicePrincipal && (o.type == 'payroll' || o.type == 'refund' || o.type == 'expense')) {
          return false;
        }
        final isCrit = o.daysOverdue >= 5;
        return (isCrit && showCritical) || (!isCrit && showWarning);
      }).toList();
      if (overdue.isNotEmpty) {
        widgets.add(AlertsOverdueBlock(items: overdue, onOpenApprovals: _closeThen(widget.onOpenApprovals)));
      }
    }

    if (widgets.isEmpty) {
      return [
        if (_category != _AlertCategory.all || _severity != _AlertSeverity.all)
          AppFilterEmptyState(
            title: l10n.prinNoMatchingAlertsTitle,
            message: l10n.prinNoMatchingAlertsMsg,
            clearLabel: l10n.prinClearFilters,
            onClearFilter: () => setState(() {
              _category = _AlertCategory.all;
              _severity = _AlertSeverity.all;
            }),
          )
        else
          PrincipalEmptyQueueCard(message: l10n.prinNoAlertsToHandle),
      ];
    }
    return widgets;
  }

  VoidCallback? _closeThen(VoidCallback? action) {
    if (action == null) return null;
    return () {
      Navigator.of(context).pop();
      action();
    };
  }

  Future<void> _openIncident(SecurityIncidentItem incident) async {
    final mutated = await showPrincipalIncidentDetailSheet(context, incident: incident);
    if (mutated) widget.onIncidentMutated?.call();
  }
}
