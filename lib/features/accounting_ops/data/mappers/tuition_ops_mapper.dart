import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/tuition_ops_entities.dart';

/// Mapper DTO → Domain cho hóa đơn, thanh toán, biên lai, công nợ, biểu phí và hoàn phí.
///
/// SECURITY (HN-014): Mọi trường tiền tệ dùng `requireMoney`/`optionalMoney` để không âm thầm quy về 0.
abstract final class TuitionOpsMapper {
  static List<FeeItemLine> _additionalItems(JsonMap json) => json
      .strictObjList('additionalItems')
      .map((item) => FeeItemLine(name: item.strOr('name'), amount: item.requireNonNegativeMoney('amount')))
      .toList(growable: false);

  static AccountantInvoice invoiceFromJson(JsonMap json) => AccountantInvoice(
    id: json.str('_id') ?? json.strOr('id'),
    studentId: json.id('studentId') ?? '',
    studentName: json.strOr('studentName'),
    classroomId: json.id('classroomId') ?? '',
    className: json.strOr('className'),
    period: json.strOr('period'),
    tuitionBase: json.optionalNonNegativeMoney('tuitionBase'),
    mealFee: json.optionalNonNegativeMoney('mealFee'),
    busFee: json.optionalNonNegativeMoney('busFee'),
    extraFee: json.optionalNonNegativeMoney('extraFee'),
    additionalItems: _additionalItems(json),
    discount: json.optionalNonNegativeMoney('discount'),
    totalAmount: json.requireMoney('totalAmount'),
    paidAmount: json.optionalNonNegativeMoney('paidAmount'),
    remainingAmount: json['remainingAmount'] == null ? null : json.optionalNonNegativeMoney('remainingAmount'),
    status: json.strOr('status', 'unpaid'),
    dueDate: json.dateTime('dueDate'),
    note: json.strOr('note'),
  );

  static InvoicePaymentRecord paymentFromJson(JsonMap json) => InvoicePaymentRecord(
    id: json.str('_id') ?? json.strOr('id'),
    invoiceId: json.id('invoiceId') ?? '',
    receiptNumber: json.strOr('receiptNumber'),
    amount: json.requireNonNegativeMoney('amount'),
    method: json.strOr('method', 'cash'),
    paidAt: json.dateTime('paidAt'),
    txnRef: json.strOr('txnRef'),
    note: json.strOr('note'),
  );

  static InvoiceReceiptDetail receiptFromJson(JsonMap json) => InvoiceReceiptDetail(
    receiptNumber: json.strOr('receiptNumber'),
    paidAt: json.dateTime('paidAt'),
    amount: json.requireNonNegativeMoney('amount'),
    method: json.strOr('method', 'cash'),
    txnRef: json.strOr('txnRef'),
    note: json.strOr('note'),
    studentName: json.strOr('studentName'),
    className: json.strOr('className'),
    period: json.strOr('period'),
    invoiceId: json.id('invoiceId') ?? '',
    totalAmount: json.optionalNonNegativeMoney('totalAmount'),
    paidAmount: json.optionalNonNegativeMoney('paidAmount'),
    tuitionBase: json.optionalNonNegativeMoney('tuitionBase'),
    mealFee: json.optionalNonNegativeMoney('mealFee'),
    busFee: json.optionalNonNegativeMoney('busFee'),
    extraFee: json.optionalNonNegativeMoney('extraFee'),
    additionalItems: _additionalItems(json),
    discount: json.optionalNonNegativeMoney('discount'),
  );

  static InvoicePageData invoicePageFromJson(JsonMap root) {
    final items = requireStrictDataList(root).map(invoiceFromJson).toList(growable: false);
    final pageInfo = PageInfo.fromJson(root.obj('pagination'), fallbackCount: items.length);
    return InvoicePageData(
      items: items,
      page: pageInfo.page < 1 ? 1 : pageInfo.page,
      limit: pageInfo.limit > 0 ? pageInfo.limit : (items.isEmpty ? 50 : items.length),
      total: pageInfo.total,
      totalPages: pageInfo.totalPages < 1 ? 1 : pageInfo.totalPages,
    );
  }

  static DebtReportData debtReportFromJson(JsonMap root) {
    final summary = root.obj('summary');
    final items = requireStrictDataList(root)
        .map((m) {
          final invoice = invoiceFromJson(m);
          return DebtInvoiceItem(
            invoice: invoice,
            remainingAmount: m.optionalNonNegativeMoney('remainingAmount', invoice.remainingAmount),
            overdue: m.boolOr('overdue'),
          );
        })
        .toList(growable: false);
    final pageInfo = PageInfo.fromJson(root.obj('pagination'), fallbackCount: items.length);
    return DebtReportData(
      items: items,
      totalInvoices: summary?.intOr('invoices') ?? pageInfo.total,
      totalDebt: summary?.optionalNonNegativeMoney('totalDebt') ?? 0,
      overdueDebt: summary?.optionalNonNegativeMoney('overdueDebt') ?? 0,
      page: pageInfo.page < 1 ? 1 : pageInfo.page,
      limit: pageInfo.limit > 0 ? pageInfo.limit : (items.isEmpty ? 50 : items.length),
      totalPages: pageInfo.totalPages < 1 ? 1 : pageInfo.totalPages,
    );
  }

