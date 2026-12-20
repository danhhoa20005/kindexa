import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/attendance_entities.dart';

/// Lưới 2 ô tổng hợp điểm danh mầm non tối giản: Có mặt (gộp cả đến muộn) & Vắng (gộp cả có phép).
class AttendanceTallyGrid extends StatelessWidget {
  const AttendanceTallyGrid({super.key, required this.tally, this.onTap});

  final AttendanceTally tally;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (l10n.statusPresent, tally.present + tally.late, StatusTone.success, Icons.check_circle_outline),
      (l10n.statusAbsent, tally.absent + tally.absentPermission, StatusTone.danger, Icons.cancel_outlined),
    ];
    return HnCardGrid(
      columns: 2,
      compactColumns: 1,
      compactWidth: 340,
      compactTextScale: 1.35,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (label, value, tone, icon) in items)
          StatTile(label: label, value: '$value', icon: icon, tone: tone, onTap: onTap),
      ],
    );
  }
}
