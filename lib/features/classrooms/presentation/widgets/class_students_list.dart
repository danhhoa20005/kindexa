import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/classroom.dart';
import '../bloc/class_students_bloc.dart';

/// Tạo danh sách chip cảnh báo dị ứng / lưu ý y tế (luôn kèm icon + chữ) cho một học sinh.
List<Widget> buildStudentDietChips(BuildContext context, ClassroomStudentDietFlag? flag) {
  if (flag == null || !flag.hasAlert) return const [];
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).languageCode;
  return [
    if (flag.hasAllergens)
      AppStatusChip(
        label: l10n.rdClsStudentAllergyChip(PreschoolEnums.allergenCsvLabel(flag.allergensSummary, locale)),
        tone: StatusTone.danger,
        icon: Icons.no_food_outlined,
        dense: true,
      ),
    if (flag.hasMedicalNote)
      AppStatusChip(
        label: l10n.rdClsStudentMedicalChip,
        tone: StatusTone.warning,
        icon: Icons.medical_information_outlined,
        dense: true,
      ),
  ];
}

/// Dòng học sinh trong khung thẻ nhóm của màn danh sách lớp, hỗ trợ hiển thị chip điểm danh + dị ứng/y tế
/// và tự xếp chồng gọn gàng ở màn hẹp 320dp hoặc phóng chữ 200%.
class ClassStudentRosterRow extends StatelessWidget {
  const ClassStudentRosterRow({
    super.key,
    required this.student,
    this.attendanceChip,
    this.dietChips = const [],
    this.onTap,
  });

  final StudentSummary student;
  final Widget? attendanceChip;
  final List<Widget> dietChips;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = student.birthDate != null ? Formatters.date(student.birthDate) : '';
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compactChips = <Widget>[?attendanceChip, ...dietChips];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.input,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.rowOneLineMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2, horizontal: 2),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 330 || textScale >= 1.35;
                if (isCompact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          AppAvatar(name: student.fullName, photoUrl: student.avatarUrl, size: AppSizes.avatarSm),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: AppReadableText(
                              student.fullName,
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                              preferSingleLine: true,
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                        ],
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        AppReadableText(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          preferSingleLine: false,
                        ),
                      ],
                      if (compactChips.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: compactChips),
                      ],
                    ],
                  );
                }

                return Row(
                  children: [
                    AppAvatar(name: student.fullName, photoUrl: student.avatarUrl, size: AppSizes.avatarSm),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppReadableText(
                            student.fullName,
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                            preferSingleLine: true,
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            AppReadableText(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                              preferSingleLine: false,
                            ),
                          ],
                          if (dietChips.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: dietChips),
                          ],
                        ],
                      ),
                    ),
                    if (attendanceChip != null) ...[const SizedBox(width: AppSpacing.xs), attendanceChip!],
                    const SizedBox(width: AppSpacing.xxs),
                    Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Thanh lọc trạng thái điểm danh hôm nay cho màn hình lớp học.
class ClassStudentsFilterBar extends StatelessWidget {
  const ClassStudentsFilterBar({super.key, required this.state});

  final ClassStudentsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ClassStudentsBloc>();
    final items = [
      (AttendanceStatusFilter.all, l10n.classroomsFilterAll),
      (AttendanceStatusFilter.absent, l10n.statusAbsent),
      (AttendanceStatusFilter.notRecorded, l10n.statusNotRecorded),
      (AttendanceStatusFilter.present, l10n.statusPresent),
    ];
    final chips = [
      for (final (filter, label) in items)
        AppFilterChip(
          label: label,
          selected: state.filter == filter,
          count: state.status.hasContent ? state.countFor(filter) : null,
          onSelected: (_) => bloc.add(ClassStudentsFilterChanged(filter)),
        ),
    ];
    final useCompactHorizontal =
        MediaQuery.sizeOf(context).height < 580 || MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    if (useCompactHorizontal) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            for (var i = 0; i < chips.length; i++) ...[if (i > 0) const SizedBox(width: AppSpacing.xs), chips[i]],
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xxs, children: chips),
    );
  }
}

/// Danh sách học sinh của lớp kèm nút tải trang tiếp theo.
class ClassStudentsList extends StatelessWidget {
  const ClassStudentsList({super.key, required this.state, required this.controller});

  final ClassStudentsState state;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ClassStudentsBloc>();
    final visible = state.visibleStudents;
    if (visible.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        child: AppEmptyState(
          title: l10n.classroomsEmptyFilter,
          icon: Icons.filter_list_off_rounded,
          action: state.hasMore
              ? AppButton(
                  label: l10n.classroomsLoadMore,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  loading: state.isLoadingMore,
                  onPressed: () => bloc.add(const ClassStudentsNextPageRequested()),
                )
              : AppButton(
                  label: l10n.classroomsClearFilter,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () => bloc.add(const ClassStudentsFilterChanged(AttendanceStatusFilter.all)),
                ),
        ),
      );
    }
    final showFooter = state.hasMore || state.isLoadingMore || state.loadMoreFailure != null;
    return ListView.separated(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      itemCount: visible.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        if (index >= visible.length) return _LoadMoreFooter(state: state);
        final student = visible[index];
        final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
        final record = state.attendanceFor(student.id);
        final rawStatus = record?.rawStatus;
        final isArrived = rawStatus == 'present' || rawStatus == 'late';
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final semantic = context.semantic;
        final isDark = theme.brightness == Brightness.dark;
        final presentation = StatusPresentation.attendance(context, rawStatus);
        final dietChips = buildStudentDietChips(context, state.dietFlagFor(student.id));
        final subtitle = student.birthDate != null ? Formatters.date(student.birthDate) : null;
        return StudentCard(
          name: student.fullName,
          photoUrl: student.avatarUrl,
          subtitle: subtitle,
          color: !attendanceEnabled
              ? null
              : isArrived
              ? Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.28 : 0.42)
              : Color.lerp(scheme.surface, semantic.dangerContainer, isDark ? 0.24 : 0.36),
          borderColor: !attendanceEnabled ? null : (isArrived ? semantic.success : semantic.danger),
          badges: [if (attendanceEnabled) presentation.chip(dense: true), ...dietChips],
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(ClassroomsPaths.studentDetail(student.id)),
        );
      },
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.state});

  final ClassStudentsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ClassStudentsBloc>();
    if (state.isLoadingMore) {
      return const AppLoadMoreFooter();
    }
    if (state.loadMoreFailure != null) {
      return AppErrorState(
        failure: state.loadMoreFailure!,
        compact: true,
        onRetry: () => bloc.add(const ClassStudentsNextPageRequested()),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: AppButton(
        label: context.l10n.classroomsLoadMore,
        variant: AppButtonVariant.outlined,
        onPressed: () => bloc.add(const ClassStudentsNextPageRequested()),
      ),
    );
  }
}
