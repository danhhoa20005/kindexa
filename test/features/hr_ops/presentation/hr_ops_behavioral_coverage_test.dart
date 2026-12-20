import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/hr_ops/data/repositories/hr_ops_repository_impl.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_drilldown_repository.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_ops_repository.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_directory_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_quick_action_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/pages/hr_attendance_biometrics_page.dart';
import 'package:school_mobile/features/hr_ops/presentation/pages/hr_payroll_comms_page.dart';
import 'package:school_mobile/features/hr_ops/presentation/pages/hr_staffing_page.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_accounts_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_classroom_assign_sheets.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_employee_form_sheet.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_employee_history_sheet.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_payroll_detail_sheet.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_shift_replacement_sheets.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockHrOpsRepository extends Mock implements HrOpsRepository {}

class _MockHrDrilldownRepository extends Mock implements HrDrilldownRepository {}

class _MockStaffingBloc extends MockBloc<HrStaffingEvent, HrStaffingState> implements HrStaffingBloc {}

class _MockDirectoryBloc extends MockBloc<HrDirectoryEvent, HrDirectoryState> implements HrDirectoryBloc {}

class _MockPayrollCommsBloc extends MockBloc<HrPayrollCommsEvent, HrPayrollCommsState> implements HrPayrollCommsBloc {}

class _MockAttendanceBloc extends MockBloc<HrAttendanceEvent, HrAttendanceState> implements HrAttendanceBloc {}

Widget _wrapApp(
  Widget child, {
  Locale locale = const Locale('vi'),
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, brightness),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    builder: (context, home) {
      final mq = MediaQuery.of(context);
      return MediaQuery(
        data: mq.copyWith(textScaler: TextScaler.linear(textScale)),
        child: home ?? const SizedBox.shrink(),
      );
    },
    home: child,
  );
}

const _teacherEmp = HrEmployee(
  id: 'emp-gv1',
  employeeCode: 'GV01',
  fullName: 'Cô Nguyễn Mai',
  position: 'teacher',
  payrollRole: 'teacher',
  status: 'active',
  departmentId: 'dept-1',
  departmentName: 'Tổ Mẫu Giáo',
  phone: '0901234567',
  email: 'mai@hoanang.vn',
);

const _chefEmp = HrEmployee(
  id: 'emp-bep1',
  employeeCode: 'BP01',
  fullName: 'Cô Trần Bếp',
  position: 'chef',
  payrollRole: 'chef',
  status: 'active',
  departmentId: 'dept-2',
  departmentName: 'Tổ Bán Trú',
);

const _teacherAccount = InternalAccount(
  id: 'acc-gv1',
  username: 'gv_mai',
  role: 'teacher',
  position: 'teacher',
  fullName: 'Cô Nguyễn Mai',
  phone: '0901234567',
  email: 'mai@hoanang.vn',
  status: 'active',
  employeeCode: 'GV01',
);

