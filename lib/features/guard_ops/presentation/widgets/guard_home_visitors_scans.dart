import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';

/// Danh sách khách đang ở trong trường (chạm thẻ mở **G06 Chi tiết khách**) kèm nút **Check-out** 1 chạm.
class GuardInsideVisitorsSection extends StatelessWidget {
  const GuardInsideVisitorsSection({
    super.key,
    required this.visitors,
    required this.busy,
    required this.onCheckout,
    this.onOpenDetail,
  });

  final List<GuardVisitor> visitors;
  final bool busy;
  final ValueChanged<GuardVisitor> onCheckout;
  final ValueChanged<GuardVisitor>? onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (visitors.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: context.semantic.success),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(l10n.guardNoVisitorsInside)),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final v in visitors) ...[
          AppCard(
            onTap: onOpenDetail == null ? null : () => onOpenDetail!(v),
            semanticLabel: l10n.guardVisitorDetailViewSemantic(v.fullName),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCardHeader(
                  title: Text(v.fullName, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    '${l10n.guardHostPrefix(v.hostName)}${v.organization.isEmpty ? '' : ' · ${v.organization}'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: l10n.guardCheckInAt(Formatters.time(v.checkInAt)),
                    tone: StatusTone.info,
                    dense: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(v.purpose, style: theme.textTheme.bodyMedium),
                if (v.badgeNumber.isNotEmpty || v.vehiclePlate.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    [
                      if (v.badgeNumber.isNotEmpty) l10n.guardBadgePrefix(v.badgeNumber),
                      if (v.vehiclePlate.isNotEmpty) l10n.guardVehiclePlatePrefix(v.vehiclePlate),
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.guardCheckoutVisitorBtn,
                  icon: Icons.logout_rounded,
                  variant: AppButtonVariant.outlined,
                  loading: busy,
                  onPressed: busy ? null : () => onCheckout(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

/// Dải sự kiện quét khuôn mặt / thẻ từ Hikvision gần nhất dạng [HnGroupedCard],
/// mặc định hiển thị gọn 3 lượt gần nhất và mở rộng toàn bộ khi cần.
class GuardLiveScanStrip extends StatefulWidget {
  const GuardLiveScanStrip({super.key, required this.events});

  final List<GuardLiveScanEvent> events;

  @override
  State<GuardLiveScanStrip> createState() => _GuardLiveScanStripState();
}

class _GuardLiveScanStripState extends State<GuardLiveScanStrip> {
  static const int _initialCap = 3;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final events = widget.events;
    if (events.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.face_retouching_natural_rounded, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(l10n.guardNoLiveScans)),
          ],
        ),
      );
    }

    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final canCap = events.length > _initialCap;
    final visible = (canCap && !_showAll) ? events.take(_initialCap) : events.take(10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnGroupedCard(
          children: [
            for (final evt in visible)
              HnGroupedRow(
                title: evt.fullName.isNotEmpty ? evt.fullName : evt.title,
                subtitle: [
                  if (evt.message.isNotEmpty) evt.message,
                  if (evt.className.isNotEmpty) evt.className,
                  if (evt.deviceName.isNotEmpty) evt.deviceName,
                ].join(' · '),
                icon: evt.subjectType == 'STUDENT' ? Icons.child_care_rounded : Icons.face_rounded,
                imageAsset: evt.subjectType == 'STUDENT'
                    ? HoaNangKitAssets.moduleProfile
                    : HoaNangKitAssets.moduleGateSecurity,
                tintContainer: evt.subjectType == 'STUDENT' ? sBg : pBg,
                tintForeground: evt.subjectType == 'STUDENT' ? sFg : pFg,
                trailing: evt.occurredAt == null
                    ? null
                    : AppStatusChip(label: Formatters.time(evt.occurredAt), tone: StatusTone.neutral, dense: true),
              ),
          ],
        ),
        if (canCap) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: _showAll ? l10n.mobileCollapseItems : l10n.mobileShowAllItems(events.length),
            icon: _showAll ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            variant: AppButtonVariant.tonal,
            onPressed: () => setState(() => _showAll = !_showAll),
          ),
        ],
      ],
    );
  }
}
