import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../mappers/tuition_ops_mapper.dart';

/// Nguồn dữ liệu từ xa cho phân hệ Học phí, Công nợ, Biểu phí & Hoàn học phí.
class AccountingTuitionDatasource {
  AccountingTuitionDatasource(this._client, {String Function()? idempotencyKeyGenerator})
    : _nextKey = idempotencyKeyGenerator ?? generateIdempotencyKey;

  final ApiClient _client;
  final String Function() _nextKey;

  Map<String, String> _idempotencyHeader([String? pinnedKey]) {
    final trimmed = pinnedKey?.trim();
    return {'Idempotency-Key': (trimmed != null && trimmed.isNotEmpty) ? trimmed : _nextKey()};
  }

  Future<InvoicePageData> getInvoices({
    required String periodKey,
    String? classroomId,
    String? status,
    String? search,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) async {
    const validApiStatuses = {'unpaid', 'partial', 'paid', 'cancelled'};
    final body = await _client.get(
      ApiEndpoints.financeInvoices,
      query: {
        'period': periodKey,
        'classroomId': classroomId,
        'status': (status != null && validApiStatuses.contains(status)) ? status : null,
        'search': search?.trim(),
        'page': page,
        'limit': limit,
      },
      cancellation: cancellation,
    );
    return TuitionOpsMapper.invoicePageFromJson(requireMap(body));
  }

  /// SECURITY: Luôn gửi header `Idempotency-Key` (ghim cố định theo phiên modal) trên `POST /finance/payment`.
  Future<void> recordPayment(RecordPaymentInput input) async {
    await _client.post(
      ApiEndpoints.financePayment,
      headers: _idempotencyHeader(input.idempotencyKey),
      body: {
        'invoiceId': input.invoiceId,
        'amount': input.amount,
        'method': input.method,
        if (input.txnRef.trim().isNotEmpty) 'txnRef': input.txnRef.trim(),
        if (input.note.trim().isNotEmpty) 'note': input.note.trim(),
      },
    );
  }

  Future<void> adjustInvoice(InvoiceAdjustmentInput input) async {
    await _client.post(
      ApiEndpoints.invoiceAdjustments(input.invoiceId),
      body: {'type': input.type, 'amount': input.amount, 'reason': input.reason.trim()},
    );
  }

  Future<List<InvoicePaymentRecord>> getInvoicePayments(String invoiceId, {Cancellation? cancellation}) async {
    final targetId = invoiceId.trim();
    if (targetId.isEmpty) {
      throw const AppException(ValidationFailure(code: 'EMPTY_INVOICE_ID'));
    }
    final body = await _client.get(ApiEndpoints.paymentsByInvoice(targetId), cancellation: cancellation);
    final items = requireDataList(body).map(TuitionOpsMapper.paymentFromJson).toList(growable: false);
    for (final p in items) {
      if (p.id.trim().isEmpty || p.invoiceId.trim().isEmpty) {
        throw const AppException(MalformedResponseFailure(message: 'Missing payment identifier or invoiceId'));
      }
      if (p.invoiceId != targetId) {
        throw const AppException(ForbiddenFailure(code: 'INVOICE_SCOPE_MISMATCH'));
      }
    }
    return items;
  }

  Future<InvoiceReceiptDetail> getPaymentReceipt(String paymentId, {Cancellation? cancellation}) async {
    final targetPaymentId = paymentId.trim();
    if (targetPaymentId.isEmpty) {
      throw const AppException(ValidationFailure(code: 'EMPTY_PAYMENT_ID'));
    }
    final body = await _client.get(ApiEndpoints.receipt(targetPaymentId), cancellation: cancellation);
    final receipt = TuitionOpsMapper.receiptFromJson(requireDataMap(body));
    if (receipt.receiptNumber.trim().isEmpty || receipt.invoiceId.trim().isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing receiptNumber or invoiceId'));
    }
    return receipt;
  }

  Map<String, Object?> _bulkBody(BulkTuitionInput input) => {
    if (!input.applyToAll && input.classroomId != null && input.classroomId!.isNotEmpty)
      'classroomId': input.classroomId,
    'applyToAll': input.applyToAll,
    'period': input.period,
    'tuitionBase': input.tuitionBase,
    'mealFee': input.mealFee,
    'busFee': input.busFee,
    'extraFee': input.extraFee,
    'discount': input.discount,
    'dueDate': input.dueDateKey,
    'note': input.note.trim(),
    'deductPriorMeal': input.deductPriorMeal,
    'skipExisting': true,
  };

  Future<BulkTuitionPreview> previewBulkTuition(BulkTuitionInput input) async {
    final body = await _client.post(ApiEndpoints.financeTuitionBulkPreview, body: _bulkBody(input));
    return TuitionOpsMapper.bulkPreviewFromJson(requireDataMap(body));
  }

  Future<String> createBulkTuition(BulkTuitionInput input) async {
    try {
      final body = await _client.post(ApiEndpoints.financeTuitionBulk, body: _bulkBody(input));
      return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pAcctBulkCreatedFallback());
    } on AppException catch (err) {
      if (err.failure is! ConflictFailure) rethrow;
      return _createMissingIndividualInvoicesOnLegacyBulkConflict(input, err);
    }
  }

