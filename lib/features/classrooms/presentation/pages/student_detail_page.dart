import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/student_detail_bloc.dart';
import '../widgets/student_detail_sections.dart';
import '../widgets/student_growth_sheet.dart';
import '../widgets/student_monthly_attendance_sheet.dart';
import '../widgets/student_vaccination_sheet.dart';
import '../widgets/teacher_student_form_sheet.dart';

/// `/teacher/students/:studentId` — hồ sơ chi tiết học sinh, chuyển lớp, cân đo, tiêm chủng và chuyên cần.
class StudentDetailPage extends StatelessWidget {
  const StudentDetailPage({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);
    return BlocProvider(
      create: (_) => sl<StudentDetailBloc>()
        ..add(
          StudentDetailStarted(studentId, attendanceEnabled: attendanceEnabled, nutritionEnabled: nutritionEnabled),
        ),
      child: const StudentDetailView(),
    );
  }
}

class StudentDetailView extends StatelessWidget {
  const StudentDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);
    return MultiBlocListener(
      listeners: [
        BlocListener<StudentDetailBloc, StudentDetailState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
          listener: (context, s) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
        ),
        BlocListener<StudentDetailBloc, StudentDetailState>(
          listenWhen: (a, b) =>
              a.mutationStatus != b.mutationStatus &&
              b.mutationStatus == SubmitStatus.failure &&
              b.mutationFailure != null &&
              !b.hasUnknownMutation,
          listener: (context, s) =>
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.mutationFailure!)))),
        ),
      ],
      child: BlocBuilder<StudentDetailBloc, StudentDetailState>(
        builder: (context, state) {
          final bloc = context.read<StudentDetailBloc>();
          final canChat = isTenantModuleEnabled(context, TenantModules.chat);
          return Scaffold(
            appBar: AppBar(title: Text(state.detail?.summary.fullName ?? l10n.classroomsStudentDetailTitle)),
            body: AsyncContent(
              status: state.status,
              failure: state.failure,
              onRetry: () => bloc.add(
                StudentDetailRefreshed(attendanceEnabled: attendanceEnabled, nutritionEnabled: nutritionEnabled),
              ),
              onRefresh: () async {
                bloc.add(
                  StudentDetailRefreshed(attendanceEnabled: attendanceEnabled, nutritionEnabled: nutritionEnabled),
                );
                await awaitBlocIdle(bloc, (s) => s.status.isBusy);
              },
              builder: (context) => AppResponsiveFrame(child: _DetailBody(state: state)),
            ),
            bottomNavigationBar: state.detail == null || !canChat
                ? null
                : SafeArea(
                    child: AppResponsiveFrame(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                          AppSpacing.xs,
                          AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                          AppSpacing.xs,
                        ),
                        child: AppButton(
                          label: l10n.classroomsMessageParent,
                          icon: Icons.chat_bubble_outline_rounded,
                          onPressed: () {
                            final summary = state.detail!.summary;
                            final id = Uri.encodeComponent(summary.id);
                            final name = summary.fullName.trim();
                            final target = name.isEmpty
                                ? '${ClassroomsPaths.teacherContacts}?studentId=$id'
                                : '${ClassroomsPaths.teacherContacts}?studentId=$id&studentName=${Uri.encodeComponent(name)}&q=${Uri.encodeComponent(name)}';
                            context.push(target);
                          },
                        ),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.state});

  final StudentDetailState state;

  Future<void> _openEditStudent(BuildContext context, StudentDetail detail) async {
    final outcome = await showTeacherStudentFormSheet(context, existingDetail: detail);
    if (!context.mounted || outcome == null) return;
    final bloc = context.read<StudentDetailBloc>();
    if (outcome.forbidden) {
      bloc.add(const StudentDetailUpdated(null, forbidden: true));
      return;
    }
    if (outcome.saved != null) {
      bloc.add(StudentDetailUpdated(outcome.saved));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.rdClsStudentFormSaved)));
    }
  }

  Future<void> _confirmDeleteGrowth(BuildContext context, StudentDetail detail, GrowthRecord record) async {
    final id = record.id;
    if (id == null || id.isEmpty) return;
    final l10n = context.l10n;
    final period = record.month.isNotEmpty ? record.month : Formatters.date(record.date);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.rdClsGrowthDeleteTitle,
      message: l10n.rdClsGrowthDeleteBody(period, detail.summary.fullName),
      destructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<StudentDetailBloc>().add(StudentGrowthDeleteRequested(id));
    }
  }

  Future<void> _confirmDeleteVax(BuildContext context, StudentDetail detail, VaccinationRecord record) async {
    final id = record.id;
    if (id == null || id.isEmpty) return;
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.rdClsVaxDeleteTitle,
      message: l10n.rdClsVaxDeleteBody(record.name, detail.summary.fullName),
      destructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<StudentDetailBloc>().add(StudentVaccinationDeleteRequested(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = state.detail!;
    final theme = Theme.of(context);
    final bloc = context.read<StudentDetailBloc>();
    final canMutate = !state.mutationForbidden && isTenantModuleEnabled(context, TenantModules.students);
    final canCare = isTenantModuleEnabled(context, TenantModules.dailyCare);
    final canAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
    final hasUnknownMutation = state.hasUnknownMutation;
    final writeLocked = hasUnknownMutation || state.mutationStatus == SubmitStatus.submitting;

    final identitySubParts = <String>[
      if (detail.summary.className.isNotEmpty) detail.summary.className,
      if (detail.summary.studentCode.isNotEmpty) detail.summary.studentCode,
    ];

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
      children: [
        if (hasUnknownMutation) ...[
          AppUnknownWriteState(
            title: l10n.acctUnknownWriteTitle,
            message: l10n.acctUnknownWriteFallback,
            reconcileLabel: l10n.attendanceReloadStatus,
            onReconcile: () => bloc.add(
              StudentDetailRefreshed(
                attendanceEnabled: readTenantModuleEnabled(context, TenantModules.attendance),
                nutritionEnabled: readTenantModuleEnabled(context, TenantModules.nutrition),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        // (1) Danh tính & lớp hiện tại + hành động (Nhật ký riêng, Lịch điểm danh tháng, Cập nhật hồ sơ outlined).
        AppCard(
          padding: AppSpacing.card,
          child: Row(
            children: [
              AppAvatar(
                name: detail.summary.fullName,
                photoUrl: detail.summary.avatarUrl,
                size: AppSizes.avatarLg,
                highlightFrame: true,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(detail.summary.fullName, style: theme.textTheme.titleMedium),
                    if (identitySubParts.isNotEmpty)
                      Text(
                        identitySubParts.join(' • '),
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    const SizedBox(height: AppSpacing.xxs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        AppStatusChip(
                          label: detail.summary.hasAttendanceCard
                              ? l10n.studentRfidBadgeAssigned(detail.summary.attendanceCardId)
                              : l10n.studentRfidBadgeUnassigned,
                          tone: detail.summary.hasAttendanceCard ? StatusTone.info : StatusTone.neutral,
                          icon: Icons.contactless_outlined,
                          dense: true,
                        ),
                        if (detail.bringsOwnMeal)
                          AppStatusChip(
                            label: l10n.studentMealBringOwnBadge,
                            tone: StatusTone.warning,
                            icon: Icons.lunch_dining_outlined,
                            dense: true,
                          ),
                        if (detail.foodTexture.trim().isNotEmpty &&
                            !const {'normal', 'regular'}.contains(detail.foodTexture.trim().toLowerCase()))
                          AppStatusChip(
                            label: l10n.studentFoodTextureBadge(
                              PreschoolEnums.foodTextureLabel(
                                detail.foodTexture,
                                Localizations.localeOf(context).languageCode,
                              ),
                            ),
                            tone: StatusTone.primary,
                            icon: Icons.soup_kitchen_outlined,
                            dense: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    LastUpdatedLabel(time: state.lastUpdated),
                  ],
                ),
              ),
            ],
          ),
        ),
        // (2) Cảnh báo dị ứng & bệnh nền đặt sát ngay dưới tên bé để giáo viên nhận diện tức thì.
        const SizedBox(height: AppSpacing.xs + 2),
        StudentHealthAlertCard(detail: detail),
        if (canCare || canAttendance || canMutate) ...[
          const SizedBox(height: AppSpacing.xs + 2),
          _StudentDetailActionGrid(
            canCare: canCare,
            canAttendance: canAttendance,
            canMutate: canMutate,
            writeLocked: writeLocked,
            onOpenCare: () => context.go('${AppPaths.teacherCare}?studentId=${Uri.encodeComponent(detail.summary.id)}'),
            onOpenMonthlyAttendance: () => showStudentMonthlyAttendanceSheet(
              context,
              studentId: detail.summary.id,
              studentName: detail.summary.fullName,
            ),
            onEditStudent: () => _openEditStudent(context, detail),
          ),
        ],
        // (3) Liên hệ khẩn cấp & người đón.
        AppSectionHeader(title: l10n.ptUpStudentEmergencySection),
        StudentEmergencyAndPickersSection(detail: detail),
        // (4) Điểm danh 30 ngày gần nhất.
        if (canAttendance) ...[
          AppSectionHeader(title: l10n.classroomsAttendance30dTitle),
          StudentAttendanceHistorySection(
            state: state,
            onRetry: () => bloc.add(const StudentDetailAttendanceRetried()),
          ),
        ],
        // (5) Thông tin cơ bản (BHYT che mặc định).
        AppSectionHeader(title: l10n.classroomsBasicInfoTitle),
        StudentBasicInfoCard(detail: detail),
        // (6) Cân đo, tiêm chủng & lịch sử chuyển lớp.
        StudentHealthRecordsSection(
          detail: detail,
          canMutate: canMutate,
          mutationLocked: writeLocked,
          onAddGrowth: () => showStudentGrowthSheet(context, detail: detail, bloc: bloc),
          onDeleteGrowth: (g) => _confirmDeleteGrowth(context, detail, g),
          onAddVaccination: () => showStudentVaccinationSheet(context, detail: detail, bloc: bloc),
          onDeleteVaccination: (v) => _confirmDeleteVax(context, detail, v),
        ),
        AppSectionHeader(title: l10n.rdHealthTransferHistorySection),
        StudentTransferHistorySection(
          state: state,
          onRetry: () => bloc.add(const StudentDetailTransferHistoryRetried()),
        ),
      ],
    );
  }
}

class _StudentDetailActionGrid extends StatelessWidget {
  const _StudentDetailActionGrid({
    required this.canCare,
    required this.canAttendance,
    required this.canMutate,
    required this.writeLocked,
    required this.onOpenCare,
    required this.onOpenMonthlyAttendance,
    required this.onEditStudent,
  });

  final bool canCare;
  final bool canAttendance;
  final bool canMutate;
  final bool writeLocked;
  final VoidCallback onOpenCare;
  final VoidCallback onOpenMonthlyAttendance;
  final VoidCallback onEditStudent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, box) {
        final pairTopRow = box.maxWidth >= 340 && textScale < 1.25 && canCare && canMutate;
        final careBtn = AppButton(
          label: l10n.rdClsOpenPersonalCareBtn,
          icon: Icons.favorite_border_rounded,
          variant: AppButtonVariant.tonal,
          onPressed: onOpenCare,
        );
        final editBtn = AppButton(
          label: l10n.rdClsEditStudentBtn,
          icon: Icons.edit_outlined,
          variant: AppButtonVariant.outlined,
          onPressed: writeLocked ? null : onEditStudent,
        );
        final attBtn = AppButton(
          label: l10n.rdClsOpenMonthlyAttBtn,
          icon: Icons.calendar_month_outlined,
          variant: AppButtonVariant.outlined,
          onPressed: onOpenMonthlyAttendance,
        );

        if (pairTopRow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(flex: 3, child: careBtn),
                  Expanded(flex: 2, child: editBtn),
                ],
              ),
              if (canAttendance) attBtn,
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [if (canCare) careBtn, if (canAttendance) attBtn, if (canMutate) editBtn],
        );
      },
    );
  }
}
