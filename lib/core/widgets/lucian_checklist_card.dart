// Lucian UX/UI Prompt #014 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#014
// Lucian UX/UI Prompt #093 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#093

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_card.dart';
import 'app_readable_text.dart';
import 'lucian_celebration_burst.dart';

/// Một đầu việc trong thẻ [LucianChecklistCard] (#014).
class LucianChecklistItem {
  const LucianChecklistItem({
    required this.id,
    required this.title,
    this.subtitle,
    required this.completed,
    this.tag,
    this.tagColor,
    this.onTap,
  });

  final String id;
  final String title;
  final String? subtitle;
  final bool completed;
  final String? tag;
  final Color? tagColor;
  final VoidCallback? onTap;
}

/// Thẻ danh sách công việc có vòng tiến độ & hiệu ứng gạch ngang chuẩn **Lucian #014**:
/// vòng tròn góc phải tự lấp đầy (`700ms spring`) và bật dấu tích xanh khi hoàn tất toàn bộ;
/// mỗi dòng hoàn thành tô tròn, vẽ nét tích và trượt đường gạch ngang từ trái sang phải.
class LucianChecklistCard extends StatelessWidget {
  const LucianChecklistCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.allDoneSubtitle,
    required this.items,
    this.onToggle,
  });

  final String title;
  final String subtitle;
  final String? allDoneSubtitle;
  final List<LucianChecklistItem> items;
  final ValueChanged<LucianChecklistItem>? onToggle;

  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final total = items.length;
    final doneCount = items.where((i) => i.completed).length;
    final progress = total == 0 ? 0.0 : doneCount / total;
    final allDone = total > 0 && doneCount == total;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
                      ),
                    ),
                    const SizedBox(height: 3),
                    AnimatedSwitcher(
                      duration: reducedMotion ? Duration.zero : AppDurations.emphasis,
                      switchInCurve: _spring,
                      switchOutCurve: _ease,
                      child: Align(
                        key: ValueKey(allDone),
                        alignment: Alignment.centerLeft,
                        child: AppReadableText(
                          allDone
                              ? (allDoneSubtitle ??
                                    Localizations.of<AppLocalizations>(
                                      context,
                                      AppLocalizations,
                                    )?.commonChecklistAllDone ??
                                    PureL10n.pCoreChecklistAllDone())
                              : subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: allDone ? context.semantic.success : scheme.onSurfaceVariant,
                            fontWeight: allDone ? FontWeight.w700 : FontWeight.w500,
                          ),
                          preferSingleLine: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _ProgressRing(
                progress: progress,
                doneCount: doneCount,
                total: total,
                allDone: allDone,
                reducedMotion: reducedMotion,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final item in items)
            _ChecklistRow(
              item: item,
              reducedMotion: reducedMotion,
              onPressed: (item.onTap == null && onToggle == null)
                  ? null
                  : () {
                      AppHaptics.selection();
                      (item.onTap ?? () => onToggle?.call(item))();
                    },
            ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.progress,
    required this.doneCount,
    required this.total,
    required this.allDone,
    required this.reducedMotion,
  });

  final double progress;
  final int doneCount;
  final int total;
  final bool allDone;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final success = context.semantic.success;
    final track = scheme.surfaceContainerHighest;

    return Semantics(
      label:
          Localizations.of<AppLocalizations>(
            context,
            AppLocalizations,
          )?.commonChecklistProgressSemantic(doneCount, total) ??
          PureL10n.pCoreChecklistProgress(doneCount, total),
      child: SizedBox.square(
        dimension: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            RepaintBoundary(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: progress.clamp(0.0, 1.0)),
                duration: reducedMotion ? Duration.zero : AppDurations.success,
                curve: LucianChecklistCard._spring,
                builder: (_, val, _) => CustomPaint(
                  size: const Size.square(48),
                  painter: LucianProgressRingPainter(
                    progress: val,
                    trackColor: track,
                    fillColor: allDone ? success : scheme.primary,
                  ),
                ),
              ),
            ),
            AnimatedScale(
              scale: allDone ? 0.4 : 1.0,
              duration: reducedMotion ? Duration.zero : AppDurations.spring,
              curve: LucianChecklistCard._spring,
              child: AnimatedOpacity(
                opacity: allDone ? 0.0 : 1.0,
                duration: reducedMotion ? Duration.zero : AppDurations.sheet,
                child: Text(
                  '$doneCount/$total',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ),
            LucianCelebrationBurst(
              active: allDone,
              radius: 30,
              celebrationRing: true,
              child: AnimatedScale(
                scale: allDone ? 1.0 : 0.0,
                duration: reducedMotion ? Duration.zero : AppDurations.morph,
                curve: LucianChecklistCard._spring,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: success, shape: BoxShape.circle),
                  child: Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: ThemeData.estimateBrightnessForColor(success) == Brightness.light
                        ? AppPalette.darkBackground
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.item, required this.reducedMotion, required this.onPressed});

  final LucianChecklistItem item;
  final bool reducedMotion;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tagColor = item.tagColor ?? scheme.primary;
    final done = item.completed;
    final dur = reducedMotion ? Duration.zero : AppDurations.emphasis;

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.tactile.outlineSubtle.withValues(alpha: 0.75))),
      ),
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          checked: done,
          button: onPressed != null,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                child: Row(
                  children: [
                    LucianCelebrationBurst(
                      active: done,
                      radius: 20,
                      child: AnimatedContainer(
                        duration: dur,
                        curve: LucianChecklistCard._spring,
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: done ? scheme.primary : Colors.transparent,
                          border: done ? null : Border.all(color: scheme.outline, width: 2),
                        ),
                        child: AnimatedScale(
                          scale: done ? 1.0 : 0.0,
                          duration: dur,
                          curve: LucianChecklistCard._spring,
                          child: Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: dur,
                            style: (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
                              fontWeight: FontWeight.w700,
                              color: done ? scheme.onSurfaceVariant : scheme.onSurface,
                              decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
                            ),
                            child: AppReadableText(item.title, preferSingleLine: true),
                          ),
                          if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            AppReadableText(
                              item.subtitle!,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                              preferSingleLine: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (item.tag != null && item.tag!.isNotEmpty) ...[
                      const SizedBox(width: AppSpacing.xs),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 116),
                        child: AnimatedOpacity(
                          opacity: done ? 0.45 : 1.0,
                          duration: dur,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: AppSpacing.xxs),
                            decoration: BoxDecoration(
                              color: tagColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: AppReadableText(
                              item.tag!,
                              style: theme.textTheme.labelSmall?.copyWith(color: tagColor, fontWeight: FontWeight.w800),
                              preferSingleLine: true,
                              minSingleLineScale: 0.88,
                            ),
                          ),
                        ),
                      ),
                    ],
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
