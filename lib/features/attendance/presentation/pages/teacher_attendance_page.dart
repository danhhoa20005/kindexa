import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/teacher_attendance_bloc.dart';
import '../widgets/attendance_review_sheet.dart';
import '../widgets/teacher_attendance_note_sheet.dart';
import '../widgets/teacher_attendance_overview.dart';
import '../widgets/teacher_attendance_row_card.dart';

/// `/teacher/attendance` (T03) — điểm danh lớp theo ngày chuẩn bố cục quản lý Kindexa:
/// [TeacherAttendanceOverview] + [AppUnknownWriteState] + [LucianUnsavedBar] (#250)
/// + thẻ điểm danh sắc nét + [AttendanceReviewSheet] + [LucianMorphActionButton] (#438).
class TeacherAttendancePage extends StatelessWidget {
  const TeacherAttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final classId = readSelectedClassroomId(context);
    final todayKey = SchoolTime.todayKey();
    return BlocProvider(
      create: (_) {
        final bloc = sl<TeacherAttendanceBloc>();
        if (classId != null) bloc.add(TeacherAttendanceScopeChanged(classroomId: classId, dateKey: todayKey));
        return bloc;
      },
      child: ClassSelectionListener(
        onSelected: _onClassChanged,
        onCleared: (context) => context.read<TeacherAttendanceBloc>().add(const TeacherAttendanceScopeCleared()),
        child: const TeacherAttendanceView(),
      ),
    );
  }

  Future<void> _onClassChanged(BuildContext context, String nextClassId) async {
    final teacherBloc = context.read<TeacherAttendanceBloc>();
    final currentClassId = teacherBloc.state.classroomId;
    if (nextClassId == currentClassId) return;
    if (teacherBloc.state.isSubmitting) {
      if (currentClassId != null) selectClassroom(context, currentClassId);
      return;
    }
    if (teacherBloc.state.isDirty) {
      final discard = await _confirmDiscard(context);
      if (!context.mounted) return;
      if (!discard) {
        if (currentClassId != null) selectClassroom(context, currentClassId);
        return;
      }
    }
    final dateKey = teacherBloc.state.dateKey ?? SchoolTime.todayKey();
    teacherBloc.add(TeacherAttendanceScopeChanged(classroomId: nextClassId, dateKey: dateKey));
  }
}

