import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../bloc/class_selector_bloc.dart';
import '../bloc/class_students_bloc.dart';
import '../widgets/class_students_list.dart';
import '../widgets/class_switcher.dart';
import '../widgets/teacher_student_form_sheet.dart';

/// Tab `/teacher/class` (T02) — danh sách học sinh lớp tối giản viền Xanh lá (đã đến) / Đỏ (chưa đến).
class ClassStudentsPage extends StatelessWidget {
  const ClassStudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final classId = readSelectedClassroomId(context);
    final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);
    return BlocProvider(
      create: (_) {
        final bloc = sl<ClassStudentsBloc>();
        if (classId != null) {
          bloc.add(
            ClassStudentsScopeChanged(
              classId,
              attendanceEnabled: attendanceEnabled,
              nutritionEnabled: nutritionEnabled,
            ),
          );
        }
        return bloc;
      },
      child: ClassSelectionListener(
        onSelected: (context, id) => context.read<ClassStudentsBloc>().add(
          ClassStudentsScopeChanged(
            id,
            attendanceEnabled: readTenantModuleEnabled(context, TenantModules.attendance),
            nutritionEnabled: readTenantModuleEnabled(context, TenantModules.nutrition),
          ),
        ),
        onCleared: (context) => context.read<ClassStudentsBloc>().add(const ClassStudentsScopeCleared()),
        child: const ClassStudentsView(),
      ),
    );
  }
}

class ClassStudentsView extends StatefulWidget {
  const ClassStudentsView({super.key});

  @override
  State<ClassStudentsView> createState() => _ClassStudentsViewState();
}

