import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../formatting/formatters.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Hệ thẻ hai tầng **Kindexa Harmonious UI**:
/// - Mặc định (`elevated3d: false`): thẻ phẳng tinh gọn bo góc `16dp`, viền mảnh `1.2dp` (`2dp` khi có
///   `borderColor` ngữ nghĩa như đỏ/xanh điểm danh), không đổ bóng đáy cứng để giảm nặng nề thị giác.
/// - Điểm nhấn (`elevated3d: true` hoặc `gradient != null`): thẻ nổi đáy cứng `3D` (`0-blur`, `2.5–3dp`)
///   chỉ dùng có chọn lọc cho thẻ Hero tiêu điểm hoặc ô thao tác chính để xen kẽ hài hòa bố cục.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.card,
    this.color,
    this.borderColor,
    this.gradient,
    this.semanticLabel,
    this.elevated3d = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final Gradient? gradient;
  final String? semanticLabel;
  final bool elevated3d;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final use3d = elevated3d || gradient != null;
    final resolvedBorder = borderColor ?? tactile.outlineSubtle;
    final borderWidth = (use3d || borderColor != null) ? AppSizes.borderWidth : 1.2;
    final lipColor = gradient != null
        ? tactile.brandDepth
        : (borderColor ?? (isDark ? tactile.outlineSubtle : tactile.secondaryDepth));
    final lipDepth = onTap != null ? 2.5 : 2.0;
    final content = Padding(padding: padding, child: child);

    final surfaceCard = Container(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? theme.colorScheme.surface) : null,
        gradient: gradient,
        borderRadius: AppRadius.card,
        border: gradient != null && borderColor == null
            ? Border.all(color: tactile.brandDepth, width: AppSizes.borderWidth)
            : Border.all(color: resolvedBorder, width: borderWidth),
        boxShadow: use3d ? [BoxShadow(color: lipColor, offset: Offset(0, lipDepth))] : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: onTap == null ? surfaceCard : AppPressScale(onTap: onTap, pressedScale: 0.98, child: surfaceCard),
    );
  }
}

