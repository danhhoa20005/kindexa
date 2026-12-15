import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/personal_profile_entities.dart';
import '../../domain/usecases/personal_profile_usecases.dart';

part 'personal_profile_event.dart';
part 'personal_profile_state.dart';

/// BLoC điều phối tải và tự cập nhật hồ sơ cá nhân (`GET/PUT /auth/me/profile`).
///
/// NOTE: Tải dùng `restartable()` kèm [Cancellation]; lưu dùng `droppable()`
/// để chống gửi trùng, chỉ cập nhật state sau khi server xác nhận `200`.
class PersonalProfileBloc extends Bloc<PersonalProfileEvent, PersonalProfileState> {
  PersonalProfileBloc({
    required GetPersonalProfile getProfile,
    required UpdatePersonalProfile updateProfile,
    DateTime Function()? clock,
  }) : _getProfile = getProfile,
       _updateProfile = updateProfile,
       _clock = clock ?? DateTime.now,
       super(const PersonalProfileState()) {
    on<PersonalProfileLoadEvent>(_onLoad, transformer: restartable());
    on<PersonalProfileSubmitted>(_onSubmit, transformer: droppable());
    on<PersonalProfileSubmitCleared>((_, emit) {
      if (_hasUnknownWrite) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true));
    });
  }

  final GetPersonalProfile _getProfile;
  final UpdatePersonalProfile _updateProfile;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  int _generation = 0;

  bool get _hasUnknownWrite =>
      state.submitStatus == SubmitStatus.failure &&
      (state.submitFailure is TimeoutFailure ||
          state.submitFailure is NetworkFailure ||
          state.submitFailure is MalformedResponseFailure);

  Future<void> _onLoad(PersonalProfileLoadEvent event, Emitter<PersonalProfileState> emit) async {
    _cancellation?.cancel();
    final cancel = _cancellation = Cancellation();
    final gen = ++_generation;
    final keepContent = event is PersonalProfileRefreshed && state.profile != null;
    emit(state.copyWith(status: keepContent ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true));

    final result = await _getProfile(cancellation: cancel);
    if (emit.isDone || cancel.isCancelled || gen != _generation) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: keepContent ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (profile) => emit(
        state.copyWith(
          status: LoadStatus.success,
          profile: profile,
          clearFailure: true,
          submitStatus: _hasUnknownWrite ? SubmitStatus.idle : null,
          clearSubmitFailure: _hasUnknownWrite,
          lastUpdated: _clock(),
        ),
      ),
    );
  }

  Future<void> _onSubmit(PersonalProfileSubmitted event, Emitter<PersonalProfileState> emit) async {
    if (_hasUnknownWrite) return;
    // Hủy mọi GET cũ đang bay để không thể ghi đè hồ sơ vừa được PUT xác nhận.
    _cancellation?.cancel();
    _generation++;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final result = await _updateProfile(event.input);
    if (emit.isDone) return;
    result.fold((failure) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure)), (
      updated,
    ) {
      _generation++;
      emit(
        state.copyWith(
          status: LoadStatus.success,
          profile: updated,
          lastUpdated: _clock(),
          submitStatus: SubmitStatus.success,
          clearSubmitFailure: true,
        ),
      );
    });
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
