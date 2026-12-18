import 'package:equatable/equatable.dart';

/// Lỗi nghiệp vụ/hạ tầng đã được chuẩn hóa để tầng presentation hiển thị.
///
/// NOTE: Mọi lỗi API được quy về một [Failure] cụ thể. Không bao giờ quy lỗi
/// thành danh sách rỗng hoặc dữ liệu thành công giả (yêu cầu bảo mật & UX).
sealed class Failure extends Equatable {
  const Failure({this.message, this.code, this.requestId});

  static final RegExp _safeRequestIdPattern = RegExp(r'^[A-Za-z0-9._:-]{4,64}$');
  static final RegExp _vnPhoneLike = RegExp(r'(?:\+?84|0)[35789]\d{8}');
  static final RegExp _cccdLike = RegExp(r'^\d{12}$');

  /// Lọc `x-request-id` / `requestId` từ server để chỉ giữ mã tương quan kỹ thuật an toàn,
  /// từ chối mọi chuỗi giống JWT, email, SĐT hoặc CCCD (`OPS-06` / `OPS-11`).
  static String? sanitizeRequestId(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!_safeRequestIdPattern.hasMatch(trimmed)) return null;
    if (trimmed.startsWith('eyJ') || _vnPhoneLike.hasMatch(trimmed) || _cccdLike.hasMatch(trimmed)) {
      return null;
    }
    return trimmed;
  }

  /// Thông điệp do server trả về (đã là tiếng Việt thân thiện), có thể null.
  final String? message;

  /// Mã lỗi máy đọc được từ backend, ví dụ `SCHOOL_CODE_REQUIRED`.
  final String? code;

  /// Mã tương quan yêu cầu đã được làm sạch (`x-request-id` / `x-correlation-id`), không chứa PII.
  final String? requestId;

  /// SECURITY: true khi backend khẳng định phiên/token không còn hợp lệ (cả 401
  /// hết hạn/thu hồi và 403 khóa trường/thu hồi phiên toàn trường/lệch tenant).
  bool get isSessionInvalidated => false;

  /// true khi hệ thống đang bật chế độ bảo trì toàn cục (`503 MAINTENANCE_MODE`).
  bool get isMaintenanceMode => this is MaintenanceFailure || code == 'MAINTENANCE_MODE';

  /// true khi thao tác ghi đã gửi đi nhưng chưa rõ máy chủ đã lưu hay chưa
  /// (timeout, mất mạng hoặc phản hồi sai định dạng); cần khóa gửi lại và đối soát trước.
  bool get isUnknownWriteOutcome =>
      this is TimeoutFailure || this is NetworkFailure || this is MalformedResponseFailure;

  @override
  List<Object?> get props => [runtimeType, message, code, requestId];
}

/// Không có kết nối mạng hoặc không tới được máy chủ.
final class NetworkFailure extends Failure {
  const NetworkFailure({super.message, super.requestId});
}

/// Hết thời gian chờ. Với thao tác ghi, kết quả trên server là CHƯA RÕ.
final class TimeoutFailure extends Failure {
  const TimeoutFailure({super.message, super.requestId, this.isMutation = false});

  /// SECURITY/NOTE: true khi request là POST/PUT/PATCH/DELETE — UI phải tải lại
  /// để xác minh trước khi cho phép gửi lại, tránh ghi trùng.
  final bool isMutation;

  @override
  List<Object?> get props => [...super.props, isMutation];
}

/// 400 — dữ liệu gửi lên không hợp lệ.
final class BadRequestFailure extends Failure {
  const BadRequestFailure({super.message, super.code, super.requestId});
}

/// 401 — phiên không hợp lệ hoặc thông tin đăng nhập sai.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message, super.code, super.requestId});

  /// Lỗi do phiên hết hạn/bị thu hồi (khác với nhập sai mật khẩu khi login).
  bool get isSessionInvalid =>
      const {
        'TOKEN_INVALID',
        'SESSION_REVOKED',
        'USER_INACTIVE',
        'AUTH_VERSION_MISMATCH',
        'TENANT_NOT_FOUND',
        'TENANT_AUTH_REVOKED',
      }.contains(code) ||
      code == null;

  @override
  bool get isSessionInvalidated => isSessionInvalid;
}

/// 403 — không có quyền hoặc chức năng bị khóa cho trường.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({super.message, super.code, super.requestId});

  bool get isModuleDisabled => code == 'MODULE_DISABLED_BY_SUPERADMIN';
  bool get isTenantSuspended => code == 'TENANT_SUSPENDED';

  /// SECURITY: khớp `schoolAuthMiddleware.js` — các mã 403 thu hồi/khóa phiên.
  bool get isSessionRevoked =>
      const {'TENANT_SUSPENDED', 'TENANT_AUTH_REVOKED', 'TENANT_MISMATCH', 'INVALID_TOKEN_PURPOSE'}.contains(code);

  @override
  bool get isSessionInvalidated => isSessionRevoked;
}

/// 404 — không tìm thấy (hoặc server che giấu dữ liệu ngoài phạm vi).
final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message, super.code, super.requestId});
}

/// 409 — xung đột dữ liệu (đã tồn tại, trạng thái đã đổi...).
final class ConflictFailure extends Failure {
  const ConflictFailure({super.message, super.code, super.requestId});
}

/// 422 — vi phạm điều kiện nghiệp vụ.
final class ValidationFailure extends Failure {
  const ValidationFailure({super.message, super.code, super.requestId});
}

/// 426 / `CLIENT_UPDATE_REQUIRED` — phiên bản ứng dụng không còn tương thích với Backend (`OPS-06`).
final class VersionIncompatibleFailure extends Failure {
  const VersionIncompatibleFailure({super.message, super.code, super.requestId});
}

/// 429 — gửi quá nhiều yêu cầu.
final class RateLimitedFailure extends Failure {
  const RateLimitedFailure({super.message, super.requestId, this.retryAfter});

  final Duration? retryAfter;

  @override
  List<Object?> get props => [...super.props, retryAfter];
}

/// 501 / 410 hoặc module chưa bật cho chế độ SaaS hiện tại.
final class ModuleUnavailableFailure extends Failure {
  const ModuleUnavailableFailure({super.message, super.code, super.requestId});
}

/// 503 bảo trì.
final class MaintenanceFailure extends Failure {
  const MaintenanceFailure({super.message, super.code, super.requestId});
}

/// 5xx còn lại.
final class ServerFailure extends Failure {
  const ServerFailure({super.message, super.code, super.requestId, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// Response sai cấu trúc so với hợp đồng đã xác minh.
final class MalformedResponseFailure extends Failure {
  const MalformedResponseFailure({super.message, super.requestId});
}

/// Request bị hủy (đổi trẻ/lớp, đăng xuất). UI không hiển thị lỗi này.
final class CancelledFailure extends Failure {
  const CancelledFailure();
}

/// Lỗi truy cập bộ nhớ bảo mật thiết bị (Keychain/Keystore).
///
/// SECURITY (HN-R04): Tách riêng khỏi lỗi mạng để không làm sập luồng khởi động
/// và báo rõ cho người dùng khi không thể đọc/ghi/xóa JWT trên thiết bị.
final class StorageFailure extends Failure {
  const StorageFailure({super.message, super.code});
}

/// Lỗi chưa phân loại.
final class UnknownFailure extends Failure {
  const UnknownFailure({super.message, super.code, super.requestId});
}
