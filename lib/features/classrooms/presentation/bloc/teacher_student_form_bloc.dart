import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';

part 'teacher_student_form_event.dart';
part 'teacher_student_form_state.dart';

/// BLoC biểu mẫu Thêm / Sửa hồ sơ học sinh dành cho Giáo viên (có bước Xem trước bắt buộc và đối soát `GET` thật).
///
/// SECURITY:
/// - Thêm mới chỉ gửi đúng `TEACHER_CREATE_FIELDS` + `classroomId`.
/// - Sửa chỉ gửi đúng `TEACHER_MUTABLE` (`healthInsuranceCode`, `bloodType`, `notes`).
/// - Khi gặp lỗi mạng/timeout/phản hồi hỏng (`hasUnknownWrite`), khóa toàn bộ thao tác gửi lại/quay lại/sửa nháp
///   cho đến khi truy vấn `GET` máy chủ đối soát xong (`HN9-003`).
class TeacherStudentFormBloc extends Bloc<TeacherStudentFormEvent, TeacherStudentFormState> {
  TeacherStudentFormBloc({
    required CreateStudent createStudent,
    required UpdateStudentByTeacher updateStudent,
    GetStudentDetail? getStudentDetail,
    GetClassStudents? getClassStudents,
    DateTime Function()? clock,
  }) : _createStudent = createStudent,
       _updateStudent = updateStudent,
       _getStudentDetail = getStudentDetail,
       _getClassStudents = getClassStudents,
       _clock = clock ?? DateTime.now,
       super(const TeacherStudentFormState()) {
    on<TeacherStudentFormCreateStarted>(_onCreateStarted);
    on<TeacherStudentFormEditStarted>(_onEditStarted);
    on<TeacherStudentFormCreatePreviewRequested>(_onCreatePreview);
    on<TeacherStudentFormEditPreviewRequested>(_onEditPreview);
    on<TeacherStudentFormBackToEditRequested>(_onBackToEdit);
    on<TeacherStudentFormUnknownWriteCleared>(_onUnknownWriteCleared);
    on<TeacherStudentFormSubmitted>(_onSubmitted, transformer: droppable());
    on<TeacherStudentFormReconcileRequested>(_onReconcileRequested, transformer: droppable());
    on<TeacherStudentFormReconcileCandidateConfirmed>(_onCandidateConfirmed, transformer: droppable());
    on<TeacherStudentFormReconcileDistinctConfirmed>(_onDistinctConfirmed);
  }

  static final RegExp _phoneRe = RegExp(r'^(0\d{9,10}|\+84[1-9]\d{8,9})$');
  static final Set<String> _validBlood = {'', ...PreschoolEnums.bloodTypes};
  static const _maxReconcilePages = 100;

  static bool isValidVietnamPhone(String phone) {
    final rawPhone = phone.replaceAll(RegExp(r'[.\s()-]'), '').trim();
    return _phoneRe.hasMatch(rawPhone);
  }

  final CreateStudent _createStudent;
  final UpdateStudentByTeacher _updateStudent;
  final GetStudentDetail? _getStudentDetail;
  final GetClassStudents? _getClassStudents;
  final DateTime Function() _clock;
  int _draftKeySeq = 0;
  int _scopeGeneration = 0;
  Cancellation? _reconcileCancellation;

  String _mintDraftIdempotencyKey() => 'stu-create-${_clock().millisecondsSinceEpoch}-${++_draftKeySeq}';

  void _onCreateStarted(TeacherStudentFormCreateStarted event, Emitter<TeacherStudentFormState> emit) {
    _scopeGeneration++;
    _reconcileCancellation?.cancel();
    _reconcileCancellation = null;
    emit(
      TeacherStudentFormState(
        mode: TeacherStudentFormMode.create,
        classroomId: event.classroomId.trim(),
        classroomName: event.classroomName.trim(),
        draftIdempotencyKey: _mintDraftIdempotencyKey(),
      ),
    );
  }

  void _onEditStarted(TeacherStudentFormEditStarted event, Emitter<TeacherStudentFormState> emit) {
    _scopeGeneration++;
    _reconcileCancellation?.cancel();
    _reconcileCancellation = null;
    emit(
      TeacherStudentFormState(
        mode: TeacherStudentFormMode.edit,
        studentId: event.detail.summary.id,
        classroomId: event.detail.summary.classroomId ?? '',
        classroomName: event.detail.summary.className,
        initialDetail: event.detail,
      ),
    );
  }