class _ClassStudentsViewState extends State<ClassStudentsView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      context.read<ClassStudentsBloc>().add(const ClassStudentsNextPageRequested());
    }
  }

  String _selectedClassName(BuildContext context) {
    try {
      return context.read<ClassSelectorBloc>().state.selected?.name ?? '';
    } on ProviderNotFoundException {
      return '';
    }
  }

  Future<void> _openAddStudent(BuildContext context, ClassStudentsState state) async {
    final classroomId = state.classroomId;
    if (classroomId == null || classroomId.isEmpty) return;
    final outcome = await showTeacherStudentFormSheet(
      context,
      classroomId: classroomId,
      classroomName: _selectedClassName(context),
    );
    if (!context.mounted || outcome == null) return;
    final bloc = context.read<ClassStudentsBloc>();
    if (outcome.forbidden) {
      bloc.add(const ClassStudentsCreateForbiddenMarked());
      return;
    }
    if (outcome.saved != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.rdClsStudentFormSaved)));
      bloc.add(
        ClassStudentsRefreshed(
          attendanceEnabled: readTenantModuleEnabled(context, TenantModules.attendance),
          nutritionEnabled: readTenantModuleEnabled(context, TenantModules.nutrition),
        ),
      );
    }
  }

  void _closeSearch() {
    setState(() => _showSearch = false);
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    final bloc = context.read<ClassStudentsBloc>();
    if (bloc.state.search.isNotEmpty) {
      bloc.add(const ClassStudentsSearchChanged(''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasActiveSearch = context.select<ClassStudentsBloc, bool>((b) => b.state.search.trim().isNotEmpty);
    final searchOpen = _showSearch || hasActiveSearch;
    return PopScope(
      canPop: !searchOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && searchOpen) {
          _closeSearch();
        }
      },
      child: Scaffold(
        body: MultiBlocListener(
          listeners: [
            BlocListener<ClassStudentsBloc, ClassStudentsState>(
              listenWhen: (a, b) => a.classroomId != b.classroomId || (a.search != b.search && b.search.isEmpty),
              listener: (_, b) {
                if (b.search.isEmpty && _searchController.text.isNotEmpty) {
                  _searchController.clear();
                }
              },
            ),
            BlocListener<ClassStudentsBloc, ClassStudentsState>(
              listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
              listener: (context, s) =>
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
            ),
          ],
          child: Column(
            children: [
              BlocBuilder<ClassStudentsBloc, ClassStudentsState>(
                buildWhen: (a, b) => a.classroomId != b.classroomId || a.createForbidden != b.createForbidden,
                builder: (ctx, st) => HnManagementTopBar(
                  title: l10n.classroomsTitle,
                  showBrandLogo: false,
                  actions: [
                    if (_canAddStudent(ctx, st))
                      HnTopBarIconButton(
                        icon: Icons.person_add_alt_1_rounded,
                        tooltip: l10n.rdClsAddStudentBtn,
                        onTap: () => _openAddStudent(ctx, st),
                      ),
                    HnTopBarIconButton(
                      icon: searchOpen ? Icons.close_rounded : Icons.search_rounded,
                      tooltip: l10n.commonSearch,
                      active: searchOpen,
                      onTap: () {
                        if (searchOpen) {
                          _closeSearch();
                        } else {
                          setState(() => _showSearch = true);
                        }
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<ClassStudentsBloc, ClassStudentsState>(
                  builder: (context, state) =>
                      state.classroomId == null ? const ClassScopeFallback() : _buildBody(context, state),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _dispatchRefresh(BuildContext context) {
    if (!context.mounted) return;
    context.read<ClassStudentsBloc>().add(
      ClassStudentsRefreshed(
        attendanceEnabled: readTenantModuleEnabled(context, TenantModules.attendance),
        nutritionEnabled: readTenantModuleEnabled(context, TenantModules.nutrition),
      ),
    );
  }

  Future<void> _openAttendance(BuildContext context) async {
    await context.push<void>(ClassroomsPaths.teacherAttendance);
    if (!context.mounted) return;
    _dispatchRefresh(context);
  }

  Future<void> _openPickups(BuildContext context) async {
    await context.push<void>(ClassroomsPaths.teacherPickups);
    if (!context.mounted) return;
    _dispatchRefresh(context);
  }

  Future<void> _openStudentDetail(BuildContext context, String studentId) async {
    await context.push<void>(ClassroomsPaths.studentDetail(studentId));
    if (!context.mounted) return;
    _dispatchRefresh(context);
  }

  bool _canAddStudent(BuildContext context, ClassStudentsState state) =>
      state.classroomId != null && !state.createForbidden && isTenantModuleEnabled(context, TenantModules.students);

  Widget _buildAddStudentButton(BuildContext context, ClassStudentsState state, {required bool expand}) => AppButton(
    label: context.l10n.rdClsAddStudentBtn,
    icon: Icons.person_add_alt_1_rounded,
    variant: AppButtonVariant.outlined,
    expand: expand,
    onPressed: () => _openAddStudent(context, state),
  );

  Widget _buildQuickActions(BuildContext context, ClassStudentsState state) {
    final l10n = context.l10n;
    final canAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
    final canPickups = isTenantModuleEnabled(context, TenantModules.pickups);
    if (!canAttendance && !canPickups) return const SizedBox.shrink();

    final actions = <Widget>[
      if (canAttendance)
        AppButton(
          label: l10n.rdClsQuickAttendance,
          variant: AppButtonVariant.primary,
          onPressed: () => _openAttendance(context),
        ),
      if (canPickups)
        AppButton(
          label: l10n.pickupsTeacherTitle,
          variant: AppButtonVariant.tonal,
          onPressed: () => _openPickups(context),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, box) {
          final minWidth = 160 * MediaQuery.textScalerOf(context).scale(16) / 16;
          final columns = (box.maxWidth / minWidth).floor().clamp(1, actions.length);
          return Column(
            spacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < actions.length; i += columns)
                Row(
                  spacing: AppSpacing.xs,
                  children: [for (final action in actions.skip(i).take(columns)) Expanded(child: action)],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ClassStudentsState state) {
    final l10n = context.l10n;
    final bloc = context.read<ClassStudentsBloc>();
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final header = Padding(
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildClassPicker(context),
          _buildQuickActions(context, state),
          if (!state.status.hasContent && _canAddStudent(context, state)) ...[
            const SizedBox(height: AppSpacing.xs),
            _buildAddStudentButton(context, state, expand: true),
          ],
          AppExpandableBar(
            expanded: _showSearch || state.search.trim().isNotEmpty,
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: AppSearchBar(
              controller: _searchController,
              hint: l10n.classroomsSearchHint,
              onChanged: (q) => bloc.add(ClassStudentsSearchChanged(q)),
            ),
          ),
        ],
      ),
    );

    final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);

    Future<void> refresh() async {
      bloc.add(ClassStudentsRefreshed(attendanceEnabled: attendanceEnabled, nutritionEnabled: nutritionEnabled));
      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
    }

    if (!state.status.hasContent) {
      return AppResponsiveFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            if (attendanceEnabled) ClassStudentsFilterBar(state: state),
            Expanded(
              child: state.status == LoadStatus.empty && state.search.trim().isNotEmpty
                  ? RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          AppFilterEmptyState(
                            title: l10n.classroomsEmptySearch,
                            clearLabel: l10n.classroomsClearFilter,
                            onClearFilter: _closeSearch,
                          ),
                        ],
                      ),
                    )
                  : AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      lastUpdated: state.lastUpdated,
                      emptyTitle: state.search.isEmpty ? l10n.classroomsEmptyStudents : l10n.classroomsEmptySearch,
                      emptyIcon: Icons.person_search_outlined,
                      onRetry: () => bloc.add(
                        ClassStudentsRefreshed(
                          attendanceEnabled: attendanceEnabled,
                          nutritionEnabled: nutritionEnabled,
                        ),
                      ),
                      onRefresh: refresh,
                      builder: (_) => const SizedBox.shrink(),
                    ),
            ),
          ],
        ),
      );
    }

    final total = state.total > 0 ? state.total : state.students.length;

    return RefreshIndicator(
      onRefresh: refresh,
      child: AppResponsiveFrame(
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            header,
            if (!attendanceEnabled) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: HnStatStrip(
                  items: [HnStatItem(label: l10n.classroomsHeadcount, value: '$total')],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            if (attendanceEnabled) ClassStudentsFilterBar(state: state),
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
              child: _buildAlertsAndRoster(context, state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassPicker(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.classrooms != b.classrooms,
      builder: (context, state) {
        final selected = state.selected;
        if (selected == null) return const SizedBox.shrink();
        return HnContextSelectorCard(
          leading: HnIconPod(
            asset: HoaNangKitAssets.moduleSchool,
            tintContainer: scheme.primaryContainer,
            tintForeground: scheme.onPrimaryContainer,
            size: 38,
            iconSize: 22,
            borderRadius: 11,
            elevated: false,
            fallbackIcon: Icons.groups_rounded,
          ),
          title: selected.name,
          subtitle: () {
            final studentsState = context.select<ClassStudentsBloc, (LoadStatus, String, int)>(
              (b) => (b.state.status, b.state.search, b.state.total),
            );
            final (st, query, loadedTotal) = studentsState;
            final activeCount = (st == LoadStatus.success && query.trim().isEmpty && loadedTotal > 0)
                ? loadedTotal
                : selected.studentCount;
            return activeCount > 0 ? l10n.classroomsStudentCount(activeCount) : null;
          }(),
          semanticLabel: state.hasMultiple ? l10n.classroomsSwitchClass : selected.name,
          onTap: state.hasMultiple ? () => showClassPicker(context) : null,
        );
      },
    );
  }

  Widget _buildAlertsAndRoster(BuildContext context, ClassStudentsState state) {
    final l10n = context.l10n;
    final bloc = context.read<ClassStudentsBloc>();
    final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);
    final showDietaryError = state.dietaryFailure != null && nutritionEnabled;
    final showAttendanceError = state.attendanceFailure != null && attendanceEnabled;
    final visible = state.visibleStudents;
    final showFooter = state.hasMore || state.isLoadingMore || state.loadMoreFailure != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDietaryError) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.warning_amber_rounded,
            title: l10n.ptUpRosterDietaryErrorTitle,
            message: failureMessage(l10n, state.dietaryFailure!),
            action: TextButton(onPressed: () => _dispatchRefresh(context), child: Text(l10n.commonRetry)),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (showAttendanceError) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: l10n.classroomsAttendanceLoadFailedTitle,
            message: failureMessage(l10n, state.attendanceFailure!),
            action: TextButton(onPressed: () => _dispatchRefresh(context), child: Text(l10n.commonRetry)),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (visible.isEmpty)
          AppEmptyState(
            title: l10n.classroomsEmptyFilter,
            icon: Icons.filter_list_off_rounded,
            action: AppButton(
              label: state.hasMore ? l10n.classroomsLoadMore : l10n.classroomsClearFilter,
              variant: AppButtonVariant.tonal,
              expand: false,
              loading: state.hasMore && state.isLoadingMore,
              onPressed: () => bloc.add(
                state.hasMore
                    ? const ClassStudentsNextPageRequested()
                    : const ClassStudentsFilterChanged(AttendanceStatusFilter.all),
              ),
            ),
          )
        else
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            Builder(
              builder: (ctx) {
                final student = visible[i];
                final rawStatus = state.attendanceFor(student.id)?.rawStatus;
                final isArrived = rawStatus == 'present' || rawStatus == 'late';
                final theme = Theme.of(ctx);
                final scheme = theme.colorScheme;
                final semantic = ctx.semantic;
                final isDark = theme.brightness == Brightness.dark;
                final Color? cardColor = !attendanceEnabled
                    ? null
                    : isArrived
                    ? Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.28 : 0.42)
                    : Color.lerp(scheme.surface, semantic.dangerContainer, isDark ? 0.24 : 0.36);
                final Color? cardBorderColor = !attendanceEnabled
                    ? null
                    : (isArrived ? semantic.success : semantic.danger);
                return AppCard(
                  color: cardColor,
                  borderColor: cardBorderColor,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                  child: ClassStudentRosterRow(
                    student: student,
                    attendanceChip: attendanceEnabled
                        ? StatusPresentation.attendance(ctx, rawStatus).chip(dense: true)
                        : null,
                    dietChips: buildStudentDietChips(ctx, state.dietFlagFor(student.id)),
                    onTap: () => _openStudentDetail(ctx, student.id),
                  ),
                );
              },
            ),
          ],
        if (showFooter) ...[
          const SizedBox(height: AppSpacing.xs),
          if (state.isLoadingMore)
            const AppLoadMoreFooter()
          else if (state.loadMoreFailure != null)
            AppErrorState(
              failure: state.loadMoreFailure!,
              compact: true,
              onRetry: () => bloc.add(const ClassStudentsNextPageRequested()),
            )
          else
            AppButton(
              label: l10n.classroomsLoadMore,
              variant: AppButtonVariant.outlined,
              onPressed: () => bloc.add(const ClassStudentsNextPageRequested()),
            ),
        ],
        if (_canAddStudent(context, state)) ...[
          const SizedBox(height: AppSpacing.xs),
          _buildAddStudentButton(context, state, expand: true),
        ],
      ],
    );
  }
}
