import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../classrooms/domain/entities/classroom.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/pickup_otp_reconciliation_memory.dart';
import '../bloc/teacher_pickup_bloc.dart';
import '../widgets/handover_verification_sheet.dart';
import '../widgets/pickup_record_card.dart';
import '../widgets/teacher_pickup_otp_sheet.dart';
import '../widgets/teacher_roster_tile.dart';

/// Màn bàn giao trả trẻ giáo viên (`/teacher/pickups`, T06) tối giản trên điện thoại:
/// viền Xanh lá (đã đến) / Đỏ (chưa đến), danh sách bàn giao an toàn + [LucianMorphActionButton] (#438).
///
/// SECURITY: TUYỆT ĐỐI KHÔNG optimistic update; chỉ đổi trạng thái trẻ sau khi server xác nhận.
class TeacherPickupPage extends StatelessWidget {
  const TeacherPickupPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => sl<TeacherPickupBloc>(), child: const TeacherPickupView());
}

/// Nội dung màn trả trẻ của giáo viên (tách riêng để kiểm thử bằng MockBloc).
class TeacherPickupView extends StatefulWidget {
  const TeacherPickupView({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  State<TeacherPickupView> createState() => _TeacherPickupViewState();
}

class _TeacherPickupViewState extends State<TeacherPickupView> with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  String _observedTodayKey = '';
  bool _showSearch = false;

  DateTime _nowInstant() => (widget.clock ?? DateTime.now)();

  String _todayKey() => SchoolTime.todayKey(_nowInstant());

  @override
  void initState() {
    super.initState();
    _observedTodayKey = _todayKey();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = mounted ? readSelectedClassroomId(context) : null;
      if (id != null) context.read<TeacherPickupBloc>().add(TeacherPickupClassChanged(id));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final nextToday = _todayKey();
      if (nextToday != _observedTodayKey) {
        setState(() => _observedTodayKey = nextToday);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  void _snack(BuildContext ctx, String msg, {bool error = false, SnackBarAction? action}) => ScaffoldMessenger.of(ctx)
      .showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: error ? Theme.of(ctx).colorScheme.error : null, action: action),
      );

  Future<void> _refresh() async {
    final bloc = context.read<TeacherPickupBloc>()..add(const TeacherPickupRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _startHandover(PickupRosterItem item) async {
    if (!context.read<TeacherPickupBloc>().state.canMutate(_todayKey())) return;
    var switchToOtp = false;
    final req = await showHandoverVerificationSheet(context, item: item, onVerifyOtp: () => switchToOtp = true);
    if (!mounted) return;
    if (switchToOtp) {
      await _openOtpForStudent(item);
      return;
    }
    if (req != null) context.read<TeacherPickupBloc>().add(TeacherPickupHandoverSubmitted(req));
  }

  Future<void> _openOtpForStudent(PickupRosterItem item) async {
    if (!context.read<TeacherPickupBloc>().state.canMutate(_todayKey())) return;
    final verified = await showTeacherPickupOtpSheet(
      context,
      preselected: item,
      onReconcile: () {
        if (mounted) context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed());
      },
    );
    if (verified != null && mounted) {
      context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed());
      _snack(context, context.l10n.pickupsOtpVerifiedSuccess);
    }
  }

  Future<void> _confirmAbsentException(TeacherHandoverRequest req, String? serverMsg) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.pickupsAbsentConfirmTitle,
      message: (serverMsg != null && serverMsg.trim().isNotEmpty)
          ? serverMsg
          : l10n.pickupsAbsentConfirmMessage(req.studentName),
      confirmLabel: l10n.pickupsAbsentConfirmAction,
      destructive: true,
    );
    if (!mounted) return;
    context.read<TeacherPickupBloc>().add(
      ok
          ? TeacherPickupHandoverSubmitted(req.copyWith(forceAbsentHandover: true))
          : const TeacherPickupAbsentConfirmationDismissed(),
    );
  }

  Future<void> _startUndo(PickupRosterItem item) async {
    if (!context.read<TeacherPickupBloc>().state.canMutate(_todayKey())) return;
    final id = item.confirmedPickupId;
    if (id == null || id.isEmpty) return;
    final l10n = context.l10n;
    final reason = await showAppReasonDialog(
      context,
      title: l10n.pickupsUndoTitle,
      message: l10n.pickupsUndoMessage,
      label: l10n.pickupsUndoReasonLabel,
      confirmLabel: l10n.pickupsUndoAction,
      required: true,
    );
    if (reason != null && mounted) {
      context.read<TeacherPickupBloc>().add(TeacherPickupUndoRequested(pickupId: id, reason: reason));
    }
  }

  Future<void> _openOtpVerification() async {
    if (!context.read<TeacherPickupBloc>().state.canMutate(_todayKey())) return;
    final verified = await showTeacherPickupOtpSheet(
      context,
      onReconcile: () {
        if (mounted) context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed());
      },
    );
    if (verified != null && mounted) {
      context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed());
      _snack(context, context.l10n.pickupsOtpVerifiedSuccess);
    }
  }

  void _onActionChanged(BuildContext ctx, TeacherPickupState state) {
    final l10n = ctx.l10n;
    if (state.actionStatus == SubmitStatus.success) {
      return _snack(
        ctx,
        AppLocale.serverMessageOr(state.actionMessage, l10n.pickupsHandoverSuccess, locale: l10n.localeName),
      );
    }
    if (state.actionStatus != SubmitStatus.failure || state.actionFailure == null) return;
    final serverMsg = AppLocale.serverMessageOr(state.actionFailure!.message, '', locale: l10n.localeName);
    final msg = state.hasPendingWrite
        ? l10n.pickupsUnknownOutcomeMessage
        : state.conflictReloaded
        ? (serverMsg.isNotEmpty ? '$serverMsg\n${l10n.pickupsConflictReloaded}' : l10n.pickupsConflictReloaded)
        : pickupFailureMessage(l10n, state.actionFailure!);
    _snack(
      ctx,
      msg,
      error: true,
      action: state.hasPendingWrite
          ? SnackBarAction(
              label: ctx.l10n.pickupsReloadCheck,
              textColor: Theme.of(ctx).colorScheme.onError,
              onPressed: () => ctx.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed()),
            )
          : null,
    );
  }

  void _closeSearch() {
    setState(() => _showSearch = false);
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    final bloc = context.read<TeacherPickupBloc>();
    if (bloc.state.searchQuery.isNotEmpty) {
      bloc.add(const TeacherPickupSearchChanged(''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textSize = MediaQuery.textScalerOf(context).scale(16);
    final separateClass = MediaQuery.sizeOf(context).width < 440 || textSize > 19;
    final chatModuleEnabled = isTenantModuleEnabled(context, TenantModules.chat);
    final hasActiveSearch = context.select<TeacherPickupBloc, bool>((b) => b.state.searchQuery.trim().isNotEmpty);
    final searchOpen = _showSearch || hasActiveSearch;
    return MultiBlocListener(
      listeners: [
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) => a.pendingAbsentRequest != b.pendingAbsentRequest && b.pendingAbsentRequest != null,
          listener: (_, s) => _confirmAbsentException(s.pendingAbsentRequest!, s.absentConflictMessage),
        ),
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) =>
              a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
          listener: (ctx, s) => _snack(ctx, pickupFailureMessage(ctx.l10n, s.failure!), error: true),
        ),
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) =>
              (b.status == LoadStatus.success || b.status == LoadStatus.empty) &&
              b.failure == null &&
              b.classRoster != null &&
              (a.status.isBusy || a.lastUpdated != b.lastUpdated || a.classRoster != b.classRoster),
          listener: (_, s) {
            if (s.isReadOnlyDate(_todayKey())) return;
            PickupOtpReconciliationMemory.clearForRosterStudents({for (final item in s.roster) item.studentId});
            for (final item in s.roster) {
              final hasActiveOrCompletedPickup =
                  item.hasActiveSchedule ||
                  item.departed ||
                  item.confirmedPickup != null ||
                  (item.confirmedPickupId?.isNotEmpty ?? false);
              if (hasActiveOrCompletedPickup) {
                TeacherPickupOtpSessionMemory.remove(item.studentId);
              }
            }
          },
        ),
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) => a.hasPendingWrite && !b.hasPendingWrite && b.reconciledWriteNotCommitted,
          listener: (ctx, _) => _snack(ctx, ctx.l10n.attendanceSaveUnknown),
        ),
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) => a.actionStatus != b.actionStatus,
          listener: _onActionChanged,
        ),
      ],
      child: PopScope(
        canPop: !searchOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && searchOpen) {
            _closeSearch();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: textSize > 22 ? textSize * 2.8 : kToolbarHeight,
            title: Text(l10n.pickupsTeacherTitle, maxLines: 3),
            actions: [
              IconButton(
                tooltip: l10n.commonSearch,
                icon: Icon(searchOpen ? Icons.close_rounded : Icons.search_rounded),
                onPressed: () {
                  if (searchOpen) {
                    _closeSearch();
                  } else {
                    setState(() => _showSearch = true);
                  }
                },
              ),
              BlocBuilder<TeacherPickupBloc, TeacherPickupState>(
                buildWhen: (a, b) =>
                    a.selectedDate != b.selectedDate || a.classRoster?.pickupDate != b.classRoster?.pickupDate,
                builder: (ctx, s) {
                  final todayKey = _todayKey();
                  final activeDateKey = s.effectiveDateKey(todayKey);
                  final activeDate = SchoolTime.parseDateKey(activeDateKey) ?? SchoolTime.now(_nowInstant());
                  final todayDate = SchoolTime.parseDateKey(todayKey) ?? SchoolTime.now(_nowInstant());
                  return IconButton(
                    tooltip: Formatters.dateKeyDisplay(activeDateKey),
                    icon: const Icon(Icons.calendar_month_outlined),
                    onPressed: () async {
                      final picked = await pickAppDate(
                        ctx,
                        initial: activeDate.isAfter(todayDate) ? todayDate : activeDate,
                        first: DateTime(todayDate.year - 1),
                        last: todayDate,
                      );
                      if (picked != null && ctx.mounted) {
                        ctx.read<TeacherPickupBloc>().add(TeacherPickupDateChanged(SchoolTime.dateKey(picked)));
                      }
                    },
                  );
                },
              ),
              if (!separateClass) const ClassSwitcher(maxWidth: 132),
            ],
          ),
          body: ClassScope(
            onChanged: (room) {
              final bloc = context.read<TeacherPickupBloc>();
              final cur = bloc.state.classroomId;
              if (cur != null && cur != room.id && bloc.state.actionStatus == SubmitStatus.submitting) {
                selectClassroom(context, cur);
                return;
              }
              _searchController.clear();
              bloc.add(TeacherPickupClassChanged(room.id));
            },
            builder: (context, room) {
              return BlocBuilder<TeacherPickupBloc, TeacherPickupState>(
                builder: (context, state) {
                  final synced = state.classroomId == null || state.classroomId == room.id;
                  final effectiveStatus = synced ? state.status : LoadStatus.loading;
                  final todayKey = _todayKey();
                  final activeDateKey = state.effectiveDateKey(todayKey);
                  final isToday = !state.isReadOnlyDate(todayKey);
                  final canMutate = synced && state.canMutate(todayKey);
                  final activeDate = SchoolTime.parseDateKey(activeDateKey) ?? SchoolTime.now(_nowInstant());
                  final todayDate = SchoolTime.parseDateKey(todayKey) ?? SchoolTime.now(_nowInstant());
                  final busy = state.actionStatus == SubmitStatus.submitting;
                  final phase = busy
                      ? LucianActionButtonPhase.busy
                      : state.actionStatus == SubmitStatus.success
                      ? LucianActionButtonPhase.done
                      : LucianActionButtonPhase.idle;
                  final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
                  return Column(
                    children: [
                      if (separateClass)
                        AppResponsiveFrame(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, 0),
                            child: const Align(
                              alignment: Alignment.centerLeft,
                              child: IntrinsicWidth(child: ClassSwitcher(maxWidth: null)),
                            ),
                          ),
                        ),
                      if (!state.status.hasContent &&
                          (state.status == LoadStatus.empty || state.status == LoadStatus.failure))
                        AppResponsiveFrame(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                            child: Column(
                              children: [
                                AppDateSelector(
                                  date: activeDate.isAfter(todayDate) ? todayDate : activeDate,
                                  first: DateTime(todayDate.year - 1),
                                  last: todayDate,
                                  onChanged: (picked) => context.read<TeacherPickupBloc>().add(
                                    TeacherPickupDateChanged(SchoolTime.dateKey(picked)),
                                  ),
                                ),
                                if (!isToday) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  AppNoticeBanner(
                                    message: l10n.rdPickupPastDateReadOnly,
                                    tone: StatusTone.info,
                                    icon: Icons.history_rounded,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      Expanded(
                        child: AsyncContent(
                          status: effectiveStatus,
                          failure: state.failure,
                          onRetry: () => context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed()),
                          onRefresh: _refresh,
                          emptyTitle: l10n.pickupsRosterEmpty,
                          emptyIcon: Icons.directions_walk_outlined,
                          lastUpdated: state.lastUpdated,
                          builder: (rosterCtx) => AppResponsiveFrame(
                            child: _buildRosterBody(
                              rosterCtx,
                              room: room,
                              state: state,
                              busy: busy,
                              chatModuleEnabled: chatModuleEnabled,
                            ),
                          ),
                        ),
                      ),
                      if (state.status.hasContent && isToday)
                        SafeArea(
                          top: false,
                          child: AppResponsiveFrame(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.xs),
                              child: LucianMorphActionButton(
                                label: l10n.pickupsOtpTitle,
                                icon: Icons.pin_outlined,
                                phase: phase,
                                onPressed: canMutate ? _openOtpVerification : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRosterBody(
    BuildContext ctx, {
    required Classroom room,
    required TeacherPickupState state,
    required bool busy,
    required bool chatModuleEnabled,
  }) {
    final l10n = ctx.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(ctx).width);
    final items = state.visibleRoster;
    final todayKey = _todayKey();
    final activeDateKey = state.effectiveDateKey(todayKey);
    final isToday = !state.isReadOnlyDate(todayKey);
    final isStaleDefaultToday = state.selectedDate.isEmpty && state.isStaleRosterDate(todayKey);
    final canMutate = (state.classroomId == null || state.classroomId == room.id) && state.canMutate(todayKey);
    Widget chip(PickupRosterFilter f, String label, int count) => Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: AppFilterChip(
        compact: true,
        label: label,
        count: count,
        selected: state.filter == f,
        onSelected: (_) => ctx.read<TeacherPickupBloc>().add(TeacherPickupFilterChanged(f)),
      ),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.lg),
      children: [
        if (!isToday) ...[
          AppNoticeBanner(
            title: Formatters.dateKeyDisplay(activeDateKey),
            message: l10n.rdPickupPastDateReadOnly,
            tone: isStaleDefaultToday ? StatusTone.warning : StatusTone.info,
            icon: Icons.history_rounded,
            actionLabel: isStaleDefaultToday ? l10n.pickupsReloadCheck : null,
            onAction: isStaleDefaultToday
                ? () => ctx.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed())
                : null,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (state.hasPendingWrite) ...[_buildSafetyAlert(ctx), const SizedBox(height: AppSpacing.xs)],
        if (MediaQuery.textScalerOf(ctx).scale(1) < 1.35)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                chip(PickupRosterFilter.all, l10n.classroomsFilterAll, state.totalCount),
                chip(PickupRosterFilter.waiting, l10n.pickupsFilterWaiting, state.waitingCount),
                chip(PickupRosterFilter.departed, l10n.pickupsFilterDeparted, state.departedCount),
                if (state.unmarkedCount > 0 || state.filter == PickupRosterFilter.unmarked)
                  chip(PickupRosterFilter.unmarked, l10n.pickupsFilterUnmarked, state.unmarkedCount),
                if (state.absentCount > 0 || state.filter == PickupRosterFilter.absent)
                  chip(PickupRosterFilter.absent, l10n.pickupsFilterAbsent, state.absentCount),
              ],
            ),
          )
        else
          Wrap(
            runSpacing: AppSpacing.xxs,
            children: [
              chip(PickupRosterFilter.all, l10n.classroomsFilterAll, state.totalCount),
              chip(PickupRosterFilter.waiting, l10n.pickupsFilterWaiting, state.waitingCount),
              chip(PickupRosterFilter.departed, l10n.pickupsFilterDeparted, state.departedCount),
              if (state.unmarkedCount > 0 || state.filter == PickupRosterFilter.unmarked)
                chip(PickupRosterFilter.unmarked, l10n.pickupsFilterUnmarked, state.unmarkedCount),
              if (state.absentCount > 0 || state.filter == PickupRosterFilter.absent)
                chip(PickupRosterFilter.absent, l10n.pickupsFilterAbsent, state.absentCount),
            ],
          ),
        AppExpandableBar(
          expanded: _showSearch || state.searchQuery.trim().isNotEmpty,
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: AppSearchBar(
            controller: _searchController,
            hint: l10n.pickupsSearchHint,
            onChanged: (q) => ctx.read<TeacherPickupBloc>().add(TeacherPickupSearchChanged(q)),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (items.isEmpty)
          AppEmptyState(title: l10n.pickupsRosterEmpty, icon: Icons.person_search_outlined)
        else
          ..._buildGroupedRosterTiles(
            ctx,
            items: items,
            state: state,
            busy: busy,
            canMutate: canMutate,
            isToday: isToday,
            chatModuleEnabled: chatModuleEnabled,
          ),
      ],
    );
  }

  int _groupKeyFor(PickupRosterItem item) {
    if (item.departed) return 2;
    if (item.isPresent) return 0;
    return 1;
  }

  List<Widget> _buildGroupedRosterTiles(
    BuildContext ctx, {
    required List<PickupRosterItem> items,
    required TeacherPickupState state,
    required bool busy,
    required bool canMutate,
    required bool isToday,
    required bool chatModuleEnabled,
  }) {
    final l10n = ctx.l10n;
    final theme = Theme.of(ctx);
    final distinctGroups = {for (final i in items) _groupKeyFor(i)};
    final canChat = chatModuleEnabled && GoRouter.maybeOf(ctx) != null;
    final showGroupLabels =
        state.filter == PickupRosterFilter.all && state.searchQuery.trim().isEmpty && distinctGroups.length > 1;
    final out = <Widget>[];
    int? lastGroup;
    for (final item in items) {
      final group = _groupKeyFor(item);
      if (showGroupLabels && group != lastGroup) {
        final groupCount = items.where((e) => _groupKeyFor(e) == group).length;
        final groupTitle = switch (group) {
          0 => '${l10n.pickupsFilterWaiting} ($groupCount)',
          2 => '${l10n.pickupsFilterDeparted} ($groupCount)',
          _ => '${l10n.statusAbsent} / ${l10n.pickupsFilterUnmarked} ($groupCount)',
        };
        out.add(
          Padding(
            padding: EdgeInsets.only(top: lastGroup == null ? 2 : AppSpacing.xs + 2, bottom: AppSpacing.xxs, left: 2),
            child: Text(
              groupTitle,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
        lastGroup = group;
      }
      out
        ..add(
          TeacherRosterTile(
            item: item,
            busy: busy,
            locked: !canMutate,
            readOnly: !isToday,
            allowUndo: isToday && item.canUndo,
            onHandover: () => _startHandover(item),
            onUndo: () => _startUndo(item),
            onMessageParent: (!item.departed && canChat)
                ? () {
                    final id = Uri.encodeComponent(item.studentId);
                    final name = Uri.encodeComponent(item.fullName);
                    ctx.push('${ChatPaths.teacherContacts}?studentId=$id&studentName=$name&q=$name');
                  }
                : null,
          ),
        )
        ..add(const SizedBox(height: AppSpacing.xs));
    }
    return out;
  }

  Widget _buildSafetyAlert(BuildContext ctx) {
    final l10n = ctx.l10n;
    final state = ctx.read<TeacherPickupBloc>().state;
    final canAcknowledge = state.pendingWriteReadSucceeded || (state.pendingWrite?.classroomId.isEmpty ?? false);
    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.error_outline_rounded,
      title: l10n.pickupsSafetyReloadTitle,
      message: l10n.pickupsUnknownOutcomeMessage,
      dismissible: false,
      action: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          TextButton.icon(
            onPressed: () => ctx.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed()),
            icon: const Icon(Icons.refresh, size: 16),
            label: Text(l10n.pickupsReloadCheck),
          ),
          if (canAcknowledge)
            TextButton.icon(
              onPressed: () => ctx.read<TeacherPickupBloc>().add(const TeacherPickupPendingWriteAcknowledged()),
              icon: const Icon(Icons.fact_check_outlined, size: 16),
              label: Text(l10n.acctConfirmLedgerReconciled),
            ),
        ],
      ),
    );
  }
}
