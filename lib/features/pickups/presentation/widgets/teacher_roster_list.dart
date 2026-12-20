import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/teacher_pickup_bloc.dart';
import 'teacher_roster_tile.dart';

/// Nội dung thống kê + bộ lọc + danh sách bàn giao trả trẻ của lớp.
class TeacherRosterList extends StatelessWidget {
  const TeacherRosterList({
    super.key,
    required this.state,
    required this.busy,
    required this.onHandover,
    required this.onUndo,
  });

  final TeacherPickupState state;
  final bool busy;
  final ValueChanged<PickupRosterItem> onHandover;
  final ValueChanged<PickupRosterItem> onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = state.visibleRoster;
    final todayKey = SchoolTime.todayKey();
    final activeDateKey = state.effectiveDateKey(todayKey);
    final isToday = !state.isReadOnlyDate(todayKey);
    final canMutate = state.canMutate(todayKey);
    final activeDate = SchoolTime.parseDateKey(activeDateKey) ?? SchoolTime.now();
    final todayDate = SchoolTime.parseDateKey(todayKey) ?? SchoolTime.now();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: state.lastUpdated),
          ),
        AppDateSelector(
          date: activeDate.isAfter(todayDate) ? todayDate : activeDate,
          first: DateTime(todayDate.year - 1),
          last: todayDate,
          onChanged: (picked) =>
              context.read<TeacherPickupBloc>().add(TeacherPickupDateChanged(SchoolTime.dateKey(picked))),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (!isToday) ...[
          AppNoticeBanner(message: l10n.rdPickupPastDateReadOnly, tone: StatusTone.info, icon: Icons.history_rounded),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.needsVerificationReload) ...[
          AppCard(
            color: context.semantic.warningContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.pickupsUnknownOutcomeMessage),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: l10n.pickupsReloadCheck,
                  icon: Icons.refresh,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () => context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed()),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.unmarkedCount > 0 && state.filter != PickupRosterFilter.unmarked) ...[
          AppNoticeBanner(
            message: l10n.pickupsUnmarkedNotice(state.unmarkedCount),
            tone: StatusTone.warning,
            icon: Icons.pending_actions_outlined,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        HnCardGrid(
          columns: 2,
          compactColumns: 1,
          compactWidth: 340,
          compactTextScale: 1.35,
          children: [
            StatTile(
              label: l10n.pickupsSummaryTotal,
              value: '${state.totalCount}',
              icon: Icons.groups_outlined,
              tone: StatusTone.primary,
            ),
            StatTile(
              label: l10n.pickupsSummaryPresent,
              value: '${state.presentCount}',
              icon: Icons.how_to_reg_outlined,
              tone: StatusTone.info,
            ),
            StatTile(
              label: l10n.pickupsSummaryWaiting,
              value: '${state.waitingCount}',
              icon: Icons.schedule_outlined,
              tone: StatusTone.warning,
            ),
            StatTile(
              label: l10n.pickupsSummaryDeparted,
              value: '${state.departedCount}',
              icon: Icons.verified_outlined,
              tone: StatusTone.success,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: l10n.classroomsFilterAll,
                count: state.totalCount,
                selected: state.filter == PickupRosterFilter.all,
                onSelected: (_) =>
                    context.read<TeacherPickupBloc>().add(const TeacherPickupFilterChanged(PickupRosterFilter.all)),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.pickupsFilterWaiting,
                count: state.waitingCount,
                selected: state.filter == PickupRosterFilter.waiting,
                onSelected: (_) =>
                    context.read<TeacherPickupBloc>().add(const TeacherPickupFilterChanged(PickupRosterFilter.waiting)),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.pickupsFilterUnmarked,
                count: state.unmarkedCount,
                selected: state.filter == PickupRosterFilter.unmarked,
                onSelected: (_) => context.read<TeacherPickupBloc>().add(
                  const TeacherPickupFilterChanged(PickupRosterFilter.unmarked),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.pickupsFilterDeparted,
                count: state.departedCount,
                selected: state.filter == PickupRosterFilter.departed,
                onSelected: (_) => context.read<TeacherPickupBloc>().add(
                  const TeacherPickupFilterChanged(PickupRosterFilter.departed),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.pickupsFilterAbsent,
                count: state.absentCount,
                selected: state.filter == PickupRosterFilter.absent,
                onSelected: (_) =>
                    context.read<TeacherPickupBloc>().add(const TeacherPickupFilterChanged(PickupRosterFilter.absent)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          key: ValueKey('pickup-roster-search-${state.classroomId ?? ''}'),
          hint: l10n.pickupsSearchHint,
          onChanged: (q) => context.read<TeacherPickupBloc>().add(TeacherPickupSearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          AppEmptyState(title: l10n.pickupsRosterEmpty, icon: Icons.person_search_outlined)
        else
          for (final item in items) ...[
            TeacherRosterTile(
              item: item,
              busy: busy,
              locked: !canMutate,
              readOnly: !isToday,
              allowUndo: isToday && item.canUndo,
              onHandover: () => onHandover(item),
              onUndo: () => onUndo(item),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}
