import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';

/// Chuyển đổi JSON từ `hrController.js` (lương), `internalCommunicationController.js` & `hrAuditController.js`.
abstract final class HrPayrollCommsMapper {
  static HrPayrollReport payrollReportFromJson(JsonMap data) {
    final summary = data.obj('summary');
    final payrolls = data.objList('payrolls').map(payrollEntryFromJson).toList(growable: false);
    final computedNet = payrolls.fold<int>(0, (sum, e) => sum + e.netSalary);
    return HrPayrollReport(
      totalEmployees: summary?.intOr('totalEmployees', payrolls.length) ?? payrolls.length,
      totalNet: summary?.optionalNonNegativeMoney('totalNet', computedNet) ?? computedNet,
      salaryReviewCount: summary?.intOr('salaryReviewCount', 0) ?? 0,
      payrolls: payrolls,
    );
  }

  static HrPayrollEntry payrollEntryFromJson(JsonMap json) {
    final allowances = json.obj('allowances');
    final deductions = json.obj('deductions');
    final empObj = json.obj('employeeId');
    final actualWorkDays = _doubleOr(json['actualWorkDays']);

    return HrPayrollEntry(
      id: json.strOr('_id'),
      employeeId: json.id('employeeId') ?? '',
      employeeCode: json.str('employeeCode') ?? empObj?.strOr('employeeCode') ?? '',
      employeeName: json.str('employeeName') ?? empObj?.strOr('fullName') ?? '',
      departmentName: json.strOr('departmentName'),
      position: json.str('position') ?? empObj?.strOr('position') ?? 'teacher',
      payrollRole: json.strOr('payrollRole', 'teacher'),
      month: json.intOr('month', 1),
      year: json.intOr('year', SchoolTime.now().year),
      baseSalary: json.optionalNonNegativeMoney('baseSalary', 0),
      standardWorkDays: json.intOr('standardWorkDays', 26),
      actualWorkDays: actualWorkDays,
      paidLeaveDays: _doubleOr(json['paidLeaveDays']),
      unpaidLeaveDays: _doubleOr(json['unpaidLeaveDays']),
      positionAllowance: allowances?.optionalNonNegativeMoney('position', 0) ?? 0,
      lunchAllowance: allowances?.optionalNonNegativeMoney('lunch', 0) ?? 0,
      otherAllowance: allowances?.optionalNonNegativeMoney('other', 0) ?? 0,
      overtimeMinutes: json.intOr('overtimeMinutes', 0),
      overtimePay: json.optionalNonNegativeMoney('overtimePay', 0),
      grossSalary: json.optionalNonNegativeMoney('grossSalary', 0),
      netSalary: json.requireNonNegativeMoney('netSalary'),
      insuranceDeduction: deductions?.optionalNonNegativeMoney('insurance', 0) ?? 0,
      advancePayment: deductions?.optionalNonNegativeMoney('advancePayment', 0) ?? 0,
      otherDeduction: deductions?.optionalNonNegativeMoney('other', 0) ?? 0,
      insuranceConfirmed: json.boolOr('insuranceConfirmed', false),
      insuranceBasisNote: json.strOr('insuranceBasisNote'),
      deductionShortfall: json.optionalNonNegativeMoney('deductionShortfall', 0),
      reviewedAt: json.dateTime('reviewedAt'),
      confirmedAt: json.dateTime('confirmedAt'),
      paidAt: json.dateTime('paidAt'),
      status: json.strOr('status', 'draft'),
      note: json.strOr('note'),
    );
  }

  static HrPayrollGenerateResult payrollGenerateFromJson(JsonMap envelope) {
    final data = envelope.obj('data') ?? const <String, Object?>{};
    return HrPayrollGenerateResult(
      processedCount: data.objList('results').length,
      skippedCount: data.objList('errors').length,
      unlinkedCount: data.intOr('unlinkedCount', 0),
      message: AppLocale.serverMessageOr(envelope.str('message'), PureL10n.pHrDraftPayrollGeneratedFallback()),
    );
  }

  static HrMonthlyTimesheetSummaryReport monthlyTimesheetReportFromJson(JsonMap data) {
    final period = data.obj('period');
    final summary = data.obj('summary');
    final rows = data.objList('rows').map(monthlyTimesheetRowFromJson).toList(growable: false);
    final now = SchoolTime.now();
    return HrMonthlyTimesheetSummaryReport(
      month: period?.intOr('month', summary?.intOr('month', now.month) ?? now.month) ?? now.month,
      year: period?.intOr('year', summary?.intOr('year', now.year) ?? now.year) ?? now.year,
      standardWorkDays: period?.intOr('standardWorkDays', summary?.intOr('standardWorkDays', 26) ?? 26) ?? 26,
      totalEmployees: summary?.intOr('totalEmployees', rows.length) ?? rows.length,
      activeWorkers:
          summary?.intOr('activeWorkers', rows.where((r) => r.totalCong > 0).length) ??
          rows.where((r) => r.totalCong > 0).length,
      totalPresentDays: summary?.intOr('totalPresentDays', 0) ?? 0,
      totalNormalHours: _doubleOr(summary?['totalNormalHours']),
      totalCong: _doubleOr(summary?['totalCong']),
      totalAlerts: summary?.intOr('totalAlerts', 0) ?? 0,
      rows: rows,
    );
  }

