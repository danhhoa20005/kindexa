import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet lập hóa đơn hàng loạt 2 bước: Xem trước (`bulk/preview`) → Xác nhận lập (`bulk`).
Future<void> showBulkTuitionSheet(
  BuildContext context, {
  required AccountantTuitionBloc bloc,
  required AccountingMonth month,
  required List<FinanceClassroom> classrooms,
}) {
  bloc.add(const AccountantTuitionBulkPreviewCleared());
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _BulkTuitionForm(month: month, classrooms: classrooms),
    ),
  );
}

class _BulkTuitionForm extends StatefulWidget {
  const _BulkTuitionForm({required this.month, required this.classrooms});

  final AccountingMonth month;
  final List<FinanceClassroom> classrooms;

  @override
  State<_BulkTuitionForm> createState() => _BulkTuitionFormState();
}

class _BulkTuitionFormState extends State<_BulkTuitionForm> {
  final _tuitionCtrl = TextEditingController(text: '3200000');
  final _mealCtrl = TextEditingController(text: '1100000');
  final _busCtrl = TextEditingController(text: '0');
  final _extraCtrl = TextEditingController(text: '0');
  final _discountCtrl = TextEditingController(text: '0');
  late final _dueDateCtrl = TextEditingController(text: '${widget.month.monthKey}-25');
  final _noteCtrl = TextEditingController();
  bool _applyToAll = true;
  String? _classroomId;
  bool _deductPriorMeal = true;
  String? _error;

