import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockPrefs extends Mock implements PreferencesStorage {}

class _FaultyTokenStorage extends InMemoryTokenStorage {
  bool throwOnRead = false;
  bool throwOnClear = false;

  @override
  Future<String?> readToken() async {
    if (throwOnRead) throw const AppException(StorageFailure(code: 'KEYCHAIN_LOCKED'));
    return super.readToken();
  }

  @override
  Future<void> clear() async {
    await super.clear();
    if (throwOnClear) throw const AppException(StorageFailure(code: 'KEYCHAIN_DELETE_ERR'));
  }
}

void main() {
  late _MockApiClient client;
  late InMemoryTokenStorage tokens;
  late _MockPrefs prefs;
  late SessionEvents events;
  late AuthRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    tokens = InMemoryTokenStorage();
    prefs = _MockPrefs();
    events = SessionEvents();
    when(() => prefs.setLastSchoolCode(any())).thenAnswer((_) async {});
    when(() => client.cancelInflightRequests(any())).thenReturn(null);
    when(() => client.cancelAll()).thenReturn(null);
    repo = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(client),
      tokenStorage: tokens,
      preferences: prefs,
      apiClient: client,
      sessionEvents: events,
    );
  });

  test('login giải mã top-level token/tenant/user và lưu JWT', () async {
    when(() => client.post('/auth/login', body: any(named: 'body'), skipAuth: true)).thenAnswer(
      (_) async => {
        'success': true,
        'token': 'jwt-123',
        'tenant': {
          '_id': 't1',
          'code': 'KINDEXA-A',
          'name': 'Kindexa A',
          'status': 'active',
          'enabledModules': ['students', 'attendance'],
          'moduleGateConfigured': true,
        },
        'user': {
          '_id': 'u1',
          'username': 'parent',
          'role': 'parent',
          'profile': {'fullName': 'Phụ huynh Giả', 'phone': '0900000001'},
        },
      },
    );

    final result = await repo.login(
      const LoginCredentials(username: 'parent', password: 'secret', schoolCode: 'KINDEXA-A'),
    );
    expect(result.isSuccess, isTrue);
    final session = result.valueOrNull!;
    expect(session.user.role, UserRole.parent);
    expect(session.tenant.isModuleEnabled('students'), isTrue);
    expect(session.tenant.isModuleEnabled('finance'), isFalse);
    expect(await tokens.readToken(), 'jwt-123');
    verify(() => prefs.setLastSchoolCode('KINDEXA-A')).called(1);
  });

  test('login thiếu token trả MalformedResponseFailure', () async {
    when(() => client.post('/auth/login', body: any(named: 'body'), skipAuth: true))
        .thenAnswer((_) async => {'success': true});
    final result = await repo.login(const LoginCredentials(username: 'a', password: 'b'));
    expect(result.failureOrNull, isA<MalformedResponseFailure>());
    expect(await tokens.readToken(), isNull);
  });

  test('restoreSession giữ token khi mất mạng, xóa token khi 401', () async {
    await tokens.writeToken('jwt-old');
    when(() => client.get('/auth/me')).thenThrow(const AppException(NetworkFailure()));
    final offline = await repo.restoreSession();
    expect(offline.failureOrNull, isA<NetworkFailure>());
    expect(await tokens.readToken(), 'jwt-old');

    when(() => client.get('/auth/me')).thenThrow(const AppException(UnauthorizedFailure(code: 'SESSION_REVOKED')));
    final expired = await repo.restoreSession();
    expect(expired.failureOrNull, isA<UnauthorizedFailure>());
    expect(await tokens.readToken(), isNull);

    await tokens.writeToken('jwt-tenant-revoked');
    when(() => client.get('/auth/me')).thenThrow(const AppException(ForbiddenFailure(code: 'TENANT_SUSPENDED')));
    final suspended = await repo.restoreSession();
    expect(suspended.failureOrNull?.isSessionInvalidated, isTrue);
    expect(await tokens.readToken(), isNull);
  });

  test('P2-10: đăng nhập superadmin (tenant null) vào UserRole.unsupported không crash', () async {
    when(() => client.post('/auth/login', body: any(named: 'body'), skipAuth: true)).thenAnswer(
      (_) async => {
        'success': true,
        'token': 'jwt-super',
        'tenant': null,
        'user': {'_id': 'sa1', 'username': 'superadmin', 'role': 'superadmin', 'fullName': 'Super Admin'},
      },
    );
    final res = await repo.login(const LoginCredentials(username: 'superadmin', password: 'secret'));
    expect(res.isSuccess, isTrue);
    expect(res.valueOrNull?.user.role, UserRole.unsupported);

    final out = await repo.logout();
    expect(out.localSessionCleared, isTrue);
    expect(out.remoteRevocation, RemoteRevocationStatus.notRequested);
    verifyNever(
      () => client.post(
        '/auth/logout',
        body: any(named: 'body'),
        cancellation: any(named: 'cancellation'),
      ),
    );
  });

  test('P2-11: changePassword từ chối phản hồi HTML 200 (không phải JSON map)', () async {
    when(() => client.post('/auth/me/password', body: any(named: 'body'))).thenAnswer((_) async => '<html>502</html>');
    final res = await repo.changePassword(currentPassword: 'old', newPassword: 'newpassword1');
    expect(res.failureOrNull, isA<MalformedResponseFailure>());
  });

  test('T-R02-01: logout(allDevices: true) khi mất mạng trả unconfirmed và vẫn xóa cục bộ', () async {
    var cleared = false;
    events.registerCacheClearer(() => cleared = true);
    await tokens.writeToken('jwt-active');
    when(
      () => client.post(
        '/auth/logout',
        body: {'all': true},
        cancellation: any(named: 'cancellation'),
      ),
    ).thenThrow(const AppException(NetworkFailure()));

    final outcome = await repo.logout(allDevices: true);
    expect(outcome.localSessionCleared, isTrue);
    expect(outcome.allDevices, isTrue);
    expect(outcome.remoteRevocation, RemoteRevocationStatus.unconfirmed);
    expect(outcome.failure, isA<NetworkFailure>());
    expect(await tokens.readToken(), isNull);
    expect(cleared, isTrue);
    verifyInOrder([
      () => client.cancelInflightRequests(),
      () => client.post(
        '/auth/logout',
        body: {'all': true},
        cancellation: any(named: 'cancellation'),
      ),
      () => client.cancelAll(),
    ]);
  });

  test(
    'T-R02-02: logout(allDevices: true) thành công trả confirmed; lỗi xóa storage báo localSessionCleared=false',
    () async {
      final faulty = _FaultyTokenStorage();
      final faultyRepo = AuthRepositoryImpl(
        remote: AuthRemoteDataSource(client),
        tokenStorage: faulty,
        preferences: prefs,
        apiClient: client,
        sessionEvents: events,
      );
      await faulty.writeToken('jwt-active');
      when(
        () => client.post(
          '/auth/logout',
          body: {'all': true},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'success': true});

      final ok = await faultyRepo.logout(allDevices: true);
      expect(ok.isFullyConfirmed, isTrue);
      expect(ok.remoteRevocation, RemoteRevocationStatus.confirmed);

      faulty.throwOnClear = true;
      final clearFailed = await faultyRepo.logout(allDevices: true);
      expect(clearFailed.localSessionCleared, isFalse);
      expect(clearFailed.remoteRevocation, RemoteRevocationStatus.confirmed);
      expect(clearFailed.failure, isA<StorageFailure>());
    },
  );

  test('T-R04-02: restoreSession bọc lỗi storage thành Result.failure(StorageFailure), không crash', () async {
    final faulty = _FaultyTokenStorage()..throwOnRead = true;
    final faultyRepo = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(client),
      tokenStorage: faulty,
      preferences: prefs,
      apiClient: client,
      sessionEvents: events,
    );
    final res = await faultyRepo.restoreSession();
    expect(res.failureOrNull, const StorageFailure(code: 'KEYCHAIN_LOCKED'));
  });

  test('T-R04-02: login vẫn thành công nếu lưu SharedPreferences lastSchoolCode gặp lỗi', () async {
    when(() => prefs.setLastSchoolCode(any())).thenThrow(Exception('disk full'));
    when(() => client.post('/auth/login', body: any(named: 'body'), skipAuth: true)).thenAnswer(
      (_) async => {
        'success': true,
        'token': 'jwt-ok',
        'tenant': {'_id': 't1', 'code': 'KINDEXA-A', 'name': 'Kindexa A', 'status': 'active'},
        'user': {'_id': 'u1', 'username': 'parent', 'role': 'parent'},
      },
    );
    final res = await repo.login(const LoginCredentials(username: 'parent', password: 'secret'));
    expect(res.isSuccess, isTrue);
    expect(await tokens.readToken(), 'jwt-ok');
  });

  test('T-R05-01: restoreSession từ chối /auth/me thiếu tenant cho parent/teacher (fail-closed)', () async {
    await tokens.writeToken('jwt-valid');
    when(() => client.get('/auth/me')).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'_id': 'u1', 'username': 'parent', 'role': 'parent'},
      },
    );
    final res = await repo.restoreSession();
    expect(res.failureOrNull, isA<MalformedResponseFailure>());
  });

  test('T-R05-02: từ chối user._id rỗng, tenant._id rỗng, tenant suspended và enabledModules sai kiểu', () async {
    await tokens.writeToken('jwt-valid');

    when(() => client.get('/auth/me')).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'_id': '', 'username': 'parent', 'role': 'parent'},
        'tenant': {'_id': 't1', 'code': 'HN', 'name': 'HN', 'status': 'active'},
      },
    );
    expect((await repo.restoreSession()).failureOrNull, isA<MalformedResponseFailure>());

    when(() => client.get('/auth/me')).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'_id': 'u1', 'username': 'teacher', 'role': 'teacher'},
        'tenant': {'_id': ' ', 'code': 'HN', 'name': 'HN', 'status': 'active'},
      },
    );
    expect((await repo.restoreSession()).failureOrNull, isA<MalformedResponseFailure>());

    when(() => client.get('/auth/me')).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'_id': 'u1', 'username': 'teacher', 'role': 'teacher'},
        'tenant': {'_id': 't1', 'code': 'HN', 'name': 'HN', 'status': 'active', 'moduleGateConfigured': 'false'},
      },
    );
    expect((await repo.restoreSession()).failureOrNull, isA<MalformedResponseFailure>());

    when(() => client.get('/auth/me')).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'_id': 'u1', 'username': 'teacher', 'role': 'teacher'},
        'tenant': {'_id': 't1', 'code': 'HN', 'name': 'HN', 'status': 'suspended'},
      },
    );
    final suspended = await repo.restoreSession();
    expect(suspended.failureOrNull, const ForbiddenFailure(code: 'TENANT_SUSPENDED'));
    expect(await tokens.readToken(), isNull);
  });

  test('SEC-02-T05: clearLocalSession chạy đua ngay lúc writeToken của login hoàn tất phải xóa sạch JWT', () async {
    final writeStarted = Completer<void>();
    final allowWriteFinish = Completer<void>();
    final gatedStorage = _GatedWriteTokenStorage(
      onWriteStarted: writeStarted.complete,
      writeGate: allowWriteFinish.future,
    );
    final racingRepo = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(client),
      tokenStorage: gatedStorage,
      preferences: prefs,
      apiClient: client,
      sessionEvents: events,
    );
    when(() => client.post('/auth/login', body: any(named: 'body'), skipAuth: true)).thenAnswer(
      (_) async => {
        'success': true,
        'token': 'jwt-racing-login',
        'tenant': {'_id': 't1', 'code': 'KINDEXA-A', 'name': 'Kindexa A', 'status': 'active'},
        'user': {'_id': 'u1', 'username': 'parent', 'role': 'parent'},
      },
    );

    final loginFuture = racingRepo.login(const LoginCredentials(username: 'parent', password: 'secret'));
    await writeStarted.future;

    // Thu hồi phiên cục bộ xảy ra đúng lúc writeToken đã bắt đầu nhưng chưa trả về.
    await racingRepo.clearLocalSession();
    allowWriteFinish.complete();

    final loginRes = await loginFuture;
    expect(loginRes.failureOrNull, isA<CancelledFailure>());
    expect(await gatedStorage.readToken(), isNull);
  });
}

class _GatedWriteTokenStorage implements TokenStorage {
  _GatedWriteTokenStorage({required this.onWriteStarted, required this.writeGate});

  final void Function() onWriteStarted;
  final Future<void> writeGate;
  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    onWriteStarted();
    await writeGate;
    _token = token;
  }

  @override
  Future<void> clear() async {
    _token = null;
  }
}