  /// Chỉ cho phép đối chiếu lập bù máy chủ cũ khi lỗi `409` có thông điệp phản hồi cụ thể từ server
  /// (loại trừ `ConflictFailure` rỗng/mơ hồ hoặc mã lỗi khóa kỳ `PERIOD_*` — `R2`), sau đó xác nhận tiếp
  /// bằng dữ liệu có cấu trúc (`hasConfirmedExisting && missingStudentIds.isNotEmpty`).
  static bool _canInspectLegacyPartialInvoiceConflict(Failure failure) {
    final code = (failure.code ?? '').trim().toUpperCase();
    if (code.contains('PERIOD') || code.contains('LOCK')) return false;
    final msg = (failure.message ?? '').trim();
    return msg.isNotEmpty;
  }

  /// Tương thích ngược (`S-21`, gia cố `R2`): chỉ khi máy chủ cũ trả `409` có thông điệp rõ ràng, người dùng
  /// giữ nguyên khấu trừ tiền ăn mặc định (`deductPriorMeal == true`, vì endpoint đơn lẻ `POST /finance/tuition`
  /// luôn tự khấu trừ tiền ăn), VÀ dữ liệu đối chiếu xác nhận lớp vừa có học sinh đã lập vừa còn học sinh thiếu,
  /// mới lập bù từng hóa đơn còn thiếu.
  Future<String> _createMissingIndividualInvoicesOnLegacyBulkConflict(
    BulkTuitionInput input,
    AppException originalConflict,
  ) async {
    if (!input.deductPriorMeal || !_canInspectLegacyPartialInvoiceConflict(originalConflict.failure)) {
      throw originalConflict;
    }

    final previewBody = await _client.post(ApiEndpoints.financeTuitionBulkPreview, body: _bulkBody(input));
    final previewData = requireDataMap(previewBody);
    final credits = previewData.objList('studentCredits');
    if (credits.isEmpty) throw originalConflict;

    final invoicesPage = await getInvoices(
      periodKey: input.period,
      classroomId: input.applyToAll ? null : input.classroomId,
      limit: 300,
    );
    final existingStudentIds = <String>{
      for (final inv in invoicesPage.items)
        if (inv.status != 'cancelled' && inv.studentId.isNotEmpty) inv.studentId,
    };
    final hasConfirmedExisting = existingStudentIds.isNotEmpty || credits.any((c) => c.boolOr('hasExistingInvoice'));
    if (!hasConfirmedExisting) throw originalConflict;

    final missingStudentIds = <String>[];
    for (final c in credits) {
      if (c.boolOr('hasExistingInvoice')) continue;
      final sid = c.id('studentId') ?? '';
      if (sid.isNotEmpty && !existingStudentIds.contains(sid)) {
        missingStudentIds.add(sid);
      }
    }
    if (missingStudentIds.isEmpty) throw originalConflict;

    var createdCount = 0;
    for (final studentId in missingStudentIds) {
      try {
        await _client.post(
          ApiEndpoints.financeTuition,
          body: {
            'studentId': studentId,
            'period': input.period,
            'tuitionBase': input.tuitionBase,
            'mealFee': input.mealFee,
            'busFee': input.busFee,
            'extraFee': input.extraFee,
            'discount': input.discount,
            'dueDate': input.dueDateKey,
            'note': input.note.trim(),
          },
        );
        createdCount++;
      } on AppException catch (e) {
        if (e.failure is ConflictFailure) continue;
        // Nếu đã tạo được một phần trước khi rớt mạng/lỗi, buộc tầng BLoC chuyển sang trạng thái chờ đối soát.
        if (createdCount > 0 &&
            e.failure is! TimeoutFailure &&
            e.failure is! NetworkFailure &&
            e.failure is! MalformedResponseFailure) {
          throw AppException(TimeoutFailure(isMutation: true, message: e.failure.message));
        }
        rethrow;
      }
    }
    if (createdCount == 0) throw originalConflict;
    return PureL10n.pAcctBulkCreatedFallback();
  }

