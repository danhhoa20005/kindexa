import 'package:equatable/equatable.dart';

/// Thiết bị chấm công sinh trắc học (`GET /timekeeping/devices`).
class BiometricDevice extends Equatable {
  const BiometricDevice({
    required this.id,
    required this.deviceCode,
    required this.name,
    required this.status,
    required this.enabled,
    this.campus = '',
    this.location = '',
    this.vendor = 'HIKVISION',
    this.model = '',
    this.host = '',
    this.maxUserCapacity = 500,
    this.currentStoredUsers = 0,
    this.currentStoredFaces = 0,
    this.unmappedCount = 0,
    this.lastSeenAt,
  });

  final String id;
  final String deviceCode;
  final String name;
  final String campus;
  final String location;
  final String vendor;
  final String model;
  final String host;
  final String status;
  final bool enabled;
  final int maxUserCapacity;
  final int currentStoredUsers;
  final int currentStoredFaces;
  final int unmappedCount;
  final DateTime? lastSeenAt;

  @override
  List<Object?> get props => [
    id,
    deviceCode,
    name,
    campus,
    location,
    vendor,
    model,
    host,
    status,
    enabled,
    maxUserCapacity,
    currentStoredUsers,
    currentStoredFaces,
    unmappedCount,
    lastSeenAt,
  ];
}

/// Ứng viên gắn ánh xạ khuôn mặt trên máy chấm công (`quickLinkCandidates`).
class QuickLinkCandidate extends Equatable {
  const QuickLinkCandidate({
    required this.subjectType,
    required this.subjectId,
    required this.mappingSubjectId,
    required this.personCode,
    required this.fullName,
    this.campus = '',
    this.roleOrClassLabel = '',
  });

  final String subjectType;
  final String subjectId;
  final String mappingSubjectId;
  final String personCode;
  final String fullName;
  final String campus;
  final String roleOrClassLabel;

  /// ID gửi lên `POST /timekeeping/devices/:id/person-mappings` (`User._id` hoặc `Student._id`).
  String get effectiveMappingId => mappingSubjectId.isNotEmpty ? mappingSubjectId : subjectId;

  @override
  List<Object?> get props => [subjectType, subjectId, mappingSubjectId, personCode, fullName, campus, roleOrClassLabel];
}

/// Tổng quan sinh trắc học toàn trường (`GET /timekeeping/biometric-overview`).
class BiometricOverview extends Equatable {
  const BiometricOverview({
    required this.schoolName,
    required this.totalDevices,
    required this.totalSlotCapacity,
    required this.activeWithCodeCount,
    required this.activeStaffCount,
    required this.activeStudentCount,
    required this.withBiometricFaceCount,
    required this.storedOnDevicesCount,
    required this.unmatchedOnDevicesCount,
    this.withStudentCardCount = 0,
    this.devices = const [],
    this.quickLinkCandidates = const [],
  });

  final String schoolName;
  final int totalDevices;
  final int totalSlotCapacity;
  final int activeWithCodeCount;
  final int activeStaffCount;
  final int activeStudentCount;
  final int withBiometricFaceCount;
  final int withStudentCardCount;
  final int storedOnDevicesCount;
  final int unmatchedOnDevicesCount;
  final List<BiometricDevice> devices;
  final List<QuickLinkCandidate> quickLinkCandidates;

  @override
  List<Object?> get props => [
    schoolName,
    totalDevices,
    totalSlotCapacity,
    activeWithCodeCount,
    activeStaffCount,
    activeStudentCount,
    withBiometricFaceCount,
    withStudentCardCount,
    storedOnDevicesCount,
    unmatchedOnDevicesCount,
    devices,
    quickLinkCandidates,
  ];
}

/// Sự kiện quét máy chưa gắn hồ sơ (`GET /timekeeping/devices-unmapped`).
class UnmappedScanEvent extends Equatable {
  const UnmappedScanEvent({
    required this.id,
    required this.deviceCode,
    required this.externalPersonId,
    required this.eventType,
    required this.authenticationMethod,
    this.occurredAt,
  });

  final String id;
  final String deviceCode;
  final String externalPersonId;
  final String eventType;
  final String authenticationMethod;
  final DateTime? occurredAt;

  @override
  List<Object?> get props => [id, deviceCode, externalPersonId, eventType, authenticationMethod, occurredAt];
}

/// Bản ghi ánh xạ ID máy ↔ Nhân sự / Học sinh (`GET /timekeeping/devices/:id/person-mappings`).
class DevicePersonMapping extends Equatable {
  const DevicePersonMapping({
    required this.id,
    required this.deviceId,
    required this.externalPersonId,
    required this.subjectType,
    required this.subjectId,
    required this.displayName,
    this.personCode = '',
    this.note = '',
    this.active = true,
    this.lastMatchedAt,
  });

  final String id;
  final String deviceId;
  final String externalPersonId;
  final String subjectType;
  final String subjectId;
  final String displayName;
  final String personCode;
  final String note;
  final bool active;
  final DateTime? lastMatchedAt;

  @override
  List<Object?> get props => [
    id,
    deviceId,
    externalPersonId,
    subjectType,
    subjectId,
    displayName,
    personCode,
    note,
    active,
    lastMatchedAt,
  ];
}
