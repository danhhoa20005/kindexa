import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/student_daily_report_bloc.dart';
import 'care_allergy_callout.dart';
import 'care_content_card.dart';
import 'care_sent_banner.dart';
import 'sleep_time_helper.dart';
import 'teacher_care_fields_section.dart';

/// Mở bottom sheet soạn & lưu nhật ký riêng của một trẻ (`PUT /students/:id/daily-reports`).
///
/// Có `PopScope` chống mất nháp, danh tính đầy đủ (`Name • StudentCode • Class • Date`),
/// cảnh báo dị ứng riêng của bé trên mục Bữa ăn, chọn giờ ngủ,
/// trạng thái đã lưu (`sentAt` / `recordedByName`), bước Xem trước gửi phụ huynh và đối soát `AppUnknownWriteState`.
Future<String?> showStudentDailyReportSheet(
  BuildContext context, {
  required String studentId,
  required String studentName,
  required String dateKey,
  String studentCode = '',
  String className = '',
  StudentDietaryAlert? dietaryAlert,
  bool unverifiedAllergySource = false,
  StudentDailyReportBloc? bloc,
}) {
  return showAppBottomSheet<String>(
    context,
    builder: (_) => BlocProvider<StudentDailyReportBloc>(
      create: (_) =>
          (bloc ?? sl<StudentDailyReportBloc>())
            ..add(StudentDailyReportStarted(studentId: studentId, dateKey: dateKey)),
      child: _StudentDailyReportSheet(
        studentId: studentId,
        studentName: studentName,
        studentCode: studentCode,
        className: className,
        dateKey: dateKey,
        dietaryAlert: dietaryAlert,
        unverifiedAllergySource: unverifiedAllergySource,
      ),
    ),
  );
}

class _StudentDailyReportSheet extends StatefulWidget {
  const _StudentDailyReportSheet({
    required this.studentId,
    required this.studentName,
    required this.studentCode,
    required this.className,
    required this.dateKey,
    required this.dietaryAlert,
    required this.unverifiedAllergySource,
  });

  final String studentId;
  final String studentName;
  final String studentCode;
  final String className;
  final String dateKey;
  final StudentDietaryAlert? dietaryAlert;
  final bool unverifiedAllergySource;

  @override
  State<_StudentDailyReportSheet> createState() => _StudentDailyReportSheetState();
}

