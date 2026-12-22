import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/pickup_entities.dart';
import '../../domain/usecases/pickup_otp_usecases.dart';
import 'pickup_otp_reconciliation_memory.dart';

part 'teacher_pickup_otp_event.dart';
part 'teacher_pickup_otp_state.dart';

/// BLoC xử lý luồng đón hộ qua OTP 6 số cho giáo viên (Khoa `011f72c`, gia cố HN-R07):
/// 1. Tìm học sinh trong phạm vi lớp (`GET /pickups/students-search?search=&page=`) có lỗi/rỗng/phân trang.
/// 2. Gửi yêu cầu OTP 6 số tới phụ huynh (`POST /pickups/pickup-otp`).
/// 3. Xác minh OTP (`POST /pickups/pickup-otp/:id/verify`) → tạo `PickupRecord` trạng thái `scheduled`,
///    tách biệt hoàn toàn với bước bàn giao vật lý trên roster.
class TeacherPickupOtpBloc extends Bloc<TeacherPickupOtpEvent, TeacherPickupOtpState> {
  TeacherPickupOtpBloc({
    required SearchPickupStudents searchStudents,
    required RequestPickupOtp requestOtp,
    required VerifyPickupOtp verifyOtp,
    DateTime Function()? now,
    Duration debounceDuration = const Duration(milliseconds: 300),
  }) : _searchStudents = searchStudents,
       _requestOtp = requestOtp,
       _verifyOtp = verifyOtp,
       _now = now ?? DateTime.now,
       _debounceDuration = debounceDuration,
       super(const TeacherPickupOtpState()) {
    on<TeacherPickupOtpSearchChanged>(_onSearch, transformer: restartable());
    on<TeacherPickupOtpSearchNextPage>(_onSearchNextPage, transformer: droppable());
    on<TeacherPickupOtpStudentSelected>(_onSelected);
    on<TeacherPickupOtpStudentCleared>(_onStudentCleared);
    on<TeacherPickupOtpRequested>(_onRequestOtp, transformer: droppable());
    on<TeacherPickupOtpVerified>(_onVerifyOtp, transformer: droppable());
    on<TeacherPickupOtpCountdownExpired>(_onCountdownExpired);
    on<TeacherPickupOtpReset>(_onReset);
    on<TeacherPickupOtpUnknownCleared>(_onUnknownCleared);
    on<TeacherPickupOtpChallengeRestored>(_onChallengeRestored);
  }

  final SearchPickupStudents _searchStudents;
  final RequestPickupOtp _requestOtp;
  final VerifyPickupOtp _verifyOtp;
  final DateTime Function() _now;
  final Duration _debounceDuration;
  Cancellation? _searchCancel;

