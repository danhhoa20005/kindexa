// Lucian UX/UI Prompt #098 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#098

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_readable_text.dart';

/// Hiển thị chỉ số dạng đồng hồ số cuộn từng chữ số (odometer) theo Lucian #098:
/// mỗi chữ số tự cuộn theo trục dọc với độ trễ nối tiếp `45ms` và đường cong `cubic-bezier(.3,1.25,.5,1)`.
///
/// NOTE: Khi chuyển động kết thúc (`isCompleted`) hoặc bật Reduced Motion, widget kết xuất
/// một [Text] nguyên vẹn để giữ sắc nét, TalkBack đọc liền mạch và đảm bảo `find.text(...)` chính xác.
class LucianRollingMetric extends StatefulWidget {
  const LucianRollingMetric({super.key, required this.value, this.style, this.maxLines = 1});

  final String value;
  final TextStyle? style;
  final int maxLines;

  @override
  State<LucianRollingMetric> createState() => _LucianRollingMetricState();
}

class _LucianRollingMetricState extends State<LucianRollingMetric> with SingleTickerProviderStateMixin {
  static final RegExp _digitRe = RegExp(r'\d');

  late final AnimationController _controller;
  String _prev = '';
  bool _started = false;

  bool get _hasDigits => _digitRe.hasMatch(widget.value);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.success);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final largeScale = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
    if (!_hasDigits || largeScale || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _prev = widget.value.replaceAll(_digitRe, '0');
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant LucianRollingMetric oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;
    final largeScale = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
    if (!_hasDigits || largeScale || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _prev = oldWidget.value;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = (widget.style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final staticText = widget.maxLines > 1
        ? AppReadableText(widget.value, style: resolvedStyle, preferSingleLine: false)
        : AppReadableText(widget.value, style: resolvedStyle, singleLineOnly: true);

    final largeScale = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
    if (!_hasDigits || largeScale || MediaQuery.disableAnimationsOf(context)) return staticText;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final chars = widget.value.split('');
        if (!_controller.isAnimating || chars.length > 8) return child!;
        final fontSize = resolvedStyle?.fontSize ?? 18.0;
        final scaledFontSize = MediaQuery.textScalerOf(context).scale(fontSize);
        final lineH = scaledFontSize * (resolvedStyle?.height ?? 1.3);
        final prevChars = _prev.split('');

        return Semantics(
          label: widget.value,
          excludeSemantics: true,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < chars.length; i++)
                _RollingCharSlot(
                  char: chars[i],
                  prevChar: i < prevChars.length ? prevChars[i] : '0',
                  index: i,
                  controller: _controller,
                  lineHeight: lineH,
                  style: resolvedStyle,
                ),
            ],
          ),
        );
      },
      child: staticText,
    );
  }
}

class _RollingCharSlot extends StatelessWidget {
  const _RollingCharSlot({
    required this.char,
    required this.prevChar,
    required this.index,
    required this.controller,
    required this.lineHeight,
    required this.style,
  });

  final String char;
  final String prevChar;
  final int index;
  final AnimationController controller;
  final double lineHeight;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final targetDigit = int.tryParse(char);
    if (targetDigit == null) {
      return Text(char, style: style);
    }
    final startDigit = int.tryParse(prevChar) ?? 0;
    final beginInterval = (index * 0.06).clamp(0.0, 0.35);
    final t = CurvedAnimation(
      parent: controller,
      curve: Interval(beginInterval, 1.0, curve: const Cubic(0.3, 1.15, 0.5, 1.0)),
    ).value;
    final currentPos = startDigit + (targetDigit - startDigit) * t;
    final floorDigit = currentPos.floor().clamp(0, 9);
    final ceilDigit = currentPos.ceil().clamp(0, 9);
    final frac = (currentPos - floorDigit).clamp(0.0, 1.0);

    return ClipRect(
      child: SizedBox(
        height: lineHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(0, -frac * lineHeight),
              child: Opacity(
                opacity: (1.0 - frac).clamp(0.0, 1.0),
                child: Text('$floorDigit', style: style),
              ),
            ),
            if (ceilDigit != floorDigit)
              Transform.translate(
                offset: Offset(0, (1.0 - frac) * lineHeight),
                child: Opacity(
                  opacity: frac.clamp(0.0, 1.0),
                  child: Text('$ceilDigit', style: style),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
