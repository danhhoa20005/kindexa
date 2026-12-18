import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../bloc/guard_dashboard_bloc.dart';

export 'guard_home_visitors_scans.dart';

/// Huy hiệu ca trực đang hoạt động và cơ sở công tác tại phần đầu **G01**.
class GuardShiftHeaderBadges extends StatelessWidget {
  const GuardShiftHeaderBadges({super.key, required this.state, this.user, this.now});

  final GuardDashboardState state;
  final AuthUser? user;
  final DateTime? now;

  String _activeShiftLabel(BuildContext context) {
    final l10n = context.l10n;
    final latest = state.latestHandover;
    if (latest != null) {
      return latest.isPending
          ? l10n.guardShiftPendingBadge(latest.shiftName.label)
          : l10n.guardShiftOnDutyBadge(latest.shiftName.label);
    }
    final hour = SchoolTime.now(now).hour;
    if (hour < 12) return l10n.guardShiftOnDutyBadge(PureL10n.pGuardShiftMorning());
    if (hour < 18) return l10n.guardShiftOnDutyBadge(PureL10n.pGuardShiftAfternoon());
    return l10n.guardShiftOnDutyBadge(PureL10n.pGuardShiftEvening());
  }

  @override
  Widget build(BuildContext context) {
    final campus = user?.campus.trim() ?? '';
    final hasPendingHandover = state.pendingHandoversCount > 0;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: [
        AppStatusChip(
          label: _activeShiftLabel(context),
          tone: hasPendingHandover ? StatusTone.warning : StatusTone.primary,
          icon: Icons.schedule_rounded,
          dense: true,
        ),
        if (campus.isNotEmpty)
          AppStatusChip(label: campus, tone: StatusTone.info, icon: Icons.location_on_outlined, dense: true),
      ],
    );
  }
}

/// Cụm thao tác 1 chạm ưu tiên ngay đầu trang trực cổng (JTBD: G10 tra cứu nhanh & G09 báo cáo sự cố).
///
/// SECURITY: Tuyệt đối KHÔNG có nút xác nhận bàn giao trực tiếp từ G01 Home.
class GuardPrimaryActionsBar extends StatelessWidget {
  const GuardPrimaryActionsBar({super.key, this.onQuickSearch, this.onReportIncident});

  final VoidCallback? onQuickSearch;
  final VoidCallback? onReportIncident;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canGate = isAnyTenantModuleEnabled(context, const [TenantModules.guard, TenantModules.pickups]);
    final canSafety = isTenantModuleEnabled(context, TenantModules.guard);
    if (!canGate && !canSafety) return const SizedBox.shrink();

    final lookupBtn = AppButton(
      label: l10n.guardQuickSearchBtn,
      icon: Icons.person_search_rounded,
      variant: AppButtonVariant.primary,
      onPressed: onQuickSearch ?? () => context.go(AppPaths.guardGate),
    );
    final incidentBtn = AppButton(
      label: l10n.guardReportIncidentBtn,
      icon: Icons.report_problem_outlined,
      variant: AppButtonVariant.outlined,
      onPressed: onReportIncident ?? () => context.go(AppPaths.guardSafety),
    );

    if (canGate && !canSafety) return lookupBtn;
    if (!canGate && canSafety) return incidentBtn;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < 310 || MediaQuery.textScalerOf(context).scale(1) >= 1.5;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              lookupBtn,
              const SizedBox(height: AppSpacing.xs),
              incidentBtn,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: lookupBtn),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: incidentBtn),
          ],
        );
      },
    );
  }
}

/// Khối tổng quan an ninh cổng (`HnStatusHeroCard` + 2 dải `HnStatStrip`: đón trẻ/xác minh **G11** & vận hành cổng).
class GuardKpiGrid extends StatelessWidget {
  const GuardKpiGrid({super.key, required this.state, this.onOpenVerificationQueue});