  List<TextEditingController> get _controllers => [
    _tuitionCtrl,
    _mealCtrl,
    _busCtrl,
    _extraCtrl,
    _discountCtrl,
    _dueDateCtrl,
    _noteCtrl,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.classrooms.isNotEmpty) _classroomId = widget.classrooms.first.id;
    for (final ctrl in _controllers) {
      ctrl.addListener(_onFormChanged);
    }
  }

  void _onFormChanged() {
    if (!mounted) return;
    final bloc = context.read<AccountantTuitionBloc>();
    if (bloc.state.bulkPreview != null && !bloc.state.isBulkPreviewValidFor(_tryBuildCurrentInput())) {
      bloc.add(const AccountantTuitionBulkPreviewCleared());
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (final ctrl in _controllers) {
      ctrl.removeListener(_onFormChanged);
      ctrl.dispose();
    }
    super.dispose();
  }

  /// Dựng bản chụp đầu vào hiện tại mà không sinh hiệu ứng phụ (`R1`).
  BulkTuitionInput? _tryBuildCurrentInput() {
    final tuition = AccountingStatusHelpers.parseVnd(_tuitionCtrl.text);
    final meal = AccountingStatusHelpers.parseVnd(_mealCtrl.text);
    final bus = AccountingStatusHelpers.parseVnd(_busCtrl.text);
    final extra = AccountingStatusHelpers.parseVnd(_extraCtrl.text);
    final discount = AccountingStatusHelpers.parseVnd(_discountCtrl.text);
    if ([tuition, meal, bus, extra, discount].any((v) => v == null)) return null;
    if (discount! > tuition! + meal! + bus! + extra!) return null;
    if (!_applyToAll && (_classroomId == null || _classroomId!.isEmpty)) return null;
    if (SchoolTime.parseDateKey(_dueDateCtrl.text.trim()) == null) return null;
    return BulkTuitionInput(
      classroomId: _applyToAll ? null : _classroomId,
      applyToAll: _applyToAll,
      period: widget.month.periodKey,
      tuitionBase: tuition,
      mealFee: meal,
      busFee: bus,
      extraFee: extra,
      discount: discount,
      dueDateKey: _dueDateCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      deductPriorMeal: _deductPriorMeal,
    );
  }

  void _invalidateStalePreviewIfNeeded() {
    final bloc = context.read<AccountantTuitionBloc>();
    if (bloc.state.bulkPreview != null && !bloc.state.isBulkPreviewValidFor(_tryBuildCurrentInput())) {
      bloc.add(const AccountantTuitionBulkPreviewCleared());
    }
  }

  BulkTuitionInput? _buildInput() {
    final l10n = context.l10n;
    final tuition = AccountingStatusHelpers.parseVnd(_tuitionCtrl.text);
    final meal = AccountingStatusHelpers.parseVnd(_mealCtrl.text);
    final bus = AccountingStatusHelpers.parseVnd(_busCtrl.text);
    final extra = AccountingStatusHelpers.parseVnd(_extraCtrl.text);
    final discount = AccountingStatusHelpers.parseVnd(_discountCtrl.text);
    if ([tuition, meal, bus, extra, discount].any((v) => v == null)) {
      setState(() => _error = l10n.acctErrAmountsNonNegative);
      return null;
    }
    if (discount! > tuition! + meal! + bus! + extra!) {
      setState(() => _error = l10n.acctErrDiscountExceedsRemaining);
      return null;
    }
    if (!_applyToAll && (_classroomId == null || _classroomId!.isEmpty)) {
      setState(() => _error = l10n.acctErrSelectClassroom);
      return null;
    }
    if (SchoolTime.parseDateKey(_dueDateCtrl.text.trim()) == null) {
      setState(() => _error = l10n.acctErrDueDateFormat);
      return null;
    }
    setState(() => _error = null);
    return _tryBuildCurrentInput();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantTuitionBloc, AccountantTuitionState>(
      builder: (context, state) {
        final currentInput = _tryBuildCurrentInput();
        final preview = state.isBulkPreviewValidFor(currentInput) ? state.bulkPreview : null;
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
                Text(l10n.acctBulkCreateTitle(widget.month.periodKey), style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    AppFilterChip(
                      label: l10n.acctScopeWholeSchool,
                      selected: _applyToAll,
                      onSelected: (_) {
                        setState(() => _applyToAll = true);
                        _invalidateStalePreviewIfNeeded();
                      },
                    ),
                    AppFilterChip(
                      label: l10n.acctScopeByClass,
                      selected: !_applyToAll,
                      onSelected: (_) {
                        setState(() => _applyToAll = false);
                        _invalidateStalePreviewIfNeeded();
                      },
                    ),
                  ],
                ),
                if (!_applyToAll && widget.classrooms.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final cls in widget.classrooms)
                        AppFilterChip(
                          label: cls.name,
                          selected: _classroomId == cls.id,
                          onSelected: (_) {
                            setState(() => _classroomId = cls.id);
                            _invalidateStalePreviewIfNeeded();
                          },
                        ),
                    ],
                  ),
                ],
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
                  label: l10n.acctOtherExtraVndField,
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
                AppTextField(label: l10n.acctDueDateFieldFormat, controller: _dueDateCtrl),
                const SizedBox(height: AppSpacing.xs),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.acctDeductPriorMealSwitch),
                  value: _deductPriorMeal,
                  onChanged: (v) {
                    setState(() => _deductPriorMeal = v);
                    _invalidateStalePreviewIfNeeded();
                  },
                ),
                AppTextField(label: l10n.acctGeneralNoteField, controller: _noteCtrl),
                if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
                if (preview != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.acctPreviewResultHeader, style: theme.textTheme.titleSmall),
                        MoneyRow(
                          label: l10n.acctStudentCountLabel,
                          value: l10n.acctStudentsCountUnit(preview.studentCount),
                        ),
                        MoneyRow(
                          label: l10n.acctAlreadyInvoicedLabel,
                          value: l10n.acctStudentsCountUnit(preview.existingCount),
                        ),
                        MoneyRow(label: l10n.acctStandardPerStudentLabel, value: Formatters.money(preview.perStudent)),
                        if (preview.totalMealCreditDeduction > 0)
                          MoneyRow(
                            label: l10n.acctMealCreditDeductionLabel(preview.mealCreditStudents),
                            value: '-${Formatters.money(preview.totalMealCreditDeduction)}',
                            valueColor: semantic.info,
                          ),
                        MoneyRow(
                          label: l10n.acctEstimatedTotalLabel,
                          value: Formatters.money(preview.totalAmount),
                          emphasize: true,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.acctStep1PreviewBtn,
                  icon: Icons.preview_outlined,
                  variant: AppButtonVariant.outlined,
                  loading: state.bulkPreviewLoading,
                  onPressed: () {
                    final input = _buildInput();
                    if (input != null) context.read<AccountantTuitionBloc>().add(AccountantTuitionBulkPreviewed(input));
                  },
                ),
                if (preview != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    label: preview.hasCreatableStudents
                        ? l10n.acctStep2ConfirmCreateBtn(preview.creatableCount)
                        : l10n.acctCannotCreateDuplicate,
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: (preview.hasCreatableStudents && state.bulkPreviewInput != null)
                        ? () {
                            final approvedInput = state.bulkPreviewInput!;
                            if (!state.isBulkPreviewValidFor(_tryBuildCurrentInput())) return;
                            context.read<AccountantTuitionBloc>().add(AccountantTuitionBulkCreated(approvedInput));
                            Navigator.of(context).pop();
                          }
                        : null,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
