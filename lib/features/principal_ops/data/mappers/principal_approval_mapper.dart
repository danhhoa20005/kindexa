import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_approval_entities.dart';

/// Mapper thuần cho mọi hàng đợi Phê duyệt của Hiệu trưởng & Phó Hiệu trưởng.
abstract final class PrincipalApprovalMapper {
  static double _finiteNonNegativeDouble(Object? raw) {
    if (raw is num) return raw.isFinite && raw >= 0 ? raw.toDouble() : 0;
    if (raw is String) {
      final parsed = double.tryParse(raw.trim());
      return parsed != null && parsed.isFinite && parsed >= 0 ? parsed : 0;
    }
    return 0;
  }

  static PayrollApprovalItem payrollFromJson(JsonMap json) {
    final empObj = json.obj('employeeId');
    final empUserId = json.id('employeeUserId') ?? empObj?.id('userId') ?? '';
    final empCode = json.strOr('employeeCode', empObj?.strOr('employeeCode') ?? '');
    return PayrollApprovalItem(
      id: json.id('_id') ?? '',
      employeeCode: empCode,
      employeeName: json.strOr('employeeName', empObj?.strOr('fullName') ?? ''),
      departmentName: json.strOr('departmentName'),
      payrollRole: json.strOr('payrollRole'),
      month: json.intOr('month'),
      year: json.intOr('year'),
      grossSalary: json.optionalNonNegativeMoney('grossSalary'),
      netSalary: json.optionalNonNegativeMoney('netSalary'),
      status: json.strOr('status', 'draft'),
      employeeUserId: empUserId,
      actualWorkDays: _finiteNonNegativeDouble(json['actualWorkDays']),
      standardWorkDays: json.intOr('standardWorkDays', 26),
    );
  }

  static OperatingExpenseApprovalItem operatingExpenseFromJson(JsonMap json) => OperatingExpenseApprovalItem(
    id: json.id('_id') ?? '',
    category: json.strOr('category', 'other'),
    payee: json.strOr('payee'),
    description: json.strOr('description'),
    amount: json.optionalNonNegativeMoney('amount'),
    status: json.strOr('status', 'pending'),
    requestedById: json.id('requestedBy') ?? '',
    requestedByName: json.strOr('requestedByName'),
    createdAt: json.dateTime('createdAt'),
  );

