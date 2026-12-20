import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_pickup_roster_cards.dart';
import 'guard_pickup_sheets.dart';

enum _RosterStatusFilter { all, waiting, scheduled, departed, absent }

/// Phân đoạn 1 của Tab 2 (**G02**): Chọn lớp (`GET /pickups/classrooms`), xem roster đón trả
/// (`GET /pickups/class-roster/:classroomId`), lọc trạng thái, mở chi tiết **G03** trước khi vào **G04**.
class GuardPickupRosterTab extends StatefulWidget {
  const GuardPickupRosterTab({super.key, required this.state, this.readOnly = false});

  final bool readOnly;

  final GuardGatePickupState state;

  @override
  State<GuardPickupRosterTab> createState() => _GuardPickupRosterTabState();
}

class _GuardPickupRosterTabState extends State<GuardPickupRosterTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  _RosterStatusFilter _statusFilter = _RosterStatusFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _statusFilter = _RosterStatusFilter.all;
    });
  }

  bool _matchesStatus(GuardPickupRosterItem item) => switch (_statusFilter) {
    _RosterStatusFilter.all => true,
    _RosterStatusFilter.waiting => !item.departed && !item.isAbsent,
    _RosterStatusFilter.scheduled => !item.departed && item.hasScheduledPickup,
    _RosterStatusFilter.departed => item.departed,
    _RosterStatusFilter.absent => !item.departed && item.isAbsent,
  };

  bool _matchesRosterItem(GuardPickupRosterItem item, String needle) {
    if (!_matchesStatus(item)) return false;
    if (needle.isEmpty) return true;
    return item.fullName.toLowerCase().contains(needle) ||
        item.className.toLowerCase().contains(needle) ||
        item.studentCode.toLowerCase().contains(needle) ||
        (item.scheduledPickup?.picker.fullName.toLowerCase().contains(needle) ?? false);
  }

  bool _matchesScheduled(GuardPickupRecord rec, String needle) {
    if (_statusFilter != _RosterStatusFilter.all &&
        _statusFilter != _RosterStatusFilter.scheduled &&
        _statusFilter != _RosterStatusFilter.waiting) {
      return false;
    }
    if (needle.isEmpty) return true;
    return rec.studentName.toLowerCase().contains(needle) ||
        rec.className.toLowerCase().contains(needle) ||
        rec.picker.fullName.toLowerCase().contains(needle);
  }

  GuardPickupRosterItem? _findRosterItem(GuardPickupRoster? roster, String studentId) {
    if (roster == null) return null;
    for (final item in roster.items) {
      if (item.studentId == studentId) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardGatePickupBloc>();
    final theme = Theme.of(context);
    final state = widget.state;
    final roster = state.roster;
    final needle = _query.trim().toLowerCase();
    final scheduledOnly = state.scheduledPickups
        .where((p) => p.isScheduled && _matchesScheduled(p, needle))
        .toList(growable: false);
    final items = roster?.items ?? const <GuardPickupRosterItem>[];
    final filteredItems = <GuardPickupRosterItem>[];
    var waitingCount = 0;
    var scheduledCount = 0;
    var departedCount = 0;
    var absentCount = 0;
    for (final item in items) {
      if (item.departed) {
        departedCount++;
      } else {
        if (item.isAbsent) {
          absentCount++;
        } else {
          waitingCount++;
        }
        if (item.hasScheduledPickup) scheduledCount++;
      }
      if (_matchesRosterItem(item, needle)) filteredItems.add(item);
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.classrooms.isEmpty)
                  AppCard(child: Text(l10n.guardNoActiveClassrooms))
                else ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cls in state.classrooms) ...[
                          AppFilterChip(
                            label: cls.name,
                            selected: cls.id == state.selectedClassroomId,
                            onSelected: (_) => bloc.add(GuardGateClassroomSelected(cls.id)),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (state.rosterLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: AppSkeleton(itemCount: 3),
                    )
                  else ...[
                    if (state.rosterFailure != null) ...[
                      LucianInlineAlert(
                        tone: LucianAlertTone.warning,
                        title: l10n.commonStaleData,
                        message: failureMessage(l10n, state.rosterFailure!),
                        action: state.selectedClassroomId.isEmpty
                            ? null
                            : AppButton(
                                label: l10n.commonRetry,
                                variant: AppButtonVariant.outlined,
                                expand: false,
                                onPressed: () => bloc.add(GuardGateClassroomSelected(state.selectedClassroomId)),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (roster != null) ...[
                      _RosterSummaryCard(roster: roster),
                      if (roster.items.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        AppSearchBar(
                          controller: _searchCtrl,
                          hint: l10n.guardRosterSearchHint,
                          onChanged: (value) => setState(() => _query = value),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              AppFilterChip(
                                label: l10n.guardFilterAll,
                                count: items.length,
                                selected: _statusFilter == _RosterStatusFilter.all,
                                onSelected: (_) => setState(() => _statusFilter = _RosterStatusFilter.all),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              AppFilterChip(
                                label: l10n.guardStatusWaitingPickup,
                                count: waitingCount,
                                selected: _statusFilter == _RosterStatusFilter.waiting,
                                onSelected: (_) => setState(() => _statusFilter = _RosterStatusFilter.waiting),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              AppFilterChip(
                                label: l10n.statusScheduled,
                                count: scheduledCount,
                                selected: _statusFilter == _RosterStatusFilter.scheduled,
                                onSelected: (_) => setState(() => _statusFilter = _RosterStatusFilter.scheduled),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              AppFilterChip(
                                label: l10n.statusConfirmed,
                                count: departedCount,
                                selected: _statusFilter == _RosterStatusFilter.departed,
                                onSelected: (_) => setState(() => _statusFilter = _RosterStatusFilter.departed),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              AppFilterChip(
                                label: l10n.guardStatusAbsent,
                                count: absentCount,
                                selected: _statusFilter == _RosterStatusFilter.absent,
                                onSelected: (_) => setState(() => _statusFilter = _RosterStatusFilter.absent),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (scheduledOnly.isNotEmpty) ...[
                        AppSectionHeader(title: l10n.guardScheduledPickupsHeader),
                        for (final rec in scheduledOnly) ...[
                          GuardScheduledPickupCard(
                            record: rec,
                            busy: state.isSubmitting,
                            readOnly: widget.readOnly || state.unknownOutcome,
                            onOpenDetail: () => showGuardPickupDetailSheet(
                              context,
                              bloc: bloc,
                              item: _findRosterItem(roster, rec.studentId),
                              scheduledRecord: rec,
                              busy: state.isSubmitting,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                      ],
                      AppSectionHeader(title: l10n.guardStudentListHeader(filteredItems.length)),
                      if (roster.items.isEmpty)
                        AppCard(child: Text(l10n.guardClassroomNoStudents))
                      else if (filteredItems.isEmpty)
                        AppFilterEmptyState(
                          title: l10n.guardNoMatchingStudentsTitle,
                          message: l10n.guardRosterFilterEmptyMsg,
                          clearLabel: l10n.commonClearFilter,
                          onClearFilter: _clearFilters,
                        ),
                    ] else if (state.rosterFailure == null)
                      AppCard(child: Text(l10n.guardSelectClassroomPrompt, style: theme.textTheme.bodyMedium)),
                  ],
                ],
              ],
            ),
          ),
        ),
        if (state.classrooms.isNotEmpty && !state.rosterLoading && roster != null && filteredItems.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            sliver: SliverList.builder(
              itemCount: filteredItems.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: RepaintBoundary(
                  child: GuardRosterStudentCard(
                    item: filteredItems[index],
                    busy: state.isSubmitting,
                    bloc: bloc,
                    readOnly: widget.readOnly || state.unknownOutcome,
                  ),
                ),
              ),
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    );
  }
}

class _RosterSummaryCard extends StatelessWidget {
  const _RosterSummaryCard({required this.roster});

  final GuardPickupRoster roster;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    return HnStatStrip(
      items: [
        HnStatItem(
          label: l10n.statusPresent,
          value: '${roster.presentCount}/${roster.totalStudents}',
          accentColor: sem.info,
        ),
        HnStatItem(label: l10n.statusConfirmed, value: '${roster.departedCount}', accentColor: sem.success),
        HnStatItem(label: l10n.guardStatusWaitingPickup, value: '${roster.waitingCount}', accentColor: sem.warning),
      ],
    );
  }
}
