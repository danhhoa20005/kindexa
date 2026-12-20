import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/role_shell_scaffold.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../classrooms/domain/entities/classroom.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../../students/domain/entities/student.dart';
import '../../daily_care_routes.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/teacher_care_bloc.dart';
import '../widgets/care_content_card.dart';
import '../widgets/care_preview_sheet.dart';
import '../widgets/sleep_time_helper.dart';
import '../widgets/student_daily_report_sheet.dart';
import '../widgets/student_note_sheet.dart';
import '../widgets/teacher_care_fields_section.dart';
import '../widgets/teacher_care_students_section.dart';

/// Tab Sổ chăm sóc lớp (`/teacher/care`, `T-07`, `T-08`, `PT-06`):
/// hỗ trợ deep-link `?studentId=<id>&date=<yyyy-MM-dd>` mở thẳng nhật ký riêng của đúng bé trong lớp đang chọn,
/// và dùng `CustomScrollView` + `SliverList.builder` + `BlocSelector` cô lập để gõ văn bản không rebuild danh sách trẻ.
class TeacherCarePage extends StatelessWidget {
  const TeacherCarePage({super.key, this.initialStudentId, this.initialDateKey});

  final String? initialStudentId;
  final String? initialDateKey;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<TeacherCareBloc>(),
    child: TeacherCareView(initialStudentId: initialStudentId, initialDateKey: initialDateKey),
  );
}

/// Nội dung màn soạn sổ lớp (tách riêng để kiểm thử độc lập).
class TeacherCareView extends StatefulWidget {
  const TeacherCareView({super.key, this.initialStudentId, this.initialDateKey});

  final String? initialStudentId;
  final String? initialDateKey;

  @override
  State<TeacherCareView> createState() => _TeacherCareViewState();
}

class _TeacherCareViewState extends State<TeacherCareView> {
  final _ctrls = {for (final f in CareField.values) f: TextEditingController()};
  bool _confirmingClassSwitch = false;
  bool _openingDeepLinkSheet = false;
  String? _pendingStudentId;
  String? _pendingDateKey;

  static String? _cleanParam(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  void initState() {
    super.initState();
    _pendingStudentId = _cleanParam(widget.initialStudentId);
    _pendingDateKey = _cleanParam(widget.initialDateKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<TeacherCareBloc>();
      final id = readSelectedClassroomId(context);
      final nutritionOn = readTenantModuleEnabled(context, TenantModules.nutrition);
      if (id != null && bloc.state.classroomId != id) {
        bloc.add(TeacherCareClassChanged(id, loadDietaryAlerts: nutritionOn));
      } else {
        _sync(bloc.state.draft);
        _tryConsumePendingDeepLink();
      }
    });
  }

