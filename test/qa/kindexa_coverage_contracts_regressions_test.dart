import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_monthly_attendance_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/personal_profile/data/mappers/personal_profile_mapper.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';

class _MockProfileRepo extends Mock implements PersonalProfileRepository {}

void main() {
  group('Classrooms event contracts phân biệt đúng phạm vi lớp/học sinh', () {
    test('Sự kiện cùng dữ liệu thì bằng nhau, khác dữ liệu thì khác nhau', () {
      expect(const StudentDetailStarted('s1'), const StudentDetailStarted('s1'));
      expect(const StudentDetailStarted('s1') == const StudentDetailStarted('s2'), isFalse);
      expect(const StudentDetailRefreshed(attendanceEnabled: true).props, [true, null]);
      expect(const StudentDetailUpdated(null, forbidden: true).props, [null, true]);
      expect(const StudentDetailMutationCleared().props, isEmpty);
      expect(
        const StudentGrowthUpsertSubmitted(UpsertGrowthRecordInput(month: '2026-12', weightKg: 15, heightCm: 98)).props,
        hasLength(1),
      );
      expect(const StudentGrowthDeleteRequested('g1').props, ['g1']);
      expect(const StudentVaccinationAddSubmitted(CreateVaccinationInput(vaccineName: 'BCG')).props, hasLength(1));
      expect(const StudentVaccinationDeleteRequested('v1').props, ['v1']);

      expect(const ClassStudentsScopeChanged('c1').props, ['c1', true, true]);
      expect(const ClassStudentsSearchChanged('an').props, ['an']);
      expect(const ClassStudentsRefreshed(nutritionEnabled: false).props, [null, false]);
      expect(const ClassStudentsScopeCleared().props, isEmpty);
      expect(const ClassStudentsFilterChanged(AttendanceStatusFilter.absent).props, [AttendanceStatusFilter.absent]);

      expect(const ClassSelected('c2').props, ['c2']);
      expect(const ClassSelectorStarted().props, isEmpty);

      final month = DateTime.utc(2026, 12);
      expect(StudentMonthlyAttendanceStarted(studentId: 's1', initialMonth: month).props, ['s1', month]);
      expect(StudentMonthlyAttendanceMonthChanged(month).props, [month]);
      expect(const StudentMonthlyAttendanceRetried().props, isEmpty);

      expect(const TeacherStudentFormCreateStarted(classroomId: 'c1', classroomName: 'Mầm 1').props, ['c1', 'Mầm 1']);
      expect(const TeacherStudentFormEditPreviewRequested(UpdateStudentTeacherInput(notes: 'x')).props, hasLength(1));
      expect(
        const TeacherStudentFormCreatePreviewRequested(
          input: CreateStudentInput(classroomId: 'c1', fullName: 'Bé A', birthDateIso: '2022-01-01', gender: 'male'),
          hasParentPhoneWithoutName: true,
        ).props.last,
        isTrue,
      );
      expect(const TeacherStudentFormReconcileCandidateConfirmed().props, [null]);
      expect(const TeacherStudentFormBackToEditRequested().props, isEmpty);
    });
  });

  group('HR drilldown entities', () {
    test('Lịch làm việc cộng đúng số ca thiếu và chi tiết kiểm toán so sánh theo giá trị', () {
      const report = HrTimetableReport(
        startDate: '2026-12-14',
        daysCount: 2,
        days: [
          HrTimetableDay(date: '2026-12-14', weekday: 1, shortages: 2),
          HrTimetableDay(date: '2026-12-15', weekday: 2),
        ],
      );
      expect(report.totalShortages, 2);
      expect(report.days.first.hasShortage, isTrue);
      expect(report.days.last.hasShortage, isFalse);
      expect(report.props, hasLength(4));
      expect(report.days.first.props, hasLength(5));

      const change = HrAuditChangeField(field: 'phone', beforeValue: '090', afterValue: '091');
      const detail = HrAuditDetail(
        id: 'a1',
        source: 'hr',
        category: 'employee',
        operation: 'update',
        action: 'employee.updated',
        actorName: 'HR',
        actorRole: 'hr',
        changes: [change],
      );
      expect(detail.props, hasLength(15));
      expect(change.props, ['phone', '090', '091']);
      expect(
        detail ==
            const HrAuditDetail(
              id: 'a1',
              source: 'hr',
              category: 'employee',
              operation: 'update',
              action: 'employee.updated',
              actorName: 'HR',
              actorRole: 'hr',
              changes: [change],
            ),
        isTrue,
      );
    });
  });

  group('Hồ sơ cá nhân: kiểm tra hợp lệ và payload cập nhật', () {
    late _MockProfileRepo repo;
    late UpdatePersonalProfile update;

    setUpAll(() => registerFallbackValue(const UpdatePersonalProfileInput(fullName: 'X')));

    setUp(() {
      repo = _MockProfileRepo();
      update = UpdatePersonalProfile(repo, clock: () => DateTime.utc(2026, 12, 18));
      when(() => repo.updateMyProfile(any())).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    });

    Future<String?> codeOf(UpdatePersonalProfileInput input) async {
      final res = await update(input);
      final failure = res.failureOrNull;
      return failure is ValidationFailure ? failure.code : null;
    }

    test('Chặn SĐT vợ/chồng, SĐT khẩn cấp và ngày sinh sai định dạng mà không gọi mạng', () async {
      expect(
        await codeOf(
          const UpdatePersonalProfileInput(
            fullName: 'Lan',
            familyInfo: PersonalFamilyInfo(spousePhone: 'abc'),
          ),
        ),
        'PROFILE_PHONE_INVALID',
      );
      expect(
        await codeOf(
          const UpdatePersonalProfileInput(
            fullName: 'Lan',
            familyInfo: PersonalFamilyInfo(emergencyContactPhone: 'x'),
          ),
        ),
        'PROFILE_PHONE_INVALID',
      );
      expect(
        await codeOf(const UpdatePersonalProfileInput(fullName: 'Lan', birthDateKey: '18/12/1990')),
        'PROFILE_BIRTHDATE_INVALID',
      );
      verifyNever(() => repo.updateMyProfile(any()));
    });

    test('Chuẩn hóa tài khoản ngân hàng trước khi gửi và payload giữ khối bankAccount', () async {
      await update(
        const UpdatePersonalProfileInput(
          fullName: ' Lan ',
          bankAccount: PersonalBankAccount(
            bankName: ' VCB ',
            accountNumber: '0123 456 789',
            accountHolder: 'nguyen lan',
          ),
        ),
      );
      final sent = verify(() => repo.updateMyProfile(captureAny())).captured.single as UpdatePersonalProfileInput;
      expect(
        sent.bankAccount,
        const PersonalBankAccount(bankName: 'VCB', accountNumber: '0123456789', accountHolder: 'NGUYEN LAN'),
      );

      final body = PersonalProfileMapper.toUpdateBody(sent);
      expect(body['bankAccount'], {'bankName': 'VCB', 'accountNumber': '0123456789', 'accountHolder': 'NGUYEN LAN'});
    });

    test('Sự kiện và thẻ liên kết hồ sơ so sánh theo giá trị', () {
      expect(const PersonalProfileStarted().props, isEmpty);
      expect(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Lan')).props, hasLength(1));
      expect(const ProfileLinkItem(id: 'c1', title: 'Mầm 1').props, ['c1', 'Mầm 1', '']);
    });
  });
}
