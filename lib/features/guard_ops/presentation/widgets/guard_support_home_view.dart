import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import 'guard_emergency_banner.dart';
import 'guard_support_position_meta.dart';

/// Không gian tinh gọn dành riêng cho nhân viên hỗ trợ không trực cổng
/// (`nurse` / `cleaner` / `maintenance` / `driver` dùng chung vai trò `guard`).
///
/// Đồng bộ bố cục `StaffOperationalWorkspace.jsx`: huy hiệu chức danh cá nhân hóa,
/// biểu ngữ khẩn cấp chỉ đọc (**Lucian #072**), nhóm lối tắt nghiệp vụ (`HnGroupedCard`)
/// và checklist nhắc việc trong ngày (**Lucian #014**).
class GuardSupportHomeView extends StatefulWidget {
  const GuardSupportHomeView({
    super.key,
    required this.user,
    this.activeEmergency,
    this.emergencyFailure,
    this.onRefresh,
  });

  final AuthUser user;
  final GuardEmergencyMode? activeEmergency;
  final Failure? emergencyFailure;
  final Future<void> Function()? onRefresh;

  @override
  State<GuardSupportHomeView> createState() => _GuardSupportHomeViewState();
}

class _GuardSupportHomeViewState extends State<GuardSupportHomeView> {
  final Set<int> _doneIndices = <int>{};

  void _toggleReminder(int index) {
    setState(() {
      if (_doneIndices.contains(index)) {
        _doneIndices.remove(index);
      } else {
        _doneIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = widget.user;
    final meta = GuardSupportPositionMeta.fromPosition(user.position);
    final shortcuts = GuardSupportShortcut.defaults()
        .where((item) {
          if (item.requiredAnyOf != null) {
            return isAnyTenantModuleEnabled(context, item.requiredAnyOf!);
          }
          if (item.requiredModule != null) {
            return isTenantModuleEnabled(context, item.requiredModule!);
          }
          return true;
        })
        .toList(growable: false);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final hasEmergency = widget.activeEmergency?.isActive ?? false;

    final scrollBody = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(
                eyebrow: l10n.guardSupportEyebrow,
                title: l10n.guardSupportHomeTitle,
                subtitle: meta.subtitle,
              ),
              if (hasEmergency) ...[
                GuardEmergencyBanner(emergency: widget.activeEmergency!),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (widget.emergencyFailure != null) ...[
                LucianInlineAlert(
                  tone: LucianAlertTone.warning,
                  title: l10n.commonStaleData,
                  message: failureMessage(l10n, widget.emergencyFailure!),
                  action: widget.onRefresh == null
                      ? null
                      : AppButton(
                          label: l10n.commonRetry,
                          variant: AppButtonVariant.outlined,
                          expand: false,
                          onPressed: widget.onRefresh,
                        ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              HnStatusHeroCard(
                tone: HnHeroTone.mint,
                eyebrow: l10n.guardSupportHeroEyebrow,
                headline: l10n.guardSupportHelloHeadline(user.displayName),
                subtitle: [
                  if (user.employeeCode.isNotEmpty) l10n.guardSupportCodePrefix(user.employeeCode),
                  if (user.campus.isNotEmpty) user.campus,
                ].join(' · '),
                badge: AppStatusChip(label: meta.badgeLabel, tone: StatusTone.info, icon: meta.badgeIcon, dense: true),
              ),
              if (shortcuts.isNotEmpty) ...[
                AppSectionHeader(title: l10n.guardSupportDailyToolsSection, topPadding: AppSpacing.md),
                HnGroupedCard(children: [for (final item in shortcuts) _buildShortcutRow(context, item)]),
              ],
              AppSectionHeader(title: l10n.guardSupportDailyChecklistSection, topPadding: AppSpacing.md),
              LucianChecklistCard(
                title: meta.checklistTitle,
                subtitle: l10n.guardSupportChecklistSubtitle,
                allDoneSubtitle: l10n.guardSupportChecklistAllDone,
                items: [
                  for (var i = 0; i < meta.checklist.length; i++)
                    LucianChecklistItem(
                      id: 'support-$i',
                      title: meta.checklist[i],
                      completed: _doneIndices.contains(i),
                      onTap: () => _toggleReminder(i),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final notificationUnread = watchNotificationUnreadCount(context);
    return Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(
            actions: [
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                LucianBellButton(
                  unreadCount: notificationUnread,
                  tooltip: l10n.guardNotifications,
                  semanticLabel: l10n.guardNotifications,
                  onTap: () async {
                    await context.push(NotificationsPaths.forRole(UserRole.guard));
                    if (context.mounted) refreshUnreadBadges(context);
                  },
                ),
              const HnRoleAccountButton(role: UserRole.guard),
            ],
          ),
          Expanded(
            child: widget.onRefresh == null
                ? scrollBody
                : RefreshIndicator(onRefresh: widget.onRefresh!, child: scrollBody),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutRow(BuildContext context, GuardSupportShortcut item) {
    final (bg, fg) = AppStatusChip.toneColors(context, item.tone);
    return HnGroupedRow(
      title: item.title,
      subtitle: item.subtitle,
      imageAsset: item.asset,
      tintContainer: bg,
      tintForeground: fg,
      showChevron: true,
      onTap: () => context.push(item.route),
    );
  }
}