/// Avatar chân dung khuôn mặt (nếu có [photoUrl] hợp lệ) hoặc chữ viết tắt/placeholder vector phẳng.
/// Không tạo ảnh AI giống trẻ thật (Spec §7.4).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.size = AppSizes.avatarMd,
    this.onHeroSurface = false,
    this.photoUrl,
    this.highlightFrame = false,
    this.semanticLabel,
  });

  static final RegExp _dataUriImagePrefix = RegExp(r'^data:image/(?:jpeg|jpg|png|webp);base64,', caseSensitive: false);
  static const int _maxDecodedBytes = 2 * 1024 * 1024;
  static const int _maxDataUriCacheEntries = 64;
  static final LinkedHashMap<String, Uint8List> _dataUriCache = LinkedHashMap<String, Uint8List>();

  /// Xóa bộ đệm ảnh data-URI trong RAM khi đăng xuất / đổi phiên (SECURITY + giải phóng bộ nhớ).
  static void clearMemoryCache() => _dataUriCache.clear();

  /// Số ảnh data-URI hiện lưu trong LRU RAM (chỉ dùng kiểm thử & giám sát bộ nhớ).
  static int get memoryCacheLength => _dataUriCache.length;

  final String name;
  final double size;
  final bool onHeroSurface;

  /// URL ảnh (HTTPS) hoặc `data:image/...;base64,...` thật từ hồ sơ trên máy chủ.
  final String? photoUrl;

  /// Viền nổi rõ cho khung chân dung nhận diện học sinh (điểm danh, hồ sơ).
  final bool highlightFrame;

  /// Nhãn trợ năng tùy chọn khi avatar đóng vai trò nút xem chân dung.
  final String? semanticLabel;

  static Uint8List? _decodeDataUri(String url) {
    final cached = _dataUriCache.remove(url);
    if (cached != null) {
      _dataUriCache[url] = cached;
      return cached;
    }
    final match = _dataUriImagePrefix.firstMatch(url);
    if (match == null) return null;
    try {
      final bytes = base64Decode(url.substring(match.end));
      if (bytes.isEmpty || bytes.length > _maxDecodedBytes) return null;
      if (_dataUriCache.length >= _maxDataUriCacheEntries) {
        _dataUriCache.remove(_dataUriCache.keys.first);
      }
      _dataUriCache[url] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static bool _isNetworkImageUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return false;
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'https' || scheme == 'http';
  }

  @override
  Widget build(BuildContext context) {
    final fallback = _buildFallback(context);
    final rawUrl = photoUrl?.trim() ?? '';
    if (rawUrl.isEmpty) return fallback;

    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final cachePx = (size * dpr).round().clamp(48, 720);
    final radius = BorderRadius.circular(size * 0.30);

    Widget? photo;
    final memoryBytes = _decodeDataUri(rawUrl);
    if (memoryBytes != null) {
      photo = Image.memory(
        memoryBytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.2),
        cacheWidth: cachePx,
        cacheHeight: cachePx,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (_isNetworkImageUrl(rawUrl)) {
      photo = Image.network(
        rawUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.2),
        cacheWidth: cachePx,
        cacheHeight: cachePx,
        semanticLabel: semanticLabel,
        loadingBuilder: (_, child, progress) => progress == null ? child : fallback,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (photo == null) return fallback;

    final borderColor = onHeroSurface
        ? Colors.white.withValues(alpha: 0.45)
        : (highlightFrame
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.38)
              : context.tactile.outlineSubtle);
    final framed = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: borderColor, width: highlightFrame ? 2 : 1.2),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(size * 0.30 - 1.5), child: photo),
    );
    return semanticLabel != null ? framed : ExcludeSemantics(child: framed);
  }

  Widget _buildFallback(BuildContext context) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      if (!context.showMascots) {
        final scheme = Theme.of(context).colorScheme;
        return ExcludeSemantics(
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: onHeroSurface ? Colors.white.withValues(alpha: 0.2) : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(size * 0.34),
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: size * 0.54,
              color: onHeroSurface ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        );
      }
      return ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.34),
          child: AppSvg(asset: AppAssets.avatarPlaceholder, size: size, fallbackIcon: Icons.person_outline),
        ),
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.avatarDarkTones : AppPalette.avatarLightTones;
    final tone = palette[trimmed.hashCode.abs() % palette.length];
    final bg = onHeroSurface ? Colors.white.withValues(alpha: 0.2) : tone.$1;
    final fg = onHeroSurface ? Colors.white : tone.$2;
    final border = onHeroSurface
        ? Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5)
        : (highlightFrame ? Border.all(color: fg.withValues(alpha: 0.28), width: 1.5) : null);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.34), border: border),
        child: Text(
          Formatters.initials(trimmed),
          style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: size * 0.36),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

/// Tiêu đề mục phân cấp chuẩn Facebook Feed (gọn sắc nét, gắn chặt với nhóm thẻ bên dưới).
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.topPadding = AppSpacing.md + 2,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final hasAction = actionLabel != null && onAction != null;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final titleWidget = Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontSize: 17.5, height: 23 / 17.5, fontWeight: FontWeight.w800, letterSpacing: -0.25),
      ),
    );
    final actionBtn = hasAction
        ? TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            onPressed: onAction,
            child: Text(actionLabel!),
          )
        : null;
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (actionBtn != null && (constraints.maxWidth < 320 || textScale >= 1.45)) {
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [titleWidget, actionBtn],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: titleWidget),
              ?actionBtn,
            ],
          );
        },
      ),
    );
  }
}

/// Tiêu đề thẻ kèm nhãn trạng thái đáp ứng (tự xếp dọc ở 320dp hoặc 200% font).
class AppCardHeader extends StatelessWidget {
  const AppCardHeader({super.key, required this.title, this.subtitle, this.trailing});

  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final titleBlock = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, ?subtitle]);
    if (trailing == null) return titleBlock;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 310 || textScale >= 1.35) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: AppSpacing.xs),
              trailing!,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: AppSpacing.xs),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.48),
              child: trailing,
            ),
          ],
        );
      },
    );
  }
}
