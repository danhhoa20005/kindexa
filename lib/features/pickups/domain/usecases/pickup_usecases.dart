import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/pickup_entities.dart';
import '../repositories/pickup_repository.dart';

final _hhMmPattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

class GetStudentPickups {
  const GetStudentPickups(this._repository);

  final PickupRepository _repository;

  Future<Result<List<PickupRecord>>> call({
    required String studentId,
    String? pickupDate,
    Cancellation? cancellation,
  }) => _repository.getPickups(studentId: studentId, pickupDate: pickupDate, cancellation: cancellation);
}

/// Đăng ký lịch đón mới cho phụ huynh; kiểm tra điều kiện cục bộ trước khi gửi.
class CreatePickup {
  const CreatePickup(this._repository, {String Function()? today}) : _today = today;

  final PickupRepository _repository;
  final String Function()? _today;

  Future<Result<PickupRecord>> call(CreatePickupParams params) async {
    if (params.studentId.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_STUDENT_REQUIRED'));
    }
    if (params.pickerId.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_PICKER_REQUIRED'));
    }
    final today = _today?.call();
    if (today != null && params.pickupDate.compareTo(today) < 0) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_PAST_DATE'));
    }
    final time = params.expectedPickupTime.trim();
    if (time.isNotEmpty && !_hhMmPattern.hasMatch(time)) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_INVALID_TIME'));
    }
    final note = params.note.trim();
    if (note.length > kPickupNoteMaxLength) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_NOTE_TOO_LONG'));
    }
    return _repository.createPickup(
      CreatePickupParams(
        studentId: params.studentId,
        pickerId: params.pickerId,
        pickupDate: params.pickupDate,
        expectedPickupTime: time,
        note: note,
      ),
    );
  }
}

class CancelPickup {
  const CancelPickup(this._repository);

  final PickupRepository _repository;

  Future<Result<String?>> call({required String pickupId, required String reason}) async {
    if (pickupId.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_ID_REQUIRED'));
    }
    final trimmed = reason.trim();
    if (trimmed.length > kPickupNoteMaxLength) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_NOTE_TOO_LONG'));
    }
    return _repository.cancelPickup(pickupId: pickupId, reason: trimmed);
  }
}

class GetPickupClassRoster {
  const GetPickupClassRoster(this._repository);

  final PickupRepository _repository;

  Future<Result<PickupClassRoster>> call({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  }) => _repository.getClassRoster(classroomId: classroomId, pickupDate: pickupDate, cancellation: cancellation);
}

class ConfirmPickup {
  const ConfirmPickup(this._repository);

  final PickupRepository _repository;

  Future<Result<String?>> call(ConfirmPickupParams params) async {
    if (params.pickupId.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_ID_REQUIRED'));
    }
    final note = params.confirmationNote.trim();
    if (note.length > kPickupNoteMaxLength) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_NOTE_TOO_LONG'));
    }
    return _repository.confirmPickup(
      ConfirmPickupParams(
        pickupId: params.pickupId,
        confirmationNote: note,
        photoCompared: params.photoCompared,
        vehicleCompared: params.vehicleCompared,
        forceAbsentHandover: params.forceAbsentHandover,
      ),
    );
  }
}

class DirectHandover {
  const DirectHandover(this._repository);

  final PickupRepository _repository;

  Future<Result<String?>> call(DirectHandoverParams params) async {
    if (params.studentId.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_STUDENT_REQUIRED'));
    }
    if (params.pickerId.trim().isEmpty && params.pickerKey.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_PICKER_REQUIRED'));
    }
    final note = params.note.trim();
    if (note.length > kPickupNoteMaxLength) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_NOTE_TOO_LONG'));
    }
    return _repository.directHandover(
      DirectHandoverParams(
        studentId: params.studentId,
        pickupDate: params.pickupDate,
        pickerId: params.pickerId.trim(),
        pickerKey: params.pickerKey.trim(),
        note: note,
        forceAbsentHandover: params.forceAbsentHandover,
        skipAfternoonSnack: params.skipAfternoonSnack,
      ),
    );
  }
}

/// Lưu và gửi duyệt danh sách người đón ủy quyền từ màn Đón trẻ của phụ huynh.
class SaveParentAuthorizedPickers {
  const SaveParentAuthorizedPickers(this._repository);

  final PickupRepository _repository;
  static final _idCardPattern = RegExp(r'^(\d{4}|\d{9}|\d{12})$');

  Future<Result<String?>> call(SaveAuthorizedPickersParams params) async {
    if (params.studentId.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_STUDENT_REQUIRED'));
    }
    if (params.authorizedPickers.isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_PICKER_REQUIRED'));
    }
    for (final p in params.authorizedPickers) {
      final name = p.fullName.trim();
      if (name.isEmpty || name.length > 120) {
        return const Result.failure(ValidationFailure(code: 'PICKUP_PICKER_NAME_INVALID'));
      }
      final digits = p.phone.replaceAll(RegExp(r'\D'), '');
      if (p.phone.trim().isNotEmpty && (digits.length < 8 || digits.length > 15)) {
        return const Result.failure(ValidationFailure(code: 'PICKUP_PICKER_PHONE_INVALID'));
      }
      final idCard = p.identityCard?.replaceAll(RegExp(r'\s+'), '') ?? '';
      if (idCard.isNotEmpty && !_idCardPattern.hasMatch(idCard)) {
        return const Result.failure(ValidationFailure(code: 'PICKUP_PICKER_ID_INVALID'));
      }
    }
    return _repository.saveParentAuthorizedPickers(params);
  }
}

/// Hoàn tác bàn giao nhầm trong ngày — BẮT BUỘC nhập lý do để lưu vết an toàn.
class UndoHandover {
  const UndoHandover(this._repository);

  final PickupRepository _repository;

  Future<Result<String?>> call({required String pickupId, required String reason}) async {
    if (pickupId.trim().isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_ID_REQUIRED'));
    }
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_UNDO_REASON_REQUIRED'));
    }
    if (trimmed.length > kPickupNoteMaxLength) {
      return const Result.failure(ValidationFailure(code: 'PICKUP_NOTE_TOO_LONG'));
    }
    return _repository.undoHandover(pickupId: pickupId, reason: trimmed);
  }
}
