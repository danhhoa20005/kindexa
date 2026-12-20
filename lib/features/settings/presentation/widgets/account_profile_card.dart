import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../auth/domain/entities/auth_entities.dart';

/// Thẻ hồ sơ & đơn vị tinh gọn ở đầu màn hình Menu:
/// hiển thị avatar, họ tên, huy hiệu vai trò + tên đăng nhập, cơ sở đang hoạt động
/// và dải liên hệ đã che bảo mật (có nút mắt bật/tắt), không chiếm dụng quá nhiều chiều dọc.
class AccountProfileCard extends StatefulWidget {
  const AccountProfileCard({super.key, required this.session, this.onTap});

  final AuthSession session;
  final VoidCallback? onTap;

  @override
  State<AccountProfileCard> createState() => _AccountProfileCardState();
}

class _AccountProfileCardState extends State<AccountProfileCard> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final user = widget.session.user;
    final tenant = widget.session.tenant;

    final roleLabel = user.role == UserRole.parent
        ? l10n.settingsRoleParent
        : (user.position.isNotEmpty ? PreschoolEnums.positionLabel(user.position) : user.role.defaultRoleLabel);
    final roleIcon = switch (user.role) {
      UserRole.parent => Icons.family_restroom_outlined,
      UserRole.teacher => Icons.school_outlined,
      UserRole.principal => Icons.account_balance_outlined,
      UserRole.chef => Icons.restaurant_outlined,
      UserRole.accountant => Icons.account_balance_wallet_outlined,
      UserRole.hr => Icons.badge_outlined,
      UserRole.guard => Icons.shield_outlined,
      UserRole.unsupported => Icons.person_outline,
    };
    final schoolValue = tenant.code.isNotEmpty ? '${tenant.name} (${tenant.code})' : tenant.name;
    final hasSensitive = user.phone.isNotEmpty || user.email.isNotEmpty;

    // Dành trọn chiều ngang cho họ tên khi hàng trên có cả nút riêng tư và điều hướng.
    final stackIdentity =
        MediaQuery.textScalerOf(context).scale(1) >= 1.35 ||
        MediaQuery.sizeOf(context).width < AppBreakpoints.compactMax;
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppReadableText(
          user.displayName,
          style: theme.textTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 3),
        LayoutBuilder(
          builder: (context, chipBounds) => Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppStatusChip(label: roleLabel, tone: StatusTone.primary, icon: roleIcon, dense: true),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: chipBounds.maxWidth),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.alternate_email_rounded, size: 13, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        user.username,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return AppCard(
      onTap: widget.onTap,
      elevated3d: true,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm + 2, AppSpacing.sm + 2, AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(name: user.displayName, size: 42),
              const SizedBox(width: AppSpacing.sm),
              if (stackIdentity) const Spacer() else Expanded(child: identity),
              if (hasSensitive)
                PrivacyRevealButton(
                  revealed: _revealed,
                  onToggle: () => setState(() => _revealed = !_revealed),
                  onAutoHide: () => setState(() => _revealed = false),
                  showLabel: l10n.privacyShowSensitive,
                  hideLabel: l10n.privacyHideSensitive,
                  compact: true,
                ),
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(left: 2, right: 2),
                  child: Icon(Icons.chevron_right_rounded, size: 22, color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          if (stackIdentity) ...[const SizedBox(height: AppSpacing.xs), identity],
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: isDark ? scheme.surfaceContainerHigh : scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tactile.outlineSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: sem.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Expanded(
                      child: AppReadableText(
                        schoolValue,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasSensitive) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Divider(height: 1, thickness: 1, color: tactile.outlineSubtle),
                  ),
                  LayoutBuilder(
                    builder: (context, contactBounds) => Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        if (user.phone.isNotEmpty)
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: contactBounds.maxWidth),
                            child: _CompactContactChip(
                              icon: Icons.phone_outlined,
                              value: PrivacyMask.phone(user.phone, revealed: _revealed),
                            ),
                          ),
                        if (user.email.isNotEmpty)
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: contactBounds.maxWidth),
                            child: _CompactContactChip(
                              icon: Icons.mail_outline_rounded,
                              value: PrivacyMask.email(user.email, revealed: _revealed),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactContactChip extends StatelessWidget {
  const _CompactContactChip({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 14, color: scheme.onSurfaceVariant)),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: AppReadableText(
            value,
            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
