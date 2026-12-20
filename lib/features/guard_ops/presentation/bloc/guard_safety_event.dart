part of 'guard_safety_bloc.dart';

/// Phân đoạn của Tab 4 — Sự cố an ninh & Bàn giao ca trực.
enum GuardSafetySegment { incidents, handovers }

/// Sự kiện của [GuardSafetyBloc].
sealed class GuardSafetyEvent extends Equatable {
  const GuardSafetyEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardSafetyLoaded extends GuardSafetyEvent {
  const GuardSafetyLoaded({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class GuardSafetyRefreshed extends GuardSafetyEvent {
  const GuardSafetyRefreshed();
}

final class GuardSafetySegmentChanged extends GuardSafetyEvent {
  const GuardSafetySegmentChanged(this.segment);

  final GuardSafetySegment segment;

  @override
  List<Object?> get props => [segment];
}

final class GuardIncidentCreated extends GuardSafetyEvent {
  const GuardIncidentCreated(this.params);

  final CreateGuardIncidentParams params;

  @override
  List<Object?> get props => [params];
}

/// Cập nhật trạng thái sự cố — CHỈ chấp nhận [GuardIncidentUpdateStatus.inProgress]
/// hoặc [GuardIncidentUpdateStatus.handedOver] (tuyệt đối không có `'closed'`).
final class GuardIncidentStatusUpdated extends GuardSafetyEvent {
  const GuardIncidentStatusUpdated({
    required this.incidentId,
    required this.currentStatus,
    required this.nextStatus,
    this.resolutionNote = '',
  });

  final String incidentId;
  final String currentStatus;
  final GuardIncidentUpdateStatus nextStatus;
  final String resolutionNote;

  @override
  List<Object?> get props => [incidentId, currentStatus, nextStatus, resolutionNote];
}

final class GuardHandoverCreated extends GuardSafetyEvent {
  const GuardHandoverCreated(this.params);

  final CreateGuardHandoverParams params;

  @override
  List<Object?> get props => [params];
}

final class GuardHandoverAccepted extends GuardSafetyEvent {
  const GuardHandoverAccepted({required this.handoverId, this.acceptanceNote = ''});

  final String handoverId;
  final String acceptanceNote;

  @override
  List<Object?> get props => [handoverId, acceptanceNote];
}

final class GuardEmergencyActivated extends GuardSafetyEvent {
  const GuardEmergencyActivated(this.params);

  final ActivateGuardEmergencyParams params;

  @override
  List<Object?> get props => [params];
}

final class GuardEmergencyResolved extends GuardSafetyEvent {
  const GuardEmergencyResolved({required this.emergencyId, required this.resolutionNote});

  final String emergencyId;
  final String resolutionNote;

  @override
  List<Object?> get props => [emergencyId, resolutionNote];
}

final class GuardSafetyFeedbackCleared extends GuardSafetyEvent {
  const GuardSafetyFeedbackCleared();
}
