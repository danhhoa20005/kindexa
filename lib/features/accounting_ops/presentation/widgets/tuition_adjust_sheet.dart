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
import '../../domain/entities/tuition_ops_entities.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet điều chỉnh miễn giảm / phụ thu hóa đơn (`POST /finance/tuition/:id/adjustments`).
Future<InvoiceAdjustmentInput?> showAdjustInvoiceSheet(BuildContext context, {required AccountantInvoice invoice}) =>
    showAppBottomSheet<InvoiceAdjustmentInput>(context, builder: (_) => _AdjustInvoiceForm(invoice: invoice));

class _AdjustInvoiceForm extends StatefulWidget {
  const _AdjustInvoiceForm({required this.invoice});
  final AccountantInvoice invoice;

  @override
  State<_AdjustInvoiceForm> createState() => _AdjustInvoiceFormState();
}

class _AdjustInvoiceFormState extends State<_AdjustInvoiceForm> {
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String _type = 'discount';
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0) return setState(() => _error = l10n.acctErrAdjustPositive);
    if (_type == 'discount' && amount > widget.invoice.remainingAmount) {
      return setState(() => _error = l10n.acctErrDiscountExceedsRemaining);
    }
    if (_reasonCtrl.text.trim().length < 5) return setState(() => _error = l10n.acctErrAdjustReasonMinLen);
    Navigator.of(context).pop(
      InvoiceAdjustmentInput(
        invoiceId: widget.invoice.id,
        type: _type,
        amount: amount,
        reason: _reasonCtrl.text.trim(),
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
            Text(l10n.acctAdjustInvoiceTitle, style: Theme.of(context).textTheme.titleMedium),
            Text(widget.invoice.studentName, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final (value, label) in [
                  ('discount', l10n.acctDiscountLabel),
                  ('surcharge', l10n.acctSurchargeLabel),
                ])
                  AppFilterChip(
                    label: label,
                    selected: _type == value,
                    onSelected: (_) => setState(() => _type = value),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.acctAmountVndField,
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndThousandsInputFormatter()],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: l10n.acctAdjustReasonField, controller: _reasonCtrl, maxLines: 2),
            if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: l10n.acctSaveAdjustmentBtn, icon: Icons.save_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
