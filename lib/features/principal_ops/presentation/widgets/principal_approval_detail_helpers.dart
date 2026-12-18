import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_approval_detail_sheet.dart';
import 'principal_approval_labels.dart';
import 'principal_menu_detail_sheet.dart';

/// Bộ hàm mở sheet chi tiết theo từng loại hồ sơ phê duyệt (`PR03`).
abstract final class PrincipalApprovalDetailSheets {
  static Future<void> payroll(
    BuildContext context, {
    required PayrollApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onConfirm,
    required VoidCallback onReopen,
  }) {
    final l10n = context.l10n;
    return showPrincipalApprovalDetailSheet(
      context,
      title: l10n.prinDetailPayrollTitle(item.employeeName),
      subtitle: l10n.prinDetailPayrollSubtitle(item.employeeCode, item.month, item.year),
      statusChip: AppStatusChip(
        label: isSelf ? l10n.prinSelfCreatedTag : PrincipalApprovalLabels.payrollStatus(item.status),
        tone: isSelf ? StatusTone.danger : (item.status == 'reviewed' ? StatusTone.warning : StatusTone.success),
        dense: true,
      ),
      rows: [
        (l10n.prinFieldDepartment, item.departmentName.isEmpty ? l10n.prinNoDepartment : item.departmentName),
        (l10n.prinFieldPayrollRole, PrincipalApprovalLabels.roleLabel(item.payrollRole)),
        (
          l10n.prinFieldActualWorkdays,
          l10n.prinWorkdaysRatioValue(item.formattedActualWorkDays, item.standardWorkDays),
        ),
        (l10n.prinFieldCurrentStatus, PrincipalApprovalLabels.payrollStatus(item.status)),
      ],
      maskedGrossSalary: item.grossSalary,
      maskedNetSalary: item.netSalary,
      footerWarning: isSelf ? l10n.prinNoSelfApproveOwnPayroll : null,
      approveLabel: item.status == 'reviewed' ? l10n.prinConfirmPayrollApprovalBtn : l10n.prinReopenPayrollTitle,
      onApprove: item.status == 'reviewed' ? ((busy || isSelf) ? null : onConfirm) : (busy ? null : onReopen),
    );
  }

