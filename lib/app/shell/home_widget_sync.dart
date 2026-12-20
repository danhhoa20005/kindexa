import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/bloc/load_status.dart';
import '../../core/formatting/formatters.dart';
import '../../core/localization/l10n.dart';
import '../../core/platform/home_screen_widget_service.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/classrooms/domain/entities/classroom.dart';
import '../../features/classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../features/parent_home/presentation/bloc/parent_home_bloc.dart';
import '../../features/students/domain/entities/student.dart';
import '../../features/students/presentation/bloc/child_selector_bloc.dart';
import '../../features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../di/injector.dart';
import '../router/app_paths.dart';
import 'tenant_module_gate.dart';

/// Dựng gói dữ liệu tiện ích màn hình chính an toàn cho Phụ huynh (`roleKind = 'parent'`).
///
/// PRIVACY & HONESTY:
/// - Chỉ báo `"Đã đón về"` khi `todayPickup?.status == 'confirmed'` hoặc `attendance?.checkOutTime != null`.
/// - Không gán tên người đón dự kiến/đã hủy vào giờ ra về chưa xác nhận.
/// - Chỉ lấy tóm tắt bữa ăn & giấc ngủ; tuyệt đối không xuất ghi chú y tế, dị ứng, lưu ý riêng hay mã OTP.
HomeWidgetSnapshot buildParentHomeWidgetSnapshot({
  required AppLocalizations l10n,
  required String locale,
  required StudentSummary? child,
  required String schoolName,
  required ParentHomeState state,
  required bool showAttendance,
  required bool showPickup,
  required bool showCare,
  DateTime? now,
}) {
  final stamp = Formatters.time(now ?? state.lastUpdated ?? DateTime.now(), locale);
  final updatedLabel = l10n.homeWidgetUpdatedShort(stamp);
  final title = (child?.fullName.trim().isNotEmpty ?? false) ? child!.fullName.trim() : l10n.authBrandShort;
  final classPart = child?.className.trim() ?? '';
  final schoolPart = schoolName.trim();
  final subtitle = [if (classPart.isNotEmpty) classPart, if (schoolPart.isNotEmpty) schoolPart].join(' · ');

  final attData = showAttendance ? state.attendance.data : null;
  final pickupData = showPickup ? state.todayPickup.data : null;
  final isConfirmedHandover = (pickupData?.isConfirmed ?? false) || attData?.checkOutTime != null;
  final checkIn = attData?.checkInTime != null ? Formatters.time(attData!.checkInTime, locale) : null;
  final checkOut = attData?.checkOutTime != null ? Formatters.time(attData!.checkOutTime, locale) : null;

  final String badgeLabel;
  final String metricText;
  final HomeWidgetTone tone;
  String primaryLine;

  if (isConfirmedHandover) {
    badgeLabel = l10n.ptUpHandoverConfirmedTitle;
    metricText = l10n.ptUpHandoverConfirmedTitle;
    tone = HomeWidgetTone.positive;
    final confirmed = (pickupData?.isConfirmed ?? false) ? pickupData : null;
    final picker = confirmed?.pickerName.trim() ?? '';
    final confirmedTime = confirmed?.confirmedAt != null
        ? Formatters.time(confirmed!.confirmedAt, locale)
        : (checkOut ?? '—');
    primaryLine = picker.isNotEmpty
        ? l10n.ptUpHandoverConfirmedSub(picker, confirmedTime)
        : l10n.parentHomeCheckOut(confirmedTime);
  } else {
    final statusRaw = attData?.status?.trim() ?? '';
    badgeLabel = showAttendance ? _attendanceLabelForWidget(l10n, statusRaw) : l10n.commonToday;
    metricText = badgeLabel;
    tone = switch (statusRaw) {
      'present' || 'late' => HomeWidgetTone.positive,
      'absent' || 'absent_permission' || 'absent_no_permission' => HomeWidgetTone.danger,
      _ => HomeWidgetTone.warning,
    };

    if (showPickup && (statusRaw == 'present' || statusRaw == 'late') && pickupData?.status == 'scheduled') {
      final scheduledPicker = pickupData!.pickerName.trim().isNotEmpty
          ? pickupData.pickerName.trim()
          : l10n.statusScheduled;
      final scheduledTime = pickupData.expectedPickupTime.trim().isNotEmpty
          ? pickupData.expectedPickupTime.trim()
          : '—';
      final scheduledLine = l10n.ptUpScheduledPickupSub(scheduledPicker, scheduledTime);
      primaryLine = checkIn != null ? '${l10n.parentHomeCheckIn(checkIn)} · $scheduledLine' : scheduledLine;
    } else if (checkIn != null) {
      primaryLine = l10n.parentHomeCheckIn(checkIn);
    } else if (showAttendance && statusRaw.isEmpty) {
      primaryLine = l10n.parentHomeAttendanceEmpty;
    } else if (showPickup) {
      primaryLine = l10n.homeWidgetPickupPending;
    } else {
      primaryLine = l10n.commonToday;
    }
  }

  final secondaryLine = _buildSafeParentCareLine(l10n: l10n, state: state, showCare: showCare);

  return HomeWidgetSnapshot(
    roleKind: 'parent',
    title: title,
    subtitle: subtitle,
    badgeLabel: badgeLabel,
    tone: tone,
    metricText: metricText,
    primaryLine: primaryLine,
    secondaryLine: secondaryLine,
    updatedLabel: updatedLabel,
    cardRoute: AppPaths.parentHome,
    action1Label: showPickup ? l10n.navPickup : (showAttendance ? l10n.brandKitModAttendance : null),
    action1Route: showPickup ? AppPaths.parentPickup : (showAttendance ? AttendancePaths.parent : null),
    action2Label: showCare ? l10n.navCareBook : null,
    action2Route: showCare ? AppPaths.parentCare : null,
  );
}

