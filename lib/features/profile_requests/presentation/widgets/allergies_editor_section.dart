import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/profile_change_request.dart';

/// Mục chỉnh sửa danh sách dị ứng có cấu trúc kèm mức độ (`mild` | `moderate` | `severe`).
///
/// SAFETY: Cho phép xem và giữ nguyên hoặc điều chỉnh mức độ nghiêm trọng của từng
/// dị nguyên thay vì ép tất cả về `moderate` như ô văn bản thuần.
class AllergiesEditorSection extends StatefulWidget {
  const AllergiesEditorSection({
    super.key,
    required this.items,
    required this.pendingController,
    required this.enabled,
    required this.onChanged,
    this.baselineItems = const [],
    this.pendingSeverity = 'moderate',
    this.onPendingSeverityChanged,
  });

  final List<StudentAllergyItem> items;
  final TextEditingController pendingController;
  final bool enabled;
  final ValueChanged<List<StudentAllergyItem>> onChanged;
  final List<StudentAllergyItem> baselineItems;
  final String pendingSeverity;
  final ValueChanged<String>? onPendingSeverityChanged;

  @override
  State<AllergiesEditorSection> createState() => _AllergiesEditorSectionState();
}

class _AllergiesEditorSectionState extends State<AllergiesEditorSection> {
  late String _newSeverity = normalizeAllergySeverity(widget.pendingSeverity);

  @override
  void didUpdateWidget(covariant AllergiesEditorSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = normalizeAllergySeverity(widget.pendingSeverity);
    if (oldWidget.pendingSeverity != widget.pendingSeverity && incoming != _newSeverity) {
      _newSeverity = incoming;
    }
  }

  void _addPending() {
    final raw = widget.pendingController.text.trim();
    if (raw.isEmpty) return;
    final merged = mergeAllergyInputs(
      current: widget.items,
      pendingRaw: raw,
      defaultSeverity: _newSeverity,
      baselineItems: widget.baselineItems,
    );
    widget.pendingController.clear();
    widget.onChanged(merged);
  }

  void _updateSeverity(int index, String severity) {
    final updated = List<StudentAllergyItem>.from(widget.items);
    final current = updated[index];
    updated[index] = StudentAllergyItem(allergen: current.allergen, severity: severity, note: current.note);
    widget.onChanged(updated);
  }

  void _removeAt(int index) {
    final updated = List<StudentAllergyItem>.from(widget.items)..removeAt(index);
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              PreschoolEnums.allergenLabel(
                                widget.items[i].allergen,
                                Localizations.localeOf(context).languageCode,
                              ),
                              style: theme.textTheme.titleSmall,
                            ),
                            if (widget.items[i].note.isNotEmpty)
                              Text(
                                widget.items[i].note,
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.commonClose,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: widget.enabled ? () => _removeAt(i) : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  _SeverityChips(
                    selected: normalizeAllergySeverity(widget.items[i].severity),
                    enabled: widget.enabled,
                    onSelected: (severity) => _updateSeverity(i, severity),
                  ),
                ],
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.profileReqAllergies,
                hint: l10n.profileReqAllergiesHint,
                controller: widget.pendingController,
                enabled: widget.enabled,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addPending(),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: IconButton.filledTonal(
                tooltip: l10n.profileReqAllergies,
                icon: const Icon(Icons.add_rounded),
                onPressed: widget.enabled ? _addPending : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        _SeverityChips(
          selected: _newSeverity,
          enabled: widget.enabled,
          onSelected: (severity) {
            setState(() => _newSeverity = severity);
            widget.onPendingSeverityChanged?.call(severity);
          },
        ),
      ],
    );
  }
}

class _SeverityChips extends StatelessWidget {
  const _SeverityChips({required this.selected, required this.enabled, required this.onSelected});

  final String selected;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <(String, String)>[
      ('mild', l10n.nutritionSeverityMild),
      ('moderate', l10n.nutritionSeverityModerate),
      ('severe', l10n.nutritionSeveritySevere),
      ('anaphylaxis', l10n.nutritionSeverityAnaphylaxis),
    ];
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: [
        for (final (value, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: selected == value,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onSelected: enabled ? (_) => onSelected(value) : null,
          ),
      ],
    );
  }
}
