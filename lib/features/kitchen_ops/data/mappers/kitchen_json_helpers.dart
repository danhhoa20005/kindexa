import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';

/// Tiện ích đọc số thực an toàn cho các trường định lượng/dinh dưỡng/tồn kho.
extension KitchenJsonX on JsonMap {
  double? doubleVal(String key) {
    final v = this[key];
    if (v is double) return v.isFinite ? v : null;
    if (v is int) return v.toDouble();
    if (v is String) {
      final parsed = double.tryParse(v.trim());
      return parsed != null && parsed.isFinite ? parsed : null;
    }
    return null;
  }

  double doubleOr(String key, [double fallback = 0]) => doubleVal(key) ?? fallback;

  /// Đọc số thực không âm (`>= 0`) nghiêm ngặt khi key tồn tại và khác `null`.
  double strictNonNegativeDoubleOr(String key, [double fallback = 0]) {
    if (!containsKey(key) || this[key] == null) return fallback;
    final parsed = _parseStrictFiniteDouble(this[key]);
    if (parsed == null || parsed < 0) {
      throw AppException(MalformedResponseFailure(message: 'Invalid non-negative number for $key'));
    }
    return parsed;
  }

  /// Đọc số thực dương (`> 0`) nghiêm ngặt khi key tồn tại và khác `null`.
  double strictPositiveDoubleOr(String key, double fallback) {
    if (!containsKey(key) || this[key] == null) return fallback;
    final parsed = _parseStrictFiniteDouble(this[key]);
    if (parsed == null || parsed <= 0) {
      throw AppException(MalformedResponseFailure(message: 'Invalid positive number for $key'));
    }
    return parsed;
  }
}

double? _parseStrictFiniteDouble(Object? raw) {
  if (raw is double) return raw.isFinite ? raw : null;
  if (raw is int) return raw.toDouble();
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed);
    return parsed != null && parsed.isFinite ? parsed : null;
  }
  return null;
}
