import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../bloc/staff_leave_form_bloc.dart';
import 'staff_leave_list_page.dart';

/// Màn hình tạo đơn xin nghỉ phép giáo viên (`/teacher/staff-leave/new`).
class StaffLeaveFormPage extends StatelessWidget {
  const StaffLeaveFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StaffLeaveFormBloc>()..add(const StaffLeaveFormStarted()),
      child: const StaffLeaveFormView(),
    );
  }
}

/// Nội dung biểu mẫu xin nghỉ phép (tách riêng cho widget test).
class StaffLeaveFormView extends StatefulWidget {
  const StaffLeaveFormView({super.key});

  @override
  State<StaffLeaveFormView> createState() => _StaffLeaveFormViewState();
}

class _StaffLeaveFormViewState extends State<StaffLeaveFormView> {
  StaffLeaveType _leaveType = StaffLeaveType.annual;
  late DateTime _startDate = _defaultWorkDay(SchoolTime.now());
  late DateTime _endDate = _startDate;
  final _reason = TextEditingController();
  String? _localReasonError;
  bool _metaDirty = false;

  static DateTime _defaultWorkDay(DateTime base) {
    final day = DateTime(base.year, base.month, base.day);
    if (day.weekday == DateTime.saturday) return DateTime(day.year, day.month, day.day + 2);
    if (day.weekday == DateTime.sunday) return DateTime(day.year, day.month, day.day + 1);
    return day;
  }

  static int _countScheduledWeekdays(DateTime start, DateTime end) {
    final s = DateTime.utc(start.year, start.month, start.day);
    final e = DateTime.utc(end.year, end.month, end.day);
    if (e.isBefore(s)) return 0;
    final total = e.difference(s).inDays + 1;
    final fullWeeks = total ~/ 7;
    var count = fullWeeks * 5;
    final rem = total % 7;
    for (var i = 0; i < rem; i++) {
      final wd = DateTime.utc(s.year, s.month, s.day + fullWeeks * 7 + i).weekday;
      if (wd >= DateTime.monday && wd <= DateTime.friday) count++;
    }
    return count;
  }

  int get _scheduledWorkdays => _countScheduledWeekdays(_startDate, _endDate);

  int get _calendarSpanDays {
    final s = DateTime.utc(_startDate.year, _startDate.month, _startDate.day);
    final e = DateTime.utc(_endDate.year, _endDate.month, _endDate.day);
    final diff = e.difference(s).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  @override
  void initState() {
    super.initState();
    _reason.addListener(_onChanged);
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {
      if (_localReasonError != null && _reason.text.trim().length >= 5) {
        _localReasonError = null;
      }
    });
  }

