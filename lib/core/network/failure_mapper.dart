import 'dart:io';

import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import '../errors/failure.dart';

const Set<String> _versionIncompatibleCodes = {'CLIENT_UPDATE_REQUIRED', 'API_VERSION_UNSUPPORTED', 'UPGRADE_REQUIRED'};

/// Chuyển [DioException] thành [Failure] đã chuẩn hóa.
///
/// NOTE: Module bị tắt bởi `SAAS_MODE` trả 404 (router `next('router')`), còn
/// tenant tắt module trả 403 `MODULE_DISABLED_BY_SUPERADMIN`. Cả hai được phân
/// biệt để UI không hiển thị "rỗng" thay cho "không có quyền".
Failure mapDioException(DioException error, {DateTime Function()? now}) {
  final isMutation = error.requestOptions.method.toUpperCase() != 'GET';
  final headerReqId =
      error.response?.headers.value('x-request-id') ?? error.response?.headers.value('x-correlation-id');
  switch (error.type) {
    case DioExceptionType.cancel:
      return const CancelledFailure();
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return TimeoutFailure(isMutation: isMutation, requestId: Failure.sanitizeRequestId(headerReqId));
    case DioExceptionType.connectionError:
      return NetworkFailure(requestId: Failure.sanitizeRequestId(headerReqId));
    case DioExceptionType.badCertificate:
      // SECURITY: không bao giờ bỏ qua lỗi chứng chỉ.
      return const NetworkFailure(message: 'Invalid server TLS certificate');
    case DioExceptionType.badResponse:
      return mapStatus(
        error.response?.statusCode ?? 0,
        error.response?.data,
        retryAfterHeader: error.response?.headers.value('retry-after'),
        requestIdHeader: headerReqId,
        now: now,
      );
    case DioExceptionType.unknown:
      final inner = error.error;
      if (inner is AppException) return inner.failure;
      return inner is FormatException ? const MalformedResponseFailure() : const NetworkFailure();
  }
}

/// Ánh xạ mã HTTP + body lỗi thành [Failure].
Failure mapStatus(
  int status,
  Object? body, {
  String? retryAfterHeader,
  String? requestIdHeader,
  DateTime Function()? now,
}) {
  String? message;
  String? code;
  String? bodyReqId;
  if (body is Map) {
    final m = body['message'];
    final c = body['code'];
    final r = body['requestId'] ?? body['correlationId'];
    message = m is String && m.trim().isNotEmpty ? m : null;
    code = c is String ? c : null;
    bodyReqId = r is String ? r : null;
  }
  final cleanReqId = Failure.sanitizeRequestId(requestIdHeader ?? bodyReqId);
  if (status == 426 || (code != null && _versionIncompatibleCodes.contains(code))) {
    return VersionIncompatibleFailure(message: message, code: code ?? 'UPGRADE_REQUIRED', requestId: cleanReqId);
  }
  return switch (status) {
    400 => BadRequestFailure(message: message, code: code, requestId: cleanReqId),
    401 => UnauthorizedFailure(message: message, code: code, requestId: cleanReqId),
    403 => ForbiddenFailure(message: message, code: code, requestId: cleanReqId),
    404 => NotFoundFailure(message: message, code: code, requestId: cleanReqId),
    409 => ConflictFailure(message: message, code: code, requestId: cleanReqId),
    410 => ModuleUnavailableFailure(message: message, code: code ?? 'GONE', requestId: cleanReqId),
    422 => ValidationFailure(message: message, code: code, requestId: cleanReqId),
    429 => RateLimitedFailure(
      message: message,
      requestId: cleanReqId,
      retryAfter: parseRetryAfterHeader(retryAfterHeader, now: now),
    ),
    501 => ModuleUnavailableFailure(message: message, code: code, requestId: cleanReqId),
    503 => MaintenanceFailure(message: message, code: code, requestId: cleanReqId),
    >= 500 => ServerFailure(message: message, code: code, requestId: cleanReqId, statusCode: status),
    _ => UnknownFailure(message: message, code: code, requestId: cleanReqId),
  };
}

/// Giải mã header `Retry-After` chuẩn RFC 9110: hỗ trợ cả delta-seconds và HTTP-date (HN-R10).
Duration? parseRetryAfterHeader(String? header, {DateTime Function()? now}) {
  if (header == null) return null;
  final trimmed = header.trim();
  if (trimmed.isEmpty) return null;
  final seconds = int.tryParse(trimmed);
  if (seconds != null) {
    return Duration(seconds: seconds < 0 ? 0 : seconds);
  }
  try {
    final target = HttpDate.parse(trimmed).toUtc();
    final diff = target.difference((now ?? DateTime.now)().toUtc());
    return diff.isNegative ? Duration.zero : diff;
  } on HttpException {
    return null;
  } on FormatException {
    return null;
  }
}