const _principalAccount = InternalAccount(
  id: 'acc-ht',
  username: 'hieu_truong',
  role: 'principal',
  position: 'principal',
  fullName: 'Cô Hiệu Trưởng',
  status: 'active',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const EmployeeDraftInput(fullName: 'Fallback', position: 'teacher'));
    registerFallbackValue(
      const InternalAccountCreateInput(
        username: 'fallback_user',
        password: 'Password123',
        fullName: 'Fallback',
        role: 'teacher',
        position: 'teacher',
      ),
    );
    registerFallbackValue(const InternalAccountUpdateInput(fullName: 'Fallback'));
    registerFallbackValue(
      const InternalAnnouncementInput(category: 'general', priority: 'normal', title: 'Fallback', message: 'Fallback'),
    );
    registerFallbackValue(const HrStaffingStarted());
    registerFallbackValue(const HrStaffingRefreshed());
    registerFallbackValue(const HrStaffingSegmentChanged(HrStaffingSegment.classrooms));
    registerFallbackValue(const HrShiftCancelled('sh-1'));
    registerFallbackValue(const HrReplacementCancelled('rep-1'));
    registerFallbackValue(const HrStudentSearchChanged(''));
    registerFallbackValue(const HrStudentTransferHistoryRequested('st-1'));
    registerFallbackValue(const HrStudentTransferred(studentId: 'st-1', toClassroomId: 'cls-2', reason: 'Fallback'));
    registerFallbackValue(const HrStaffingFeedbackCleared());
    registerFallbackValue(const HrAccountsSyncRequested());
    registerFallbackValue(const HrAccountDeactivated(account: _teacherAccount));
    registerFallbackValue(const HrDirectorySearchChanged(''));
    registerFallbackValue(const HrAttendanceStarted());
    registerFallbackValue(const HrAttendanceRefreshed());
    registerFallbackValue(const HrAttendanceSegmentChanged(HrAttendanceSegment.daily));
    registerFallbackValue(const HrDeviceMappingsRequested('dev-1'));
    registerFallbackValue(
      const HrDeviceMappingSaved(
        deviceId: 'dev-1',
        externalPersonId: '101',
        subjectType: 'EMPLOYEE',
        subjectId: 'emp-gv1',
      ),
    );
    registerFallbackValue(const HrDeviceMappingDeleted(deviceId: 'dev-1', mappingId: 'map-1'));
    registerFallbackValue(const HrPayrollCommsStarted());
    registerFallbackValue(const HrPayrollCommsRefreshed());
    registerFallbackValue(const HrPayrollCommsSegmentChanged(HrPayrollCommsSegment.payroll));
  });

  group('HrOpsRepositoryImpl — Failure, Malformed, 403 & Timeout Branches', () {
    late _MockApiClient client;
    late HrOpsRepositoryImpl repo;

    setUp(() {
      client = _MockApiClient();
      repo = HrOpsRepositoryImpl(client);
    });

    test('trả MalformedResponseFailure khi payload sai cấu trúc thay vì danh sách rỗng giả', () async {
      when(
        () => client.get(
          ApiEndpoints.hrStaffing,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => 'not-a-json-object');

      when(
        () => client.get(
          ApiEndpoints.timekeepingDaily,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': 'invalid-daily-map'});

      when(
        () => client.get(
          ApiEndpoints.hrPayroll,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': 42});

      when(
        () => client.get(
          ApiEndpoints.hrEmployees,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': 'not-a-list'});

      final staffingRes = await repo.getStaffing(date: '2026-12-09');
      final dailyRes = await repo.getDailyTimekeeping('2026-12-09');
      final payrollRes = await repo.getPayroll(month: 12, year: 2026);
      final employeesRes = await repo.getEmployees();

      expect(staffingRes.failureOrNull, isA<MalformedResponseFailure>());
      expect(dailyRes.failureOrNull, isA<MalformedResponseFailure>());
      expect(payrollRes.failureOrNull, isA<MalformedResponseFailure>());
      expect(employeesRes.failureOrNull, isA<MalformedResponseFailure>());
    });

    test(
      'chặn updateEmployee & updateInternalAccountRole trái phân cấp ở client và giữ nguyên 403/Timeout từ API',
      () async {
        final forbiddenEmp = await repo.updateEmployee(
          'emp-gv1',
          const EmployeeDraftInput(fullName: 'Thăng lên HT', position: 'principal'),
        );
        expect(forbiddenEmp.failureOrNull, isA<ForbiddenFailure>());

        final forbiddenRole = await repo.updateInternalAccountRole('acc-gv1', role: 'admin', position: 'admin');
        expect(forbiddenRole.failureOrNull, isA<ForbiddenFailure>());
        verifyNever(() => client.put(any(), body: any(named: 'body')));
        verifyNever(() => client.patch(any(), body: any(named: 'body')));

        when(
          () => client.post(
            ApiEndpoints.studentTransfer('st-1'),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenThrow(const AppException(TimeoutFailure(isMutation: true, message: 'Timeout chuyển lớp')));

        final transferTimeout = await repo.transferStudent(
          'st-1',
          toClassroomId: 'cls-2',
          reason: 'Chuyển lớp do quá tải',
          idempotencyKey: 'short-key',
        );
        expect(transferTimeout.failureOrNull, isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue));

        final capturedHeaders =
            verify(
                  () => client.post(
                    ApiEndpoints.studentTransfer('st-1'),
                    headers: captureAny(named: 'headers'),
                    body: any(named: 'body'),
                  ),
                ).captured.single
                as Map<String, String>;
        expect(capturedHeaders['Idempotency-Key']!.length, greaterThanOrEqualTo(16));

        when(() => client.post(ApiEndpoints.devicePersonMappings('dev-1'), body: any(named: 'body')))
            .thenThrow(const AppException(ValidationFailure(message: 'ID khuôn mặt đã gán cho nhân sự khác')));

        final mappingErr = await repo.upsertDevicePersonMapping(
          'dev-1',
          externalPersonId: '101',
          subjectType: 'EMPLOYEE',
          subjectId: 'emp-gv1',
        );
        expect(mappingErr.failureOrNull, isA<ValidationFailure>());

        when(() => client.post(ApiEndpoints.hrPayrollGenerate, body: any(named: 'body')))
            .thenThrow(const AppException(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));

        final payrollForbidden = await repo.generateDraftPayroll(month: 12, year: 2026);
        expect(
          payrollForbidden.failureOrNull,
          isA<ForbiddenFailure>().having((f) => f.isModuleDisabled, 'isModuleDisabled', isTrue),
        );
      },
    );

    test(
      'thực thi đầy đủ các endpoint đọc/ghi còn lại của HrStaffingRemote, HrAttendanceRemote & HrPayrollCommsRemote',
      () async {
        when(() => client.get(ApiEndpoints.classrooms, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': [
              {'_id': 'cls-1', 'name': 'Lớp Mầm 1', 'schoolYear': '2026-2027', 'currentStudents': 18, 'maxSize': 25},
            ],
          },
        );
        when(() => client.get(ApiEndpoints.classroomTeacherCandidates, cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => {
                'data': [
                  {
                    '_id': 'u-gv1',
                    'username': 'gv_mai',
                    'employeeCode': 'GV01',
                    'profile': {'fullName': 'Cô Mai'},
                  },
                ],
              },
            );
        when(() => client.put(ApiEndpoints.classroomHomeroomTeacher('cls-1'), body: any(named: 'body')))
            .thenAnswer((_) async => {'success': true});
        when(() => client.put(ApiEndpoints.hrStaffingClassroom('cls-1'), body: any(named: 'body')))
            .thenAnswer((_) async => {'success': true});
        when(() => client.post(ApiEndpoints.hrStaffingShifts, body: any(named: 'body')))
            .thenAnswer((_) async => {'success': true});
        when(() => client.delete(ApiEndpoints.hrStaffingShift('sh-1'))).thenAnswer((_) async => {'success': true});
        when(() => client.post(ApiEndpoints.hrStaffingReplacements, body: any(named: 'body')))
            .thenAnswer((_) async => {'success': true});
        when(() => client.delete(ApiEndpoints.hrStaffingReplacement('rep-1')))
            .thenAnswer((_) async => {'success': true});
        when(
          () => client.get(
            ApiEndpoints.students,
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => {
            'data': [
              {'_id': 'st-1', 'studentCode': 'HS01', 'fullName': 'Bé An', 'classroomId': 'cls-1', 'className': 'Mầm 1'},
            ],
          },
        );
        when(() => client.get(ApiEndpoints.studentTransferHistory('st-1'), cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => {
                'data': [
                  {
                    '_id': 'tr-1',
                    'fromClassName': 'Mầm 1',
                    'toClassName': 'Mầm 2',
                    'reason': 'Điều chỉnh sĩ số',
                    'transferredByName': 'HR',
                  },
                ],
              },
            );
        when(
          () => client.get(
            ApiEndpoints.timekeepingLiveEvents,
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => {'data': <Object?>[]});
        when(
          () => client.get(
            ApiEndpoints.biometricOverview,
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => {
            'data': {
              'kpi': {'totalDevices': 2, 'withBiometricFaceCount': 10},
            },
          },
        );
        when(() => client.get(ApiEndpoints.timekeepingDevices, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': [
              {'_id': 'dev-1', 'deviceCode': 'ZK01', 'name': 'Máy Cổng Chính', 'status': 'online'},
            ],
          },
        );
        when(() => client.get(ApiEndpoints.timekeepingDevicesUnmapped, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => {'data': <Object?>[]});
        when(() => client.get(ApiEndpoints.devicePersonMappings('dev-1'), cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => {
                'data': [
                  {'_id': 'map-1', 'externalPersonId': '101', 'subjectType': 'EMPLOYEE', 'subjectId': 'emp-gv1'},
                ],
              },
            );
        when(() => client.delete(ApiEndpoints.devicePersonMapping('dev-1', 'map-1')))
            .thenAnswer((_) async => {'success': true});
        when(() => client.post(ApiEndpoints.hrInternalTimesheets, body: any(named: 'body')))
            .thenAnswer((_) async => {'message': 'Đã phát hành bảng công'});
        when(() => client.get(ApiEndpoints.hrAuditOptions, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': {
              'categories': [
                {'value': 'leave', 'label': 'Nghỉ phép'},
              ],
            },
          },
        );

        expect((await repo.getClassrooms()).valueOrNull?.single.name, 'Lớp Mầm 1');
        expect((await repo.getTeacherCandidates()).valueOrNull?.single.fullName, 'Cô Mai');
        expect((await repo.assignHomeroomTeacher('cls-1', teacherId: 'u-gv1')).isSuccess, isTrue);
        expect((await repo.assignClassroomStaff('cls-1', homeroomTeacherId: 'u-gv1')).isSuccess, isTrue);
        expect(
          (await repo.createShift(
            employeeId: 'emp-bep1',
            name: 'Ca sáng',
            startTime: '06:30',
            endTime: '14:30',
            weekdays: const [1, 2, 3, 4, 5],
            validFrom: '2026-12-01',
            validUntil: '2026-12-31',
          )).isSuccess,
          isTrue,
        );
        expect((await repo.cancelShift('sh-1')).isSuccess, isTrue);
        expect(
          (await repo.createReplacement(
            date: '2026-12-09',
            kind: 'classroom',
            absentEmployeeId: 'emp-gv1',
            replacementEmployeeId: 'emp-gv2',
            classroomId: 'cls-1',
            note: 'Dạy thay sáng',
          )).isSuccess,
          isTrue,
        );
        expect((await repo.cancelReplacement('rep-1')).isSuccess, isTrue);
        expect((await repo.searchStudents(search: 'An')).valueOrNull?.single.fullName, 'Bé An');
        expect((await repo.getStudentTransferHistory('st-1')).valueOrNull?.single.toClassName, 'Mầm 2');
        expect((await repo.getLiveScanEvents()).isSuccess, isTrue);
        expect((await repo.getBiometricOverview()).valueOrNull?.totalDevices, 2);
        expect((await repo.getBiometricDevices()).valueOrNull?.single.name, 'Máy Cổng Chính');
        expect((await repo.getUnmappedEvents()).isSuccess, isTrue);
        expect((await repo.getDevicePersonMappings('dev-1')).valueOrNull?.single.externalPersonId, '101');
        expect((await repo.deleteDevicePersonMapping('dev-1', 'map-1')).isSuccess, isTrue);
        expect(
          (await repo.publishMonthlyTimesheet(employeeId: 'emp-gv1', period: '2026-11')).valueOrNull,
          'Đã phát hành bảng công',
        );
        expect((await repo.getAuditOptions()).valueOrNull?.single.value, 'leave');
      },
    );
  });

  group('HrStaffingBloc — State Transitions, Failure Branches & Droppable Guard', () {
    late _MockHrOpsRepository repo;

    void stubStaffingLoads() {
      when(
        () => repo.getStaffing(
          date: any(named: 'date'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          StaffingOverview(
            date: '2026-12-09',
            totalClassrooms: 2,
            missingTeacherTotal: 0,
            uncoveredShifts: 0,
            activeReplacements: 0,
          ),
        ),
      );
      when(() => repo.getClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([
          ClassroomOption(id: 'cls-1', name: 'Mầm 1', schoolYear: '2026-2027'),
          ClassroomOption(id: 'cls-2', name: 'Mầm 2', schoolYear: '2026-2027'),
        ]),
      );
      when(() => repo.getTeacherCandidates(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([TeacherCandidate(userId: 'u-1', username: 'gv1', fullName: 'Cô Mai')]),
      );
      when(
        () => repo.getEmployees(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_teacherEmp, _chefEmp]));
      when(
        () => repo.searchStudents(
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          HrStudentItem(
            id: 'st-1',
            studentCode: 'HS01',
            fullName: 'Bé Bình',
            status: 'active',
            classroomId: 'cls-1',
            className: 'Mầm 1',
          ),
        ]),
      );
    }

    setUp(() {
      repo = _MockHrOpsRepository();
      stubStaffingLoads();
    });

    blocTest<HrStaffingBloc, HrStaffingState>(
      'chuyển sang failure khi cả getStaffing & getClassrooms lỗi mạng, sau đó retry thành công kèm partialFailure',
      build: () {
        var firstAttempt = true;
        when(
          () => repo.getStaffing(
            date: any(named: 'date'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          if (firstAttempt) {
            return const Result.failure(NetworkFailure(message: 'Mất mạng'));
          }
          return const Result.success(
            StaffingOverview(
              date: '2026-12-09',
              totalClassrooms: 1,
              missingTeacherTotal: 0,
              uncoveredShifts: 0,
              activeReplacements: 0,
            ),
          );
        });
        when(() => repo.getClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          if (firstAttempt) {
            firstAttempt = false;
            return const Result.failure(NetworkFailure(message: 'Mất mạng'));
          }
          return const Result.success([ClassroomOption(id: 'cls-1', name: 'Mầm 1', schoolYear: '2026-2027')]);
        });
        when(() => repo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure(message: 'Không đọc được ứng viên')));
        return HrStaffingBloc(repo, initialDate: DateTime(2026, 12, 9));
      },
      act: (bloc) async {
        bloc.add(const HrStaffingStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrStaffingRefreshed());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrStaffingSegmentChanged(HrStaffingSegment.transfers));
      },
      verify: (bloc) {
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.partialFailure, isA<ForbiddenFailure>());
        expect(bloc.state.segment, HrStaffingSegment.transfers);
      },
    );

    blocTest<HrStaffingBloc, HrStaffingState>(
      'thực thi chuỗi mutation phân công lớp, ca trực, dạy thay, tìm kiếm & lịch sử chuyển lớp',
      setUp: () {
        when(() => repo.assignHomeroomTeacher('cls-1', teacherId: null))
            .thenAnswer((_) async => const Result.success(null));
        when(
          () => repo.assignClassroomStaff(
            'cls-1',
            homeroomTeacherId: 'u-1',
            supportTeacherIds: const ['u-2'],
            requiredTeachers: 2,
            teachingWeekdays: const [1, 2, 3, 4, 5],
          ),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repo.createShift(
            employeeId: 'emp-bep1',
            name: 'Ca sáng',
            startTime: '06:30',
            endTime: '14:30',
            weekdays: const [1, 2, 3, 4, 5],
            validFrom: '2026-12-01',
            validUntil: '2026-12-31',
          ),
        ).thenAnswer((_) async => const Result.success(null));
        when(() => repo.cancelShift('sh-1'))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true, message: 'Timeout hủy ca')));
        when(
          () => repo.createReplacement(
            date: '2026-12-09',
            kind: 'classroom',
            absentEmployeeId: 'emp-gv1',
            replacementEmployeeId: 'emp-bep1',
            classroomId: 'cls-1',
            shiftId: null,
            note: 'Hỗ trợ',
          ),
        ).thenAnswer((_) async => const Result.success(null));
        when(() => repo.cancelReplacement('rep-1')).thenAnswer((_) async => const Result.success(null));
        when(() => repo.getStudentTransferHistory('st-empty', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getStudentTransferHistory('st-err', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tải lịch sử')));
      },
      build: () => HrStaffingBloc(repo, initialDate: DateTime(2026, 12, 9)),
      act: (bloc) async {
        bloc.add(const HrHomeroomAssigned(classroomId: 'cls-1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const HrClassroomStaffAssigned(
            classroomId: 'cls-1',
            homeroomTeacherId: 'u-1',
            supportTeacherIds: ['u-2'],
            requiredTeachers: 2,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const HrShiftCreated(
            employeeId: 'emp-bep1',
            name: 'Ca sáng',
            startTime: '06:30',
            endTime: '14:30',
            weekdays: [1, 2, 3, 4, 5],
            validFrom: '2026-12-01',
            validUntil: '2026-12-31',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrShiftCancelled('sh-1'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<TimeoutFailure>());
        bloc.add(const HrStaffingFeedbackCleared());
        bloc.add(
          const HrReplacementCreated(
            date: '2026-12-09',
            kind: 'classroom',
            absentEmployeeId: 'emp-gv1',
            replacementEmployeeId: 'emp-bep1',
            classroomId: 'cls-1',
            note: 'Hỗ trợ',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrReplacementCancelled('rep-1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrStudentSearchChanged('Bình'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrStudentTransferHistoryRequested('st-empty'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.transferHistoryStatus, LoadStatus.empty);
        bloc.add(const HrStudentTransferHistoryRequested('st-err'));
      },
      verify: (bloc) {
        expect(bloc.state.transferHistoryStatus, LoadStatus.failure);
        expect(bloc.state.actionFailure, isA<NetworkFailure>());
      },
    );

    test('droppable() chặn chạm đúp HrStudentTransferred khi giao dịch đầu đang thực thi', () async {
      final completer = Completer<Result<void>>();
      when(
        () => repo.transferStudent(
          'st-1',
          toClassroomId: 'cls-2',
          reason: 'Chuyển lớp',
          effectiveDate: any(named: 'effectiveDate'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) => completer.future);

      final bloc = HrStaffingBloc(repo, initialDate: DateTime(2026, 12, 9));
      addTearDown(bloc.close);

      const ev = HrStudentTransferred(
        studentId: 'st-1',
        toClassroomId: 'cls-2',
        reason: 'Chuyển lớp',
        idempotencyKey: 'idem-transfer-key-123456',
      );
      bloc.add(ev);
      bloc.add(ev);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.submitStatus, SubmitStatus.submitting);
      verify(
        () => repo.transferStudent(
          'st-1',
          toClassroomId: 'cls-2',
          reason: 'Chuyển lớp',
          effectiveDate: null,
          idempotencyKey: 'idem-transfer-key-123456',
        ),
      ).called(1);

      completer.complete(const Result.success(null));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.submitStatus, SubmitStatus.success);
    });
  });

  group('HrDirectoryBloc — Filters, Account Mutations, History & Droppable Sync Guard', () {
    late _MockHrOpsRepository repo;

    setUp(() {
      repo = _MockHrOpsRepository();
      when(
        () => repo.getEmployees(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_teacherEmp, _chefEmp]));
      when(() => repo.getDepartments(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([HrDepartment(id: 'dept-1', code: 'MG', name: 'Tổ Mẫu Giáo')]));
      when(() => repo.getInternalAccounts(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([_teacherAccount, _principalAccount]));
    });

    blocTest<HrDirectoryBloc, HrDirectoryState>(
      'xử lý lỗi tải toàn phần, lọc phòng ban/trạng thái/tìm kiếm, resetFilters và lịch sử hồ sơ',
      build: () {
        var failFirst = true;
        when(() => repo.getEmployees(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          if (failFirst) return const Result.failure(NetworkFailure(message: 'Mất mạng'));
          return const Result.success([_teacherEmp, _chefEmp]);
        });
        when(() => repo.getInternalAccounts(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          if (failFirst) {
            failFirst = false;
            return const Result.failure(NetworkFailure(message: 'Mất mạng'));
          }
          return const Result.success([_teacherAccount, _principalAccount]);
        });
        when(() => repo.getEmployeeHistory('emp-gv1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => Result.success([
            EmployeeHistoryEntry(
              id: 'h-1',
              action: 'updated',
              actorUsername: 'hr_admin',
              reason: 'Điều chỉnh phụ cấp',
              changedFields: const ['positionAllowance'],
              occurredAt: DateTime(2026, 12, 1),
            ),
          ]),
        );
        return HrDirectoryBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const HrDirectoryStarted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.status, LoadStatus.failure);

        bloc.add(const HrDirectoryRefreshed());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.status, LoadStatus.success);

        bloc.add(const HrDirectoryDepartmentFilterChanged('dept-1'));
        bloc.add(const HrDirectoryStatusFilterChanged('active'));
        bloc.add(const HrDirectorySearchChanged('Mai'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.filteredEmployees.single.id, 'emp-gv1');

        bloc.add(const HrDirectorySearchChanged('', resetFilters: true));
        bloc.add(const HrDirectorySegmentChanged(HrDirectorySegment.accounts));
        bloc.add(const HrEmployeeHistoryRequested('emp-gv1'));
      },
      verify: (bloc) {
        expect(bloc.state.segment, HrDirectorySegment.accounts);
        expect(bloc.state.departmentFilter, isNull);
        expect(bloc.state.historyStatus, LoadStatus.success);
        expect(bloc.state.historyEntries.single.action, 'updated');
      },
    );

    blocTest<HrDirectoryBloc, HrDirectoryState>(
      'thực thi tạo/sửa hồ sơ, tạo/sửa/đổi vai trò/vô hiệu hóa tài khoản và chặn phân cấp bất hợp lệ',
      setUp: () {
        when(() => repo.createEmployee(any())).thenAnswer((_) async => const Result.success(_teacherEmp));
        when(() => repo.updateEmployee('emp-gv1', any()))
            .thenAnswer((_) async => const Result.failure(ValidationFailure(message: 'Trùng mã nhân viên')));
        when(() => repo.createInternalAccount(any())).thenAnswer((_) async => const Result.success(_teacherAccount));
        when(() => repo.updateInternalAccount('acc-gv1', any()))
            .thenAnswer((_) async => const Result.success(_teacherAccount));
        when(
          () =>
              repo.updateInternalAccountRole('acc-gv1', role: 'hr', position: 'hr', releaseClassroomAssignments: true),
        ).thenAnswer((_) async => const Result.success(_teacherAccount));
        when(() => repo.deactivateInternalAccount('acc-gv1'))
            .thenAnswer((_) async => const Result.success(_teacherAccount));
      },
      build: () => HrDirectoryBloc(repo),
      act: (bloc) async {
        // Chặn tạo hồ sơ Hiệu trưởng
        bloc.add(
          const HrEmployeeSaved(
            input: EmployeeDraftInput(fullName: 'HT Mới', position: 'principal'),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<ForbiddenFailure>());

        // Tạo hồ sơ giáo viên hợp lệ & cập nhật bị lỗi 422
        bloc.add(
          const HrEmployeeSaved(
            input: EmployeeDraftInput(fullName: 'Cô Mai', position: 'teacher'),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const HrEmployeeSaved(
            employeeId: 'emp-gv1',
            existingTarget: _teacherEmp,
            input: EmployeeDraftInput(fullName: 'Cô Mai', position: 'teacher'),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<ValidationFailure>());

        // Chặn tạo tài khoản Admin, cho phép tạo GV, sửa, đổi vai trò sang HR, vô hiệu hóa
        bloc.add(
          const HrAccountCreated(
            InternalAccountCreateInput(
              username: 'adm1',
              password: 'Password123',
              fullName: 'Admin',
              role: 'admin',
              position: 'admin',
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<ForbiddenFailure>());

        // Chặn sửa & đổi vai trò tài khoản Hiệu trưởng
        bloc.add(
          const HrAccountUpdated(
            account: _principalAccount,
            input: InternalAccountUpdateInput(fullName: 'HT'),
            currentUserId: 'u-hr',
          ),
        );
        bloc.add(
          const HrAccountRoleChanged(
            account: _teacherAccount,
            role: 'principal',
            position: 'principal',
            currentUserId: 'u-hr',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<ForbiddenFailure>());

        bloc.add(
          const HrAccountCreated(
            InternalAccountCreateInput(
              username: 'gv_mai',
              password: 'Password123',
              fullName: 'Cô Mai',
              role: 'teacher',
              position: 'teacher',
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const HrAccountUpdated(
            account: _teacherAccount,
            input: InternalAccountUpdateInput(fullName: 'Cô Nguyễn Mai'),
            currentUserId: 'u-hr',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const HrAccountRoleChanged(
            account: _teacherAccount,
            role: 'hr',
            position: 'hr',
            releaseClassroomAssignments: true,
            currentUserId: 'u-hr',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrAccountDeactivated(account: _teacherAccount, currentUserId: 'u-hr'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrDirectoryFeedbackCleared());
      },
      verify: (bloc) {
        verify(() => repo.createEmployee(any())).called(1);
        verify(() => repo.createInternalAccount(any())).called(1);
        verify(() => repo.updateInternalAccount('acc-gv1', any())).called(1);
        verify(
          () =>
              repo.updateInternalAccountRole('acc-gv1', role: 'hr', position: 'hr', releaseClassroomAssignments: true),
        ).called(1);
        verify(() => repo.deactivateInternalAccount('acc-gv1')).called(1);
        expect(bloc.state.submitStatus, SubmitStatus.idle);
      },
    );

    test('droppable() chặn chạm đúp HrAccountsSyncRequested khi đang đồng bộ', () async {
      final completer = Completer<Result<StaffAccountSyncResult>>();
      when(() => repo.syncStaffAccounts()).thenAnswer((_) => completer.future);

      final bloc = HrDirectoryBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const HrAccountsSyncRequested());
      bloc.add(const HrAccountsSyncRequested());
      await Future<void>.delayed(Duration.zero);

      verify(() => repo.syncStaffAccounts()).called(1);
      completer.complete(
        const Result.success(StaffAccountSyncResult(createdCount: 2, existingCount: 5, message: 'Đồng bộ xong')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.submitStatus, SubmitStatus.success);
    });
  });

  group('HrPayrollCommsBloc & HrAttendanceBloc & HrQuickActionBloc — Workflows & Guards', () {
    late _MockHrOpsRepository repo;
    late _MockHrDrilldownRepository drillRepo;

    setUp(() {
      repo = _MockHrOpsRepository();
      drillRepo = _MockHrDrilldownRepository();
    });

    blocTest<HrPayrollCommsBloc, HrPayrollCommsState>(
      'quản lý kỳ lương, tạo bảng lương nháp, phát hành bảng công, chặn thông báo khẩn và phân trang audit',
      setUp: () {
        when(
          () => repo.getPayroll(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(HrPayrollReport(totalEmployees: 3, totalNet: 27000000)));
        when(
          () => repo.getMonthlyTimesheetReport(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            HrMonthlyTimesheetSummaryReport(month: 12, year: 2026, totalEmployees: 3, activeWorkers: 3, totalCong: 72),
          ),
        );
        when(() => repo.getInternalOverview(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(HrInternalOverview()));
        when(
          () => repo.getAuditOptions(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([HrAuditCategoryOption(value: 'payroll', label: 'Bảng lương')]));
        when(
          () => repo.getAuditLogs(
            category: any(named: 'category'),
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            HrAuditPage(
              total: 3,
              page: 1,
              pageSize: 2,
              rows: [
                HrAuditEntry(
                  id: 'a-1',
                  source: 'hr',
                  category: 'payroll',
                  operation: 'create',
                  action: 'DRAFT_GENERATED',
                  actorName: 'HR',
                  actorRole: 'hr',
                ),
                HrAuditEntry(
                  id: 'a-2',
                  source: 'hr',
                  category: 'payroll',
                  operation: 'publish',
                  action: 'TIMESHEET_PUBLISHED',
                  actorName: 'HR',
                  actorRole: 'hr',
                ),
              ],
            ),
          ),
        );
        when(
          () => repo.getAuditLogs(
            category: any(named: 'category'),
            page: 2,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            HrAuditPage(
              total: 3,
              page: 2,
              pageSize: 2,
              rows: [
                HrAuditEntry(
                  id: 'a-2',
                  source: 'hr',
                  category: 'payroll',
                  operation: 'publish',
                  action: 'TIMESHEET_PUBLISHED',
                  actorName: 'HR',
                  actorRole: 'hr',
                ),
                HrAuditEntry(
                  id: 'a-3',
                  source: 'hr',
                  category: 'payroll',
                  operation: 'send',
                  action: 'NOTICE_SENT',
                  actorName: 'HR',
                  actorRole: 'hr',
                ),
              ],
            ),
          ),
        );
        when(() => repo.generateDraftPayroll(month: 11, year: 2026)).thenAnswer(
          (_) async => const Result.success(
            HrPayrollGenerateResult(
              processedCount: 3,
              skippedCount: 0,
              unlinkedCount: 0,
              message: 'Đã tạo lương nháp T11',
            ),
          ),
        );
        when(() => repo.publishMonthlyTimesheet(employeeId: 'emp-gv1', period: '2026-11'))
            .thenAnswer((_) async => const Result.success('Đã phát hành bảng công 2026-11'));
        when(() => repo.sendInternalAnnouncement(any()))
            .thenAnswer((_) async => const Result.success('Đã gửi thông báo nội bộ'));
      },
      build: () => HrPayrollCommsBloc(repo, initialMonth: const HrPayrollMonth(year: 2026, month: 12)),
      act: (bloc) async {
        bloc.add(const HrPayrollCommsStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrPayrollSalaryRevealToggled());
        bloc.add(const HrPayrollSalaryRevealHidden());
        bloc.add(const HrPayrollCommsSegmentChanged(HrPayrollCommsSegment.internal));
        bloc.add(const HrPayrollMonthChanged(HrPayrollMonth(year: 2026, month: 11)));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrDraftPayrollGenerated());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrMonthlyTimesheetPublished(employeeId: 'emp-gv1', period: '2026-11'));
        await Future<void>.delayed(Duration.zero);

        // Chặn thông báo urgent
        bloc.add(
          const HrInternalAnnouncementSent(
            InternalAnnouncementInput(
              category: 'general',
              priority: 'urgent',
              title: 'Khẩn',
              message: 'Không hợp lệ cho HR',
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<ForbiddenFailure>());

        // Gửi thông báo hợp lệ
        bloc.add(
          const HrInternalAnnouncementSent(
            InternalAnnouncementInput(
              category: 'general',
              priority: 'normal',
              title: 'Lịch trực tuần',
              message: 'Nhắc lịch trực đầu tuần',
              roles: ['teacher'],
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        // Đổi danh mục kiểm toán và tải thêm trang 2 (khử trùng lặp a-2)
        bloc.add(const HrAuditCategoryChanged('payroll'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrAuditLoadMoreRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrPayrollCommsFeedbackCleared());
      },
      verify: (bloc) {
        expect(bloc.state.month, const HrPayrollMonth(year: 2026, month: 11));
        expect(bloc.state.salaryRevealed, isFalse);
        expect(bloc.state.auditRows.map((e) => e.id).toList(), ['a-1', 'a-2', 'a-3']);
      },
    );

    blocTest<HrAttendanceBloc, HrAttendanceState>(
      'quản lý chấm công, đổi năm xóa đơn phép cũ, tải/lưu/xóa ánh xạ máy chấm công và xử lý lỗi',
      setUp: () {
        when(() => repo.getDailyTimekeeping(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(DailyTimekeepingReport(date: '2026-12-09')));
        when(() => repo.getPendingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getLiveScanEvents(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getLeaveOverview(
            year: any(named: 'year'),
            date: any(named: 'date'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async =>
              const Result.success(LeaveOverviewReport(year: 2026, date: '2026-12-09', missingTeacherTotal: 0)),
        );
        when(
          () => repo.getLeaveRequests(
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(() => repo.getBiometricOverview(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            BiometricOverview(
              schoolName: 'Trường Mầm Non Hoa Nắng',
              totalDevices: 1,
              totalSlotCapacity: 100,
              activeWithCodeCount: 10,
              activeStaffCount: 10,
              activeStudentCount: 40,
              withBiometricFaceCount: 10,
              storedOnDevicesCount: 10,
              unmatchedOnDevicesCount: 0,
              devices: [
                BiometricDevice(
                  id: 'dev-1',
                  deviceCode: 'ZK01',
                  name: 'Máy Cổng Chính',
                  status: 'online',
                  enabled: true,
                ),
              ],
            ),
          ),
        );
        when(() => repo.getBiometricDevices(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Dùng fallback từ overview')));
        when(() => repo.getUnmappedEvents(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getDevicePersonMappings('dev-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            DevicePersonMapping(
              id: 'map-1',
              deviceId: 'dev-1',
              externalPersonId: '101',
              subjectType: 'EMPLOYEE',
              subjectId: 'emp-gv1',
              displayName: 'Cô Nguyễn Mai',
            ),
          ]),
        );
        when(
          () => repo.upsertDevicePersonMapping(
            'dev-1',
            externalPersonId: '102',
            subjectType: 'EMPLOYEE',
            subjectId: 'emp-bep1',
            displayName: 'Cô Trần Bếp',
            note: 'Cổng bếp',
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            DevicePersonMapping(
              id: 'map-2',
              deviceId: 'dev-1',
              externalPersonId: '102',
              subjectType: 'EMPLOYEE',
              subjectId: 'emp-bep1',
              displayName: 'Cô Trần Bếp',
            ),
          ),
        );
        when(() => repo.deleteDevicePersonMapping('dev-1', 'map-1')).thenAnswer(
          (_) async => const Result.failure(TimeoutFailure(isMutation: true, message: 'Timeout xóa ánh xạ')),
        );
      },
      build: () => HrAttendanceBloc(repo, initialDate: DateTime(2026, 12, 9)),
      act: (bloc) async {
        bloc.add(const HrAttendanceStarted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.devices.single.id, 'dev-1');

        bloc.add(HrAttendanceDateChanged(DateTime(2025, 12, 31)));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrAttendanceSegmentChanged(HrAttendanceSegment.biometrics));
        bloc.add(const HrDeviceMappingsRequested('dev-1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const HrDeviceMappingSaved(
            deviceId: 'dev-1',
            externalPersonId: '102',
            subjectType: 'EMPLOYEE',
            subjectId: 'emp-bep1',
            displayName: 'Cô Trần Bếp',
            note: 'Cổng bếp',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HrDeviceMappingDeleted(deviceId: 'dev-1', mappingId: 'map-1'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<TimeoutFailure>());
        bloc.add(const HrAttendanceFeedbackCleared());
      },
      verify: (bloc) {
        expect(bloc.state.segment, HrAttendanceSegment.biometrics);
        expect(bloc.state.mappingsStatus, LoadStatus.success);
        expect(bloc.state.submitStatus, SubmitStatus.idle);
      },
    );

    blocTest<HrQuickActionBloc, HrQuickActionState>(
      'tải hồ sơ nhân sự nhanh, dữ liệu điều động thay thế và gửi phân công dạy thay kèm xử lý lỗi',
      setUp: () {
        when(() => drillRepo.getEmployeeById('emp-err'))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
        when(() => repo.getEmployeeHistory('emp-err'))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
        when(() => drillRepo.getEmployeeById('emp-gv1')).thenAnswer((_) async => const Result.success(_teacherEmp));
        when(() => repo.getEmployeeHistory('emp-gv1')).thenAnswer((_) async => const Result.success([]));
        when(() => repo.getStaffing(date: '2026-12-09')).thenAnswer(
          (_) async => const Result.success(
            StaffingOverview(
              date: '2026-12-09',
              totalClassrooms: 1,
              missingTeacherTotal: 1,
              uncoveredShifts: 0,
              activeReplacements: 0,
            ),
          ),
        );
        when(() => repo.getEmployees(status: 'active')).thenAnswer((_) async => const Result.success([_teacherEmp]));
        when(
          () => repo.createReplacement(
            date: '2026-12-09',
            kind: 'classroom',
            absentEmployeeId: 'emp-gv1',
            replacementEmployeeId: 'emp-bep1',
            classroomId: 'cls-1',
            shiftId: null,
            note: 'Thay nhanh',
          ),
        ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Nhân sự đã có lịch trùng')));
      },
      build: () => HrQuickActionBloc(repo, drillRepo),
      act: (bloc) async {
        bloc.add(const HrQuickEmployeeProfileRequested('emp-err'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.profileStatus, LoadStatus.failure);

        bloc.add(const HrQuickEmployeeProfileRequested('emp-gv1'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.profileStatus, LoadStatus.success);

        bloc.add(const HrQuickReplacementDataRequested('2026-12-09'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.replacementDataStatus, LoadStatus.success);

        bloc.add(
          const HrQuickReplacementSubmitted(
            date: '2026-12-09',
            kind: 'classroom',
            absentEmployeeId: 'emp-gv1',
            replacementEmployeeId: 'emp-bep1',
            classroomId: 'cls-1',
            note: 'Thay nhanh',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.actionFailure, isA<ConflictFailure>());
        bloc.add(const HrQuickActionFeedbackCleared());
      },
      verify: (bloc) {
        expect(bloc.state.submitStatus, SubmitStatus.idle);
        expect(bloc.state.actionFailure, isNull);
      },
    );
  });

  group('HR Subpages & Action Sheets — Interactive Workflows', () {
    testWidgets('HrStaffingView hiển thị ca trực/dạy thay, hủy ca xác nhận và luồng chuyển lớp học sinh', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final staffingBloc = _MockStaffingBloc();
      final stateStream = StreamController<HrStaffingState>.broadcast();
      addTearDown(stateStream.close);
      final shiftsState = HrStaffingState(
        date: DateTime(2026, 12, 9),
        status: LoadStatus.success,
        segment: HrStaffingSegment.shifts,
        partialFailure: const NetworkFailure(message: 'Dữ liệu cũ'),
        activeEmployees: const [_teacherEmp, _chefEmp],
        classrooms: const [
          ClassroomOption(id: 'cls-1', name: 'Mầm 1', schoolYear: '2026-2027', currentStudents: 18, maxSize: 25),
          ClassroomOption(id: 'cls-2', name: 'Mầm 2', schoolYear: '2026-2027', currentStudents: 16, maxSize: 25),
        ],
        students: const [
          HrStudentItem(
            id: 'st-1',
            studentCode: 'HS01',
            fullName: 'Bé Nguyễn An',
            status: 'active',
            classroomId: 'cls-1',
            className: 'Mầm 1',
            schoolYear: '2026-2027',
          ),
        ],
        transferHistoryStatus: LoadStatus.success,
        transferHistory: [
          StudentTransferRecord(
            id: 'tr-1',
            studentId: 'st-1',
            studentName: 'Bé Nguyễn An',
            fromClassName: 'Nhà Trẻ',
            toClassName: 'Mầm 1',
            schoolYear: '2026-2027',
            effectiveDate: DateTime(2026, 9, 5),
            reason: 'Lên lớp đầu năm',
            transferredByName: 'Cô HR',
          ),
        ],
        overview: const StaffingOverview(
          date: '2026-12-09',
          totalClassrooms: 2,
          missingTeacherTotal: 0,
          uncoveredShifts: 1,
          activeReplacements: 1,
          shifts: [
            StaffShiftItem(
              id: 'sh-1',
              employeeId: 'emp-bep1',
              employeeName: 'Cô Trần Bếp',
              role: 'chef',
              name: 'Ca Bếp Sáng',
              startTime: '06:00',
              endTime: '14:00',
              weekdays: [1, 2, 3, 4, 5],
              validFrom: '2026-12-01',
              validUntil: '2026-12-31',
              uncovered: true,
            ),
          ],
          replacements: [
            StaffReplacementItem(
              id: 'rep-1',
              date: '2026-12-09',
              kind: 'classroom',
              classroomId: 'cls-1',
              classroomName: 'Mầm 1',
              absentEmployeeId: 'emp-gv1',
              absentEmployeeName: 'Cô Nguyễn Mai',
              replacementEmployeeId: 'emp-gv2',
              replacementEmployeeName: 'Cô Lan',
              note: 'Nghỉ phép năm',
            ),
          ],
        ),
      );
      whenListen(staffingBloc, stateStream.stream, initialState: shiftsState);

      await tester.pumpWidget(
        _wrapApp(BlocProvider<HrStaffingBloc>.value(value: staffingBloc, child: const HrStaffingView())),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Ca Bếp Sáng'), findsOneWidget);
      expect(find.textContaining('Nghỉ phép năm'), findsOneWidget);

      // Mở hộp thoại xác nhận kết thúc ca trực
      final endShiftBtn = find.byIcon(Icons.cancel_outlined);
      await tester.ensureVisible(endShiftBtn);
      await tester.tap(endShiftBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      verify(() => staffingBloc.add(const HrShiftCancelled('sh-1'))).called(1);

      // Chuyển sang phân đoạn Chuyển lớp học sinh & kiểm chứng BlocListener xóa feedback
      final transfersState = shiftsState.copyWith(
        segment: HrStaffingSegment.transfers,
        actionMessage: 'Đã cập nhật phân công',
      );
      stateStream.add(transfersState);
      await tester.pumpAndSettle();
      verify(() => staffingBloc.add(const HrStaffingFeedbackCleared())).called(1);

      expect(find.text('Bé Nguyễn An'), findsOneWidget);
      await tester.enterText(find.byType(AppSearchBar), 'An');
      verify(() => staffingBloc.add(const HrStudentSearchChanged('An'))).called(1);

      // Xem lịch sử chuyển lớp
      await tester.tap(find.byIcon(Icons.history_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Nhà Trẻ → Mầm 1'), findsOneWidget);
      Navigator.of(tester.element(find.text('Nhà Trẻ → Mầm 1'))).pop();
      await tester.pumpAndSettle();

      // Mở sheet chuyển lớp, kiểm tra chặn lý do rỗng rồi gửi kèm Idempotency-Key
      await tester.tap(find.widgetWithIcon(OutlinedButton, Icons.compare_arrows_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithIcon(AppButton, Icons.compare_arrows_rounded));
      await tester.pumpAndSettle();
      // Chưa nhập lý do nên chưa bắn sự kiện
      verifyNever(() => staffingBloc.add(any(that: isA<HrStudentTransferred>())));

      await tester.enterText(find.byType(AppTextField).last, 'Chuyển sang lớp Mầm 2 cùng anh');
      await tester.tap(find.widgetWithIcon(AppButton, Icons.compare_arrows_rounded));
      await tester.pumpAndSettle();

      final capturedTransfer =
          verify(() => staffingBloc.add(captureAny(that: isA<HrStudentTransferred>()))).captured.single
              as HrStudentTransferred;
      expect(capturedTransfer.toClassroomId, 'cls-2');
      expect(capturedTransfer.reason, 'Chuyển sang lớp Mầm 2 cùng anh');
      expect(capturedTransfer.idempotencyKey!.length, greaterThanOrEqualTo(16));
    });

    testWidgets('HrAttendanceBiometricsView & showHrDeviceMappingsSheet kiểm tra thêm/xóa ánh xạ máy chấm công', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final attBloc = _MockAttendanceBloc();
      final bioState = HrAttendanceState(
        date: DateTime(2026, 12, 9),
        status: LoadStatus.success,
        segment: HrAttendanceSegment.biometrics,
        biometricOverview: const BiometricOverview(
          schoolName: 'Trường Mầm Non Hoa Nắng',
          totalDevices: 1,
          activeWithCodeCount: 12,
          activeStaffCount: 12,
          activeStudentCount: 50,
          withBiometricFaceCount: 10,
          storedOnDevicesCount: 10,
          totalSlotCapacity: 100,
          unmatchedOnDevicesCount: 1,
          quickLinkCandidates: [
            QuickLinkCandidate(
              subjectType: 'EMPLOYEE',
              subjectId: 'emp-gv1',
              mappingSubjectId: 'u-gv1',
              personCode: 'GV01',
              fullName: 'Cô Nguyễn Mai',
            ),
          ],
        ),
        devices: [
          BiometricDevice(
            id: 'dev-1',
            deviceCode: 'ZK-GATE-01',
            name: 'Máy Chấm Công Cổng 1',
            campus: 'Cơ sở 1',
            location: 'Sảnh đón',
            status: 'online',
            enabled: true,
            currentStoredUsers: 10,
            maxUserCapacity: 100,
            currentStoredFaces: 10,
            unmappedCount: 1,
            lastSeenAt: DateTime(2026, 12, 9, 7, 30),
          ),
        ],
        unmappedEvents: [
          UnmappedScanEvent(
            id: 'ev-1',
            deviceCode: 'ZK-GATE-01',
            externalPersonId: '9001',
            eventType: 'SCAN',
            authenticationMethod: 'FACE',
            occurredAt: DateTime(2026, 12, 9, 7, 15),
          ),
        ],
        selectedDeviceId: 'dev-1',
        mappingsStatus: LoadStatus.success,
        deviceMappings: const [
          DevicePersonMapping(
            id: 'map-1',
            deviceId: 'dev-1',
            externalPersonId: '101',
            subjectType: 'EMPLOYEE',
            subjectId: 'emp-gv1',
            displayName: 'Cô Nguyễn Mai',
            personCode: 'GV01',
          ),
        ],
      );
      when(() => attBloc.state).thenReturn(bioState);

      await tester.pumpWidget(
        _wrapApp(BlocProvider<HrAttendanceBloc>.value(value: attBloc, child: const HrAttendanceBiometricsView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Máy Chấm Công Cổng 1'), findsOneWidget);
      expect(find.textContaining('9001'), findsOneWidget);

      // Mở sheet quản lý ánh xạ từ thẻ thiết bị
      final manageBtn = find.byIcon(Icons.link_rounded);
      await tester.ensureVisible(manageBtn);
      await tester.tap(manageBtn);
      await tester.pumpAndSettle();
      verify(() => attBloc.add(const HrDeviceMappingsRequested('dev-1'))).called(1);
      expect(find.text('ID 101 → Cô Nguyễn Mai'), findsOneWidget);

      // Thử lưu khi chưa nhập ID trên thiết bị -> bị chặn validation
      await tester.tap(find.byIcon(Icons.add_link_rounded));
      await tester.pumpAndSettle();
      verifyNever(() => attBloc.add(any(that: isA<HrDeviceMappingSaved>())));

      // Chuyển sang STUDENT (không có candidate sẵn -> nhập tay subjectId) và lưu
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Học sinh (STUDENT)').last);
      await tester.pumpAndSettle();

      final fields = find.byType(AppTextField);
      await tester.enterText(fields.at(0), '9001');
      await tester.enterText(fields.at(1), 'st-101');
      await tester.enterText(fields.at(2), 'Ánh xạ bé mới');
      await tester.tap(find.byIcon(Icons.add_link_rounded));
      await tester.pumpAndSettle();

      verify(
        () => attBloc.add(
          const HrDeviceMappingSaved(
            deviceId: 'dev-1',
            externalPersonId: '9001',
            subjectType: 'STUDENT',
            subjectId: 'st-101',
            note: 'Ánh xạ bé mới',
          ),
        ),
      ).called(1);

      // Xóa ánh xạ hiện có qua hộp thoại xác nhận
      final deleteIcon = find.byIcon(Icons.delete_outline_rounded);
      await tester.ensureVisible(deleteIcon);
      await tester.tap(deleteIcon);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      verify(() => attBloc.add(const HrDeviceMappingDeleted(deviceId: 'dev-1', mappingId: 'map-1'))).called(1);
    });

    testWidgets('HrPayrollCommsView (phân đoạn Nội bộ) & các sheet bảng công, thông báo, chi tiết lương ngoại lệ', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final payrollBloc = _MockPayrollCommsBloc();
      final internalState = HrPayrollCommsState(
        month: const HrPayrollMonth(year: 2026, month: 12),
        status: LoadStatus.success,
        segment: HrPayrollCommsSegment.internal,
        internalOverview: HrInternalOverview(
          activeEmployees: const [
            HrActiveStaffRef(
              employeeId: 'emp-gv1',
              employeeCode: 'GV01',
              fullName: 'Cô Nguyễn Mai',
              position: 'teacher',
            ),
          ],
          timesheets: const [
            HrMonthlyTimesheet(
              id: 'ts-1',
              employeeId: 'emp-gv1',
              employeeName: 'Cô Nguyễn Mai',
              employeeCode: 'GV01',
              period: '2026-11',
              totalWorkdays: 22,
              status: 'published',
              revision: 1,
              employeeNote: 'Đã kiểm tra đủ công',
            ),
          ],
          announcements: [
            HrInternalAnnouncement(
              id: 'ann-1',
              title: 'Họp chuyên môn tháng 12',
              message: 'Họp tổng kết học kỳ I tại phòng hội đồng',
              category: 'meeting',
              priority: 'normal',
              recipientCount: 18,
              location: 'Phòng Hội đồng',
              eventAt: DateTime(2026, 12, 15, 14),
              createdAt: DateTime(2026, 12, 9, 8),
            ),
          ],
        ),
      );
      when(() => payrollBloc.state).thenReturn(internalState);

      await tester.pumpWidget(
        _wrapApp(BlocProvider<HrPayrollCommsBloc>.value(value: payrollBloc, child: const HrPayrollCommsView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cô Nguyễn Mai (GV01)'), findsOneWidget);
      expect(find.text('Họp chuyên môn tháng 12'), findsOneWidget);

      // Mở sheet phát hành bảng công, kiểm tra khóa nút trượt khi kỳ sai định dạng
      await tester.tap(find.byIcon(Icons.assignment_turned_in_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AppTextField).first, '2026-13');
      await tester.pumpAndSettle();
      final slideConfirm = tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm));
      expect(slideConfirm.enabled, isFalse);
      Navigator.of(tester.element(find.byType(LucianSlideConfirm))).pop();
      await tester.pumpAndSettle();

      // Mở sheet gửi thông báo nội bộ: kiểm tra lỗi thiếu nội dung -> gửi hợp lệ
      await tester.tap(find.byIcon(Icons.send_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(LucianMorphActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(LucianMorphActionButton), findsOneWidget);

      final annFields = find.byType(AppTextField);
      await tester.enterText(annFields.at(0), 'Nhắc lịch chấm công');
      await tester.enterText(annFields.at(1), 'Nhân sự kiểm tra lại công tuần 2');
      final sendBtn = find.byType(LucianMorphActionButton);
      await tester.ensureVisible(sendBtn);
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      final sentEvent =
          verify(() => payrollBloc.add(captureAny(that: isA<HrInternalAnnouncementSent>()))).captured.single
              as HrInternalAnnouncementSent;
      expect(sentEvent.input.title, 'Nhắc lịch chấm công');
      expect(sentEvent.input.priority, 'normal');

      // Mở trực tiếp showHrPayrollExceptionDetailSheet kiểm tra chế độ chỉ xem & ngoại lệ lương
      const flaggedA = HrPayrollEntry(
        id: 'pay-1',
        employeeId: 'emp-gv1',
        employeeCode: 'GV01',
        employeeName: 'Cô Nguyễn Mai',
        position: 'teacher',
        payrollRole: 'teacher',
        month: 12,
        year: 2026,
        status: 'draft',
        baseSalary: 800000,
        standardWorkDays: 22,
        actualWorkDays: 20.5,
        paidLeaveDays: 1,
        unpaidLeaveDays: 0.5,
        otherAllowance: 200000,
        otherDeduction: 100000,
        insuranceDeduction: 0,
        deductionShortfall: 150000,
        grossSalary: 1000000,
        netSalary: 0,
        insuranceConfirmed: false,
        insuranceBasisNote: 'Chờ chốt BHXH',
        note: 'Kiểm tra mức lương cơ bản',
      );
      const flaggedB = HrPayrollEntry(
        id: 'pay-2',
        employeeId: 'emp-bep1',
        employeeCode: 'BP01',
        employeeName: 'Cô Trần Bếp',
        position: 'chef',
        payrollRole: 'chef',
        month: 12,
        year: 2026,
        status: 'confirmed',
        baseSalary: 8500000,
        standardWorkDays: 22,
        actualWorkDays: 22,
        paidLeaveDays: 0,
        unpaidLeaveDays: 0,
        insuranceDeduction: 900000,
        grossSalary: 9000000,
        netSalary: 8100000,
        insuranceConfirmed: false,
      );

      final ctx = tester.element(find.byType(HrPayrollCommsView));
      unawaited(
        showHrPayrollExceptionDetailSheet(
          ctx,
          entry: flaggedA,
          revealed: false,
          flaggedEntries: const [flaggedA, flaggedB],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chờ chốt BHXH'), findsOneWidget);
      await tester.tap(find.text('Cô Trần Bếp'));
      await tester.pumpAndSettle();
      expect(find.textContaining('BP01'), findsOneWidget);
    });

    testWidgets('HrAccountsTab & các form sheet tài khoản, hồ sơ nhân sự, phân công lớp, ca trực và lịch sử', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final dirBloc = _MockDirectoryBloc();
      const accState = HrDirectoryState(
        status: LoadStatus.success,
        segment: HrDirectorySegment.accounts,
        accounts: [_teacherAccount, _principalAccount],
        historyStatus: LoadStatus.success,
        historyEntries: [
          EmployeeHistoryEntry(
            id: 'hist-1',
            action: 'created',
            actorUsername: 'hr_lead',
            reason: 'Tiếp nhận đầu năm',
            changedFields: ['position', 'baseSalary'],
          ),
        ],
      );
      when(() => dirBloc.state).thenReturn(accState);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider<HrDirectoryBloc>.value(
            value: dirBloc,
            child: const Scaffold(
              body: SingleChildScrollView(
                child: HrAccountsTab(state: accState, currentUserId: 'u-hr'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Đồng bộ tài khoản
      await tester.tap(find.byIcon(Icons.sync_rounded));
      verify(() => dirBloc.add(const HrAccountsSyncRequested())).called(1);

      // Tạo tài khoản mới: validation lỗi khi ngắn -> điền đủ -> gửi HrAccountCreated
      await tester.tap(find.byIcon(Icons.person_add_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      verifyNever(() => dirBloc.add(any(that: isA<HrAccountCreated>())));

      final createFields = find.byType(AppTextField);
      await tester.enterText(createFields.at(0), 'gv_moi');
      await tester.enterText(createFields.at(1), 'MatKhauAnToan123');
      await tester.enterText(createFields.at(2), 'Cô Giáo Mới');
      final submitCreateBtn = find.byType(AppButton).last;
      await tester.ensureVisible(submitCreateBtn);
      await tester.tap(submitCreateBtn);
      await tester.pumpAndSettle();
      verify(() => dirBloc.add(any(that: isA<HrAccountCreated>()))).called(1);

      // Sửa tài khoản giáo viên (nút đầu tiên đang enabled vì tài khoản HT bị khóa)
      final editBtn = find.widgetWithIcon(OutlinedButton, Icons.edit_outlined).first;
      await tester.ensureVisible(editBtn);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();
      final saveAccBtn = find.byType(AppButton).last;
      await tester.ensureVisible(saveAccBtn);
      await tester.tap(saveAccBtn);
      await tester.pumpAndSettle();
      verify(() => dirBloc.add(any(that: isA<HrAccountUpdated>()))).called(1);

      // Đổi vai trò tài khoản từ teacher -> hr (hiển thị checkbox gỡ lớp)
      final roleBtn = find.widgetWithIcon(OutlinedButton, Icons.swap_horiz_rounded).first;
      await tester.ensureVisible(roleBtn);
      await tester.tap(roleBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhân sự (HR)').last);
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsOneWidget);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      final roleChanged =
          verify(() => dirBloc.add(captureAny(that: isA<HrAccountRoleChanged>()))).captured.single
              as HrAccountRoleChanged;
      expect(roleChanged.role, 'hr');
      expect(roleChanged.releaseClassroomAssignments, isTrue);

      final hostCtx = tester.element(find.byType(HrAccountsTab));

      // Kiểm tra showHrEmployeeFormSheet với cảnh báo lương cơ bản < 1.000.000đ
      EmployeeDraftInput? savedEmp;
      unawaited(
        showHrEmployeeFormSheet(
          hostCtx,
          departments: const [HrDepartment(id: 'dept-1', code: 'MG', name: 'Tổ Mẫu Giáo')],
        ).then((v) => savedEmp = v),
      );
      await tester.pumpAndSettle();
      final empFields = find.byType(AppTextField);
      await tester.enterText(empFields.at(0), 'Cô Thử Việc');
      await tester.enterText(empFields.at(5), '500000');
      final createEmpBtn = find.byType(AppButton).last;
      await tester.ensureVisible(createEmpBtn);
      await tester.tap(createEmpBtn);
      await tester.pumpAndSettle();
      // Hộp thoại xác nhận lương thấp xuất hiện
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect(savedEmp?.fullName, 'Cô Thử Việc');
      expect(savedEmp?.lowMonthlySalaryConfirmed, isTrue);

      // Kiểm tra showHrEmployeeHistorySheet
      unawaited(showHrEmployeeHistorySheet(hostCtx, bloc: dirBloc, employee: _teacherEmp));
      await tester.pumpAndSettle();
      expect(find.textContaining('hr_lead'), findsOneWidget);
      Navigator.of(tester.element(find.textContaining('hr_lead'))).pop();
      await tester.pumpAndSettle();

      // Kiểm tra showHrAssignHomeroomSheet & showHrAssignClassroomStaffSheet
      const classroomItem = ClassroomStaffingItem(
        id: 'cls-1',
        name: 'Lớp Mầm 1',
        schoolYear: '2026-2027',
        requiredTeachers: 2,
        teachingWeekdays: [1, 2, 3, 4, 5],
        schoolDay: true,
        presentTeachers: 1,
        missingTeachers: 1,
        quotaStatus: 'shortage',
        homeroomTeacherId: 'u-1',
      );
      const candidates = [
        TeacherCandidate(userId: 'u-1', username: 'gv1', fullName: 'Cô Mai', employeeCode: 'GV01'),
        TeacherCandidate(userId: 'u-2', username: 'gv2', fullName: 'Cô Lan', employeeCode: 'GV02'),
      ];

      HomeroomSelectionResult? homeroomRes;
      unawaited(
        showHrAssignHomeroomSheet(
          hostCtx,
          classroom: classroomItem,
          candidates: candidates,
        ).then((v) => homeroomRes = v),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      expect(homeroomRes?.teacherId, 'u-1');

      ClassroomStaffSelectionResult? staffRes;
      unawaited(
        showHrAssignClassroomStaffSheet(
          hostCtx,
          classroom: classroomItem,
          candidates: candidates,
        ).then((v) => staffRes = v),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Cô Lan (GV02)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      expect(staffRes?.supportTeacherIds, ['u-2']);

      // Kiểm tra showHrCreateShiftSheet & showHrCreateReplacementSheet
      ShiftCreateDraft? shiftDraft;
      unawaited(
        showHrCreateShiftSheet(
          hostCtx,
          employees: const [_chefEmp],
          defaultDate: '2026-12-09',
        ).then((v) => shiftDraft = v),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      expect(shiftDraft?.employeeId, 'emp-bep1');

      ReplacementCreateDraft? repDraft;
      unawaited(
        showHrCreateReplacementSheet(
          hostCtx,
          date: '2026-12-09',
          employees: const [_teacherEmp, _chefEmp],
          classrooms: const [classroomItem],
          shifts: const [],
        ).then((v) => repDraft = v),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      expect(repDraft?.absentEmployeeId, 'emp-gv1');
      expect(repDraft?.replacementEmployeeId, 'emp-bep1');
    });
  });

  group('HR Accessibility Matrix — 320x720 @ 200% TextScaler (VI/EN × Light/Dark, 0 Overflow)', () {
    const matrix = <(Locale, Brightness)>[
      (Locale('vi'), Brightness.light),
      (Locale('vi'), Brightness.dark),
      (Locale('en'), Brightness.light),
      (Locale('en'), Brightness.dark),
    ];

    for (final (locale, brightness) in matrix) {
      testWidgets(
        'HrStaffingView, HrAttendanceBiometricsView & HrPayrollCommsView không tràn ở 320x720 @200% ($locale, $brightness)',
        (tester) async {
          tester.view.physicalSize = const Size(320, 720);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final staffingBloc = _MockStaffingBloc();
          final attBloc = _MockAttendanceBloc();
          final payrollBloc = _MockPayrollCommsBloc();

          when(() => staffingBloc.state).thenReturn(
            HrStaffingState(
              date: DateTime(2026, 12, 9),
              status: LoadStatus.success,
              segment: HrStaffingSegment.classrooms,
              overview: const StaffingOverview(
                date: '2026-12-09',
                totalClassrooms: 2,
                missingTeacherTotal: 1,
                uncoveredShifts: 0,
                activeReplacements: 0,
                classrooms: [
                  ClassroomStaffingItem(
                    id: 'cls-1',
                    name: 'Lớp Mẫu Giáo Nhỡ Hoa Hướng Dương',
                    schoolYear: '2026-2027',
                    requiredTeachers: 2,
                    teachingWeekdays: [1, 2, 3, 4, 5],
                    schoolDay: true,
                    presentTeachers: 1,
                    missingTeachers: 1,
                    quotaStatus: 'shortage',
                  ),
                ],
              ),
            ),
          );

          when(() => attBloc.state).thenReturn(
            HrAttendanceState(
              date: DateTime(2026, 12, 9),
              status: LoadStatus.success,
              segment: HrAttendanceSegment.biometrics,
              biometricOverview: const BiometricOverview(
                schoolName: 'Trường Mầm Non Hoa Nắng',
                totalDevices: 2,
                activeWithCodeCount: 25,
                activeStaffCount: 25,
                activeStudentCount: 100,
                withBiometricFaceCount: 24,
                storedOnDevicesCount: 24,
                totalSlotCapacity: 200,
                unmatchedOnDevicesCount: 2,
              ),
              devices: const [
                BiometricDevice(
                  id: 'd1',
                  deviceCode: 'ZK-01',
                  name: 'Máy Chấm Công Sảnh Đón Trẻ',
                  campus: 'Cơ sở Hoa Nắng',
                  status: 'online',
                  enabled: true,
                  currentStoredUsers: 24,
                  maxUserCapacity: 200,
                  currentStoredFaces: 24,
                  unmappedCount: 2,
                ),
              ],
            ),
          );

          when(() => payrollBloc.state).thenReturn(
            const HrPayrollCommsState(
              month: HrPayrollMonth(year: 2026, month: 12),
              status: LoadStatus.success,
              segment: HrPayrollCommsSegment.audit,
              auditOptions: [HrAuditCategoryOption(value: 'leave', label: 'Nghỉ phép')],
              auditPage: HrAuditPage(total: 5, page: 1, pageSize: 2),
              auditRows: [
                HrAuditEntry(
                  id: 'au-1',
                  source: 'hr',
                  category: 'leave',
                  operation: 'change',
                  action: 'LEAVE_APPROVED',
                  actorName: 'Hiệu trưởng',
                  actorRole: 'principal',
                  targetLabel: 'Cô Mai',
                  reason: 'Nghỉ phép năm hợp lệ',
                  changes: ['status'],
                ),
              ],
            ),
          );

          for (final screen in <Widget>[
            BlocProvider<HrStaffingBloc>.value(value: staffingBloc, child: const HrStaffingView()),
            BlocProvider<HrAttendanceBloc>.value(value: attBloc, child: const HrAttendanceBiometricsView()),
            BlocProvider<HrPayrollCommsBloc>.value(value: payrollBloc, child: const HrPayrollCommsView()),
          ]) {
            await tester.pumpWidget(_wrapApp(screen, locale: locale, brightness: brightness, textScale: 2.0));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  });
}
