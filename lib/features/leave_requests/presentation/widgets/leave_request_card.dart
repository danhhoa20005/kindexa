import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/leave_request.dart';

/// Định dạng khoảng ngày nghỉ `dd/MM/yyyy` hoặc `dd/MM/yyyy – dd/MM/yyyy` theo locale hiện tại.
String formatLeaveDateRange(BuildContext context, LeaveRequest item) {
  final locale = Localizations.localeOf(context).languageCode;
  final start = SchoolTime.parseDateKey(item.startDate);
  final end = SchoolTime.parseDateKey(item.endDate);
  final startText = start != null ? Formatters.date(start, locale) : item.startDate;
  final endText = end != null ? Formatters.date(end, locale) : item.endDate;
  if (item.startDate == item.endDate || endText.isEmpty) return startText;
  return context.l10n.leaveRequestsDateRange(startText, endText);
}

/// Quy đổi kết quả lỗi khi hủy đơn nghỉ của phụ huynh sang thông điệp trung thực, thân thiện.
String leaveCancelFailureMessage(AppLocalizations l10n, Failure failure) {
  final unsupported =
      failure is NotFoundFailure ||
      failure is ModuleUnavailableFailure ||
      (failure is ServerFailure && const {404, 405, 501}.contains(failure.statusCode)) ||
      (failure is UnknownFailure && _looksLikeUnsupportedCancel(failure.message));
  if (unsupported) return l10n.rdLeaveCancelNotOpenYet;
  if (failure is ConflictFailure) return l10n.rdLeaveCancelNoLongerAllowed;
  return failureMessage(l10n, failure);
}

bool _looksLikeUnsupportedCancel(String? rawMessage) {
  if (rawMessage == null) return false;
  final lower = rawMessage.toLowerCase();
  return lower.contains('404') || lower.contains('405') || lower.contains('501') || lower.contains('cannot patch');
}

/// Hiển thị chip trạng thái đơn xin nghỉ (ưu tiên `rdLeaveStatusCancelled` cho `'cancelled'`).
Widget buildLeaveStatusChip(BuildContext context, String status) {
  if (status == 'cancelled') {
    return AppStatusChip(
      label: context.l10n.rdLeaveStatusCancelled,
      tone: StatusTone.neutral,
      icon: Icons.remove_circle_outline,
      dense: true,
    );
  }
  return StatusPresentation.request(context, status).chip(dense: true);
}

/// Thẻ hiển thị một đơn xin nghỉ (dùng chung cho phụ huynh và giáo viên).
///
/// SECURITY: TUYỆT ĐỐI KHÔNG có nút duyệt/từ chối nào vì quyền duyệt đơn chỉ thuộc
/// Ban giám hiệu/Admin theo hợp đồng backend (quy tắc 59.4).
class LeaveRequestCard extends StatelessWidget {
  const LeaveRequestCard({
    super.key,
    required this.item,
    this.showStudent = false,
    this.showRequester = false,
    this.cancelling = false,
    this.onCancel,
    this.todayAttendanceStatusLabel,
    this.approvedSyncWarning,
    this.onOpenAttendance,
  });

  final LeaveRequest item;
  final bool showStudent;
  final bool showRequester;
  final bool cancelling;
  final VoidCallback? onCancel;
  final String? todayAttendanceStatusLabel;
  final String? approvedSyncWarning;
  final VoidCallback? onOpenAttendance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showStudent && item.studentName.isNotEmpty) Text(item.studentName, style: theme.textTheme.titleSmall),
              buildLeaveStatusChip(context, item.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  formatLeaveDateRange(context, item),
                  style: showStudent ? theme.textTheme.bodyMedium : theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(item.reason, style: theme.textTheme.bodyMedium),
          if (showRequester && item.requesterName.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.leaveRequestsRequester(item.requesterName), style: muted),
          ],
          if (approvedSyncWarning != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: context.semantic.warningContainer,
                borderRadius: AppRadius.input,
                border: Border.all(color: context.semantic.warning.withValues(alpha: 0.45)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning_amber_rounded, size: AppSizes.iconSm, color: context.semantic.warning),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          approvedSyncWarning!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: context.semantic.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (onOpenAttendance != null)
                    TextButton.icon(
                      onPressed: onOpenAttendance,
                      icon: const Icon(Icons.open_in_new_rounded, size: AppSizes.iconSm),
                      label: Text(l10n.ptUpLeaveOpenClassAttendance),
                    ),
                ],
              ),
            ),
          ] else if (todayAttendanceStatusLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: AppRadius.input,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.fact_check_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          l10n.rdLeaveTeacherAttStatus(todayAttendanceStatusLabel!),
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  if (onOpenAttendance != null)
                    TextButton.icon(
                      onPressed: onOpenAttendance,
                      icon: const Icon(Icons.open_in_new_rounded, size: AppSizes.iconSm),
                      label: Text(l10n.ptUpLeaveOpenClassAttendance),
                    ),
                ],
              ),
            ),
          ],
          if (item.hasReview) ...[
            const Divider(height: AppSpacing.lg),
            Text(l10n.leaveRequestsReviewSection, style: theme.textTheme.labelLarge),
            if (item.reviewNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(item.reviewNote, style: theme.textTheme.bodyMedium),
            ],
            if (item.reviewerName.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(l10n.leaveRequestsReviewer(item.reviewerName), style: muted),
            ],
          ],
          if (onCancel != null && item.status == 'pending') ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.rdLeaveCancelBtn,
              icon: Icons.cancel_outlined,
              variant: AppButtonVariant.outlined,
              loading: cancelling,
              onPressed: onCancel,
            ),
          ],
        ],
      ),
    );
  }
}