  static HrMonthlyTimesheetRow monthlyTimesheetRowFromJson(JsonMap json) => HrMonthlyTimesheetRow(
    employeeId: json.id('employeeId') ?? json.strOr('_id'),
    employeeCode: json.strOr('employeeCode'),
    fullName: json.str('fullName') ?? json.strOr('employeeName'),
    position: json.strOr('position', 'teacher'),
    departmentName: json.strOr('departmentName'),
    campus: json.strOr('campus'),
    actualPresentDays: json.intOr('actualPresentDays', 0),
    normalHours: _doubleOr(json['normalHours']),
    overtimeHours: _doubleOr(json['overtimeHours']),
    workCong: _doubleOr(json['workCong']),
    paidLeaveDays: _doubleOr(json['paidLeaveDays']),
    unpaidLeaveDays: _doubleOr(json['unpaidLeaveDays']),
    totalCong: _doubleOr(json['totalCong']),
    lateCount: json.intOr('lateCount', 0),
    totalLateMinutes: json.intOr('totalLateMinutes', 0),
    missingCheckoutCount: json.intOr('missingCheckoutCount', 0),
  );

  static HrInternalOverview internalOverviewFromJson(JsonMap data) {
    return HrInternalOverview(
      announcements: data.objList('announcements').map(_announcementFromJson).toList(growable: false),
      timesheets: data.objList('timesheets').map(_timesheetFromJson).toList(growable: false),
      activeEmployees: data.objList('employees').map(_activeStaffFromJson).toList(growable: false),
    );
  }

  static HrInternalAnnouncement _announcementFromJson(JsonMap json) {
    final recipients = json['recipientIds'];
    final recipientCount = recipients is List<Object?> ? recipients.length : json.intOr('recipientCount', 0);
    return HrInternalAnnouncement(
      id: json.strOr('_id'),
      category: json.strOr('category', 'general'),
      priority: json.strOr('priority', 'normal'),
      title: json.strOr('title'),
      message: json.strOr('message'),
      targetRoles: json.strList('targetRoles'),
      recipientCount: recipientCount,
      location: json.strOr('location'),
      eventAt: json.dateTime('eventAt'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static HrMonthlyTimesheet _timesheetFromJson(JsonMap json) {
    final empObj = json.obj('employeeId');
    final totalWorkdays = _doubleOr(json['totalWorkdays']);
    return HrMonthlyTimesheet(
      id: json.strOr('_id'),
      employeeId: json.id('employeeId') ?? '',
      employeeName: empObj?.strOr('fullName') ?? '',
      employeeCode: empObj?.strOr('employeeCode') ?? '',
      period: json.strOr('period'),
      totalWorkdays: totalWorkdays,
      status: json.strOr('status', 'pending'),
      employeeNote: json.strOr('employeeNote'),
      revision: json.intOr('revision', 1),
      publishedAt: json.dateTime('publishedAt') ?? json.dateTime('createdAt'),
    );
  }

  static HrActiveStaffRef _activeStaffFromJson(JsonMap json) {
    final userObj = json.obj('userId');
    return HrActiveStaffRef(
      employeeId: json.strOr('_id'),
      employeeCode: json.strOr('employeeCode'),
      fullName: json.strOr('fullName'),
      position: json.strOr('position', 'teacher'),
      role: userObj?.strOr('role') ?? '',
    );
  }

  static List<HrAuditCategoryOption> auditOptionsFromJson(JsonMap data) {
    return data
        .objList('categories')
        .map((c) => HrAuditCategoryOption(value: c.strOr('value'), label: c.strOr('label')))
        .toList(growable: false);
  }

  static HrAuditPage auditPageFromJson(JsonMap data) {
    return HrAuditPage(
      total: data.intOr('total', 0),
      page: data.intOr('page', 1),
      pageSize: data.intOr('pageSize', 10),
      rows: data.objList('rows').map(_auditEntryFromJson).toList(growable: false),
    );
  }

  static HrAuditEntry _auditEntryFromJson(JsonMap json) => HrAuditEntry(
    id: json.strOr('_id'),
    source: json.strOr('source'),
    category: json.strOr('category'),
    operation: json.strOr('operation'),
    action: json.strOr('action'),
    actorName: json.strOr('actorName', PureL10n.pHrSystemActor()),
    actorRole: json.strOr('actorRole'),
    targetType: json.strOr('targetType'),
    targetLabel: json.strOr('targetLabel'),
    reason: json.strOr('reason'),
    result: json.strOr('result'),
    changes: json.strList('changes'),
    occurredAt: json.dateTime('occurredAt'),
  );

  static double _doubleOr(Object? raw) {
    if (raw == null) return 0;
    if (raw is num) {
      if (!raw.isFinite || raw < 0) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid non-negative workday value'));
      }
      return raw.toDouble();
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return 0;
      final parsed = double.tryParse(trimmed);
      if (parsed == null || !parsed.isFinite || parsed < 0) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid non-negative workday value'));
      }
      return parsed;
    }
    throw const AppException(MalformedResponseFailure(message: 'Invalid non-negative workday value'));
  }
}