  static Future<void> expense(
    BuildContext context, {
    required OperatingExpenseApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    return showPrincipalApprovalDetailSheet(
      context,
      title: l10n.prinDetailExpenseTitle(item.payee),
      subtitle: l10n.prinCreatedByLabel(item.requestedByName),
      statusChip: AppStatusChip(label: Formatters.money(item.amount), tone: StatusTone.warning, dense: true),
      rows: [
        (l10n.prinFieldExpenseCategory, PrincipalApprovalLabels.operatingExpenseCategory(item.category)),
        (l10n.prinFieldRequestedAmount, Formatters.money(item.amount)),
        (l10n.prinFieldExpenseDesc, item.description),
        if (item.createdAt != null) (l10n.prinFieldCreatedDate, Formatters.dateTime(item.createdAt)),
      ],
      footerWarning: isSelf ? l10n.prinNoSelfApproveProposal : null,
      onApprove: (busy || isSelf) ? null : onApprove,
      onReject: (busy || isSelf) ? null : onReject,
    );
  }

  static Future<void> refund(
    BuildContext context, {
    required RefundApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    return showPrincipalApprovalDetailSheet(
      context,
      title: l10n.prinDetailRefundTitle(item.studentName),
      subtitle: l10n.prinClassPeriodSubtitle(item.className, item.period),
      statusChip: AppStatusChip(label: Formatters.money(item.amount), tone: StatusTone.info, dense: true),
      rows: [
        (l10n.prinFieldRefundAmount, Formatters.money(item.amount)),
        (l10n.prinFieldRefundReason, item.reason),
        (l10n.prinFieldRequester, item.requestedByName),
        if (item.invoiceId.isNotEmpty) (l10n.prinFieldInvoiceCode, item.invoiceId),
        if (item.createdAt != null) (l10n.prinFieldCreatedAt, Formatters.dateTime(item.createdAt)),
      ],
      footerWarning: isSelf ? l10n.prinNoSelfApproveRequest : null,
      approveLabel: l10n.prinApproveRefundBtn,
      onApprove: (busy || isSelf) ? null : onApprove,
      onReject: (busy || isSelf) ? null : onReject,
    );
  }

  static Future<void> staffLeave(
    BuildContext context, {
    required StaffLeaveApprovalItem item,
    bool isSelf = false,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    return showPrincipalApprovalDetailSheet(
      context,
      title: l10n.prinDetailStaffLeaveTitle(item.employeeName),
      subtitle: '${item.employeeCode} · ${item.departmentName}',
      statusChip: AppStatusChip(
        label: isSelf ? l10n.prinSelfCreatedTag : PrincipalApprovalLabels.staffLeaveType(item.leaveType),
        tone: isSelf ? StatusTone.danger : StatusTone.info,
        dense: true,
      ),
      rows: [
        (l10n.prinFieldLeaveDuration, '${Formatters.date(item.startDate)} → ${Formatters.date(item.endDate)}'),
        (l10n.prinFieldLeaveDays, l10n.prinDaysCount(item.totalDays)),
        (l10n.prinFieldReason, item.reason),
      ],
      footerWarning: isSelf ? l10n.prinNoSelfApproveRequest : null,
      approveLabel: l10n.prinApproveLeaveBtn,
      onApprove: (busy || isSelf) ? null : onApprove,
      onReject: (busy || isSelf) ? null : onReject,
    );
  }

  static Future<void> correction(
    BuildContext context, {
    required TimekeepingCorrectionItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    return showPrincipalApprovalDetailSheet(
      context,
      title: l10n.prinDetailCorrectionTitle(item.employeeName),
      subtitle: PrincipalApprovalLabels.adjustmentType(item.adjustmentType),
      statusChip: AppStatusChip(label: l10n.prinVersionLabel(item.version), tone: StatusTone.neutral, dense: true),
      rows: [
        (l10n.prinFieldWorkDate, Formatters.date(item.workDate)),
        (l10n.prinFieldRequestedTime, item.requestedTime),
        (l10n.prinFieldAdjustmentReason, item.reason),
      ],
      footerWarning: isSelf ? l10n.prinNoSelfApproveOwnCorrection : null,
      onApprove: (busy || isSelf) ? null : onApprove,
      onReject: (busy || isSelf) ? null : onReject,
    );
  }

  static Future<void> menu(
    BuildContext context, {
    required WeeklyMenuApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReturn,
  }) => showPrincipalMenuDetailSheet(
    context,
    item: item,
    isSelf: isSelf,
    busy: busy,
    onApprove: onApprove,
    onReturn: onReturn,
  );

  static Future<void> kitchenRequest(
    BuildContext context, {
    required KitchenRequestApprovalItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    final (prioLabel, prioTone) = PrincipalApprovalLabels.priorityBadge(item.priority);
    return showPrincipalApprovalDetailSheet(
      context,
      title: '${item.requestCode} · ${item.title}',
      subtitle: l10n.prinCreatedByLabel(item.requestedByName),
      statusChip: AppStatusChip(label: prioLabel, tone: prioTone, dense: true),
      rows: [
        (l10n.prinFieldRequestType, PrincipalApprovalLabels.kitchenRequestType(item.requestType)),
        (l10n.prinFieldTotalEstimate, Formatters.money(item.totalEstimatedCost)),
        if (item.neededByDate != null) (l10n.prinFieldNeededBy, Formatters.date(item.neededByDate)),
        if (item.createdAt != null) (l10n.prinFieldCreatedAt, Formatters.dateTime(item.createdAt)),
      ],
      lineItems: item.items,
      approveLabel: l10n.prinApproveProposalBtn,
      onApprove: busy ? null : onApprove,
      onReject: busy ? null : onReject,
    );
  }

  static Future<void> procurement(
    BuildContext context, {
    required ProcurementRequestApprovalItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    final (urgLabel, urgTone) = PrincipalApprovalLabels.priorityBadge(item.urgency);
    return showPrincipalApprovalDetailSheet(
      context,
      title: '${PrincipalApprovalLabels.procurementCategory(item.category)} · ${item.requesterName}',
      subtitle: item.requesterDepartment,
      statusChip: AppStatusChip(label: urgLabel, tone: urgTone, dense: true),
      rows: [
        (l10n.prinFieldTotalEstimate, Formatters.money(item.totalEstimatedCost)),
        (l10n.prinFieldProcurementReason, item.reason),
        if (item.neededByDate != null) (l10n.prinFieldNeededBy, Formatters.date(item.neededByDate)),
        if (item.createdAt != null) (l10n.prinFieldCreatedAt, Formatters.dateTime(item.createdAt)),
      ],
      lineItems: item.items,
      approveLabel: l10n.prinApproveProcurementBtn,
      onApprove: busy ? null : onApprove,
      onReject: busy ? null : onReject,
    );
  }

  static Future<void> studentLeave(
    BuildContext context, {
    required StudentLeaveItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    return showPrincipalApprovalDetailSheet(
      context,
      title: l10n.prinDetailStudentLeaveTitle(item.studentName),
      subtitle: l10n.prinClassParentSubtitle(item.className, item.requesterName),
      rows: [
        (
          l10n.prinFieldLeaveDuration,
          '${Formatters.dateKeyDisplay(item.startDate)} → ${Formatters.dateKeyDisplay(item.endDate)}',
        ),
        (l10n.prinFieldReason, item.reason),
        if (item.reviewNote.isNotEmpty) (l10n.prinFieldReviewNote, item.reviewNote),
      ],
      approveLabel: l10n.prinApproveRequest,
      onApprove: (busy || item.status != 'pending') ? null : onApprove,
      onReject: (busy || item.status != 'pending') ? null : onReject,
    );
  }

  static Future<void> profileChange(
    BuildContext context, {
    required ProfileChangeRequestItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final l10n = context.l10n;
    return showPrincipalApprovalDetailSheet(
      context,
      title: l10n.prinDetailProfileChangeTitle(item.studentName),
      subtitle: l10n.prinClassParentSubtitle(item.className, item.requesterName),
      rows: [
        if (item.createdAt != null) (l10n.prinFieldSubmittedAt, Formatters.dateTime(item.createdAt)),
        if (item.reviewNote.isNotEmpty) (l10n.prinFieldReviewNote, item.reviewNote),
      ],
      profileChanges: item.changes.isNotEmpty
          ? item.changes
          : {for (final f in item.changedFields) f: l10n.prinRequestedUpdateFallback},
      approveLabel: l10n.prinApproveUpdateBtn,
      onApprove: (busy || item.status != 'pending') ? null : onApprove,
      onReject: (busy || item.status != 'pending') ? null : onReject,
    );
  }
}
