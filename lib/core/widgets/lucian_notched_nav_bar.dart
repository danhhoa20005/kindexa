// Lucian UX/UI Prompt #041 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#041

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Một mục điều hướng cho thanh đáy giọt nước [LucianNotchedNavBar].
class LucianNotchedNavItem {
  const LucianNotchedNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Thanh điều hướng đáy nổi bo tròn có hốc lõm & hiệu ứng giọt nước (**Lucian #041**):
/// - Dạng 1 hàng chuẩn: thanh viên thuốc nổi (`barRadius: 21dp`) được khoét hốc giọt nước mượt ở cạnh trên,
///   ôm trọn vỏ giọt nước ngược (`teardrop`) + nhân giọt nước Emerald bóng 3D có phản quang & gợn sóng khi chạm.
/// - Khi trượt giữa các tab, giọt nước co giãn đàn hồi theo phương chuyển động (`squash & stretch`),
///   nghiêng nhẹ theo quán tính và kéo theo giọt nước phụ thu nhỏ trước khi hội tụ về tâm tab đích.
/// - Khi cỡ chữ hệ thống phóng lớn (ví dụ `320dp @ 200%`) khiến nhãn cần xuống nhiều hàng,
///   tự động chuyển sang chế độ `Wrap` an toàn để giữ trọn chữ và vùng chạm `>= 48dp`.
class LucianNotchedNavBar extends StatefulWidget {
  const LucianNotchedNavBar({super.key, required this.items, required this.selectedIndex, required this.onSelected});

  final List<LucianNotchedNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<LucianNotchedNavBar> createState() => _LucianNotchedNavBarState();
}

class _LucianNotchedNavBarState extends State<LucianNotchedNavBar> with SingleTickerProviderStateMixin {
  static const double _kDropLift = 10.0;
  static const double _kBarHeight = 48.0;
  static const double _kTotalSlotHeight = _kDropLift + _kBarHeight;
  static const double _kDropCenterY = 16.0;
  static const double _kIdleIconCenterY = 25.5;

  late final AnimationController _controller;
  double _fromIndex = 0;
  double _toIndex = 0;

  int _safeIndex(int raw, int count) => count <= 0 ? 0 : raw.clamp(0, count - 1);

  double _currentPos(int count) {
    if (count <= 0) return 0;
    final maxIdx = (count - 1).toDouble();
    final t = Curves.easeOutBack.transform(_controller.value.clamp(0.0, 1.0));
    return (lerpDouble(_fromIndex, _toIndex, t) ?? _toIndex).clamp(0.0, maxIdx);
  }

  @override
  void initState() {
    super.initState();
    final initial = _safeIndex(widget.selectedIndex, widget.items.length).toDouble();
    _fromIndex = initial;
    _toIndex = initial;
    _controller = AnimationController(vsync: this, duration: AppDurations.springSlow, value: 1.0);
  }

  @override
  void didUpdateWidget(covariant LucianNotchedNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final count = widget.items.length;
    if (count <= 0) return;
    final target = _safeIndex(widget.selectedIndex, count).toDouble();
    final lengthChanged = count != oldWidget.items.length;
    if (lengthChanged) {
      // HN-019: Khi số tab đổi động theo `enabledModules`, neo lại vị trí giọt nước trong phạm vi hợp lệ.
      _fromIndex = target;
      _toIndex = target;
      _controller.value = 1.0;
      return;
    }
    if (widget.selectedIndex == oldWidget.selectedIndex) return;
    final currentPos = _currentPos(count);
    if (MediaQuery.disableAnimationsOf(context)) {
      _fromIndex = target;
      _toIndex = target;
      _controller.value = 1.0;
    } else {
      _fromIndex = currentPos;
      _toIndex = target;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index < 0 || index >= widget.items.length) return;
    AppHaptics.selection();
    widget.onSelected(index);
  }

  void _step(int delta) {
    if (widget.items.isEmpty) return;
    _select((widget.selectedIndex + delta + widget.items.length) % widget.items.length);
  }

  int _columnsFor(BuildContext context, double availableWidth) {
    final style = _navLabelStyle(Theme.of(context), selected: true);
    var minimumWidth = AppSizes.minTouch;
    for (final item in widget.items) {
      final painter = TextPainter(
        text: TextSpan(text: item.label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      )..layout();
      // Đo theo font thật ở weight đang chọn để tab không đổi hàng khi chọn.
      minimumWidth = math.max(minimumWidth, painter.minIntrinsicWidth.ceilToDouble() + AppSpacing.xxs);
      painter.dispose();
    }
    return (availableWidth / minimumWidth).floor().clamp(1, widget.items.length);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final count = widget.items.length;
    final safeSelectedIndex = _safeIndex(widget.selectedIndex, count);

    // Bảng màu Kindexa hài hòa cho thanh viên thuốc & giọt nước nổi.
    final barFill = isDark ? const Color(0xFF17262E) : const Color(0xFFE4F3EC);
    final barBorder = isDark ? AppPalette.darkOutlineSubtle : const Color(0xFFC2DFD2);
    final dropShellFill = isDark ? const Color(0xFFD5F7E5) : AppPalette.surface;
    final dropCoreStart = isDark ? const Color(0xFF238B63) : const Color(0xFF219668);
    final dropCoreEnd = isDark ? const Color(0xFF125E41) : AppPalette.brandGreen;
    const activeIconColor = Colors.white;
    final activeLabelColor = isDark ? AppPalette.darkOnBrandContainer : AppPalette.onBrandContainer;
    final idleColor = isDark ? AppPalette.darkTextSecondary : const Color(0xFF425865);

    final wrappedSlotIndicator = BoxDecoration(
      color: theme.colorScheme.primaryContainer.withValues(alpha: isDark ? 0.72 : 0.88),
      borderRadius: AppRadius.buttonRadius,
      border: Border.all(color: Color.lerp(theme.colorScheme.primaryContainer, activeLabelColor, 0.22)!, width: 1.2),
    );

    return FocusableActionDetector(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): _PrevNavIntent(),
        SingleActivator(LogicalKeyboardKey.arrowRight): _NextNavIntent(),
      },
      actions: <Type, Action<Intent>>{
        _PrevNavIntent: CallbackAction<_PrevNavIntent>(onInvoke: (_) => _step(-1)),
        _NextNavIntent: CallbackAction<_NextNavIntent>(onInvoke: (_) => _step(1)),
      },
      child: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final rawBottom = MediaQuery.paddingOf(context).bottom;
            final compactBottomPad = rawBottom <= 0
                ? 3.0
                : (rawBottom > 20 ? math.max(14.0, rawBottom - 16.0) : math.max(6.0, rawBottom - 4.0));
            final wrapHPad = width < 340 ? 2.0 : 6.0;
            final wrapColumns = _columnsFor(context, width - wrapHPad * 2);

            // Fallback nhiều hàng an toàn cho phóng chữ lớn (320dp @ 200%).
            if (wrapColumns < count) {
              final wrapSlotWidth = (width - wrapHPad * 2) / wrapColumns;
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: barFill,
                  border: Border(top: BorderSide(color: barBorder, width: 1)),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(wrapHPad, 2, wrapHPad, math.max(2.0, rawBottom)),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < count; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              if (i == safeSelectedIndex)
                                Positioned.fill(
                                  left: 2,
                                  right: 2,
                                  child: DecoratedBox(decoration: wrappedSlotIndicator),
                                ),
                              SizedBox(
                                width: wrapSlotWidth,
                                child: _WrappedNavTabSlot(
                                  item: widget.items[i],
                                  selected: i == safeSelectedIndex,
                                  reducedMotion: reducedMotion,
                                  activeColor: activeLabelColor,
                                  idleColor: idleColor,
                                  onTap: () => _select(i),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }

            final outerMarginH = width < 340 ? 6.0 : 10.0;
            final innerPadH = width < 340 ? 2.0 : 4.0;
            final hPad = outerMarginH + innerPadH;
            final availableWidth = width - hPad * 2;
            final slotWidth = availableWidth / count;
            final textScale = MediaQuery.textScalerOf(context).scale(12.0) / 12.0;
            final extraScaleHeight = textScale > 1.15 ? (textScale - 1.15) * 28.0 : 0.0;
            final effectiveBarHeight = _kBarHeight + extraScaleHeight;
            final effectiveSlotHeight = _kTotalSlotHeight + extraScaleHeight;

            return Padding(
              padding: EdgeInsets.only(bottom: compactBottomPad),
              child: SizedBox(
                height: effectiveSlotHeight,
                width: width,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final rawT = _controller.value.clamp(0.0, 1.0);
                    final pos = _currentPos(count);
                    final direction = (_toIndex - _fromIndex).sign;
                    final isAnimating = !reducedMotion && rawT < 0.999 && (_toIndex - _fromIndex).abs() > 0.001;
                    final centerX = hPad + slotWidth * (pos + 0.5);

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _WaterDropNotchedBarPainter(
                                centerX: centerX,
                                outerMarginH: outerMarginH,
                                barTop: _kDropLift,
                                barHeight: effectiveBarHeight,
                                dropCenterY: _kDropCenterY,
                                progress: isAnimating ? rawT : 1.0,
                                direction: direction,
                                barFill: barFill,
                                barBorder: barBorder,
                                dropShellFill: dropShellFill,
                                dropCoreStart: dropCoreStart,
                                dropCoreEnd: dropCoreEnd,
                                isDark: isDark,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < count; i++)
                                SizedBox(
                                  width: slotWidth,
                                  height: effectiveSlotHeight,
                                  child: _WaterDropTabSlot(
                                    item: widget.items[i],
                                    selected: i == safeSelectedIndex,
                                    liftFactor: (1.0 - (pos - i).abs()).clamp(0.0, 1.0),
                                    reducedMotion: reducedMotion,
                                    dropCenterY: _kDropCenterY,
                                    idleIconCenterY: _kIdleIconCenterY,
                                    activeIconColor: activeIconColor,
                                    activeLabelColor: activeLabelColor,
                                    idleColor: idleColor,
                                    badgeBorderColor: i == safeSelectedIndex ? dropCoreEnd : barFill,
                                    onTap: () => _select(i),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Vẽ thanh viên thuốc khoét hốc lõm mượt + vỏ giọt nước ngược + nhân giọt nước bóng 3D & sóng lan.
class _WaterDropNotchedBarPainter extends CustomPainter {
  const _WaterDropNotchedBarPainter({
    required this.centerX,
    required this.outerMarginH,
    required this.barTop,
    required this.barHeight,
    required this.dropCenterY,
    required this.progress,
    required this.direction,
    required this.barFill,
    required this.barBorder,
    required this.dropShellFill,
    required this.dropCoreStart,
    required this.dropCoreEnd,
    required this.isDark,
  });

  final double centerX;
  final double outerMarginH;
  final double barTop;
  final double barHeight;
  final double dropCenterY;
  final double progress;
  final double direction;
  final Color barFill;
  final Color barBorder;
  final Color dropShellFill;
  final Color dropCoreStart;
  final Color dropCoreEnd;
  final bool isDark;

  static const double _kCircleK = 0.55228475;

  /// Tạo đường cong giọt nước ngược (đầu tròn bán kính [radius], thân thuôn mượt xuống mũi tròn tại `+tipOffset`)
  /// liên tục tiếp tuyến C1 trên toàn bộ chu vi 360°.
  static Path _buildInvertedTeardrop({
    required Offset center,
    required double radius,
    required double tipOffset,
    double scaleX = 1.0,
    double scaleY = 1.0,
    double tiltRadians = 0.0,
  }) {
    final r = radius;
    final tip = tipOffset;
    final raw = Path()
      ..moveTo(0, -r)
      ..cubicTo(r * _kCircleK, -r, r, -r * _kCircleK, r, 0)
      ..cubicTo(r, r * 0.56, r * 0.36, tip, 0, tip)
      ..cubicTo(-r * 0.36, tip, -r, r * 0.56, -r, 0)
      ..cubicTo(-r, -r * _kCircleK, -r * _kCircleK, -r, 0, -r)
      ..close();

    final matrix = Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..rotateZ(tiltRadians)
      ..scaleByDouble(scaleX, scaleY, 1, 1);
    return raw.transform(matrix.storage);
  }

  /// Vùng khoét hốc giọt nước trên cạnh trên của thanh (mở rộng thêm vai bo mượt ở mép `barTop`).
  Path _buildBarCutoutPath(Offset dropCenter, {required double scaleX, required double scaleY}) {
    final teardropCut = _buildInvertedTeardrop(
      center: dropCenter,
      radius: 17.5,
      tipOffset: 21.8,
      scaleX: scaleX,
      scaleY: scaleY,
    );
    // Vai nước mềm (meniscus) nối tiếp tuyến giữa mép ngang `barTop` và sườn giọt nước.
    final shoulderHalfW = 23.5 * scaleX;
    final meniscus = Path()
      ..moveTo(dropCenter.dx - shoulderHalfW, barTop - 2)
      ..lineTo(dropCenter.dx + shoulderHalfW, barTop - 2)
      ..cubicTo(
        dropCenter.dx + shoulderHalfW - 5.2,
        barTop - 0.4,
        dropCenter.dx + 17.2 * scaleX,
        barTop + 4.2,
        dropCenter.dx + 15.0 * scaleX,
        barTop + 9.2,
      )
      ..lineTo(dropCenter.dx - 15.0 * scaleX, barTop + 9.2)
      ..cubicTo(
        dropCenter.dx - 17.2 * scaleX,
        barTop + 4.2,
        dropCenter.dx - shoulderHalfW + 5.2,
        barTop - 0.4,
        dropCenter.dx - shoulderHalfW,
        barTop - 2,
      )
      ..close();
    return Path.combine(PathOperation.union, teardropCut, meniscus);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final barRect = Rect.fromLTWH(outerMarginH, barTop, size.width - outerMarginH * 2, barHeight);
    final barRRect = RRect.fromRectAndRadius(barRect, const Radius.circular(18));
    final barBasePath = Path()..addRRect(barRRect);

    // Pha biến dạng đàn hồi của giọt nước khi đang bay ngang giữa 2 tab.
    final travelSin = progress < 1.0 ? math.sin(math.pi * progress) : 0.0;
    final settleBounce = (progress > 0.65 && progress < 1.0)
        ? math.sin(((progress - 0.65) / 0.35) * math.pi) * 0.05
        : 0.0;
    final scaleX = 1.0 + 0.14 * travelSin - settleBounce;
    final scaleY = 1.0 - 0.09 * travelSin + settleBounce;
    final tilt = direction * 0.09 * travelSin;

    final dropCenter = Offset(centerX, dropCenterY);
    final cutoutPath = _buildBarCutoutPath(dropCenter, scaleX: scaleX, scaleY: scaleY);
    final carvedBarPath = Path.combine(PathOperation.difference, barBasePath, cutoutPath);

    // 1. Đổ bóng nổi nhẹ cho thanh viên thuốc đã khoét hốc.
    canvas.drawShadow(carvedBarPath, Colors.black.withValues(alpha: isDark ? 0.38 : 0.10), isDark ? 10 : 7, false);

    // 2. Tô nền & viền mảnh thanh điều hướng.
    canvas.drawPath(carvedBarPath, Paint()..color = barFill);
    canvas.drawPath(
      carvedBarPath,
      Paint()
        ..color = barBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 3. Giọt nước vệ tinh kéo đuôi (trailing micro-droplet) khi lướt nhanh qua các tab.
    if (travelSin > 0.12 && direction.abs() > 0.1) {
      final trailOffset = Offset(centerX - direction * (16.5 + 7.5 * travelSin), dropCenterY + 1.5);
      final trailRadius = 3.4 * travelSin;
      canvas.drawCircle(trailOffset, trailRadius, Paint()..color = dropCoreEnd.withValues(alpha: 0.28 * travelSin));
    }

    // 4. Vỏ giọt nước ngược (outer teardrop shell) nhô lên trên thanh và thuôn xuống hốc lõm.
    final shellPath = _buildInvertedTeardrop(
      center: dropCenter,
      radius: 15.2,
      tipOffset: 19.2,
      scaleX: scaleX,
      scaleY: scaleY,
      tiltRadians: tilt,
    );
    canvas.drawShadow(
      shellPath,
      (isDark ? Colors.black : AppPalette.brandGreen).withValues(alpha: isDark ? 0.40 : 0.16),
      5,
      false,
    );
    canvas.drawPath(shellPath, Paint()..color = dropShellFill);
    canvas.drawPath(
      shellPath,
      Paint()
        ..color = barBorder.withValues(alpha: isDark ? 0.55 : 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 5. Vòng gợn sóng nước (water ripple) lan nhẹ khi giọt nước đáp xuống tab đích.
    if (progress > 0.50 && progress < 0.995) {
      final rippleT = ((progress - 0.50) / 0.50).clamp(0.0, 1.0);
      final rippleRadius = lerpDouble(12.0, 18.2, rippleT)!;
      canvas.drawCircle(
        dropCenter,
        rippleRadius,
        Paint()
          ..color = dropCoreStart.withValues(alpha: (1.0 - rippleT) * 0.34)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 * (1.0 - rippleT * 0.5),
      );
    }

    // 6. Nhân giọt nước tròn Kindexa Emerald bóng 3D bên trong đầu giọt nước.
    const coreRadius = 12.8;
    final coreRect = Rect.fromCircle(center: dropCenter, radius: coreRadius);
    canvas.save();
    canvas.translate(dropCenter.dx, dropCenter.dy);
    canvas.rotate(tilt * 0.6);
    canvas.scale(scaleX, scaleY);
    canvas.translate(-dropCenter.dx, -dropCenter.dy);

    final corePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [dropCoreStart, dropCoreEnd],
      ).createShader(coreRect);
    canvas.drawCircle(dropCenter, coreRadius, corePaint);

    // Ánh phản quang giọt sương (specular water-drop sheen) góc trên trái + phản xạ đáy phải.
    final highlightCenter = dropCenter + const Offset(-4.0, -5.0);
    canvas.save();
    canvas.translate(highlightCenter.dx, highlightCenter.dy);
    canvas.rotate(-0.55);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 5.8, height: 2.8),
      Paint()..color = Colors.white.withValues(alpha: 0.34),
    );
    canvas.restore();
    canvas.drawCircle(
      dropCenter + const Offset(4.3, 5.3),
      1.3,
      Paint()..color = AppPalette.sproutLime.withValues(alpha: 0.28),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WaterDropNotchedBarPainter oldDelegate) =>
      oldDelegate.centerX != centerX ||
      oldDelegate.progress != progress ||
      oldDelegate.direction != direction ||
      oldDelegate.barFill != barFill ||
      oldDelegate.dropShellFill != dropShellFill ||
      oldDelegate.isDark != isDark;
}

TextStyle _navLabelStyle(ThemeData theme, {required bool selected}) => (theme.textTheme.labelSmall ?? const TextStyle())
    .copyWith(fontSize: 12, height: 1.08, fontWeight: selected ? FontWeight.w800 : FontWeight.w600);

/// Một ô tab trong thanh 1 hàng giọt nước: icon nâng mượt lên tâm giọt nước khi được chọn, nhãn giữ thẳng hàng dưới đáy.
class _WaterDropTabSlot extends StatefulWidget {
  const _WaterDropTabSlot({
    required this.item,
    required this.selected,
    required this.liftFactor,
    required this.reducedMotion,
    required this.dropCenterY,
    required this.idleIconCenterY,
    required this.activeIconColor,
    required this.activeLabelColor,
    required this.idleColor,
    required this.badgeBorderColor,
    required this.onTap,
  });

  final LucianNotchedNavItem item;
  final bool selected;
  final double liftFactor;
  final bool reducedMotion;
  final double dropCenterY;
  final double idleIconCenterY;
  final Color activeIconColor;
  final Color activeLabelColor;
  final Color idleColor;
  final Color badgeBorderColor;
  final VoidCallback onTap;

  @override
  State<_WaterDropTabSlot> createState() => _WaterDropTabSlotState();
}

class _WaterDropTabSlotState extends State<_WaterDropTabSlot> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final duration = widget.reducedMotion ? AppDurations.reducedMotion : AppDurations.standard;
    final badgeText = widget.item.badgeCount > 99 ? '99+' : '${widget.item.badgeCount}';
    final semanticLabel = widget.item.badgeCount > 0
        ? (l10n?.navTabBadgeSemantic(widget.item.label, badgeText) ??
              PureL10n.pCoreNavTabBadge(widget.item.label, badgeText))
        : widget.item.label;

    final iconCenterY = lerpDouble(widget.idleIconCenterY, widget.dropCenterY, widget.liftFactor)!;
    final iconColor = Color.lerp(widget.idleColor, widget.activeIconColor, widget.liftFactor)!;
    final useSelectedGlyph = widget.liftFactor >= 0.5 || widget.selected;

    return Semantics(
      button: true,
      enabled: true,
      selected: widget.selected,
      label: semanticLabel,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (_pressed != v) setState(() => _pressed = v);
            },
            splashColor: AppPalette.brandGreen.withValues(alpha: 0.10),
            highlightColor: Colors.transparent,
            borderRadius: AppRadius.card,
            child: AnimatedScale(
              duration: widget.reducedMotion ? AppDurations.reducedMotion : AppDurations.press,
              scale: _pressed ? 0.94 : 1.0,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: iconCenterY - 10,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SizedBox(
                          width: AppSizes.avatarCompact,
                          height: 20,
                          child: Icon(
                            useSelectedGlyph ? widget.item.selectedIcon : widget.item.icon,
                            size: widget.selected ? 18 : 20,
                            color: iconColor,
                          ),
                        ),
                        if (widget.item.badgeCount > 0)
                          PositionedDirectional(
                            start: 17,
                            top: -4,
                            child: _NavBadgePill(badgeText: badgeText, borderColor: widget.badgeBorderColor),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 2,
                    right: 2,
                    bottom: 4.5,
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      style: _navLabelStyle(
                        theme,
                        selected: widget.selected,
                      ).copyWith(color: widget.selected ? widget.activeLabelColor : widget.idleColor),
                      child: AppReadableText(widget.item.label, textAlign: TextAlign.center),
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

/// Ô tab dự phòng khi thanh điều hướng tự chuyển sang nhiều hàng ở cỡ chữ phóng đại (`320dp @ 200%`).
class _WrappedNavTabSlot extends StatelessWidget {
  const _WrappedNavTabSlot({
    required this.item,
    required this.selected,
    required this.reducedMotion,
    required this.activeColor,
    required this.idleColor,
    required this.onTap,
  });

  final LucianNotchedNavItem item;
  final bool selected;
  final bool reducedMotion;
  final Color activeColor;
  final Color idleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final duration = reducedMotion ? AppDurations.reducedMotion : AppDurations.standard;
    final badgeText = item.badgeCount > 99 ? '99+' : '${item.badgeCount}';
    final semanticLabel = item.badgeCount > 0
        ? (l10n?.navTabBadgeSemantic(item.label, badgeText) ?? PureL10n.pCoreNavTabBadge(item.label, badgeText))
        : item.label;

    return Semantics(
      button: true,
      enabled: true,
      selected: selected,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.buttonRadius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.tabBarMinHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(2, 6, 2, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 28,
                      child: Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SizedBox(
                              width: AppSizes.avatarSm,
                              height: 22,
                              child: Icon(
                                selected ? item.selectedIcon : item.icon,
                                size: 22,
                                color: selected ? activeColor : idleColor,
                              ),
                            ),
                            if (item.badgeCount > 0)
                              PositionedDirectional(
                                start: 20,
                                top: -5,
                                child: _NavBadgePill(
                                  badgeText: badgeText,
                                  borderColor: theme.brightness == Brightness.dark
                                      ? AppPalette.darkSurface
                                      : AppPalette.surface,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    AnimatedDefaultTextStyle(
                      duration: duration,
                      style: _navLabelStyle(
                        theme,
                        selected: selected,
                      ).copyWith(color: selected ? activeColor : idleColor),
                      child: AppReadableText(item.label, textAlign: TextAlign.center),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBadgePill extends StatelessWidget {
  const _NavBadgePill({required this.badgeText, required this.borderColor});

  final String badgeText;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
      constraints: const BoxConstraints(minWidth: AppSizes.iconMetadata, minHeight: AppSizes.iconMetadata),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppPalette.dangerAction,
        borderRadius: AppRadius.chip,
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Text(
        badgeText,
        style: theme.textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontSize: 10,
          height: 1.05,
          fontWeight: FontWeight.w800,
        ),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

class _PrevNavIntent extends Intent {
  const _PrevNavIntent();
}

class _NextNavIntent extends Intent {
  const _NextNavIntent();
}
