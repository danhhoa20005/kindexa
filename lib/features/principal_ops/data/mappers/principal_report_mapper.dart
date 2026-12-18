import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_report_entities.dart';

/// Mapper thuần cho phân hệ Báo cáo điều hành (Hiệu trưởng & Phó Hiệu trưởng).
abstract final class PrincipalReportMapper {
  static AccountingSummaryReport accountingSummaryFromJson(JsonMap json) {
    final inv = json.obj('invoicePeriod') ?? const <String, Object?>{};
    final pay = json.obj('payrollPeriod') ?? const <String, Object?>{};
    final cf = json.obj('cashFlow') ?? const <String, Object?>{};

    return AccountingSummaryReport(
      month: json.strOr('month'),
      period: json.strOr('period'),
      invoiceCount: inv.intOr('count'),
      billed: inv.optionalMoney('billed'),
      paidToDate: inv.optionalMoney('paidToDate'),
      remaining: inv.optionalMoney('remaining'),
      overdue: inv.optionalMoney('overdue'),
      payrollCount: pay.intOr('count'),
      payrollTotalNet: pay.optionalMoney('totalNet'),
      tuitionIncome: cf.optionalMoney('tuitionIncome'),
      payrollOutflow: cf.optionalMoney('payrollOutflow'),
      operatingOutflow: cf.optionalMoney('operatingOutflow'),
      purchaseOutflow: cf.optionalMoney('purchaseOutflow'),
      refundOutflow: cf.optionalMoney('tuitionRefundOutflow'),
      recordedNet: cf.optionalMoney('recordedNet'),
      byClass: inv
          .objList('byClass')
          .map(
            (e) => ClassFinanceBreakdown(
              className: e.strOr('className', PureL10n.pPrinUnassignedClass()),
              invoices: e.intOr('invoices'),
              billed: e.optionalMoney('billed'),
              paidToDate: e.optionalMoney('paidToDate'),
              remaining: e.optionalMoney('remaining'),
            ),
          )
          .toList(growable: false),
    );
  }

  static FinancePeriodReport financePeriodFromJson(JsonMap json) {
    final counts = json.obj('statusCounts') ?? const <String, Object?>{};
    return FinancePeriodReport(
      period: json.strOr('period'),
      totalInvoices: json.intOr('totalInvoices'),
      totalAmount: json.optionalMoney('totalAmount'),
      totalPaid: json.optionalMoney('totalPaid'),
      totalRemaining: json.optionalMoney('totalRemaining'),
      paidCount: counts.intOr('paid'),
      partialCount: counts.intOr('partial'),
      unpaidCount: counts.intOr('unpaid'),
    );
  }

  static String _formatAttendanceRateLabel(double? rate, Object? rawValue) {
    if (rate == null) {
      final rawStr = rawValue is String ? rawValue.trim() : '';
      return rawStr.isNotEmpty ? rawStr : PureL10n.pPrinInsufficientData();
    }
    final rounded = rate.roundToDouble();
    if ((rate - rounded).abs() < 0.05) {
      return '${rate.round()}%';
    }
    return '${rate.toStringAsFixed(1)}%';
  }

  static ClassQualityReport classQualityFromJson(JsonMap json) {
    final period = json.obj('period') ?? const <String, Object?>{};
    return ClassQualityReport(
      startDate: period.strOr('startDate'),
      endDate: period.strOr('endDate'),
      classes: json
          .objList('classes')
          .map((e) {
            final att = e.obj('attendance') ?? const <String, Object?>{};
            final care = e.obj('careSummary') ?? const <String, Object?>{};
            final fb = e.obj('parentFeedback') ?? const <String, Object?>{};
            final rawRate = att['attendanceRate'];
            final parsedRate = parseKnownAttendanceRate(rawRate);
            return ClassQualityItem(
              classroomId: e.id('classroomId') ?? '',
              className: e.strOr('className'),
              totalEnrolled: e.intOr('totalEnrolled'),
              attendanceRate: parsedRate,
              attendanceRateLabel: _formatAttendanceRateLabel(parsedRate, rawRate),
              schoolDaysCount: att.intOr('schoolDaysCount'),
              presentCount: att.intOr('presentCount'),
              lateCount: att.intOr('lateCount'),
              totalAbsent: att.intOr('totalAbsent'),
              totalCareReports: care.intOr('totalCareReports'),
              flaggedNotesCount: care.intOr('flaggedNotesCount'),
              feedbackTotal: fb.intOr('total'),
              feedbackPending: fb.intOr('pending'),
            );
          })
          .toList(growable: false),
    );
  }

  static GuardSummaryReport guardReportFromJson(JsonMap json) {
    final totals = json.obj('totals') ?? const <String, Object?>{};
    return GuardSummaryReport(
      startDate: json.strOr('startDate'),
      endDate: json.strOr('endDate'),
      arrivals: totals.intOr('arrivals'),
      departures: totals.intOr('departures'),
      pickups: totals.intOr('pickups'),
      otpPickups: totals.intOr('otpPickups'),
      visitors: totals.intOr('visitors'),
      deliveries: totals.intOr('deliveries'),
      incidents: totals.intOr('incidents'),
      emergencyIncidents: totals.intOr('emergencyIncidents'),
      handovers: totals.intOr('handovers'),
    );
  }

  static List<HrAuditEntry> hrAuditListFromJson(JsonMap data) {
    return data
        .objList('rows')
        .map(
          (e) => HrAuditEntry(
            id: e.id('_id') ?? e.id('id') ?? '',
            actorName: e.strOr('actorName', PureL10n.pPrinRoleSystem()),
            actorRole: e.strOr('actorRole'),
            action: e.strOr('action'),
            category: e.strOr('category'),
            source: e.strOr('source'),
            reason: e.strOr('reason'),
            occurredAt: e.dateTime('occurredAt'),
          ),
        )
        .toList(growable: false);
  }

  static AbsenceReport absenceReportFromJson(JsonMap json) {
    final totals = json.obj('totals') ?? const <String, Object?>{};
    return AbsenceReport(
      startDate: json.strOr('startDate'),
      endDate: json.strOr('endDate'),
      totalAbsent: totals.intOr('absent'),
      totalPermitted: totals.intOr('permitted'),
      totalLate: totals.intOr('late'),
      students: json
          .objList('students')
          .map(
            (e) => StudentAbsenceStat(
              studentName: e.strOr('studentName'),
              className: e.strOr('className'),
              absent: e.intOr('absent'),
              permitted: e.intOr('permitted'),
              late: e.intOr('late'),
              total: e.intOr('total'),
            ),
          )
          .toList(growable: false),
    );
  }

  static DailyServingsReport dailyServingsFromJson(JsonMap json) => DailyServingsReport(
    dateKey: json.strOr('dateKey'),
    totalEnrolled: json.intOr('totalEnrolledStudents'),
    totalPresent: json.intOr('totalStudentsPresent'),
    totalAbsent: json.intOr('totalAbsentStudents'),
    totalUnmarked: json.intOr('totalUnmarkedStudents'),
    totalRecommendedServings: json.intOr('totalRecommendedServings'),
    classBreakdown: json
        .objList('classBreakdown')
        .map(
          (e) => ClassServingPlan(
            className: e.strOr('className'),
            enrolled: e.intOr('totalEnrolledStudents'),
            present: e.intOr('actualPresentStudents'),
            recommendedServings: e.intOr('recommendedServings'),
            attendanceComplete: e.boolOr('attendanceComplete'),
          ),
        )
        .toList(growable: false),
  );
}
