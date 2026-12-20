import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';

/// Mở bottom sheet xác nhận nhận suất ăn trong ngày của lớp (giáo viên).
///
/// NOTE: Hỗ trợ bước Xem lại trước khi gửi `PUT .../received` và hiển thị
/// [AppUnknownWriteState] khi gặp lỗi timeout/unknown write để tránh ghi trùng.
Future<void> showMealReceiptSheet(BuildContext context, {required MealServingRecord record, String className = ''}) {
  final bloc = context.read<NutritionBloc>()..add(const NutritionMealReceiptStatusCleared());
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _MealReceiptSheet(record: record, className: className),
    ),
  );
}

class _MealReceiptSheet extends StatefulWidget {
  const _MealReceiptSheet({required this.record, this.className = ''});

  final MealServingRecord record;
  final String className;

  @override
  State<_MealReceiptSheet> createState() => _MealReceiptSheetState();
}

class _MealReceiptSheetState extends State<_MealReceiptSheet> {
  late final TextEditingController _countController = TextEditingController(
    text: '${widget.record.deliveredCount ?? 0}',
  );
  final TextEditingController _noteController = TextEditingController();
  String? _countError;
  String? _noteError;
  bool _isPreviewing = false;
  int _previewCount = 0;
  String _previewNote = '';

  bool get _isDirty {
    final initialCount = '${widget.record.deliveredCount ?? 0}';
    return _countController.text.trim() != initialCount || _noteController.text.trim().isNotEmpty;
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
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _proceedToPreview() {
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final max = widget.record.deliveredCount ?? 0;
    final parsed = int.tryParse(_countController.text.trim());
    final note = _noteController.text.trim();

    String? countErr;
    String? noteErr;
    if (parsed == null || parsed < 0 || parsed > max) {
      countErr = l10n.nutritionServingCountInvalid(max);
    } else if (parsed != max && note.isEmpty) {
      noteErr = l10n.nutritionServingNoteRequired;
    }

    if (countErr != null || noteErr != null) {
      setState(() {
        _countError = countErr;
        _noteError = noteErr;
      });
      return;
    }

    setState(() {
      _countError = null;
      _noteError = null;
      _previewCount = parsed!;
      _previewNote = note;
      _isPreviewing = true;
    });
  }

  void _confirmSubmit() {
    context.read<NutritionBloc>().add(NutritionMealReceiptSubmitted(count: _previewCount, note: _previewNote));
  }

  String _resolveClassName(NutritionState state, String fallback) {
    if (widget.className.trim().isNotEmpty) return widget.className.trim();
    final fromAlerts = state.dietaryAlerts?.classroomName.trim() ?? '';
    if (fromAlerts.isNotEmpty) return fromAlerts;
    final fromMenu = state.selectedMenu?.className.trim() ?? '';
    if (fromMenu.isNotEmpty) return fromMenu;
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final delivered = widget.record.deliveredCount ?? 0;

    return BlocConsumer<NutritionBloc, NutritionState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus || a.mealServing != b.mealServing,
      listener: (context, state) {
        final alreadyReceived = state.mealServing?.isReceived ?? false;
        if ((state.submitStatus == SubmitStatus.success || alreadyReceived) && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final isSubmitting = state.submitStatus == SubmitStatus.submitting;
        final failure = state.submitStatus == SubmitStatus.failure ? state.submitFailure : null;
        final isUnknownWrite = state.hasUnknownWrite;
        final serverError = failure != null && !isUnknownWrite ? failureMessage(l10n, failure) : null;
        final classNameLabel = _resolveClassName(state, l10n.commonNotAvailable);
        final dateLabel = Formatters.dateKeyDisplay(widget.record.dateKey);

        return PopScope(
          canPop: !isSubmitting && !isUnknownWrite && !_isPreviewing && !_isDirty,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || isSubmitting || isUnknownWrite) return;
            if (_isPreviewing) {
              context.read<NutritionBloc>().add(const NutritionMealReceiptStatusCleared());
              setState(() => _isPreviewing = false);
              return;
            }
            _handleClose(context, isSubmitting || isUnknownWrite);
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isPreviewing ? l10n.rdNutrReceiptPreviewTitle : l10n.nutritionServingConfirmAction,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.nutritionServingDelivered(delivered),
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  if (isUnknownWrite) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppUnknownWriteState(
                      title: l10n.acctUnknownWriteTitle,
                      message: failureMessage(l10n, failure!),
                      reconcileLabel: l10n.commonRetry,
                      onReconcile: () {
                        context.read<NutritionBloc>().add(
                          NutritionMealServingRefreshed(dateKey: widget.record.dateKey),
                        );
                      },
                    ),
                  ] else if (serverError != null && serverError.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.error_outline, size: AppSizes.iconSm, color: theme.colorScheme.onErrorContainer),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              serverError,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  if (_isPreviewing) ...[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.rdNutrReceiptPreviewBody(classNameLabel, dateLabel, '$delivered', '$_previewCount'),
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (_previewNote.isNotEmpty) ...[
                            const Divider(height: AppSpacing.md),
                            Text(
                              '${l10n.commonNote}: $_previewNote',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: l10n.commonBack,
                            variant: AppButtonVariant.outlined,
                            onPressed: isSubmitting || isUnknownWrite
                                ? null
                                : () {
                                    context.read<NutritionBloc>().add(const NutritionMealReceiptStatusCleared());
                                    setState(() => _isPreviewing = false);
                                  },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: l10n.commonConfirmSend,
                            loading: isSubmitting,
                            onPressed: isUnknownWrite ? null : _confirmSubmit,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    AppTextField(
                      label: l10n.nutritionServingCountLabel,
                      controller: _countController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      counterOnFocus: true,
                      enabled: !isSubmitting && !isUnknownWrite,
                      errorText: _countError,
                      onChanged: (_) {
                        setState(() {
                          _countError = null;
                          _noteError = null;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.nutritionServingNoteLabel,
                      controller: _noteController,
                      maxLines: 3,
                      maxLength: MealServingRecord.noteMaxLength,
                      enabled: !isSubmitting && !isUnknownWrite,
                      errorText: _noteError,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) {
                        if (_noteError != null) setState(() => _noteError = null);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: l10n.commonCancel,
                            variant: AppButtonVariant.outlined,
                            onPressed: isSubmitting || isUnknownWrite
                                ? null
                                : () => _handleClose(context, isSubmitting || isUnknownWrite),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: l10n.commonConfirm,
                            loading: isSubmitting,
                            onPressed: isSubmitting || isUnknownWrite ? null : _proceedToPreview,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