  @override
  void didUpdateWidget(covariant TeacherCareView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextStudent = _cleanParam(widget.initialStudentId);
    final nextDate = _cleanParam(widget.initialDateKey);
    var changed = false;
    if (nextStudent != null && nextStudent != _cleanParam(oldWidget.initialStudentId)) {
      _pendingStudentId = nextStudent;
      changed = true;
    }
    if (nextDate != null && nextDate != _cleanParam(oldWidget.initialDateKey)) {
      _pendingDateKey = nextDate;
      changed = true;
    }
    if (changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tryConsumePendingDeepLink();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _sync(CareReportDraft? draft) {
    final content = draft?.content ?? const CareContent();
    for (final f in CareField.values) {
      final v = content.valueOf(f);
      if (_ctrls[f]!.text != v) _ctrls[f]!.text = v;
    }
  }

  void _tryConsumePendingDeepLink() {
    if (!mounted || _openingDeepLinkSheet) return;
    final bloc = context.read<TeacherCareBloc>();
    final state = bloc.state;
    if (state.classroomId == null || state.status != LoadStatus.success) return;

    final pendingDate = _pendingDateKey;
    if (pendingDate != null) {
      _pendingDateKey = null;
      if (SchoolTime.parseDateKey(pendingDate) != null && !state.isDirty && pendingDate != state.dateKey) {
        bloc.add(TeacherCareDateChanged(pendingDate));
        return;
      }
    }

    final targetStudentId = _pendingStudentId;
    if (targetStudentId == null) return;
    _pendingStudentId = null;

    StudentSummary? matched;
    for (final s in state.students) {
      if (s.id == targetStudentId) {
        matched = s;
        break;
      }
    }
    if (matched == null) {
      _clearCareQueryIfMounted();
      return;
    }

    _openingDeepLinkSheet = true;
    final student = matched;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _openingDeepLinkSheet = false;
        return;
      }
      try {
        await _openPersonal(student);
      } finally {
        _openingDeepLinkSheet = false;
        _clearCareQueryIfMounted();
      }
    });
  }

  void _clearCareQueryIfMounted() {
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final uri = GoRouterState.of(context).uri;
    if (uri.path == AppPaths.teacherCare && uri.queryParameters.isNotEmpty) {
      context.go(AppPaths.teacherCare);
    }
  }

  Future<bool> _confirm(String title, String msg, {String? ok, bool danger = false}) =>
      showAppConfirmDialog(context, title: title, message: msg, confirmLabel: ok, destructive: danger);

  void _snack(BuildContext ctx, String msg, {bool error = false}) =>
      ScaffoldMessenger.of(ctx)
          .showSnackBar(SnackBar(content: Text(msg), backgroundColor: error ? Theme.of(ctx).colorScheme.error : null));

  Future<void> _onClassSelected(Classroom room) async {
    if (_confirmingClassSwitch) return;
    final bloc = context.read<TeacherCareBloc>();
    final cur = bloc.state.classroomId;
    if (cur == room.id) return;
    if (cur != null && (bloc.state.submitStatus == SubmitStatus.submitting || bloc.state.hasUnknownWrite)) {
      return selectClassroom(context, cur);
    }
    if (cur != null && bloc.state.isDirty) {
      _confirmingClassSwitch = true;
      final ok = await _confirm(context.l10n.dailyCareChangeClassTitle, context.l10n.dailyCareChangeClassMessage);
      _confirmingClassSwitch = false;
      if (!mounted) return;
      if (!ok) return selectClassroom(context, cur);
    }
    final nutritionOn = readTenantModuleEnabled(context, TenantModules.nutrition);
    bloc.add(TeacherCareClassChanged(room.id, loadDietaryAlerts: nutritionOn));
  }

  Future<void> _onDatePicked(DateTime date) async {
    final key = SchoolTime.dateKey(date);
    final bloc = context.read<TeacherCareBloc>();
    if (bloc.state.submitStatus == SubmitStatus.submitting || bloc.state.hasUnknownWrite) return;
    if (key == bloc.state.dateKey) return;
    if (bloc.state.isDirty) {
      final ok = await _confirm(context.l10n.dailyCareChangeDateTitle, context.l10n.dailyCareChangeDateMessage);
      if (!ok || !mounted) return;
    }
    bloc.add(TeacherCareDateChanged(key));
  }

  Future<void> _openHistory() async {
    final picked = await context.push<String>(DailyCarePaths.teacherHistory);
    final date = picked == null ? null : SchoolTime.parseDateKey(picked);
    if (date != null && mounted) await _onDatePicked(date);
  }

  Future<void> _editNote(StudentSummary s) async {
    final bloc = context.read<TeacherCareBloc>();
    final note = bloc.state.draft?.notes[s.id] ?? '';
    final text = await showStudentNoteSheet(context, studentName: s.fullName, initialNote: note);
    if (text != null && mounted) bloc.add(TeacherCareNoteChanged(s.id, text));
  }

  Future<void> _openPersonal(StudentSummary s, {String? className}) async {
    final state = context.read<TeacherCareBloc>().state;
    final key = state.dateKey ?? SchoolTime.todayKey();
    final nutritionOn = readTenantModuleEnabled(context, TenantModules.nutrition);
    final resolvedClass = (className != null && className.trim().isNotEmpty) ? className : s.className;
    final msg = await showStudentDailyReportSheet(
      context,
      studentId: s.id,
      studentName: s.fullName,
      studentCode: s.studentCode,
      className: resolvedClass,
      dateKey: key,
      dietaryAlert: state.dietaryAlertsByStudent[s.id],
      unverifiedAllergySource: !nutritionOn || state.dietaryAlertsFailure != null,
    );
    if (msg != null && mounted) _snack(context, msg);
  }

  Future<void> _pickSleepTime() async {
    final formatted = await showSleepTimeRangeSheet(context);
    if (formatted == null || !mounted) return;
    final ctrl = _ctrls[CareField.sleep]!;
    final current = ctrl.text.trim();
    final updated = current.isEmpty ? formatted : '$current\n$formatted';
    if (updated.length > kCareFieldMaxLength) {
      _snack(context, context.l10n.dailyCareErrorTooLong);
      return;
    }
    ctrl.text = updated;
    context.read<TeacherCareBloc>().add(TeacherCareFieldChanged(CareField.sleep, updated));
  }

  Future<void> _previewAndSubmit(String className, TeacherCareState state) async {
    final draft = state.draft;
    if (draft == null) return;
    final l10n = context.l10n;
    if (!draft.hasContent) return _snack(context, l10n.dailyCareErrorEmpty);
    if (draft.exceedsLimit) return _snack(context, l10n.dailyCareErrorTooLong);
    final confirmed = await showCarePreviewSheet(
      context,
      className: className,
      draft: draft,
      students: state.students,
      dietaryAlerts: state.dietaryAlerts,
      dietaryAlertsFailure: state.dietaryAlertsFailure,
    );
    if (confirmed && mounted) {
      context.read<TeacherCareBloc>().add(const TeacherCareSubmitted());
    }
  }

  Future<void> _confirmDiscard({required bool popAfter}) async {
    final l10n = context.l10n;
    final ok = await _confirm(
      popAfter ? l10n.commonDiscardTitle : l10n.dailyCareDiscardTitle,
      popAfter ? l10n.commonDiscardMessage : l10n.dailyCareDiscardBody,
      ok: l10n.commonDiscard,
      danger: true,
    );
    if (!ok || !mounted) return;
    context.read<TeacherCareBloc>().add(const TeacherCareDraftDiscarded());
    if (popAfter) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        RoleShellScaffold.maybeNavigateBack(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final separateClass = MediaQuery.sizeOf(context).width < 380 || MediaQuery.textScalerOf(context).scale(16) > 18;
    return MultiBlocListener(
      listeners: [
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) =>
              a.classroomId != b.classroomId ||
              a.dateKey != b.dateKey ||
              (a.status == LoadStatus.loading && b.status == LoadStatus.success) ||
              (a.isDirty && !b.isDirty),
          listener: (_, s) {
            _sync(s.draft);
            _tryConsumePendingDeepLink();
          },
        ),
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) =>
              a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
          listener: (ctx, s) => _snack(ctx, careFailureMessage(ctx.l10n, s.failure!), error: true),
        ),
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus,
          listener: (ctx, s) {
            if (s.submitStatus == SubmitStatus.success) {
              _snack(ctx, s.submitMessage ?? ctx.l10n.dailyCareSubmitSuccess);
            } else if (s.submitStatus == SubmitStatus.failure && s.submitFailure != null && !s.hasUnknownWrite) {
              _snack(ctx, careFailureMessage(ctx.l10n, s.submitFailure!), error: true);
            }
          },
        ),
      ],
      child: BlocSelector<TeacherCareBloc, TeacherCareState, ({bool dirty, bool writeLocked})>(
        selector: (s) =>
            (dirty: s.isDirty, writeLocked: s.submitStatus == SubmitStatus.submitting || s.hasUnknownWrite),
        builder: (context, guard) => PopScope(
          canPop: !guard.dirty && !guard.writeLocked,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !guard.writeLocked && guard.dirty) _confirmDiscard(popAfter: true);
          },
          child: Scaffold(
            appBar: AppBar(
              toolbarHeight: MediaQuery.textScalerOf(context).scale(16) > 20
                  ? MediaQuery.textScalerOf(context).scale(48)
                  : kToolbarHeight,
              title: Text(l10n.dailyCareTeacherTitle, maxLines: 3),
              actions: [
                if (!separateClass) const ClassSwitcher(),
                IconButton(
                  tooltip: l10n.dailyCareHistoryTitle,
                  onPressed: _openHistory,
                  icon: const Icon(Icons.history_rounded),
                ),
              ],
            ),
            body: ClassScope(
              onChanged: _onClassSelected,
              builder: (context, room) => _buildCareShell(context, room, separateClass),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCareShell(BuildContext context, Classroom room, bool separateClass) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<TeacherCareBloc>();
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return Column(
      children: [
        if (separateClass)
          AppResponsiveFrame(
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xxs),
              child: const Align(
                alignment: Alignment.centerLeft,
                child: IntrinsicWidth(child: ClassSwitcher(maxWidth: null)),
              ),
            ),
          ),
        Expanded(
          child: BlocBuilder<TeacherCareBloc, TeacherCareState>(
            buildWhen: (a, b) => a.status != b.status || a.failure != b.failure || a.classroomId != b.classroomId,
            builder: (context, state) => AsyncContent(
              status: state.status,
              failure: state.failure,
              onRetry: () => bloc.add(const TeacherCareRefreshed()),
              onRefresh: () async {
                bloc.add(const TeacherCareRefreshed());
                await awaitBlocIdle(bloc, (s) => s.status.isBusy);
              },
              builder: (ctx) => _buildScroll(ctx, room: room, today: today),
            ),
          ),
        ),
        BlocSelector<
          TeacherCareBloc,
          TeacherCareState,
          ({
            bool hasContent,
            bool hasDraftInput,
            bool busy,
            bool isDirty,
            SubmitStatus submitStatus,
            bool hasUnknownWrite,
          })
        >(
          selector: (s) => (
            hasContent: s.status.hasContent,
            hasDraftInput: s.draft?.hasContent ?? false,
            busy: s.submitStatus == SubmitStatus.submitting,
            isDirty: s.isDirty,
            submitStatus: s.submitStatus,
            hasUnknownWrite: s.hasUnknownWrite,
          ),
          builder: (context, footer) {
            if (!footer.hasContent) return const SizedBox.shrink();
            final LucianActionButtonPhase phase;
            if (footer.busy) {
              phase = LucianActionButtonPhase.busy;
            } else if (!footer.isDirty && footer.submitStatus == SubmitStatus.success) {
              phase = LucianActionButtonPhase.done;
            } else {
              phase = LucianActionButtonPhase.idle;
            }
            return DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
              ),
              child: SafeArea(
                top: false,
                child: AppResponsiveFrame(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!footer.hasDraftInput)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                            child: Text(
                              l10n.dailyCareFooterEmptyHint,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ),
                        LucianMorphActionButton(
                          label: l10n.dailyCarePreview,
                          icon: Icons.visibility_outlined,
                          phase: phase,
                          onPressed: footer.hasUnknownWrite
                              ? null
                              : () => _previewAndSubmit(room.name, context.read<TeacherCareBloc>().state),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildScroll(BuildContext ctx, {required Classroom room, required DateTime today}) {
    final l10n = ctx.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(ctx).width);
    final nutritionOn = isTenantModuleEnabled(ctx, TenantModules.nutrition);

    return AppResponsiveFrame(
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.sm),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BlocSelector<TeacherCareBloc, TeacherCareState, Failure?>(
                    selector: (s) => s.hasUnknownWrite ? s.submitFailure : null,
                    builder: (context, unknownFailure) {
                      if (unknownFailure == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppUnknownWriteState(
                          title: l10n.attendanceUnknownSaveTitle,
                          message: unknownFailure is TimeoutFailure
                              ? l10n.errorTimeoutMutation
                              : l10n.acctUnknownWriteFallback,
                          reconcileLabel: l10n.attendanceReloadStatus,
                          onReconcile: () => ctx.read<TeacherCareBloc>().add(const TeacherCareRefreshed()),
                        ),
                      );
                    },
                  ),
                  BlocSelector<TeacherCareBloc, TeacherCareState, String?>(
                    selector: (s) => s.dateKey,
                    builder: (_, dateKey) => AppDateSelector(
                      date: SchoolTime.parseDateKey(dateKey) ?? today,
                      first: DateTime(today.year - 1),
                      last: today,
                      onChanged: _onDatePicked,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  BlocSelector<
                    TeacherCareBloc,
                    TeacherCareState,
                    ({
                      CareContent content,
                      int notesCount,
                      bool isDirty,
                      bool submitting,
                      ClassCareReport? existingReport,
                      DateTime? lastUpdated,
                    })
                  >(
                    selector: (s) => (
                      content: s.draft?.content ?? const CareContent(),
                      notesCount: s.draft?.nonEmptyNotes.length ?? 0,
                      isDirty: s.isDirty,
                      submitting: s.submitStatus == SubmitStatus.submitting || s.hasUnknownWrite,
                      existingReport: s.existingReport,
                      lastUpdated: s.lastUpdated,
                    ),
                    builder: (_, header) => TeacherCareStatusHeader(
                      content: header.content,
                      notesCount: header.notesCount,
                      isDirty: header.isDirty,
                      submitting: header.submitting,
                      existingReport: header.existingReport,
                      lastUpdated: header.lastUpdated,
                      onDiscard: () => _confirmDiscard(popAfter: false),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  BlocSelector<
                    TeacherCareBloc,
                    TeacherCareState,
                    ({
                      bool submitting,
                      ClassroomDietaryAlerts? alerts,
                      Failure? alertsFailure,
                      List<StudentSummary> students,
                    })
                  >(
                    selector: (s) => (
                      submitting: s.submitStatus == SubmitStatus.submitting || s.hasUnknownWrite,
                      alerts: s.dietaryAlerts,
                      alertsFailure: s.dietaryAlertsFailure,
                      students: s.students,
                    ),
                    builder: (_, fields) => TeacherCareFieldsSection(
                      controllers: _ctrls,
                      submitting: fields.submitting,
                      dietaryAlerts: fields.alerts,
                      dietaryAlertsFailure: fields.alertsFailure,
                      unverifiedAllergySource: !nutritionOn,
                      studentNamesById: {for (final s in fields.students) s.id: s.fullName},
                      onRetryAlerts: () => ctx.read<TeacherCareBloc>().add(const TeacherCareRefreshed()),
                      onFieldChanged: (f, v) => ctx.read<TeacherCareBloc>().add(TeacherCareFieldChanged(f, v)),
                      onPickSleepTime: _pickSleepTime,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  BlocSelector<TeacherCareBloc, TeacherCareState, int>(
                    selector: (s) => s.draft?.nonEmptyNotes.length ?? 0,
                    builder: (_, count) => TeacherCareStudentsHeader(activeCount: count),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.lg),
            sliver: TeacherCareStudentsSliver(
              onRetryStudents: () => ctx.read<TeacherCareBloc>().add(const TeacherCareRefreshed()),
              onEditNote: _editNote,
              onOpenPersonalReport: (student) => _openPersonal(student, className: room.name),
            ),
          ),
        ],
      ),
    );
  }
}
