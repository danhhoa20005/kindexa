import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../students/domain/entities/student.dart';

enum _GrowthMetric { height, weight }

/// Biểu đồ tăng trưởng vẽ bằng [CustomPainter], không dùng package ngoài (`KX-08` / `AT-25`):
/// - Tôn trọng hệ số phóng chữ hệ thống (`TextScaler`) cả trên trục Y/X lẫn chiều cao khung vẽ.
/// - Trục ngang tỷ lệ theo khoảng thời gian thực giữa các lần đo khi có ngày/tháng hợp lệ;
///   khi thiếu mốc ngày thì công bố rõ là sắp theo thứ tự lần đo.
/// - Cung cấp bảng số liệu chữ co giãn đầy đủ bên dưới cho người dùng chữ lớn / trình đọc màn hình.
/// - Chỉ hiển thị nguyên trạng số liệu chiều cao/cân nặng, tuyệt đối không chẩn đoán y tế tự động.
class GrowthChartCard extends StatefulWidget {
  const GrowthChartCard({super.key, required this.records});

  final List<GrowthRecord> records;

  @override
  State<GrowthChartCard> createState() => _GrowthChartCardState();
}

class _GrowthChartCardState extends State<GrowthChartCard> {
  static final RegExp _yearMonthRe = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');

  _GrowthMetric _metric = _GrowthMetric.height;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final points = _extractPoints();

