import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import 'hr_attendance_event.dart';

/// Trạng thái chấm công toàn trường, nghỉ phép (chỉ xem) & sinh trắc học (Tab 3 HR).
class HrAttendanceState extends Equatable {
  const HrAttendanceState({
    required this.date,
    this.segment = HrAttendanceSegment.daily,
    this.status = LoadStatus.initial,
    this.submitStatus = SubmitStatus.idle,
    this.dailyReport,
    this.pendingCorrections = const [],
    this.liveEvents = const [],
    this.leaveOverview,
    this.leaveRequests = const [],
    this.biometricOverview,
    this.devices = const [],
    this.unmappedEvents = const [],
    this.selectedDeviceId,
    this.mappingsStatus = LoadStatus.initial,
    this.deviceMappings = const [],
    this.mappingsFailure,
    this.failure,
    this.partialFailure,
    this.actionFailure,
    this.actionMessage,
    this.lastUpdated,
  });

  final DateTime date;
  final HrAttendanceSegment segment;
  final LoadStatus status;
  final SubmitStatus submitStatus;
  final DailyTimekeepingReport? dailyReport;
  final List<PendingCorrectionItem> pendingCorrections;
  final List<LiveScanEvent> liveEvents;
  final LeaveOverviewReport? leaveOverview;
  final List<HrLeaveRequestItem> leaveRequests;
  final BiometricOverview? biometricOverview;
  final List<BiometricDevice> devices;
  final List<UnmappedScanEvent> unmappedEvents;
  final String? selectedDeviceId;
  final LoadStatus mappingsStatus;
  final List<DevicePersonMapping> deviceMappings;
  final Failure? mappingsFailure;
  final Failure? failure;
  final Failure? partialFailure;
  final Failure? actionFailure;
  final String? actionMessage;
  final DateTime? lastUpdated;

  HrAttendanceState copyWith({
    DateTime? date,
    HrAttendanceSegment? segment,
    LoadStatus? status,
    SubmitStatus? submitStatus,
    DailyTimekeepingReport? dailyReport,
    bool clearDailyReport = false,
    List<PendingCorrectionItem>? pendingCorrections,
    List<LiveScanEvent>? liveEvents,
    LeaveOverviewReport? leaveOverview,
    bool clearLeaveOverview = false,
    List<HrLeaveRequestItem>? leaveRequests,
    BiometricOverview? biometricOverview,
    List<BiometricDevice>? devices,
    List<UnmappedScanEvent>? unmappedEvents,
    String? selectedDeviceId,
    LoadStatus? mappingsStatus,
    List<DevicePersonMapping>? deviceMappings,
    Failure? mappingsFailure,
    bool clearMappingsFailure = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    String? actionMessage,
    bool clearActionMessage = false,
    DateTime? lastUpdated,
  }) => HrAttendanceState(
    date: date ?? this.date,
    segment: segment ?? this.segment,
    status: status ?? this.status,
    submitStatus: submitStatus ?? this.submitStatus,
    dailyReport: clearDailyReport ? null : (dailyReport ?? this.dailyReport),
    pendingCorrections: pendingCorrections ?? this.pendingCorrections,
    liveEvents: liveEvents ?? this.liveEvents,
    leaveOverview: clearLeaveOverview ? null : (leaveOverview ?? this.leaveOverview),
    leaveRequests: leaveRequests ?? this.leaveRequests,
    biometricOverview: biometricOverview ?? this.biometricOverview,
    devices: devices ?? this.devices,
    unmappedEvents: unmappedEvents ?? this.unmappedEvents,
    selectedDeviceId: selectedDeviceId ?? this.selectedDeviceId,
    mappingsStatus: mappingsStatus ?? this.mappingsStatus,
    deviceMappings: deviceMappings ?? this.deviceMappings,
    mappingsFailure: clearMappingsFailure ? null : (mappingsFailure ?? this.mappingsFailure),
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    actionMessage: clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    date,
    segment,
    status,
    submitStatus,
    dailyReport,
    pendingCorrections,
    liveEvents,
    leaveOverview,
    leaveRequests,
    biometricOverview,
    devices,
    unmappedEvents,
    selectedDeviceId,
    mappingsStatus,
    deviceMappings,
    mappingsFailure,
    failure,
    partialFailure,
    actionFailure,
    actionMessage,
    lastUpdated,
  ];
}
