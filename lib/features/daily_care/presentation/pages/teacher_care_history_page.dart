import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/teacher_care_bloc.dart';
import '../widgets/care_content_card.dart';
import '../widgets/care_sent_banner.dart';
import '../widgets/teacher_care_fields_section.dart';

/// Màn lịch sử sổ chăm sóc đã gửi (`/teacher/care/history`).
class TeacherCareHistoryPage extends StatelessWidget {
  const TeacherCareHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<TeacherCareBloc>(), child: const TeacherCareHistoryView());
  }
}

/// Nội dung màn lịch sử chăm sóc lớp (hỗ trợ chọn ngày lọc + nút xem tất cả ngày).
class TeacherCareHistoryView extends StatefulWidget {
  const TeacherCareHistoryView({super.key});

  @override
  State<TeacherCareHistoryView> createState() => _TeacherCareHistoryViewState();
}

class _TeacherCareHistoryViewState extends State<TeacherCareHistoryView> {
  String? _selectedDateKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selected = readSelectedClassroomId(context);
      if (selected != null) {
        context.read<TeacherCareBloc>().add(TeacherCareClassChanged(selected, loadDietaryAlerts: false));
      }
    });
  }

  Future<void> _refresh() async {
    final bloc = context.read<TeacherCareBloc>();
    bloc.add(const TeacherCareRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _openReportDetail(ClassCareReport report) async {
    final openDate = await showAppBottomSheet<bool>(context, builder: (ctx) => _CareReportDetailSheet(report: report));
    if (openDate == true && mounted) Navigator.of(context).pop(report.dateKey);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return BlocListener<TeacherCareBloc, TeacherCareState>(
      listenWhen: (a, b) => a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
      listener: (ctx, state) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(careFailureMessage(ctx.l10n, state.failure!)),
            backgroundColor: Theme.of(ctx).colorScheme.error,
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.dailyCareHistoryTitle), actions: const [ClassSwitcher()]),
        body: ClassScope(
          onChanged: (room) {
            setState(() => _selectedDateKey = null);
            context.read<TeacherCareBloc>().add(TeacherCareClassChanged(room.id, loadDietaryAlerts: false));
          },
          builder: (context, _) => BlocBuilder<TeacherCareBloc, TeacherCareState>(
            builder: (context, state) {
              final isAllEmpty =
                  _selectedDateKey == null && state.status == LoadStatus.success && state.reports.isEmpty;
              final status = isAllEmpty ? LoadStatus.empty : state.status;
              final filteredReports = _selectedDateKey == null
                  ? state.reports
                  : state.reports.where((r) => r.dateKey == _selectedDateKey).toList(growable: false);
              final selectedDate = SchoolTime.parseDateKey(_selectedDateKey) ?? today;
              final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.status.hasContent || _selectedDateKey != null)
                    AppResponsiveFrame(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppDateSelector(
                              date: selectedDate,
                              first: DateTime(today.year - 1),
                              last: today,
                              onChanged: (picked) => setState(() => _selectedDateKey = SchoolTime.dateKey(picked)),
                            ),
                            if (_selectedDateKey != null) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: AppButton(
                                  label: l10n.rdCareHistoryAllDatesBtn,
                                  icon: Icons.calendar_view_month_rounded,
                                  variant: AppButtonVariant.tonal,
                                  expand: false,
                                  onPressed: () => setState(() => _selectedDateKey = null),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: AsyncContent(
                      status: status,
                      failure: state.failure,
                      onRetry: () => context.read<TeacherCareBloc>().add(const TeacherCareRefreshed()),
                      onRefresh: _refresh,
                      emptyTitle: l10n.dailyCareEmptyTitle,
                      emptyMessage: l10n.dailyCareHistoryEmpty,
                      emptyIcon: Icons.history_rounded,
                      lastUpdated: state.lastUpdated,
                      showLastUpdated: true,
                      builder: (ctx) {
                        if (_selectedDateKey != null && filteredReports.isEmpty) {
                          return AppResponsiveFrame(
                            child: AppFilterEmptyState(
                              title: l10n.rdCareHistoryEmptyForDate,
                              clearLabel: l10n.rdCareHistoryAllDatesBtn,
                              onClearFilter: () => setState(() => _selectedDateKey = null),
                            ),
                          );
                        }
                        return AppResponsiveFrame(
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.md),
                            itemCount: filteredReports.length,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (ctx, index) {
                              final report = filteredReports[index];
                              final date = SchoolTime.parseDateKey(report.dateKey);
                              final title = date == null
                                  ? report.dateKey
                                  : '${Formatters.weekdayDate(date, locale)} · ${date.year}';
                              final recordedFields = [
                                for (final f in CareField.values)
                                  if (report.content.valueOf(f).trim().isNotEmpty) f,
                              ];
                              final snippet = [
                                report.content.activities,
                                report.content.meals,
                                report.content.sleep,
                                report.content.health,
                              ].firstWhere((v) => v.trim().isNotEmpty, orElse: () => l10n.dailyCareNotRecorded);
                              return AppCard(
                                onTap: () => _openReportDetail(report),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: AppSpacing.xs,
                                      runSpacing: AppSpacing.xxs,
                                      children: [
                                        Text(
                                          title,
                                          style: Theme.of(ctx).textTheme.titleSmall
                                              ?.copyWith(fontWeight: FontWeight.w800),
                                        ),
                                        if (report.studentNotes.isNotEmpty)
                                          AppStatusChip(
                                            label: l10n.dailyCareNotesCount(report.studentNotes.length),
                                            tone: StatusTone.warning,
                                            dense: true,
                                          ),
                                      ],
                                    ),
                                    if (recordedFields.isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.xs),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [for (final f in recordedFields) _RecordedFieldBadge(field: f)],
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.xs),
                                    AppReadableText(snippet, preferSingleLine: false),
                                    const SizedBox(height: AppSpacing.xs),
                                    Row(
                                      children: [
                                        Icon(Icons.check_circle_outline_rounded, size: 15, color: ctx.semantic.success),
                                        const SizedBox(width: AppSpacing.xxs),
                                        Expanded(
                                          child: Text(
                                            formatCareSentBanner(
                                              l10n,
                                              sentAt: report.sentAt,
                                              recordedByName: report.recordedByName,
                                            ),
                                            style: Theme.of(ctx).textTheme.bodySmall
                                                ?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RecordedFieldBadge extends StatelessWidget {
  const _RecordedFieldBadge({required this.field});

  final CareField field;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (icon, label) = careFieldMeta(l10n, field);
    final tone = careFieldActivityTone(context, field);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(color: tone.container, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: tone.foreground),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: tone.foreground, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _CareReportDetailSheet extends StatelessWidget {
  const _CareReportDetailSheet({required this.report});

  final ClassCareReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final date = SchoolTime.parseDateKey(report.dateKey);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, controller) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${report.className} · ${Formatters.date(date)}',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: controller,
                padding: AppSpacing.page,
                children: [
                  CareContentCard(
                    title: l10n.dailyCareClassReport,
                    content: report.content,
                    tone: StatusTone.primary,
                    headerIcon: Icons.groups_outlined,
                    recordedByName: report.recordedByName,
                    sentAt: report.sentAt,
                  ),
                  if (report.studentNotes.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.dailyCareStudentNotesTitle,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final item in report.studentNotes)
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: semantic.warningContainer.withValues(alpha: 0.72),
                          borderRadius: AppRadius.input,
                          border: Border(left: BorderSide(color: semantic.warning, width: 3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.studentName.isEmpty ? item.studentId : item.studentName,
                              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(item.note),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
                child: AppButton(
                  label: l10n.dailyCareOpenToEdit,
                  icon: Icons.edit_outlined,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
