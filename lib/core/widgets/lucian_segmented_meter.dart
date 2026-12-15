// Lucian UX/UI Prompt #472 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#472

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_card.dart';
import 'app_readable_text.dart';

/// Một phân đoạn dữ liệu trong thanh đo [LucianSegmentedMeter] (#472).
class LucianMeterSegment {
  const LucianMeterSegment({
    required this.label,
    required this.value,
    required this.valueText,
    required this.color,
    this.isRemainder = false,
  });

  final String label;
  final double value;
  final String valueText;
  final Color color;
  final bool isRemainder;
}

/// Thanh phân bổ nhiều phân đoạn có tương tác chạm chuẩn **Lucian #472**:
/// chạm vào một phân đoạn hoặc mục chú thích để làm phồng thanh đó (`12dp → 22dp`, `500ms spring`),
/// làm dịu các phân đoạn còn lại (`0.38`) và trượt dòng tổng quan sang đúng thông số & tỷ lệ phần trăm.
class LucianSegmentedMeter extends StatefulWidget {
  const LucianSegmentedMeter({
    super.key,
    required this.title,
    required this.summaryText,
    required this.segments,
    this.subtitle,
  });

  final String title;
  final String summaryText;
  final String? subtitle;
  final List<LucianMeterSegment> segments;

  @override
  State<LucianSegmentedMeter> createState() => _LucianSegmentedMeterState();
}

class _LucianSegmentedMeterState extends State<LucianSegmentedMeter> {
  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve _swellCurve = Cubic(0.34, 1.65, 0.5, 1.0);

  int? _activeIndex;

  void _select(int index) {
    AppHaptics.selection();
    setState(() => _activeIndex = _activeIndex == index ? null : index);
  }

  Color _barColor(BuildContext context, LucianMeterSegment segment) {
    if (segment.isRemainder) return segment.color;
    final sem = context.semantic;
    if (segment.color == sem.success) return AppPalette.featherGreen;
    if (segment.color == sem.warning) return AppPalette.beeGold;
    if (segment.color == sem.danger) return AppPalette.cardinalRed;
    if (segment.color == sem.info) return AppPalette.macawBlue;
    return segment.color;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final total = widget.segments.fold<double>(0, (sum, s) => sum + (s.value > 0 ? s.value : 0));
    final active = _activeIndex != null && _activeIndex! < widget.segments.length
        ? widget.segments[_activeIndex!]
        : null;
    final activePct = active == null || total <= 0 ? 0 : ((active.value / total) * 100).round();

    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppReadableText(
                  widget.title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
                  preferSingleLine: false,
                ),
                AnimatedSwitcher(
                  duration: reducedMotion ? Duration.zero : AppDurations.navigation,
                  switchInCurve: _swellCurve,
                  switchOutCurve: _ease,
                  child: active == null
                      ? AppReadableText(
                          widget.summaryText,
                          key: const ValueKey('summary'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          preferSingleLine: false,
                        )
                      : Row(
                          key: ValueKey('seg-${active.label}'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: active.isRemainder ? Colors.transparent : _barColor(context, active),
                                border: active.isRemainder ? Border.all(color: scheme.outline, width: 1.5) : null,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: AppReadableText(
                                '${active.label}: ${active.valueText} · $activePct%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                                preferSingleLine: false,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          ExcludeSemantics(
            child: SizedBox(
              height: AppSizes.minTouch,
              child: total <= 0
                  ? Center(
                      child: Container(
                        height: 11,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        for (var i = 0; i < widget.segments.length; i++)
                          if (widget.segments[i].value > 0)
                            Expanded(
                              flex: (widget.segments[i].value * 100).round().clamp(1, 100000),
                              child: GestureDetector(
                                onTap: () => _select(i),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 1.2),
                                  child: Center(
                                    child: AnimatedOpacity(
                                      duration: reducedMotion ? Duration.zero : AppDurations.navigation,
                                      opacity: _activeIndex == null || _activeIndex == i ? 1.0 : 0.38,
                                      child: AnimatedContainer(
                                        duration: reducedMotion ? Duration.zero : AppDurations.springSlow,
                                        curve: _swellCurve,
                                        height: _activeIndex == i ? 20 : 11,
                                        decoration: BoxDecoration(
                                          color: _barColor(context, widget.segments[i]),
                                          borderRadius: BorderRadius.circular(_activeIndex == i ? 6 : 5),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ),
            ),
          ),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < widget.segments.length; i++)
                _LegendChip(
                  segment: widget.segments[i],
                  dotColor: _barColor(context, widget.segments[i]),
                  active: _activeIndex == i,
                  reducedMotion: reducedMotion,
                  onTap: () => _select(i),
                ),
            ],
          ),
          if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(widget.subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.segment,
    required this.dotColor,
    required this.active,
    required this.reducedMotion,
    required this.onTap,
  });

  final LucianMeterSegment segment;
  final Color dotColor;
  final bool active;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: active,
      label: '${segment.label} ${segment.valueText}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: reducedMotion ? Duration.zero : AppDurations.settled,
          constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
          decoration: BoxDecoration(
            color: active ? scheme.surfaceContainerHigh : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: active ? 1.35 : 1.0,
                duration: reducedMotion ? Duration.zero : AppDurations.emphasis,
                curve: const Cubic(0.34, 1.7, 0.5, 1.0),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: segment.isRemainder ? Colors.transparent : dotColor,
                    border: segment.isRemainder ? Border.all(color: scheme.outline, width: 1.5) : null,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: AppReadableText(
                  '${segment.label} (${segment.valueText})',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: active ? scheme.onSurface : scheme.onSurfaceVariant,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  ),
                  preferSingleLine: true,
                  minSingleLineScale: 0.88,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
