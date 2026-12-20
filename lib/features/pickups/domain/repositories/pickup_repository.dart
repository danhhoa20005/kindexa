import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/pickup_entities.dart';

/// Hợp đồng truy cập nghiệp vụ đón trả trẻ (phụ huynh & giáo viên).
///
/// SECURITY: mọi thao tác ghi (đăng ký, hủy, xác nhận bàn giao, bàn giao trực
/// tiếp, hoàn tác) không retry tự động và chỉ cập nhật UI sau khi server OK.
abstract interface class PickupRepository {
  Future<Result<List<PickupRecord>>> getPickups({
    required String studentId,
    String? pickupDate,
    Cancellation? cancellation,
  });

  Future<Result<PickupRecord>> createPickup(CreatePickupParams params);

  Future<Result<String?>> cancelPickup({required String pickupId, required String reason});

  Future<Result<PickupClassRoster>> getClassRoster({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  });

  Future<Result<String?>> confirmPickup(ConfirmPickupParams params);

  Future<Result<String?>> directHandover(DirectHandoverParams params);

  Future<Result<String?>> undoHandover({required String pickupId, required String reason});

  /// Tìm học sinh trong phạm vi lớp giáo viên phụ trách (`GET /pickups/students-search?search=&page=`).
  Future<Result<PickupStudentSearchPage>> searchStudents({
    required String search,
    int page = 1,
    Cancellation? cancellation,
  });

  /// Gửi mã OTP 6 số (hiệu lực 10 phút) tới phụ huynh cho người đón hộ (`POST /pickups/pickup-otp`).
  Future<Result<PickupOtpChallenge>> requestPickupOtp(RequestPickupOtpParams params);

  /// Xác minh mã OTP 6 số (`POST /pickups/pickup-otp/:id/verify`), tạo `PickupRecord` trạng thái `scheduled`.
  Future<Result<PickupRecord>> verifyPickupOtp({required String challengeId, required String otp});

  /// Phụ huynh lưu & gửi nhà trường phê duyệt người đón ủy quyền (`POST /pickups` `mode: 'save_authorized_pickers'`).
  Future<Result<String?>> saveParentAuthorizedPickers(SaveAuthorizedPickersParams params);
}