    if (widget.records.isEmpty) {
      return AppCard(
        child: Text(
          l10n.healthGrowthEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }

    final unit = _metric == _GrowthMetric.height ? 'cm' : 'kg';
    final metricLabel = _metric == _GrowthMetric.height ? l10n.healthGrowthSeriesHeight : l10n.healthGrowthSeriesWeight;
    final summary = points.map((p) => '${p.dateLabel}: ${p.value.toStringAsFixed(1)} $unit').join(', ');
    final fontScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final chartHeight = 180.0 + (fontScale - 1.0) * 44.0;
    final proportionalAxis = GrowthChartPainter.usesProportionalTimeAxis(points);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HnSegmentedTabs<_GrowthMetric>(
            options: [
              HnSegmentOption<_GrowthMetric>(
                value: _GrowthMetric.height,
                label: l10n.healthHeightLabel,
                icon: Icons.height_rounded,
              ),
              HnSegmentOption<_GrowthMetric>(
                value: _GrowthMetric.weight,
                label: l10n.healthWeightLabel,
                icon: Icons.monitor_weight_outlined,
              ),
            ],
            selected: _metric,
            onChanged: (next) => setState(() => _metric = next),
          ),
          const SizedBox(height: AppSpacing.md),
          if (points.isEmpty)
            Text(
              l10n.healthGrowthEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else ...[
            Semantics(
              label: l10n.healthGrowthChartSemantics(metricLabel, points.length, summary),
              excludeSemantics: true,
              child: RepaintBoundary(
                child: SizedBox(
                  height: chartHeight,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: GrowthChartPainter(
                      points: points,
                      lineColor: theme.colorScheme.primary,
                      gridColor: theme.colorScheme.outlineVariant,
                      labelColor: theme.colorScheme.onSurfaceVariant,
                      surfaceColor: theme.colorScheme.surface,
                      fontScale: fontScale,
                    ),
                  ),
                ),
              ),
            ),
            if (points.length == 1) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.healthGrowthSinglePointNote,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ] else if (!proportionalAxis) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.healthGrowthSequenceAxisNote,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              header: true,
              child: Text(
                l10n.healthGrowthDataTableHeader,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Column(
              key: const ValueKey('growth-chart-scalable-table'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final point in points.reversed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${point.dateLabel}: ${point.value.toStringAsFixed(1)} $unit',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<GrowthChartPoint> _extractPoints() {
    final locale = Localizations.localeOf(context).languageCode;
    final ordered = <(int, GrowthRecord)>[for (var i = 0; i < widget.records.length; i++) (i, widget.records[i])]
      ..sort((a, b) {
        final tsA = _resolveTimestamp(a.$2.date, a.$2.month.trim());
        final tsB = _resolveTimestamp(b.$2.date, b.$2.month.trim());
        if (tsA != null && tsB != null) {
          final cmp = tsA.compareTo(tsB);
          if (cmp != 0) return cmp;
        }
        return a.$1.compareTo(b.$1);
      });
    final result = <GrowthChartPoint>[];
    var seq = 0;
    for (final entry in ordered) {
      final r = entry.$2;
      final value = _metric == _GrowthMetric.height ? r.heightCm : r.weightKg;
      if (value == null) continue;
      seq++;
      final trimmedMonth = r.month.trim();
      final monthDate = _parseMonthStart(trimmedMonth);
      final timestamp = _resolveTimestamp(r.date, trimmedMonth);
      final label = monthDate != null
          ? Formatters.period(trimmedMonth)
          : (r.date != null
                ? Formatters.date(r.date, locale)
                : (trimmedMonth.isNotEmpty ? Formatters.period(trimmedMonth) : '#$seq'));
      final shortLabel = monthDate != null
          ? _shortPeriod(trimmedMonth)
          : (r.date != null
                ? '${r.date!.month}/${r.date!.year % 100}'
                : (trimmedMonth.isNotEmpty ? _shortPeriod(trimmedMonth) : '#$seq'));
      result.add(GrowthChartPoint(dateLabel: label, shortLabel: shortLabel, value: value, timestamp: timestamp));
    }
    return result;
  }

  static DateTime? _parseMonthStart(String rawMonth) {
    if (!_yearMonthRe.hasMatch(rawMonth)) return null;
    return SchoolTime.parseDateKey('$rawMonth-01');
  }

  static DateTime? _resolveTimestamp(DateTime? date, String rawMonth) {
    final monthStart = _parseMonthStart(rawMonth);
    if (monthStart != null) return DateTime.utc(monthStart.year, monthStart.month, 1);
    if (date != null) return DateTime.utc(date.year, date.month, date.day);
    return null;
  }

  static String _shortPeriod(String rawMonth) {
    if (rawMonth.isEmpty) return '—';
    final parts = rawMonth.split('-');
    if (parts.length == 2 && parts[0].length == 4 && parts[1].length == 2) {
      final monthNum = int.tryParse(parts[1]);
      return '${monthNum ?? parts[1]}/${parts[0].substring(2)}';
    }
    return Formatters.period(rawMonth);
  }
}

/// Điểm dữ liệu bất biến cho [GrowthChartPainter] hỗ trợ so sánh giá trị trong `shouldRepaint`.
@immutable
class GrowthChartPoint {
  const GrowthChartPoint({required this.dateLabel, required this.shortLabel, required this.value, this.timestamp});

  final String dateLabel;
  final String shortLabel;
  final double value;
  final DateTime? timestamp;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrowthChartPoint &&
          other.dateLabel == dateLabel &&
          other.shortLabel == shortLabel &&
          other.value == value &&
          other.timestamp == timestamp;

  @override
  int get hashCode => Object.hash(dateLabel, shortLabel, value, timestamp);
}

/// Painter vẽ đường biểu đồ tăng trưởng (tách tên công khai phục vụ unit test `shouldRepaint` & hình học `AT-25`).
class GrowthChartPainter extends CustomPainter {
  const GrowthChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.surfaceColor,
    this.fontScale = 1.0,
  });

  final List<GrowthChartPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Color surfaceColor;
  final double fontScale;

  double get effectiveFontSize => 12.0 * fontScale.clamp(1.0, 2.2);

  static bool usesProportionalTimeAxis(List<GrowthChartPoint> pts) {
    if (pts.length < 2) return false;
    for (var i = 0; i < pts.length; i++) {
      final ts = pts[i].timestamp;
      if (ts == null) return false;
      if (i > 0 && ts.isBefore(pts[i - 1].timestamp!)) return false;
    }
    return pts.last.timestamp!.millisecondsSinceEpoch > pts.first.timestamp!.millisecondsSinceEpoch;
  }

  @visibleForTesting
  List<Offset> computeOffsets(Size size) {
    if (points.isEmpty) return const <Offset>[];
    final scale = fontScale.clamp(1.0, 2.2);
    final leftPad = 30.0 + 14.0 * scale;
    const rightPad = 16.0;
    final topPad = 10.0 + 4.0 * scale;
    final bottomPad = 16.0 + 12.0 * scale;
    final chartWidth = math.max(1.0, size.width - leftPad - rightPad);
    final chartHeight = math.max(1.0, size.height - topPad - bottomPad);

    final values = points.map((p) => p.value).toList(growable: false);
    final rawMin = values.reduce(math.min);
    final rawMax = values.reduce(math.max);
    final spread = (rawMax - rawMin).abs();
    final pad = spread < 0.5 ? 2.0 : spread * 0.18;
    final minVal = math.max(0.0, rawMin - pad);
    final maxVal = rawMax + pad;
    final range = math.max(0.1, maxVal - minVal);

    final proportional = usesProportionalTimeAxis(points);
    final minMs = proportional ? points.first.timestamp!.millisecondsSinceEpoch : 0;
    final spanMs = proportional ? (points.last.timestamp!.millisecondsSinceEpoch - minMs).toDouble() : 1.0;

    return [
      for (var i = 0; i < points.length; i++)
        Offset(
          points.length == 1
              ? leftPad + chartWidth / 2
              : proportional
              ? leftPad + chartWidth * ((points[i].timestamp!.millisecondsSinceEpoch - minMs) / spanMs)
              : leftPad + (chartWidth * i / (points.length - 1)),
          topPad + chartHeight * (1 - ((points[i].value - minVal) / range)),
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final scale = fontScale.clamp(1.0, 2.2);
    final leftPad = 30.0 + 14.0 * scale;
    const rightPad = 16.0;
    final topPad = 10.0 + 4.0 * scale;
    final bottomPad = 16.0 + 12.0 * scale;
    final chartWidth = math.max(1.0, size.width - leftPad - rightPad);
    final chartHeight = math.max(1.0, size.height - topPad - bottomPad);

    final values = points.map((p) => p.value).toList(growable: false);
    final rawMin = values.reduce(math.min);
    final rawMax = values.reduce(math.max);
    final spread = (rawMax - rawMin).abs();
    final pad = spread < 0.5 ? 2.0 : spread * 0.18;
    final minVal = math.max(0.0, rawMin - pad);
    final maxVal = rawMax + pad;
    final range = math.max(0.1, maxVal - minVal);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final fontSize = effectiveFontSize;

    for (var i = 0; i < 3; i++) {
      final ratio = i / 2;
      final y = topPad + chartHeight * ratio;
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + chartWidth, y), gridPaint);
      final axisVal = maxVal - range * ratio;
      _drawText(
        canvas: canvas,
        text: axisVal.toStringAsFixed(0),
        offset: Offset(0, y - fontSize * 0.6),
        maxWidth: leftPad - 6,
        align: TextAlign.right,
        fontSize: fontSize,
      );
    }

    final offsets = computeOffsets(size);
    if (offsets.length > 1) {
      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        path.lineTo(offsets[i].dx, offsets[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    final dotFill = Paint()..color = lineColor;
    final dotCenter = Paint()..color = surfaceColor;
    final labelBoxWidth = 42.0 * scale;
    var lastPaintedRight = -1e9;
    for (var i = 0; i < offsets.length; i++) {
      final pt = offsets[i];
      canvas
        ..drawCircle(pt, 5, dotFill)
        ..drawCircle(pt, 2.2, dotCenter);
      final left = (pt.dx - labelBoxWidth / 2)
          .clamp(leftPad - 8.0, math.max(leftPad - 8.0, size.width - labelBoxWidth))
          .toDouble();
      final isEdge = i == 0 || i == offsets.length - 1;
      if ((isEdge || offsets.length <= 5) && left >= lastPaintedRight + 4.0) {
        _drawText(
          canvas: canvas,
          text: points[i].shortLabel,
          offset: Offset(left, topPad + chartHeight + 4),
          maxWidth: labelBoxWidth,
          align: TextAlign.center,
          fontSize: fontSize,
        );
        lastPaintedRight = left + labelBoxWidth;
      }
    }
  }

  void _drawText({
    required Canvas canvas,
    required String text,
    required Offset offset,
    required double maxWidth,
    required TextAlign align,
    required double fontSize,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          color: labelColor,
          fontSize: fontSize,
          height: 1.3,
          fontWeight: FontWeight.w600,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant GrowthChartPainter oldDelegate) {
    return !listEquals(oldDelegate.points, points) ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.fontScale != fontScale;
  }
}