  void _onCreatePreview(TeacherStudentFormCreatePreviewRequested event, Emitter<TeacherStudentFormState> emit) {
    if (state.isWriteLocked) return;
    final err = _validateCreate(event.input, event.hasParentPhoneWithoutName);
    if (err != null) {
      emit(state.copyWith(validationError: err, clearSubmitFailure: true));
      return;
    }
    final previousPayload = state.createDraft?.toJson().toString();
    final nextPayload = event.input.toJson().toString();
    final nextKey = (state.draftIdempotencyKey.isEmpty || (previousPayload != null && previousPayload != nextPayload))
        ? _mintDraftIdempotencyKey()
        : state.draftIdempotencyKey;
    emit(
      state.copyWith(
        createDraft: event.input,
        draftIdempotencyKey: nextKey,
        step: TeacherStudentFormStep.preview,
        clearValidation: true,
        clearSubmitFailure: true,
        submitStatus: SubmitStatus.idle,
      ),
    );
  }

  void _onEditPreview(TeacherStudentFormEditPreviewRequested event, Emitter<TeacherStudentFormState> emit) {
    if (state.isWriteLocked) return;
    final err = _validateEdit(event.input);
    if (err != null) {
      emit(state.copyWith(validationError: err, clearSubmitFailure: true));
      return;
    }
    emit(
      state.copyWith(
        editDraft: event.input,
        step: TeacherStudentFormStep.preview,
        clearValidation: true,
        clearSubmitFailure: true,
        submitStatus: SubmitStatus.idle,
      ),
    );
  }

  void _onBackToEdit(TeacherStudentFormBackToEditRequested event, Emitter<TeacherStudentFormState> emit) {
    if (state.isWriteLocked) return;
    emit(state.copyWith(step: TeacherStudentFormStep.editing, clearValidation: true, clearSubmitFailure: true));
  }

