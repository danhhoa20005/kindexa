// <!-- Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039 -->

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Chủ đề một tab trong kệ trượt [LucianSlidingPillShelf] (#039).
class LucianPillShelfTopic {
  const LucianPillShelfTopic({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.accentContainerColor,
    this.topicKey,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
  final Color accentContainerColor;
  final Key? topicKey;
}

/// Dòng nội dung chọn nhanh trong [LucianSlidingPillShelf] (#039).
class LucianPillShelfRow {
  const LucianPillShelfRow({required this.title, this.subtitle, this.badgeLabel, this.rowKey});

  final String title;
  final String? subtitle;
  final String? badgeLabel;
  final Key? rowKey;
}

/// Kệ gợi ý nhanh kèm thanh viên nang trượt chuẩn **Lucian #039 (Sliding pill tabs)**:
/// - Thanh tab dạng capsule (`borderRadius: 999`) có viên nền tương phản trượt sang tab đang chọn
///   với lò xo `500ms` (`Cubic(0.34, 1.45, 0.64, 1.0)`).
/// - Danh sách các dòng bên dưới trượt vào nối tiếp nhau từng hàng (`k * 45ms`) từ hướng di chuyển (`550ms`).
/// - Tự động mở cuộn ngang thanh tab khi phóng chữ lớn (`320dp @ 200%`), giữ trọn văn bản không cắt dấu ba chấm.
class LucianSlidingPillShelf extends StatefulWidget {
  const LucianSlidingPillShelf({
    super.key,
    required this.topics,
    required this.selectedTopicIndex,
    required this.onTopicSelected,
    required this.rows,
    required this.onRowSelected,
    this.headerTitle,
    this.onClose,
    this.closeTooltip,
  });

  final List<LucianPillShelfTopic> topics;
  final int selectedTopicIndex;
  final ValueChanged<int> onTopicSelected;
  final List<LucianPillShelfRow> rows;
  final ValueChanged<int> onRowSelected;
  final String? headerTitle;
  final VoidCallback? onClose;
  final String? closeTooltip;

  @override
  State<LucianSlidingPillShelf> createState() => _LucianSlidingPillShelfState();
}

class _LucianSlidingPillShelfState extends State<LucianSlidingPillShelf> {
  static const Curve _lucianSpring = Cubic(0.34, 1.45, 0.64, 1.0);
  static const Duration _pillDuration = AppDurations.springSlow;
  static const Duration _rowCascadeDuration = AppDurations.morph;

  int _direction = 1;

  @override
  void didUpdateWidget(covariant LucianSlidingPillShelf oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedTopicIndex != oldWidget.selectedTopicIndex) {
      _direction = widget.selectedTopicIndex > oldWidget.selectedTopicIndex ? 1 : -1;
    }
  }

  void _selectTopic(int next) {
    if (widget.topics.isEmpty) return;
    final clamped = (next % widget.topics.length + widget.topics.length) % widget.topics.length;
    if (clamped != widget.selectedTopicIndex) {
      setState(() => _direction = clamped > widget.selectedTopicIndex ? 1 : -1);
    }
    AppHaptics.selection();
    widget.onTopicSelected(clamped);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.topics.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final safeTopic = widget.selectedTopicIndex.clamp(0, widget.topics.length - 1);
    final activeTopic = widget.topics[safeTopic];

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _selectTopic(safeTopic + 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _selectTopic(safeTopic - 1),
      },
      child: Focus(
        child: Container(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.sm),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.headerTitle != null || widget.onClose != null) ...[
                Row(
                  children: [
                    Icon(Icons.bolt_rounded, size: 17, color: scheme.primary),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          widget.headerTitle ?? '',
                          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    if (widget.onClose != null)
                      IconButton(
                        tooltip: widget.closeTooltip ?? MaterialLocalizations.of(context).closeButtonTooltip,
                        constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
              ],
              _CapsuleTabsRail(
                topics: widget.topics,
                selectedIndex: safeTopic,
                pillDuration: context.motionDuration(_pillDuration),
                pillCurve: _lucianSpring,
                onSelect: _selectTopic,
              ),
              const SizedBox(height: AppSpacing.xs),
              _CascadingRowsPanel(
                key: ValueKey<int>(safeTopic),
                rows: widget.rows,
                topic: activeTopic,
                direction: _direction,
                duration: context.motionDuration(_rowCascadeDuration),
                springCurve: _lucianSpring,
                onRowTap: (idx) {
                  AppHaptics.selection();
                  widget.onRowSelected(idx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapsuleTabsRail extends StatelessWidget {
  const _CapsuleTabsRail({
    required this.topics,
    required this.selectedIndex,
    required this.pillDuration,
    required this.pillCurve,
    required this.onSelect,
  });

  final List<LucianPillShelfTopic> topics;
  final int selectedIndex;
  final Duration pillDuration;
  final Curve pillCurve;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = constraints.maxWidth / topics.length;
        final scrollMode = textScale >= 1.25 || slotWidth < 80;
        if (scrollMode) {
          return DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: AppRadius.buttonRadius,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxs),
              child: Wrap(
                spacing: AppSpacing.xxs,
                runSpacing: AppSpacing.xxs,
                children: [
                  for (var i = 0; i < topics.length; i++)
                    _ScrollableCapsuleTab(
                      topic: topics[i],
                      selected: i == selectedIndex,
                      isDark: isDark,
                      onTap: () => onSelect(i),
                    ),
                ],
              ),
            ),
          );
        }

        return DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: AppRadius.chip,
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxs),
            child: LayoutBuilder(
              builder: (context, inner) {
                final pillWidth = inner.maxWidth / topics.length;
                final pillLeft = pillWidth * selectedIndex;
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedPositioned(
                      duration: pillDuration,
                      curve: pillCurve,
                      left: pillLeft,
                      top: 0,
                      bottom: 0,
                      width: pillWidth,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: AppRadius.chip,
                          boxShadow: [
                            BoxShadow(
                              color: AppPalette.ink.withValues(alpha: isDark ? 0.38 : 0.16),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < topics.length; i++)
                          Expanded(
                            child: _EqualCapsuleTab(
                              topic: topics[i],
                              selected: i == selectedIndex,
                              onTap: () => onSelect(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _EqualCapsuleTab extends StatelessWidget {
  const _EqualCapsuleTab({required this.topic, required this.selected, required this.onTap});

  final LucianPillShelfTopic topic;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: topic.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: topic.topicKey,
          borderRadius: AppRadius.chip,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Text(
                  topic.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollableCapsuleTab extends StatelessWidget {
  const _ScrollableCapsuleTab({required this.topic, required this.selected, required this.isDark, required this.onTap});

  final LucianPillShelfTopic topic;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: topic.label,
      child: AnimatedContainer(
        duration: context.motionDuration(AppDurations.navigation),
        curve: AppCurves.effectsStandard,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: AppRadius.chip,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppPalette.ink.withValues(alpha: isDark ? 0.34 : 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: topic.topicKey,
            borderRadius: AppRadius.chip,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(topic.icon, size: 15, color: fg),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        topic.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: fg,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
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

class _CascadingRowsPanel extends StatefulWidget {
  const _CascadingRowsPanel({
    super.key,
    required this.rows,
    required this.topic,
    required this.direction,
    required this.duration,
    required this.springCurve,
    required this.onRowTap,
  });

  final List<LucianPillShelfRow> rows;
  final LucianPillShelfTopic topic;
  final int direction;
  final Duration duration;
  final Curve springCurve;
  final ValueChanged<int> onRowTap;

  @override
  State<_CascadingRowsPanel> createState() => _CascadingRowsPanelState();
}

class _CascadingRowsPanelState extends State<_CascadingRowsPanel> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.duration == Duration.zero) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = widget.rows.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xs),
          _buildStaggeredRow(context, index: i, total: count, theme: theme, scheme: scheme),
        ],
      ],
    );
  }

  Widget _buildStaggeredRow(
    BuildContext context, {
    required int index,
    required int total,
    required ThemeData theme,
    required ColorScheme scheme,
  }) {
    final row = widget.rows[index];
    final start = total <= 1 ? 0.0 : (index * 0.11).clamp(0.0, 0.45);
    final slideAnim = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1.0, curve: widget.springCurve),
    );
    final fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, (start + 0.55).clamp(0.0, 1.0), curve: AppCurves.effectsStandard),
    );

    final tile = HnSpringScale(
      pressedScale: 0.98,
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: row.rowKey,
          onTap: () => widget.onRowTap(index),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.topic.accentContainerColor,
                          widget.topic.accentContainerColor.withValues(alpha: 0.68),
                        ],
                      ),
                    ),
                    child: Icon(widget.topic.icon, size: 18, color: widget.topic.accentColor),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(row.title, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface)),
                        if (row.subtitle != null && row.subtitle!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            row.subtitle!,
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.topic.accentContainerColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.north_west_rounded, size: 14, color: widget.topic.accentColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.duration == Duration.zero) return tile;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dx = (1.0 - slideAnim.value) * widget.direction * 26.0;
        return Opacity(
          opacity: fadeAnim.value.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(dx, 0), child: child),
        );
      },
      child: tile,
    );
  }
}
