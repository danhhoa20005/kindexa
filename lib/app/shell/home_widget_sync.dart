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
/// PRIVACY & HONESTY (`PT-P0-02`, `PT-P0-03`, `AGENTS.md`):
/// - Mặc định (`includePersonalDetails = false`) chỉ xuất tổng quan không định danh
///   (`Kindexa • Có cập nhật mới • Mở ứng dụng để xem chi tiết`) để tuyệt đối không lưu
///   danh tính trẻ, lớp học, người đón hay nội dung ăn/ngủ xuống bộ nhớ đĩa ngoài màn hình khóa.
/// - Ngay cả khi chế độ chi tiết trong bộ nhớ được bật để kiểm thử định dạng, nếu `child.id != state.studentId`
///   thì bắt buộc hạ về gói không định danh để chặn ghép nhầm dữ liệu giữa 2 bé, và không bao giờ lấy
///   nhật ký lớp chung (`classCare`) thay cho dữ liệu riêng của bé (`personalCare`).
HomeWidgetSnapshot buildParentHomeWidgetSnapshot({
  required AppLocalizations l10n,
  required String locale,
  required StudentSummary? child,
  required String schoolName,
  required ParentHomeState state,
  required bool showAttendance,
  required bool showPickup,
  required bool showCare,
  bool includePersonalDetails = false,
  DateTime? now,
}) {
  final stamp = Formatters.time(now ?? state.lastUpdated ?? DateTime.now(), locale);
  final updatedLabel = l10n.homeWidgetUpdatedShort(stamp);
  final action1Label = showPickup ? l10n.navPickup : (showAttendance ? l10n.brandKitModAttendance : null);
  final action1Route = showPickup ? AppPaths.parentPickup : (showAttendance ? AttendancePaths.parent : null);
  final action2Label = showCare ? l10n.navCareBook : null;
  final action2Route = showCare ? AppPaths.parentCare : null;

  final scopeMatched = child != null && state.studentId != null && child.id == state.studentId;
  if (!includePersonalDetails || !scopeMatched) {
    return HomeWidgetSnapshot(
      roleKind: 'parent',
      title: l10n.authBrandShort,
      subtitle: l10n.settingsRoleParent,
      badgeLabel: l10n.homeWidgetPrivacyBadge,
      tone: HomeWidgetTone.neutral,
      metricText: l10n.homeWidgetPrivacyBadge,
      primaryLine: l10n.homeWidgetPrivacyOpenToView,
      secondaryLine: l10n.homeWidgetPrivacyProtectedNote,
      updatedLabel: updatedLabel,
      cardRoute: AppPaths.parentHome,
      action1Label: action1Label,
      action1Route: action1Route,
      action2Label: action2Label,
      action2Route: action2Route,
    );
  }

  final title = child.fullName.trim().isNotEmpty ? child.fullName.trim() : l10n.authBrandShort;
  final classPart = child.className.trim();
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
    action1Label: action1Label,
    action1Route: action1Route,
    action2Label: action2Label,
    action2Route: action2Route,
  );
}

String _buildSafeParentCareLine({
  required AppLocalizations l10n,
  required ParentHomeState state,
  required bool showCare,
}) {
  if (!showCare) return '';
  final personal = state.personalCare.data;
  final legacy = state.care.data;

  // PT-P1-03: Chỉ lấy dữ liệu cá nhân của bé (hoặc legacy test fixture), không ghép nhật ký lớp chung.
  final meals = _firstNonEmpty([personal?.meals, legacy?.meals]);
  final sleep = _firstNonEmpty([personal?.sleep, legacy?.sleep]);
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
/// PRIVACY (`PT-P0-02`, `PT-P0-03`, `AGENTS.md`):
/// - Mặc định (`includePersonalDetails = false`) chỉ xuất tổng quan không định danh kèm lối tắt xác thực.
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
  bool includePersonalDetails = false,
  DateTime? now,
}) {
  final stamp = Formatters.time(now ?? state.lastUpdated ?? DateTime.now(), locale);
  final updatedLabel = l10n.homeWidgetUpdatedShort(stamp);
  final action1Label = showAttendance ? l10n.brandKitModAttendance : null;
  final action1Route = showAttendance ? AttendancePaths.teacher : null;
  final action2Label = showPickup ? l10n.navPickup : (showCare ? l10n.navCare : null);
  final action2Route = showPickup ? ClassroomsPaths.teacherPickups : (showCare ? AppPaths.teacherCare : null);

  final scopeMatched = classroom == null || (state.classroomId != null && classroom.id == state.classroomId);
  if (!includePersonalDetails || !scopeMatched) {
    return HomeWidgetSnapshot(
      roleKind: 'teacher',
      title: l10n.authBrandShort,
      subtitle: l10n.teacherHomeTitle,
      badgeLabel: l10n.homeWidgetPrivacyBadge,
      tone: HomeWidgetTone.neutral,
      metricText: l10n.homeWidgetPrivacyBadge,
      primaryLine: l10n.homeWidgetPrivacyOpenToView,
      secondaryLine: l10n.homeWidgetPrivacyProtectedNote,
      updatedLabel: updatedLabel,
      cardRoute: AppPaths.teacherHome,
      action1Label: action1Label,
      action1Route: action1Route,
      action2Label: action2Label,
      action2Route: action2Route,
    );
  }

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
    action1Label: action1Label,
    action1Route: action1Route,
    action2Label: action2Label,
    action2Route: action2Route,
  );
}

