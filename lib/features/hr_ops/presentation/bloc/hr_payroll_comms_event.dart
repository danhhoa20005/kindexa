import 'package:equatable/equatable.dart';

import '../../domain/entities/hr_payroll_comms_entities.dart';

/// Phân đoạn trong Tab 4 (Bảng lương tháng / Bảng công & Thông báo nội bộ / Nhật ký kiểm toán).
enum HrPayrollCommsSegment { payroll, internal, audit }

sealed class HrPayrollCommsEvent extends Equatable {
  const HrPayrollCommsEvent();

  @override
  List<Object?> get props => const [];
}

final class HrPayrollCommsStarted extends HrPayrollCommsEvent {
  const HrPayrollCommsStarted({this.month, this.hrEnabled, this.timekeepingEnabled});

  final HrPayrollMonth? month;
  final bool? hrEnabled;
  final bool? timekeepingEnabled;

  @override
  List<Object?> get props => [month, hrEnabled, timekeepingEnabled];
}

final class HrPayrollCommsRefreshed extends HrPayrollCommsEvent {
  const HrPayrollCommsRefreshed();
}

final class HrPayrollCommsSegmentChanged extends HrPayrollCommsEvent {
  const HrPayrollCommsSegmentChanged(this.segment);

  final HrPayrollCommsSegment segment;

  @override
  List<Object?> get props => [segment];
}

final class HrPayrollMonthChanged extends HrPayrollCommsEvent {
  const HrPayrollMonthChanged(this.month);

  final HrPayrollMonth month;

  @override
  List<Object?> get props => [month];
}

final class HrPayrollSalaryRevealToggled extends HrPayrollCommsEvent {
  const HrPayrollSalaryRevealToggled();
}

final class HrPayrollSalaryRevealHidden extends HrPayrollCommsEvent {
  const HrPayrollSalaryRevealHidden();
}

final class HrDraftPayrollGenerated extends HrPayrollCommsEvent {
  const HrDraftPayrollGenerated();
}

final class HrMonthlyTimesheetPublished extends HrPayrollCommsEvent {
  const HrMonthlyTimesheetPublished({required this.employeeId, required this.period});

  final String employeeId;
  final String period;

  @override
  List<Object?> get props => [employeeId, period];
}

final class HrInternalAnnouncementSent extends HrPayrollCommsEvent {
  const HrInternalAnnouncementSent(this.input);

  final InternalAnnouncementInput input;

  @override
  List<Object?> get props => [input];
}

final class HrAuditCategoryChanged extends HrPayrollCommsEvent {
  const HrAuditCategoryChanged(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

final class HrAuditLoadMoreRequested extends HrPayrollCommsEvent {
  const HrAuditLoadMoreRequested();
}

final class HrPayrollCommsFeedbackCleared extends HrPayrollCommsEvent {
  const HrPayrollCommsFeedbackCleared();
}
