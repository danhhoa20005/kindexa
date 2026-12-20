import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/tuition_entities.dart';

/// Mapper các endpoint `/finance/*` (đã đối chiếu model và response backend local).
///
/// SECURITY (`AUD-03`, `HN-014` & `P-09`):
/// - Bắt buộc xác minh các khóa định danh phạm vi (`_id`, `studentId`, `invoiceId`, `receiptNumber`)
///   theo đúng hợp đồng thật của `financeController.js` (fail-closed `MalformedResponseFailure`).
/// - Với `GET /finance/tuition/:id/adjustments`, Backend lược bỏ `invoiceId` riêng cho vai trò `parent`
///   (`.select('type amount reason paidAt createdAt')`); client chấp nhận trường hợp thiếu key `'invoiceId'`
///   nhưng từ chối mọi giá trị `'invoiceId'` hiện diện mà rỗng/sai kiểu và không tự điền `invoiceId` giả.
/// - Mọi trường số tiền dùng parser tài chính không âm nghiêm ngặt.
abstract final class TuitionMapper {
  static String _requireId(JsonMap json, String key) {
    final value = json.id(key)?.trim() ?? '';
    if (value.isEmpty) {
      throw AppException(MalformedResponseFailure(message: 'Missing mandatory identifier: $key'));
    }
    return value;
  }

  static String _requireText(JsonMap json, String key) {
    final value = json.str(key)?.trim() ?? '';
    if (value.isEmpty) {
      throw AppException(MalformedResponseFailure(message: 'Missing mandatory field: $key'));
    }
    return value;
  }

  static AdditionalFeeItem additionalItemFromJson(JsonMap json) =>
      AdditionalFeeItem(name: json.strOr('name').trim(), amount: json.requireNonNegativeMoney('amount'));

  static TuitionInvoice invoiceFromJson(JsonMap json) => TuitionInvoice(
    id: _requireId(json, '_id'),
    studentId: _requireId(json, 'studentId'),
    studentCode: (json.str('studentCode') ?? json.obj('studentId')?.str('studentCode') ?? '').trim(),
    studentName: json.strOr('studentName').trim(),
    className: json.strOr('className').trim(),
    period: json.strOr('period').trim(),
    tuitionBase: json.optionalNonNegativeMoney('tuitionBase'),
    mealFee: json.optionalNonNegativeMoney('mealFee'),
    busFee: json.optionalNonNegativeMoney('busFee'),
    extraFee: json.optionalNonNegativeMoney('extraFee'),
    additionalItems: json.objList('additionalItems').map(additionalItemFromJson).toList(growable: false),
    discount: json.optionalNonNegativeMoney('discount'),
    totalAmount: json.requireNonNegativeMoney('totalAmount'),
    paidAmount: json.requireNonNegativeMoney('paidAmount'),
    status: json.strOr('status', 'unpaid'),
    dueDate: json.dateTime('dueDate'),
    note: json.strOr('note').trim(),
    cancelReason: json.strOr('cancelReason').trim(),
    createdAt: json.dateTime('createdAt'),
  );

  static TuitionPayment paymentFromJson(JsonMap json) => TuitionPayment(
    id: _requireId(json, '_id'),
    invoiceId: _requireId(json, 'invoiceId'),
    receiptNumber: json.strOr('receiptNumber').trim(),
    amount: json.requireNonNegativeMoney('amount'),
    method: json.strOr('method'),
    paidAt: json.dateTime('paidAt') ?? json.dateTime('createdAt'),
    txnRef: json.strOr('txnRef').trim(),
    note: json.strOr('note').trim(),
  );

  static TuitionAdjustment adjustmentFromJson(JsonMap json) {
    var parsedInvoiceId = '';
    if (json.containsKey('invoiceId')) {
      parsedInvoiceId = _requireId(json, 'invoiceId');
    }
    return TuitionAdjustment(
      id: _requireId(json, '_id'),
      invoiceId: parsedInvoiceId,
      type: _requireText(json, 'type'),
      amount: json.requireNonNegativeMoney('amount'),
      reason: json.strOr('reason').trim(),
      recordedByName: json.strOr('recordedByName').trim(),
      documentNumber: json.strOr('documentNumber').trim(),
      createdAt: json.dateTime('createdAt') ?? json.dateTime('paidAt'),
    );
  }

  static TuitionReceipt receiptFromJson(JsonMap json) => TuitionReceipt(
    receiptNumber: _requireText(json, 'receiptNumber'),
    paidAt: json.dateTime('paidAt'),
    amount: json.requireNonNegativeMoney('amount'),
    method: json.strOr('method'),
    txnRef: json.strOr('txnRef').trim(),
    note: json.strOr('note').trim(),
    studentName: json.strOr('studentName').trim(),
    className: json.strOr('className').trim(),
    period: json.strOr('period').trim(),
    invoiceId: _requireId(json, 'invoiceId'),
    totalAmount: json.nullableNonNegativeMoney('totalAmount'),
    paidAmount: json.nullableNonNegativeMoney('paidAmount'),
    tuitionBase: json.optionalNonNegativeMoney('tuitionBase'),
    mealFee: json.optionalNonNegativeMoney('mealFee'),
    busFee: json.optionalNonNegativeMoney('busFee'),
    extraFee: json.optionalNonNegativeMoney('extraFee'),
    additionalItems: json.objList('additionalItems').map(additionalItemFromJson).toList(growable: false),
    discount: json.optionalNonNegativeMoney('discount'),
  );
}