String _buildSafeParentCareLine({
  required AppLocalizations l10n,
  required ParentHomeState state,
  required bool showCare,
}) {
  if (!showCare) return '';
  final personal = state.personalCare.data;
  final classCare = state.classCare.data;
  final legacy = state.care.data;

  final meals = _firstNonEmpty([personal?.meals, classCare?.meals, legacy?.meals]);
  final sleep = _firstNonEmpty([personal?.sleep, classCare?.sleep, legacy?.sleep]);
  final parts = <String>[
    if (meals.isNotEmpty) sanitizeHomeWidgetFreeText(meals, maxLength: 34),
    if (sleep.isNotEmpty) sanitizeHomeWidgetFreeText(sleep, maxLength: 30),
  ];
  if (parts.isEmpty) return l10n.homeWidgetCarePending;
  return l10n.homeWidgetCareLine(parts.join(' · '));
}

String _attendanceLabelForWidget(AppLocalizations l10n, String status) => switch (status) {
  'present' || 'late' => l10n.statusPresent,
  'absent' || 'absent_permission' || 'absent_no_permission' => l10n.statusAbsent,
  '' => l10n.statusNotRecorded,
  _ => l10n.statusUnknown,
};

String _firstNonEmpty(List<String?> candidates) {
  for (final item in candidates) {
    final trimmed = item?.trim() ?? '';
    if (trimmed.isNotEmpty) return trimmed;
  }
  return '';
}

