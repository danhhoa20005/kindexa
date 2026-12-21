import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/pickup_entities.dart';

/// Thanh tiêu đề bottom sheet xác minh bàn giao trẻ gọn rõ trên 1 hàng.
class HandoverSheetHeader extends StatelessWidget {
  const HandoverSheetHeader({super.key, required this.item});

  final PickupRosterItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.xxs, AppSpacing.xs),
      child: Row(
        children: [
          AppAvatar(name: item.fullName, size: 36),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.pickupsHandoverSheetTitle,
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                Text(
                  item.fullName,
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.commonClose,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

/// Cảnh báo nổi bật khi học sinh đang được điểm danh vắng hôm nay.
class HandoverAbsentBanner extends StatelessWidget {
  const HandoverAbsentBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: AppRadius.input),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: semantic.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              context.l10n.pickupsAbsentWarningBanner,
              style: theme.textTheme.bodyMedium?.copyWith(color: semantic.warning, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Khối hiển thị ảnh người đón đã đăng ký để giáo viên đối chiếu trực tiếp,
/// hoặc thông báo đối chiếu giấy tờ tùy thân kèm nút thử tải lại khi ảnh mạng lỗi (`PT-P0-05`).
class HandoverPickerPhotoCard extends StatefulWidget {
  const HandoverPickerPhotoCard({super.key, required this.photoUrl, this.onPhotoRetry});

  final String? photoUrl;
  final VoidCallback? onPhotoRetry;

  static bool _isValidHttpsPhotoUrl(String raw) {
    final uri = Uri.tryParse(raw);
    return uri != null && uri.scheme.toLowerCase() == 'https' && uri.host.isNotEmpty;
  }

  @override
  State<HandoverPickerPhotoCard> createState() => _HandoverPickerPhotoCardState();
}

class _HandoverPickerPhotoCardState extends State<HandoverPickerPhotoCard> {
  int _reloadAttempt = 0;

  @override
  void didUpdateWidget(covariant HandoverPickerPhotoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoUrl != widget.photoUrl) {
      _reloadAttempt = 0;
    }
  }

  void _retryLoad() {
    final url = widget.photoUrl?.trim();
    if (url != null && url.isNotEmpty) {
      PaintingBinding.instance.imageCache.evict(NetworkImage(url));
    }
    setState(() => _reloadAttempt++);
    widget.onPhotoRetry?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final url = widget.photoUrl?.trim();

    if (url == null || url.isEmpty) {
      return Row(
        children: [
          Icon(Icons.badge_outlined, size: AppSizes.iconSm, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              l10n.pickupsPickerNoPhoto,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      );
    }

    final isSafeHttps = HandoverPickerPhotoCard._isValidHttpsPhotoUrl(url);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.input,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.photo_camera_front_outlined, size: AppSizes.iconSm, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(l10n.pickupsPickerPhotoLabel, style: theme.textTheme.labelLarge)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadius.input,
            child: isSafeHttps
                ? Image.network(
                    url,
                    key: ValueKey('picker-photo-$url-$_reloadAttempt'),
                    fit: BoxFit.cover,
                    height: 140,
                    width: double.infinity,
                    cacheHeight: (140 * MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0)).round().clamp(160, 600),
                    semanticLabel: l10n.pickupsPickerPhotoLabel,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      final total = progress.expectedTotalBytes;
                      final value = total != null && total > 0 ? progress.cumulativeBytesLoaded / total : null;
                      return SizedBox(
                        height: 140,
                        child: Center(child: CircularProgressIndicator(value: value)),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        _PhotoErrorFallback(message: l10n.pickupsPickerPhotoFailed, onRetry: _retryLoad),
                  )
                : _PhotoErrorFallback(message: l10n.pickupsPickerPhotoFailed),
          ),
        ],
      ),
    );
  }
}

class _PhotoErrorFallback extends StatelessWidget {
  const _PhotoErrorFallback({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: AppRadius.input),
      child: Row(
        children: [
          Icon(Icons.broken_image_outlined, color: semantic.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning)),
          ),
          if (onRetry != null)
            IconButton(
              key: const ValueKey('handover_photo_retry_button'),
              tooltip: context.l10n.commonRetry,
              constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, color: semantic.warning, size: 20),
            ),
        ],
      ),
    );
  }
}

/// Thẻ chọn một người đón (theo lịch đặt trước hoặc hồ sơ trẻ) trong bottom sheet.
class HandoverPickerOptionCard extends StatelessWidget {
  const HandoverPickerOptionCard({
    super.key,
    required this.value,
    required this.selected,
    required this.title,
    required this.subtitle,
    this.extra,
  });

  final String value;
  final bool selected;
  final String title;
  final String subtitle;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    return Material(
      color: selected ? semantic.successContainer.withValues(alpha: 0.55) : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.input,
        side: BorderSide(color: selected ? semantic.success : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTileTheme(
        data: const ListTileThemeData(horizontalTitleGap: AppSpacing.xs, minLeadingWidth: 20),
        child: RadioListTile<String>(
          value: value,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
          title: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          subtitle: (subtitle.isEmpty && extra == null)
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle.isNotEmpty) Text(subtitle, style: theme.textTheme.bodySmall),
                    if (extra != null)
                      Text(
                        extra!,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
