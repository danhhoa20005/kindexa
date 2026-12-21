import 'package:flutter/material.dart';

import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem chi tiết phiếu lương & ngoại lệ lương (`HR12` — CHỈ XEM cho HR).
///
/// SECURITY:
/// - Tôn trọng `PrivacyMask` cho toàn bộ số tiền.
/// - Tuyệt đối không tính toán lại lương ở phía client; chỉ hiển thị số liệu server trả về.
/// - Không có bất kỳ nút đối soát, điều chỉnh, phê duyệt hay chi trả nào cho vai trò HR.
Future<void> showHrPayrollExceptionDetailSheet(
  BuildContext context, {
  required HrPayrollEntry entry,
  required bool revealed,
  List<HrPayrollEntry> flaggedEntries = const [],
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) =>
        _HrPayrollDetailSheet(initialEntry: entry, initialRevealed: revealed, flaggedEntries: flaggedEntries),
  );
}

class _HrPayrollDetailSheet extends StatefulWidget {
  const _HrPayrollDetailSheet({
    required this.initialEntry,
    required this.initialRevealed,
    required this.flaggedEntries,
  });

  final HrPayrollEntry initialEntry;
  final bool initialRevealed;
  final List<HrPayrollEntry> flaggedEntries;

  @override
  State<_HrPayrollDetailSheet> createState() => _HrPayrollDetailSheetState();
}

