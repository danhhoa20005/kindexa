import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/vietnamese_search.dart';
import '../entities/pickup_entities.dart';
import '../repositories/pickup_repository.dart';

/// Tìm kiếm học sinh đón trả trong phạm vi giáo viên phụ trách (`GET /pickups/students-search`).
class SearchPickupStudents {
  const SearchPickupStudents(this._repository);

  final PickupRepository _repository;

  Future<Result<PickupStudentSearchPage>> call({required String search, int page = 1, Cancellation? cancellation}) =>
      _repository.searchStudents(search: search.trim(), page: page < 1 ? 1 : page, cancellation: cancellation);
}

/// Tạo yêu cầu OTP đón hộ khớp `guardController.requestPickupOtp` trên Khoa.
class RequestPickupOtp {
  const RequestPickupOtp(this._repository);

  final PickupRepository _repository;

  static final RegExp _last4Regex = RegExp(r'^\d{4}$');

  Future<Result<PickupOtpChallenge>> call(RequestPickupOtpParams params) {
    final studentId = params.studentId.trim();
    final fullName = params.fullName.trim();
    final phone = params.phone.trim();
    final idLast4 = params.identityCardLast4.trim();

    if (studentId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PICKUP_STUDENT_REQUIRED')));
    }
    if (fullName.isEmpty || fullName.length > 120) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PICKUP_OTP_NAME_REQUIRED')));
    }
    if (!VietnameseSearch.isValidPhone(phone)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PICKUP_OTP_PHONE_INVALID')));
    }
    if (idLast4.isNotEmpty && !_last4Regex.hasMatch(idLast4)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PICKUP_OTP_ID_LAST4_INVALID')));
    }
    final cleanPlate = params.vehiclePlate.trim().toUpperCase();
    if (cleanPlate.length > 20) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PICKUP_OTP_PLATE_TOO_LONG')));
    }
    return _repository.requestPickupOtp(
      RequestPickupOtpParams(
        studentId: studentId,
        fullName: fullName,
        phone: phone,
        relationship: params.relationship.trim(),
        identityCardLast4: idLast4,
        vehicleType: params.vehicleType.trim(),
        vehiclePlate: cleanPlate,
      ),
    );
  }
}

/// Xác minh mã OTP 6 chữ số do phụ huynh cung cấp (`POST /pickups/pickup-otp/:id/verify`).
class VerifyPickupOtp {
  const VerifyPickupOtp(this._repository);

  final PickupRepository _repository;

  static final RegExp _otpRegex = RegExp(r'^\d{6}$');

  Future<Result<PickupRecord>> call({required String challengeId, required String otp}) {
    final trimmedId = challengeId.trim();
    final trimmedOtp = otp.trim();
    if (trimmedId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PICKUP_ID_REQUIRED')));
    }
    if (!_otpRegex.hasMatch(trimmedOtp)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PICKUP_OTP_CODE_INVALID')));
    }
    return _repository.verifyPickupOtp(challengeId: trimmedId, otp: trimmedOtp);
  }
}
