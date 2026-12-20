import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_progress.dart';
import '../bloc/class_selector_bloc.dart';

/// Nút chọn lớp phẳng viền 2dp cho giáo viên phụ trách nhiều lớp. Dùng chung cho mọi màn giáo viên.
class ClassSwitcher extends StatelessWidget {
  const ClassSwitcher({super.key, this.maxWidth = 184, this.onBeforeSwitch});

  /// Giới hạn chiều rộng tối đa khi đặt trong `AppBar.actions` tránh tràn ở 320dp/200% font.
  final double? maxWidth;

  /// Cổng xác nhận tùy chọn trước khi mở danh sách đổi lớp (ví dụ khi đang có nháp chưa lưu).
  final Future<bool> Function(BuildContext context)? onBeforeSwitch;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.classrooms != b.classrooms,
      builder: (context, state) {
        final selected = state.selected;
        if (selected == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final tactile = context.tactile;
        final label = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_rounded, size: AppSizes.iconSm, color: theme.colorScheme.onPrimaryContainer),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: AppReadableText(
                selected.name,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                singleLineOnly: true,
              ),
            ),
            if (state.hasMultiple) ...[
              const SizedBox(width: AppSpacing.xxs),
              Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
            ],
          ],
        );
        final isDark = theme.brightness == Brightness.dark;
        final pill = Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle,
            borderRadius: AppRadius.chip,
            border: Border.all(color: tactile.outlineSubtle, width: 1.5),
          ),
          child: label,
        );
        final screenWidth = MediaQuery.sizeOf(context).width;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final adaptiveCap = screenWidth * (textScale >= 1.35 ? 0.36 : 0.44);
        // Khi có hàng riêng, tên lớp được phép xuống dòng theo toàn bộ bề rộng.
        final effectiveMaxWidth = maxWidth == null ? screenWidth : math.min(maxWidth!, adaptiveCap);
        final constrained = Center(
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: AppSizes.minTouch, maxWidth: effectiveMaxWidth),
              child: Center(widthFactor: 1, child: pill),
            ),
          ),
        );
        if (!state.hasMultiple) return constrained;
        return Semantics(
          button: true,
          label: context.l10n.classroomsSwitchClass,
          child: InkWell(
            borderRadius: AppRadius.chip,
            onTap: () async {
              final gate = onBeforeSwitch;
              if (gate != null) {
                final allowed = await gate(context);
                if (!allowed || !context.mounted) return;
              }
              await showClassPicker(context);
            },
            child: constrained,
          ),
        );
      },
    );
  }
}

/// Bottom sheet chọn lớp chuẩn Green & Sunshine dùng [HnSelectionCard] (hỗ trợ cuộn khi danh sách dài hoặc font 200%).
Future<void> showClassPicker(BuildContext context) {
  final bloc = context.read<ClassSelectorBloc>();
  return showAppBottomSheet<void>(
    context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.classroomsSwitchClass, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final c in bloc.state.classrooms)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: HnSelectionCard(
                          title: c.name,
                          subtitle: context.l10n.classroomsStudentCount(c.studentCount),
                          leading: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Theme.of(sheetContext).colorScheme.primaryContainer,
                              borderRadius: AppRadius.input,
                            ),
                            child: Icon(
                              Icons.groups_rounded,
                              color: Theme.of(sheetContext).colorScheme.onPrimaryContainer,
                            ),
                          ),
                          selected: c.id == bloc.state.selectedId,
                          onTap: () {
                            bloc.add(ClassSelected(c.id));
                            Navigator.of(sheetContext).pop();
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
