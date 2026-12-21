import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/lucian_sliding_frame_picker.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/care_entities.dart';
import 'care_content_card.dart';

/// Mở bottom sheet gợi ý nhanh nhận xét Sổ chăm sóc thiết kế chuẩn Mobile bằng
/// **Lucian #015 (Plan radio cards — khung sáng trượt dọc & chấm chọn nảy lò xo)**.
Future<String?> showCareQuickPresetSheet(BuildContext context, {required CareField field}) {
  return showAppBottomSheet<String>(context, builder: (_) => _CareQuickPresetSheet(field: field));
}

class _CareQuickPresetSheet extends StatelessWidget {
  const _CareQuickPresetSheet({required this.field});

  final CareField field;

  List<String> _presets(AppLocalizations l10n) => switch (field) {
    CareField.activities => [l10n.dailyCarePresetActivities1, l10n.dailyCarePresetActivities2],
    CareField.meals => [l10n.dailyCarePresetMeals1, l10n.dailyCarePresetMeals2],
    CareField.sleep => [l10n.dailyCarePresetSleep1, l10n.dailyCarePresetSleep2],
    CareField.health => [l10n.dailyCarePresetHealth1, l10n.dailyCarePresetHealth2],
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (icon, label) = careFieldMeta(l10n, field);
    final tone = careFieldActivityTone(context, field);
    final items = _presets(l10n);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: tone.container, borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, size: 19, color: tone.foreground),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    '${l10n.dailyCareQuickPresetTitle} · $label',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            LucianSlidingFramePicker(
              options: [
                for (var i = 0; i < items.length; i++)
                  LucianFrameOption(
                    optionKey: ValueKey<String>('care.preset.${field.name}.$i'),
                    title: items[i],
                    icon: icon,
                    accentColor: tone.foreground,
                    accentContainerColor: tone.container,
                  ),
              ],
              onSelected: (idx) => Navigator.of(context).pop(items[idx]),
            ),
          ],
        ),
      ),
    );
  }
}
