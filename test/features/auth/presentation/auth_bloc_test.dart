import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';

class _MockRepo extends Mock implements AuthRepository {}

const _tenant = Tenant(id: 't1', code: 'KINDEXA-A', name: 'Trường A', status: 'active');
const _parent = AuthSession(
  user: AuthUser(id: 'u1', username: 'ph', role: UserRole.parent, rawRole: 'parent', fullName: 'Phụ huynh Giả'),
  tenant: _tenant,
);
const _teacher = AuthSession(
  user: AuthUser(id: 'u2', username: 'gv', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Giáo viên Giả'),
  tenant: _tenant,
);
const _confirmedLogout = LogoutOutcome(localSessionCleared: true, remoteRevocation: RemoteRevocationStatus.confirmed);

void main() {
  late _MockRepo repo;
  late SessionEvents events;

  setUpAll(() => registerFallbackValue(const LoginCredentials(username: 'x', password: 'y')));

  setUp(() {
    repo = _MockRepo();
    events = SessionEvents();
    when(() => repo.clearLocalSession()).thenAnswer((_) async => true);
    when(() => repo.logout(allDevices: any(named: 'allDevices'))).thenAnswer((inv) async {
      final all = inv.namedArguments[#allDevices] as bool? ?? false;
      return LogoutOutcome(
        localSessionCleared: true,
        remoteRevocation: RemoteRevocationStatus.confirmed,
        allDevices: all,
      );
    });
  });

  AuthBloc build() => AuthBloc(login: LoginUseCase(repo), repository: repo, sessionEvents: events);

  group('AuthStarted', () {
    blocTest<AuthBloc, AuthState>(
      'không có token → unauthenticated',
      setUp: () => when(() => repo.restoreSession()).thenAnswer((_) async => const Result.success(null)),
      build: build,
      act: (b) => b.add(const AuthStarted()),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    );

    blocTest<AuthBloc, AuthState>(
      'token hợp lệ → authenticated với vai trò từ server',
      setUp: () => when(() => repo.restoreSession()).thenAnswer((_) async => const Result.success(_parent)),
      build: build,
      act: (b) => b.add(const AuthStarted()),
      expect: () => [const AuthState(status: AuthStatus.authenticated, session: _parent, lastSchoolCode: 'KINDEXA-A')],
    );

    blocTest<AuthBloc, AuthState>(
      'mất mạng khi khôi phục → giữ restoreFailure để thử lại (không đăng xuất)',
      setUp: () => when(() => repo.restoreSession()).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      act: (b) => b.add(const AuthStarted()),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated, restoreFailure: NetworkFailure())],
    );

    blocTest<AuthBloc, AuthState>(
      'token bị thu hồi (401) → sessionExpired',
      setUp: () =>
          when(() => repo.restoreSession())
              .thenAnswer((_) async => const Result.failure(UnauthorizedFailure(code: 'SESSION_REVOKED'))),
      build: build,
      act: (b) => b.add(const AuthStarted()),
      expect: () => [
        const AuthState(
          status: AuthStatus.unauthenticated,
          signedOutReason: SignedOutReason.sessionExpired,
          sessionExpiredFailure: UnauthorizedFailure(code: 'SESSION_REVOKED'),
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'P1-03: 403 TENANT_SUSPENDED khi khôi phục → sessionExpired kèm chi tiết lỗi (không kẹt Splash)',
      setUp: () => when(() => repo.restoreSession()).thenAnswer(
        (_) async => const Result.failure(ForbiddenFailure(code: 'TENANT_SUSPENDED', message: 'Trường tạm ngưng')),
      ),
      build: build,
      act: (b) => b.add(const AuthStarted()),
      expect: () => [
        const AuthState(
          status: AuthStatus.unauthenticated,
          signedOutReason: SignedOutReason.sessionExpired,
          sessionExpiredFailure: ForbiddenFailure(code: 'TENANT_SUSPENDED', message: 'Trường tạm ngưng'),
        ),
      ],
    );
  });

  group('AuthLoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'SCHOOL_CODE_REQUIRED → bật ô mã trường, không coi là hết phiên',
      setUp: () =>
          when(() => repo.login(any()))
              .thenAnswer((_) async => const Result.failure(UnauthorizedFailure(code: 'SCHOOL_CODE_REQUIRED'))),
      build: build,
      seed: () => const AuthState(status: AuthStatus.unauthenticated),
      act: (b) => b.add(const AuthLoginRequested(username: 'teacher', password: 'secret12')),
      expect: () => [
        const AuthState(status: AuthStatus.unauthenticated, loginStatus: SubmitStatus.submitting),
        const AuthState(
          status: AuthStatus.unauthenticated,
          loginStatus: SubmitStatus.failure,
          loginFailure: UnauthorizedFailure(code: 'SCHOOL_CODE_REQUIRED'),
          requiresSchoolCode: true,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'thông tin rỗng → lỗi validate, không gọi server',
      build: build,
      seed: () => const AuthState(status: AuthStatus.unauthenticated),
      act: (b) => b.add(const AuthLoginRequested(username: ' ', password: '')),
      expect: () => [
        const AuthState(status: AuthStatus.unauthenticated, loginStatus: SubmitStatus.submitting),
        const AuthState(
          status: AuthStatus.unauthenticated,
          loginStatus: SubmitStatus.failure,
          loginFailure: ValidationFailure(code: 'EMPTY_CREDENTIALS'),
        ),
      ],
      verify: (_) => verifyNever(() => repo.login(any())),
    );

    blocTest<AuthBloc, AuthState>(
      'bấm đăng nhập liên tục chỉ gửi 1 request (droppable)',
      setUp: () => when(() => repo.login(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return const Result.success(_parent);
      }),
      build: build,
      act: (b) {
        b
          ..add(const AuthLoginRequested(username: 'ph', password: 'secret12'))
          ..add(const AuthLoginRequested(username: 'ph', password: 'secret12'));
      },
      wait: const Duration(milliseconds: 60),
      verify: (_) => verify(() => repo.login(any())).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'mã trường được chuẩn hóa chữ hoa và trim',
      setUp: () => when(() => repo.login(any())).thenAnswer((_) async => const Result.success(_parent)),
      build: build,
      act: (b) => b.add(const AuthLoginRequested(username: ' ph ', password: 'secret12', schoolCode: ' kindexa-a ')),
      verify: (_) {
        final captured = verify(() => repo.login(captureAny())).captured.single as LoginCredentials;
        expect(captured.username, 'ph');
        expect(captured.schoolCode, 'KINDEXA-A');
      },
    );
  });

  group('phiên', () {
    blocTest<AuthBloc, AuthState>(
      '401 từ endpoint bảo vệ → xóa phiên cục bộ và về sessionExpired',
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (_) => events.notifyExpired(const UnauthorizedFailure(code: 'TOKEN_INVALID')),
      expect: () => [
        const AuthState(
          status: AuthStatus.unauthenticated,
          signedOutReason: SignedOutReason.sessionExpired,
          sessionExpiredFailure: UnauthorizedFailure(code: 'TOKEN_INVALID'),
        ),
      ],
      verify: (_) => verify(() => repo.clearLocalSession()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'P1-03: 403 TENANT_AUTH_REVOKED từ endpoint bảo vệ → thu hồi phiên ngay',
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (_) => events.notifyExpired(const ForbiddenFailure(code: 'TENANT_AUTH_REVOKED')),
      expect: () => [
        const AuthState(
          status: AuthStatus.unauthenticated,
          signedOutReason: SignedOutReason.sessionExpired,
          sessionExpiredFailure: ForbiddenFailure(code: 'TENANT_AUTH_REVOKED'),
        ),
      ],
      verify: (_) => verify(() => repo.clearLocalSession()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'P1-04: AuthSessionRevalidated cập nhật enabledModules mới khi resume',
      setUp: () => when(() => repo.restoreSession()).thenAnswer(
        (_) async => Result.success(
          AuthSession(
            user: _parent.user,
            tenant: const Tenant(
              id: 't1',
              code: 'KINDEXA-A',
              name: 'Trường A',
              status: 'active',
              enabledModules: ['students'],
              moduleGateConfigured: true,
            ),
          ),
        ),
      ),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthSessionRevalidated()),
      expect: () => [
        isA<AuthState>().having((s) => s.session?.tenant.isModuleEnabled('finance'), 'finance disabled', isFalse),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'P1-04: AuthSessionRevalidated mất mạng tạm thời vẫn giữ phiên',
      setUp: () => when(() => repo.restoreSession()).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthSessionRevalidated()),
      expect: () => const <AuthState>[],
    );

    blocTest<AuthBloc, AuthState>(
      'P1-04: AuthSessionRevalidated gặp 403 TENANT_SUSPENDED → đăng xuất ngay',
      setUp: () =>
          when(() => repo.restoreSession())
              .thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'TENANT_SUSPENDED'))),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthSessionRevalidated()),
      expect: () => [
        const AuthState(
          status: AuthStatus.unauthenticated,
          signedOutReason: SignedOutReason.sessionExpired,
          sessionExpiredFailure: ForbiddenFailure(code: 'TENANT_SUSPENDED'),
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'P1-03: AuthSwitchAccountRequested thoát màn Splash lỗi khôi phục về Login',
      build: build,
      seed: () => const AuthState(status: AuthStatus.unauthenticated, restoreFailure: NetworkFailure()),
      act: (b) => b.add(const AuthSwitchAccountRequested()),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
      verify: (_) => verify(() => repo.clearLocalSession()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'nhiều 401 đồng thời chỉ xử lý một lần (single-flight)',
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (_) {
        events
          ..notifyExpired(const UnauthorizedFailure(code: 'TOKEN_INVALID'))
          ..notifyExpired(const UnauthorizedFailure(code: 'TOKEN_INVALID'));
      },
      verify: (_) => verify(() => repo.clearLocalSession()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'đăng xuất chuyển isSigningOut rồi về unauthenticated(loggedOut) kèm LogoutOutcome',
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthLogoutRequested()),
      expect: () => [
        const AuthState(status: AuthStatus.authenticated, session: _parent, isSigningOut: true),
        const AuthState(
          status: AuthStatus.unauthenticated,
          signedOutReason: SignedOutReason.loggedOut,
          lastLogoutOutcome: _confirmedLogout,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'T-R02-01: logout(allDevices: true) khi mất mạng giữ unconfirmed outcome để UI cảnh báo trung thực',
      setUp: () => when(() => repo.logout(allDevices: true)).thenAnswer(
        (_) async => const LogoutOutcome(
          localSessionCleared: true,
          remoteRevocation: RemoteRevocationStatus.unconfirmed,
          allDevices: true,
          failure: NetworkFailure(),
        ),
      ),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthLogoutRequested(allDevices: true)),
      expect: () => [
        const AuthState(status: AuthStatus.authenticated, session: _parent, isSigningOut: true),
        const AuthState(
          status: AuthStatus.unauthenticated,
          signedOutReason: SignedOutReason.loggedOut,
          lastLogoutOutcome: LogoutOutcome(
            localSessionCleared: true,
            remoteRevocation: RemoteRevocationStatus.unconfirmed,
            allDevices: true,
            failure: NetworkFailure(),
          ),
        ),
      ],
    );

    test(
      'T-R03-01: AuthLoginRequested đang chạy đua với AuthLogoutRequested — login trễ bị loại bỏ bởi epoch',
      () async {
        final loginCompleter = Completer<Result<AuthSession>>();
        when(() => repo.login(any())).thenAnswer((_) => loginCompleter.future);
        final bloc = build();
        addTearDown(bloc.close);

        bloc.add(const AuthLoginRequested(username: 'ph', password: 'secret12'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AuthLogoutRequested());
        await Future<void>.delayed(Duration.zero);

        // Response đăng nhập cũ đến trễ SAU khi người dùng đã bấm đăng xuất.
        loginCompleter.complete(const Result.success(_parent));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.status, AuthStatus.unauthenticated);
        expect(bloc.state.session, isNull);
      },
    );

    test(
      'T-R03-02: AuthSessionRevalidated và AuthUserProfileSynced trễ từ tài khoản A không ghi đè tài khoản B',
      () async {
        final revalidateCompleter = Completer<Result<AuthSession?>>();
        when(() => repo.restoreSession()).thenAnswer((_) => revalidateCompleter.future);
        when(() => repo.login(any())).thenAnswer((_) async => const Result.success(_teacher));

        final bloc = build();
        addTearDown(bloc.close);
        bloc.emit(const AuthState(status: AuthStatus.authenticated, session: _parent));

        // Bắt đầu revalidate cho tài khoản A (_parent), sau đó đăng xuất & đăng nhập tài khoản B (_teacher).
        bloc.add(const AuthSessionRevalidated());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AuthLogoutRequested());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const AuthLoginRequested(username: 'gv', password: 'secret12'));
        await Future<void>.delayed(const Duration(milliseconds: 10));

        // Kết quả revalidate cũ từ tài khoản A (kể cả lỗi 401 hoặc session cũ) phải bị loại bỏ.
        revalidateCompleter.complete(const Result.failure(UnauthorizedFailure(code: 'SESSION_REVOKED')));
        await Future<void>.delayed(const Duration(milliseconds: 10));

        // Bản đồng bộ hồ sơ đến trễ mang userId của tài khoản A phải bị loại bỏ.
        bloc.add(
          const AuthUserProfileSynced(fullName: 'Tên Tài Khoản A', phone: '0911111111', userId: 'u1', tenantId: 't1'),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(bloc.state.status, AuthStatus.authenticated);
        expect(bloc.state.session?.user.id, 'u2');
        expect(bloc.state.session?.user.fullName, 'Giáo viên Giả');
      },
    );

    blocTest<AuthBloc, AuthState>(
      'đổi mật khẩu → buộc đăng nhập lại',
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthPasswordChanged()),
      expect: () => [
        const AuthState(status: AuthStatus.unauthenticated, signedOutReason: SignedOutReason.passwordChanged),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthPasswordReconcileRequested gặp 401 AUTH_VERSION_MISMATCH → chuyển về passwordChanged thay vì sessionExpired',
      setUp: () =>
          when(() => repo.restoreSession())
              .thenAnswer((_) async => const Result.failure(UnauthorizedFailure(code: 'AUTH_VERSION_MISMATCH'))),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthPasswordReconcileRequested()),
      expect: () => [
        const AuthState(status: AuthStatus.unauthenticated, signedOutReason: SignedOutReason.passwordChanged),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthPasswordReconcileRequested khi /auth/me 200 OK → tăng passwordReconciledTick để mở khóa ChangePasswordPage',
      setUp: () => when(() => repo.restoreSession()).thenAnswer((_) async => const Result.success(_parent)),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated, session: _parent),
      act: (b) => b.add(const AuthPasswordReconcileRequested()),
      expect: () => [const AuthState(status: AuthStatus.authenticated, session: _parent, passwordReconciledTick: 1)],
    );
  });
}
