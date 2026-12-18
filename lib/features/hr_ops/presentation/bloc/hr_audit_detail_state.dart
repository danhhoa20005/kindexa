import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../../domain/entities/hr_internal_audit_entities.dart';

/// Trạng thái chi tiết bản ghi kiểm toán & lịch sử duyệt HR (`HR13`).
class HrAuditDetailState extends Equatable {
  const HrAuditDetailState({
    this.detailStatus = LoadStatus.initial,
    this.detail,
    this.detailFailure,
    this.historyStatus = LoadStatus.initial,
    this.historyCategory,
    this.historyRows = const [],
    this.historyFailure,
  });

  final LoadStatus detailStatus;
  final HrAuditDetail? detail;
  final Failure? detailFailure;
  final LoadStatus historyStatus;
  final String? historyCategory;
  final List<HrAuditEntry> historyRows;
  final Failure? historyFailure;

  HrAuditDetailState copyWith({
    LoadStatus? detailStatus,
    HrAuditDetail? detail,
    bool clearDetail = false,
    Failure? detailFailure,
    bool clearDetailFailure = false,
    LoadStatus? historyStatus,
    String? historyCategory,
    bool clearHistoryCategory = false,
    List<HrAuditEntry>? historyRows,
    Failure? historyFailure,
    bool clearHistoryFailure = false,
  }) => HrAuditDetailState(
    detailStatus: detailStatus ?? this.detailStatus,
    detail: clearDetail ? null : (detail ?? this.detail),
    detailFailure: clearDetailFailure ? null : (detailFailure ?? this.detailFailure),
    historyStatus: historyStatus ?? this.historyStatus,
    historyCategory: clearHistoryCategory ? null : (historyCategory ?? this.historyCategory),
    historyRows: historyRows ?? this.historyRows,
    historyFailure: clearHistoryFailure ? null : (historyFailure ?? this.historyFailure),
  );

  @override
  List<Object?> get props => [
    detailStatus,
    detail,
    detailFailure,
    historyStatus,
    historyCategory,
    historyRows,
    historyFailure,
  ];
}
