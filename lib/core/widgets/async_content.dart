// Lucian UX/UI Prompt #079 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#079
// Lucian UX/UI Prompt #439 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#439

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../bloc/load_status.dart';
import '../errors/failure.dart';
import '../formatting/formatters.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_skeleton.dart';
import 'app_states.dart';

/// Bốn pha hiển thị trực quan của [AsyncContent] — gộp `initial`+`loading` và `success`+`refreshing`
/// thành cùng một khóa duy nhất để tuyệt đối không xảy ra xung đột crossfade hai `AppSkeleton` chồng nhau.
enum _AsyncPhase { loading, empty, error, content }

/// Ngữ cảnh báo cho các widget con (như `HnStaggerReveal`) biết pha chuyển cảnh từ skeleton sang
/// nội dung đã được [AsyncContent] điều phối, tránh chạy chồng hai nhịp fade/slide song song.
class AsyncContentTransitionScope extends InheritedWidget {
  const AsyncContentTransitionScope({super.key, required this.suppressChildStagger, required super.child});

  final bool suppressChildStagger;

  static bool shouldSuppressStagger(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AsyncContentTransitionScope>()?.suppressChildStagger ?? false;

  @override
  bool updateShouldNotify(AsyncContentTransitionScope oldWidget) =>
      suppressChildStagger != oldWidget.suppressChildStagger;
}

/// Chuyển cảnh trạng thái cho từng phần tử trong [AnimatedSwitcher] chuẩn **Lucian #079 & #439**:
/// - Chỉ lắng nghe đổi pha (`addStatusListener`) — không rebuild cây widget theo từng khung hình.
/// - Khi đã hoàn tất (`completed`): trả thẳng [child] không bọc `FadeTransition`/`SlideTransition` thừa.
/// - Khi đi ra (`reverse`/`dismissed`): khóa chạm bằng [IgnorePointer] và mờ nhanh tại chỗ, không trượt va chạm.
/// - Khi đi vào (`forward`): mờ mượt theo `--ux-ease` và chỉ trượt tinh tế `6px` khi [slideIn] bật.
class _LucianBloomTransition extends StatefulWidget {
  const _LucianBloomTransition({required this.animation, required this.slideIn, required this.child});

  final Animation<double> animation;
  final bool slideIn;
  final Widget child;

  @override
  State<_LucianBloomTransition> createState() => _LucianBloomTransitionState();
}

class _LucianBloomTransitionState extends State<_LucianBloomTransition> {
  static final Tween<Offset> _contentSlide = Tween<Offset>(begin: const Offset(0, 0.012), end: Offset.zero);

  late AnimationStatus _status;

  @override
  void initState() {
    super.initState();
    _status = widget.animation.status;
    widget.animation.addStatusListener(_onStatusChanged);
  }

  @override
  void didUpdateWidget(covariant _LucianBloomTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeStatusListener(_onStatusChanged);
      _status = widget.animation.status;
      widget.animation.addStatusListener(_onStatusChanged);
    }
  }

  void _onStatusChanged(AnimationStatus next) {
    if (_status != next && mounted) {
      setState(() => _status = next);
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_status == AnimationStatus.completed) return widget.child;
    if (_status == AnimationStatus.reverse || _status == AnimationStatus.dismissed) {
      return IgnorePointer(
        child: FadeTransition(opacity: widget.animation, child: widget.child),
      );
    }
    if (!widget.slideIn) {
      return FadeTransition(opacity: widget.animation, child: widget.child);
    }
    return FadeTransition(
      opacity: widget.animation,
      child: SlideTransition(position: _contentSlide.animate(widget.animation), child: widget.child),
    );
  }
}

/// Khung chuyển pha gọn cho các thẻ section (trang chủ, tab nội bộ) theo chuẩn **Lucian #439**:
/// - Mờ vào `240ms` theo `--ux-ease` (`Cubic(0.2, 0.8, 0.2, 1.0)`), mờ ra nhanh `150ms` tại chỗ.
/// - Căn đỉnh trái (`AlignmentDirectional.topStart`) để thẻ và chữ không nhảy ngang/dọc khi đổi pha.
/// - Tôn trọng Reduced Motion (`Duration.zero`) và không để lại compositor layer sau khi ổn định.
class LucianSectionSwitcher extends StatelessWidget {
  const LucianSectionSwitcher({
    super.key,
    required this.child,
    this.sectionKey,
    this.duration = const Duration(milliseconds: 240),
    this.reverseDuration = const Duration(milliseconds: 150),
  });

  static const Curve lucianEase = Cubic(0.2, 0.8, 0.2, 1.0);

  final Widget child;
  final Object? sectionKey;
  final Duration duration;
  final Duration reverseDuration;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final effectiveChild = sectionKey == null ? child : KeyedSubtree(key: ValueKey<Object>(sectionKey!), child: child);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : duration,
      reverseDuration: reduced ? Duration.zero : reverseDuration,
      switchInCurve: lucianEase,
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: AlignmentDirectional.topStart,
        fit: StackFit.passthrough,
        children: [...previousChildren, ?currentChild],
      ),
      transitionBuilder: (entry, animation) {
        if (reduced) return entry;
        return _LucianBloomTransition(animation: animation, slideIn: false, child: entry);
      },
      child: effectiveChild,
    );
  }
}

