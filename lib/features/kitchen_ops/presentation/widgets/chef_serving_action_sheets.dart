import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';
import 'chef_reconciliation_review_section.dart';

/// Mở bottom sheet ghi nhận số suất đã nấu hoặc đã giao cho một lớp.
Future<void> showChefServingCountSheet(
  BuildContext context, {
  required ChefDailyBloc bloc,
  required ClassroomServingPlan plan,
  required bool isDelivery,
  required int expectedCount,
  int? initialCount,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _ServingCountSheetBody(
      bloc: bloc,
      plan: plan,
      isDelivery: isDelivery,
      expectedCount: expectedCount,
      initialCount: initialCount ?? expectedCount,
    ),
  );
}

class _ServingCountSheetBody extends StatefulWidget {
  const _ServingCountSheetBody({
    required this.bloc,
    required this.plan,
    required this.isDelivery,
    required this.expectedCount,
    required this.initialCount,
  });

  final ChefDailyBloc bloc;
  final ClassroomServingPlan plan;
  final bool isDelivery;
  final int expectedCount;
  final int initialCount;

  @override
  State<_ServingCountSheetBody> createState() => _ServingCountSheetBodyState();
}

class _ServingCountSheetBodyState extends State<_ServingCountSheetBody> {
  late final TextEditingController _countCtrl = TextEditingController(text: '${widget.initialCount}');
  final TextEditingController _noteCtrl = TextEditingController();
  String? _countError;
  String? _noteError;
  LucianActionButtonPhase _phase = LucianActionButtonPhase.idle;

  @override
  void dispose() {
    _countCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final parsed = int.tryParse(_countCtrl.text.trim());
    final note = _noteCtrl.text.trim();
    String? cErr;
    String? nErr;

    if (parsed == null || parsed < 0) {
      cErr = l10n.kitchErrNonNegativePortions;
    } else if (widget.isDelivery && parsed > widget.expectedCount) {
      cErr = l10n.kitchErrDeliveryExceedsCooked(widget.expectedCount);
    } else if (parsed != widget.expectedCount && note.isEmpty) {
      nErr = widget.isDelivery ? l10n.kitchErrDeliveryDiffReason : l10n.kitchErrCookedDiffReason;
    }

    if (cErr != null || nErr != null) {
      setState(() {
        _countError = cErr;
        _noteError = nErr;
      });
      return;
    }

    setState(() => _phase = LucianActionButtonPhase.busy);
    if (widget.isDelivery) {
      widget.bloc.add(ChefDailyDeliveredRecorded(classroomId: widget.plan.classroomId, count: parsed!, note: note));
    } else {
      widget.bloc.add(ChefDailyCookedRecorded(classroomId: widget.plan.classroomId, count: parsed!, note: note));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final title = widget.isDelivery ? l10n.kitchSheetRecordDeliveryTitle : l10n.kitchSheetRecordCookedTitle;
    final hintText = widget.isDelivery
        ? l10n.kitchHintCookedCount(widget.expectedCount)
        : l10n.kitchHintRecommendedCount(widget.expectedCount);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$title · ${widget.plan.className}', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(hintText, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: widget.isDelivery ? l10n.kitchFieldActualDelivered : l10n.kitchFieldActualCooked,
            controller: _countCtrl,
            keyboardType: TextInputType.number,
            errorText: _countError,
            onChanged: (_) => setState(() => _countError = null),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: l10n.kitchFieldVarianceNote,
            hint: l10n.kitchFieldVarianceHint,
            controller: _noteCtrl,
            maxLines: 2,
            maxLength: 500,
            errorText: _noteError,
            onChanged: (_) => setState(() => _noteError = null),
          ),
          const SizedBox(height: AppSpacing.md),
          LucianMorphActionButton(
            label: l10n.kitchBtnConfirmSave,
            icon: Icons.check_rounded,
            phase: _phase,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// Mở bottom sheet chốt đối soát suất ăn cuối ngày (`POST /nutrition/servings/reconciliation/close`).
Future<void> showCloseReconciliationSheet(
  BuildContext context, {
  required ChefDailyBloc bloc,
  required KitchenReconciliationReport report,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _CloseReconciliationSheetBody(bloc: bloc, report: report),
  );
}

class _CloseReconciliationSheetBody extends StatefulWidget {
  const _CloseReconciliationSheetBody({required this.bloc, required this.report});

  final ChefDailyBloc bloc;
  final KitchenReconciliationReport report;

  @override
  State<_CloseReconciliationSheetBody> createState() => _CloseReconciliationSheetBodyState();
}

class _CloseReconciliationSheetBodyState extends State<_CloseReconciliationSheetBody> {
  late final TextEditingController _leftoverCtrl = TextEditingController(
    text: '${widget.report.undeliveredCookedCount}',
  );
  final TextEditingController _disposedCtrl = TextEditingController(text: '0');
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _leftoverCtrl.dispose();
    _disposedCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String? _validate(AppLocalizations l10n) {
    final leftover = int.tryParse(_leftoverCtrl.text.trim());
    final disposed = int.tryParse(_disposedCtrl.text.trim());
    final note = _noteCtrl.text.trim();
    final undelivered = widget.report.undeliveredCookedCount;

    if (leftover == null || disposed == null || leftover < 0 || disposed < 0) {
      return l10n.kitchErrCloseNonNegative;
    }
    if (leftover + disposed != undelivered) {
      return l10n.kitchErrCloseSumMismatch(undelivered);
    }
    if (widget.report.hasVariance || widget.report.warnings.isNotEmpty || disposed > 0) {
      if (note.isEmpty) return l10n.kitchErrCloseVarianceNote;
      if (note.length < 5) return l10n.kitchRecNoteMin5Error;
    }
    return null;
  }

  void _submitConfirmed() {
    if (_validate(context.l10n) != null) return;
    final leftover = int.parse(_leftoverCtrl.text.trim());
    final disposed = int.parse(_disposedCtrl.text.trim());
    final note = _noteCtrl.text.trim();
    widget.bloc.add(
      ChefDailyReconciliationClosed(leftoverCookedCount: leftover, disposedCookedCount: disposed, note: note),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final undelivered = widget.report.undeliveredCookedCount;
    final validationError = _validate(l10n);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.kitchSheetCloseRecTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.kitchCloseRecSummary(
              widget.report.totalCooked,
              widget.report.totalDelivered,
              widget.report.totalReceived,
              undelivered,
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: l10n.kitchCloseLockAlertTitle,
            message: l10n.kitchCloseLockAlertMsg(widget.report.dateKey),
          ),
          if (widget.report.rows.isNotEmpty ||
              widget.report.safety.isNotEmpty ||
              widget.report.stockMovements.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ChefReconciliationReviewSection(report: widget.report),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldLeftoverPortions,
                  controller: _leftoverCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldDisposedPortions,
                  controller: _disposedCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: widget.report.hasVariance ? l10n.kitchFieldVarianceExplainReq : l10n.kitchFieldEndOfDayNote,
            controller: _noteCtrl,
            maxLines: 3,
            maxLength: 2000,
            errorText: validationError,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          LucianSlideConfirm(
            label: l10n.kitchSlideToCloseRec,
            confirmedLabel: l10n.kitchSlideConfirmedRec,
            enabled: validationError == null,
            onConfirmed: _submitConfirmed,
          ),
        ],
      ),
    );
  }
}
