import 'package:flutter/material.dart';

import '../assets/app_svg.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_readable_text.dart';
import 'app_status_chip.dart';
import 'lucian_rolling_metric.dart';

/// Ánh xạ mã trạng thái từ API sang nhãn + tông màu + icon hiển thị.
///
/// NOTE: Giá trị lạ (enum mới từ backend) hiển thị an toàn là "Không xác định"
/// và không bao giờ được gửi ngược lên server.
class StatusPresentation {
  const StatusPresentation(this.label, this.tone, this.icon);

  final String label;
  final StatusTone tone;
  final IconData icon;

  /// Trạng thái điểm danh mầm non tối giản: chỉ Có mặt (Xanh) và Vắng (Đỏ) + Chưa điểm danh.
  static StatusPresentation attendance(BuildContext context, String? status) {
    final l10n = context.l10n;
    return switch (status) {
      'present' || 'late' => StatusPresentation(l10n.statusPresent, StatusTone.success, Icons.check_circle_outline),
      'absent' ||
      'absent_permission' ||
      'absent_no_permission' => StatusPresentation(l10n.statusAbsent, StatusTone.danger, Icons.cancel_outlined),
      null ||
      '' ||
      'unmarked' ||
      'not_recorded' ||
      'not_marked' => StatusPresentation(l10n.statusNotRecorded, StatusTone.neutral, Icons.radio_button_unchecked),
      _ => StatusPresentation(l10n.statusUnknown, StatusTone.neutral, Icons.help_outline),
    };
  }

  /// Trạng thái yêu cầu/đơn: pending | approved | rejected | cancelled | responded |
  /// scheduled | confirmed.
  static StatusPresentation request(BuildContext context, String? status) {
    final l10n = context.l10n;
    return switch (status) {
      'pending' => StatusPresentation(l10n.statusPending, StatusTone.warning, Icons.hourglass_top_rounded),
      'approved' => StatusPresentation(l10n.statusApproved, StatusTone.success, Icons.check_circle_outline),
      'rejected' => StatusPresentation(l10n.statusRejected, StatusTone.danger, Icons.block),
      'cancelled' => StatusPresentation(l10n.statusCancelled, StatusTone.neutral, Icons.remove_circle_outline),
      'responded' => StatusPresentation(l10n.statusResponded, StatusTone.success, Icons.mark_chat_read_outlined),
      'scheduled' => StatusPresentation(l10n.statusScheduled, StatusTone.info, Icons.event_available_outlined),
      'confirmed' => StatusPresentation(l10n.statusConfirmed, StatusTone.success, Icons.verified_outlined),
      _ => StatusPresentation(l10n.statusUnknown, StatusTone.neutral, Icons.help_outline),
    };
  }

  /// Trạng thái hóa đơn: paid | partial | unpaid | cancelled.
  static StatusPresentation invoice(BuildContext context, String? status) {
    final l10n = context.l10n;
    return switch (status) {
      'paid' => StatusPresentation(l10n.statusPaid, StatusTone.success, Icons.check_circle_outline),
      'partial' || 'partially_paid' => StatusPresentation(l10n.statusPartial, StatusTone.warning, Icons.timelapse),
      'unpaid' ||
      'pending' ||
      'overdue' => StatusPresentation(l10n.statusUnpaid, StatusTone.danger, Icons.error_outline),
      'cancelled' => StatusPresentation(l10n.statusCancelled, StatusTone.neutral, Icons.remove_circle_outline),
      _ => StatusPresentation(l10n.statusUnknown, StatusTone.neutral, Icons.help_outline),
    };
  }

  Widget chip({bool dense = false}) => AppStatusChip(label: label, tone: tone, icon: icon, dense: dense);
}

/// Dòng thông tin icon + nhãn + giá trị.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xxs,
                children: [
                  Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ô thống kê phẳng chuẩn Green & Sunshine (Spec §6: viền 2dp, không bóng mờ, lip 3dp khi nhấn được).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.tone = StatusTone.primary,
    this.onTap,
    this.labelAboveValue = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final StatusTone tone;
  final VoidCallback? onTap;
  final bool labelAboveValue;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppStatusChip.toneColors(context, tone);
    final theme = Theme.of(context);
    final tactile = context.tactile;

    final tile = Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: Offset(0, onTap != null ? 3 : 2))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            child: labelAboveValue
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xxs,
                    children: [
                      Row(
                        spacing: AppSpacing.xs,
                        children: [
                          Icon(icon, color: fg, size: AppSizes.iconSm),
                          Expanded(
                            child: Text(
                              label,
                              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                      LucianRollingMetric(
                        value: value,
                        style: theme.textTheme.titleLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.input),
                        child: Icon(icon, color: fg, size: AppSizes.icon),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LucianRollingMetric(
                              value: value,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            AppReadableText(
                              label,
                              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              preferSingleLine: true,
                              minSingleLineScale: 0.88,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    return Semantics(
      label: '$label: $value',
      button: onTap != null,
      enabled: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: onTap == null ? tile : AppPressScale(onTap: onTap, pressedScale: 0.975, child: tile),
    );
  }
}