  void _onUnknownWriteCleared(TeacherStudentFormUnknownWriteCleared event, Emitter<TeacherStudentFormState> emit) {
    // SAFETY (`HN9-003`): Không cho phép gỡ khóa unknown-write khi chưa qua đối soát GET máy chủ.
    if (state.isWriteLocked) return;
    emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true));
  }

  Future<void> _onSubmitted(TeacherStudentFormSubmitted event, Emitter<TeacherStudentFormState> emit) async {
    if (state.isWriteLocked || state.step != TeacherStudentFormStep.preview) return;
    if (state.mode == TeacherStudentFormMode.create && state.createDraft == null) return;
    if (state.mode == TeacherStudentFormMode.edit && (state.editDraft == null || state.studentId.isEmpty)) return;

    final scopeGeneration = _scopeGeneration;
    final effectiveKey = state.mode == TeacherStudentFormMode.create
        ? (state.draftIdempotencyKey.isNotEmpty ? state.draftIdempotencyKey : _mintDraftIdempotencyKey())
        : state.draftIdempotencyKey;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        draftIdempotencyKey: effectiveKey,
        clearSubmitFailure: true,
      ),
    );
    final result = state.mode == TeacherStudentFormMode.create
        ? await _createStudent(state.createDraft!.withIdempotencyKey(effectiveKey))
        : await _updateStudent(state.studentId, state.editDraft!);
    if (emit.isDone || isClosed || scopeGeneration != _scopeGeneration) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: failure,
          forbidden: failure is ForbiddenFailure ? true : state.forbidden,
        ),
      ),
      (detail) {
        final invalidIdentity =
            detail.summary.id.trim().isEmpty ||
            (state.mode == TeacherStudentFormMode.edit && detail.summary.id != state.studentId);
        if (invalidIdentity) {
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.failure,
              submitFailure: const MalformedResponseFailure(message: 'Post-submit studentId mismatch'),
            ),
          );
          return;
        }
        emit(state.copyWith(submitStatus: SubmitStatus.success, savedDetail: detail, clearSubmitFailure: true));
      },
    );
  }

  Future<void> _onReconcileRequested(
    TeacherStudentFormReconcileRequested event,
    Emitter<TeacherStudentFormState> emit,
  ) async {
    if (!state.hasUnknownWrite || state.isSubmitting || state.isReconciling) return;
    final cancellation = Cancellation();
    final scopeGeneration = _scopeGeneration;
    _reconcileCancellation?.cancel();
    _reconcileCancellation = cancellation;
    // A fresh read must not leave an earlier candidate list available for a
    // "different child" confirmation if a later page cannot be verified.
    final unknownFailure = switch (state.submitFailure) {
      TimeoutFailure() || NetworkFailure() || MalformedResponseFailure() => state.submitFailure,
      _ => const MalformedResponseFailure(message: 'Student write outcome remains unconfirmed'),
    };
    emit(
      state.copyWith(
        isReconciling: true,
        submitStatus: SubmitStatus.failure,
        submitFailure: unknownFailure,
        reconcileCandidates: const [],
      ),
    );
    try {
      if (state.mode == TeacherStudentFormMode.edit) {
        await _reconcileEdit(emit, cancellation, scopeGeneration);
      } else {
        await _reconcileCreate(emit, cancellation, scopeGeneration);
      }
    } finally {
      if (identical(_reconcileCancellation, cancellation)) _reconcileCancellation = null;
    }
  }

  Future<void> _reconcileEdit(
    Emitter<TeacherStudentFormState> emit,
    Cancellation cancellation,
    int scopeGeneration,
  ) async {
    final getDetail = _getStudentDetail;
    final draft = state.editDraft;
    if (getDetail == null || state.studentId.isEmpty || draft == null) {
      emit(state.copyWith(isReconciling: false));
      return;
    }
    final result = await getDetail(state.studentId, cancellation: cancellation);
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeGeneration != _scopeGeneration) return;

    result.fold((_) => emit(state.copyWith(isReconciling: false)), (detail) {
      if (detail.summary.id != state.studentId) {
        emit(
          state.copyWith(
            isReconciling: false,
            submitStatus: SubmitStatus.failure,
            submitFailure: const MalformedResponseFailure(message: 'Reconcile studentId mismatch'),
          ),
        );
        return;
      }
      if (_matchesEditDraft(detail, draft)) {
        emit(
          state.copyWith(
            isReconciling: false,
            submitStatus: SubmitStatus.success,
            savedDetail: detail,
            clearSubmitFailure: true,
            reconcileCandidates: const [],
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          isReconciling: false,
          submitStatus: SubmitStatus.idle,
          clearSubmitFailure: true,
          reconcileCandidates: const [],
        ),
      );
    });
  }

  Future<void> _reconcileCreate(
    Emitter<TeacherStudentFormState> emit,
    Cancellation cancellation,
    int scopeGeneration,
  ) async {
    final getStudents = _getClassStudents;
    final draft = state.createDraft;
    final classId = state.classroomId.isNotEmpty ? state.classroomId : (draft?.classroomId.trim() ?? '');
    if (getStudents == null || draft == null || classId.isEmpty) {
      emit(state.copyWith(isReconciling: false));
      return;
    }

    final manualCode = draft.studentCode.trim();
    final searchQuery = manualCode.isNotEmpty ? manualCode : draft.fullName.trim();
    final studentsById = <String, StudentSummary>{};
    for (var requestedPage = 1; requestedPage <= _maxReconcilePages; requestedPage++) {
      final pageResult = await getStudents(
        classroomId: classId,
        search: searchQuery,
        page: requestedPage,
        limit: 100,
        cancellation: cancellation,
      );
      if (emit.isDone || isClosed || cancellation.isCancelled || scopeGeneration != _scopeGeneration) return;
      final page = pageResult.valueOrNull;
      if (page == null || !page.paginationVerified || page.page != requestedPage || page.total < 0) {
        emit(state.copyWith(isReconciling: false));
        return;
      }
      for (final student in page.items) {
        if (student.id.trim().isEmpty) {
          emit(state.copyWith(isReconciling: false));
          return;
        }
        studentsById[student.id] = student;
      }
      if (!page.hasMore) {
        if (studentsById.length < page.total) {
          emit(state.copyWith(isReconciling: false));
          return;
        }
        break;
      }
      if (requestedPage == _maxReconcilePages) {
        // Reaching a client resource limit is not evidence that a timed-out
        // create did not commit. Keep the original draft/key and unknown lock.
        emit(state.copyWith(isReconciling: false));
        return;
      }
    }

    final items = studentsById.values.toList(growable: false);
    if (manualCode.isNotEmpty) {
      final exactMatch = _findExactCodeMatch(items, manualCode: manualCode, classroomId: classId);
      if (exactMatch != null) {
        await _completeFromExistingStudentId(
          exactMatch.id,
          emit,
          cancellation: cancellation,
          scopeGeneration: scopeGeneration,
        );
        return;
      }
    }

    final candidates = [
      for (final item in items)
        if (_matchesCreateCandidate(item, draft: draft, classroomId: classId)) item,
    ];
    if (candidates.isEmpty) {
      emit(
        state.copyWith(
          isReconciling: false,
          submitStatus: SubmitStatus.idle,
          clearSubmitFailure: true,
          reconcileCandidates: const [],
        ),
      );
      return;
    }
    emit(state.copyWith(isReconciling: false, reconcileCandidates: candidates));
  }

  Future<void> _onCandidateConfirmed(
    TeacherStudentFormReconcileCandidateConfirmed event,
    Emitter<TeacherStudentFormState> emit,
  ) async {
    if (state.reconcileCandidates.isEmpty || state.isSubmitting || state.isReconciling) return;
    final target = event.candidate ?? state.reconcileCandidates.first;
    if (!state.reconcileCandidates.any((c) => c.id == target.id)) return;
    if (_getStudentDetail == null) {
      emit(
        state.copyWith(
          isReconciling: false,
          submitStatus: SubmitStatus.success,
          savedDetail: StudentDetail(summary: target),
          clearSubmitFailure: true,
          reconcileCandidates: const [],
        ),
      );
      return;
    }
    final cancellation = Cancellation();
    final scopeGeneration = _scopeGeneration;
    _reconcileCancellation?.cancel();
    _reconcileCancellation = cancellation;
    emit(state.copyWith(isReconciling: true));
    try {
      await _completeFromExistingStudentId(
        target.id,
        emit,
        cancellation: cancellation,
        scopeGeneration: scopeGeneration,
      );
    } finally {
      if (identical(_reconcileCancellation, cancellation)) _reconcileCancellation = null;
    }
  }

  Future<void> _completeFromExistingStudentId(
    String targetId,
    Emitter<TeacherStudentFormState> emit, {
    required Cancellation cancellation,
    required int scopeGeneration,
  }) async {
    final getDetail = _getStudentDetail;
    if (getDetail == null || targetId.trim().isEmpty) {
      emit(state.copyWith(isReconciling: false));
      return;
    }
    final detailResult = await getDetail(targetId, cancellation: cancellation);
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeGeneration != _scopeGeneration) return;

    detailResult.fold((_) => emit(state.copyWith(isReconciling: false)), (detail) {
      if (detail.summary.id != targetId) {
        emit(state.copyWith(isReconciling: false));
        return;
      }
      emit(
        state.copyWith(
          isReconciling: false,
          submitStatus: SubmitStatus.success,
          savedDetail: detail,
          clearSubmitFailure: true,
          reconcileCandidates: const [],
        ),
      );
    });
  }

  void _onDistinctConfirmed(TeacherStudentFormReconcileDistinctConfirmed event, Emitter<TeacherStudentFormState> emit) {
    if (state.reconcileCandidates.isEmpty || state.isSubmitting || state.isReconciling) return;
    emit(
      state.copyWith(
        isReconciling: false,
        submitStatus: SubmitStatus.idle,
        clearSubmitFailure: true,
        reconcileCandidates: const [],
      ),
    );
  }

  TeacherStudentValidationError? _validateCreate(CreateStudentInput input, bool hasOrphanPhone) {
    if (input.classroomId.trim().isEmpty ||
        input.fullName.trim().isEmpty ||
        input.birthDateIso.trim().isEmpty ||
        !const {'male', 'female'}.contains(input.gender.trim())) {
      return TeacherStudentValidationError.missingRequired;
    }
    if (!_isValidPreschoolBirthDate(input.birthDateIso.trim(), _clock())) {
      return TeacherStudentValidationError.invalidBirthDate;
    }
    if (!_validBlood.contains(input.bloodType.trim().toUpperCase())) {
      return TeacherStudentValidationError.invalidBloodType;
    }
    if (_exceedsCreateLimits(input)) {
      return TeacherStudentValidationError.fieldTooLong;
    }
    if (hasOrphanPhone || !_areParentsValid(input.parents)) {
      return TeacherStudentValidationError.invalidParentContact;
    }
    return null;
  }

  TeacherStudentValidationError? _validateEdit(UpdateStudentTeacherInput input) {
    final blood = (input.bloodType ?? '').trim().toUpperCase();
    if (!_validBlood.contains(blood)) return TeacherStudentValidationError.invalidBloodType;
    if ((input.healthInsuranceCode ?? '').trim().length > 30 || (input.notes ?? '').trim().length > 2000) {
      return TeacherStudentValidationError.fieldTooLong;
    }
    return null;
  }

  @override
  Future<void> close() {
    _scopeGeneration++;
    _reconcileCancellation?.cancel();
    _reconcileCancellation = null;
    return super.close();
  }
}

