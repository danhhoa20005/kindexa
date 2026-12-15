import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/attendance_entities.dart';

/// Lưới 4 ô tổng hợp có mặt / đi muộn / vắng / có phép (2 cột, tự xuống dòng
/// khi chữ lớn). Dùng chung cho màn phụ huynh và hồ sơ học sinh.
class AttendanceTallyGrid extends StatelessWidget {
  const AttendanceTallyGrid({super.key, required this.tally, this.onTap});

  final AttendanceTally tally;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (l10n.statusPresent, tally.present, StatusTone.success, Icons.check_circle_outline),
      (l10n.statusLate, tally.late, StatusTone.warning, Icons.schedule),
      (l10n.statusAbsent, tally.absent, StatusTone.danger, Icons.cancel_outlined),
      (l10n.statusAbsentPermission, tally.absentPermission, StatusTone.info, Icons.event_busy_outlined),
    ];
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    return HnCardGrid(
      columns: isWide ? 4 : 2,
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
