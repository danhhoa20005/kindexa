// Lucian UX/UI Prompt #073 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#073

import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';
import 'app_status_chip.dart';

/// Một thông báo ngắn cuộn trong dải [LucianRollingBanner] (#073).
class LucianBannerMessage {
  const LucianBannerMessage({required this.title, required this.subtitle, this.tag, this.tone, this.onTap});

  final String title;
  final String subtitle;
  final String? tag;
  final StatusTone? tone;
  final VoidCallback? onTap;
}

/// Dải thông báo cuộn lên liên tục chuẩn **Lucian #073**:
/// trượt dọc êm ái (`550ms ease`), hiển thị các gạch tiến trình nhỏ bên phải, hỗ trợ bấm nút
/// chuyển tin kế tiếp hoặc thu gọn gọn gàng (và tôn trọng `disableAnimations` / không chặn `pumpAndSettle`).
class LucianRollingBanner extends StatefulWidget {
  const LucianRollingBanner({
    super.key,
    required this.messages,
    this.autoRotate = false,
    this.dismissible = true,
    this.onTapAll,
  });

  final List<LucianBannerMessage> messages;
  final bool autoRotate;
  final bool dismissible;
  final VoidCallback? onTapAll;

  @override
  State<LucianRollingBanner> createState() => _LucianRollingBannerState();
}