  Future<DebtReportData> getDebtReport({
    required String periodKey,
    String? classroomId,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) async {
    final body = await _client.get(
      ApiEndpoints.financeDebts,
      query: {'period': periodKey, 'classroomId': classroomId, 'page': page, 'limit': limit},
      cancellation: cancellation,
    );
    return TuitionOpsMapper.debtReportFromJson(requireMap(body));
  }

  Future<DebtRemindResult> sendDebtReminders({
    required String periodKey,
    String? classroomId,
    bool overdueOnly = false,
  }) async {
    final body = await _client.post(
      ApiEndpoints.financeDebtsRemind,
      body: {
        'period': periodKey,
        if (classroomId != null && classroomId.isNotEmpty) 'classroomId': classroomId,
        'overdueOnly': overdueOnly,
      },
    );
    return TuitionOpsMapper.debtRemindResultFromJson(requireMap(body));
  }

  Future<List<FeeScheduleEntry>> getFeeSchedules(String periodKey, {Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.feeSchedules, query: {'period': periodKey}, cancellation: cancellation);
    return requireDataList(body).map(TuitionOpsMapper.feeScheduleFromJson).toList(growable: false);
  }

  Future<FeeScheduleEntry> saveFeeSchedule(FeeScheduleInput input) async {
    final body = await _client.put(
      ApiEndpoints.feeSchedules,
      body: {
        if (input.classroomId != null && input.classroomId!.isNotEmpty) 'classroomId': input.classroomId,
        'period': input.period,
        'tuitionBase': input.tuitionBase,
        'mealFee': input.mealFee,
        'busFee': input.busFee,
        'extraFee': input.extraFee,
        if (input.additionalItems.isNotEmpty)
          'additionalItems': [
            for (final item in input.additionalItems) {'name': item.name.trim(), 'amount': item.amount},
          ],
        'discount': input.discount,
        'dueDate': input.dueDateKey,
        'note': input.note.trim(),
      },
    );
    return TuitionOpsMapper.feeScheduleFromJson(requireDataMap(body));
  }

  Future<void> deleteFeeSchedule(String scheduleId) async {
    await _client.delete(ApiEndpoints.feeSchedule(scheduleId));
  }

  Future<List<TuitionRefundEntry>> getRefundRequests({String? invoiceId, Cancellation? cancellation}) async {
    final body = await _client.get(
      ApiEndpoints.refundRequests,
      query: {'invoiceId': invoiceId},
      cancellation: cancellation,
    );
    return requireDataList(body).map(TuitionOpsMapper.refundFromJson).toList(growable: false);
  }

  Future<void> createRefundRequest(CreateRefundInput input) async {
    await _client.post(
      ApiEndpoints.refundRequests,
      body: {'invoiceId': input.invoiceId, 'amount': input.amount, 'reason': input.reason.trim()},
    );
  }

  /// SECURITY: Luôn gửi header `Idempotency-Key` (ghim cố định theo phiên modal) trên `POST /finance/refund-requests/:id/pay`.
  Future<void> payRefundRequest(PayRefundInput input) async {
    await _client.post(
      ApiEndpoints.refundRequestPay(input.refundId),
      headers: _idempotencyHeader(input.idempotencyKey),
      body: {
        'paidDate': input.paidDate,
        'method': input.method,
        'documentNumber': input.documentNumber.trim(),
        if (input.transactionRef.trim().isNotEmpty) 'transactionRef': input.transactionRef.trim(),
      },
    );
  }
}