class _StudentDailyReportSheetState extends State<_StudentDailyReportSheet> {
  final _activities = TextEditingController();
  final _meals = TextEditingController();
  final _sleep = TextEditingController();
  final _health = TextEditingController();
  CareContent _baseline = const CareContent();
  bool _prefilled = false;
  bool _reconciling = false;
  bool _previewing = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    for (final c in [_activities, _meals, _sleep, _health]) {
      c.addListener(_onFieldChanged);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _prefilled) return;
      final current = context.read<StudentDailyReportBloc>().state;
      if (current.status == LoadStatus.success) {
        setState(() => _onLoaded(current.existing));
      }
    });
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {
        if (_localError != null) _localError = null;
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_activities, _meals, _sleep, _health]) {
      c
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerOf(CareField field) => switch (field) {
    CareField.activities => _activities,
    CareField.meals => _meals,
    CareField.sleep => _sleep,
    CareField.health => _health,
  };

  void _applyContent(CareContent content) {
    _baseline = content;
    _activities.text = content.activities;
    _meals.text = content.meals;
    _sleep.text = content.sleep;
    _health.text = content.health;
  }

  void _onLoaded(StudentDailyReport? existing) {
    if (!_prefilled) {
      _prefilled = true;
      if (existing != null) _applyContent(existing.content);
      return;
    }
    if (_reconciling) {
      _reconciling = false;
      if (_previewing) {
        setState(() => _previewing = false);
      }
      if (existing != null && existing.content.trimmed != _baseline.trimmed) {
        _applyContent(existing.content);
      }
    }
  }

  CareContent _currentContent() =>
      CareContent(activities: _activities.text, meals: _meals.text, sleep: _sleep.text, health: _health.text);

  bool get _isDirty => _currentContent().trimmed != _baseline.trimmed;

  Future<void> _pickSleepTime() async {
    final formatted = await showSleepTimeRangeSheet(context);
    if (formatted == null || !mounted) return;
    final current = _sleep.text.trim();
    final updated = current.isEmpty ? formatted : '$current\n$formatted';
    if (updated.length > kCareFieldMaxLength) {
      setState(() => _localError = context.l10n.dailyCareErrorTooLong);
      return;
    }
    _sleep.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: updated.length),
    );
  }

  Future<void> _handleClose(BuildContext context, bool submitting) async {
    if (submitting) return;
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
    Navigator.of(context).pop();
  }

  void _openPreview(BuildContext context) {
    final l10n = context.l10n;
    final content = _currentContent();
    if (content.isEmpty) {
      setState(() => _localError = l10n.dailyCareErrorEmpty);
      return;
    }
    if (content.exceedsLimit) {
      setState(() => _localError = l10n.dailyCareErrorTooLong);
      return;
    }
    setState(() {
      _localError = null;
      _previewing = true;
    });
  }

  void _reconcileReload(BuildContext context) {
    setState(() => _reconciling = true);
    context.read<StudentDailyReportBloc>().add(
      StudentDailyReportStarted(studentId: widget.studentId, dateKey: widget.dateKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final date = SchoolTime.parseDateKey(widget.dateKey);
    final metaParts = <String>[
      widget.studentName,
      if (widget.studentCode.trim().isNotEmpty) widget.studentCode.trim(),
      if (widget.className.trim().isNotEmpty) widget.className.trim(),
      Formatters.date(date),
    ];
    final headerMeta = metaParts.join(' • ');
    final alert = widget.dietaryAlert;
    final showMealCallout =
        (alert != null &&
            (alert.allergies.isNotEmpty || alert.medicalNote.trim().isNotEmpty || alert.medicalReviewRequired)) ||
        widget.unverifiedAllergySource;

    return BlocConsumer<StudentDailyReportBloc, StudentDailyReportState>(
      listenWhen: (a, b) => a.status != b.status || a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.status == LoadStatus.success) {
          _onLoaded(state.existing);
        }
        if (state.submitStatus == SubmitStatus.success) {
          Navigator.of(context).pop(state.submitMessage ?? l10n.dailyCarePersonalSaved);
        }
      },
      builder: (context, state) {
        final submitting = state.submitStatus == SubmitStatus.submitting;
        final hasUnknownWrite = state.hasUnknownWrite;
        final writeLocked = submitting || hasUnknownWrite;
        final submitError =
            !hasUnknownWrite && state.submitStatus == SubmitStatus.failure && state.submitFailure != null
            ? careFailureMessage(l10n, state.submitFailure!)
            : null;
        final inlineError = _localError ?? submitError;
        final existing = state.existing;

        return PopScope(
          canPop: !_previewing && !_isDirty && !writeLocked,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || writeLocked) return;
            if (_previewing) {
              setState(() => _previewing = false);
              return;
            }
            _handleClose(context, writeLocked);
          },
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.86,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (context, scrollController) => SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compactHeight = constraints.maxHeight < 280;
                    final header = Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _previewing
                                      ? l10n.rdCareStudentPreviewTitle
                                      : l10n.dailyCarePersonalTitle(widget.studentName),
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  headerMeta,
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.commonClose,
                            onPressed: writeLocked ? null : () => _handleClose(context, writeLocked),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    );
                    final footer = state.status == LoadStatus.success
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                AppSpacing.sm,
                                AppSpacing.md,
                                AppSpacing.md,
                              ),
                              child: _previewing
                                  ? Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        AppButton(
                                          label: l10n.commonSave,
                                          icon: Icons.check_rounded,
                                          loading: submitting,
                                          onPressed: submitting || hasUnknownWrite
                                              ? null
                                              : () => context.read<StudentDailyReportBloc>().add(
                                                  StudentDailyReportSubmitted(_currentContent()),
                                                ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        AppButton(
                                          label: l10n.commonBack,
                                          icon: Icons.arrow_back_rounded,
                                          variant: AppButtonVariant.outlined,
                                          onPressed: submitting ? null : () => setState(() => _previewing = false),
                                        ),
                                      ],
                                    )
                                  : AppButton(
                                      label: l10n.dailyCarePreview,
                                      icon: Icons.visibility_outlined,
                                      onPressed: submitting || hasUnknownWrite ? null : () => _openPreview(context),
                                    ),
                            ),
                          )
                        : null;
                    final bodyChildren = <Widget>[
                      if (hasUnknownWrite) ...[
                        AppUnknownWriteState(
                          title: l10n.attendanceUnknownSaveTitle,
                          message: state.submitFailure is TimeoutFailure
                              ? l10n.errorTimeoutMutation
                              : l10n.acctUnknownWriteFallback,
                          reconcileLabel: l10n.attendanceReloadStatus,
                          onReconcile: () => _reconcileReload(context),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (inlineError != null) ...[
                        AppInlineErrorText(message: inlineError),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (_previewing) ...[
                        AppNoticeBanner(
                          tone: StatusTone.info,
                          icon: Icons.visibility_outlined,
                          message: l10n.rdCareStudentPreviewSub(widget.studentName),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        CareContentCard(
                          title: l10n.dailyCarePersonalReport,
                          subtitle: headerMeta,
                          content: _currentContent().trimmed,
                          tone: StatusTone.primary,
                          headerIcon: Icons.child_care_rounded,
                        ),
                      ] else ...[
                        if (existing != null) ...[
                          LucianInlineAlert(
                            tone: _isDirty ? LucianAlertTone.warning : LucianAlertTone.success,
                            icon: _isDirty ? Icons.edit_outlined : Icons.check_circle_outline_rounded,
                            title: _isDirty
                                ? l10n.dailyCareUnsaved
                                : formatCareSentBanner(
                                    l10n,
                                    sentAt: existing.sentAt,
                                    recordedByName: existing.recordedByName,
                                  ),
                            message: _isDirty
                                ? formatCareSentBanner(
                                    l10n,
                                    sentAt: existing.sentAt,
                                    recordedByName: existing.recordedByName,
                                  )
                                : l10n.rdCareStudentPreviewSub(widget.studentName),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        for (final field in CareField.values) ...[
                          CareFieldComposerCard(
                            field: field,
                            controller: _controllerOf(field),
                            enabled: !writeLocked,
                            headerTrailing: field == CareField.sleep
                                ? ActionChip(
                                    materialTapTargetSize: MaterialTapTargetSize.padded,
                                    avatar: Icon(Icons.schedule_rounded, size: 18, color: theme.colorScheme.primary),
                                    label: Text(l10n.dailyCareSleepPickAction),
                                    onPressed: writeLocked ? null : _pickSleepTime,
                                  )
                                : null,
                            topNotice: field == CareField.meals && showMealCallout
                                ? ChildDietaryAlertCallout(
                                    studentName: widget.studentName,
                                    alert: widget.dietaryAlert,
                                    unverifiedSource: widget.unverifiedAllergySource,
                                  )
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                      ],
                    ];

                    if (compactHeight && state.status == LoadStatus.success) {
                      return SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            header,
                            const Divider(height: 1),
                            Padding(
                              padding: AppSpacing.page,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: bodyChildren),
                            ),
                            ?footer,
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: [
                        header,
                        const Divider(height: 1),
                        Expanded(
                          child: switch (state.status) {
                            LoadStatus.initial || LoadStatus.loading => const Padding(
                              padding: AppSpacing.page,
                              child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 3),
                            ),
                            LoadStatus.failure when state.failure != null => AppErrorState(
                              failure: state.failure!,
                              onRetry: () => context.read<StudentDailyReportBloc>().add(
                                StudentDailyReportStarted(studentId: widget.studentId, dateKey: widget.dateKey),
                              ),
                            ),
                            _ => ListView(
                              controller: scrollController,
                              padding: AppSpacing.page,
                              children: bodyChildren,
                            ),
                          },
                        ),
                        ?footer,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
