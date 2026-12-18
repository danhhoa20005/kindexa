import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
import '../../domain/entities/principal_approval_entities.dart';
import 'principal_approval_card_wrapper.dart';
import 'principal_approval_detail_helpers.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Khối phê duyệt Nhân sự (Đơn nghỉ phép & Bổ sung chấm công) dùng **Lucian #455** kèm mở chi tiết (`PR03`).
class ApprovalHrSection extends StatelessWidget {
  const ApprovalHrSection({
    super.key,
    required this.currentUserId,
    required this.busy,
    required this.staffLeaves,
    required this.corrections,
    this.showCorrections = true,
    this.categoryFilter = 'all',
    required this.onReviewLeave,
    this.onReviewCorrection,
  });

  final String currentUserId;
  final bool busy;
  final List<StaffLeaveApprovalItem> staffLeaves;
  final List<TimekeepingCorrectionItem> corrections;
  final bool showCorrections;
  final String categoryFilter;
  final void Function(StaffLeaveApprovalItem item, bool approve) onReviewLeave;
  final void Function(TimekeepingCorrectionItem item, bool approve)? onReviewCorrection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showLeaves = categoryFilter == 'all' || categoryFilter == 'leave';
    final showCorr =
        showCorrections && onReviewCorrection != null && (categoryFilter == 'all' || categoryFilter == 'correction');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLeaves) ...[
          AppSectionHeader(title: l10n.prinStaffLeaveHeader(staffLeaves.length), topPadding: AppSpacing.xs),
          if (staffLeaves.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyStaffLeaveQueue)
          else
            for (final item in staffLeaves) ...[
              PrincipalApprovalCardWrapper(
                onTapDetail: () => PrincipalApprovalDetailSheets.staffLeave(
                  context,
                  item: item,
                  isSelf: item.isSelfRequested(currentUserId),
                  busy: busy,
                  onApprove: () => onReviewLeave(item, true),
                  onReject: () => onReviewLeave(item, false),
                ),
                child: LucianApprovalCard(
                  title: item.employeeName,
                  subtitle: l10n.prinLeaveDateRangeDays(
                    Formatters.date(item.startDate),
                    Formatters.date(item.endDate),
                    item.totalDays,
                  ),
                  highlightText: item.reason,
                  icon: Icons.event_busy_rounded,
                  phase: LucianApprovalPhase.pending,
                  approveLabel: l10n.prinApproveLeaveBtn,
                  rejectLabel: l10n.commonReject,
                  onApprove: (busy || item.isSelfRequested(currentUserId)) ? null : () => onReviewLeave(item, true),
                  onReject: (busy || item.isSelfRequested(currentUserId)) ? null : () => onReviewLeave(item, false),
                  metaChip: AppStatusChip(
                    label: item.isSelfRequested(currentUserId)
                        ? l10n.prinSelfCreatedTag
                        : PrincipalApprovalLabels.staffLeaveType(item.leaveType),
                    tone: item.isSelfRequested(currentUserId) ? StatusTone.danger : StatusTone.info,
                    dense: true,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        if (showCorr) ...[
          AppSectionHeader(title: l10n.prinCorrectionHeader(corrections.length), topPadding: AppSpacing.md),
          if (corrections.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyCorrectionQueue)
          else
            for (final item in corrections) ...[
              _CorrectionApprovalCard(
                item: item,
                isSelf: item.isSelfRequested(currentUserId),
                busy: busy,
                onApprove: () => onReviewCorrection!(item, true),
                onReject: () => onReviewCorrection!(item, false),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
      ],
    );
  }
}

class _CorrectionApprovalCard extends StatelessWidget {
  const _CorrectionApprovalCard({
    required this.item,
    required this.isSelf,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final TimekeepingCorrectionItem item;
  final bool isSelf;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typeLabel = PrincipalApprovalLabels.adjustmentType(item.adjustmentType);
    return PrincipalApprovalCardWrapper(
      onTapDetail: () => PrincipalApprovalDetailSheets.correction(
        context,
        item: item,
        isSelf: isSelf,
        busy: busy,
        onApprove: onApprove,
        onReject: onReject,
      ),
      child: LucianApprovalCard(
        title: item.employeeName,
        subtitle: l10n.prinCorrectionSubtitle(typeLabel, Formatters.date(item.workDate), item.requestedTime),
        highlightText: item.reason,
        icon: Icons.access_time_filled_rounded,
        phase: LucianApprovalPhase.pending,
        approveLabel: l10n.commonApprove,
        rejectLabel: l10n.commonReject,
        onApprove: (busy || isSelf) ? null : onApprove,
        onReject: (busy || isSelf) ? null : onReject,
        metaChip: isSelf
            ? AppStatusChip(label: l10n.prinSelfCreatedTag, tone: StatusTone.danger, dense: true)
            : (item.version > 2
                  ? AppStatusChip(label: 'v${item.version}', tone: StatusTone.neutral, dense: true)
                  : null),
        footerNote: isSelf ? l10n.prinNoSelfApproveOwnSlip : null,
      ),
    );
  }
}
