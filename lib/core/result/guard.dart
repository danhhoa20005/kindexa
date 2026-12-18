import 'package:flutter/services.dart';

import '../errors/app_exception.dart';
import '../errors/failure.dart';
import '../logging/redacted_logger.dart';
import 'result.dart';

/// Chạy một thao tác tầng data và chuyển mọi ngoại lệ thành [Result].
///
/// NOTE: Lỗi kiểu/format khi map DTO được coi là [MalformedResponseFailure]
/// (response sai hợp đồng), không nuốt lỗi và không trả dữ liệu rỗng giả.
Future<Result<T>> guardResult<T>(Future<T> Function() run) async {
  try {
    return Result.success(await run());
  } on AppException catch (e) {
    return Result.failure(e.failure);
  } on PlatformException catch (e, st) {
    RedactedLogger.log('Platform channel error: ${e.code}', name: 'data', error: e, stackTrace: st);
    return Result.failure(UnknownFailure(code: e.code.isEmpty ? null : e.code));
  } on TypeError catch (e, st) {
    RedactedLogger.log('Malformed response', name: 'data', error: e.runtimeType, stackTrace: st);
    return const Result.failure(MalformedResponseFailure());
  } on FormatException {
    return const Result.failure(MalformedResponseFailure());
  } on Exception catch (e, st) {
    RedactedLogger.log('Unexpected data exception: ${e.runtimeType}', name: 'data', error: e, stackTrace: st);
    return const Result.failure(UnknownFailure());
  } on Error catch (e, st) {
    RedactedLogger.log('Unexpected data mapping error', name: 'data', error: e.runtimeType, stackTrace: st);
    return const Result.failure(MalformedResponseFailure());
  }
}
