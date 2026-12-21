// Lucian UX/UI Prompt #095 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#095

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_card.dart';
import 'app_readable_text.dart';
import 'lucian_rolling_metric.dart';

/// Một cột/thanh dữ liệu trong biểu đồ [LucianMorphBarChart] (#095).
class LucianBarDatum {
  const LucianBarDatum({
    required this.shortLabel,
    required this.fullLabel,
    required this.value,
    required this.formattedValue,
    this.deltaText,
    this.isDown = false,
  });

  final String shortLabel;
  final String fullLabel;
  final double value;
  final String formattedValue;
  final String? deltaText;
  final bool isDown;
}

/// Biểu đồ cột/thanh biến hình có đường trung bình & ghim mục chuẩn **Lucian #095**:
/// - Không co chữ số tiền/KPI bằng `FittedBox(scaleDown)` (`KX-08` / `AT-21`).
/// - Giá trị `0` nằm đúng trên trục gốc `0` (diện tích cột `0.0`), giá trị âm đi qua phía dưới/trái trục `0` (`KX-07` / `AT-19, AT-20`).
/// - Khi chiều rộng cột dọc nhỏ hơn `48dp` (ví dụ `7+` mục trên màn `320dp`), tự động chuyển sang thanh ngang tương tác
///   đảm bảo mỗi mục đạt vùng chạm `>= 48dp` và bản địa hóa nhãn trung bình `TB`/`AVG` (`KX-08` / `AT-22`).
class LucianMorphBarChart extends StatefulWidget {
  const LucianMorphBarChart({
    super.key,
    required this.title,
    required this.summaryValueText,
    required this.bars,
    this.summaryDeltaText,
    this.summaryIsDown = false,
    this.averageLabel,
  });

  final String title;
  final String summaryValueText;
  final List<LucianBarDatum> bars;
  final String? summaryDeltaText;
  final bool summaryIsDown;
  final String? averageLabel;

  @override
  State<LucianMorphBarChart> createState() => _LucianMorphBarChartState();
}

class _LucianMorphBarChartState extends State<LucianMorphBarChart> {
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  int? _pinned;