class _LucianRollingBannerState extends State<LucianRollingBanner> {
  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);

  int _index = 0;
  bool _closed = false;
  bool _paused = false;
  bool _hasFocus = false;
  bool _backgrounded = false;
  bool _reducedMotion = false;
  bool _tickerEnabled = true;
  bool _depsInitialized = false;
  Timer? _timer;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: _onBackground, onHide: _onBackground, onResume: _onForeground);
  }

  void _onBackground() {
    if (_backgrounded) return;
    _backgrounded = true;
    _syncTimer();
  }

  void _onForeground() {
    if (!_backgrounded) return;
    _backgrounded = false;
    _syncTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextReduced = MediaQuery.disableAnimationsOf(context);
    final nextTicker = TickerMode.valuesOf(context).enabled;
    if (!_depsInitialized || nextReduced != _reducedMotion || nextTicker != _tickerEnabled) {
      _depsInitialized = true;
      _reducedMotion = nextReduced;
      _tickerEnabled = nextTicker;
      _syncTimer();
    }
  }

  @override
  void didUpdateWidget(covariant LucianRollingBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.messages.length && widget.messages.isNotEmpty) {
      _index = 0;
    }
    if (oldWidget.autoRotate != widget.autoRotate || oldWidget.messages.length != widget.messages.length) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!widget.autoRotate ||
        widget.messages.length < 2 ||
        _closed ||
        _paused ||
        _hasFocus ||
        _backgrounded ||
        _reducedMotion ||
        !_tickerEnabled) {
      return;
    }
    _timer = Timer.periodic(AppDurations.bannerAutoAdvance, (_) {
      if (mounted && !_closed && !_paused && !_hasFocus && !_backgrounded && !_reducedMotion && _tickerEnabled) {
        setState(() => _index = (_index + 1) % widget.messages.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  void _next() {
    if (widget.messages.length < 2) return;
    AppHaptics.selection();
    setState(() => _index = (_index + 1) % widget.messages.length);
  }

  void _togglePause() {
    AppHaptics.selection();
    setState(() => _paused = !_paused);
    _syncTimer();
  }

  void _onFocusChanged(bool focused) {
    if (_hasFocus == focused) return;
    _hasFocus = focused;
    _syncTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final tactile = context.tactile;
    final semantic = context.semantic;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final current = widget.messages[_index.clamp(0, widget.messages.length - 1)];
    final resolvedTag = current.tag ?? l10n?.commonNewTag ?? PureL10n.pCoreNewTag();
    final (lightContainer, accentInk) = switch (current.tone) {
      StatusTone.danger => (semantic.dangerContainer, semantic.danger),
      StatusTone.warning => (semantic.warningContainer, semantic.warning),
      StatusTone.info => (semantic.infoContainer, semantic.info),
      _ => (semantic.successContainer, semantic.success),
    };
    final bgStart = isDark ? tactile.heroStart : lightContainer;
    final bgEnd = isDark ? tactile.heroEnd : Color.lerp(lightContainer, Colors.white, 0.45)!;
    final fg = isDark ? Colors.white : accentInk;
    final subFg = isDark ? Colors.white.withValues(alpha: 0.88) : AppPalette.textPrimary.withValues(alpha: 0.88);
    final borderColor = isDark
        ? Color.lerp(tactile.heroStart, accentInk, 0.30)!
        : Color.lerp(lightContainer, accentInk, 0.28)!;
    final tagBg = isDark ? Colors.white.withValues(alpha: 0.20) : accentInk.withValues(alpha: 0.14);

    final body = _closed
        ? const SizedBox.shrink()
        : Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: _onFocusChanged,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: current.onTap ?? widget.onTapAll,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final fontScale = MediaQuery.textScalerOf(context).scale(1);
                      final stacked =
                          (constraints.hasBoundedWidth && constraints.maxWidth < 460) ||
                          widget.messages.length > 3 ||
                          fontScale > 1.15;

                      final tagBadge = Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(7)),
                        child: Text(
                          resolvedTag,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                      );

                      final messageContent = AnimatedSwitcher(
                        duration: reducedMotion ? Duration.zero : AppDurations.springSlow,
                        switchInCurve: _ease,
                        switchOutCurve: _ease,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Align(
                          key: ValueKey('msg-$_index-${current.title}'),
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppReadableText(
                                current.title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: fg,
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                ),
                              ),
                              if (current.subtitle.isNotEmpty)
                                AppReadableText(
                                  current.subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(color: subFg, height: 1.3),
                                ),
                            ],
                          ),
                        ),
                      );

                      final controls = Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.messages.length > 1) ...[
                            if (widget.messages.length <= 4)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < widget.messages.length; i++)
                                    Container(
                                      width: i == _index ? 14 : 7,
                                      height: 3,
                                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                      decoration: BoxDecoration(
                                        color: fg.withValues(alpha: i == _index ? 1.0 : 0.30),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                ],
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(999)),
                                child: Text(
                                  '${_index + 1}/${widget.messages.length}',
                                  style: theme.textTheme.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w700),
                                ),
                              ),
                            if (widget.autoRotate)
                              IconButton(
                                tooltip: _paused
                                    ? (l10n?.commonBannerResume ?? PureL10n.pCoreBannerResume())
                                    : (l10n?.commonBannerPause ?? PureL10n.pCoreBannerPause()),
                                constraints: const BoxConstraints(
                                  minWidth: AppSizes.minTouch,
                                  minHeight: AppSizes.minTouch,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: _togglePause,
                                icon: Icon(
                                  _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                  color: fg,
                                  size: 19,
                                ),
                              ),
                            IconButton(
                              tooltip: l10n?.commonBannerNext ?? PureL10n.pCoreBannerNext(),
                              constraints: const BoxConstraints(
                                minWidth: AppSizes.minTouch,
                                minHeight: AppSizes.minTouch,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: _next,
                              icon: Icon(Icons.chevron_right_rounded, color: fg, size: 20),
                            ),
                          ],
                          if (widget.dismissible)
                            IconButton(
                              tooltip: l10n?.commonBannerClose ?? PureL10n.pCoreBannerClose(),
                              constraints: const BoxConstraints(
                                minWidth: AppSizes.minTouch,
                                minHeight: AppSizes.minTouch,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                AppHaptics.selection();
                                setState(() => _closed = true);
                                _syncTimer();
                              },
                              icon: Icon(Icons.close_rounded, color: fg, size: 17),
                            ),
                        ],
                      );

                      return Container(
                        constraints: const BoxConstraints(minHeight: 56),
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.sm,
                          stacked ? AppSpacing.xxs : AppSpacing.xs,
                          6,
                          AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor, width: AppSizes.borderWidth),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [bgStart, bgEnd],
                          ),
                        ),
                        child: stacked
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(child: tagBadge),
                                      const Spacer(),
                                      controls,
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                                    child: messageContent,
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  tagBadge,
                                  const SizedBox(width: 9),
                                  Expanded(child: messageContent),
                                  const SizedBox(width: 6),
                                  controls,
                                ],
                              ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
    if (reducedMotion) return body;
    return AnimatedSize(duration: AppDurations.spring, curve: _ease, child: body);
  }
}
