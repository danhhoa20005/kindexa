import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/guard_dashboard_entities.dart';

/// Biểu ngữ cảnh báo đỏ nổi bật chuẩn **Lucian #072** khi trường đang bật Chế độ khẩn cấp.
///
/// SECURITY (`guardController.js:973`): Bảo vệ KHÔNG có quyền kết thúc chế độ
/// khẩn cấp (`403`). Biểu ngữ này tuyệt đối KHÔNG hiển thị nút Kết thúc/Resolve
/// hay bất kỳ `ButtonStyleButton`/`IconButton` nào; chỉ hướng dẫn liên hệ Ban Giám hiệu.
class GuardEmergencyBanner extends StatelessWidget {
  const GuardEmergencyBanner({super.key, required this.emergency, this.onResolve, this.busy = false});

  final GuardEmergencyMode emergency;
  final VoidCallback? onResolve;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final actor = emergency.activatedByName.isEmpty ? l10n.guardSchoolStaffFallback : emergency.activatedByName;
    final timeSuffix = emergency.activatedAt == null
        ? ''
        : l10n.guardAtTimeSuffix(Formatters.time(emergency.activatedAt));
    final detailLines = <String>[
      emergency.title,
      if (emergency.instructions.isNotEmpty) emergency.instructions,
      l10n.guardActivatedByLine(actor, timeSuffix),
    ];

    return Semantics(
      liveRegion: true,
      label: l10n.guardEmergencyActiveSemantic(emergency.title),
      child: LucianInlineAlert(
        tone: LucianAlertTone.danger,
        icon: Icons.warning_amber_rounded,
        title: l10n.guardEmergencyActiveBannerTitle,
        message: detailLines.join('\n'),
        dismissible: false,
        action: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppStatusChip(
              label: emergency.level.label,
              tone: StatusTone.danger,
              icon: Icons.emergency_rounded,
              dense: true,
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: semantic.dangerContainer.withValues(alpha: isDark ? 0.55 : 0.85),
                borderRadius: AppRadius.input,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: semantic.danger),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.guardEmergencyContactBoardNote,
                      style: theme.textTheme.labelMedium?.copyWith(color: semantic.danger, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            if (onResolve != null && emergency.id.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n.guardResolveEmergencyBtn,
                icon: Icons.check_circle_outline_rounded,
                variant: AppButtonVariant.outlined,
                expand: false,
                loading: busy,
                onPressed: busy ? null : onResolve,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