  final GuardDashboardState state;
  final VoidCallback? onOpenVerificationQueue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final heroTitleColor = isDark ? AppPalette.darkOnBrandContainer : AppPalette.onBrandContainer;
    final hasEmergency = state.activeEmergency?.isActive ?? false;
    final needsAttention =
        state.summary == null ||
        state.emergencyFailure != null ||
        state.failure != null ||
        state.openIncidentsCount > 0 ||
        state.verificationQueueCount > 0;
    final (tone, label, badgeTone) = switch ((hasEmergency, needsAttention)) {
      (true, _) => (HnHeroTone.danger, l10n.guardSeverityEmergency, StatusTone.danger),
      (_, true) => (HnHeroTone.warm, l10n.guardHeroBadgeAttention, StatusTone.warning),
      _ => (HnHeroTone.mint, l10n.guardHeroBadgeStable, StatusTone.success),
    };
    final headlineText = l10n.guardHeroHeadlineVisitors(state.visitorsInsideCount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatusHeroCard(
          tone: tone,
          eyebrow: l10n.guardHeroEyebrow,
          headline: headlineText,
          headlineWidget: LucianRollingMetric(
            value: headlineText,
            maxLines: 3,
            style: theme.textTheme.titleLarge?.copyWith(
              color: hasEmergency
                  ? sem.danger
                  : needsAttention
                  ? sem.warning
                  : heroTitleColor,
            ),
          ),
          subtitle: l10n.guardHeroSubtitle(
            state.waitingPickupsCount,
            state.verificationQueueCount,
            state.openIncidentsCount,
            state.pendingHandoversCount,
          ),
          badge: AppStatusChip(label: label, tone: badgeTone, dense: true),
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.guardKpiWaitingPickup,
              value: '${state.waitingPickupsCount}',
              accentColor: state.waitingPickupsCount > 0 ? sem.info : theme.colorScheme.onSurface,
              onTap: () => context.go(AppPaths.guardGate),
            ),
            HnStatItem(
              label: l10n.guardKpiNeedsVerification,
              value: '${state.verificationQueueCount}',
              accentColor: state.verificationQueueCount > 0 ? sem.warning : sem.success,
              onTap: onOpenVerificationQueue,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.guardKpiVisitorsInside,
              value: '${state.visitorsInsideCount}',
              accentColor: state.visitorsInsideCount > 0 ? sem.info : theme.colorScheme.onSurface,
              onTap: () => context.go(AppPaths.guardLogs),
            ),
            HnStatItem(
              label: l10n.guardKpiOpenIncidents,
              value: '${state.openIncidentsCount}',
              accentColor: state.openIncidentsCount > 0 ? sem.danger : sem.success,
              onTap: () => context.go(AppPaths.guardSafety),
            ),
            HnStatItem(
              label: l10n.guardKpiDeliveries,
              value: '${state.todayDeliveriesCount}',
              accentColor: state.insideDeliveriesCount > 0 ? sem.warning : theme.colorScheme.primary,
              onTap: () => context.go(AppPaths.guardLogs),
            ),
          ],
        ),
      ],
    );
  }
}

/// Thẻ checklist trực ca & kiểm tra cổng chuẩn **Lucian #014** có thể tích tương tác ngay trong ca.
class GuardShiftChecklistCard extends StatefulWidget {
  const GuardShiftChecklistCard({super.key, required this.state});

  final GuardDashboardState state;

  @override
  State<GuardShiftChecklistCard> createState() => _GuardShiftChecklistCardState();
}

class _GuardShiftChecklistCardState extends State<GuardShiftChecklistCard> {
  final Set<String> _checked = <String>{};

  void _toggle(String id) {
    setState(() {
      if (_checked.contains(id)) {
        _checked.remove(id);
      } else {
        _checked.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final gateScanActive = widget.state.liveEvents.isNotEmpty || _checked.contains('gate-device');
    final handoverClear = widget.state.pendingHandoversCount == 0 || _checked.contains('handover');
    final perimeterOk = _checked.contains('perimeter');

    return LucianChecklistCard(
      title: l10n.guardChecklistTitle,
      subtitle: l10n.guardChecklistSubtitle,
      allDoneSubtitle: l10n.guardChecklistAllDone,
      items: [
        LucianChecklistItem(
          id: 'perimeter',
          title: l10n.guardChecklistPerimeterTitle,
          subtitle: l10n.guardChecklistPerimeterSub,
          completed: perimeterOk,
          tag: l10n.guardChecklistPerimeterTag,
          tagColor: sem.info,
          onTap: () => _toggle('perimeter'),
        ),
        LucianChecklistItem(
          id: 'gate-device',
          title: l10n.guardChecklistDeviceTitle,
          subtitle: widget.state.liveEvents.isNotEmpty
              ? l10n.guardChecklistDeviceActiveSub(widget.state.liveEvents.length)
              : l10n.guardChecklistDeviceIdleSub,
          completed: gateScanActive,
          tag: l10n.guardChecklistDeviceTag,
          tagColor: sem.warning,
          onTap: widget.state.liveEvents.isNotEmpty ? null : () => _toggle('gate-device'),
        ),
        LucianChecklistItem(
          id: 'handover',
          title: l10n.guardChecklistHandoverTitle,
          subtitle: widget.state.pendingHandoversCount > 0
              ? l10n.guardChecklistHandoverPendingSub(widget.state.pendingHandoversCount)
              : l10n.guardChecklistHandoverClearSub,
          completed: handoverClear,
          tag: l10n.guardChecklistHandoverTag,
          tagColor: sem.success,
          onTap: widget.state.pendingHandoversCount == 0 ? null : () => _toggle('handover'),
        ),
      ],
    );
  }
}
