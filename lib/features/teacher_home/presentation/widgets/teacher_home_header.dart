import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../core/widgets/lucian_account_popup.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../teacher_home_routes.dart';
import 'teacher_home_sections.dart';

export 'teacher_home_quick_actions.dart';

/// Thanh đầu trang ghim cố định của Giáo viên (`50dp` chuẩn Facebook × Duolingo):
/// logo Kindexa bên trái, chuông thông báo và menu tài khoản gọn bên phải.
class TeacherHomeTopBar extends StatelessWidget {
  const TeacherHomeTopBar({super.key, required this.unreadCount});

  final int unreadCount;

  void _openAccountMenu(BuildContext context, {required String teacherName, required String tenantName}) {
    final l10n = context.l10n;
    final canChat = readTenantModuleEnabled(context, TenantModules.chat);
    final canTimekeeping = readTenantModuleEnabled(context, TenantModules.timekeeping);
    showLucianAccountMenu(
      context,
      name: teacherName.isEmpty ? l10n.teacherHomeTitle : teacherName,
      subtitle: tenantName.isEmpty ? l10n.teacherHomeRoleLabel : tenantName,
      items: [
        LucianAccountMenuItem(
          label: l10n.settingsPersonalProfile,
          icon: Icons.badge_outlined,
          onTap: () => pushFromTeacherHome(context, AppPaths.personalProfile),
        ),
        if (canChat)
          LucianAccountMenuItem(
            label: l10n.navMessages,
            icon: Icons.chat_bubble_outline_rounded,
            onTap: () => context.go(TeacherHomePaths.messagesTab),
          ),
        if (canTimekeeping)
          LucianAccountMenuItem(
            label: l10n.teacherHomeQuickTimekeeping,
            icon: Icons.fingerprint_rounded,
            onTap: () => pushFromTeacherHome(context, TeacherHomePaths.timekeeping),
          ),
        LucianAccountMenuItem(
          label: l10n.navAccount,
          icon: Icons.manage_accounts_outlined,
          dividerBefore: true,
          onTap: () => context.go(AppPaths.teacherAccount),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final teacherName = context.select<AuthBloc, String>((b) => b.state.session?.user.displayName ?? '');
    final tenantName = context.select<AuthBloc, String>((b) => b.state.session?.tenant.name ?? '');
    final canNotifications = isTenantModuleEnabled(context, TenantModules.notifications);
    final bellLabel = unreadCount > 0
        ? l10n.teacherHomeNotificationsUnread(unreadCount)
        : l10n.teacherHomeNotificationsTooltip;

    return HnManagementTopBar(
      title: l10n.authBrandShort,
      actions: [
        if (canNotifications)
          LucianBellButton(
            unreadCount: unreadCount,
            tooltip: l10n.teacherHomeNotificationsTooltip,
            semanticLabel: bellLabel,
            onTap: () => pushFromTeacherHome(context, TeacherHomePaths.notifications),
          ),
        _AccountMenuButton(
          teacherName: teacherName,
          tooltip: l10n.navAccount,
          onTap: () => _openAccountMenu(context, teacherName: teacherName, tenantName: tenantName),
        ),
      ],
    );
  }
}

/// Đầu trang Hôm nay giáo viên rút gọn (`T-03`): bỏ lời dẫn dài, hiển thị gọn lời chào
/// và thẻ ngữ cảnh `[Lớp đang chọn • Sĩ số • Ngày]`.
class TeacherHomeHeader extends StatelessWidget {
  const TeacherHomeHeader({super.key, required this.unreadCount, this.lastUpdated, this.now, this.showTopBar = true});

  final int unreadCount;
  final DateTime? lastUpdated;
  final DateTime? now;
  final bool showTopBar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final current = now ?? SchoolTime.now();
    final teacherName = context.select<AuthBloc, String>((b) => b.state.session?.user.displayName ?? '');
    final greeting = _greetingForHour(context, current.hour);
    final dateText = Formatters.weekdayDate(current, locale);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final headingTitle = teacherName.isEmpty ? l10n.teacherHomeTitle : '$greeting, $teacherName';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTopBar) TeacherHomeTopBar(unreadCount: unreadCount),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xxs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(
                title: headingTitle,
                padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xxs),
              ),
              HnStaggerReveal(index: 0, slideY: 10, child: _TeacherClassContextCard(dateText: dateText)),
            ],
          ),
        ),
      ],
    );
  }

  String _greetingForHour(BuildContext context, int hour) {
    final l10n = context.l10n;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 18) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }
}

class _AccountMenuButton extends StatelessWidget {
  const _AccountMenuButton({required this.teacherName, required this.tooltip, required this.onTap});

  final String teacherName;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    return Semantics(
      button: true,
      label: tooltip,
      child: AppPressScale(
        onTap: onTap,
        pressedScale: 0.92,
        child: Tooltip(
          message: tooltip,
          child: InkResponse(
            onTap: onTap,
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
                  child: ClipOval(child: AppAvatar(name: teacherName, size: 34)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TeacherClassContextCard extends StatelessWidget {
  const _TeacherClassContextCard({required this.dateText});

  final String dateText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.classrooms != b.classrooms,
      builder: (context, state) {
        final selected = state.selected;
        if (selected == null) return const SizedBox.shrink();
        final subtitleParts = <String>[
          if (selected.studentCount > 0) l10n.teacherHomeTotalStudents(selected.studentCount),
          dateText,
        ];
        final subtitle = subtitleParts.join(' • ');

        return HnContextSelectorCard(
          leading: HnIconPod(
            asset: HoaNangKitAssets.moduleSchool,
            tintContainer: scheme.primaryContainer,
            tintForeground: scheme.onPrimaryContainer,
            size: 42,
            iconSize: 26,
            borderRadius: 13,
            elevated: false,
            fallbackIcon: Icons.groups_rounded,
          ),
          title: selected.name,
          subtitle: subtitle,
          semanticLabel: state.hasMultiple ? l10n.classroomsSwitchClass : '${selected.name} · $subtitle',
          onTap: state.hasMultiple ? () => showClassPicker(context) : null,
        );
      },
    );
  }
}
