import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_daily_bloc.dart';

/// Mở bottom sheet tra cứu sổ dị ứng toàn trường theo lớp (`CH05`).
///
/// Chỉ hiển thị dữ liệu tối thiểu cần thiết cho nhà bếp: tên học sinh, lớp,
/// dị nguyên, mức độ đã Việt hóa, chỉ dẫn cần thiết và ghi chú bệnh lý.
Future<void> showChefAllergyDirectorySheet(
  BuildContext context, {
  required ChefDailyState state,
  VoidCallback? onRetryAllergies,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ChefAllergyDirectoryBody(state: state, onRetryAllergies: onRetryAllergies),
  );
}

class _ChefAllergyDirectoryBody extends StatefulWidget {
  const _ChefAllergyDirectoryBody({required this.state, this.onRetryAllergies});

  final ChefDailyState state;
  final VoidCallback? onRetryAllergies;

  @override
  State<_ChefAllergyDirectoryBody> createState() => _ChefAllergyDirectoryBodyState();
}

class _ChefAllergyDirectoryBodyState extends State<_ChefAllergyDirectoryBody> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedClassId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_AllergyDirectoryEntry> _allEntries() {
    final entries = <_AllergyDirectoryEntry>[];
    final planById = {
      for (final c in widget.state.servingPlan?.classBreakdown ?? const <ClassroomServingPlan>[]) c.classroomId: c,
    };
    for (final entry in widget.state.allergyByClass.entries) {
      final summary = entry.value;
      final plan = planById[entry.key];
      final presentSet = plan?.presentStudentIds.toSet() ?? const <String>{};
      final className = summary.classroomName.isNotEmpty ? summary.classroomName : (plan?.className ?? entry.key);
      for (final alert in summary.alerts) {
        entries.add(
          _AllergyDirectoryEntry(
            classroomId: entry.key,
            classroomName: className,
            alert: alert,
            isPresentToday: presentSet.isNotEmpty && presentSet.contains(alert.studentId),
          ),
        );
      }
    }
    return entries;
  }

  List<_AllergyDirectoryEntry> _filter(List<_AllergyDirectoryEntry> all) {
    final q = _query.trim().toLowerCase();
    return all
        .where((e) {
          if (_selectedClassId != null && e.classroomId != _selectedClassId) return false;
          if (q.isEmpty) return true;
          if (e.classroomName.toLowerCase().contains(q)) return true;
          if (e.alert.studentName.toLowerCase().contains(q)) return true;
          if (e.alert.medicalNote.toLowerCase().contains(q)) return true;
          for (final a in e.alert.allergies) {
            if (a.allergen.toLowerCase().contains(q) ||
                KitchenAllergenCatalog.label(a.allergen).toLowerCase().contains(q) ||
                a.note.toLowerCase().contains(q)) {
              return true;
            }
          }
          return false;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = widget.state;
    final classes = state.servingPlan?.classBreakdown ?? const <ClassroomServingPlan>[];
    final allEntries = _allEntries();
    final filtered = _filter(allEntries);
    final hasFilter = _query.trim().isNotEmpty || _selectedClassId != null;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.kitchAllergyDirTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.kitchAllergyDirSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSearchBar(
                  controller: _searchCtrl,
                  hint: l10n.kitchAllergyDirSearchHint,
                  onChanged: (v) => setState(() => _query = v),
                ),
                if (classes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        AppFilterChip(
                          label: l10n.kitchFilterAllCount(allEntries.length),
                          selected: _selectedClassId == null,
                          onSelected: (_) => setState(() => _selectedClassId = null),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        for (final cls in classes) ...[
                          AppFilterChip(
                            label: state.isAllergyLoadFailedFor(cls.classroomId)
                                ? '${cls.className} (!)'
                                : cls.className,
                            selected: _selectedClassId == cls.classroomId,
                            onSelected: (_) => setState(() => _selectedClassId = cls.classroomId),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Flexible(
            child: _buildDirectoryList(context, state: state, filtered: filtered, hasFilter: hasFilter),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectoryList(
    BuildContext context, {
    required ChefDailyState state,
    required List<_AllergyDirectoryEntry> filtered,
    required bool hasFilter,
  }) {
    final l10n = context.l10n;
    final alertBanner = state.allergyLoadFailed
        ? LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.error_outline_rounded,
            title: l10n.kitchAllergyDirPartialTitle(state.failedAllergyClassroomNames.length),
            message: l10n.kitchAllergyFailMessage(
              state.failedAllergyClassroomNames.length,
              state.failedAllergyClassroomNames.join(', '),
            ),
            action: widget.onRetryAllergies == null
                ? null
                : AppButton(
                    label: l10n.kitchRetry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onRetryAllergies!();
                    },
                  ),
          )
        : null;

    if (filtered.isEmpty) {
      return SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (alertBanner != null) ...[alertBanner, const SizedBox(height: AppSpacing.sm)],
            if (hasFilter)
              AppFilterEmptyState(
                title: l10n.kitchAllergyDirEmptyFilterTitle,
                message: l10n.kitchAllergyDirEmptyFilterMsg,
                clearLabel: l10n.kitchClearFilter,
                onClearFilter: () {
                  _searchCtrl.clear();
                  setState(() {
                    _query = '';
                    _selectedClassId = null;
                  });
                },
              )
            else if (!state.allergyLoadFailed)
              AppEmptyState(
                title: l10n.kitchAllergyDirEmptyTitle,
                message: l10n.kitchAllergyDirEmptyMsg,
                icon: Icons.verified_outlined,
              ),
          ],
        ),
      );
    }

    final hasBanner = alertBanner != null;
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
      itemCount: filtered.length + (hasBanner ? 1 : 0),
      separatorBuilder: (_, index) => SizedBox(height: hasBanner && index == 0 ? AppSpacing.sm : AppSpacing.xs),
      itemBuilder: (_, index) {
        if (hasBanner && index == 0) return alertBanner;
        return _AllergyDirectoryCard(entry: filtered[hasBanner ? index - 1 : index]);
      },
    );
  }
}

class _AllergyDirectoryEntry {
  const _AllergyDirectoryEntry({
    required this.classroomId,
    required this.classroomName,
    required this.alert,
    required this.isPresentToday,
  });

  final String classroomId;
  final String classroomName;
  final KitchenDietaryAlert alert;
  final bool isPresentToday;
}

class _AllergyDirectoryCard extends StatelessWidget {
  const _AllergyDirectoryCard({required this.entry});

  final _AllergyDirectoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final alert = entry.alert;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(alert.studentName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              entry.classroomName,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: entry.isPresentToday
                ? AppStatusChip(label: l10n.kitchPresentTodayBadge, tone: StatusTone.danger, dense: true)
                : AppStatusChip(label: l10n.kitchClassRecordBadge, tone: StatusTone.neutral, dense: true),
          ),
          if (alert.allergies.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final a in alert.allergies)
                  AppStatusChip(
                    label: '${KitchenAllergenCatalog.label(a.allergen)} · ${a.severityLabel}',
                    tone: a.isHighDanger ? StatusTone.danger : StatusTone.warning,
                    icon: Icons.no_meals_rounded,
                    dense: true,
                  ),
              ],
            ),
            for (final a in alert.allergies.where((x) => x.note.trim().isNotEmpty))
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.kitchAllergyInstruction(KitchenAllergenCatalog.label(a.allergen), a.note),
                  style: theme.textTheme.bodySmall?.copyWith(color: sem.danger, fontWeight: FontWeight.w600),
                ),
              ),
          ],
          if (alert.medicalNote.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.kitchMedicalNoteLine(alert.medicalNote),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
            ),
          ],
        ],
      ),
    );
  }
}
