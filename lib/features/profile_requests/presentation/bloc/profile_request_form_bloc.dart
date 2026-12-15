import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';
import '../../domain/entities/profile_change_request.dart';
import '../../domain/usecases/profile_request_usecases.dart';

part 'profile_request_form_event.dart';
part 'profile_request_form_state.dart';

/// BLoC tạo yêu cầu cập nhật hồ sơ: điền trước từ [GetStudentDetail] và chỉ gửi
/// trường người dùng thực sự thay đổi với `droppable()` chống gửi đúp.
class ProfileRequestFormBloc extends Bloc<ProfileRequestFormEvent, ProfileRequestFormState> {
  ProfileRequestFormBloc({
    required GetStudentDetail getStudentDetail,
    required CreateProfileChangeRequest createRequest,
    GetProfileChangeRequests? getProfileRequests,
  }) : _getStudentDetail = getStudentDetail,
       _createRequest = createRequest,
       _getProfileRequests = getProfileRequests,
       super(const ProfileRequestFormState()) {
    on<ProfileRequestFormStarted>(_onStarted, transformer: restartable());
    on<ProfileRequestFormReconcileRequested>(_onReconcile, transformer: restartable());
    on<ProfileRequestFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  final GetStudentDetail _getStudentDetail;
  final CreateProfileChangeRequest _createRequest;
  final GetProfileChangeRequests? _getProfileRequests;
  Cancellation? _prefillCancellation;
  int _generation = 0;

  Future<void> _onStarted(ProfileRequestFormStarted event, Emitter<ProfileRequestFormState> emit) async {
    _prefillCancellation?.cancel();
    final cancellation = Cancellation();
    _prefillCancellation = cancellation;
    final gen = ++_generation;

    emit(ProfileRequestFormState(prefillStatus: LoadStatus.loading, studentId: event.studentId));

    final result = await _getStudentDetail(event.studentId, cancellation: cancellation);
    if (emit.isDone ||
        isClosed ||
        cancellation.isCancelled ||
        _generation != gen ||
        state.studentId != event.studentId) {
      return;
    }

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        // NOTE: Không chặn phụ huynh gửi yêu cầu nếu lỗi tải hồ sơ gốc; báo cảnh báo nhẹ.
        emit(
          ProfileRequestFormState(
            prefillStatus: LoadStatus.failure,
            studentId: event.studentId,
            prefillFailure: failure,
          ),
        );
      },
      (detail) {
        emit(ProfileRequestFormState(prefillStatus: LoadStatus.success, studentId: event.studentId, baseline: detail));
      },
    );
  }

  Future<void> _onReconcile(ProfileRequestFormReconcileRequested event, Emitter<ProfileRequestFormState> emit) async {
    final getRequests = _getProfileRequests;
    if (getRequests == null) {
      if (state.hasUnknownWrite) return;
      return;
    }
    _prefillCancellation?.cancel();
    final cancellation = Cancellation();
    _prefillCancellation = cancellation;
    final gen = ++_generation;

    final result = await getRequests(studentId: event.studentId, cancellation: cancellation);
    if (emit.isDone ||
        isClosed ||
        cancellation.isCancelled ||
        _generation != gen ||
        (state.studentId != null && state.studentId != event.studentId)) {
      return;
    }
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        // SAFETY: Khi đối soát GET thất bại, bắt buộc giữ nguyên submitFailure unknown-write ban đầu.
        if (state.hasUnknownWrite) return;
        emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure));
      },
      (requests) {
        final targetChanges =
            state.pendingChanges ??
            (event.input != null
                ? buildProfileChangesDiff(
                    input: event.input!,
                    baseline: state.studentId == event.studentId ? state.baseline : null,
                  )
                : null);
        final matched = _hasMatchingPendingRequest(
          requests: requests,
          studentId: event.studentId,
          pendingChanges: targetChanges,
        );
        emit(
          state.copyWith(
            submitStatus: matched ? SubmitStatus.success : SubmitStatus.idle,
            clearSubmitFailure: true,
            clearPendingChanges: true,
          ),
        );
      },
    );
  }

  static bool _hasMatchingPendingRequest({
    required List<ProfileChangeRequest> requests,
    required String studentId,
    required Map<String, Object?>? pendingChanges,
  }) {
    if (pendingChanges == null || pendingChanges.isEmpty) return false;
    final expectedEntries = formatProfileChangeEntries(pendingChanges);
    if (expectedEntries.isEmpty) return false;
    for (final req in requests) {
      if (req.status.trim().toLowerCase() != 'pending') continue;
      if (req.studentId.isNotEmpty && req.studentId != studentId) continue;
      if (req.changes.length != expectedEntries.length) continue;
      final actualByField = <String, String>{for (final entry in req.changes) entry.field: entry.displayValue};
      final allMatched = expectedEntries.every((entry) => actualByField[entry.field] == entry.displayValue);
      if (allMatched) return true;
    }
    return false;
  }

  Future<void> _onSubmitted(ProfileRequestFormSubmitted event, Emitter<ProfileRequestFormState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting ||
        state.submitStatus == SubmitStatus.success ||
        state.hasUnknownWrite) {
      return;
    }
    final submittedStudentId = state.studentId;
    // SECURITY: Chặn event submit cũ của trẻ trước sau khi đã chuyển sang trẻ khác.
    if (submittedStudentId != null && submittedStudentId != event.studentId) return;

    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearPendingChanges: true));

    final fullName = event.input.fullName.trim();
    if (fullName.isNotEmpty && (fullName.length < 2 || fullName.length > ProfileChangeWhitelist.maxFullNameLength)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_FULL_NAME'),
        ),
      );
      return;
    }

    final gender = event.input.gender.trim().toLowerCase();
    if (gender.isNotEmpty &&
        gender != (state.baseline?.summary.gender.trim().toLowerCase() ?? '') &&
        !ProfileChangeWhitelist.validGenders.contains(gender)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_GENDER'),
        ),
      );
      return;
    }

    final bloodType = event.input.bloodType.trim().toUpperCase();
    if (!ProfileChangeWhitelist.validBloodTypes.contains(bloodType)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_BLOOD_TYPE'),
        ),
      );
      return;
    }

    if (event.input.authorizedPickers.length > ProfileChangeWhitelist.maxPickers ||
        event.input.authorizedPickers.any(
          (p) =>
              p.fullName.trim().isEmpty ||
              p.vehicleType.trim().length > ProfileChangeWhitelist.maxVehicleTypeLength ||
              p.vehiclePlate.trim().length > ProfileChangeWhitelist.maxVehiclePlateLength,
        )) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'INVALID_PICKERS'),
        ),
      );
      return;
    }

    final changes = buildProfileChangesDiff(
      input: event.input,
      baseline: state.studentId == event.studentId ? state.baseline : null,
    );
    if (changes.isEmpty) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ValidationFailure(code: 'NO_CHANGES'),
        ),
      );
      return;
    }

    final gen = _generation;
    final result = await _createRequest(studentId: event.studentId, changes: changes);
    // SECURITY: Không phát kết quả submit của trẻ cũ nếu phụ huynh đã chuyển trẻ hoặc BLoC đã đóng.
    if (emit.isDone || isClosed || _generation != gen || state.studentId != submittedStudentId) return;

    result.fold(
      (failure) {
        final isUnknown = ProfileRequestFormState.isUnknownWriteFailure(failure);
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.failure,
            submitFailure: failure,
            pendingChanges: isUnknown ? changes : null,
            clearPendingChanges: !isUnknown,
          ),
        );
      },
      (_) =>
          emit(state.copyWith(submitStatus: SubmitStatus.success, clearSubmitFailure: true, clearPendingChanges: true)),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _prefillCancellation?.cancel();
    return super.close();
  }
}
