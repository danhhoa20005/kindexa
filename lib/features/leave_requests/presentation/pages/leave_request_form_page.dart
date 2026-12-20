import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/leave_request.dart';
import '../bloc/leave_request_form_bloc.dart';
import '../bloc/leave_request_list_bloc.dart';

/// `/parent/leave-requests/new` — tạo đơn xin nghỉ cho con đang chọn. Thành công → pop(true).
class LeaveRequestFormPage extends StatelessWidget {
  const LeaveRequestFormPage({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.leaveRequestsNewTitle)),
      body: ChildScope(
        builder: (context, child) => BlocProvider(
          key: ValueKey('leave-bloc-${child.id}'),
          create: (_) => sl<LeaveRequestFormBloc>(),
          child: _LeaveRequestForm(key: ValueKey(child.id), child: child, clock: clock),
        ),
      ),
    );
  }
}

class _LeaveRequestForm extends StatefulWidget {
  const _LeaveRequestForm({super.key, required this.child, this.clock});

  final StudentSummary child;
  final DateTime Function()? clock;

  @override
  State<_LeaveRequestForm> createState() => _LeaveRequestFormState();
}

class _LeaveRequestFormState extends State<_LeaveRequestForm> {
  final _reason = TextEditingController();
  DateTime get _today => LeaveRequestDraft.dateOnly(SchoolTime.now(widget.clock?.call()));
  late final DateTime _initialSchoolDay = LeaveRequestDraft.defaultSchoolDay(_today);
  late DateTime _startDate = _initialSchoolDay;
  late DateTime _endDate = _startDate;
  bool _showErrors = false;
  bool _isReviewOpen = false;

