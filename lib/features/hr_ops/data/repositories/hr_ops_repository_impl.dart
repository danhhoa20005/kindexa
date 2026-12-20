import '../../domain/repositories/hr_ops_repository.dart';
import '../datasources/hr_attendance_remote.dart';
import '../datasources/hr_directory_remote.dart';
import '../datasources/hr_payroll_comms_remote.dart';
import '../datasources/hr_staffing_remote.dart';
import '../datasources/hr_student_continuity_remote.dart';
import 'hr_ops_base.dart';

/// Điều phối kho dữ liệu nghiệp vụ HR qua 5 mixin nguồn dữ liệu chuyên biệt.
class HrOpsRepositoryImpl extends HrOpsBaseRepository
    with HrDirectoryRemote, HrStaffingRemote, HrStudentContinuityRemote, HrAttendanceRemote, HrPayrollCommsRemote
    implements HrOpsRepository {
  const HrOpsRepositoryImpl(super.client);
}
