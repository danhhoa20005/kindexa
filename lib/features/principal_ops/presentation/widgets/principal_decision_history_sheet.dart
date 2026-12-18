import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../bloc/principal_decision_history_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet Lịch sử phê duyệt chỉ đọc (`PR12`: `GET /reports/principal-decisions?limit=50`).
Future<void> showPrincipalDecisionHistorySheet(
  BuildContext context, {
  required bool isVicePrincipal,
  PrincipalDecisionHistoryBloc? bloc,
}) async {
  final owned = bloc == null;
  final activeBloc = bloc ?? sl<PrincipalDecisionHistoryBloc>();
  activeBloc.add(const DecisionHistoryLoaded());
  await showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<PrincipalDecisionHistoryBloc>.value(
      value: activeBloc,
      child: _DecisionHistoryBody(isVicePrincipal: isVicePrincipal),
    ),
  );
  if (owned) await activeBloc.close();
}

enum _DecisionTimeRange { days7, days30, all }

class _DecisionHistoryBody extends StatefulWidget {
  const _DecisionHistoryBody({required this.isVicePrincipal});

  final bool isVicePrincipal;

  @override
  State<_DecisionHistoryBody> createState() => _DecisionHistoryBodyState();
}

class _DecisionHistoryBodyState extends State<_DecisionHistoryBody> {
  String _selectedType = 'all';
  _DecisionTimeRange _timeRange = _DecisionTimeRange.days30;

  static const _financeTypes = {'payroll', 'expense', 'refund', 'recruitment'};

  List<(String, String)> _typeOptions(AppLocalizations l10n) => [
    ('all', l10n.prinFilterAll),
    if (!widget.isVicePrincipal) ('payroll', l10n.prinTypePayrollShort),
    ('leave', l10n.prinTabLeaves),
    if (!widget.isVicePrincipal) ('recruitment', PrincipalApprovalLabels.decisionType('recruitment')),
    if (!widget.isVicePrincipal) ('expense', l10n.prinFilterExpense),
    if (!widget.isVicePrincipal) ('refund', l10n.prinFilterRefund),
    ('profile', l10n.prinTypeProfileShort),
  ];

  List<PrincipalDecisionRecord> _filter(List<PrincipalDecisionRecord> source) {
    final now = DateTime.now();
    return source
        .where((rec) {
          if (widget.isVicePrincipal && _financeTypes.contains(rec.type)) return false;
          if (_selectedType != 'all' && rec.type != _selectedType) return false;
          if (_timeRange != _DecisionTimeRange.all && rec.at != null) {
            final maxDays = _timeRange == _DecisionTimeRange.days7 ? 7 : 30;
            if (now.difference(rec.at!).inDays > maxDays) return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocBuilder<PrincipalDecisionHistoryBloc, PrincipalDecisionHistoryState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalDecisionHistoryBloc>();
        final filtered = _filter(state.records);
        final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
        final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
        final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.prinDecisionHistoryTitle,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            l10n.prinDecisionHistorySubtitle,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  emptyTitle: l10n.prinDecisionHistoryEmptyTitle,
                  emptyMessage: l10n.prinDecisionHistoryEmptyMsg,
                  onRetry: () => bloc.add(const DecisionHistoryLoaded()),
                  builder: (context) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final (key, label) in _typeOptions(l10n)) ...[
                                AppFilterChip(
                                  label: label,
                                  selected: _selectedType == key,
                                  onSelected: (_) => setState(() => _selectedType = key),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            AppFilterChip(
                              label: l10n.prinRange7Days,
                              selected: _timeRange == _DecisionTimeRange.days7,
                              onSelected: (_) => setState(() => _timeRange = _DecisionTimeRange.days7),
                            ),
                            AppFilterChip(
                              label: l10n.prinRange30Days,
                              selected: _timeRange == _DecisionTimeRange.days30,
                              onSelected: (_) => setState(() => _timeRange = _DecisionTimeRange.days30),
                            ),
                            AppFilterChip(
                              label: l10n.prinFilterAll,
                              selected: _timeRange == _DecisionTimeRange.all,
                              onSelected: (_) => setState(() => _timeRange = _DecisionTimeRange.all),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (filtered.isEmpty)
                          AppFilterEmptyState(
                            title: l10n.prinNoMatchingDecisionsTitle,
                            message: l10n.prinNoMatchingDecisionsMsg,
                            clearLabel: l10n.prinClearFilters,
                            onClearFilter: () => setState(() {
                              _selectedType = 'all';
                              _timeRange = _DecisionTimeRange.all;
                            }),
                          )
                        else
                          HnGroupedCard(
                            children: [
                              for (final rec in filtered) ...[
                                HnGroupedRow(
                                  title: '${rec.title} · ${rec.subject}',
                                  subtitle:
                                      '${PrincipalApprovalLabels.decisionType(rec.type)} · ${rec.actor}'
                                      '${rec.at != null ? ' · ${Formatters.dateTime(rec.at)}' : ''}',
                                  icon: _iconOf(rec.status),
                                  tintContainer: rec.status == 'rejected'
                                      ? dBg
                                      : (rec.status == 'reopened' ? wBg : sBg),
                                  tintForeground: rec.status == 'rejected'
                                      ? dFg
                                      : (rec.status == 'reopened' ? wFg : sFg),
                                  trailing: _statusChip(l10n, rec.status),
                                ),
                              ],
                            ],
                          ),
                        if (state.lastUpdated != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          PrincipalKeyValueRow(
                            label: l10n.prinShowingLabel,
                            value: l10n.prinDecisionsCountRatio(filtered.length, state.records.length),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static IconData _iconOf(String status) => switch (status) {
    'rejected' => Icons.cancel_outlined,
    'reopened' => Icons.replay_rounded,
    _ => Icons.check_circle_outline_rounded,
  };

  static AppStatusChip _statusChip(AppLocalizations l10n, String status) => switch (status) {
    'rejected' => AppStatusChip(label: l10n.statusRejected, tone: StatusTone.danger, dense: true),
    'reopened' => AppStatusChip(label: l10n.prinStatusReopened, tone: StatusTone.warning, dense: true),
    _ => AppStatusChip(label: l10n.statusApproved, tone: StatusTone.success, dense: true),
  };
}