  void _togglePin(int index) {
    AppHaptics.selection();
    setState(() => _pinned = _pinned == index ? null : index);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bars.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final localeCode = Localizations.maybeLocaleOf(context)?.languageCode;
    final resolvedAvgLabel = widget.averageLabel ?? l10n?.commonAverageShort ?? PureL10n.pCoreAverageShort(localeCode);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final validPinned = _pinned != null && _pinned! < widget.bars.length ? _pinned : null;
    final activeBar = validPinned == null ? null : widget.bars[validPinned];
    final headerLabel = activeBar?.fullLabel ?? widget.title;
    final headerValue = activeBar?.formattedValue ?? widget.summaryValueText;
    final headerDelta = activeBar?.deltaText ?? widget.summaryDeltaText;
    final headerDown = activeBar?.isDown ?? widget.summaryIsDown;

    final minVal = math.min(0.0, widget.bars.map((b) => b.value).fold<double>(0.0, math.min));
    final maxVal = math.max(0.0, widget.bars.map((b) => b.value).fold<double>(0.0, math.max));
    final span = maxVal - minVal;
    final meanVal = widget.bars.map((b) => b.value).fold<double>(0.0, (a, b) => a + b) / widget.bars.length;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  headerLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (headerDelta != null && headerDelta.isNotEmpty)
                Text(
                  headerDelta,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: headerDown ? sem.danger : sem.success,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          LucianRollingMetric(
            value: headerValue,
            maxLines: 2,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, box) {
              final usableVerticalWidth = math.max(0.0, box.maxWidth - 28.0);
              final perColumnWidth = usableVerticalWidth / widget.bars.length;
              if (perColumnWidth < AppSizes.minTouch) {
                return _HorizontalMorphBars(
                  bars: widget.bars,
                  minVal: minVal,
                  span: span,
                  averageLabel: resolvedAvgLabel,
                  pinnedIndex: validPinned,
                  reducedMotion: reducedMotion,
                  spring: _spring,
                  onTogglePin: _togglePin,
                );
              }

              final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.2);
              final labelHeight = 24.0 * textScale;
              const chartHeight = 164.0;
              final plotH = math.max(44.0, chartHeight - labelHeight);
              final zeroFrac = span <= 0.0 ? 0.0 : ((0.0 - minVal) / span).clamp(0.0, 1.0);
              final avgFrac = span <= 0.0 ? 0.0 : ((meanVal - minVal) / span).clamp(0.0, 1.0);
              final zeroBottom = labelHeight + zeroFrac * plotH;
              final avgBottom = labelHeight + avgFrac * plotH;

              return SizedBox(
                key: const ValueKey('lucian-morph-vertical-bars'),
                height: chartHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 28,
                      bottom: zeroBottom,
                      child: Container(
                        key: const ValueKey('lucian-morph-zero-baseline'),
                        height: 1.4,
                        color: minVal < 0.0 ? sem.danger.withValues(alpha: 0.55) : context.tactile.outlineSubtle,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: avgBottom,
                      child: Row(
                        children: [
                          Expanded(
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: const Size(double.infinity, 1.5),
                                painter: _DashedLinePainter(color: scheme.primary.withValues(alpha: 0.7)),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(5)),
                            child: Text(
                              resolvedAvgLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 28),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < widget.bars.length; i++)
                            Expanded(
                              child: _BarColumn(
                                index: i,
                                bar: widget.bars[i],
                                span: span,
                                zeroFrac: zeroFrac,
                                plotHeight: plotH,
                                labelHeight: labelHeight,
                                isLast: i == widget.bars.length - 1,
                                isActive: validPinned == i,
                                dimmed: validPinned != null && validPinned != i,
                                reducedMotion: reducedMotion,
                                spring: _spring,
                                onTap: () => _togglePin(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.index,
    required this.bar,
    required this.span,
    required this.zeroFrac,
    required this.plotHeight,
    required this.labelHeight,
    required this.isLast,
    required this.isActive,
    required this.dimmed,
    required this.reducedMotion,
    required this.spring,
    required this.onTap,
  });

  final int index;
  final LucianBarDatum bar;
  final double span;
  final double zeroFrac;
  final double plotHeight;
  final double labelHeight;
  final bool isLast;
  final bool isActive;
  final bool dimmed;
  final bool reducedMotion;
  final Curve spring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final tactile = context.tactile;
    final isZero = bar.value.abs() <= 1e-9 || span <= 0.0;
    final isNegative = !isZero && bar.value < 0.0;
    final barHeight = isZero ? 0.0 : ((bar.value.abs() / span) * plotHeight).clamp(0.0, plotHeight);
    final zeroBottomPx = zeroFrac * plotHeight;

    return Semantics(
      button: true,
      selected: isActive,
      label: '${bar.fullLabel}: ${bar.formattedValue}',
      child: GestureDetector(
        key: ValueKey('lucian-vbar-$index'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: plotHeight,
                child: AnimatedOpacity(
                  opacity: dimmed ? 0.48 : 1.0,
                  duration: reducedMotion ? Duration.zero : AppDurations.settled,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (isZero)
                        Positioned(
                          left: 2,
                          right: 2,
                          bottom: zeroBottomPx,
                          child: Container(
                            key: ValueKey('lucian-bar-zero-$index'),
                            height: 2,
                            decoration: BoxDecoration(
                              color: isActive ? scheme.primary : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        )
                      else
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: isNegative ? math.max(0.0, zeroBottomPx - barHeight) : zeroBottomPx,
                          child: AnimatedContainer(
                            key: ValueKey('lucian-bar-fill-$index'),
                            duration: reducedMotion ? Duration.zero : AppDurations.morph,
                            curve: spring,
                            height: barHeight,
                            decoration: BoxDecoration(
                              gradient: isLast && !isActive && !isNegative
                                  ? LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [tactile.heroStart, tactile.heroEnd],
                                    )
                                  : null,
                              color: isActive
                                  ? scheme.primary
                                  : isNegative
                                  ? sem.danger.withValues(alpha: 0.78)
                                  : (isLast ? null : scheme.surfaceContainerHighest),
                              borderRadius: isNegative
                                  ? const BorderRadius.vertical(top: Radius.circular(4), bottom: Radius.circular(8))
                                  : const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4)),
                              border: isActive
                                  ? Border.all(color: scheme.onPrimary.withValues(alpha: 0.4), width: 1.5)
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: labelHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AppReadableText(
                    bar.shortLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w700,
                      color: isActive ? scheme.onSurface : scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                    singleLineOnly: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizontalMorphBars extends StatelessWidget {
  const _HorizontalMorphBars({
    required this.bars,
    required this.minVal,
    required this.span,
    required this.averageLabel,
    required this.pinnedIndex,
    required this.reducedMotion,
    required this.spring,
    required this.onTogglePin,
  });

  final List<LucianBarDatum> bars;
  final double minVal;
  final double span;
  final String averageLabel;
  final int? pinnedIndex;
  final bool reducedMotion;
  final Curve spring;
  final ValueChanged<int> onTogglePin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final zeroFrac = span <= 0.0 ? 0.0 : ((0.0 - minVal) / span).clamp(0.0, 1.0);

    return Column(
      key: const ValueKey('lucian-morph-horizontal-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              averageLabel,
              style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        for (var i = 0; i < bars.length; i++)
          Semantics(
            button: true,
            selected: pinnedIndex == i,
            label: '${bars[i].fullLabel}: ${bars[i].formattedValue}',
            child: InkWell(
              key: ValueKey('lucian-hbar-$i'),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap: () => onTogglePin(i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs, horizontal: AppSpacing.xxs),
                  child: AnimatedOpacity(
                    opacity: pinnedIndex != null && pinnedIndex != i ? 0.52 : 1.0,
                    duration: reducedMotion ? Duration.zero : AppDurations.settled,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: AppSpacing.xs,
                          runSpacing: 2,
                          children: [
                            AppReadableText(
                              bars[i].fullLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: pinnedIndex == i ? FontWeight.w800 : FontWeight.w600,
                              ),
                              preferSingleLine: false,
                            ),
                            Text(
                              bars[i].formattedValue,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: bars[i].value < 0 ? sem.danger : scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        LayoutBuilder(
                          builder: (context, trackBox) {
                            final trackW = trackBox.maxWidth;
                            final isZero = bars[i].value.abs() <= 1e-9 || span <= 0.0;
                            final isNeg = !isZero && bars[i].value < 0.0;
                            final fillW = isZero ? 0.0 : ((bars[i].value.abs() / span) * trackW).clamp(0.0, trackW);
                            final zeroX = zeroFrac * trackW;
                            return SizedBox(
                              height: 10,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: zeroX.clamp(0.0, math.max(0.0, trackW - 2.0)),
                                    top: 0,
                                    bottom: 0,
                                    child: Container(width: 2, color: scheme.outlineVariant),
                                  ),
                                  if (!isZero)
                                    Positioned(
                                      left: isNeg ? math.max(0.0, zeroX - fillW) : zeroX,
                                      top: 0,
                                      bottom: 0,
                                      child: AnimatedContainer(
                                        key: ValueKey('lucian-hbar-fill-$i'),
                                        duration: reducedMotion ? Duration.zero : AppDurations.morph,
                                        curve: spring,
                                        width: fillW,
                                        decoration: BoxDecoration(
                                          color: pinnedIndex == i
                                              ? scheme.primary
                                              : (isNeg ? sem.danger : scheme.primary.withValues(alpha: 0.76)),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, 0), Offset((x + 4).clamp(0, size.width), 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}
