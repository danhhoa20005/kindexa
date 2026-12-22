part of 'teacher_pickup_otp_bloc.dart';

sealed class TeacherPickupOtpEvent extends Equatable {
  const TeacherPickupOtpEvent();

  @override
  List<Object?> get props => [];
}

final class TeacherPickupOtpSearchChanged extends TeacherPickupOtpEvent {
  const TeacherPickupOtpSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Tải thêm trang tiếp theo cho kết quả tìm học sinh đón hộ (HN-R07).
final class TeacherPickupOtpSearchNextPage extends TeacherPickupOtpEvent {
  const TeacherPickupOtpSearchNextPage();
}

final class TeacherPickupOtpStudentSelected extends TeacherPickupOtpEvent {
  const TeacherPickupOtpStudentSelected(this.student);

  final PickupStudentSearchItem student;

  @override
  List<Object?> get props => [student];
}

/// Bỏ chọn học sinh hiện tại để quay lại danh sách tìm kiếm (khóa khi đang gửi/xác minh).
final class TeacherPickupOtpStudentCleared extends TeacherPickupOtpEvent {
  const TeacherPickupOtpStudentCleared();
}

final class TeacherPickupOtpRequested extends TeacherPickupOtpEvent {
  const TeacherPickupOtpRequested(this.params);

  final RequestPickupOtpParams params;

  @override
  List<Object?> get props => [params];
}

final class TeacherPickupOtpVerified extends TeacherPickupOtpEvent {
  const TeacherPickupOtpVerified(this.otp);

  final String otp;

  @override
  List<Object?> get props => [otp];
}

/// Đồng hồ đếm ngược `expiresAt` đã chạm 0 — khóa nút xác minh OTP (HN-R07).
final class TeacherPickupOtpCountdownExpired extends TeacherPickupOtpEvent {
  const TeacherPickupOtpCountdownExpired();
}

final class TeacherPickupOtpReset extends TeacherPickupOtpEvent {
  const TeacherPickupOtpReset();
}

/// Mở khóa bước yêu cầu OTP (`challenge == null`) sau khi đối soát mà không làm mất thông tin người đón đã nhập.
final class TeacherPickupOtpUnknownCleared extends TeacherPickupOtpEvent {
  const TeacherPickupOtpUnknownCleared();
}

/// Khôi phục yêu cầu OTP 6 số đang còn hiệu lực trong phiên làm việc (`S-19`) khi mở lại sheet.
final class TeacherPickupOtpChallengeRestored extends TeacherPickupOtpEvent {
  const TeacherPickupOtpChallengeRestored({required this.student, required this.challenge});

  final PickupStudentSearchItem student;
  final PickupOtpChallenge challenge;

  @override
  List<Object?> get props => [student, challenge];
}