  static RefundApprovalItem refundFromJson(JsonMap json) {
    final inv = json.obj('invoice');
    return RefundApprovalItem(
      id: json.id('_id') ?? '',
      invoiceId: json.id('invoiceId') ?? '',
      studentName: inv?.strOr('studentName') ?? json.strOr('studentName', PureL10n.pPrinFallbackStudent()),
      className: inv?.strOr('className') ?? json.strOr('className'),
      period: inv?.strOr('period') ?? '',
      amount: json.optionalNonNegativeMoney('amount'),
      reason: json.strOr('reason'),
      status: json.strOr('status', 'pending'),
      requestedById: json.id('requestedBy') ?? '',
      requestedByName: json.strOr('requestedByName'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static AccountingPeriodInfo accountingPeriodFromJson(JsonMap json) {
    final history = json.objList('history');
    final latest = history.isNotEmpty ? history.last : null;
    return AccountingPeriodInfo(
      month: json.strOr('month'),
      status: json.strOr('status', 'unknown'),
      revision: json.intOr('revision'),
      sourceChanged: json.boolOr('sourceChanged'),
      lastActionReason: latest?.strOr('reason') ?? '',
      lastActorName: latest?.strOr('actorName') ?? '',
    );
  }

  static StaffLeaveApprovalItem staffLeaveFromJson(JsonMap json) {
    final totalDays = _finiteNonNegativeDouble(json['totalDays']);
    return StaffLeaveApprovalItem(
      id: json.id('_id') ?? '',
      employeeCode: json.strOr('employeeCode'),
      employeeName: json.strOr('employeeName'),
      departmentName: json.strOr('departmentName'),
      leaveType: json.strOr('leaveType', 'annual'),
      totalDays: totalDays,
      reason: json.strOr('reason'),
      status: json.strOr('status', 'pending'),
      requestedById: json.id('requestedBy') ?? '',
      startDate: json.dateTime('startDate'),
      endDate: json.dateTime('endDate'),
    );
  }

  static TimekeepingCorrectionItem timekeepingCorrectionFromJson(JsonMap json) {
    final userObj = json.obj('userId');
    final profile = userObj?.obj('profile');
    final empName = json.strOr('employeeName', profile?.strOr('fullName') ?? userObj?.strOr('username') ?? '');
    final requestedTime =
        json.str('requestedTime') ?? json.str('requestedCheckInTime') ?? json.str('requestedCheckOutTime') ?? '';
    return TimekeepingCorrectionItem(
      id: json.id('_id') ?? '',
      userId: json.id('userId') ?? '',
      employeeName: empName,
      adjustmentType: json.strOr('adjustmentType', json.strOr('requestType', 'MISSING_CHECK_IN')),
      requestedTime: requestedTime,
      reason: json.strOr('reason'),
      status: json.strOr('status', 'PENDING'),
      version: json.intOr('version', 1),
      workDate: json.dateTime('workDate'),
    );
  }

  static WeeklyMenuApprovalItem weeklyMenuFromJson(JsonMap json) => WeeklyMenuApprovalItem(
    id: json.id('_id') ?? '',
    className: json.strOr('className'),
    schoolYear: json.strOr('schoolYear'),
    weekNumber: json.intOr('weekNumber'),
    status: json.strOr('status', 'pending_approval'),
    createdById: json.id('createdBy') ?? '',
    createdByName: json.strOr('createdByName'),
    allergyWarningCount: json.strictObjList('allergyWarnings').length,
    startDate: json.dateTime('startDate'),
    endDate: json.dateTime('endDate'),
  );

  static KitchenRequestApprovalItem kitchenRequestFromJson(JsonMap json) {
    final items = json.objList('items').map(_lineItemFromJson).toList(growable: false);
    return KitchenRequestApprovalItem(
      id: json.id('_id') ?? '',
      requestCode: json.strOr('requestCode'),
      requestType: json.strOr('requestType'),
      title: json.strOr('title'),
      requestedByName: json.strOr('requestedByName'),
      totalEstimatedCost: json.optionalNonNegativeMoney('totalEstimatedCost'),
      priority: json.strOr('priority', 'medium'),
      status: json.strOr('status', 'pending'),
      itemCount: items.length,
      items: items,
      neededByDate: json.dateTime('neededByDate'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static ProcurementRequestApprovalItem procurementRequestFromJson(JsonMap json) {
    final items = json.objList('items').map(_lineItemFromJson).toList(growable: false);
    return ProcurementRequestApprovalItem(
      id: json.id('_id') ?? '',
      requesterName: json.strOr('requesterName'),
      requesterDepartment: json.strOr('requesterDepartment'),
      category: json.strOr('category'),
      reason: json.strOr('reason'),
      totalEstimatedCost: json.optionalNonNegativeMoney('totalEstimatedCost'),
      urgency: json.strOr('urgency', 'normal'),
      status: json.strOr('status', 'pending'),
      itemCount: items.length,
      items: items,
      neededByDate: json.dateTime('neededByDate') ?? json.dateTime('neededBy'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static ApprovalLineItem _lineItemFromJson(JsonMap e) {
    final qty = _finiteNonNegativeDouble(e['quantity']);
    final cost = e['totalEstimated'] != null
        ? e.optionalNonNegativeMoney('totalEstimated')
        : (e['estimatedCost'] != null
              ? e.optionalNonNegativeMoney('estimatedCost')
              : e.optionalNonNegativeMoney('estimatedPrice'));
    return ApprovalLineItem(
      name: e.strOr('name', e.strOr('itemName', PureL10n.pPrinFallbackLineItem())),
      quantity: qty,
      unit: e.strOr('unit'),
      estimatedCost: cost,
      notes: e.strOr('notes', e.strOr('note')),
    );
  }
}
