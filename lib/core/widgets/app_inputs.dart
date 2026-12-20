import 'dart:ui' show SemanticsInputType;

import 'package:flutter/material.dart';

import '../formatting/formatters.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_readable_text.dart';

/// Thanh tìm kiếm phẳng chuẩn Green & Sunshine (`tokens.json` v7.1.0: `searchMinHeight: 48`, `radius: 12`, `border: 2`).
///
/// NOTE: Dùng trực tiếp [TextField] với `OutlineInputBorder` + `TextAlignVertical.center` thay vì
/// `SearchBar` mặc định của Material (vốn ép `isDense: true` khiến semantics rect < 48dp trên Android/iOS).
/// Đảm bảo vùng chạm trường tìm kiếm >= 48dp, chữ/placeholder/biểu tượng căn giữa dọc tuyệt đối ở mọi mức phóng chữ.
class AppSearchBar extends StatefulWidget {
  const AppSearchBar({super.key, required this.onChanged, this.hint, this.controller, this.autofocus = false});

  final ValueChanged<String> onChanged;
  final String? hint;
  final TextEditingController? controller;
  final bool autofocus;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  TextEditingController? _ownedController;

  TextEditingController get _effectiveController => widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == null && widget.controller != null) {
      _ownedController?.dispose();
      _ownedController = null;
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final fill = isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
    final focusRing = isDark ? AppPalette.darkFocusRing : AppPalette.focusRing;
    final ctrl = _effectiveController;
    final baseTextStyle = theme.textTheme.bodyLarge?.copyWith(height: 1.25);
    final enabledBorder = OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: BorderSide(color: tactile.outlineInteractive, width: AppSizes.borderWidth),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: BorderSide(color: focusRing, width: AppSizes.borderWidth),
    );

    return Semantics(
      inputType: SemanticsInputType.search,
      child: TextField(
        controller: ctrl,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        style: baseTextStyle?.copyWith(color: theme.colorScheme.onSurface),
        decoration: InputDecoration(
          hintText: widget.hint ?? context.l10n.commonSearch,
          hintStyle: baseTextStyle?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          filled: true,
          fillColor: fill,
          isDense: false,
          constraints: const BoxConstraints(minHeight: AppSizes.searchMinHeight),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
          prefixIcon: ExcludeSemantics(
            child: Icon(Icons.search_rounded, size: 22, color: theme.colorScheme.onSurfaceVariant),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
          suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: ctrl,
            builder: (ctx, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: MaterialLocalizations.of(ctx).deleteButtonTooltip,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                onPressed: () {
                  ctrl.clear();
                  widget.onChanged('');
                },
                icon: Icon(Icons.close_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
              );
            },
          ),
          border: enabledBorder,
          enabledBorder: enabledBorder,
          focusedBorder: focusedBorder,
        ),
      ),
    );
  }
}

/// Chọn ngày bằng date picker Material.
Future<DateTime?> pickAppDate(BuildContext context, {required DateTime initial, DateTime? first, DateTime? last}) {
  final rawFirst = first ?? DateTime(initial.year - 1);
  final rawLast = last ?? DateTime(initial.year + 1, 12, 31);
  final effectiveFirst = rawLast.isBefore(rawFirst) ? rawLast : rawFirst;
  final effectiveLast = rawLast.isBefore(rawFirst) ? rawFirst : rawLast;
  final clampedInitial = initial.isBefore(effectiveFirst)
      ? effectiveFirst
      : (initial.isAfter(effectiveLast) ? effectiveLast : initial);
  return showDatePicker(
    context: context,
    initialDate: clampedInitial,
    firstDate: effectiveFirst,
    lastDate: effectiveLast,
  );
}

/// Bộ chọn ngày phẳng chuẩn Green & Sunshine (Spec §6: viền 2dp, hit 48×48 từng nút).
class AppDateSelector extends StatelessWidget {
  const AppDateSelector({super.key, required this.date, required this.onChanged, this.first, this.last});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tactile = context.tactile;
    final locale = Localizations.localeOf(context).languageCode;
    final base = DateTime(date.year, date.month, date.day);
    final prev = DateTime(base.year, base.month, base.day - 1);
    final next = DateTime(base.year, base.month, base.day + 1);
    final firstDay = first == null ? null : DateTime(first!.year, first!.month, first!.day);
    final lastDay = last == null ? null : DateTime(last!.year, last!.month, last!.day);
    final canPrev = firstDay == null || !prev.isBefore(firstDay);
    final canNext = lastDay == null || !next.isAfter(lastDay);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.row,
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
      ),
      child: Row(
        children: [
          IconButton(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            color: theme.colorScheme.onSurfaceVariant,
            onPressed: canPrev ? () => onChanged(prev) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: TextButton.icon(
              style: TextButton.styleFrom(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: () async {
                final picked = await pickAppDate(context, initial: date, first: first, last: last);
                if (picked != null) onChanged(picked);
              },
              icon: const Icon(Icons.calendar_today_rounded, size: AppSizes.iconSm),
              label: AppReadableText(
                Formatters.weekdayDate(date, locale),
                textAlign: TextAlign.center,
                preferSingleLine: true,
                minSingleLineScale: 0.88,
              ),
            ),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            color: theme.colorScheme.onSurfaceVariant,
            onPressed: canNext ? () => onChanged(next) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}
