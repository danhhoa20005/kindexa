import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_timekeeping_bloc.dart';

/// Mở bottom sheet tạo mới, lưu nháp hoặc chỉnh sửa đơn điều chỉnh / bù công.
///
/// NOTE: Giữ sheet mở trong lúc gửi để nếu API báo lỗi, toàn bộ nội dung
/// (ngày, giờ, lý do) vẫn được giữ nguyên cho nhân sự chỉnh sửa và gửi lại.
Future<bool?> showCorrectionRequestSheet(
  BuildContext context, {
  required MyTimekeepingBloc bloc,
  DateTime? initialDate,
  String? initialAdjustmentType,
  AttendanceAdjustmentItem? editingItem,
}) {
  return showAppBottomSheet<bool>(
    context,
    builder: (_) => BlocProvider<MyTimekeepingBloc>.value(
      value: bloc,
      child: _CorrectionRequestForm(
        initialDate: initialDate,
        initialAdjustmentType: initialAdjustmentType,
        editingItem: editingItem,
      ),
    ),
  );
}

class _CorrectionRequestForm extends StatefulWidget {
  const _CorrectionRequestForm({this.initialDate, this.initialAdjustmentType, this.editingItem});

  final DateTime? initialDate;
  final String? initialAdjustmentType;
  final AttendanceAdjustmentItem? editingItem;

  @override
  State<_CorrectionRequestForm> createState() => _CorrectionRequestFormState();
}

