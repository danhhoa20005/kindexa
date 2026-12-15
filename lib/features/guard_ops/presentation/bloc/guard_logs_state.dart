part of 'guard_logs_bloc.dart';

/// Trạng thái Tab 3 — Khách ra vào & Giao nhận hàng NCC (`GuardVisitorsDeliveriesPage`).
class GuardLogsState extends Equatable {
  const GuardLogsState({
    this.status = LoadStatus.initial,
    this.segment = GuardLogsSegment.visitors,
    this.dateKey = '',
    this.visitors = const [],
    this.expectedOrders = const [],
    this.deliveries = const [],
    this.failure,
    this.partialFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.unknownOutcome = false,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final GuardLogsSegment segment;
  final String dateKey;
  final List<GuardVisitor> visitors;
  final List<GuardExpectedOrder> expectedOrders;
  final List<GuardSupplierDelivery> deliveries;
  final Failure? failure;
  final Failure? partialFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final bool unknownOutcome;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;
  int get visitorsInsideCount => visitors.where((v) => v.isInside).length;
  int get deliveriesInsideCount => deliveries.where((d) => d.isInside).length;

  GuardLogsState copyWith({
    LoadStatus? status,
    GuardLogsSegment? segment,
    String? dateKey,
    List<GuardVisitor>? visitors,
    List<GuardExpectedOrder>? expectedOrders,
    List<GuardSupplierDelivery>? deliveries,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    bool? unknownOutcome,
    bool clearUnknownOutcome = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => GuardLogsState(
    status: status ?? this.status,
    segment: segment ?? this.segment,
    dateKey: dateKey ?? this.dateKey,
    visitors: visitors ?? this.visitors,
    expectedOrders: expectedOrders ?? this.expectedOrders,
    deliveries: deliveries ?? this.deliveries,
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    unknownOutcome: clearUnknownOutcome ? false : (unknownOutcome ?? this.unknownOutcome),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    segment,
    dateKey,
    visitors,
    expectedOrders,
    deliveries,
    failure,
    partialFailure,
    submitStatus,
    submitFailure,
    unknownOutcome,
    feedbackMessage,
    lastUpdated,
  ];
}
