import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../formatting/formatters.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';
import 'app_readable_text.dart';

/// Thẻ học sinh dùng chung (danh sách lớp, chọn con, roster đón trả).
class StudentCard extends StatelessWidget {
  const StudentCard({
    super.key,
    required this.name,
    this.photoUrl,
    this.subtitle,
    this.trailing,
    this.badges = const [],
    this.onTap,
    this.color,
    this.borderColor,
  });

  final String name;
  final String? photoUrl;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> badges;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return AppCard(
      color: color,
      borderColor: borderColor,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // NOTE (P1-15): Ở màn hình hẹp (< 340dp) hoặc chữ lớn (>= 1.35x), xếp
          // mô tả, huy hiệu và hành động toàn chiều ngang để tên học sinh không bị ép cụt (an toàn trẻ).
          final isCompact = constraints.maxWidth < 340 || textScale >= 1.35;
          final stackTrailing = trailing != null && isCompact;
          if (isCompact) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppAvatar(name: name, photoUrl: photoUrl, size: AppSizes.avatarSm),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(child: AppReadableText(name, style: theme.textTheme.titleSmall, preferSingleLine: true)),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  AppReadableText(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    preferSingleLine: false,
                  ),
                ],
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: badges),
                ],
                if (stackTrailing) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Align(alignment: Alignment.centerRight, child: trailing),
                ],
              ],
            );
          }
          return Row(
            children: [
              AppAvatar(name: name, photoUrl: photoUrl),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppReadableText(name, style: theme.textTheme.titleSmall, preferSingleLine: true),
                    if (subtitle != null)
                      AppReadableText(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        preferSingleLine: false,
                      ),
                    if (badges.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: badges),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: AppSpacing.xs), trailing!],
            ],
          );
        },
      ),
    );
  }
}

/// Dòng thông báo (có trạng thái đã đọc/chưa đọc bằng chấm + chữ đậm).
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.title,
    required this.message,
    required this.time,
    required this.isRead,
    this.icon = Icons.notifications_none_rounded,
    this.onTap,
  });

  final String title;
  final String message;
  final DateTime? time;
  final bool isRead;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: isRead ? FontWeight.w500 : FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xxs),
                AppReadableText(message, style: theme.textTheme.bodySmall, preferSingleLine: false),
                if (time != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    Formatters.dateTime(time),
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          if (!isRead)
            Semantics(
              label:
                  Localizations.of<AppLocalizations>(context, AppLocalizations)?.commonUnread ?? PureL10n.pCoreUnread(),
              child: Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: AppSpacing.xs, left: AppSpacing.xs),
                decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bong bóng tin nhắn.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.isMine,
    required this.time,
    this.edited = false,
    this.deleted = false,
    this.failed = false,
    this.editedLabel,
    this.deletedLabel,
    this.onLongPress,
  });

  final String text;
  final bool isMine;
  final DateTime? time;
  final bool edited;
  final bool deleted;
  final bool failed;
  final String? editedLabel;
  final String? deletedLabel;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = isMine ? scheme.primary : scheme.surface;
    final fg = isMine ? scheme.onPrimary : scheme.onSurface;
    final meta = [Formatters.time(time), if (edited && editedLabel != null) editedLabel!].join(' · ');
    final optionsHint = onLongPress != null
        ? (Localizations.of<AppLocalizations>(context, AppLocalizations)?.commonMessageOptions ??
              PureL10n.pCoreMessageOptions())
        : null;
    return Semantics(
      container: true,
      onLongPressHint: optionsHint,
      customSemanticsActions: onLongPress != null && optionsHint != null
          ? <CustomSemanticsAction, VoidCallback>{CustomSemanticsAction(label: optionsHint): onLongPress!}
          : null,
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
          child: GestureDetector(
            onLongPress: onLongPress,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: failed ? scheme.errorContainer : bg,
                border: isMine ? null : Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(AppRadius.md),
                  topRight: const Radius.circular(AppRadius.md),
                  bottomLeft: Radius.circular(isMine ? AppRadius.md : 4),
                  bottomRight: Radius.circular(isMine ? 4 : AppRadius.md),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    deleted ? (deletedLabel ?? '') : text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: failed ? scheme.onErrorContainer : fg,
                      fontStyle: deleted ? FontStyle.italic : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    meta,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: failed ? scheme.onErrorContainer : (isMine ? fg : scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
