import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/session/session_events.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../mappers/auth_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required TokenStorage tokenStorage,
    required PreferencesStorage preferences,
    required ApiClient apiClient,
    required SessionEvents sessionEvents,
    Duration logoutTimeout = defaultLogoutTimeout,
    Duration pushRevokeTimeout = defaultPushRevokeTimeout,
  }) : _remote = remote,
       _tokens = tokenStorage,
       _prefs = preferences,
       _client = apiClient,
       _events = sessionEvents,
       _logoutTimeout = logoutTimeout,
       _pushRevokeTimeout = pushRevokeTimeout;

  static const Duration defaultLogoutTimeout = Duration(seconds: 5);
  static const Duration defaultPushRevokeTimeout = Duration(seconds: 3);

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;
  final PreferencesStorage _prefs;
  final ApiClient _client;
  final SessionEvents _events;
  final Duration _logoutTimeout;
  final Duration _pushRevokeTimeout;
  int _authGeneration = 0;
  bool _activeSessionIsNonSchool = false;

  static bool _isNonSchoolSession(AuthSession session) =>
      session.user.rawRole.trim().toLowerCase() == 'superadmin' || session.tenant.id.trim().isEmpty;

  @override
  Future<Result<AuthSession>> login(LoginCredentials credentials) {
    return guardResult(() async {
      // SECURITY: xóa phiên cũ trước khi đăng nhập tài khoản khác và chụp thế hệ ngay lúc khởi phát (`AUD-04`).
      await _resetLocal();
      final loginGen = _authGeneration;
      final json = await _remote.login(
        username: credentials.username,
        password: credentials.password,
        schoolCode: credentials.schoolCode,
      );
      if (_authGeneration != loginGen) {
        throw const AppException(CancelledFailure());
      }
      final token = json.str('token');
      final userMap = json.obj('user');
      final tenantMap = json.obj('tenant');
      if (token == null || token.isEmpty || userMap == null) {
        throw const AppException(MalformedResponseFailure(message: 'Missing token or user information'));
      }
      final session = AuthMapper.session(userMap: userMap, tenantMap: tenantMap);
      if (_authGeneration != loginGen) {
        throw const AppException(CancelledFailure());
      }
      await _tokens.writeToken(token);
      // SECURITY (AUD-04 / SEC-02): Kiểm tra lại thế hệ SAU KHI writeToken hoàn tất; nếu một lệnh
      // logout/clearLocalSession vừa chạy đua giữa lúc ghi đĩa thì xóa ngay JWT vừa ghi.
      if (_authGeneration != loginGen) {
        await _resetLocal();
        throw const AppException(CancelledFailure());
      }
      if (session.tenant.code.isNotEmpty) {
        // NOTE (HN-R04): Mã trường gần nhất chỉ là tiện ích UX; lỗi lưu SharedPreferences
        // không bao giờ được làm hỏng phiên đăng nhập đã xác thực.
        try {
          if (_authGeneration == loginGen) {
            await _prefs.setLastSchoolCode(session.tenant.code);
          }
        } on Object {
          // Bỏ qua có chủ đích.
        }
      }
      if (_authGeneration != loginGen) {
        throw const AppException(CancelledFailure());
      }
      _activeSessionIsNonSchool = _isNonSchoolSession(session);
      _events.resetExpiry();
      return session;
    });
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    final startGen = _authGeneration;
    // SECURITY (HN-R04): Bọc cả đọc Keychain/Keystore trong guardResult để
    // PlatformException không làm sập luồng khởi động ứng dụng.
    final tokenResult = await guardResult(_tokens.readToken);
    if (_authGeneration != startGen) {
      return const Result.failure(CancelledFailure());
    }
    final tokenFailure = tokenResult.failureOrNull;
    if (tokenFailure != null) return Result.failure(tokenFailure);
    final token = tokenResult.valueOrNull;
    if (token == null || token.isEmpty) return const Result.success(null);

    final result = await guardResult(() async {
      final json = await _remote.me();
      return AuthMapper.session(userMap: requireDataMap(json), tenantMap: json.obj('tenant'));
    });
    if (_authGeneration != startGen) {
      return const Result.failure(CancelledFailure());
    }
    // SECURITY: xóa token khi server báo 401 hết hạn/thu hồi HOẶC 403 khóa trường/
    // thu hồi phiên toàn trường; lỗi mạng tạm thời thì giữ token để thử lại.
    if (result.failureOrNull?.isSessionInvalidated ?? false) {
      if (_authGeneration == startGen) {
        await _resetLocal();
      }
    }
    if (result.isSuccess && _authGeneration == startGen) {
      final restored = result.valueOrNull;
      if (restored != null) {
        _activeSessionIsNonSchool = _isNonSchoolSession(restored);
      }
      _events.resetExpiry();
    }
    return result;
  }

  @override
  Future<Result<void>> changePassword({required String currentPassword, required String newPassword}) {
    return guardResult(() => _remote.changePassword(currentPassword: currentPassword, newPassword: newPassword));
  }

  @override
  Future<LogoutOutcome> logout({bool allDevices = false}) async {
    // SECURITY (`KX-05`): Hủy ngay các request nghiệp vụ đang bay và xóa cache RAM, nhưng giữ nguyên
    // `sessionGeneration` + JWT trong cửa sổ timeout giới hạn để thu hồi liên kết push (`DELETE /push/devices/:id`)
    // và `/auth/logout` bằng đúng credential của phiên cũ trước khi `_resetLocal()` xóa sạch JWT.
    final skipRemoteRevocation = _activeSessionIsNonSchool;
    final logoutGen = ++_authGeneration;
    _client.cancelInflightRequests();
    _events.clearSessionCaches();
    final revokeBudget = _pushRevokeTimeout <= _logoutTimeout ? _pushRevokeTimeout : _logoutTimeout;
    if (_authGeneration == logoutGen) {
      await _events.runPreLogoutTeardowns(timeout: revokeBudget);
    }
    final logoutCancel = Cancellation();
    var remoteStatus = RemoteRevocationStatus.failed;
    Failure? remoteFailure;
    if (skipRemoteRevocation) {
      remoteStatus = RemoteRevocationStatus.notRequested;
    } else if (_authGeneration == logoutGen) {
      try {
        await _remote
            .logout(allDevices: allDevices, cancellation: logoutCancel)
            .timeout(
              _logoutTimeout,
              onTimeout: () {
                logoutCancel.cancel();
                throw const AppException(TimeoutFailure(isMutation: true));
              },
            );
        remoteStatus = RemoteRevocationStatus.confirmed;
      } on AppException catch (e) {
        logoutCancel.cancel();
        if (!allDevices && e.failure is ForbiddenFailure && e.failure.code == 'INVALID_TOKEN_PURPOSE') {
          remoteStatus = RemoteRevocationStatus.notRequested;
        } else {
          remoteFailure = e.failure;
          remoteStatus = e.failure is NetworkFailure || e.failure is TimeoutFailure || e.failure is CancelledFailure
              ? RemoteRevocationStatus.unconfirmed
              : RemoteRevocationStatus.failed;
        }
      } on Object {
        logoutCancel.cancel();
        remoteFailure = const UnknownFailure();
        remoteStatus = RemoteRevocationStatus.failed;
      }
    } else {
      remoteFailure = const CancelledFailure();
      remoteStatus = RemoteRevocationStatus.unconfirmed;
    }
    // SECURITY: Nếu một phiên đăng nhập mới đã hình thành trong lúc /auth/logout treo mạng,
    // không gọi _resetLocal() đè lên JWT mới của phiên kế tiếp.
    final localCleared = _authGeneration == logoutGen ? await _resetLocal() : true;
    return LogoutOutcome(
      localSessionCleared: localCleared,
      remoteRevocation: remoteStatus,
      allDevices: allDevices,
      failure: localCleared ? remoteFailure : (remoteFailure ?? const StorageFailure(code: 'STORAGE_CLEAR_FAILED')),
    );
  }

  @override
  Future<bool> clearLocalSession() => _resetLocal();

  Future<bool> _resetLocal() async {
    _authGeneration++;
    _activeSessionIsNonSchool = false;
    _client.cancelAll();
    _events.clearSessionCaches();
    try {
      await _tokens.clear();
      return true;
    } on Object {
      // SECURITY (AUD-04 / HN-R04): SecureTokenStorage đã hủy cache RAM đồng bộ và thử ghi
      // cờ 'revoked'; trả về false để tầng UI cảnh báo trung thực khi lưu trữ thiết bị gặp sự cố.
      return false;
    }
  }
}
