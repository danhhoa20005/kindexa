import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../mappers/guard_dashboard_mapper.dart';
import '../mappers/guard_logs_mapper.dart';
import 'guard_ops_base.dart';

/// Các thao tác tổng quan trực cổng, sự cố an ninh, bàn giao ca trực
/// và kích hoạt chế độ khẩn cấp của `GuardOpsRepository`.
mixin GuardLogsSafetyOpsMixin on GuardOpsBaseRepository {
  Future<Result<GuardEmergencyMode?>> getEmergencyMode({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardEmergencyMode, cancellation: cancellation);
      final map = requireMap(body);
      return GuardDashboardMapper.emergencyMode(map['data']);
    });
  }

  Future<Result<GuardEmergencyMode>> activateEmergencyMode(ActivateGuardEmergencyParams params) {
    return guardResult(() async {
      final body = await api.post(
        ApiEndpoints.guardEmergencyMode,
        body: {
          'level': params.level.apiValue,
          'title': params.title.trim(),
          'instructions': params.instructions.trim(),
        },
      );
      final parsed = GuardDashboardMapper.emergencyMode(requireDataMap(body));
      return parsed ??
          GuardEmergencyMode(
            id: '',
            level: params.level,
            title: params.title.trim(),
            instructions: params.instructions.trim(),
            status: 'active',
          );
    });
  }

  Future<Result<GuardEmergencyMode?>> resolveEmergencyMode({
    required String emergencyId,
    required String resolutionNote,
  }) {
    return guardResult(() async {
      final body = await api.patch(
        ApiEndpoints.guardEmergencyModeResolve(emergencyId),
        body: {'resolutionNote': resolutionNote.trim()},
      );
      final map = requireMap(body);
      return GuardDashboardMapper.emergencyMode(map['data']);
    });
  }

  Future<Result<GuardDashboardSummary>> getDashboard({required String dateKey, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardDashboard, query: {'date': dateKey}, cancellation: cancellation);
      return GuardDashboardMapper.dashboard(requireDataMap(body));
    });
  }

  Future<Result<List<GuardLiveScanEvent>>> getLiveScanEvents({int limit = 12, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(
        ApiEndpoints.timekeepingLiveEvents,
        query: {'limit': limit},
        cancellation: cancellation,
      );
      return readList(body).map(GuardDashboardMapper.liveScanEvent).toList(growable: false);
    });
  }

  Future<Result<List<GuardIncident>>> getIncidents({String? status, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardIncidents, query: {'status': status}, cancellation: cancellation);
      return readList(body).map(GuardLogsMapper.incident).toList(growable: false);
    });
  }

  Future<Result<GuardIncident>> createIncident(CreateGuardIncidentParams params) {
    return guardResult(() async {
      final body = await api.post(
        ApiEndpoints.guardIncidents,
        body: {
          'category': params.category,
          'severity': params.severity,
          'location': params.location.trim(),
          'description': params.description.trim(),
          'actionTaken': params.actionTaken.trim(),
          'studentId': params.studentId.trim().isEmpty ? null : params.studentId.trim(),
          'clientEventId': nextClientEventId('incident'),
          'occurredAt': nowIsoUtc(),
        },
      );
      return GuardLogsMapper.incident(requireDataMap(body));
    });
  }

  Future<Result<GuardIncident>> updateIncidentStatus({
    required String incidentId,
    required GuardIncidentUpdateStatus status,
    String resolutionNote = '',
  }) {
    return guardResult(() async {
      final body = await api.patch(
        ApiEndpoints.guardIncident(incidentId),
        body: {'status': status.apiValue, 'resolutionNote': resolutionNote.trim()},
      );
      return GuardLogsMapper.incident(requireDataMap(body));
    });
  }

  Future<Result<List<GuardShiftHandover>>> getHandovers({required String dateKey, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardHandovers, query: {'date': dateKey}, cancellation: cancellation);
      return readList(body).map(GuardDashboardMapper.handover).toList(growable: false);
    });
  }

  Future<Result<List<GuardReceiver>>> getReceivers({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await api.get(ApiEndpoints.guardReceivers, cancellation: cancellation);
      return readList(body).map(GuardDashboardMapper.receiver).toList(growable: false);
    });
  }

  Future<Result<GuardShiftHandover>> createHandover(CreateGuardHandoverParams params) {
    return guardResult(() async {
      final body = await api.post(
        ApiEndpoints.guardHandovers,
        body: {
          'shiftName': params.shiftName.apiValue,
          'receiverId': params.receiverId,
          'keysAndEquipment': params.keysAndEquipment.trim(),
          'notes': params.notes.trim(),
        },
      );
      return GuardDashboardMapper.handover(requireDataMap(body));
    });
  }

  Future<Result<GuardShiftHandover>> acceptHandover({required String handoverId, String acceptanceNote = ''}) {
    return guardResult(() async {
      final body = await api.patch(
        ApiEndpoints.guardHandoverAccept(handoverId),
        body: {'acceptanceNote': acceptanceNote.trim()},
      );
      return GuardDashboardMapper.handover(requireDataMap(body));
    });
  }
}
