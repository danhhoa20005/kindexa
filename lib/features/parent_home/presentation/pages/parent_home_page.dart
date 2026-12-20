import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/home_widget_sync.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../bloc/parent_home_bloc.dart';
import '../widgets/parent_home_daily_sections.dart';
import '../widgets/parent_home_hero.dart';
import '../widgets/parent_home_info_sections.dart';
import '../widgets/parent_home_today_ribbon.dart';

/// Tab `/parent/home` (`P-01`..`P-03` — Management Layout Kindexa):
/// thanh đầu trang gọn -> thẻ ngữ cảnh bé + cơ sở -> hero trạng thái đến trường / đã đón về ->
/// lưu ý riêng & lưới chăm sóc cá nhân 2×2 + báo cáo lớp chung -> học phí đến hạn (nếu có) ->
/// thông báo lớp -> truy cập nhanh chọn lọc (6 mục) -> thực đơn hôm nay -> học phí thường.
class ParentHomePage extends StatelessWidget {
  const ParentHomePage({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final selected = context.read<ChildSelectorBloc>().state.selected;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<ParentHomeBloc>();
        if (selected != null) {
          bloc.add(ParentHomeStarted(studentId: selected.id, classroomId: selected.classroomId));
        }
        return bloc;
      },
      child: ParentHomeWidgetSyncListener(child: _ParentHomeView(clock: clock)),
    );
  }
}

class _ParentHomeView extends StatelessWidget {
  const _ParentHomeView({this.clock});

  final DateTime Function()? clock;

  Future<void> _refresh(BuildContext context) async {
    context.read<ChildSelectorBloc>().add(const ChildSelectorRefreshed());
    refreshUnreadBadges(context);
    final bloc = context.read<ParentHomeBloc>()..add(const ParentHomeRefreshed());
    await awaitBlocIdle(bloc, (s) => s.isRefreshing);
  }

  Future<void> _openNotifications(BuildContext context) async {
    await context.push<void>('/parent/notifications');
    if (!context.mounted) return;
    refreshUnreadBadges(context);
    context.read<ParentHomeBloc>().add(const ParentHomeRefreshed());
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select<AuthBloc, ({String parentName, String schoolName})>(
      (b) => (parentName: b.state.session?.user.displayName ?? '', schoolName: b.state.session?.tenant.name ?? ''),
    );
    final blocUnread = context.select<ParentHomeBloc, int>((b) => b.state.unreadCount);
    final unreadCount = watchNotificationUnreadCount(context, fallback: blocUnread);

    return Scaffold(
      body: Column(
        children: [
          ParentHomeTopBar(
            parentName: session.parentName,
            schoolName: session.schoolName,
            unreadCount: unreadCount,
            onNotificationsTap: () => _openNotifications(context),
            onNavigate: (path) => context.push(path),
            onSwitchTab: (path) => context.go(path),
          ),
          Expanded(
            child: ChildScope(
              onChanged: (child) => context.read<ParentHomeBloc>().add(
                ParentHomeChildChanged(studentId: child.id, classroomId: child.classroomId),
              ),
              builder: (context, _) => _DashboardBody(
                parentName: session.parentName,
                schoolName: session.schoolName,
                unreadCount: unreadCount,
                onNotificationsTap: () => _openNotifications(context),
                onRefresh: () => _refresh(context),
                clock: clock,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onRefresh,
    this.clock,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final Future<void> Function() onRefresh;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<ParentHomeBloc, ParentHomeState>(
      listenWhen: (a, b) => b.refreshFailure != null && a.refreshFailure != b.refreshFailure && !b.isRefreshing,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.refreshFailure!)))),
      builder: (context, state) {
        final bloc = context.read<ParentHomeBloc>();
        final showAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
        final showCare = isTenantModuleEnabled(context, TenantModules.dailyCare);
        final showPickup = isTenantModuleEnabled(context, TenantModules.pickups);
        final showFinance = isTenantModuleEnabled(context, TenantModules.finance);
        final hasTuitionDue = showFinance && (state.tuition.data?.hasDue ?? false);

        Widget padded(Widget child, {double top = 0, double bottom = 0}) =>
            Padding(padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom), child: child);

        Widget buildTuition() => TuitionHomeSection(
          section: state.tuition,
          onTap: () => context.push('/parent/tuition'),
          onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition)),
        );

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  ParentHomeStoryHero(
                    parentName: parentName,
                    schoolName: schoolName,
                    unreadCount: unreadCount,
                    attendance: state.attendance,
                    todayPickup: state.todayPickup,
                    showAttendance: showAttendance,
                    showPickup: showPickup,
                    showTopBar: false,
                    onAttendanceTap: () => context.push(AttendancePaths.parent),
                    onRetryAttendance: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.attendance)),
                    onRetryPickup: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.pickup)),
                    onNotificationsTap: onNotificationsTap,
                    onNavigate: (path) => context.push(path),
                    onSwitchTab: (path) => context.go(path),
                    clock: clock,
                  ),
                  if (hasTuitionDue) padded(HnStaggerReveal(index: 0, child: buildTuition()), top: AppSpacing.sm),
                  padded(
                    HnStaggerReveal(
                      index: 1,
                      child: ParentTodayRibbonSection(
                        attendance: state.attendance,
                        personalCare: state.personalCare,
                        classCare: state.classCare,
                        care: state.care,
                        showAttendance: showAttendance,
                        showCare: showCare,
                        showAttendanceBadge: false,
                        onSeeDetail: () =>
                            showCare ? context.go(AppPaths.parentCare) : context.push(AttendancePaths.parent),
                        onAttendanceTap: () => context.push(AttendancePaths.parent),
                        onCareTap: () => context.go(AppPaths.parentCare),
                        onHealthTap: isTenantModuleEnabled(context, TenantModules.students)
                            ? () => context.push('/parent/health')
                            : null,
                        onRetryAttendance: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.attendance)),
                        onRetryPersonalCare: () =>
                            bloc.add(const ParentHomeSectionRetried(ParentHomeSection.personalCare)),
                        onRetryClassCare: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.classCare)),
                        onRetryCare: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.care)),
                      ),
                    ),
                    top: hasTuitionDue ? AppSpacing.sm : 0,
                  ),
                  if (isTenantModuleEnabled(context, TenantModules.nutrition))
                    padded(
                      HnStaggerReveal(
                        index: 2,
                        child: MenuHomeSection(
                          section: state.menu,
                          onTap: () => context.push('/parent/menu'),
                          onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.menu)),
                        ),
                      ),
                      top: AppSpacing.sm,
                    ),
                  if (isAnyTenantModuleEnabled(context, TenantModules.announcementsAnyOf))
                    padded(
                      HnStaggerReveal(
                        index: 3,
                        child: AnnouncementsHomeSection(
                          section: state.announcements,
                          onTap: () => context.push('/parent/announcements'),
                          onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.announcements)),
                        ),
                      ),
                    ),
                  if (showFinance && !hasTuitionDue)
                    padded(HnStaggerReveal(index: 4, child: buildTuition()), top: AppSpacing.sm),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
