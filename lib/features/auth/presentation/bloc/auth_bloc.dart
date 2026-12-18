import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/session/session_events.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Nguồn sự thật duy nhất về phiên đăng nhập ở tầng presentation.
///
/// SECURITY:
/// - Router chuyển hướng dựa trên [AuthState.role] lấy từ server; không chuyển vai trò trên UI.
/// - Mọi chuyển pha phiên (khôi phục, đăng nhập, kết thúc phiên) dùng chung một bộ đếm
///   [_epoch] để kết quả đến trễ từ phiên/yêu cầu cũ luôn bị loại bỏ (HN-R03).
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUseCase login,
    required AuthRepository repository,
    required SessionEvents sessionEvents,
    String? initialSchoolCode,
  }) : _login = login,
       _repository = repository,
       super(AuthState(lastSchoolCode: initialSchoolCode)) {
    on<AuthStarted>(_onStarted, transformer: droppable());
    on<AuthLoginRequested>(_onLogin, transformer: droppable());
    on<AuthSessionRevalidated>(_onRevalidated, transformer: droppable());
    on<AuthPasswordReconcileRequested>(_onPasswordReconcile, transformer: droppable());
    on<AuthSessionEndEvent>(_onSessionEnd, transformer: sequential());
    on<AuthUserProfileSynced>(_onProfileSynced, transformer: sequential());
    on<AuthMaintenanceNotified>((e, emit) => emit(state.copyWith(maintenanceFailure: e.failure)));
    on<AuthMaintenanceDismissed>((_, emit) => emit(state.copyWith(clearMaintenanceFailure: true)));
    on<AuthMessageDismissed>(
      (_, emit) =>
          emit(state.copyWith(clearLoginFailure: true, clearLastLogoutOutcome: true, loginStatus: SubmitStatus.idle)),
    );
    on<AuthSchoolCodeRequirementReset>(
      (_, emit) => emit(
        state.copyWith(
          requiresSchoolCode: false,
          clearLoginFailure: true,
          clearLastLogoutOutcome: true,
          loginStatus: SubmitStatus.idle,
        ),
      ),
    );
    _expirySub = sessionEvents.onExpired.listen((f) {
      if (isClosed) return;
      if (_passwordReconcileInFlight && f.code == 'AUTH_VERSION_MISMATCH') {
        add(const AuthPasswordChanged());
      } else {
        add(AuthSessionExpired(f));
      }
    });
    _moduleDesyncSub = sessionEvents.onModuleGateDesync.listen((_) {
      if (!isClosed && state.status == AuthStatus.authenticated) add(const AuthSessionRevalidated());
    });
    _maintenanceSub = sessionEvents.onMaintenance.listen((f) {
      if (!isClosed && state.status == AuthStatus.authenticated) add(AuthMaintenanceNotified(f));
    });
  }

  final LoginUseCase _login;
  final AuthRepository _repository;
  late final StreamSubscription<Failure> _expirySub;
  late final StreamSubscription<void> _moduleDesyncSub;
  late final StreamSubscription<Failure> _maintenanceSub;

  /// Bộ đếm thế hệ phiên dùng chung giữa mọi handler bất đồng bộ (HN-R03).
  int _epoch = 0;
  bool _passwordReconcileInFlight = false;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final epoch = ++_epoch;
    final result = await _repository.restoreSession();
    if (emit.isDone || epoch != _epoch) return;
    result.fold(
      (failure) => emit(
        failure.isSessionInvalidated
            ? AuthState(
                status: AuthStatus.unauthenticated,
                signedOutReason: SignedOutReason.sessionExpired,
                sessionExpiredFailure: failure,
                lastSchoolCode: state.lastSchoolCode,
              )
            : AuthState(
                status: AuthStatus.unauthenticated,
                restoreFailure: failure,
                lastSchoolCode: state.lastSchoolCode,
              ),
      ),
      (session) => emit(
        session == null
            ? AuthState(status: AuthStatus.unauthenticated, lastSchoolCode: state.lastSchoolCode)
            : AuthState(
                status: AuthStatus.authenticated,
                session: session,
                lastSchoolCode: session.tenant.code.isEmpty ? state.lastSchoolCode : session.tenant.code,
              ),
      ),
    );
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    final epoch = ++_epoch;
    emit(
      state.copyWith(
        loginStatus: SubmitStatus.submitting,
        clearLoginFailure: true,
        clearRestoreFailure: true,
        clearSessionExpiredFailure: true,
        clearLastLogoutOutcome: true,
      ),
    );
    final result = await _login(
      LoginCredentials(username: event.username, password: event.password, schoolCode: event.schoolCode),
    );
    if (emit.isDone || epoch != _epoch) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          loginStatus: SubmitStatus.failure,
          loginFailure: failure,
          requiresSchoolCode: state.requiresSchoolCode || failure.code == 'SCHOOL_CODE_REQUIRED',
        ),
      ),
      (session) => emit(
        AuthState(
          status: AuthStatus.authenticated,
          session: session,
          loginStatus: SubmitStatus.success,
          lastSchoolCode: session.tenant.code.isEmpty ? state.lastSchoolCode : session.tenant.code,
        ),
      ),
    );
  }

  /// SECURITY: xác thực lại phiên khi app quay lại từ nền.
  /// Cập nhật `tenant.enabledModules` mới nhất; chỉ đăng xuất khi server xác
  /// nhận thu hồi/khóa phiên, giữ nguyên phiên nếu mất mạng tạm thời.
  Future<void> _onRevalidated(AuthSessionRevalidated event, Emitter<AuthState> emit) async {
    final current = state.session;
    if (state.status != AuthStatus.authenticated || current == null || state.isSigningOut) return;
    final epoch = _epoch;
    final result = await _repository.restoreSession();
    if (emit.isDone || epoch != _epoch || state.status != AuthStatus.authenticated) return;
    await result.fold<Future<void>>(
      (failure) async {
        if (failure.isSessionInvalidated) {
          _epoch++;
          await _repository.clearLocalSession();
          if (emit.isDone) return;
          emit(
            AuthState(
              status: AuthStatus.unauthenticated,
              signedOutReason: SignedOutReason.sessionExpired,
              sessionExpiredFailure: failure,
              lastSchoolCode: state.lastSchoolCode,
            ),
          );
        }
      },
      (session) async {
        if (session == null) {
          _epoch++;
          emit(
            AuthState(
              status: AuthStatus.unauthenticated,
              signedOutReason: SignedOutReason.sessionExpired,
              lastSchoolCode: state.lastSchoolCode,
            ),
          );
          return;
        }
        if (session.user.id != current.user.id || session.tenant.id != current.tenant.id) {
          // SECURITY (OPS-07 / OPS-NEW-014a): Fail-closed ngay lập tức nếu /auth/me lệch user hoặc tenant.
          _epoch++;
          await _repository.clearLocalSession();
          if (emit.isDone) return;
          emit(
            AuthState(
              status: AuthStatus.unauthenticated,
              signedOutReason: SignedOutReason.sessionExpired,
              sessionExpiredFailure: const ForbiddenFailure(code: 'TENANT_MISMATCH'),
              lastSchoolCode: state.lastSchoolCode,
            ),
          );
          return;
        }
        if (session != state.session || state.maintenanceFailure != null) {
          emit(state.copyWith(session: session, clearMaintenanceFailure: true));
        }
      },
    );
  }

  Future<void> _onPasswordReconcile(AuthPasswordReconcileRequested event, Emitter<AuthState> emit) async {
    final current = state.session;
    if (state.status != AuthStatus.authenticated || current == null || state.isSigningOut) return;
    final epoch = _epoch;
    _passwordReconcileInFlight = true;
    try {
      final result = await _repository.restoreSession();
      if (emit.isDone || epoch != _epoch || state.status != AuthStatus.authenticated) return;
      await result.fold<Future<void>>(
        (failure) async {
          if (failure.isSessionInvalidated) {
            _epoch++;
            await _repository.clearLocalSession();
            if (emit.isDone) return;
            final isPwChanged = failure.code == 'AUTH_VERSION_MISMATCH';
            emit(
              AuthState(
                status: AuthStatus.unauthenticated,
                signedOutReason: isPwChanged ? SignedOutReason.passwordChanged : SignedOutReason.sessionExpired,
                sessionExpiredFailure: isPwChanged ? null : failure,
                lastSchoolCode: state.lastSchoolCode,
              ),
            );
          }
        },
        (session) async {
          if (session == null) {
            _epoch++;
            emit(
              AuthState(
                status: AuthStatus.unauthenticated,
                signedOutReason: SignedOutReason.sessionExpired,
                lastSchoolCode: state.lastSchoolCode,
              ),
            );
            return;
          }
          if (session.user.id != current.user.id || session.tenant.id != current.tenant.id) {
            _epoch++;
            await _repository.clearLocalSession();
            if (emit.isDone) return;
            emit(
              AuthState(
                status: AuthStatus.unauthenticated,
                signedOutReason: SignedOutReason.sessionExpired,
                sessionExpiredFailure: const ForbiddenFailure(code: 'TENANT_MISMATCH'),
                lastSchoolCode: state.lastSchoolCode,
              ),
            );
            return;
          }
          emit(
            state.copyWith(
              session: session,
              clearMaintenanceFailure: true,
              passwordReconciledTick: state.passwordReconciledTick + 1,
            ),
          );
        },
      );
    } finally {
      _passwordReconcileInFlight = false;
    }
  }

  void _onProfileSynced(AuthUserProfileSynced event, Emitter<AuthState> emit) {
    final current = state.session;
    if (current == null || state.status != AuthStatus.authenticated || state.isSigningOut) return;
    // SECURITY (HN-R03): Chặn đồng bộ hồ sơ từ phiên cũ sau khi đổi tài khoản.
    if (event.userId != null && event.userId != current.user.id) return;
    if (event.tenantId != null && event.tenantId != current.tenant.id) return;
    emit(
      state.copyWith(
        session: AuthSession(
          user: current.user.copyWith(fullName: event.fullName, phone: event.phone, email: event.email),
          tenant: current.tenant,
        ),
      ),
    );
  }

  Future<void> _onSessionEnd(AuthSessionEndEvent event, Emitter<AuthState> emit) async {
    switch (event) {
      case AuthSessionExpired(:final failure):
        if (state.status != AuthStatus.authenticated || state.isSigningOut) return;
        final epoch = ++_epoch;
        await _repository.clearLocalSession();
        if (emit.isDone || epoch != _epoch) return;
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            signedOutReason: SignedOutReason.sessionExpired,
            sessionExpiredFailure: failure,
            lastSchoolCode: state.lastSchoolCode,
          ),
        );
      case AuthLogoutRequested(:final allDevices):
        final epoch = ++_epoch;
        emit(state.copyWith(isSigningOut: true));
        final outcome = await _repository.logout(allDevices: allDevices);
        if (emit.isDone || epoch != _epoch) return;
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            signedOutReason: SignedOutReason.loggedOut,
            lastSchoolCode: state.lastSchoolCode,
            lastLogoutOutcome: outcome,
          ),
        );
      case AuthPasswordChanged():
        final epoch = ++_epoch;
        await _repository.clearLocalSession();
        if (emit.isDone || epoch != _epoch) return;
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            signedOutReason: SignedOutReason.passwordChanged,
            lastSchoolCode: state.lastSchoolCode,
          ),
        );
      case AuthSwitchAccountRequested():
        final epoch = ++_epoch;
        await _repository.clearLocalSession();
        if (emit.isDone || epoch != _epoch) return;
        emit(AuthState(status: AuthStatus.unauthenticated, lastSchoolCode: state.lastSchoolCode));
    }
  }

  @override
  Future<void> close() async {
    await _expirySub.cancel();
    await _moduleDesyncSub.cancel();
    await _maintenanceSub.cancel();
    return super.close();
  }
}
