import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';
import '../widgets/chef_allergy_directory_sheet.dart';
import '../widgets/chef_classroom_serving_card.dart';
import '../widgets/chef_daily_kpi_banner.dart';
import '../widgets/chef_home_sections.dart';
import '../widgets/chef_serving_action_sheets.dart';
import '../widgets/chef_servings_breakdown_sheet.dart';
import '../widgets/chef_today_menu_card.dart';

enum _ChefServingFilter { all, missingAttendance, hasAllergy, notCooked, notDelivered }

/// Tab 1 (`/chef/home`) — **Bếp hôm nay**: kế hoạch suất ăn, khay dị ứng, nấu/giao lớp & chốt đối soát.
class ChefHomePage extends StatelessWidget {
  const ChefHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isKitchenHelper = _readIsKitchenHelper(context);
    return BlocProvider(
      create: (_) =>
          (isKitchenHelper ? sl<ChefDailyBloc>(param1: true) : sl<ChefDailyBloc>())..add(const ChefDailyLoaded()),
      child: ChefHomeView(isKitchenHelper: isKitchenHelper),
    );
  }

  static bool _readIsKitchenHelper(BuildContext context) {
    try {
      return context.select<AuthBloc, bool>((b) {
        final user = b.state.session?.user;
        return user?.role == UserRole.chef && user?.position == 'kitchen_helper';
      });
    } on ProviderNotFoundException {
      return false;
    }
  }
}

class ChefHomeView extends StatelessWidget {
  const ChefHomeView({super.key, this.isKitchenHelper = false, this.now});

  final bool isKitchenHelper;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final todayKey = SchoolTime.todayKey(now);