  static DebtRemindResult debtRemindResultFromJson(JsonMap root) {
    final data = root.obj('data');
    return DebtRemindResult(
      invoices: data?.intOr('invoices') ?? 0,
      notifications: data?.intOr('notifications') ?? 0,
      skippedToday: data?.intOr('skippedToday') ?? 0,
      unlinkedInvoices: data?.intOr('unlinkedInvoices') ?? 0,
      message: AppLocale.serverMessageOr(root.str('message'), PureL10n.pAcctDebtRemindFallback()),
    );
  }

  static FeeScheduleEntry feeScheduleFromJson(JsonMap json) => FeeScheduleEntry(
    id: json.str('_id') ?? json.strOr('id'),
    period: json.strOr('period'),
    classroomId: json.id('classroomId'),
    classroomName: json.strOr('classroomName'),
    campusCode: json.strOr('campusCode').trim(),
    campus: json.strOr('campus').trim(),
    isActive: json.boolOr('isActive', true),
    tuitionBase: json.requireNonNegativeMoney('tuitionBase'),
    mealFee: json.optionalNonNegativeMoney('mealFee'),
    busFee: json.optionalNonNegativeMoney('busFee'),
    extraFee: json.optionalNonNegativeMoney('extraFee'),
    additionalItems: _additionalItems(json),
    discount: json.optionalNonNegativeMoney('discount'),
    dueDate: json.dateTime('dueDate'),
    note: json.strOr('note'),
  );

  static BulkTuitionPreview bulkPreviewFromJson(JsonMap json) {
    final studentCount = json.intOr('studentCount');
    final existingCount = json.intOr('existingCount');
    final creatableCount = (studentCount - existingCount).clamp(0, studentCount);
    final explicitCanCreate = json.containsKey('canCreate') && json['canCreate'] is bool
        ? json.boolOr('canCreate')
        : null;
    // Tương thích máy chủ cũ (`S-21`, chưa trả `creatableCount` và đặt `canCreate=false` khi lớp đã có 1 phần hóa đơn),
    // đồng thời tôn trọng tuyệt đối từ chối rõ ràng của máy chủ khi `existingCount == 0` hoặc có `creatableCount` (`R3`).
    final isLegacyPartialExisting = !json.containsKey('creatableCount') && existingCount > 0 && creatableCount > 0;
    final canCreate = switch (explicitCanCreate) {
      true => creatableCount > 0,
      false => isLegacyPartialExisting,
      null => creatableCount > 0,
    };
    return BulkTuitionPreview(
      period: json.strOr('period'),
      perStudent: json.requireNonNegativeMoney('perStudent'),
      studentCount: studentCount,
      existingCount: existingCount,
      totalAmount: json.requireNonNegativeMoney('totalAmount'),
      mealCreditPeriod: json.strOr('mealCreditPeriod'),
      mealCreditStudents: json.intOr('mealCreditStudents'),
      totalMealCreditDeduction: json.optionalNonNegativeMoney('totalMealCreditDeduction'),
      canCreate: canCreate,
      byClass: json
          .objList('byClass')
          .map(
            (c) => BulkPreviewClassStat(
              classroomId: c.id('classroomId') ?? '',
              name: c.strOr('name'),
              studentCount: c.intOr('studentCount'),
              existingCount: c.intOr('existingCount'),
            ),
          )
          .toList(growable: false),
    );
  }

  static TuitionRefundEntry refundFromJson(JsonMap json) {
    final inv = json.obj('invoice');
    return TuitionRefundEntry(
      id: json.str('_id') ?? json.strOr('id'),
      invoiceId: json.id('invoiceId') ?? '',
      studentName: inv?.strOr('studentName') ?? '',
      className: inv?.strOr('className') ?? '',
      period: inv?.strOr('period') ?? '',
      invoicePaidAmount: inv?.optionalNonNegativeMoney('paidAmount') ?? 0,
      amount: json.requireNonNegativeMoney('amount'),
      reason: json.strOr('reason'),
      status: json.strOr('status', 'pending'),
      requestedByName: json.strOr('requestedByName'),
      reviewedByName: json.strOr('reviewedByName'),
      reviewedAt: json.dateTime('reviewedAt'),
      reviewNote: json.strOr('reviewNote'),
      paidByName: json.strOr('paidByName'),
      paidAt: json.dateTime('paidAt'),
      createdAt: json.dateTime('createdAt'),
    );
  }
}