bool _isValidPreschoolBirthDate(String iso, DateTime clockNow) {
  final parsed = SchoolTime.parseDateKey(iso);
  if (parsed == null) return false;
  final now = SchoolTime.now(clockNow);
  final today = DateTime(now.year, now.month, now.day);
  final bd = DateTime(parsed.year, parsed.month, parsed.day);
  if (bd.isAfter(today)) return false;
  final ageDays = today.difference(bd).inDays;
  return ageDays <= (12 * 366);
}

bool _exceedsCreateLimits(CreateStudentInput input) {
  return input.fullName.trim().length > 120 ||
      input.healthInsuranceCode.trim().length > 30 ||
      input.address.trim().length > 500 ||
      input.nationality.trim().length > 80 ||
      input.ethnicity.trim().length > 80 ||
      input.birthPlace.trim().length > 120 ||
      input.notes.trim().length > 2000;
}

bool _areParentsValid(List<StudentParentContact> parents) {
  for (final p in parents) {
    if (p.fullName.trim().isEmpty) return false;
    if (!TeacherStudentFormBloc.isValidVietnamPhone(p.phone)) return false;
  }
  return true;
}

bool _matchesEditDraft(StudentDetail detail, UpdateStudentTeacherInput draft) {
  if (draft.healthInsuranceCode != null && detail.healthInsuranceCode.trim() != draft.healthInsuranceCode!.trim()) {
    return false;
  }
  if (draft.bloodType != null && detail.bloodType.trim().toUpperCase() != draft.bloodType!.trim().toUpperCase()) {
    return false;
  }
  if (draft.notes != null && detail.notes.trim() != draft.notes!.trim()) {
    return false;
  }
  return true;
}

