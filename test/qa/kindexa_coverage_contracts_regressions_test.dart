import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/pending_write_marker_storage.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_monthly_attendance_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_attendance_mapper.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_guards.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_quick_access.dart';
import 'package:school_mobile/features/personal_profile/data/mappers/personal_profile_mapper.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart' as th;
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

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

    test('HrPayrollMonth, HrPayrollReport và HrAuditPage kiểm soát biên tháng, cảnh báo lương & phân trang', () {
      final jan = HrPayrollMonth.fromDate(DateTime.utc(2026, 1, 15));
      expect(jan.periodKey, '2026-01');
      expect(jan.displayLabel, isNotEmpty);
      expect(jan.previous(), const HrPayrollMonth(year: 2025, month: 12));
      expect(const HrPayrollMonth(year: 2026, month: 12).next(), const HrPayrollMonth(year: 2027, month: 1));
      expect(jan.next(), const HrPayrollMonth(year: 2026, month: 2));

      const lowAndUnconfirmed = HrPayrollEntry(
        id: 'p1',
        employeeId: 'e1',
        employeeCode: 'NV01',
        employeeName: 'Cô Lan',
        position: 'Giáo viên',
        payrollRole: 'teacher',
        month: 12,
        year: 2026,
        baseSalary: 900000,
        standardWorkDays: 22,
        actualWorkDays: 22,
        paidLeaveDays: 0,
        unpaidLeaveDays: 0,
        grossSalary: 900000,
        netSalary: 800000,
        insuranceDeduction: 100000,
        deductionShortfall: 50000,
        status: 'draft',
      );
      const cleanEntry = HrPayrollEntry(
        id: 'p2',
        employeeId: 'e2',
        employeeCode: 'NV02',
        employeeName: 'Cô Mai',
        position: 'Giáo viên',
        payrollRole: 'teacher',
        month: 12,
        year: 2026,
        baseSalary: 8500000,
        standardWorkDays: 22,
        actualWorkDays: 22,
        paidLeaveDays: 0,
        unpaidLeaveDays: 0,
        grossSalary: 9500000,
        netSalary: 8600000,
        insuranceDeduction: 900000,
        insuranceConfirmed: true,
        insuranceBasisNote: 'Đã đối chiếu sổ BHXH',
        status: 'confirmed',
      );
      expect(lowAndUnconfirmed.hasLowBaseSalary, isTrue);
      expect(lowAndUnconfirmed.hasDeductionShortfall, isTrue);
      expect(lowAndUnconfirmed.needsInsuranceConfirmation, isTrue);
      expect(lowAndUnconfirmed.hasAnyException, isTrue);
      expect(lowAndUnconfirmed.props, isNotEmpty);
      expect(cleanEntry.hasAnyException, isFalse);

      const payrollReport = HrPayrollReport(
        totalEmployees: 2,
        totalNet: 9400000,
        salaryReviewCount: 1,
        payrolls: [lowAndUnconfirmed, cleanEntry],
      );
      expect(payrollReport.exceptionEntries, [lowAndUnconfirmed]);
      expect(payrollReport.shortfallCount, 1);
      expect(payrollReport.unconfirmedInsuranceCount, 1);
      expect(payrollReport.props, hasLength(4));
      expect(
        const HrPayrollGenerateResult(processedCount: 10, skippedCount: 1, unlinkedCount: 0, message: 'OK').props,
        [10, 1, 0, 'OK'],
      );

      const ann = HrInternalAnnouncement(
        id: 'a1',
        category: 'meeting',
        priority: 'normal',
        title: 'Họp tổ',
        message: '14:00 tại phòng hội đồng',
      );
      const ts = HrMonthlyTimesheet(
        id: 't1',
        employeeId: 'e1',
        employeeName: 'Cô Lan',
        employeeCode: 'NV01',
        period: '2026-12',
        totalWorkdays: 22,
        status: 'published',
      );
      const staff = HrActiveStaffRef(employeeId: 'e1', employeeCode: 'NV01', fullName: 'Cô Lan', position: 'Giáo viên');
      const overview = HrInternalOverview(announcements: [ann], timesheets: [ts], activeEmployees: [staff]);
      expect(overview.props, hasLength(3));
      expect(ann.props, isNotEmpty);
      expect(ts.props, isNotEmpty);
      expect(staff.props, hasLength(5));
      expect(
        const InternalAnnouncementInput(
          category: 'general',
          priority: 'normal',
          title: 'Lịch trực',
          message: 'Tuần mới',
        ).props,
        hasLength(9),
      );
      expect(const HrAuditCategoryOption(value: 'employee', label: 'Nhân sự').props, ['employee', 'Nhân sự']);

      const auditRow = HrAuditEntry(
        id: 'au1',
        source: 'hr',
        category: 'employee',
        operation: 'reveal',
        action: 'sensitive.revealed',
        actorName: 'HR',
        actorRole: 'hr',
      );
      const page1 = HrAuditPage(total: 25, page: 1, pageSize: 10, rows: [auditRow]);
      const page3 = HrAuditPage(total: 25, page: 3, pageSize: 10, rows: [auditRow]);
      expect(auditRow.props, isNotEmpty);
      expect(page1.hasMore, isTrue);
      expect(page3.hasMore, isFalse);
      expect(page1.props, hasLength(4));
    });
  });

  group('Hợp đồng sự kiện Bếp, Kế toán & Bảo vệ cổng phân biệt đúng tham số ghi', () {
    test('ChefMenusEvent, AccountantExpensesEvent và GuardGatePickupEvent so sánh bất biến theo giá trị', () {
      expect(const ChefMenusStarted().props, isEmpty);
      expect(const ChefMenusRefreshed().props, isEmpty);
      expect(const ChefMenusClassroomSelected('c1'), const ChefMenusClassroomSelected('c1'));
      expect(const ChefMenuCreated(classroomId: 'c1', startDateKey: '2026-12-21', days: []).props, [
        'c1',
        '2026-12-21',
        const <Object>[],
        'standard',
        '',
        const <String>[],
      ]);
      expect(const ChefMenuUpdated(menuId: 'm1', days: []).props.first, 'm1');
      expect(const ChefMenuAllergiesChecked(classroomId: 'c1', days: []).props.first, 'c1');
      expect(
        const ChefMenuCloned(
          sourceMenuId: 'm1',
          targetClassroomId: 'c2',
          targetWeekNumber: 52,
          targetSchoolYear: '2026-2027',
          targetStartDateKey: '2026-12-21',
          targetEndDateKey: '2026-12-25',
        ).props,
        hasLength(6),
      );
      expect(const ChefMenuSubmitted(menuId: 'm1', note: 'Trình duyệt').props, ['m1', 'Trình duyệt']);
      expect(const ChefDishesFiltered(search: 'cháo', category: 'main').props, ['cháo', 'main']);
      expect(const ChefDishSaved(name: 'Cháo bí đỏ', category: 'main').props, hasLength(10));
      expect(const ChefDishDeleted('d1').props, ['d1']);
      expect(const ChefMenusFeedbackCleared().props, isEmpty);

      const acctMonth = AccountingMonth(year: 2026, month: 12);
      expect(const AccountantExpensesStarted(month: acctMonth).props, [acctMonth]);
      expect(const AccountantExpensesMonthChanged(acctMonth).props, [acctMonth]);
      expect(const AccountantExpensesSegmentChanged(ExpensesSegment.operating).props, [ExpensesSegment.operating]);
      expect(const AccountantSalaryRevealToggled().props, isEmpty);
      expect(const AccountantSalaryHidden().props, isEmpty);
      expect(const AccountantExpensesRefreshed().props, isEmpty);
      expect(const AccountantPayrollMarkedReviewed('pr1').props, ['pr1']);
      expect(
        const AccountantPayrollAdjusted(
          PayrollAdjustmentInput(
            payrollId: 'pr1',
            otherAllowance: 0,
            insuranceDeduction: 500000,
            advancePayment: 0,
            otherDeduction: 0,
            insuranceConfirmed: true,
            insuranceBasisNote: 'Chuẩn',
          ),
        ).props,
        hasLength(1),
      );
      expect(
        const AccountantPayrollMarkedPaid(
          PayrollPayInput(
            payrollId: 'pr1',
            paidDate: '2026-12-25',
            paymentMethod: 'bank_transfer',
            paymentReference: 'UNC-01',
          ),
        ).props,
        hasLength(1),
      );
      expect(
        const AccountantOperatingRequestCreated(
          CreateOperatingRequestInput(
            category: 'utilities',
            payee: 'EVN',
            description: 'Điện tháng 12',
            amount: 3500000,
          ),
        ).props,
        hasLength(1),
      );
      expect(
        const AccountantOperatingExpenseRecorded(
          RecordOperatingExpenseInput(requestId: 'rq1', paidAt: '2026-12-19', method: 'cash', documentNumber: 'PC-01'),
        ).props,
        hasLength(1),
      );
      expect(const AccountantExpensesPendingWriteRetried().props, isEmpty);
      expect(const AccountantExpensesRestoredMarkerReconciled().props, isEmpty);

      expect(const GuardGateStarted(dateKey: '2026-12-19').props, ['2026-12-19']);
      expect(const GuardGateRefreshed().props, isEmpty);
      expect(const GuardGateClockChecked().props, isEmpty);
      expect(const GuardGateSegmentChanged(GuardGateSegment.qrAndOtp).props, [GuardGateSegment.qrAndOtp]);
      expect(const GuardGatePendingWriteAcknowledged().props, isEmpty);
      expect(const GuardGateClassroomSelected('c1').props, ['c1']);
      expect(const GuardGateStudentSearchChanged('an', loadMore: true).props, ['an', true]);
      expect(const GuardGateArrivalRecorded(studentId: 's1', studentName: 'Bé An').props.first, 's1');
      expect(
        const GuardGatePickupConfirmed(
          expectedDateKey: '2026-12-19',
          pickupId: 'pk1',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ).props,
        hasLength(9),
      );
      expect(
        const GuardGateDirectHandoverSubmitted(
          expectedDateKey: '2026-12-19',
          studentId: 's1',
          studentName: 'Bé An',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ).props,
        hasLength(16),
      );
      expect(const GuardGateUndoHandoverSubmitted(pickupId: 'pk1', reason: 'Bấm nhầm').props, [
        null,
        'pk1',
        'Bấm nhầm',
      ]);
      expect(const GuardGateQrResolved('QR123').props, ['QR123']);
      expect(const GuardGateQrCleared().props, isEmpty);
      expect(const GuardGateOtpVerified(challengeId: 'ch1', otp: '123456').props, ['ch1', '123456']);
      expect(const GuardGateOtpReset().props, isEmpty);
      expect(const GuardGateFeedbackCleared().props, isEmpty);

      expect(const ParentHomeStarted(studentId: 's1', classroomId: 'c1').props, ['s1', 'c1']);
      expect(const ParentHomeChildChanged(studentId: 's2', classroomId: 'c1').props, ['s2', 'c1']);
      expect(const ParentHomeRefreshed().props, isEmpty);
      expect(const ParentHomeSectionRetried(ParentHomeSection.menu).props, [ParentHomeSection.menu]);

      expect(const TeacherHomeStarted('c1', fallbackStudentCount: 20, className: 'Mầm 1').props, ['c1', 20, 'Mầm 1']);
      expect(const TeacherHomeRefreshed().props, isEmpty);
      expect(const TeacherHomeCleared().props, isEmpty);
      expect(const TeacherHomeSectionRetried(TeacherHomeSection.dietaryAlerts).props, [
        TeacherHomeSection.dietaryAlerts,
      ]);

      const slice0 = th.SectionSlice<int>(status: LoadStatus.loading);
      expect(slice0.isBusy, isTrue);
      expect(slice0.hasData, isFalse);
      final slice1 = slice0.copyWith(status: LoadStatus.success, data: 5, clearFailure: true);
      expect(slice1.hasData, isTrue);
      expect(const TeacherHomeState().isBusy, isFalse);
      expect(const TeacherHomeState(operationalAlerts: th.SectionSlice(status: LoadStatus.loading)).isBusy, isTrue);

      const overview = th.ClassOverview(
        className: 'Mầm 1',
        totalStudents: 20,
        present: 16,
        late: 1,
        absent: 1,
        absentPermission: 1,
      );
      expect(overview.notRecordedCount, 1);
      expect(overview.props, hasLength(7));
      expect(
        const th.PickupOverview(
          totalStudents: 20,
          presentCount: 18,
          departedCount: 18,
          waitingCount: 0,
        ).isAllHandedOver,
        isTrue,
      );
      expect(
        const th.PickupOverview(totalStudents: 20, presentCount: 18, departedCount: 18, waitingCount: 0).props,
        hasLength(6),
      );
      expect(const th.TodayCareOverview(hasSentClassReport: true, filledCommonCount: 4).props, hasLength(5));
      expect(
        const th.PendingLeaveItem(
          id: 'l1',
          studentName: 'Bé An',
          classroomId: 'c1',
          startDate: '2026-12-19',
          endDate: '2026-12-19',
          reason: 'Nghỉ ốm',
        ).props,
        hasLength(6),
      );
      const alert = th.StudentDietaryAlert(studentId: 's1', studentName: 'Bé An', allergens: ['Tôm']);
      expect(alert.props, hasLength(4));
      expect(const th.DietaryAlertsOverview(classroomName: 'Mầm 1', count: 1, alerts: [alert]).props, hasLength(4));
      expect(const th.OperationalAlert(key: 'k1', title: 'Nhắc', message: 'Điểm danh').props, hasLength(6));
    });

    testWidgets('ParentHomeQuickAccess hiển thị đủ 6 lối tắt không trùng tab đáy và điều hướng đúng đường dẫn', (
      tester,
    ) async {
      final visited = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(child: ParentHomeQuickAccess(onNavigate: visited.add)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in ['Điểm danh', 'Thực đơn', 'Học phí', 'Y tế & Cân đo', 'Xin nghỉ', 'Góp ý trường']) {
        await tester.tap(find.text(label));
        await tester.pump();
      }
      expect(visited, [
        '/parent/attendance',
        '/parent/menu',
        '/parent/tuition',
        '/parent/health',
        '/parent/leave-requests',
        '/parent/feedback',
      ]);
    });
  });
}
