import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';
import 'parent_hero_quick_pills.dart';
import 'parent_home_status_hero.dart';

export 'parent_home_quick_access.dart';

/// Thanh đầu trang ghim cố định của Phụ huynh (`50dp` chuẩn Facebook × Duolingo):
/// logo + tên trường Kindexa bên trái, chuông thông báo và menu tài khoản gọn bên phải.
class ParentHomeTopBar extends StatelessWidget {
  const ParentHomeTopBar({
    super.key,
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onNavigate,
    required this.onSwitchTab,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canNotifications = isTenantModuleEnabled(context, TenantModules.notifications);
    final bellLabel = unreadCount > 0
        ? '${l10n.parentHomeNotificationsTooltip}, ${l10n.parentHomeUnreadCount(unreadCount)}'
        : l10n.parentHomeNotificationsTooltip;

    return HnManagementTopBar(
      title: l10n.authBrandShort,
      actions: [
        if (canNotifications)
          LucianBellButton(
            unreadCount: unreadCount,
            tooltip: l10n.parentHomeNotificationsTooltip,
            semanticLabel: bellLabel,
            onTap: onNotificationsTap,
          ),
        _AccountMenuTrigger(
          name: parentName.isNotEmpty ? parentName : l10n.settingsRoleParent,
          subtitle: schoolName,
          onOpenMenu: () {
            final canStudents = readTenantModuleEnabled(context, TenantModules.students);
            final canChat = readTenantModuleEnabled(context, TenantModules.chat);
            showLucianAccountMenu(
              context,
              name: parentName.isNotEmpty ? parentName : l10n.settingsRoleParent,
              subtitle: schoolName,
              items: [
                LucianAccountMenuItem(
                  label: l10n.settingsPersonalProfile,
                  icon: Icons.account_circle_outlined,
                  onTap: () => onNavigate(AppPaths.personalProfile),
                ),
                if (canStudents)
                  LucianAccountMenuItem(
                    label: l10n.settingsChildProfile,
                    icon: Icons.child_care_outlined,
                    onTap: () => onNavigate('/parent/profile'),
                  ),
                if (canChat)
                  LucianAccountMenuItem(
                    label: l10n.parentHomeChatTooltip,
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: () => onSwitchTab(AppPaths.parentMessages),
                  ),
                LucianAccountMenuItem(
                  label: l10n.navAccount,
                  icon: Icons.settings_outlined,
                  dividerBefore: true,
                  onTap: () => onSwitchTab(AppPaths.parentAccount),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Đầu trang chủ phụ huynh chuẩn bố cục quản lý **Kindexa (P-02)**:
/// thẻ ngữ cảnh bé gọn (`[Avatar] [Tên bé • Lớp • Trường]` + nút `[Đổi bé]` độc lập),
/// thẻ trạng thái đến trường / bàn giao (`HnStatusHeroCard`) và 2 nút thao tác nhanh.
class ParentHomeStoryHero extends StatelessWidget {
  const ParentHomeStoryHero({
    super.key,
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onNavigate,
    required this.onSwitchTab,
    this.attendance,
    this.todayPickup,
    this.showAttendance = true,
    this.showPickup = false,
    this.showTopBar = true,
    this.onAttendanceTap,
    this.onRetryAttendance,
    this.onRetryPickup,
    this.clock,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSwitchTab;
  final HomeSectionState<TodayAttendance>? attendance;
  final HomeSectionState<TodayPickupStatus>? todayPickup;
  final bool showAttendance;
  final bool showPickup;
  final bool showTopBar;
  final VoidCallback? onAttendanceTap;
  final VoidCallback? onRetryAttendance;
  final VoidCallback? onRetryPickup;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTopBar)
          ParentHomeTopBar(
            parentName: parentName,
            schoolName: schoolName,
            unreadCount: unreadCount,
            onNotificationsTap: onNotificationsTap,
            onNavigate: onNavigate,
            onSwitchTab: onSwitchTab,
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs + 2, gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ChildContextCard(schoolName: schoolName, onOpenProfile: () => onNavigate('/parent/profile')),
              if (showAttendance) ...[
                const SizedBox(height: AppSpacing.xs + 2),
                HnStaggerReveal(
                  index: 0,
                  slideY: 10,
                  child: ParentTodayStatusHero(
                    attendance: attendance,
                    todayPickup: todayPickup,
                    showPickup: showPickup,
                    onTap: onAttendanceTap ?? () => onNavigate('/parent/attendance'),
                    onRetry: onRetryAttendance,
                    onRetryPickup: onRetryPickup,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xs + 2),
              ParentHeroQuickPills(onNavigate: onNavigate, onSwitchTab: onSwitchTab),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountMenuTrigger extends StatelessWidget {
  const _AccountMenuTrigger({required this.name, required this.subtitle, required this.onOpenMenu});

  final String name;
  final String subtitle;
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    return Semantics(
      button: true,
      label: context.l10n.navAccount,
      child: AppPressScale(
        onTap: onOpenMenu,
        pressedScale: 0.92,
        child: InkResponse(
          onTap: onOpenMenu,
          radius: 24,
          child: SizedBox(
            width: AppSizes.minTouch,
            height: AppSizes.minTouch,
            child: Center(
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: tactile.outlineSubtle, width: 1.5),
                ),
                child: ClipOval(child: AppAvatar(name: name, size: 34)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChildContextCard extends StatelessWidget {
  const _ChildContextCard({required this.schoolName, required this.onOpenProfile});

  final String schoolName;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canOpenProfile = isTenantModuleEnabled(context, TenantModules.students);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
      builder: (context, state) {
        final child = state.selected;
        if (child == null) return const SizedBox.shrink();

        final metaParts = <String>[
          if (child.className.trim().isNotEmpty) child.className.trim(),
          if (schoolName.trim().isNotEmpty) schoolName.trim(),
        ];
        final subtitle = metaParts.join(' • ');
        final profileSemantic = canOpenProfile ? '${child.fullName}, ${l10n.ptUpOpenChildProfile}' : child.fullName;

        final profileButton = Semantics(
          button: canOpenProfile,
          label: profileSemantic,
          child: InkWell(
            key: const ValueKey('parent_child_profile_tap'),
            onTap: canOpenProfile ? onOpenProfile : null,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: 6),
                child: Row(
                  children: [
                    AppAvatar(name: child.fullName, photoUrl: child.avatarUrl, size: 38),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppReadableText(
                            child.fullName,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            preferSingleLine: true,
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            AppReadableText(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                              preferSingleLine: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (canOpenProfile && !state.hasMultiple) ...[
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );

        if (!state.hasMultiple) {
          return Material(color: Colors.transparent, child: profileButton);
        }

        final switchButton = Semantics(
          button: true,
          label: l10n.studentsSwitchChild,
          child: Material(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: const ValueKey('parent_switch_child_button'),
              onTap: () => showChildPicker(context),
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.swap_horiz_rounded, size: 18, color: scheme.onPrimaryContainer),
                      const SizedBox(width: AppSpacing.xxs),
                      Flexible(
                        child: AppReadableText(
                          l10n.studentsSwitchChild,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                          preferSingleLine: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        return Material(
          color: Colors.transparent,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stackButtons = constraints.maxWidth < 305 || textScale >= 1.55;
              if (stackButtons) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    profileButton,
                    const SizedBox(height: AppSpacing.xxs),
                    switchButton,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: profileButton),
                  const SizedBox(width: AppSpacing.xs),
                  switchButton,
                ],
              );
            },
          ),
        );
      },
    );
  }
}
