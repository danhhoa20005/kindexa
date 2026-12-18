import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/pending_write_marker_storage.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_monthly_attendance_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_attendance_mapper.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_guards.dart';
import 'package:school_mobile/features/personal_profile/data/mappers/personal_profile_mapper.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';

class _MockProfileRepo extends Mock implements PersonalProfileRepository {}

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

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

    test('PersonalProfileBloc giữ khóa unknown-write khi Clear, chỉ mở sau Refreshed thành công', () async {
      final getProfile = GetPersonalProfile(repo);
      const loadedProfile = PersonalProfile(userId: 'u1', username: 'gv1', role: 'teacher', fullName: 'Cô Lan');
      when(() => repo.getMyProfile(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(loadedProfile));
      when(() => repo.updateMyProfile(any())).thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

      final bloc = PersonalProfileBloc(getProfile: getProfile, updateProfile: update)
        ..add(const PersonalProfileStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.status, LoadStatus.success);

      bloc.add(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Cô Lan Mới')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitStatus, SubmitStatus.failure);

      // Clear & gửi lại đều phải bị chặn khi đang có unknown-write.
      bloc
        ..add(const PersonalProfileSubmitCleared())
        ..add(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Cô Lan Mới')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verify(() => repo.updateMyProfile(any())).called(1);
      expect(bloc.state.submitStatus, SubmitStatus.failure);

      // Sau khi tải lại thành công thì mới mở khóa.
      bloc.add(const PersonalProfileRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitStatus, SubmitStatus.idle);
      expect(bloc.state.submitFailure, isNull);
      await bloc.close();
    });
  });

  group('Failure.isUnknownWriteOutcome & SecurePendingWriteMarkerStorage', () {
    test('Phân loại thống nhất TimeoutFailure / NetworkFailure / MalformedResponseFailure', () {
      expect(const TimeoutFailure(isMutation: true).isUnknownWriteOutcome, isTrue);
      expect(const NetworkFailure().isUnknownWriteOutcome, isTrue);
      expect(const MalformedResponseFailure().isUnknownWriteOutcome, isTrue);

      expect(const ValidationFailure().isUnknownWriteOutcome, isFalse);
      expect(const ForbiddenFailure().isUnknownWriteOutcome, isFalse);
      expect(const ServerFailure(statusCode: 500).isUnknownWriteOutcome, isFalse);
      expect(const CancelledFailure().isUnknownWriteOutcome, isFalse);
    });

    test(
      'SecurePendingWriteMarkerStorage đọc/ghi/xóa an toàn và fail-closed khi hỏng JSON hoặc PlatformException',
      () async {
        final rawStorage = _MockSecureStorage();
        final store = <String, String>{};
        when(
          () => rawStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((inv) async {
          final k = inv.namedArguments[#key] as String;
          final v = inv.namedArguments[#value] as String?;
          if (v != null) store[k] = v;
        });
        when(() => rawStorage.read(key: any(named: 'key'))).thenAnswer((inv) async {
          return store[inv.namedArguments[#key] as String];
        });
        when(() => rawStorage.delete(key: any(named: 'key'))).thenAnswer((inv) async {
          store.remove(inv.namedArguments[#key] as String);
        });

        final storage = SecurePendingWriteMarkerStorage(rawStorage);
        final marker = PendingWriteMarker(
          tenantId: 't1',
          userId: 'u1',
          domain: PendingWriteDomain.teacherPickup,
          classroomId: 'c1',
          scopeKey: '2026-12-18',
          targetId: 's1',
          operationKind: 'direct',
          recordedAtEpochMs: 1700000000000,
        );

        await storage.write(marker);
        final loaded = await storage.read(tenantId: 't1', userId: 'u1', domain: PendingWriteDomain.teacherPickup);
        expect(loaded?.targetId, 's1');

        await storage.clear(tenantId: 't1', userId: 'u1', domain: PendingWriteDomain.teacherPickup);
        expect(await storage.read(tenantId: 't1', userId: 'u1', domain: PendingWriteDomain.teacherPickup), isNull);

        // Corrupt JSON -> fail-closed PENDING_MARKER_CORRUPT
        final key = InMemoryPendingWriteMarkerStorage.storageKey(
          tenantId: 't1',
          userId: 'u1',
          domain: PendingWriteDomain.teacherPickup,
        );
        store[key] = '{corrupt-json';
        await expectLater(
          () => storage.read(tenantId: 't1', userId: 'u1', domain: PendingWriteDomain.teacherPickup),
          throwsA(isA<AppException>().having((e) => e.failure.code, 'code', 'PENDING_MARKER_CORRUPT')),
        );

        // PlatformException on write & delete -> StorageFailure
        when(
          () => rawStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenThrow(PlatformException(code: 'KEYSTORE_LOCKED'));
        await expectLater(
          () => storage.write(marker),
          throwsA(isA<AppException>().having((e) => e.failure.code, 'code', 'KEYSTORE_LOCKED')),
        );
        when(() => rawStorage.delete(key: any(named: 'key'))).thenThrow(PlatformException(code: ''));
        await expectLater(
          () => storage.clear(tenantId: 't1', userId: 'u1', domain: PendingWriteDomain.teacherPickup),
          throwsA(isA<AppException>().having((e) => e.failure.code, 'code', 'PENDING_MARKER_CLEAR_FAILED')),
        );
      },
    );
  });

  group('HR RBAC & Announcement guards', () {
    test('HrHierarchyGuard chặn tự thao tác, admin và Hiệu trưởng trưởng nhưng cho phép Phó hiệu trưởng', () {
      expect(HrHierarchyGuard.payrollRoleFromPosition('chief_accountant'), 'accountant');
      expect(HrHierarchyGuard.payrollRoleFromPosition('head_chef'), 'chef');
      expect(HrHierarchyGuard.payrollRoleFromPosition('nurse'), 'guard');

      expect(HrHierarchyGuard.canHrAssignRole('admin'), isFalse);
      expect(HrHierarchyGuard.canHrAssignRole('principal', position: 'principal'), isFalse);
      expect(HrHierarchyGuard.canHrAssignRole('principal', position: 'vice_principal'), isTrue);
      expect(HrHierarchyGuard.canHrAssignEmployeePosition('admin'), isFalse);
      expect(HrHierarchyGuard.canHrAssignEmployeePosition('teacher'), isTrue);

      expect(
        HrHierarchyGuard.canHrManageAccount(
          targetId: 'u1',
          targetRole: 'hr',
          targetPosition: 'hr',
          currentUserId: 'u1',
        ),
        isFalse,
      );
      expect(
        HrHierarchyGuard.accountRestrictionReason(targetId: 'u2', targetRole: 'admin', targetPosition: 'admin'),
        isNotEmpty,
      );
      expect(
        HrHierarchyGuard.accountRestrictionReason(targetId: 'u3', targetRole: 'principal', targetPosition: 'principal'),
        isNotEmpty,
      );
      expect(
        HrHierarchyGuard.canHrManageAccount(
          targetId: 'u4',
          targetRole: 'principal',
          targetPosition: 'vice_principal',
          currentUserId: 'u1',
        ),
        isTrue,
      );

      expect(
        HrHierarchyGuard.canHrManageEmployee(position: 'teacher', payrollRole: 'teacher', linkedRole: 'admin'),
        isFalse,
      );
      expect(HrHierarchyGuard.canHrManageEmployee(position: 'principal', payrollRole: 'principal'), isFalse);
      expect(
        HrHierarchyGuard.canHrManageEmployee(
          position: 'hr',
          payrollRole: 'hr',
          linkedUserId: 'u1',
          currentUserId: 'u1',
          forResign: true,
        ),
        isFalse,
      );
      expect(
        HrHierarchyGuard.canHrManageEmployee(
          position: 'teacher',
          payrollRole: 'teacher',
          linkedRole: 'teacher',
          linkedUserId: 'u2',
          currentUserId: 'u1',
          forResign: true,
        ),
        isTrue,
      );
    });

    test('HrAnnouncementGuard chỉ cho phép general/meeting/shift ở mức normal', () {
      expect(HrAnnouncementGuard.isAllowedForHr(category: 'meeting', priority: 'normal'), isTrue);
      expect(HrAnnouncementGuard.isAllowedForHr(category: 'directive', priority: 'normal'), isFalse);
      expect(HrAnnouncementGuard.isAllowedForHr(category: 'general', priority: 'urgent'), isFalse);
      expect(HrAnnouncementGuard.requiresEventAt('shift'), isTrue);
      expect(HrAnnouncementGuard.requiresEventAt('general'), isFalse);
      expect(HrAnnouncementGuard.categoryLabel('directive'), isNotEmpty);
      expect(HrAnnouncementGuard.priorityLabel('urgent'), isNotEmpty);
    });

    test('HrAttendanceMapper đọc báo cáo chấm công ngày và đơn hiệu chỉnh chờ duyệt', () {
      final report = HrAttendanceMapper.dailyReportFromJson({
        'date': '2026-12-18',
        'rows': [
          {
            'employeeId': 'e1',
            'employeeName': 'Cô Lan',
            'employeeCode': 'NV001',
            'role': 'teacher',
            'shift': {'name': 'Ca sáng', 'startTime': '07:00', 'endTime': '17:00'},
            'record': {
              'scheduledStartTime': '07:00',
              'checkInTime': '2026-12-18T00:05:00Z',
              'status': 'present',
              'workingMinutes': 480,
              'finalized': true,
            },
            'lateMinutes': 5,
            'missing': false,
          },
        ],
      });
      expect(report.date, '2026-12-18');
      expect(report.rows, hasLength(1));
      expect(report.rows.first.shiftName, 'Ca sáng');
      expect(report.rows.first.finalized, isTrue);

      final corr = HrAttendanceMapper.pendingCorrectionFromJson({
        '_id': 'c1',
        'userId': {
          '_id': 'u1',
          'username': 'gv_lan',
          'profile': {'fullName': 'Cô Lan'},
        },
        'workDate': '2026-12-17T00:00:00Z',
        'adjustmentType': 'check_in',
        'requestedTime': '07:10',
        'reason': 'Quên thẻ',
        'status': 'PENDING',
        'version': 2,
      });
      expect(corr.id, 'c1');
      expect(corr.employeeName, 'Cô Lan');
      expect(corr.version, 2);
    });
  });
}