  @override
  void dispose() {
    _reason
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final picked = await pickAppDate(
      context,
      initial: _startDate,
      first: SchoolTime.now().subtract(const Duration(days: 7)),
      last: SchoolTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startDate = picked;
      _metaDirty = true;
      if (_endDate.isBefore(_startDate)) _endDate = _startDate;
    });
  }

  Future<void> _pickEnd() async {
    final picked = await pickAppDate(
      context,
      initial: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      first: _startDate,
      last: _startDate.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _endDate = picked;
        _metaDirty = true;
      });
    }
  }

  Future<void> _reviewAndSubmit(String locale) async {
    final blocState = context.read<StaffLeaveFormBloc>().state;
    if (blocState.submitStatus == SubmitStatus.submitting || blocState.hasUnknownWrite) return;
    final l10n = context.l10n;
    final cleanReason = _reason.text.trim();
    if (cleanReason.length < 5 || cleanReason.length > 500) {
      setState(() => _localReasonError = l10n.staffLeaveReasonLengthError);
      return;
    }
    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.staffLeaveDateOrderError)));
      return;
    }
    final workdays = _scheduledWorkdays;
    final role = (blocState.employee?.payrollRole ?? blocState.employee?.position ?? '').trim().toLowerCase();
    final mayHaveSaturdayShift = role == 'chef' || role == 'guard';
    final isSundayOnly =
        _calendarSpanDays == 1 &&
        DateTime(_startDate.year, _startDate.month, _startDate.day).weekday == DateTime.sunday;
    if (workdays == 0 && (!mayHaveSaturdayShift || isSundayOnly)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.leaveRequestsNoSchoolDayError)));
      return;
    }
    final previewDays = workdays > 0 ? workdays : 1;
    final confirmed = await showLucianBottomSheet<bool>(
      context,
      expandable: false,
      builder: (ctx) => _StaffLeaveReviewSheet(
        leaveTypeLabel: staffLeaveTypeLabel(ctx, _leaveType),
        dateRange: '${Formatters.date(_startDate, locale)} – ${Formatters.date(_endDate, locale)}',
        totalDays: previewDays,
        reason: cleanReason,
      ),
    );
    if (confirmed == true && mounted) {
      context.read<StaffLeaveFormBloc>().add(
        StaffLeaveFormSubmitted(leaveType: _leaveType, startDate: _startDate, endDate: _endDate, reason: _reason.text),
      );
    }
  }

  String _errorMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      ValidationFailure(code: 'INVALID_REASON_LENGTH') => l10n.staffLeaveReasonLengthError,
      ValidationFailure(code: 'INVALID_DATE_RANGE') => l10n.staffLeaveDateOrderError,
      ValidationFailure(code: 'MISSING_EMPLOYEE') => l10n.staffLeaveNoEmployeeError,
      _ => failureMessage(l10n, failure),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final saving = context.select<StaffLeaveFormBloc, bool>(
      (b) => b.state.submitStatus == SubmitStatus.submitting || b.state.hasUnknownWrite,
    );

    return BlocListener<StaffLeaveFormBloc, StaffLeaveFormState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.staffLeaveSubmitSuccess)));
          if (context.canPop()) context.pop(true);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          if (state.hasUnknownWrite) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(_errorMessage(context, state.submitFailure!))));
        }
      },
      child: FormGuardScope(
        isDirty: _metaDirty || _reason.text.trim().isNotEmpty,
        saving: saving,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.staffLeaveCreateTitle)),
          body: SafeArea(
            child: BlocBuilder<StaffLeaveFormBloc, StaffLeaveFormState>(
              builder: (context, state) {
                final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
                if (state.employeeStatus == LoadStatus.initial || state.employeeStatus == LoadStatus.loading) {
                  return AppResponsiveFrame.form(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                      child: const AppSkeleton(),
                    ),
                  );
                }
                if (state.employeeStatus == LoadStatus.failure && state.employeeFailure != null) {
                  return AppResponsiveFrame.form(
                    child: AppErrorState(
                      failure: state.employeeFailure!,
                      onRetry: () => context.read<StaffLeaveFormBloc>().add(const StaffLeaveFormStarted()),
                    ),
                  );
                }
                final busy = state.submitStatus == SubmitStatus.submitting;
                final isUnknownWrite = state.hasUnknownWrite;
                final locked = busy || isUnknownWrite;
                final reasonError =
                    _localReasonError ??
                    (state.submitStatus == SubmitStatus.failure &&
                            state.submitFailure is ValidationFailure &&
                            state.submitFailure?.code == 'INVALID_REASON_LENGTH'
                        ? l10n.staffLeaveReasonLengthError
                        : null);

                return AppResponsiveFrame.form(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                    children: [
                      if (isUnknownWrite) ...[
                        AppUnknownWriteState(
                          title: l10n.acctUnknownWriteTitle,
                          message: l10n.acctUnknownWriteFallback,
                          reconcileLabel: l10n.attendanceReloadStatus,
                          onReconcile: () =>
                              context.read<StaffLeaveFormBloc>().add(const StaffLeaveFormUnknownCleared()),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      DropdownButtonFormField<StaffLeaveType>(
                        isExpanded: true,
                        itemHeight: null,
                        key: ValueKey(_leaveType),
                        initialValue: _leaveType,
                        decoration: InputDecoration(labelText: l10n.staffLeaveTypeLabel),
                        items: [
                          for (final type in StaffLeaveType.selectableValues)
                            DropdownMenuItem(value: type, child: Text(staffLeaveTypeLabel(context, type))),
                        ],
                        onChanged: locked
                            ? null
                            : (v) {
                                if (v != null) {
                                  setState(() {
                                    _leaveType = v;
                                    _metaDirty = true;
                                  });
                                }
                              },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTouch)),
                              onPressed: locked ? null : _pickStart,
                              icon: const Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm),
                              label: Text('${l10n.staffLeaveStartDate}: ${Formatters.date(_startDate, locale)}'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTouch)),
                              onPressed: locked ? null : _pickEnd,
                              icon: const Icon(Icons.event_outlined, size: AppSizes.iconSm),
                              label: Text('${l10n.staffLeaveEndDate}: ${Formatters.date(_endDate, locale)}'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.staffLeaveReason,
                        controller: _reason,
                        enabled: !locked,
                        maxLines: 4,
                        counterOnFocus: true,
                        maxLength: 500,
                        errorText: reasonError,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l10n.staffLeaveSubmit,
                        icon: Icons.send_outlined,
                        loading: busy,
                        onPressed: isUnknownWrite ? null : () => _reviewAndSubmit(locale),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Bảng rà soát đơn xin nghỉ phép nhân sự trước khi xác nhận gửi (S07).
class _StaffLeaveReviewSheet extends StatelessWidget {
  const _StaffLeaveReviewSheet({
    required this.leaveTypeLabel,
    required this.dateRange,
    required this.totalDays,
    required this.reason,
  });

  final String leaveTypeLabel;
  final String dateRange;
  final int totalDays;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.staffLeaveReviewTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.staffLeaveReviewSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(icon: Icons.category_outlined, label: l10n.staffLeaveTypeLabel, value: leaveTypeLabel),
                  InfoRow(icon: Icons.date_range_outlined, label: l10n.staffLeaveReviewPeriod, value: dateRange),
                  InfoRow(
                    icon: Icons.timelapse_outlined,
                    label: l10n.staffLeaveReviewTotalDays,
                    value: l10n.staffLeaveTotalDaysValue(totalDays),
                  ),
                  InfoRow(icon: Icons.notes_outlined, label: l10n.staffLeaveReason, value: reason),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.commonEdit,
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: l10n.commonConfirmSend,
                    icon: Icons.send_outlined,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