/// Dựng gói dữ liệu tiện ích màn hình chính cho Giáo viên (`roleKind = 'teacher'`).
///
/// PRIVACY:
/// - Hiển thị sĩ số lớp, số bé chờ đón / đã về / vắng và trạng thái gửi sổ chăm sóc lớp.
/// - Tuyệt đối không đưa tên học sinh dị ứng hay bệnh nền chi tiết ra ngoài màn hình chính.
HomeWidgetSnapshot buildTeacherHomeWidgetSnapshot({
  required AppLocalizations l10n,
  required String locale,
  required Classroom? classroom,
  required String schoolName,
  required TeacherHomeState state,
  required bool showAttendance,
  required bool showPickup,
  required bool showCare,
  DateTime? now,
}) {
  final stamp = Formatters.time(now ?? state.lastUpdated ?? DateTime.now(), locale);
  final updatedLabel = l10n.homeWidgetUpdatedShort(stamp);
  final overview = state.classOverview.data;
  final pickup = state.pickup.data;
  final care = state.todayCare.data;

  final className = _firstNonEmpty([overview?.className, classroom?.name, l10n.teacherHomeTitle]);
  final subtitle = schoolName.trim();

  final presentCount = overview != null ? (overview.present + overview.late) : (pickup?.presentCount ?? 0);
  final totalStudents = (overview?.hasExactHeadcount ?? false)
      ? overview!.totalStudents
      : (pickup != null && pickup.totalStudents > 0 ? pickup.totalStudents : (classroom?.studentCount ?? 0));
  final absentCount = overview != null ? (overview.absent + overview.absentPermission) : (pickup?.absentCount ?? 0);
  final unmarkedCount = overview != null ? overview.notRecordedCount : (pickup?.unmarkedCount ?? 0);

  final metricText = totalStudents > 0 ? '$presentCount/$totalStudents' : '$presentCount';
  final badgeLabel = totalStudents > 0
      ? l10n.homeWidgetTeacherPresentMetric(presentCount, totalStudents)
      : l10n.commonToday;

  final HomeWidgetTone tone;
  if (pickup?.isAllHandedOver ?? false) {
    tone = HomeWidgetTone.positive;
  } else if (unmarkedCount > 0 || (totalStudents > 0 && presentCount == 0 && absentCount == 0)) {
    tone = HomeWidgetTone.warning;
  } else {
    tone = HomeWidgetTone.positive;
  }

  final String primaryLine;
  if (showPickup && pickup != null) {
    primaryLine = l10n.homeWidgetTeacherPickupLine(pickup.waitingCount, pickup.departedCount, absentCount);
  } else if (unmarkedCount > 0) {
    primaryLine = l10n.homeWidgetTeacherUnmarkedLine(unmarkedCount);
  } else {
    primaryLine = badgeLabel;
  }

  final String secondaryLine;
  if (unmarkedCount > 0 && showPickup && pickup != null) {
    secondaryLine = l10n.homeWidgetTeacherUnmarkedLine(unmarkedCount);
  } else if (showCare && care != null) {
    secondaryLine = care.hasSentClassReport ? l10n.homeWidgetTeacherCareSent : l10n.homeWidgetTeacherCarePending;
  } else {
    secondaryLine = '';
  }

  return HomeWidgetSnapshot(
    roleKind: 'teacher',
    title: className,
    subtitle: subtitle,
    badgeLabel: badgeLabel,
    tone: tone,
    metricText: metricText,
    primaryLine: primaryLine,
    secondaryLine: secondaryLine,
    updatedLabel: updatedLabel,
    cardRoute: AppPaths.teacherHome,
    action1Label: showAttendance ? l10n.brandKitModAttendance : null,
    action1Route: showAttendance ? AttendancePaths.teacher : null,
    action2Label: showPickup ? l10n.navPickup : (showCare ? l10n.navCare : null),
    action2Route: showPickup ? ClassroomsPaths.teacherPickups : (showCare ? AppPaths.teacherCare : null),
  );
}

/// Dựng gói dữ liệu gọn cho các vai trò nhân sự nội bộ khác (`principal`, `chef`, `accountant`, `hr`, `guard`).
HomeWidgetSnapshot buildStaffHomeWidgetSnapshot({
  required AuthSession session,
  required AppLocalizations l10n,
  required String locale,
  DateTime? now,
}) {
  final roleLabel = session.user.role.defaultRoleLabel;
  final stamp = Formatters.time(now ?? DateTime.now(), locale);
  return HomeWidgetSnapshot(
    roleKind: 'staff',
    title: session.user.displayName.trim().isNotEmpty ? session.user.displayName.trim() : l10n.authBrandShort,
    subtitle: session.tenant.name.trim(),
    badgeLabel: roleLabel,
    tone: HomeWidgetTone.neutral,
    metricText: roleLabel,
    primaryLine: l10n.homeWidgetStaffReadyLine(roleLabel),
    secondaryLine: '',
    updatedLabel: l10n.homeWidgetUpdatedShort(stamp),
    cardRoute: AppPaths.homeFor(session.user.role),
  );
}

/// Tự động đồng bộ trạng thái `ParentHomeBloc` + `ChildSelectorBloc` xuống tiện ích ngoài màn hình.
class ParentHomeWidgetSyncListener extends StatefulWidget {
  const ParentHomeWidgetSyncListener({super.key, required this.child});