    return BlocListener<ChefDailyBloc, ChefDailyState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      child: Scaffold(
        body: BlocBuilder<ChefDailyBloc, ChefDailyState>(
          builder: (context, state) {
            final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? SchoolTime.now(now);
            final isToday = state.dateKey == todayKey;
            final canOperateToday = isToday && !state.isClosed;

            final notificationUnread = watchNotificationUnreadCount(context);
            return Column(
              children: [
                HnManagementTopBar(
                  actions: [
                    HnTopBarIconButton(
                      icon: Icons.no_meals_rounded,
                      tooltip: l10n.kitchQuickAllergyDirectory,
                      active: state.totalAllergyStudents > 0 || state.allergyLoadFailed,
                      onTap: () => showChefAllergyDirectorySheet(
                        context,
                        state: state,
                        onRetryAllergies: () => context.read<ChefDailyBloc>().add(const ChefDailyAllergiesRetried()),
                      ),
                    ),
                    if (isTenantModuleEnabled(context, TenantModules.notifications))
                      LucianBellButton(
                        unreadCount: notificationUnread,
                        tooltip: l10n.kitchNotificationsTooltip,
                        semanticLabel: l10n.kitchNotificationsTooltip,
                        onTap: () async {
                          await context.push(NotificationsPaths.forRole(UserRole.chef));
                          if (context.mounted) refreshUnreadBadges(context);
                        },
                      ),
                    const HnRoleAccountButton(role: UserRole.chef),
                  ],
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    emptyTitle: l10n.kitchEmptyActiveClassesTitle,
                    emptyMessage: l10n.kitchEmptyServingPlanMsg,
                    emptyIcon: Icons.restaurant_menu_rounded,
                    onRetry: () => context.read<ChefDailyBloc>().add(ChefDailyLoaded(dateKey: state.dateKey)),
                    onRefresh: () async {
                      refreshUnreadBadges(context);
                      final bloc = context.read<ChefDailyBloc>()..add(const ChefDailyRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => _DailyBody(
                      state: state,
                      selectedDate: selectedDate,
                      isKitchenHelper: isKitchenHelper,
                      isToday: isToday,
                      canOperateToday: canOperateToday,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DailyBody extends StatefulWidget {
  const _DailyBody({
    required this.state,
    required this.selectedDate,
    required this.isKitchenHelper,
    required this.isToday,
    required this.canOperateToday,
  });

  final ChefDailyState state;
  final DateTime selectedDate;
  final bool isKitchenHelper;
  final bool isToday;
  final bool canOperateToday;

  @override
  State<_DailyBody> createState() => _DailyBodyState();
}

class _DailyBodyState extends State<_DailyBody> {
  _ChefServingFilter _filter = _ChefServingFilter.all;

  List<ClassroomServingPlan> _filteredClasses(List<ClassroomServingPlan> classes) {
    final state = widget.state;
    return classes
        .where((cls) {
          final op = state.operationsByClass[cls.classroomId];
          final allergyCount = state.allergyByClass[cls.classroomId]?.count ?? 0;
          return switch (_filter) {
            _ChefServingFilter.all => true,
            _ChefServingFilter.missingAttendance => !cls.attendanceComplete || cls.unmarkedCount > 0,
            _ChefServingFilter.hasAllergy => allergyCount > 0 || state.isAllergyLoadFailedFor(cls.classroomId),
            _ChefServingFilter.notCooked => op == null,
            _ChefServingFilter.notDelivered => op == null || !op.isDelivered,
          };
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final bloc = context.read<ChefDailyBloc>();
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final classes = state.servingPlan?.classBreakdown ?? const <ClassroomServingPlan>[];
    final filtered = _filteredClasses(classes);
    final rec = state.reconciliation;
    final busy = state.submitStatus == SubmitStatus.submitting || state.writeRecoveryFailure != null;
    final filterChips = [
      (_ChefServingFilter.all, l10n.kitchFilterAll),
      (_ChefServingFilter.missingAttendance, l10n.kitchFilterMissingAttendance),
      (_ChefServingFilter.hasAllergy, l10n.kitchFilterHasAllergy),
      (_ChefServingFilter.notCooked, l10n.kitchFilterNotCooked),
      (_ChefServingFilter.notDelivered, l10n.kitchFilterNotDelivered),
    ];
    void retryAllergies() => bloc.add(const ChefDailyAllergiesRetried());
    void openAllergySheet() => showChefAllergyDirectorySheet(context, state: state, onRetryAllergies: retryAllergies);
    void openBreakdownSheet() => showChefServingsBreakdownSheet(context, state: state);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(
                compact: true,
                title: widget.isKitchenHelper ? l10n.kitchHomeTitleHelper : l10n.kitchHomeTitleChef,
              ),
              AppDateSelector(
                date: widget.selectedDate,
                onChanged: (d) => bloc.add(ChefDailyLoaded(dateKey: SchoolTime.dateKey(d))),
              ),
              const SizedBox(height: AppSpacing.sm),
              ChefDailyKpiBanner(
                state: state,
                onRetryAllergies: retryAllergies,
                onRetryDaily: () => bloc.add(const ChefDailyRefreshed()),
                onOpenAllergyDirectory: openAllergySheet,
                onOpenServingsBreakdown: openBreakdownSheet,
              ),
              AppSectionHeader(
                title: l10n.kitchServingsByClassHeader,
                actionLabel: l10n.kitchBreakdownAction,
                onAction: openBreakdownSheet,
                topPadding: AppSpacing.sm,
              ),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final entry in filterChips)
                    AppFilterChip(
                      label: entry.$2,
                      selected: _filter == entry.$1,
                      onSelected: (_) => setState(() => _filter = entry.$1),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (filtered.isEmpty && classes.isNotEmpty)
                AppFilterEmptyState(
                  title: l10n.kitchFilterEmptyClassesTitle,
                  message: l10n.kitchFilterEmptyClassesMsg,
                  clearLabel: l10n.kitchClearFilter,
                  onClearFilter: () => setState(() => _filter = _ChefServingFilter.all),
                )
              else
                for (final cls in filtered) ...[
                  ChefClassroomServingCard(
                    plan: cls,
                    operation: state.operationsByClass[cls.classroomId],
                    allergySummary: state.allergyByClass[cls.classroomId],
                    allergyLoadFailed: state.isAllergyLoadFailedFor(cls.classroomId),
                    operationsLoadFailed: state.operationsLoadFailed,
                    canOperateToday: widget.canOperateToday,
                    busy: busy,
                    onRetryAllergies: retryAllergies,
                    onRecordCooked: () => showChefServingCountSheet(
                      context,
                      bloc: bloc,
                      plan: cls,
                      isDelivery: false,
                      expectedCount: cls.recommendedServings,
                      initialCount: state.operationsByClass[cls.classroomId]?.cookedCount ?? cls.recommendedServings,
                    ),
                    onRecordDelivered: () {
                      final op = state.operationsByClass[cls.classroomId];
                      if (op == null) return;
                      showChefServingCountSheet(
                        context,
                        bloc: bloc,
                        plan: cls,
                        isDelivery: true,
                        expectedCount: op.cookedCount,
                        initialCount: op.deliveredCount ?? op.cookedCount,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              if (state.todayMenuDay != null) ...[
                ChefTodayMenuCard(
                  day: state.todayMenuDay!,
                  menu: state.activeMenu,
                  onOpenMenus: () => context.go(AppPaths.chefMenus),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              ChefHomeChecklistSection(state: state, onOpenServingsBreakdown: openBreakdownSheet),
              if (rec != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ChefReconciliationFooterCard(
                  report: rec,
                  isKitchenHelper: widget.isKitchenHelper,
                  isToday: widget.isToday,
                  busy: busy,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