class _HrPayrollDetailSheetState extends State<_HrPayrollDetailSheet> {
  late HrPayrollEntry _entry = widget.initialEntry;
  late bool _revealed = widget.initialRevealed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.payrollStatus(_entry.status);
    final workDaysStr = _entry.actualWorkDays == _entry.actualWorkDays.roundToDouble()
        ? '${_entry.actualWorkDays.round()}'
        : '${_entry.actualWorkDays}';
    final flags = _anomalyMessages(_entry, revealed: _revealed, l10n: l10n);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(_entry.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              l10n.hrOpsPayDetailSubtitle(
                _entry.employeeCode,
                PreschoolEnums.positionLabel(_entry.position),
                _entry.month.toString().padLeft(2, '0'),
                _entry.year,
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: PrivacyRevealButton(
              revealed: _revealed,
              onToggle: () => setState(() => _revealed = !_revealed),
              onAutoHide: () => setState(() => _revealed = false),
              showLabel: l10n.hrOpsPayShowAmounts,
              hideLabel: l10n.hrOpsPayHideAmounts,
            ),
          ),
          if (widget.flaggedEntries.length > 1) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final item in widget.flaggedEntries)
                  AppFilterChip(
                    label: item.employeeName,
                    selected: item.id == _entry.id,
                    onSelected: (_) => setState(() => _entry = item),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (flags.isNotEmpty) ...[
            LucianInlineAlert(
              tone: _entry.hasDeductionShortfall ? LucianAlertTone.danger : LucianAlertTone.warning,
              icon: Icons.warning_amber_rounded,
              title: l10n.hrOpsPayAnomaliesTitle(flags.length),
              message: flags.map((m) => '• $m').join('\n'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hrOpsPayDetailServerTitle,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                HrInfoLine(
                  label: l10n.hrOpsPayBaseSalary,
                  value: PrivacyMask.money(_entry.baseSalary, revealed: _revealed),
                ),
                HrInfoLine(
                  label: l10n.hrOpsPayActualDaysLabel,
                  value: l10n.hrOpsPayActualDaysValue(workDaysStr, _entry.standardWorkDays),
                ),
                HrInfoLine(
                  label: l10n.hrOpsLeaveTab,
                  value: l10n.hrOpsPayLeaveBreakdown(
                    _formatLeaveDays(_entry.paidLeaveDays),
                    _formatLeaveDays(_entry.unpaidLeaveDays),
                  ),
                ),
                HrInfoLine(
                  label: l10n.hrOpsPayPosAllowance,
                  value: PrivacyMask.money(_entry.positionAllowance, revealed: _revealed),
                ),
                HrInfoLine(
                  label: l10n.hrOpsLunchAllowance,
                  value: PrivacyMask.money(_entry.lunchAllowance, revealed: _revealed),
                ),
                if (_entry.otherAllowance > 0)
                  HrInfoLine(
                    label: l10n.hrOpsPayOtherAllowance,
                    value: PrivacyMask.money(_entry.otherAllowance, revealed: _revealed),
                  ),
                HrInfoLine(
                  label: l10n.hrOpsPayOvertime,
                  value:
                      '${HrStatusDisplay.minutesLabel(_entry.overtimeMinutes)} · '
                      '${PrivacyMask.money(_entry.overtimePay, revealed: _revealed)}',
                ),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  label: l10n.hrOpsPayInsDeduction,
                  value: PrivacyMask.money(_entry.insuranceDeduction, revealed: _revealed),
                ),
                HrInfoLine(
                  label: l10n.hrOpsPayAdvance,
                  value: PrivacyMask.money(_entry.advancePayment, revealed: _revealed),
                ),
                if (_entry.otherDeduction > 0)
                  HrInfoLine(
                    label: l10n.hrOpsPayOtherDeduction,
                    value: PrivacyMask.money(_entry.otherDeduction, revealed: _revealed),
                  ),
                if (_entry.deductionShortfall > 0)
                  HrInfoLine(
                    label: l10n.hrOpsPayShortfallLabel,
                    value: PrivacyMask.money(_entry.deductionShortfall, revealed: _revealed),
                  ),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  label: l10n.hrOpsPayGrossLabel,
                  value: PrivacyMask.money(_entry.grossSalary, revealed: _revealed),
                ),
                HrInfoLine(
                  label: l10n.hrOpsPayNetLabel,
                  value: PrivacyMask.money(_entry.netSalary, revealed: _revealed),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hrOpsPayInsTimelineTitle,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                HrInfoLine(
                  label: l10n.hrOpsPayInsConfirmLabel,
                  value: _entry.insuranceConfirmed ? l10n.hrOpsPayInsConfirmed : l10n.hrOpsPayInsUnconfirmed,
                ),
                if (_entry.insuranceBasisNote.isNotEmpty)
                  HrInfoLine(label: l10n.hrOpsPayInsBasisLabel, value: _entry.insuranceBasisNote),
                if (_entry.reviewedAt != null)
                  HrInfoLine(label: l10n.hrOpsPayReviewedAt, value: Formatters.dateTime(_entry.reviewedAt)),
                if (_entry.confirmedAt != null)
                  HrInfoLine(label: l10n.hrOpsPayConfirmedAt, value: Formatters.dateTime(_entry.confirmedAt)),
                if (_entry.paidAt != null)
                  HrInfoLine(label: l10n.hrOpsPayPaidAt, value: Formatters.dateTime(_entry.paidAt)),
                if (_entry.note.isNotEmpty) HrInfoLine(label: l10n.commonNote, value: _entry.note),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.lock_outline_rounded,
            title: l10n.hrOpsPayReadOnlyTitle,
            message: l10n.hrOpsPayReadOnlyMsg,
          ),
        ],
      ),
    );
  }

  static List<String> _anomalyMessages(HrPayrollEntry entry, {required bool revealed, required AppLocalizations l10n}) {
    return [
      if (entry.hasLowBaseSalary) l10n.hrOpsPayAnomalyLowBase(PrivacyMask.money(entry.baseSalary, revealed: revealed)),
      if (entry.hasDeductionShortfall)
        l10n.hrOpsPayAnomalyShortfall(PrivacyMask.money(entry.deductionShortfall, revealed: revealed)),
      if (entry.needsInsuranceConfirmation) l10n.hrOpsPayAnomalyNoIns,
    ];
  }

  static String _formatLeaveDays(double v) => v == v.truncateToDouble() ? '${v.toInt()}' : '$v';
}
