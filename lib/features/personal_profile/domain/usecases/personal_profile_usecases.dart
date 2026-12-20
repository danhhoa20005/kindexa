import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/vietnamese_search.dart';
import '../entities/personal_profile_entities.dart';
import '../repositories/personal_profile_repository.dart';

/// Lấy hồ sơ cá nhân đầy đủ của tài khoản đang đăng nhập (`GET /auth/me/profile`).
class GetPersonalProfile {
  const GetPersonalProfile(this._repository);

  final PersonalProfileRepository _repository;

  Future<Result<PersonalProfile>> call({Cancellation? cancellation}) =>
      _repository.getMyProfile(cancellation: cancellation);
}

/// Kiểm tra hợp lệ client-side khớp `personalProfileService.js` trước khi gửi `PUT /auth/me/profile`.
class UpdatePersonalProfile {
  UpdatePersonalProfile(this._repository, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final PersonalProfileRepository _repository;
  final DateTime Function() _clock;

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Future<Result<PersonalProfile>> call(UpdatePersonalProfileInput input) {
    final fullName = input.fullName.trim();
    if (fullName.length < 2 || fullName.length > 120) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PROFILE_FULLNAME_INVALID')));
    }
    final phone = input.phone.trim();
    if (phone.isNotEmpty && !VietnameseSearch.isValidPhone(phone)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PROFILE_PHONE_INVALID')));
    }
    final email = input.email.trim().toLowerCase();
    if (email.isNotEmpty && !_emailRegex.hasMatch(email)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PROFILE_EMAIL_INVALID')));
    }
    final spousePhone = input.familyInfo.spousePhone.trim();
    if (spousePhone.isNotEmpty && !VietnameseSearch.isValidPhone(spousePhone)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PROFILE_PHONE_INVALID')));
    }
    final emergencyPhone = input.familyInfo.emergencyContactPhone.trim();
    if (emergencyPhone.isNotEmpty && !VietnameseSearch.isValidPhone(emergencyPhone)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PROFILE_PHONE_INVALID')));
    }
    final birthDateKey = input.birthDateKey.trim();
    if (birthDateKey.isNotEmpty) {
      if (!_dateRegex.hasMatch(birthDateKey)) {
        return Future.value(const Result.failure(ValidationFailure(code: 'PROFILE_BIRTHDATE_INVALID')));
      }
      final parsed = SchoolTime.parseDateKey(birthDateKey);
      if (parsed == null || birthDateKey.compareTo(SchoolTime.todayKey(_clock())) > 0) {
        return Future.value(const Result.failure(ValidationFailure(code: 'PROFILE_BIRTHDATE_INVALID')));
      }
    }
    return _repository.updateMyProfile(
      UpdatePersonalProfileInput(
        fullName: fullName,
        phone: phone,
        email: email,
        gender: input.gender.trim(),
        birthDateKey: birthDateKey,
        address: input.address.trim(),
        hometown: input.hometown.trim(),
        ethnicity: input.ethnicity.trim().isEmpty ? 'Kinh' : input.ethnicity.trim(),
        familyInfo: PersonalFamilyInfo(
          maritalStatus: input.familyInfo.maritalStatus.trim(),
          spouseName: input.familyInfo.spouseName.trim(),
          spousePhone: spousePhone,
          childrenCount: input.familyInfo.childrenCount.clamp(0, 20),
          emergencyContactName: input.familyInfo.emergencyContactName.trim(),
          emergencyContactRelation: input.familyInfo.emergencyContactRelation.trim(),
          emergencyContactPhone: emergencyPhone,
          familyNote: input.familyInfo.familyNote.trim(),
        ),
        bankAccount: input.bankAccount == null
            ? null
            : PersonalBankAccount(
                bankName: input.bankAccount!.bankName.trim(),
                accountNumber: input.bankAccount!.accountNumber.replaceAll(RegExp(r'\s+'), ''),
                accountHolder: input.bankAccount!.accountHolder.trim().toUpperCase(),
              ),
      ),
    );
  }
}