/// Khung hiển thị dữ liệu bất đồng bộ theo [LoadStatus] chuẩn Lucian #079 & #439:
/// - Gộp `initial`/`loading` vào 1 khóa chung để không nhấp nháy/chồng 2 skeleton lúc mở trang.
/// - Dùng đúng đường cong `--ux-ease` (`Cubic(0.2, 0.8, 0.2, 1.0)`) cho độ mờ (không overshoot > 1.0).
/// - Căn đỉnh trái `AlignmentDirectional.topStart` giữ nguyên vị trí cuộn, không nhảy dọc giữa skeleton và danh sách.
/// - Phần tử đi ra mờ nhanh tại chỗ (`150ms`) và khóa chạm (`IgnorePointer`) không va chạm nội dung mới.
/// - Không áp thêm `SlideTransition` lên `empty`/`error` (vì đã có motion riêng Lucian #440/#090).
class AsyncContent extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.status,
    required this.builder,
    required this.onRetry,
    this.failure,
    this.onRefresh,
    this.emptyTitle,
    this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyIllustrationAsset,
    this.lastUpdated,
    this.showLastUpdated = false,
    this.skeleton,
  });

  static const Curve _lucianEase = LucianSectionSwitcher.lucianEase;
  static const Duration _inDuration = Duration(milliseconds: 300);
  static const Duration _outDuration = Duration(milliseconds: 150);

  final LoadStatus status;
  final Failure? failure;
  final WidgetBuilder builder;
  final VoidCallback onRetry;
  final Future<void> Function()? onRefresh;
  final String? emptyTitle;
  final String? emptyMessage;
  final IconData emptyIcon;
  final String? emptyIllustrationAsset;
  final DateTime? lastUpdated;

  /// Tự hiển thị [LastUpdatedLabel] phía trên [builder] khi có [lastUpdated].
  /// Mặc định `false` để tránh trùng lặp trên các màn hình đã tự đặt nhãn trong danh sách cuộn.
  final bool showLastUpdated;
  final Widget? skeleton;

  _AsyncPhase get _phase => switch (status) {
    LoadStatus.initial || LoadStatus.loading => _AsyncPhase.loading,
    LoadStatus.empty => _AsyncPhase.empty,
    LoadStatus.failure => _AsyncPhase.error,
    LoadStatus.success || LoadStatus.refreshing => _AsyncPhase.content,
  };

  Widget _buildSuccessBody(BuildContext context) {
    final child = AsyncContentTransitionScope(suppressChildStagger: true, child: Builder(builder: builder));
    if (!showLastUpdated || lastUpdated == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: LastUpdatedLabel(time: lastUpdated),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phase = _phase;
    final Widget body = switch (phase) {
      _AsyncPhase.loading => _scrollable(skeleton ?? const AppSkeleton()),
      _AsyncPhase.empty => _scrollable(
        AppEmptyState(
          title: emptyTitle ?? l10n.commonEmptyTitle,
          message: emptyMessage,
          icon: emptyIcon,
          illustrationAsset: emptyIllustrationAsset,
        ),
      ),
      _AsyncPhase.error => _scrollable(AppErrorState(failure: failure ?? const UnknownFailure(), onRetry: onRetry)),
      _AsyncPhase.content => _buildSuccessBody(context),
    };
    final reduced = MediaQuery.disableAnimationsOf(context);
    final content = AnimatedSwitcher(
      duration: reduced ? Duration.zero : _inDuration,
      reverseDuration: reduced ? Duration.zero : _outDuration,
      switchInCurve: _lucianEase,
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: AlignmentDirectional.topStart,
        fit: StackFit.passthrough,
        children: [...previousChildren, ?currentChild],
      ),
      transitionBuilder: (child, animation) {
        if (reduced) return child;
        return _LucianBloomTransition(
          animation: animation,
          slideIn: child.key == const ValueKey<_AsyncPhase>(_AsyncPhase.content),
          child: child,
        );
      },
      child: KeyedSubtree(key: ValueKey<_AsyncPhase>(phase), child: body),
    );
    if (onRefresh == null) return content;
    return RefreshIndicator(onRefresh: onRefresh!, child: content);
  }

  Widget _scrollable(Widget child) => LayoutBuilder(
    builder: (context, constraints) {
      final gutter = AppSpacing.screenGutter(constraints.maxWidth);
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xl),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
              minHeight: constraints.hasBoundedHeight ? constraints.maxHeight * 0.6 : 0,
            ),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Nhãn "Cập nhật lúc HH:mm" kèm dấu hiệu dữ liệu có thể đã cũ khi vượt ngưỡng [staleThreshold] (HN-025).
class LastUpdatedLabel extends StatelessWidget {
  const LastUpdatedLabel({
    super.key,
    required this.time,
    this.color,
    this.now,
    this.staleThreshold = const Duration(minutes: 15),
    this.showStaleHint = true,
  });

  final DateTime? time;
  final Color? color;
  final DateTime? now;
  final Duration staleThreshold;
  final bool showStaleHint;

  @override
  Widget build(BuildContext context) {
    final timestamp = time;
    if (timestamp == null) return const SizedBox.shrink();
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final formattedTime = Formatters.time(timestamp);
    final baseText = l10n?.commonUpdatedAt(formattedTime) ?? PureL10n.pCoreUpdatedAt(formattedTime);
    final current = now ?? DateTime.now();
    final isStale = showStaleHint && current.difference(timestamp) > staleThreshold;
    final theme = Theme.of(context);
    final textColor = color ?? (isStale ? context.semantic.warning : theme.colorScheme.onSurfaceVariant);

    if (!isStale) {
      return Text(baseText, style: theme.textTheme.bodySmall?.copyWith(color: textColor));
    }
    final staleHint = l10n?.commonStaleShort ?? PureL10n.pCoreStaleShort();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(Icons.schedule_outlined, size: 14, color: textColor)),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            '$baseText · $staleHint',
            style: theme.textTheme.bodySmall?.copyWith(color: textColor, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
