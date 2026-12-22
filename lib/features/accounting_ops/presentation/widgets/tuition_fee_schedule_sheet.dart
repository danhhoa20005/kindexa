import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet thêm / sửa biểu phí mẫu (`PUT /finance/fee-schedules`).
Future<FeeScheduleInput?> showFeeScheduleSheet(
  BuildContext context, {
  required AccountingMonth month,
  required List<FinanceClassroom> classrooms,
  FeeScheduleEntry? initial,
}) {
  return showAppBottomSheet<FeeScheduleInput>(
    context,
    builder: (_) => _FeeScheduleForm(month: month, classrooms: classrooms, initial: initial),
  );
}

class _FeeScheduleForm extends StatefulWidget {
  const _FeeScheduleForm({required this.month, required this.classrooms, this.initial});

  final AccountingMonth month;
  final List<FinanceClassroom> classrooms;
  final FeeScheduleEntry? initial;

  @override
  State<_FeeScheduleForm> createState() => _FeeScheduleFormState();
}

class _FeeScheduleFormState extends State<_FeeScheduleForm> {
  late String? _classroomId = widget.initial?.classroomId;
  late final _tuitionCtrl = TextEditingController(text: '${widget.initial?.tuitionBase ?? 3200000}');
  late final _mealCtrl = TextEditingController(text: '${widget.initial?.mealFee ?? 1100000}');
  late final _busCtrl = TextEditingController(text: '${widget.initial?.busFee ?? 0}');
  late final _extraCtrl = TextEditingController(text: '${widget.initial?.extraFee ?? 0}');
  late final _discountCtrl = TextEditingController(text: '${widget.initial?.discount ?? 0}');
  late final _dueCtrl = TextEditingController(
    text: widget.initial?.dueDate != null
        ? SchoolTime.dateKey(widget.initial!.dueDate!)
        : '${widget.month.monthKey}-25',
  );
  late final _noteCtrl = TextEditingController(text: widget.initial?.note ?? '');
  String? _error;

  @override
  void dispose() {
    _tuitionCtrl.dispose();
    _mealCtrl.dispose();
    _busCtrl.dispose();
    _extraCtrl.dispose();
    _discountCtrl.dispose();
    _dueCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final tuition = AccountingStatusHelpers.parseVnd(_tuitionCtrl.text);
    final meal = AccountingStatusHelpers.parseVnd(_mealCtrl.text);
    final bus = AccountingStatusHelpers.parseVnd(_busCtrl.text);
    final extra = AccountingStatusHelpers.parseVnd(_extraCtrl.text);
    final discount = AccountingStatusHelpers.parseVnd(_discountCtrl.text);
    if ([tuition, meal, bus, extra, discount].any((v) => v == null)) {
      setState(() => _error = l10n.acctErrFeesNonNegative);
      return;
    }
    final additionalTotal = (widget.initial?.additionalItems ?? const []).fold<int>(0, (sum, i) => sum + i.amount);
    final grossTotal = tuition! + meal! + bus! + extra! + additionalTotal;
    if (discount! > grossTotal) {
      setState(() => _error = l10n.acctErrDiscountExceedsRemaining);
      return;
    }
    if (SchoolTime.parseDateKey(_dueCtrl.text.trim()) == null) {
      setState(() => _error = l10n.acctErrDueDateFormatFull);
      return;
    }
    Navigator.of(context).pop(
      FeeScheduleInput(
        classroomId: _classroomId,
        period: widget.month.periodKey,
        tuitionBase: tuition,
        mealFee: meal,
        busFee: bus,
        extraFee: extra,
        additionalItems: widget.initial?.additionalItems ?? const [],
        discount: discount,
        dueDateKey: _dueCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initial == null
                  ? l10n.acctAddFeeSchedulePeriodTitle(widget.month.periodKey)
                  : l10n.acctUpdateFeeScheduleTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppFilterChip(
                  label: l10n.acctScopeSchoolDefault,
                  selected: _classroomId == null,
                  onSelected: (_) => setState(() => _classroomId = null),
                ),
                for (final c in widget.classrooms)
                  AppFilterChip(
                    label: c.name,
                    selected: _classroomId == c.id,
                    onSelected: (_) => setState(() => _classroomId = c.id),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.acctTuitionBaseVndField,
              controller: _tuitionCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctMealFeeVndField,
              controller: _mealCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctBusFeeVndField,
              controller: _busCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctExtraFeeVndField,
              controller: _extraCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.acctDiscountVndField,
              controller: _discountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctDueDateShortFormatField, controller: _dueCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctNoteLabel, controller: _noteCtrl),
            if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: l10n.acctSaveFeeScheduleBtn, icon: Icons.save_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