class TeacherAttendanceView extends StatefulWidget {
  const TeacherAttendanceView({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  State<TeacherAttendanceView> createState() => _TeacherAttendanceViewState();
}

class _TeacherAttendanceViewState extends State<TeacherAttendanceView> with WidgetsBindingObserver {
  static const Duration _bulkUndoBannerDuration = Duration(seconds: 6);

  final _searchController = TextEditingController();
  String _observedTodayKey = '';
  bool _crossedMidnight = false;
  bool _showSearch = false;
  Map<String, AttendanceStatus?>? _activeBulkUndoSnapshot;
  int _activeBulkUndoCount = 0;
  Timer? _bulkUndoTimer;

  DateTime _nowInstant() => (widget.clock ?? DateTime.now)();

  String _todayKey() => SchoolTime.todayKey(_nowInstant());

  @override
  void initState() {
    super.initState();
    _observedTodayKey = _todayKey();
    final initialQuery = context.read<TeacherAttendanceBloc>().state.searchQuery;
    if (initialQuery.isNotEmpty) {
      _searchController.text = initialQuery;
      _showSearch = true;
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final nextToday = _todayKey();
      if (nextToday != _observedTodayKey) {
        setState(() {
          _observedTodayKey = nextToday;
          _crossedMidnight = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _bulkUndoTimer?.cancel();
    _searchController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _closeSearch(BuildContext context) {
    setState(() => _showSearch = false);
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    final bloc = context.read<TeacherAttendanceBloc>();
    if (bloc.state.searchQuery.isNotEmpty) {
      bloc.add(const TeacherAttendanceSearchChanged(''));
    }
  }

  void _dismissBulkUndoBanner() {
    _bulkUndoTimer?.cancel();
    _bulkUndoTimer = null;
    if (!mounted || _activeBulkUndoSnapshot == null) return;
    setState(() {
      _activeBulkUndoSnapshot = null;
      _activeBulkUndoCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textSize = MediaQuery.textScalerOf(context).scale(18);
    final separateClass = MediaQuery.sizeOf(context).width < 430 || textSize > 20;
    return MultiBlocListener(
      listeners: [
        BlocListener<TeacherAttendanceBloc, TeacherAttendanceState>(
          listenWhen: (a, b) => a.submitSeq != b.submitSeq && b.outcome != null,
          listener: (context, state) {
            _dismissBulkUndoBanner();
            final o = state.outcome!;
            // SECURITY: Khi có unknown-write, biểu ngữ AppUnknownWriteState cố định ở đầu danh sách
            // thay vì chỉ hiện SnackBar thoáng qua.
            if (o.hasUnknown) return;
            final msg = o.allSucceeded
                ? l10n.attendanceSaveAllSuccess(o.savedCount)
                : l10n.attendanceSavePartial(o.savedCount, o.failedCount);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 4)),
            );
          },
        ),
        BlocListener<TeacherAttendanceBloc, TeacherAttendanceState>(
          listenWhen: (a, b) =>
              a.classroomId != b.classroomId ||
              a.dateKey != b.dateKey ||
              (a.bulkUndoSnapshot != null && b.bulkUndoSnapshot == null),
          listener: (_, s) {
            _dismissBulkUndoBanner();
            if (s.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
              _searchController.clear();
            }
          },
        ),
        BlocListener<TeacherAttendanceBloc, TeacherAttendanceState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
          listener: (context, state) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
        ),
      ],
      child: BlocSelector<TeacherAttendanceBloc, TeacherAttendanceState, _ScaffoldShellSlice>(
        selector: (s) => _ScaffoldShellSlice(
          hasClassroom: s.classroomId != null,
          hasContent: s.status.hasContent,
          isDirty: s.isDirty,
          isSubmitting: s.isSubmitting,
          hasActiveSearch: s.searchQuery.trim().isNotEmpty,
        ),
        builder: (context, shell) {
          final searchOpen = _showSearch || shell.hasActiveSearch;
          final hideAppBarCalendar = textSize > 22 || MediaQuery.sizeOf(context).width < 500;
          return PopScope(
            canPop: !searchOpen && !shell.isDirty && !shell.isSubmitting,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              if (searchOpen) {
                _closeSearch(context);
                return;
              }
              if (shell.isSubmitting) return;
              if (await _confirmDiscard(context) && context.mounted) Navigator.of(context).pop();
            },
            child: Scaffold(
              appBar: AppBar(
                toolbarHeight: textSize > 22 ? textSize * 2.8 : kToolbarHeight,
                title: Text(l10n.attendanceTeacherTitle, maxLines: 3),
                actions: [
                  if (shell.hasClassroom && shell.hasContent)
                    IconButton(
                      tooltip: l10n.commonSearch,
                      icon: Icon(searchOpen ? Icons.close_rounded : Icons.search_rounded),
                      onPressed: () {
                        if (searchOpen) {
                          _closeSearch(context);
                        } else {
                          setState(() => _showSearch = true);
                        }
                      },
                    ),
                  if (shell.hasClassroom && !hideAppBarCalendar)
                    BlocBuilder<TeacherAttendanceBloc, TeacherAttendanceState>(
                      buildWhen: (a, b) => a.dateKey != b.dateKey || a.isSubmitting != b.isSubmitting,
                      builder: (ctx, s) {
                        final nowSchool = SchoolTime.now(_nowInstant());
                        final todayDate = DateTime(nowSchool.year, nowSchool.month, nowSchool.day);
                        final selectedDate = SchoolTime.parseDateKey(s.dateKey) ?? todayDate;
                        return IconButton(
                          tooltip: Formatters.date(selectedDate),
                          icon: const Icon(Icons.calendar_month_outlined),
                          onPressed: s.isSubmitting
                              ? null
                              : () async {
                                  final picked = await pickAppDate(
                                    ctx,
                                    initial: selectedDate.isAfter(todayDate) ? todayDate : selectedDate,
                                    first: DateTime(todayDate.year - 1),
                                    last: todayDate,
                                  );
                                  if (picked != null && ctx.mounted) {
                                    await _onDateChanged(ctx, s, picked);
                                  }
                                },
                        );
                      },
                    ),
                  if (!separateClass) const ClassSwitcher(maxWidth: 140),
                ],
              ),
              body: separateClass && shell.hasClassroom
                  ? Column(
                      children: [
                        AppResponsiveFrame(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                              AppSpacing.xxs,
                              AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                              0,
                            ),
                            child: const Align(
                              alignment: Alignment.centerLeft,
                              child: IntrinsicWidth(child: ClassSwitcher(maxWidth: null)),
                            ),
                          ),
                        ),
                        Expanded(child: _buildBody(context, shell, showDateOnToday: hideAppBarCalendar)),
                      ],
                    )
                  : _buildBody(context, shell, showDateOnToday: hideAppBarCalendar),
              bottomNavigationBar: shell.hasContent ? const _TeacherAttendanceSaveBar() : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, _ScaffoldShellSlice shell, {required bool showDateOnToday}) {
    if (!shell.hasClassroom) return const ClassScopeFallback();
    final nowSchool = SchoolTime.now(_nowInstant());
    final todayDate = DateTime(nowSchool.year, nowSchool.month, nowSchool.day);
    final currentTodayKey = SchoolTime.dateKey(todayDate);
    if (!shell.hasContent) {
      return BlocBuilder<TeacherAttendanceBloc, TeacherAttendanceState>(
        builder: (context, state) {
          final l10n = context.l10n;
          final bloc = context.read<TeacherAttendanceBloc>();
          return Column(
            children: [
              _HeadingAndDateBar(state: state, today: todayDate, showOnToday: showDateOnToday),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  emptyTitle: l10n.attendanceEmptyClass,
                  emptyIcon: Icons.groups_outlined,
                  onRetry: () => bloc.add(const TeacherAttendanceRefreshed()),
                  onRefresh: () => _onRefresh(context),
                  builder: (_) => const SizedBox.shrink(),
                ),
              ),
            ],
          );
        },
      );
    }

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return RefreshIndicator(
      onRefresh: () => _onRefresh(context),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: BlocBuilder<TeacherAttendanceBloc, TeacherAttendanceState>(
                  buildWhen: (a, b) =>
                      a.classroomId != b.classroomId ||
                      a.dateKey != b.dateKey ||
                      a.status != b.status ||
                      a.submitStatus != b.submitStatus ||
                      a.filter != b.filter ||
                      a.searchQuery != b.searchQuery ||
                      a.rows.length != b.rows.length ||
                      a.countForFilter(TeacherAttendanceFilter.present) !=
                          b.countForFilter(TeacherAttendanceFilter.present) ||
                      a.countForFilter(TeacherAttendanceFilter.absent) !=
                          b.countForFilter(TeacherAttendanceFilter.absent) ||
                      a.unmarkedCount != b.unmarkedCount ||
                      a.dirtyCount != b.dirtyCount ||
                      (a.bulkUndoSnapshot != null) != (b.bulkUndoSnapshot != null) ||
                      a.lastOutcome != b.lastOutcome ||
                      a.failure != b.failure ||
                      a.lastUpdated != b.lastUpdated,
                  builder: (context, state) {
                    final l10n = context.l10n;
                    final bloc = context.read<TeacherAttendanceBloc>();
                    final showStaleMidnightNotice =
                        _crossedMidnight && state.dateKey != null && state.dateKey != currentTodayKey;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeadingAndDateBar(state: state, today: todayDate, showOnToday: showDateOnToday),
                        if (showStaleMidnightNotice)
                          Padding(
                            key: const ValueKey('teacher_att_midnight_notice'),
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                            child: AppNoticeBanner(
                              tone: StatusTone.warning,
                              icon: Icons.history_rounded,
                              title: l10n.attendanceReviewDate(Formatters.dateKeyDisplay(state.dateKey)),
                              message: l10n.commonStaleData,
                              actionLabel: l10n.commonToday,
                              onAction: () => _onDateChanged(context, state, todayDate),
                            ),
                          ),
                        if (state.lastOutcome?.hasUnknown ?? false)
                          AppUnknownWriteState(
                            title: l10n.attendanceUnknownSaveTitle,
                            message: l10n.attendanceSaveUnknown,
                            reconcileLabel: l10n.attendanceReloadStatus,
                            onReconcile: () => bloc.add(const TeacherAttendanceRefreshed()),
                          ),
                        Padding(
                          key: const ValueKey('teacher_att_overview'),
                          padding: EdgeInsets.symmetric(horizontal: gutter),
                          child: TeacherAttendanceOverview(
                            state: state,
                            showSearch: _showSearch || state.searchQuery.trim().isNotEmpty,
                            searchController: _searchController,
                            onMarkAllPresent: () => _onMarkAllPresent(context, bloc, state),
                            onUndoBulkDraft: () {
                              _dismissBulkUndoBanner();
                              bloc.add(const TeacherAttendanceBulkMarkUndone());
                            },
                            onOpenKitchenMeals:
                                state.dateKey == currentTodayKey &&
                                    isTenantModuleEnabled(context, TenantModules.nutrition) &&
                                    GoRouter.maybeOf(context) != null
                                ? () => context.push('/teacher/menu')
                                : null,
                            onSearchChanged: (q) => bloc.add(TeacherAttendanceSearchChanged(q)),
                            onFilterChanged: (f) => bloc.add(TeacherAttendanceFilterChanged(f)),
                          ),
                        ),
                        if (_activeBulkUndoSnapshot != null)
                          Padding(
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                            child: AppNoticeBanner(
                              tone: StatusTone.info,
                              icon: Icons.done_all_rounded,
                              message: l10n.attendanceBulkMarkedPresent(_activeBulkUndoCount),
                              actionLabel: l10n.commonUndo,
                              onAction: () {
                                final snapshot = _activeBulkUndoSnapshot;
                                _dismissBulkUndoBanner();
                                if (snapshot != null) {
                                  bloc.add(TeacherAttendanceBulkMarkUndone(snapshot));
                                }
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              BlocSelector<TeacherAttendanceBloc, TeacherAttendanceState, _VisibleStudentIds>(
                selector: (s) =>
                    _VisibleStudentIds(ids: [for (final r in s.visibleRows) r.studentId], hasRows: s.rows.isNotEmpty),
                builder: (context, visible) {
                  if (visible.ids.isEmpty && visible.hasRows) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                        child: AppEmptyState(
                          title: context.l10n.ptUpAttEmptyFilter,
                          icon: Icons.filter_list_off_rounded,
                        ),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.lg),
                    sliver: SliverList.builder(
                      itemCount: visible.ids.length,
                      itemBuilder: (context, index) {
                        final studentId = visible.ids[index];
                        return Padding(
                          key: ValueKey(studentId),
                          padding: EdgeInsets.only(top: index > 0 ? AppSpacing.xs : 0),
                          child: RepaintBoundary(child: _StudentAttendanceRowItem(studentId: studentId)),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onMarkAllPresent(BuildContext context, TeacherAttendanceBloc bloc, TeacherAttendanceState state) {
    final snapshot = <String, AttendanceStatus?>{
      for (final row in state.rows)
        if (row.draftStatus == null) row.studentId: row.draftStatus,
    };
    if (snapshot.isEmpty) return;
    bloc.add(const TeacherAttendanceAllPresentMarked());
    _bulkUndoTimer?.cancel();
    setState(() {
      _activeBulkUndoSnapshot = snapshot;
      _activeBulkUndoCount = snapshot.length;
    });
    _bulkUndoTimer = Timer(_bulkUndoBannerDuration, _dismissBulkUndoBanner);
  }
}

class _HeadingAndDateBar extends StatelessWidget {
  const _HeadingAndDateBar({required this.state, required this.today, this.showOnToday = false});

  final TeacherAttendanceState state;
  final DateTime today;
  final bool showOnToday;

  @override
  Widget build(BuildContext context) {
    final todayKey = SchoolTime.dateKey(today);
    final selectedKey = state.dateKey ?? todayKey;
    if (!showOnToday && selectedKey == todayKey) return const SizedBox.shrink();
    final selectedDate = SchoolTime.parseDateKey(selectedKey) ?? today;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return AppResponsiveFrame(
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
        child: AppDateSelector(date: selectedDate, last: today, onChanged: (d) => _onDateChanged(context, state, d)),
      ),
    );
  }
}

/// Dòng điểm danh cô lập theo từng `studentId` qua `context.select` — đổi 1 học sinh chỉ rebuild đúng 1 dòng.
class _StudentAttendanceRowItem extends StatelessWidget {
  const _StudentAttendanceRowItem({required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    final slice = context.select<TeacherAttendanceBloc, TeacherAttendanceRowSlice?>(
      (b) => b.state.rowSliceFor(studentId),
    );
    if (slice == null) return const SizedBox.shrink();
    final bloc = context.read<TeacherAttendanceBloc>();
    final row = slice.row;
    return TeacherAttendanceRowCard(
      row: row,
      enabled: slice.enabled,
      rowResult: slice.rowResult,
      onStatusSelected: (status) => bloc.add(TeacherAttendanceStatusChanged(row.studentId, status)),
      onEditNote: () async {
        final note = await showAttendanceNoteSheet(
          context,
          studentName: row.student.fullName,
          initialNote: row.draftNote,
        );
        if (note != null && context.mounted) bloc.add(TeacherAttendanceNoteChanged(row.studentId, note));
      },
    );
  }
}

class _TeacherAttendanceSaveBar extends StatelessWidget {
  const _TeacherAttendanceSaveBar();

  static LucianActionButtonPhase _resolveSubmitPhase(TeacherAttendanceState state) {
    if (state.isSubmitting) return LucianActionButtonPhase.busy;
    if (!state.isDirty && state.submitStatus == SubmitStatus.success && (state.outcome?.allSucceeded ?? false)) {
      return LucianActionButtonPhase.done;
    }
    return LucianActionButtonPhase.idle;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeacherAttendanceBloc, TeacherAttendanceState>(
      buildWhen: (a, b) =>
          a.isDirty != b.isDirty ||
          a.dirtyCount != b.dirtyCount ||
          a.unmarkedCount != b.unmarkedCount ||
          a.rows.length != b.rows.length ||
          a.submitStatus != b.submitStatus ||
          a.outcome != b.outcome,
      builder: (context, state) {
        final l10n = context.l10n;
        final sem = context.semantic;
        final theme = Theme.of(context);
        final label = state.isDirty ? l10n.attendanceSaveCount(state.dirtyCount) : l10n.attendanceNoChanges;
        final phase = _resolveSubmitPhase(state);
        final allSaved = !state.isDirty && state.rows.isNotEmpty && state.unmarkedCount == 0;
        final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
        return SafeArea(
          top: false,
          child: AppResponsiveFrame(
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.isDirty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit_note_rounded, size: AppSizes.iconSm, color: sem.warning),
                          const SizedBox(width: AppSpacing.xxs),
                          Flexible(
                            child: AppReadableText(
                              l10n.ptFastAttUnsavedHint(state.dirtyCount),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: sem.warning,
                                fontWeight: FontWeight.w800,
                              ),
                              preferSingleLine: false,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (allSaved)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded, size: AppSizes.iconSm, color: sem.success),
                          const SizedBox(width: AppSpacing.xxs),
                          Flexible(
                            child: AppReadableText(
                              l10n.ptFastAttAllSavedHint,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: sem.success,
                                fontWeight: FontWeight.w800,
                              ),
                              preferSingleLine: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  LucianMorphActionButton(
                    label: label,
                    icon: Icons.save_outlined,
                    phase: phase,
                    onPressed: (state.isDirty && !(state.lastOutcome?.hasUnknown ?? false))
                        ? () => _confirmAndSubmit(context)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _ScaffoldShellSlice extends Equatable {
  const _ScaffoldShellSlice({
    required this.hasClassroom,
    required this.hasContent,
    required this.isDirty,
    required this.isSubmitting,
    this.hasActiveSearch = false,
  });

  final bool hasClassroom;
  final bool hasContent;
  final bool isDirty;
  final bool isSubmitting;
  final bool hasActiveSearch;

  @override
  List<Object?> get props => [hasClassroom, hasContent, isDirty, isSubmitting, hasActiveSearch];
}

final class _VisibleStudentIds extends Equatable {
  const _VisibleStudentIds({required this.ids, required this.hasRows});

  final List<String> ids;
  final bool hasRows;

  @override
  List<Object?> get props => [ids, hasRows];
}

Future<void> _confirmAndSubmit(BuildContext context) async {
  final bloc = context.read<TeacherAttendanceBloc>();
  final state = bloc.state;
  if (!state.isDirty || state.isSubmitting || (state.lastOutcome?.hasUnknown ?? false)) return;
  // CRITICAL: Luôn đối chiếu trên toàn bộ `state.rows`, không bao giờ cắt theo `visibleRows`.
  final confirmed = await showAttendanceReviewSheet(
    context,
    rows: state.rows,
    dirtyCount: state.dirtyCount,
    dateDisplay: state.dateKey != null ? Formatters.dateKeyDisplay(state.dateKey) : null,
  );
  if (confirmed && context.mounted) {
    bloc.add(const TeacherAttendanceSubmitted());
  }
}

Future<void> _onDateChanged(BuildContext context, TeacherAttendanceState state, DateTime nextDate) async {
  if (state.isSubmitting) return;
  final nextKey = SchoolTime.dateKey(nextDate);
  if (nextKey == state.dateKey) return;
  if (state.isDirty && (!(await _confirmDiscard(context)) || !context.mounted)) return;
  context.read<TeacherAttendanceBloc>().add(
    TeacherAttendanceScopeChanged(classroomId: state.classroomId!, dateKey: nextKey),
  );
}

Future<void> _onRefresh(BuildContext context) async {
  final bloc = context.read<TeacherAttendanceBloc>();
  final state = bloc.state;
  if (state.isSubmitting) return;
  // Đang có lần lưu chưa rõ kết quả: tải lại để đối soát, không hỏi "hủy thay đổi" gây hiểu nhầm.
  final hasUnknown = state.lastOutcome?.hasUnknown ?? false;
  if (!hasUnknown && state.isDirty && (!(await _confirmDiscard(context)) || !context.mounted)) return;
  bloc.add(const TeacherAttendanceRefreshed());
  await awaitBlocIdle(bloc, (s) => s.status.isBusy);
}

Future<bool> _confirmDiscard(BuildContext context) {
  final l10n = context.l10n;
  return showAppConfirmDialog(
    context,
    title: l10n.commonDiscardTitle,
    message: l10n.attendanceDiscardMessage,
    confirmLabel: l10n.commonDiscard,
    destructive: true,
  );
}
