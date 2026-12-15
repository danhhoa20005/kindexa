import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_row.dart';

/// Mở bottom sheet rà soát nhanh số lượng điểm danh trước khi gửi lưu lên máy chủ.
///
/// Trả về `true` khi giáo viên xác nhận lưu, `false` khi đóng hoặc quay lại kiểm tra.
Future<bool> showAttendanceReviewSheet(
  BuildContext context, {
  required List<AttendanceRow> rows,
  required int dirtyCount,
  String? dateDisplay,
}) async {
  final result = await showAppBottomSheet<bool>(
    context,
    builder: (_) => AttendanceReviewSheet(rows: rows, dirtyCount: dirtyCount, dateDisplay: dateDisplay),
  );
  return result ?? false;
}

/// Nội dung bottom sheet rà soát điểm danh trước khi lưu (public để kiểm thử độc lập).
class AttendanceReviewSheet extends StatelessWidget {
  const AttendanceReviewSheet({super.key, required this.rows, required this.dirtyCount, this.dateDisplay});

  final List<AttendanceRow> rows;
  final int dirtyCount;
  final String? dateDisplay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    var present = 0;
    var late = 0;
    var absent = 0;
    var permission = 0;
    var unmarked = 0;

    for (final row in rows) {
      switch (row.draftStatus) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.absentPermission:
          permission++;
        case null:
          unmarked++;
      }
    }
    final arrivedTotal = present + late;
    final absentTotal = absent + permission;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.attendanceReviewTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              [
                if (dateDisplay != null && dateDisplay!.isNotEmpty) l10n.attendanceReviewDate(dateDisplay!),
                l10n.attendanceReviewSummary(dirtyCount, rows.length),
              ].join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _ReviewCountTile(
                    label: l10n.statusAbsent,
                    count: absentTotal,
                    bg: semantic.dangerContainer,
                    fg: semantic.danger,
                    icon: Icons.cancel_outlined,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _ReviewCountTile(
                    label: l10n.statusPresent,
                    count: arrivedTotal,
                    bg: semantic.successContainer,
                    fg: semantic.success,
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ),
              ],
            ),
            if (unmarked > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              _ReviewCountTile(
                label: l10n.attendanceReviewUnmarked,
                count: unmarked,
                bg: semantic.neutralContainer,
                fg: semantic.neutral,
                icon: Icons.help_outline_rounded,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppNoticeBanner(
                tone: StatusTone.info,
                icon: Icons.info_outline_rounded,
                message: l10n.attendanceReviewUnmarkedHint(unmarked),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.attendanceReviewConfirmSave,
              icon: Icons.check_circle_outline_rounded,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.attendanceReviewBack,
              variant: AppButtonVariant.outlined,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCountTile extends StatelessWidget {
  const _ReviewCountTile({
    required this.label,
    required this.count,
    required this.bg,
    required this.fg,
    required this.icon,
  });

  final String label;
  final int count;
  final Color bg;
  final Color fg;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tactile = context.tactile;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.card,
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppReadableText(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '$count',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
