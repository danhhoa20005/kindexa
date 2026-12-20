import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/home_widget_sync.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../classrooms/domain/entities/classroom.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';
import '../widgets/teacher_home_alert_sections.dart';
import '../widgets/teacher_home_header.dart';
import '../widgets/teacher_home_sections.dart';
import '../widgets/teacher_today_bento_grid.dart';

Classroom? _readSelectedClassroom(BuildContext context) {
  try {
    return context.read<ClassSelectorBloc>().state.selected;
  } on ProviderNotFoundException {
    return null;
  }
}

/// Tab `/teacher/home` — màn hình Hôm nay giáo viên theo công việc thực tế (`T-01`, `T-02`, `T-03`):
/// thanh đầu trang gọn -> chọn lớp -> cảnh báo dị ứng ghim đầu -> thẻ sĩ số gộp thanh đo ->
/// checklist công việc đã xác minh + CTA -> lưới 6 thao tác lớp -> đón trả & đơn nghỉ cần đối chiếu.
class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = _readSelectedClassroom(context);
    final classId = selected?.id ?? readSelectedClassroomId(context);
    return BlocProvider(
      create: (_) {
        final bloc = sl<TeacherHomeBloc>();
        if (classId != null) {
          bloc.add(
            TeacherHomeStarted(
              classId,
              fallbackStudentCount: (selected != null && selected.studentCount > 0) ? selected.studentCount : null,
              className: selected?.name ?? '',
            ),
          );
        }
        return bloc;
      },
      child: ClassSelectionListener(
        onSelected: (context, id) {
          final room = _readSelectedClassroom(context);
          context.read<TeacherHomeBloc>().add(
            TeacherHomeStarted(
              id,
              fallbackStudentCount: (room != null && room.studentCount > 0) ? room.studentCount : null,
              className: room?.name ?? '',
            ),
          );
        },
        onCleared: (context) => context.read<TeacherHomeBloc>().add(const TeacherHomeCleared()),
        child: const TeacherHomeWidgetSyncListener(child: TeacherHomeView()),
      ),
    );
  }
}

class TeacherHomeView extends StatefulWidget {
  const TeacherHomeView({super.key, this.now});

  final DateTime? now;

  @override
  State<TeacherHomeView> createState() => _TeacherHomeViewState();
}

class _TeacherHomeViewState extends State<TeacherHomeView> {
  Listenable? _routerDelegate;
  int? _lastShellIndex;
  bool _syncScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegate = GoRouter.maybeOf(context)?.routerDelegate;
    if (!identical(_routerDelegate, delegate)) {
      _routerDelegate?.removeListener(_onRouterChanged);
      _routerDelegate = delegate;
      _routerDelegate?.addListener(_onRouterChanged);
    }
    _lastShellIndex ??= StatefulNavigationShell.maybeOf(context)?.currentIndex;
  }

  @override
  void dispose() {
    _routerDelegate?.removeListener(_onRouterChanged);
    super.dispose();
  }

  void _onRouterChanged() {
    if (!mounted || _syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      final currentIndex = StatefulNavigationShell.maybeOf(context)?.currentIndex;
      final previousIndex = _lastShellIndex;
      _lastShellIndex = currentIndex;
      if (previousIndex == null || previousIndex == 0 || currentIndex != 0) return;
      refreshUnreadBadges(context);
      final bloc = context.read<TeacherHomeBloc>();
      if (bloc.state.classroomId != null) {
        bloc.add(const TeacherHomeRefreshed());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<TeacherHomeBloc, TeacherHomeState>(
      listenWhen: (a, b) => b.refreshFailure != null && a.refreshFailure != b.refreshFailure,
      listener: (context, s) =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.refreshFailure!)))),
      builder: (context, state) {
        if (state.classroomId == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.teacherHomeTitle)),
            body: const ClassScopeFallback(),
          );
        }
        final unreadCount = watchNotificationUnreadCount(context, fallback: state.unreadCount);
        return Scaffold(
          body: Column(
            children: [
              TeacherHomeTopBar(unreadCount: unreadCount),
              Expanded(
                child: _DashboardBody(state: state, unreadCount: unreadCount, now: widget.now),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.state, required this.unreadCount, this.now});

  final TeacherHomeState state;
  final int unreadCount;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherHomeBloc>();
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final hasOpAlerts = state.operationalAlerts.failure != null || (state.operationalAlerts.data?.isNotEmpty ?? false);

    return RefreshIndicator(
      onRefresh: () async {
        try {
          context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed());
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
        refreshUnreadBadges(context);
        bloc.add(const TeacherHomeRefreshed());
        await awaitBlocIdle(bloc, (s) => s.isBusy);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TeacherHomeHeader(unreadCount: unreadCount, now: now, showTopBar: false),
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HnStaggerReveal(
                        index: 1,
                        child: TeacherTodayBentoGrid(
                          state: state,
                          onRetryOverview: () =>
                              bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.classOverview)),
                        ),
                      ),
                      if (isTenantModuleEnabled(context, TenantModules.pickups))
                        HnStaggerReveal(
                          index: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppSectionHeader(
                                title: l10n.teacherHomePickupTitle,
                                actionLabel: l10n.commonSeeAll,
                                onAction: () => pushFromTeacherHome(context, TeacherHomePaths.pickups),
                              ),
                              PickupOverviewSection(
                                slice: state.pickup,
                                onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup)),
                              ),
                            ],
                          ),
                        ),
                      if (isTenantModuleEnabled(context, TenantModules.reports) && hasOpAlerts)
                        HnStaggerReveal(
                          index: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppSectionHeader(title: l10n.teacherHomeTasksTitle),
                              OperationalAlertsSection(
                                slice: state.operationalAlerts,
                                onRetry: () =>
                                    bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.operationalAlerts)),
                              ),
                            ],
                          ),
                        ),
                      const HnStaggerReveal(index: 4, child: TeacherQuickActionsSection()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