class _CorrectionRequestFormState extends State<_CorrectionRequestForm> {
  late DateTime _workDate;
  late String _adjustmentType;
  late TimeOfDay _requestedTime;
  late int _requestedDayOffset;
  late final TextEditingController _reason;
  bool _showReasonError = false;
  bool _submittedFromSheet = false;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingItem;
    final rawDate = editing?.workDate ?? widget.initialDate ?? SchoolTime.now();
    _workDate = rawDate.isUtc ? SchoolTime.toSchool(rawDate) : rawDate;
    _adjustmentType = editing?.adjustmentType ?? widget.initialAdjustmentType ?? 'MISSING_CHECK_IN';
    _requestedDayOffset = _adjustmentType == 'MISSING_CHECK_IN' ? 0 : (editing?.requestedDayOffset ?? 0);
    _requestedTime = _parseTimeOfDay(editing?.requestedTime) ?? _defaultTimeFor(_adjustmentType, _workDate);
    _reason = TextEditingController(text: editing?.reason ?? '');
  }

  static TimeOfDay _defaultTimeFor(String adjustmentType, DateTime workDate) {
    if (adjustmentType != 'MISSING_CHECK_OUT') return const TimeOfDay(hour: 7, minute: 30);
    final now = SchoolTime.now();
    final isToday = SchoolTime.dateKey(workDate) == SchoolTime.dateKey(now);
    if (isToday && (now.hour < 17 || (now.hour == 17 && now.minute == 0))) {
      return TimeOfDay(hour: now.hour, minute: now.minute);
    }
    return const TimeOfDay(hour: 17, minute: 0);
  }

  static TimeOfDay? _parseTimeOfDay(String? raw) {
    if (raw == null || !raw.contains(':')) return null;
    final parts = raw.trim().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  bool get _isDirty {
    final editing = widget.editingItem;
    if (editing == null) {
      return _reason.text.trim().isNotEmpty;
    }
    final ew = editing.workDate;
    final ewLocal = ew == null ? null : (ew.isUtc ? SchoolTime.toSchool(ew) : ew);
    return _reason.text.trim() != editing.reason.trim() ||
        _adjustmentType != editing.adjustmentType ||
        (ewLocal != null && SchoolTime.dateKey(_workDate) != SchoolTime.dateKey(ewLocal));
  }

  Future<void> _handleClose(BuildContext context, bool locked) async {
    if (locked) return;
    if (_isDirty) {
      final l10n = context.l10n;
      final discard = await showAppConfirmDialog(
        context,
        title: l10n.commonDiscardTitle,
        message: l10n.commonDiscardMessage,
        confirmLabel: l10n.commonDiscard,
        destructive: true,
      );
      if (!discard || !context.mounted) return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickDate() async {
    final today = SchoolTime.now();
    final picked = await pickAppDate(
      context,
      initial: _workDate.isAfter(today) ? today : _workDate,
      first: today.subtract(const Duration(days: 60)),
      last: today,
    );
    if (picked != null && mounted) setState(() => _workDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _requestedTime,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null && mounted) setState(() => _requestedTime = picked);
  }

  String? _validateReason() {
    final cleanReason = _reason.text.trim();
    if (cleanReason.isEmpty) {
      setState(() => _showReasonError = true);
      return null;
    }
    setState(() => _submittedFromSheet = true);
    return cleanReason;
  }

  void _saveDraft() {
    final cleanReason = _validateReason();
    if (cleanReason == null) return;
    context.read<MyTimekeepingBloc>().add(
      TimekeepingAdjustmentDraftSaved(
        workDate: SchoolTime.dateKey(_workDate),
        adjustmentType: _adjustmentType,
        requestedTime: _formatTime(_requestedTime),
        requestedDayOffset: _requestedDayOffset,
        reason: cleanReason,
      ),
    );
  }

  void _submitOrUpdate() {
    final cleanReason = _validateReason();
    if (cleanReason == null) return;
    final editing = widget.editingItem;
    if (editing != null) {
      context.read<MyTimekeepingBloc>().add(
        TimekeepingAdjustmentUpdated(
          id: editing.id,
          version: editing.version,
          workDate: SchoolTime.dateKey(_workDate),
          adjustmentType: _adjustmentType,
          requestedTime: _formatTime(_requestedTime),
          requestedDayOffset: _requestedDayOffset,
          reason: cleanReason,
        ),
      );
      return;
    }
    context.read<MyTimekeepingBloc>().add(
      TimekeepingCorrectionSubmitted(
        CorrectionRequestInput(
          workDate: SchoolTime.dateKey(_workDate),
          adjustmentType: _adjustmentType,
          requestedTime: _formatTime(_requestedTime),
          reason: cleanReason,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isEditing = widget.editingItem != null;

    return BlocConsumer<MyTimekeepingBloc, MyTimekeepingState>(
      listenWhen: (a, b) => _submittedFromSheet && a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && mounted) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final submitting = state.submitStatus == SubmitStatus.submitting;
        final inlineError = _submittedFromSheet && state.submitStatus == SubmitStatus.failure
            ? state.submitFailure
            : null;
        final isUnknownWrite =
            state.hasUnknownWrite ||
            inlineError is TimeoutFailure ||
            inlineError is NetworkFailure ||
            inlineError is MalformedResponseFailure;
        final locked = submitting || isUnknownWrite;
        return PopScope(
          canPop: !locked && !_isDirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !locked) {
              _handleClose(context, locked);
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isEditing ? l10n.rdTkAdjEditBtn : l10n.timekeepingCorrectionTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  HnSegmentedTabs<String>(
                    options: [
                      HnSegmentOption<String>(value: 'MISSING_CHECK_IN', label: l10n.timekeepingMissingCheckIn),
                      HnSegmentOption<String>(value: 'MISSING_CHECK_OUT', label: l10n.timekeepingMissingCheckOut),
                    ],
                    selected: _adjustmentType,
                    onChanged: locked
                        ? null
                        : (next) {
                            setState(() {
                              _adjustmentType = next;
                              if (next == 'MISSING_CHECK_IN') _requestedDayOffset = 0;
                              _requestedTime = _defaultTimeFor(_adjustmentType, _workDate);
                            });
                          },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: locked ? null : _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm),
                          label: Text('${l10n.timekeepingCorrectionDate}: ${Formatters.date(_workDate, locale)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: locked ? null : _pickTime,
                          icon: const Icon(Icons.access_time_rounded, size: AppSizes.iconSm),
                          label: Text('${l10n.timekeepingRequestedTime}: ${_formatTime(_requestedTime)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: l10n.timekeepingCorrectionReason,
                    controller: _reason,
                    enabled: !locked,
                    maxLines: 3,
                    counterOnFocus: true,
                    maxLength: 500,
                    errorText: _showReasonError ? l10n.commonRequiredField : null,
                    onChanged: (_) {
                      setState(() {
                        if (_showReasonError) _showReasonError = false;
                      });
                    },
                  ),
                  if (isUnknownWrite) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppUnknownWriteState(
                      title: l10n.acctUnknownWriteTitle,
                      message: l10n.acctUnknownWriteFallback,
                      reconcileLabel: l10n.attendanceReloadStatus,
                      onReconcile: () => context.read<MyTimekeepingBloc>().add(const MyTimekeepingRefreshed()),
                    ),
                  ] else if (inlineError != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: AppRadius.input,
                        ),
                        child: Text(
                          failureMessage(l10n, inlineError),
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  if (isEditing)
                    AppButton(
                      label: l10n.commonSave,
                      icon: Icons.save_outlined,
                      loading: submitting,
                      onPressed: (submitting || isUnknownWrite) ? null : _submitOrUpdate,
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: l10n.rdTkAdjSaveDraftBtn,
                            variant: AppButtonVariant.outlined,
                            onPressed: (submitting || isUnknownWrite) ? null : _saveDraft,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: l10n.commonSend,
                            icon: Icons.send_outlined,
                            loading: submitting,
                            onPressed: (submitting || isUnknownWrite) ? null : _submitOrUpdate,
                          ),
                        ),
                      ],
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