  Future<void> _onSearch(TeacherPickupOtpSearchChanged event, Emitter<TeacherPickupOtpState> emit) async {
    _searchCancel?.cancel();
    final isInitialEmptyLoad = state.searchStatus == LoadStatus.initial && event.query.isEmpty;
    if (!isInitialEmptyLoad && _debounceDuration > Duration.zero) {
      await Future<void>.delayed(_debounceDuration);
      if (emit.isDone) return;
    }
    final cancel = _searchCancel = Cancellation();
    emit(
      state.copyWith(
        searchQuery: event.query,
        searchStatus: LoadStatus.loading,
        searchPage: 1,
        searchTotalPages: 1,
        isLoadingMore: false,
        clearSearchFailure: true,
      ),
    );
    final res = await _searchStudents(search: event.query, page: 1, cancellation: cancel);
    if (emit.isDone || cancel.isCancelled) return;
    res.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(searchStatus: LoadStatus.failure, searchFailure: failure, isLoadingMore: false));
      },
      (page) => emit(
        state.copyWith(
          searchStatus: page.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          searchResults: page.items,
          searchPage: page.page,
          searchTotalPages: page.totalPages,
          isLoadingMore: false,
          clearSearchFailure: true,
        ),
      ),
    );
  }

  Future<void> _onSearchNextPage(TeacherPickupOtpSearchNextPage event, Emitter<TeacherPickupOtpState> emit) async {
    if (!state.hasMoreSearchResults || state.isLoadingMore || state.searchStatus == LoadStatus.loading) return;
    final nextPage = state.searchPage + 1;
    final query = state.searchQuery;
    final cancel = _searchCancel = Cancellation();
    emit(state.copyWith(isLoadingMore: true, clearSearchFailure: true));
    final res = await _searchStudents(search: query, page: nextPage, cancellation: cancel);
    if (emit.isDone || cancel.isCancelled || state.searchQuery != query) return;
    res.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(isLoadingMore: false, searchFailure: failure));
      },
      (page) {
        final seen = <String>{for (final item in state.searchResults) item.id};
        final merged = [
          ...state.searchResults,
          for (final item in page.items)
            if (seen.add(item.id)) item,
        ];
        emit(
          state.copyWith(
            searchStatus: merged.isEmpty ? LoadStatus.empty : LoadStatus.success,
            searchResults: merged,
            searchPage: page.page,
            searchTotalPages: page.totalPages,
            isLoadingMore: false,
            clearSearchFailure: true,
          ),
        );
      },
    );
  }

  void _onSelected(TeacherPickupOtpStudentSelected event, Emitter<TeacherPickupOtpState> emit) {
    // SAFETY (HN-R07, R5): Không cho đổi học sinh khi đang gửi/xác minh hoặc đang chờ đối soát kết quả.
    if (state.isBusy || state.unknownOutcome) return;
    emit(
      state.copyWith(
        selectedStudent: event.student,
        requestStatus: SubmitStatus.idle,
        verifyStatus: SubmitStatus.idle,
        clearChallenge: true,
        clearVerified: true,
        clearActionFailure: true,
        isExpired: false,
        unknownOutcome: false,
      ),
    );
  }

  void _onStudentCleared(TeacherPickupOtpStudentCleared event, Emitter<TeacherPickupOtpState> emit) {
    if (state.isBusy || state.unknownOutcome) return;
    emit(
      state.copyWith(
        clearSelectedStudent: true,
        requestStatus: SubmitStatus.idle,
        verifyStatus: SubmitStatus.idle,
        clearChallenge: true,
        clearVerified: true,
        clearActionFailure: true,
        isExpired: false,
        unknownOutcome: false,
      ),
    );
  }

  void _onReset(TeacherPickupOtpReset event, Emitter<TeacherPickupOtpState> emit) {
    if (state.isBusy || state.unknownOutcome) return;
    emit(
      state.copyWith(
        requestStatus: SubmitStatus.idle,
        verifyStatus: SubmitStatus.idle,
        clearChallenge: true,
        clearVerified: true,
        clearActionFailure: true,
        isExpired: false,
        unknownOutcome: false,
      ),
    );
  }

  void _onUnknownCleared(TeacherPickupOtpUnknownCleared event, Emitter<TeacherPickupOtpState> emit) {
    if (state.isBusy || !state.unknownOutcome || state.challenge != null) return;
    emit(state.copyWith(requestStatus: SubmitStatus.idle, clearActionFailure: true, unknownOutcome: false));
  }

  void _onCountdownExpired(TeacherPickupOtpCountdownExpired event, Emitter<TeacherPickupOtpState> emit) {
    if (state.challenge == null || state.isExpired) return;
    emit(state.copyWith(isExpired: true));
  }

  void _onChallengeRestored(TeacherPickupOtpChallengeRestored event, Emitter<TeacherPickupOtpState> emit) {
    final expiresAt = event.challenge.expiresAt;
    // SAFETY (R4): Từ chối khôi phục khi thiếu `expiresAt` hoặc đã chạm/quá mốc hết hạn.
    if (expiresAt == null || !_now().toUtc().isBefore(expiresAt.toUtc())) return;
    final pendingUnknown = PickupOtpReconciliationMemory.isUnknown(event.challenge.challengeId, now: _now());
    emit(
      state.copyWith(
        selectedStudent: event.student,
        requestStatus: SubmitStatus.success,
        challenge: event.challenge,
        verifyStatus: pendingUnknown ? SubmitStatus.failure : SubmitStatus.idle,
        clearVerified: true,
        actionFailure: pendingUnknown ? const TimeoutFailure(isMutation: true) : null,
        clearActionFailure: !pendingUnknown,
        isExpired: false,
        unknownOutcome: pendingUnknown,
      ),
    );
  }

  Future<void> _onRequestOtp(TeacherPickupOtpRequested event, Emitter<TeacherPickupOtpState> emit) async {
    emit(
      state.copyWith(
        requestStatus: SubmitStatus.submitting,
        clearActionFailure: true,
        isExpired: false,
        unknownOutcome: false,
      ),
    );
    final res = await _requestOtp(event.params);
    if (emit.isDone) return;
    res.fold(
      (failure) => emit(
        state.copyWith(
          requestStatus: SubmitStatus.failure,
          actionFailure: failure,
          unknownOutcome: failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure,
        ),
      ),
      (challenge) {
        final alreadyExpired = challenge.expiresAt != null && !_now().isBefore(challenge.expiresAt!.toLocal());
        emit(
          state.copyWith(
            requestStatus: SubmitStatus.success,
            challenge: challenge,
            isExpired: alreadyExpired,
            unknownOutcome: false,
            clearActionFailure: true,
          ),
        );
      },
    );
  }

  Future<void> _onVerifyOtp(TeacherPickupOtpVerified event, Emitter<TeacherPickupOtpState> emit) async {
    final challenge = state.challenge;
    // SAFETY (R5): Không gửi lặp yêu cầu xác minh OTP khi đang chờ đối soát kết quả chưa rõ.
    if (challenge == null || state.verifyStatus == SubmitStatus.success || state.unknownOutcome) return;
    // SAFETY (HN-R07): Chặn xác minh ngay phía client nếu OTP đã hết hiệu lực.
    final expiredNow =
        state.isExpired || (challenge.expiresAt != null && !_now().toUtc().isBefore(challenge.expiresAt!.toUtc()));
    if (expiredNow) {
      PickupOtpReconciliationMemory.clearChallenge(challenge.challengeId);
      emit(
        state.copyWith(
          isExpired: true,
          verifyStatus: SubmitStatus.failure,
          actionFailure: const ValidationFailure(code: 'PICKUP_OTP_EXPIRED'),
          unknownOutcome: false,
        ),
      );
      return;
    }

    emit(state.copyWith(verifyStatus: SubmitStatus.submitting, clearActionFailure: true, unknownOutcome: false));
    final res = await _verifyOtp(challengeId: challenge.challengeId, otp: event.otp);
    if (emit.isDone) return;
    res.fold(
      (failure) {
        final isUnknown = failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;
        if (isUnknown) {
          PickupOtpReconciliationMemory.markUnknown(
            challenge.challengeId,
            expiresAt: challenge.expiresAt,
            studentId: state.selectedStudent?.id,
          );
        } else if (failure is ConflictFailure || failure is RateLimitedFailure) {
          PickupOtpReconciliationMemory.clearChallenge(challenge.challengeId);
        }
        emit(
          state.copyWith(
            verifyStatus: SubmitStatus.failure,
            actionFailure: failure,
            isExpired: failure is ConflictFailure || failure is RateLimitedFailure ? true : state.isExpired,
            unknownOutcome: isUnknown,
          ),
        );
      },
      (record) {
        PickupOtpReconciliationMemory.clearChallenge(challenge.challengeId);
        emit(
          state.copyWith(
            verifyStatus: SubmitStatus.success,
            verifiedRecord: record,
            unknownOutcome: false,
            clearActionFailure: true,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _searchCancel?.cancel();
    return super.close();
  }
}
