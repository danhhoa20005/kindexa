import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_gate_log_sheet.dart';

/// Phân đoạn 2 của Tab 2 (**G10** + **G12** entry): Tìm kiếm học sinh (`GET /guard/students` với SĐT/CCCD
/// chỉ hiển thị 4 số cuối + phân trang `"Tải thêm"`), ghi nhận 1 chạm bé **đến cổng** (`direction: 'arrival'` cứng)
/// và lối mở **G12 Nhật ký cổng** đầy đủ.
class GuardArrivalTab extends StatefulWidget {
  const GuardArrivalTab({super.key, required this.state, this.readOnly = false});

  final GuardGatePickupState state;
  final bool readOnly;

  @override
  State<GuardArrivalTab> createState() => _GuardArrivalTabState();
}

class _GuardArrivalTabState extends State<GuardArrivalTab> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardGatePickupBloc>();
    final theme = Theme.of(context);
    final state = widget.state;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.guardArrivalSearchHint,
          onChanged: (q) => bloc.add(GuardGateStudentSearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.xs),
        LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: l10n.guardArrivalRuleTitle,
          message: l10n.guardArrivalRuleMsg,
        ),
        AppSectionHeader(title: l10n.guardArrivalLookupSection),
        if (state.searchFailure != null && !state.studentsLoading) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: l10n.commonStaleData,
            message: failureMessage(l10n, state.searchFailure!),
            action: AppButton(
              label: l10n.commonRetry,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: () => bloc.add(GuardGateStudentSearchChanged(state.searchQuery)),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (state.studentsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: AppSkeleton(itemCount: 3),
          )
        else if (state.students.isEmpty && (state.searchQuery.trim().isNotEmpty || _searchCtrl.text.trim().isNotEmpty))
          AppFilterEmptyState(
            title: l10n.guardNoMatchingStudentsTitle,
            message: l10n.guardArrivalEmptySearchMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: () {
              _searchCtrl.clear();
              bloc.add(const GuardGateStudentSearchChanged(''));
            },
          )
        else if (state.students.isEmpty)
          AppCard(child: Text(l10n.guardArrivalNoStudentsCard))
        else ...[
          for (final student in state.students) ...[
            _StudentArrivalCard(
              student: student,
              busy: state.isSubmitting,
              onRecordArrival: widget.readOnly || state.unknownOutcome
                  ? null
                  : () => bloc.add(GuardGateArrivalRecorded(studentId: student.id, studentName: student.fullName)),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (state.studentsHasMore) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.guardLoadMore,
              icon: Icons.expand_more_rounded,
              variant: AppButtonVariant.outlined,
              loading: state.studentsLoadingMore,
              onPressed: state.studentsLoadingMore
                  ? null
                  : () => bloc.add(GuardGateStudentSearchChanged(state.searchQuery, loadMore: true)),
            ),
          ],
        ],
        AppSectionHeader(
          title: l10n.guardGateLogTodaySection(state.gateEvents.length),
          actionLabel: l10n.guardGateLogTitle,
          onAction: () => showGuardGateLogSheet(context, initialDateKey: state.dateKey),
        ),
        if (state.gateEvents.isEmpty)
          AppCard(child: Text(l10n.guardGateLogEmptyToday))
        else
          for (final evt in state.gateEvents) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppCardHeader(
                title: Text(evt.studentName, style: theme.textTheme.titleSmall),
                subtitle: Text(
                  [
                    if (evt.studentCode.isNotEmpty) evt.studentCode,
                    if (evt.className.isNotEmpty) evt.className,
                    if (evt.occurredAt != null) Formatters.time(evt.occurredAt),
                    if (evt.recordedByName.isNotEmpty) evt.recordedByName,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(
                  label: evt.isArrival ? l10n.guardGateDirectionArrival : l10n.guardGateDirectionDeparture,
                  tone: evt.isArrival ? StatusTone.info : StatusTone.success,
                  dense: true,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _StudentArrivalCard extends StatelessWidget {
  const _StudentArrivalCard({required this.student, required this.busy, required this.onRecordArrival});

  final GuardStudentSummary student;
  final bool busy;
  final VoidCallback? onRecordArrival;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final emergencyContact =
        '${student.emergencyContactName}'
        '${student.emergencyContactRelation.isEmpty ? '' : ' (${student.emergencyContactRelation})'}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(student.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (student.studentCode.isNotEmpty) student.studentCode,
                if (student.className.isNotEmpty) student.className,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          if (student.emergencyPhoneLast4.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.guardEmergencyContactLine(emergencyContact, student.emergencyPhoneLast4),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (student.authorizedPickers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final picker in student.authorizedPickers)
                  AppStatusChip(
                    label: [
                      picker.fullName,
                      if (picker.phoneLast4.isNotEmpty) '***${picker.phoneLast4}',
                      if (picker.identityCardLast4.isNotEmpty) l10n.guardIdLast4Chip(picker.identityCardLast4),
                    ].join(' · '),
                    tone: StatusTone.neutral,
                    dense: true,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          LucianMorphActionButton(
            label: l10n.guardRecordArrivalBtn,
            icon: Icons.login_rounded,
            phase: busy ? LucianActionButtonPhase.busy : LucianActionButtonPhase.idle,
            onPressed: busy ? null : onRecordArrival,
          ),
        ],
      ),
    );
  }
}