  bool get _dirty => _reason.text.trim().isNotEmpty || _startDate != _initialSchoolDay || _endDate != _initialSchoolDay;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await pickAppDate(context, initial: _startDate, first: _today);
    if (picked == null || !mounted) return;
    final date = LeaveRequestDraft.dateOnly(picked);
    setState(() {
      _startDate = date;
      if (_endDate.isBefore(date)) _endDate = date;
    });
  }

  Future<void> _pickEndDate() async {
    final picked = await pickAppDate(
      context,
      initial: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      first: _startDate,
    );
    if (picked == null || !mounted) return;
    setState(() => _endDate = LeaveRequestDraft.dateOnly(picked));
  }

  static DateTime _nextSchoolDayAfter(DateTime base) {
    var cursor = DateTime(base.year, base.month, base.day + 1);
    while (cursor.weekday == DateTime.saturday || cursor.weekday == DateTime.sunday) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return cursor;
  }

  void _applyDateRange(DateTime start, DateTime end) {
    setState(() {
      _startDate = start;
      _endDate = end;
    });
  }

  String? _dateValidationError(BuildContext context) {
    if (!LeaveRequestDraft.isValidDateOrder(_startDate, _endDate)) {
      return context.l10n.leaveRequestsDateOrderError;
    }
    final schoolDays = LeaveRequestDraft.countSchoolWeekdays(_startDate, _endDate);
    if (schoolDays == 0) {
      return context.l10n.leaveRequestsNoSchoolDayError;
    }
    if (schoolDays > LeaveRequestDraft.maxSchoolDays) {
      return context.l10n.leaveRequestsMaxDaysError;
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isReviewOpen) return;
    FocusScope.of(context).unfocus();
    final today = _today;
    final draft = LeaveRequestDraft(
      studentId: widget.child.id,
      startDate: _startDate,
      endDate: _endDate,
      reason: _reason.text,
    );
    if (!draft.isValidFor(today)) {
      setState(() => _showErrors = true);
      return;
    }
    _isReviewOpen = true;
    final bool? confirmed;
    try {
      confirmed = await _showReviewSheet(draft);
    } finally {
      _isReviewOpen = false;
    }
    if (confirmed == true && mounted) {
      final activeId = context.read<ChildSelectorBloc>().state.selectedId;
      if (activeId != null && activeId != widget.child.id) return;
      context.read<LeaveRequestFormBloc>().add(LeaveRequestSubmitted(draft));
    }
  }

  Future<bool?> _showReviewSheet(LeaveRequestDraft draft) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final schoolDays = LeaveRequestDraft.countSchoolWeekdays(draft.startDate, draft.endDate);
    final startText = Formatters.date(draft.startDate, locale);
    final endText = Formatters.date(draft.endDate, locale);
    final dateSummary = LeaveRequestDraft.dateOnly(draft.startDate) == LeaveRequestDraft.dateOnly(draft.endDate)
        ? startText
        : l10n.leaveRequestsDateRange(startText, endText);
    final nowSchool = SchoolTime.now(widget.clock?.call());
    final isSameDayPastCutoff = LeaveRequestDraft.dateOnly(draft.startDate) == _today && nowSchool.hour >= 8;

    return showLucianBottomSheet<bool>(
      context,
      expandable: false,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.ptUpLeaveReviewTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (isSameDayPastCutoff) ...[
                LucianInlineAlert(
                  tone: LucianAlertTone.warning,
                  icon: Icons.access_time_filled_rounded,
                  title: PureL10n.pCoreLeavePastCutoffTitle(locale),
                  message: PureL10n.pCoreLeavePastCutoffHint(locale),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              InfoRow(icon: Icons.child_care_outlined, label: l10n.studentsSwitchChild, value: widget.child.fullName),
              if (widget.child.className.isNotEmpty)
                InfoRow(icon: Icons.groups_outlined, label: l10n.attendanceTeacherTitle, value: widget.child.className),
              InfoRow(
                icon: Icons.calendar_today_outlined,
                label: l10n.leaveRequestsStartDate,
                value: '$dateSummary (${l10n.attendanceDaysCount(schoolDays)})',
              ),
              InfoRow(icon: Icons.notes_rounded, label: l10n.leaveRequestsReason, value: draft.reason.trim()),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.ptUpLeaveConfirmSubmit,
                icon: Icons.send_rounded,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n.commonCancel,
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.commonDiscardTitle,
      message: l10n.commonDiscardMessage,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (discard && mounted) context.pop(false);
  }

  String _resolveError(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    // NOTE: 409 trùng ngày ưu tiên thông điệp server khi ở tiếng Việt; ở tiếng Anh dùng bản dịch chuẩn.
    if (failure is ConflictFailure) {
      return AppLocale.serverMessageOr(failure.message, l10n.errorConflict, locale: l10n.localeName);
    }
    return failureMessage(l10n, failure);
  }

  static bool _isUnknownWriteFailure(Failure? failure) => failure is TimeoutFailure || failure is NetworkFailure;

  void _reconcileUnknownWrite(BuildContext context) {
    context.read<LeaveRequestFormBloc>().add(const LeaveRequestFormUnknownWriteCleared());
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop(false);
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
      return;
    }
    try {
      context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed());
    } on ProviderNotFoundException {
      // NOTE: màn biểu mẫu dựng độc lập trong widget test không bọc Navigator/LeaveRequestListBloc.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final dateError = _dateValidationError(context);

    return BlocConsumer<LeaveRequestFormBloc, LeaveRequestFormState>(
      listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
      listener: (context, state) {
        if (state.status == SubmitStatus.success) {
          showLucianPopupToast(context, message: l10n.leaveRequestsSubmitted, tone: LucianToastTone.success);
          context.pop(true);
        }
        if (state.status == SubmitStatus.failure && state.failure != null && !_isUnknownWriteFailure(state.failure)) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_resolveError(context, state.failure!))));
        }
      },
      builder: (context, state) {
        final hasUnknownWrite = state.status == SubmitStatus.failure && _isUnknownWriteFailure(state.failure);
        final locked = state.isSubmitting || hasUnknownWrite;
        final calendarTomorrow = DateTime(_today.year, _today.month, _today.day + 1);
        final firstSchoolDay = LeaveRequestDraft.defaultSchoolDay(_today);
        final secondSchoolDay = _nextSchoolDayAfter(firstSchoolDay);
        final datePresets = <(String, DateTime, DateTime)>[
          if (_today.weekday <= DateTime.friday) (l10n.ptFastLeavePresetToday, _today, _today),
          if (calendarTomorrow.weekday <= DateTime.friday)
            (l10n.ptFastLeavePresetTomorrow, calendarTomorrow, calendarTomorrow),
          (l10n.ptFastLeavePresetTwoDays, firstSchoolDay, secondSchoolDay),
        ];
        final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
        return PopScope(
          canPop: !locked && (!_dirty || state.status == SubmitStatus.success),
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !locked) _confirmDiscard();
          },
          child: AppResponsiveFrame.form(
            child: ListView(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
              children: [
                if (hasUnknownWrite) ...[
                  AppUnknownWriteState(
                    title: l10n.acctUnknownWriteTitle,
                    message: l10n.acctUnknownWriteFallback,
                    reconcileLabel: l10n.attendanceReloadStatus,
                    onReconcile: () => _reconcileUnknownWrite(context),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(l10n.leaveRequestsForChild(widget.child.fullName), style: theme.textTheme.titleMedium),
                if (widget.child.className.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    widget.child.className,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    for (final (String label, DateTime s, DateTime e) in datePresets)
                      AppFilterChip(
                        label: label,
                        selected: _startDate == s && _endDate == e,
                        onSelected: locked ? null : (_) => _applyDateRange(s, e),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stackDates = constraints.maxWidth < 340 || MediaQuery.textScalerOf(context).scale(1) >= 1.4;
                    final startCard = _DateFieldCard(
                      label: l10n.leaveRequestsStartDate,
                      value: Formatters.date(_startDate, locale),
                      enabled: !locked,
                      onTap: _pickStartDate,
                    );
                    final endCard = _DateFieldCard(
                      label: l10n.leaveRequestsEndDate,
                      value: Formatters.date(_endDate, locale),
                      enabled: !locked,
                      onTap: _pickEndDate,
                    );
                    if (stackDates) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          startCard,
                          const SizedBox(height: AppSpacing.xs),
                          endCard,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: startCard),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: endCard),
                      ],
                    );
                  },
                ),
                if (dateError != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(dateError, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.leaveRequestsReason,
                  controller: _reason,
                  minLines: 2,
                  maxLines: 4,
                  counterOnFocus: true,
                  maxLength: LeaveRequestDraft.reasonMax,
                  enabled: !locked,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  errorText: _showErrors && !LeaveRequestDraft.isValidReason(_reason.text)
                      ? l10n.leaveRequestsReasonError
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: l10n.leaveRequestsSubmit,
                  icon: Icons.send_rounded,
                  loading: state.isSubmitting,
                  onPressed: hasUnknownWrite ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DateFieldCard extends StatelessWidget {
  const _DateFieldCard({required this.label, required this.value, required this.enabled, required this.onTap});

  final String label;
  final String value;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: enabled ? onTap : null,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      semanticLabel: '$label: $value',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: AppReadableText(value, style: theme.textTheme.titleSmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
