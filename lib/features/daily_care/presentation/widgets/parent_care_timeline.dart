import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/parent_care_bloc.dart';
import 'care_content_card.dart';

/// Thanh 4 chip lọc chuẩn `P-04`: `Hôm nay` / `Hôm qua` / `Chọn ngày` / `Lịch sử` (`null`).
class CareDateFilterStrip extends StatelessWidget {
  const CareDateFilterStrip({
    super.key,
    required this.selectedDateKey,
    required this.onSelected,
    required this.onPickDate,
    this.clock,
  });

  final String? selectedDateKey;
  final ValueChanged<String?> onSelected;
  final VoidCallback onPickDate;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final now = SchoolTime.now(clock?.call());
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = SchoolTime.dateKey(today);
    final yesterdayKey = SchoolTime.dateKey(DateTime(today.year, today.month, today.day - 1));

    final isCustomDate = selectedDateKey != null && selectedDateKey != todayKey && selectedDateKey != yesterdayKey;
    final customDate = isCustomDate ? SchoolTime.parseDateKey(selectedDateKey) : null;
    final pickLabel = customDate == null
        ? l10n.ptUpCareFilterPickDate
        : '${l10n.ptUpCareFilterPickDate}: ${Formatters.date(customDate, locale)}';

    final filters = [
      AppFilterChip(
        compact: true,
        key: const ValueKey('care_filter_today'),
        label: l10n.ptUpCareFilterToday,
        selected: selectedDateKey == todayKey,
        onSelected: (_) => onSelected(todayKey),
      ),
      AppFilterChip(
        compact: true,
        key: const ValueKey('care_filter_yesterday'),
        label: l10n.ptUpCareFilterYesterday,
        selected: selectedDateKey == yesterdayKey,
        onSelected: (_) => onSelected(yesterdayKey),
      ),
      AppFilterChip(
        compact: true,
        key: const ValueKey('care_filter_pick_date'),
        label: pickLabel,
        selected: isCustomDate,
        onSelected: (_) => onPickDate(),
      ),
      AppFilterChip(
        compact: true,
        key: const ValueKey('care_filter_history'),
        label: l10n.ptUpCareFilterHistory,
        selected: selectedDateKey == null,
        onSelected: (_) => onSelected(null),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
      child: MediaQuery.sizeOf(context).height < 600 || MediaQuery.textScalerOf(context).scale(16) > 22
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final filter in filters)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: filter,
                    ),
                ],
              ),
            )
          : Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: filters),
    );
  }
}

/// Timeline gộp nhật ký riêng (trước) + thông tin chung của lớp (sau) theo ngày (`P-04`).
class ParentCareTimeline extends StatelessWidget {
  const ParentCareTimeline({super.key, required this.child, required this.state, this.clock});

  final StudentSummary child;
  final ParentCareState state;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final days = state.visibleDays;
    final todayKey = SchoolTime.todayKey(clock?.call());
    final isTodayEmpty = days.isEmpty && state.filterDateKey == todayKey;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.lastUpdated != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: LastUpdatedLabel(time: state.lastUpdated),
                  ),
                if (child.classroomId == null || child.classroomId!.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _NoticeBanner(message: l10n.dailyCareNoClass),
                  ),
                if (state.classFailure != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _SourceErrorCard(
                      title: l10n.dailyCareClassSourceError,
                      failure: state.classFailure!,
                      onRetry: () => context.read<ParentCareBloc>().add(const ParentCareRefreshed()),
                    ),
                  ),
                if (state.personalFailure != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _SourceErrorCard(
                      title: l10n.dailyCarePersonalSourceError,
                      failure: state.personalFailure!,
                      onRetry: () => context.read<ParentCareBloc>().add(const ParentCareRefreshed()),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (days.isEmpty && state.filterDateKey != null)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            sliver: SliverToBoxAdapter(
              child: isTodayEmpty
                  ? AppEmptyState(
                      title: l10n.ptUpCareEmptyTodayTitle,
                      message: l10n.ptUpCareEmptyTodaySub,
                      icon: Icons.wb_sunny_outlined,
                      action: AppButton(
                        label: l10n.ptUpCareViewHistoryBtn,
                        variant: AppButtonVariant.tonal,
                        expand: false,
                        onPressed: () => context.read<ParentCareBloc>().add(const ParentCareFilterChanged(null)),
                      ),
                    )
                  : AppEmptyState(
                      title: l10n.dailyCareEmptyFiltered,
                      icon: Icons.event_busy_outlined,
                      action: AppButton(
                        label: l10n.dailyCareClearFilter,
                        variant: AppButtonVariant.tonal,
                        expand: false,
                        onPressed: () => context.read<ParentCareBloc>().add(const ParentCareFilterChanged(null)),
                      ),
                    ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            sliver: SliverList.builder(
              itemCount: days.length,
              itemBuilder: (context, index) {
                final day = days[index];
                return KeyedSubtree(
                  key: ValueKey(day.dateKey),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CareDayHeader(dateKey: day.dateKey, locale: locale),
                      if (day.privateNote != null) ...[
                        CarePrivateNoteBox(note: day.privateNote!),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (day.personal != null && !day.personal!.content.isEmpty) ...[
                        CareContentCard(
                          title: l10n.dailyCarePersonalReport,
                          content: day.personal!.content,
                          tone: StatusTone.info,
                          headerIcon: Icons.child_care_outlined,
                          recordedByName: day.personal!.recordedByName,
                          sentAt: day.personal!.sentAt,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (day.classReport != null && !day.classReport!.content.isEmpty) ...[
                        CareContentCard(
                          title: l10n.ptUpClassCareSharedTitle,
                          subtitle: day.classReport!.className,
                          content: day.classReport!.content,
                          tone: StatusTone.primary,
                          headerIcon: Icons.groups_outlined,
                          recordedByName: day.classReport!.recordedByName,
                          sentAt: day.classReport!.sentAt,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
          sliver: SliverToBoxAdapter(
            child: Text(
              l10n.dailyCareMediaNotice,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _CareDayHeader extends StatelessWidget {
  const _CareDayHeader({required this.dateKey, required this.locale});

  final String dateKey;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final date = SchoolTime.parseDateKey(dateKey);
    final label = date == null ? dateKey : '${Formatters.weekdayDate(date, locale)} · ${date.year}';
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      child: Semantics(header: true, child: Text(label, style: Theme.of(context).textTheme.titleSmall)),
    );
  }
}

class _SourceErrorCard extends StatelessWidget {
  const _SourceErrorCard({required this.title, required this.failure, required this.onRetry});

  final String title;
  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: context.semantic.dangerContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xxs),
          AppErrorState(failure: failure, compact: true, onRetry: onRetry),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: semantic.infoContainer, borderRadius: AppRadius.input),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: AppSizes.iconSm, color: semantic.info),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(message, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}