/// Dựng gói dữ liệu gọn không định danh cá nhân cho các vai trò nhân sự nội bộ khác.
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
    title: l10n.authBrandShort,
    subtitle: roleLabel,
    badgeLabel: roleLabel,
    tone: HomeWidgetTone.neutral,
    metricText: roleLabel,
    primaryLine: l10n.homeWidgetStaffReadyLine(roleLabel),
    secondaryLine: l10n.homeWidgetPrivacyProtectedNote,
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

    final childState = context.read<ChildSelectorBloc>().state;
    final selectedChild = childState.selected;
    if (selectedChild == null) {
      if (childState.status == LoadStatus.empty || childState.status == LoadStatus.success) {
        unawaited(sl<HomeScreenWidgetService>().clear());
      }
      return;
    }

    final homeState = context.read<ParentHomeBloc>().state;
    // PT-P0-02: Nếu người dùng vừa đổi bé mà ParentHomeBloc chưa chuyển sang đúng studentId mới,
    // xóa ngay gói tiện ích cũ để tuyệt đối không tồn tại frame/snapshot lệch scope A/B.
    if (homeState.studentId != selectedChild.id) {
      unawaited(sl<HomeScreenWidgetService>().clear());
      return;
    }

    final attStatus = homeState.attendance.status;
    if (attStatus == LoadStatus.initial || (attStatus == LoadStatus.loading && homeState.attendance.data == null)) {
      return;
    }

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
          listenWhen: (a, b) => a.selectedId != b.selectedId || a.selected != b.selected || a.status != b.status,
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

  ClassSelectorBloc? _maybeClassBloc(BuildContext context) {
    try {
      return context.read<ClassSelectorBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _syncIfReady() {
    if (!sl.isRegistered<HomeScreenWidgetService>()) return;
    final authState = context.read<AuthBloc>().state;
    if (authState.status != AuthStatus.authenticated || authState.role != UserRole.teacher) return;

    final classBloc = _maybeClassBloc(context);
    final selectedClassroom = classBloc?.state.selected;
    if (classBloc != null && selectedClassroom == null) {
      if (classBloc.state.status == LoadStatus.empty || classBloc.state.status == LoadStatus.success) {
        unawaited(sl<HomeScreenWidgetService>().clear());
      }
      return;
    }

    final homeState = context.read<TeacherHomeBloc>().state;
    if (homeState.classroomId == null || (selectedClassroom != null && homeState.classroomId != selectedClassroom.id)) {
      unawaited(sl<HomeScreenWidgetService>().clear());
      return;
    }

    final hasAnyData = homeState.classOverview.hasData || homeState.pickup.hasData || homeState.todayCare.hasData;
    if (!hasAnyData) return;

    final snapshot = buildTeacherHomeWidgetSnapshot(
      l10n: context.l10n,
      locale: Localizations.localeOf(context).languageCode,
      classroom: selectedClassroom,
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
    final classBloc = _maybeClassBloc(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<TeacherHomeBloc, TeacherHomeState>(
          listenWhen: (a, b) =>
              a.classroomId != b.classroomId ||
              a.classOverview != b.classOverview ||
              a.pickup != b.pickup ||
              a.todayCare != b.todayCare,
          listener: (_, _) => _syncIfReady(),
        ),
        if (classBloc != null)
          BlocListener<ClassSelectorBloc, ClassSelectorState>(
            bloc: classBloc,
            listenWhen: (a, b) => a.selectedId != b.selectedId || a.selected != b.selected || a.status != b.status,
            listener: (_, _) => _syncIfReady(),
          ),
      ],
      child: widget.child,
    );
  }
}
