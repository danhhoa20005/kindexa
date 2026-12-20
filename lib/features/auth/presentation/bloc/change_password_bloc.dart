import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'change_password_event.dart';
part 'change_password_state.dart';

/// Form đổi mật khẩu. Thành công → trang phát `AuthPasswordChanged` để buộc
/// đăng nhập lại (backend tăng authVersion, token cũ mất hiệu lực).
class ChangePasswordBloc extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  ChangePasswordBloc(this._changePassword) : super(const ChangePasswordState()) {
    on<ChangePasswordSubmitted>(_onSubmitted, transformer: droppable());
    on<ChangePasswordUnknownCleared>(_onUnknownCleared);
    on<ChangePasswordErrorCleared>(_onErrorCleared);
  }

  final ChangePasswordUseCase _changePassword;

  bool get _hasUnknownWrite =>
      state.status == SubmitStatus.failure &&
      (state.failure is TimeoutFailure || state.failure is NetworkFailure || state.failure is MalformedResponseFailure);

  void _onUnknownCleared(ChangePasswordUnknownCleared event, Emitter<ChangePasswordState> emit) {
    if (_hasUnknownWrite) {
      emit(const ChangePasswordState());
    }
  }

  void _onErrorCleared(ChangePasswordErrorCleared event, Emitter<ChangePasswordState> emit) {
    if (!_hasUnknownWrite && state.status == SubmitStatus.failure) {
      emit(const ChangePasswordState());
    }
  }

  Future<void> _onSubmitted(ChangePasswordSubmitted event, Emitter<ChangePasswordState> emit) async {
    if (_hasUnknownWrite) return;
    if (event.newPassword != event.confirmPassword) {
      emit(
        const ChangePasswordState(
          status: SubmitStatus.failure,
          failure: ValidationFailure(code: 'PASSWORD_MISMATCH'),
        ),
      );
      return;
    }
    emit(const ChangePasswordState(status: SubmitStatus.submitting));
    final result = await _changePassword(currentPassword: event.currentPassword, newPassword: event.newPassword);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(ChangePasswordState(status: SubmitStatus.failure, failure: failure)),
      (_) => emit(const ChangePasswordState(status: SubmitStatus.success)),
    );
  }
}
