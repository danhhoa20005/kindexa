import 'package:flutter/material.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_row.dart';
import '../bloc/parent_attendance_bloc.dart';
import '../bloc/teacher_attendance_bloc.dart';
import 'student_attendance_history_sheet.dart';

/// Thẻ điểm danh cho một học sinh: chân dung khuôn mặt + ngày sinh dễ nhận diện,
/// 2 nút trạng thái tối giản (Có mặt / Vắng), ghi chú và phản hồi lỗi riêng từng dòng.
class TeacherAttendanceRowCard extends StatelessWidget {
  const TeacherAttendanceRowCard({
    super.key,
    required this.row,
    required this.enabled,
    required this.onStatusSelected,
    required this.onEditNote,
    this.rowResult,
  });

  final AttendanceRow row;
  final bool enabled;
  final ValueChanged<AttendanceStatus> onStatusSelected;
  final VoidCallback onEditNote;
  final RowSaveResult? rowResult;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final isArrived = TeacherAttendanceState.isArrivedStatus(row.draftStatus);
    final isAbsent = TeacherAttendanceState.isAbsentStatus(row.draftStatus);
    final Color cardColor = isArrived
        ? Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.38 : 0.56)!
        : Color.lerp(
            scheme.surface,
            semantic.dangerContainer,
            isAbsent ? (isDark ? 0.42 : 0.60) : (isDark ? 0.22 : 0.32),
          )!;
    final Color cardBorderColor = isArrived ? semantic.success : semantic.danger;
    final metaParts = [if (row.record?.checkInTime != null) Formatters.time(row.record!.checkInTime)];
    final stackButtons = MediaQuery.sizeOf(context).width < 340 || MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    // Bảo toàn trạng thái gốc từ đơn nghỉ phép đã duyệt (`absent_permission`) hoặc ghi nhận `late`
    // từ backend để giáo viên chạm lại trên giao diện 2 nút mầm non không vô tình xóa quyền hoàn tiền ăn.
    final presentTarget = row.record?.status == AttendanceStatus.late
        ? AttendanceStatus.late
        : AttendanceStatus.present;
    final absentTarget = row.record?.status == AttendanceStatus.absentPermission
        ? AttendanceStatus.absentPermission
        : AttendanceStatus.absent;
    final presentBtn = _StatusOption(
      studentName: row.student.fullName,
      status: AttendanceStatus.present,
      selected: isArrived,
      enabled: enabled,
      onTap: () => onStatusSelected(presentTarget),
    );
    final absentBtn = _StatusOption(
      studentName: row.student.fullName,
      status: AttendanceStatus.absent,
      selected: isAbsent,
      enabled: enabled,
      onTap: () => onStatusSelected(absentTarget),
    );

    return AppCard(
      color: cardColor,
      borderColor: cardBorderColor,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(row: row, metaText: metaParts.join(' · '), enabled: enabled, onEditNote: onEditNote),
          if ((row.record != null &&
                  (row.record!.attendanceMethod == 'card' ||
                      row.record!.attendanceMethod == 'rfid' ||
                      row.record!.skipAfternoonSnack)) ||
              row.leaveNotice != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (row.record != null &&
                    (row.record!.attendanceMethod == 'card' || row.record!.attendanceMethod == 'rfid'))
                  AppStatusChip(
                    label: context.l10n.ptUpRfidCheckInBadge,
                    tone: StatusTone.info,
                    icon: Icons.contactless_rounded,
                    dense: true,
                  ),
                if (row.record != null && row.record!.skipAfternoonSnack)
                  AppStatusChip(
                    label: context.l10n.ptUpSkipAfternoonSnackBadge,
                    tone: StatusTone.warning,
                    icon: Icons.no_meals_outlined,
                    dense: true,
                  ),
                if (row.leaveNotice != null)
                  AppStatusChip(
                    label: row.leaveNotice!.isApproved
                        ? context.l10n.ptFastAttLeaveApproved(row.leaveNotice!.reason)
                        : context.l10n.ptFastAttLeavePending(row.leaveNotice!.reason),
                    tone: row.leaveNotice!.isApproved ? StatusTone.info : StatusTone.warning,
                    icon: row.leaveNotice!.isApproved ? Icons.event_available_rounded : Icons.pending_actions_rounded,
                    dense: true,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xxs),
          if (stackButtons)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                presentBtn,
                const SizedBox(height: AppSpacing.xxs),
                absentBtn,
              ],
            )
          else
            Row(
              children: [
                Expanded(child: presentBtn),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: absentBtn),
              ],
            ),
          if (row.draftNote.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sticky_note_2_outlined, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: AppReadableText(
                    row.draftNote.trim(),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    preferSingleLine: false,
                  ),
                ),
              ],
            ),
          ],
          if (rowResult != null && !rowResult!.isOk) ...[
            const SizedBox(height: AppSpacing.xxs),
            _RowResultBanner(result: rowResult!),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.row, required this.metaText, required this.enabled, required this.onEditNote});

  final AttendanceRow row;
  final String metaText;
  final bool enabled;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final student = row.student;
    final hasNote = row.draftNote.trim().isNotEmpty;
    final shortSub = [
      if (metaText.isNotEmpty) metaText,
      if (student.birthDate != null) Formatters.date(student.birthDate),
    ].join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _ChildFaceBadge(student: student, onTap: () => _showStudentIdentityDialog(context, student)),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppReadableText(
                student.fullName,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (shortSub.isNotEmpty) ...[
                const SizedBox(height: 1),
                AppReadableText(
                  shortSub,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
        if (sl.isRegistered<ParentAttendanceBloc>() && student.id.isNotEmpty)
          IconButton(
            tooltip: l10n.ptUpStudentAttHistoryTooltip,
            onPressed: () => showStudentAttendanceHistorySheet(context, student: student),
            icon: Icon(Icons.history_rounded, color: theme.colorScheme.onSurfaceVariant),
          ),
        IconButton(
          tooltip: hasNote ? l10n.attendanceEditNote : l10n.attendanceAddNote,
          onPressed: (enabled && row.draftStatus != null) ? onEditNote : null,
          icon: Icon(
            hasNote ? Icons.sticky_note_2_rounded : Icons.note_add_outlined,
            color: hasNote ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Khung ảnh khuôn mặt học sinh 40×40dp nằm trong vùng chạm ≥ 48×48dp; chạm để phóng to đối chiếu.
class _ChildFaceBadge extends StatelessWidget {
  const _ChildFaceBadge({required this.student, required this.onTap});

  final StudentSummary student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final hasPhoto = student.avatarUrl.trim().isNotEmpty;
    const double faceSize = 40;
    return Semantics(
      button: true,
      enabled: true,
      label: l10n.attendanceViewChildIdentity(student.fullName),
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: l10n.attendanceViewChildIdentity(student.fullName),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(faceSize * 0.30),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(faceSize * 0.30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AppAvatar(
                      name: student.fullName,
                      photoUrl: student.avatarUrl,
                      size: faceSize,
                      highlightFrame: true,
                    ),
                    if (hasPhoto)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 16,
                          height: 16,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.surface, width: 1.5),
                          ),
                          child: Icon(Icons.zoom_in_rounded, size: 10, color: scheme.onPrimary),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showStudentIdentityDialog(BuildContext context, StudentSummary student) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final hasPhoto = student.avatarUrl.trim().isNotEmpty;
  final birthDateText = student.birthDate != null
      ? l10n.attendanceBirthDateLabel(Formatters.date(student.birthDate))
      : l10n.attendanceBirthDateMissing;
  return showDialog<void>(
    context: context,
    builder: (dialogCtx) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppReadableText(
              l10n.attendanceChildIdentityTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: AppAvatar(
                name: student.fullName,
                photoUrl: student.avatarUrl,
                size: (MediaQuery.sizeOf(dialogCtx).shortestSide * 0.45).clamp(88.0, 180.0),
                highlightFrame: true,
              ),
            ),
            if (!hasPhoto) ...[
              const SizedBox(height: AppSpacing.xs),
              AppReadableText(
                l10n.attendanceNoFacePhoto,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                preferSingleLine: false,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppReadableText(
              student.fullName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: AppRadius.input,
                border: Border.all(color: context.tactile.outlineSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cake_outlined, size: 16, color: scheme.primary),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: AppReadableText(
                          birthDateText,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  if (student.studentCode.isNotEmpty || student.className.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    AppReadableText(
                      [
                        if (student.studentCode.isNotEmpty) '${l10n.classroomsStudentCode}: ${student.studentCode}',
                        if (student.className.isNotEmpty) student.className,
                      ].join(' · '),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.commonClose,
              variant: AppButtonVariant.outlined,
              onPressed: () => Navigator.of(dialogCtx).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Nút chọn trạng thái điểm danh (Có mặt / Vắng): luôn có icon + nhãn chữ + touch ≥ 48dp.
class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.studentName,
    required this.status,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String studentName;
  final AttendanceStatus status;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final presentation = StatusPresentation.attendance(context, status.apiValue);
    final (toneBg, toneFg) = AppStatusChip.toneColors(context, presentation.tone);
    final bg = selected ? toneBg : theme.colorScheme.surface;
    final fg = selected ? toneFg : theme.colorScheme.onSurfaceVariant;
    final border = selected ? toneFg : context.tactile.outlineInteractive;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: '$studentName, ${presentation.label}',
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.input,
          side: BorderSide(color: border, width: selected ? 1.5 : 1.2),
        ),
        child: InkWell(
          borderRadius: AppRadius.input,
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(presentation.icon, size: AppSizes.iconSm, color: fg),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: AppReadableText(
                      presentation.label,
                      preferSingleLine: true,
                      minSingleLineScale: 0.88,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: fg,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RowResultBanner extends StatelessWidget {
  const _RowResultBanner({required this.result});

  final RowSaveResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final (bg, fg, icon, text) = switch (result.status) {
      RowSaveStatus.unknown => (
        semantic.warningContainer,
        semantic.warning,
        Icons.help_outline_rounded,
        l10n.attendanceRowUnknown,
      ),
      RowSaveStatus.alreadyExists => (
        semantic.infoContainer,
        semantic.info,
        Icons.info_outline_rounded,
        l10n.attendanceRowAlreadyExists,
      ),
      RowSaveStatus.notAttempted => (
        semantic.infoContainer,
        semantic.info,
        Icons.pause_circle_outline_rounded,
        l10n.attendanceUnsavedTag,
      ),
      RowSaveStatus.failed => (
        semantic.dangerContainer,
        semantic.danger,
        Icons.error_outline_rounded,
        result.failure == null ? l10n.attendanceRowFailed : failureMessage(l10n, result.failure!),
      ),
      RowSaveStatus.saved => (semantic.successContainer, semantic.success, Icons.check_circle_outline, ''),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.input),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppSizes.iconSm, color: fg),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg)),
            ),
          ],
        ),
      ),
    );
  }
}