  final Widget child;

  @override
  State<ParentHomeWidgetSyncListener> createState() => _ParentHomeWidgetSyncListenerState();
}

class _ParentHomeWidgetSyncListenerState extends State<ParentHomeWidgetSyncListener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncIfReady();
    });
  }

  void _syncIfReady() {
    if (!sl.isRegistered<HomeScreenWidgetService>()) return;
    final authState = context.read<AuthBloc>().state;
    if (authState.status != AuthStatus.authenticated || authState.role != UserRole.parent) return;
    final homeState = context.read<ParentHomeBloc>().state;
    final attStatus = homeState.attendance.status;
    if (attStatus == LoadStatus.initial || (attStatus == LoadStatus.loading && homeState.attendance.data == null)) {
      return;
    }
    final selectedChild = context.read<ChildSelectorBloc>().state.selected;
    final snapshot = buildParentHomeWidgetSnapshot(
      l10n: context.l10n,
      locale: Localizations.localeOf(context).languageCode,
      child: selectedChild,
      schoolName: authState.session?.tenant.name ?? '',
      state: homeState,
      showAttendance: readTenantModuleEnabled(context, TenantModules.attendance),
      showPickup: readTenantModuleEnabled(context, TenantModules.pickups),
      showCare: readTenantModuleEnabled(context, TenantModules.dailyCare),
    );
    unawaited(sl<HomeScreenWidgetService>().updateSnapshot(snapshot));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ParentHomeBloc, ParentHomeState>(
          listenWhen: (a, b) =>
              a.studentId != b.studentId ||
              a.attendance != b.attendance ||
              a.todayPickup != b.todayPickup ||
              a.personalCare != b.personalCare ||
              a.classCare != b.classCare ||
              a.care != b.care,
          listener: (_, _) => _syncIfReady(),
        ),
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selected != b.selected,
          listener: (_, _) => _syncIfReady(),
        ),
      ],
      child: widget.child,
    );
  }
}

/// Tự động đồng bộ trạng thái `TeacherHomeBloc` + `ClassSelectorBloc` xuống tiện ích ngoài màn hình.
class TeacherHomeWidgetSyncListener extends StatefulWidget {
  const TeacherHomeWidgetSyncListener({super.key, required this.child});

  final Widget child;

  @override
  State<TeacherHomeWidgetSyncListener> createState() => _TeacherHomeWidgetSyncListenerState();
}

class _TeacherHomeWidgetSyncListenerState extends State<TeacherHomeWidgetSyncListener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncIfReady();
    });
  }

  Classroom? _readSelectedClassroom() {
    try {
      return context.read<ClassSelectorBloc>().state.selected;
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _syncIfReady() {
    if (!sl.isRegistered<HomeScreenWidgetService>()) return;
    final authState = context.read<AuthBloc>().state;
    if (authState.status != AuthStatus.authenticated || authState.role != UserRole.teacher) return;
    final homeState = context.read<TeacherHomeBloc>().state;
    if (homeState.classroomId == null) return;
    final hasAnyData = homeState.classOverview.hasData || homeState.pickup.hasData || homeState.todayCare.hasData;
    if (!hasAnyData) return;

    final snapshot = buildTeacherHomeWidgetSnapshot(
      l10n: context.l10n,
      locale: Localizations.localeOf(context).languageCode,
      classroom: _readSelectedClassroom(),
      schoolName: authState.session?.tenant.name ?? '',
      state: homeState,
      showAttendance: readTenantModuleEnabled(context, TenantModules.attendance),
      showPickup: readTenantModuleEnabled(context, TenantModules.pickups),
      showCare: readTenantModuleEnabled(context, TenantModules.dailyCare),
    );
    unawaited(sl<HomeScreenWidgetService>().updateSnapshot(snapshot));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TeacherHomeBloc, TeacherHomeState>(
      listenWhen: (a, b) =>
          a.classroomId != b.classroomId ||
          a.classOverview != b.classOverview ||
          a.pickup != b.pickup ||
          a.todayCare != b.todayCare,
      listener: (_, _) => _syncIfReady(),
      child: widget.child,
    );
  }
}
