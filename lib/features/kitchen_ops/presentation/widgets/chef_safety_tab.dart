import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_food_sample_sheets.dart';
import 'chef_kitchen_history_sheet.dart';
import 'chef_safety_step_sheet.dart';

/// Nhánh 1 của Tab 3: Kiểm thực 3 bước (**Lucian #014**), cảnh báo khóa 24h (**Lucian #072**) & Sổ lưu mẫu.
class ChefSafetyTab extends StatelessWidget {
  const ChefSafetyTab({super.key, required this.state, this.isKitchenHelper = false, this.now});

  final ChefSafetyInventoryState state;
  final bool isKitchenHelper;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final theme = Theme.of(context);
    final sem = context.semantic;
    final clockNow = now ?? DateTime.now();
    final todayKey = SchoolTime.todayKey(clockNow);
    final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? SchoolTime.now(clockNow);
    final isToday = state.dateKey == todayKey;
    final safetyDay = state.safetyDay;
    final busy = state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite;

    final readyMeals = KitchenMealSlot.values.where((slot) => safetyDay?.inspectionFor(slot)?.stage == 'ready').length;
    final lockedSamples = state.foodSamples.where((s) => s.isActiveForAction && !s.canDisposeNormal(clockNow)).length;
    final locale = Localizations.maybeLocaleOf(context)?.languageCode;
    final hasNoPublishedMenu = safetyDay != null && safetyDay.expectedByMeal.values.every((dishes) => dishes.isEmpty);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDateSelector(
            date: selectedDate,
            onChanged: (d) => bloc.add(ChefSafetyInventoryLoaded(dateKey: SchoolTime.dateKey(d))),
          ),
          const SizedBox(height: AppSpacing.sm),
          HnStatStrip(
            items: [
              HnStatItem(
                label: l10n.kitchStat3StepPassed,
                value: '$readyMeals/${KitchenMealSlot.values.length}',
                accentColor: sem.success,
              ),
              HnStatItem(label: l10n.kitchStatSamples, value: '${state.foodSamples.length}', accentColor: sem.info),
              HnStatItem(
                label: l10n.kitchStatLocked24h,
                value: '$lockedSamples',
                accentColor: lockedSamples > 0 ? sem.warning : theme.colorScheme.onSurface,
              ),
            ],
          ),
          if (state.hasPartialLoadErrors) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: l10n.kitchPartialSafetyTitle,
              message: l10n.kitchPartialLoadListMsg(state.partialLoadErrors.join(', ')),
              action: AppButton(
                label: l10n.kitchRetry,
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: () => bloc.add(const ChefSafetyInventoryRefreshed()),
              ),
            ),
          ],
          if (hasNoPublishedMenu) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              title: PureL10n.pKitchNoPublishedMenuTitle(locale),
              message: PureL10n.pKitchNoPublishedMenuHint(locale),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.kitchKitchenHistoryFullBtn,
            icon: Icons.history_rounded,
            variant: AppButtonVariant.outlined,
            onPressed: () => showChefKitchenHistorySheet(
              context,
              initialTab: KitchenHistoryTab.inspections,
              initialDateKey: state.dateKey,
            ),
          ),
          if ((safetyDay?.missingMenus ?? 0) > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: l10n.kitchMissingPublishedMenuTitle,
              message: l10n.kitchMissingPublishedMenuMsg(safetyDay!.missingMenus),
            ),
          ],
          if (lockedSamples > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              icon: Icons.lock_clock_rounded,
              title: l10n.kitchSampleLock24hTitle,
              message: l10n.kitchSampleLock24hMsg(lockedSamples),
            ),
          ],
          AppSectionHeader(title: l10n.kitchSafety3StepHeader),
          for (final slot in KitchenMealSlot.values) ...[
            _MealInspectionCard(
              slot: slot,
              inspection: safetyDay?.inspectionFor(slot),
              expectedDishes: safetyDay?.expectedDishesFor(slot) ?? const [],
              allergyConflicts: safetyDay?.allergyConflictsFor(slot) ?? 0,
              isToday: isToday,
              busy: busy,
              readOnly: isKitchenHelper,
              onTapStep: (step) => showChefSafetyStepSheet(
                context,
                bloc: bloc,
                mealType: slot,
                step: step,
                existing: safetyDay?.inspectionFor(slot),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppSectionHeader(
            title: l10n.kitchSampleLogHeader(state.foodSamples.length),
            actionLabel: isToday && !isKitchenHelper ? l10n.kitchAddSampleAction : null,
            onAction: isToday && !busy && !isKitchenHelper
                ? () => showCreateFoodSampleSheet(context, bloc: bloc, safetyDay: safetyDay, now: clockNow)
                : null,
          ),
          if (state.foodSamples.isEmpty)
            AppCard(
              child: Text(
                l10n.kitchNoFoodSamplesMsg,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            for (final sample in state.foodSamples) ...[
              _FoodSampleCard(
                sample: sample,
                now: clockNow,
                busy: busy,
                readOnly: isKitchenHelper,
                onDispose: () => showDisposeFoodSampleSheet(context, bloc: bloc, sample: sample, now: clockNow),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _MealInspectionCard extends StatelessWidget {
  const _MealInspectionCard({
    required this.slot,
    required this.inspection,
    required this.expectedDishes,
    required this.allergyConflicts,
    required this.isToday,
    required this.busy,
    this.readOnly = false,
    required this.onTapStep,
  });

  final KitchenMealSlot slot;
  final KitchenFoodInspection? inspection;
  final List<String> expectedDishes;
  final int allergyConflicts;
  final bool isToday;
  final bool busy;
  final bool readOnly;
  final ValueChanged<int> onTapStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final s1Done = inspection?.step1?.passed ?? false;
    final s2Done = inspection?.step2?.passed ?? false;
    final s3Done = inspection?.step3?.passed ?? false;

    bool canEdit(int step) =>
        !readOnly && !busy && isToday && (inspection == null ? step == 1 : inspection!.canEditStep(step));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianChecklistCard(
          title: slot.label,
          subtitle: expectedDishes.isEmpty ? l10n.kitchNoPublishedDishesSub : expectedDishes.join(' · '),
          allDoneSubtitle: l10n.kitchSafetyAll3Done,
          items: [
            LucianChecklistItem(
              id: '${slot.name}-1',
              title: s1Done ? l10n.kitchStep1DoneTitle : l10n.kitchStep1TodoTitle,
              subtitle: l10n.kitchStep1Sub,
              completed: s1Done,
              tag: s1Done ? l10n.kitchPass : (canEdit(1) ? l10n.kitchTagInspect : l10n.kitchTagLocked),
              tagColor: s1Done ? sem.success : sem.info,
              onTap: canEdit(1) ? () => onTapStep(1) : null,
            ),
            LucianChecklistItem(
              id: '${slot.name}-2',
              title: s2Done ? l10n.kitchStep2DoneTitle : l10n.kitchStep2TodoTitle,
              subtitle: l10n.kitchStep2Sub,
              completed: s2Done,
              tag: s2Done ? l10n.kitchPass : (canEdit(2) ? l10n.kitchTagInspect : l10n.kitchTagWaitS1),
              tagColor: s2Done ? sem.success : sem.warning,
              onTap: canEdit(2) ? () => onTapStep(2) : null,
            ),
            LucianChecklistItem(
              id: '${slot.name}-3',
              title: s3Done ? l10n.kitchStep3DoneTitle : l10n.kitchStep3TodoTitle,
              subtitle: l10n.kitchStep3Sub,
              completed: s3Done,
              tag: s3Done ? l10n.kitchPass : (canEdit(3) ? l10n.kitchTagInspect : l10n.kitchTagWaitS2),
              tagColor: s3Done ? sem.success : Theme.of(context).colorScheme.primary,
              onTap: canEdit(3) ? () => onTapStep(3) : null,
            ),
          ],
        ),
        if (allergyConflicts > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            title: l10n.kitchSafetyAllergyConflictTitle(allergyConflicts),
            message: l10n.kitchSafetyAllergyConflictMsg(slot.label.toLowerCase()),
          ),
        ],
      ],
    );
  }
}

class _FoodSampleCard extends StatelessWidget {
  const _FoodSampleCard({
    required this.sample,
    required this.now,
    required this.busy,
    this.readOnly = false,
    required this.onDispose,
  });

  final KitchenFoodSample sample;
  final DateTime now;
  final bool busy;
  final bool readOnly;
  final VoidCallback onDispose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final remaining = sample.remainingUntil24h(now);
    final canDisposeNormal = sample.canDisposeNormal(now);
    final statusTone = switch (sample.status) {
      'disposed_normal' => StatusTone.success,
      'investigating' => StatusTone.warning,
      'sent_to_lab' => StatusTone.danger,
      _ => canDisposeNormal ? StatusTone.info : StatusTone.primary,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(sample.dishName, style: theme.textTheme.titleMedium),
            subtitle: Text(
              '${sample.sampleCode} · ${KitchenMealSlot.labelFor(sample.mealType)} · '
              '${sample.sampleWeightGram.round()}${sample.sampleUnit} · '
              '${sample.storageTemperature != null ? '${sample.storageTemperature}°C' : l10n.commonNotAvailable} (${sample.storageFridge})',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: sample.statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (sample.storedAt != null)
                AppStatusChip(
                  label: l10n.kitchSampleStoredChip(Formatters.dateTime(sample.storedAt)),
                  tone: StatusTone.neutral,
                  icon: Icons.schedule_rounded,
                  dense: true,
                ),
              if (sample.isActiveForAction)
                AppStatusChip(
                  label: formatSample24hRemaining(remaining),
                  tone: canDisposeNormal ? StatusTone.success : StatusTone.warning,
                  icon: canDisposeNormal ? Icons.lock_open_rounded : Icons.lock_clock_rounded,
                  dense: true,
                ),
            ],
          ),
          if (sample.isActiveForAction && !readOnly) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: canDisposeNormal ? l10n.kitchSampleDisposeBtnReady : l10n.kitchSampleDisposeBtnLocked,
              icon: canDisposeNormal ? Icons.delete_sweep_outlined : Icons.shield_outlined,
              variant: canDisposeNormal ? AppButtonVariant.primary : AppButtonVariant.outlined,
              expand: false,
              onPressed: busy ? null : onDispose,
            ),
          ],
        ],
      ),
    );
  }
}