StudentSummary? _findExactCodeMatch(
  List<StudentSummary> items, {
  required String manualCode,
  required String classroomId,
}) {
  final expectedCode = manualCode.trim().toLowerCase();
  for (final item in items) {
    final inScope = item.classroomId == null || item.classroomId!.isEmpty || item.classroomId == classroomId;
    if (inScope && item.studentCode.trim().toLowerCase() == expectedCode) {
      return item;
    }
  }
  return null;
}

bool _matchesCreateCandidate(StudentSummary item, {required CreateStudentInput draft, required String classroomId}) {
  final inScope = item.classroomId == null || item.classroomId!.isEmpty || item.classroomId == classroomId;
  if (!inScope || item.birthDate == null) return false;
  final sameName = _normalizeComparableName(item.fullName) == _normalizeComparableName(draft.fullName);
  final sameBirthDate = SchoolTime.dateKey(item.birthDate!) == draft.birthDateIso.trim();
  final sameGender = _normalizeComparableGender(item.gender) == _normalizeComparableGender(draft.gender);
  return sameName && sameBirthDate && sameGender;
}

String _normalizeComparableName(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

String _normalizeComparableGender(String raw) => switch (raw.trim().toLowerCase()) {
  'male' || 'm' || 'nam' => 'male',
  'female' || 'f' || 'n\u1eef' || 'nu' => 'female',
  _ => raw.trim().toLowerCase(),
};
