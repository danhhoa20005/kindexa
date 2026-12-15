import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/lucian_inline_alert.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/announcements/data/repositories/announcements_repository_impl.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:school_mobile/features/announcements/domain/usecases/announcements_usecases.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:school_mobile/features/feedback/domain/entities/parent_feedback.dart';
import 'package:school_mobile/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:school_mobile/features/feedback/domain/usecases/feedback_usecases.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'package:school_mobile/features/guard_ops/data/repositories/guard_ops_repository_impl.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_gate_pickup_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_home_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_incidents_handover_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_visitors_deliveries_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_confirm_pickup_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_delivery_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_handover_emergency_sheets.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_incident_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_qr_otp_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_visitor_sheet.dart';
import 'package:school_mobile/features/leave_requests/data/repositories/leave_request_repository_impl.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/teacher_leave_requests_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/widgets/leave_request_card.dart';
import 'package:school_mobile/features/personal_profile/data/repositories/personal_profile_repository_impl.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_edit_page.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_page.dart';
import 'package:school_mobile/features/staff_payroll/data/repositories/staff_payroll_repository_impl.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/domain/repositories/staff_payroll_repository.dart';
import 'package:school_mobile/features/staff_payroll/domain/usecases/staff_payroll_usecases.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_tasks/data/repositories/staff_tasks_repository_impl.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/domain/repositories/staff_tasks_repository.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/data/repositories/staff_timekeeping_repository_impl.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/tuition/data/repositories/tuition_repository_impl.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:school_mobile/features/tuition/domain/usecases/tuition_usecases.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_detail_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_list_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_detail_page.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_list_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockGuardOpsRepo extends Mock implements GuardOpsRepository {}

class _MockPersonalProfileRepo extends Mock implements PersonalProfileRepository {}

class _MockTuitionRepo extends Mock implements TuitionRepository {}

class _MockStaffPayrollRepo extends Mock implements StaffPayrollRepository {}

class _MockStaffTimekeepingRepo extends Mock implements StaffTimekeepingRepository {}

class _MockStaffTasksRepo extends Mock implements StaffTasksRepository {}

class _MockAnnouncementsRepo extends Mock implements AnnouncementsRepository {}

class _MockFeedbackRepo extends Mock implements FeedbackRepository {}

class _MockGuardGatePickupBloc extends MockBloc<GuardGatePickupEvent, GuardGatePickupState>
    implements GuardGatePickupBloc {}

class _MockGuardLogsBloc extends MockBloc<GuardLogsEvent, GuardLogsState> implements GuardLogsBloc {}

class _MockGuardSafetyBloc extends MockBloc<GuardSafetyEvent, GuardSafetyState> implements GuardSafetyBloc {}

class _MockGuardDashboardBloc extends MockBloc<GuardDashboardEvent, GuardDashboardState>
    implements GuardDashboardBloc {}

class _MockPersonalProfileBloc extends MockBloc<PersonalProfileEvent, PersonalProfileState>
    implements PersonalProfileBloc {}

class _MockLeaveRequestListBloc extends MockBloc<LeaveRequestListEvent, LeaveRequestListState>
    implements LeaveRequestListBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockTuitionListBloc extends MockBloc<TuitionListEvent, TuitionListState> implements TuitionListBloc {}

class _MockTuitionDetailBloc extends MockBloc<TuitionDetailEvent, TuitionDetailState> implements TuitionDetailBloc {}

final DateTime _fixedClock = DateTime.utc(2026, 12, 9, 8, 30);

const _sampleGuardClassroom = GuardClassroom(id: 'cls-1', name: 'Mầm 1', campus: 'Cơ sở Chính', ageGroup: '3-4');

const _samplePickerWithPhotoAndPlate = GuardPickupPicker(
  pickerId: 'pk-1',
  fullName: 'Ông Nội Minh',
  phone: '0900***123',
  relationship: 'Ông nội',
  identityCardLast4: '8899',
  photoUrl: 'https://cdn.school.invalid/picker-1.jpg',
  vehicleType: 'car',
  vehiclePlate: '51A-123.45',
);

const _sampleScheduledPickup = GuardPickupRecord(
  id: 'pu-1',
  studentId: 'stu-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  classroomId: 'cls-1',
  className: 'Mầm 1',
  pickupDate: '2026-12-09',
  expectedPickupTime: '16:30',
  picker: _samplePickerWithPhotoAndPlate,
  status: 'scheduled',
);

const _sampleConfirmedPickup = GuardPickupRecord(
  id: 'pu-1',
  studentId: 'stu-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  classroomId: 'cls-1',
  className: 'Mầm 1',
  pickupDate: '2026-12-09',
  expectedPickupTime: '16:30',
  picker: _samplePickerWithPhotoAndPlate,
  status: 'confirmed',
  confirmedByName: 'Bảo vệ Hùng',
);

const _samplePickupRoster = GuardPickupRoster(
  classroomId: 'cls-1',
  classroomName: 'Mầm 1',
  pickupDate: '2026-12-09',
  totalStudents: 22,
  presentCount: 20,
  departedCount: 1,
  waitingCount: 19,
  items: [
    GuardPickupRosterItem(
      studentId: 'stu-1',
      studentCode: 'HS001',
      fullName: 'Bé Nguyễn Gia Bảo',
      className: 'Mầm 1',
      attendanceStatus: 'present',
      isPresentToday: true,
      scheduledPickup: _sampleScheduledPickup,
      pickerOptions: [
        GuardPickerOption(
          key: 'opt-1',
          pickerId: 'pk-1',
          fullName: 'Ông Nội Minh',
          relationship: 'Ông nội',
          photoUrl: 'https://cdn.school.invalid/picker-1.jpg',
          vehiclePlate: '51A-123.45',
        ),
      ],
    ),
  ],
);

const _sampleVisitorInside = GuardVisitor(
  id: 'vis-1',
  fullName: 'Trần Văn Khách',
  purpose: 'Bảo trì máy lọc nước',
  hostName: 'Cô Hành Chính',
  visitDate: '2026-12-09',
  status: 'inside',
  identityLast4: '4321',
  badgeNumber: 'V-08',
);

const _sampleExpectedOrder = GuardExpectedOrder(
  id: 'po-1',
  orderCode: 'PO-1209',
  supplierName: 'NCC Hoa Nắng',
  itemsSummary: 'Sữa tươi tiệt trùng & rau củ hữu cơ',
);

const _sampleDeliveryInside = GuardSupplierDelivery(
  id: 'del-1',
  deliveryDate: '2026-12-09',
  purchaseOrderId: 'po-1',
  orderCode: 'PO-2026-1209',
  supplierName: 'Thực phẩm Sạch Hoa Nắng',
  driverName: 'Lê Tài Xế',
  itemsDescription: 'Sữa tươi tiệt trùng & rau củ hữu cơ',
  recipientName: 'Bếp trưởng Mai',
  status: 'inside',
);

const _sampleOpenIncident = GuardIncident(
  id: 'inc-1',
  incidentDate: '2026-12-09',
  category: 'invalid_picker',
  severity: 'serious',
  location: 'Cổng chính A',
  description: 'Người đón không có trong danh sách ủy quyền',
  status: 'open',
  reportedByName: 'Bảo vệ Hùng',
);

const _sampleHandoverPending = GuardShiftHandover(
  id: 'ho-1',
  handoverDate: '2026-12-09',
  shiftName: GuardShiftName.morning,
  handedOverBy: 'guard-1',
  handedOverByName: 'Bảo vệ Hùng',
  receiverId: 'guard-2',
  receiverName: 'Bảo vệ Minh',
  status: 'pending',
  visitorsRemaining: 1,
  openIncidents: 1,
  keysAndEquipment: 'Bộ đàm #1, chìa cổng phụ',
);

const _sampleStaffProfile = PersonalProfile(
  userId: 'usr-teacher-1',
  username: 'teacher.lan',
  role: 'teacher',
  fullName: 'Nguyễn Thu Lan',
  gender: 'female',
  phone: '0901000222',
  email: 'lan.teacher@school.invalid',
  address: 'Quận 3, TP.HCM',
  hometown: 'Đà Nẵng',
  ethnicity: 'Kinh',
  idCard: '000000000001',
  taxCode: '0000000002',
  socialInsuranceNumber: '0000000003',
  familyInfo: PersonalFamilyInfo(
    maritalStatus: 'married',
    spouseName: 'Trần Minh',
    emergencyContactName: 'Trần Minh',
    emergencyContactRelation: 'spouse',
    emergencyContactPhone: '0902000333',
  ),
  employee: PersonalEmployeeInfo(
    id: 'emp-1',
    employeeCode: 'GV-001',
    campus: 'Cơ sở Chính',
    departmentName: 'Khối Mầm',
    position: 'homeroom_teacher',
    status: 'active',
    baseSalary: 12000000,
    bankAccount: PersonalBankAccount(bankName: 'VCB', accountNumber: '007100998877', accountHolder: 'NGUYEN THU LAN'),
  ),
  assignedClassrooms: [ProfileLinkItem(id: 'cls-1', title: 'Lớp Mầm 1', subtitle: '22 học sinh')],
);

const _sampleParentProfile = PersonalProfile(
  userId: 'usr-parent-1',
  username: 'parent.bao',
  role: 'parent',
  fullName: 'Phạm Quốc Nam',
  gender: 'male',
  phone: '0903000444',
  email: 'nam.parent@school.invalid',
  address: 'Quận 1, TP.HCM',
  linkedChildren: [ProfileLinkItem(id: 'stu-1', title: 'Bé Nguyễn Gia Bảo', subtitle: 'Lớp Mầm 1')],
);

final _sampleUnpaidInvoice = TuitionInvoice(
  id: 'inv-12-2026',
  studentId: 'stu-1',
  studentName: 'Bé Nguyễn Gia Bảo',
  className: 'Mầm 1',
  period: '12-2026',
  tuitionBase: 4500000,
  mealFee: 1200000,
  totalAmount: 5700000,
  paidAmount: 2000000,
  status: 'partial',
  dueDate: DateTime.utc(2026, 12, 15),
);

Widget _wrapTestApp(
  Widget child, {
  Locale locale = const Locale('vi'),
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    key: UniqueKey(),
    theme: AppTheme.build(RoleTheme.teacher, brightness),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: inner ?? const SizedBox.shrink(),
    ),
    home: child,
  );
}

Future<void> _setSurfaceSize(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

AuthState _authenticatedFor({
  required UserRole role,
  String rawRole = '',
  String position = '',
  List<String> enabledModules = const [],
  bool moduleGateConfigured = false,
}) {
  final effectiveRaw = rawRole.isNotEmpty ? rawRole : role.name;
  return AuthState(
    status: AuthStatus.authenticated,
    session: AuthSession(
      user: AuthUser(
        id: 'usr-${role.name}',
        username: '${role.name}.user',
        role: role,
        rawRole: effectiveRaw,
        fullName: 'Người dùng ${role.name}',
        position: position,
        linkedStudentIds: role == UserRole.parent ? const ['stu-1'] : const [],
      ),
      tenant: Tenant(
        id: 'ten-1',
        code: 'HOANANG',
        name: 'Mầm non Hoa Nắng',
        status: 'active',
        enabledModules: enabledModules,
        moduleGateConfigured: moduleGateConfigured,
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(const ConfirmGuardPickupParams(pickupId: 'pu-fallback', identityVerified: true));
    registerFallbackValue(
      const GuardDirectHandoverParams(studentId: 'stu-fallback', pickupDate: '2026-12-09', identityVerified: true),
    );
    registerFallbackValue(
      const GuardRequestOtpParams(studentId: 'stu-fallback', fullName: 'Người đón', phone: '0900000111'),
    );
    registerFallbackValue(const CreateGuardVisitorParams(fullName: 'Khách', purpose: 'Liên hệ', hostName: 'Văn phòng'));
    registerFallbackValue(
      const CreateGuardDeliveryParams(
        supplierName: 'NCC',
        driverName: 'Tài xế',
        itemsDescription: 'Hàng hóa',
        recipientName: 'Bếp',
      ),
    );
    registerFallbackValue(
      const CreateGuardIncidentParams(
        category: 'other',
        severity: 'normal',
        location: 'Cổng',
        description: 'Mô tả sự cố',
      ),
    );
    registerFallbackValue(const CreateGuardHandoverParams(shiftName: GuardShiftName.morning, receiverId: 'guard-2'));
    registerFallbackValue(
      const ActivateGuardEmergencyParams(
        level: GuardEmergencyLevel.security,
        title: 'Khẩn cấp',
        instructions: 'Hướng dẫn',
      ),
    );
    registerFallbackValue(GuardIncidentUpdateStatus.inProgress);
    registerFallbackValue(const UpdatePersonalProfileInput(fullName: 'Họ tên mẫu'));
    registerFallbackValue(
      const CorrectionRequestInput(
        workDate: '2026-12-09',
        adjustmentType: 'MISSING_CHECK_IN',
        requestedTime: '07:30',
        reason: 'Bổ sung chấm công',
      ),
    );
    registerFallbackValue(
      const FeedbackDraft(
        studentId: 'stu-1',
        category: FeedbackCategory.general,
        subject: 'Tiêu đề mẫu',
        message: 'Nội dung góp ý hợp lệ trên mười ký tự.',
      ),
    );
    registerFallbackValue(PrincipalTaskPriority.normal);
    registerFallbackValue(PrincipalTaskStatus.inProgress);
    registerFallbackValue(const GuardGateStarted());
    registerFallbackValue(const GuardLogsLoaded());
    registerFallbackValue(const GuardSafetyLoaded());
    registerFallbackValue(const GuardDashboardLoaded());
    registerFallbackValue(const PersonalProfileStarted());
    registerFallbackValue(const LeaveRequestListRefreshed());
    registerFallbackValue(const TuitionListRefreshed());
    registerFallbackValue(const TuitionDetailRefreshed());
  });

  group('1. Guard Ops — Repository, BLoC Concurrency/Unknown-Write & Pages/Sheets', () {
    late _MockApiClient api;
    late GuardOpsRepositoryImpl repo;

    setUp(() {
      api = _MockApiClient();
      repo = GuardOpsRepositoryImpl(api, clock: () => _fixedClock);
    });

    test(
      'GuardOpsRepositoryImpl enforces arrival-only gate events and maps 403, timeout, malformed failures',
      () async {
        Map<String, Object?>? sentGateBody;
        when(() => api.post(ApiEndpoints.guardGateEvents, body: any(named: 'body'))).thenAnswer((inv) async {
          sentGateBody = inv.namedArguments[#body] as Map<String, Object?>?;
          return <String, dynamic>{
            'data': <String, dynamic>{
              '_id': 'ge-1',
              'studentId': 'stu-1',
              'studentName': 'Bé Nguyễn Gia Bảo',
              'gateDate': '2026-12-09',
              'direction': 'arrival',
              'method': 'qr',
            },
          };
        });

        final arrivalRes = await repo.recordStudentArrival(studentId: 'stu-1', method: 'qr', note: '  Đúng giờ  ');
        expect(arrivalRes.isSuccess, isTrue);
        expect(sentGateBody?['direction'], 'arrival');
        expect(sentGateBody?['note'], 'Đúng giờ');
        expect((sentGateBody?['clientEventId'] as String?)?.startsWith('gate-'), isTrue);

        when(() => api.patch(ApiEndpoints.pickupConfirm('pu-1'), body: any(named: 'body')))
            .thenThrow(const AppException(TimeoutFailure(isMutation: true, message: 'Quá hạn phản hồi bàn giao')));
        final confirmTimeout = await repo.confirmPickup(
          const ConfirmGuardPickupParams(pickupId: 'pu-1', identityVerified: true),
        );
        expect(confirmTimeout.isSuccess, isFalse);
        expect(confirmTimeout.failureOrNull, isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue));

        when(
          () => api.get(
            ApiEndpoints.guardDashboard,
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenThrow(const AppException(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));
        final forbiddenDash = await repo.getDashboard(dateKey: '2026-12-09');
        expect(
          forbiddenDash.failureOrNull,
          isA<ForbiddenFailure>().having((f) => f.isModuleDisabled, 'isModuleDisabled', isTrue),
        );

        when(
          () => api.get(
            ApiEndpoints.pickupRoster('cls-1'),
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => <String, dynamic>{'data': 'corrupted-payload'});
        final malformedRoster = await repo.getPickupRoster(classroomId: 'cls-1', pickupDate: '2026-12-09');
        expect(malformedRoster.failureOrNull, isA<MalformedResponseFailure>());
      },
    );

    blocTest<GuardGatePickupBloc, GuardGatePickupState>(
      'GuardGatePickupBloc rejects missing identity/photo/vehicle verification, blank QR & blank undo reason before API',
      build: () => GuardGatePickupBloc(_MockGuardOpsRepo(), clock: () => _fixedClock),
      act: (bloc) async {
        bloc.add(
          const GuardGatePickupConfirmed(
            pickupId: 'pu-1',
            identityVerified: false,
            requiresPhoto: true,
            requiresVehicle: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const GuardGatePickupConfirmed(
            pickupId: 'pu-1',
            identityVerified: true,
            requiresPhoto: true,
            photoCompared: false,
            requiresVehicle: true,
            vehicleCompared: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const GuardGateDirectHandoverSubmitted(
            studentId: 'stu-1',
            studentName: 'Bé Bảo',
            identityVerified: true,
            requiresPhoto: false,
            requiresVehicle: true,
            vehicleCompared: false,
            pickerKey: 'opt-1',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const GuardGateUndoHandoverSubmitted(pickupId: 'pu-1', reason: '   '));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const GuardGateQrResolved('   '));
      },
      verify: (bloc) {
        expect(bloc.state.submitFailure, isA<ValidationFailure>());
        expect(bloc.state.submitStatus, SubmitStatus.idle);
      },
    );

    test(
      'GuardGatePickupBloc locks mutations with UNKNOWN_WRITE_OUTCOME_RECONCILE_REQUIRED after timeout until refresh',
      () async {
        final mockRepo = _MockGuardOpsRepo();
        when(() => mockRepo.getPickupClassrooms(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleGuardClassroom]));
        when(
          () => mockRepo.getScheduledPickups(
            pickupDate: any(named: 'pickupDate'),
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_sampleScheduledPickup]));
        when(
          () => mockRepo.getGateEvents(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(<GuardGateEvent>[]));
        when(
          () => mockRepo.getPickupRoster(
            classroomId: any(named: 'classroomId'),
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_samplePickupRoster));
        when(
          () => mockRepo.searchGuardStudents(
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(<GuardStudentSummary>[]));
        when(() => mockRepo.confirmPickup(any())).thenAnswer(
          (_) async => const Result.failure(TimeoutFailure(isMutation: true, message: 'Timeout xác nhận đón')),
        );

        final bloc = GuardGatePickupBloc(mockRepo, clock: () => _fixedClock);
        addTearDown(bloc.close);

        bloc.add(const GuardGateStarted(dateKey: '2026-12-09'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.unknownOutcome, isFalse);

        bloc.add(
          const GuardGatePickupConfirmed(
            pickupId: 'pu-1',
            identityVerified: true,
            requiresPhoto: true,
            photoCompared: true,
            requiresVehicle: true,
            vehicleCompared: true,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.unknownOutcome, isTrue);
        expect(bloc.state.submitFailure, isA<TimeoutFailure>());

        // Attempting another handover BEFORE refreshing is blocked with ConflictFailure without calling API again!
        bloc.add(
          const GuardGateDirectHandoverSubmitted(
            studentId: 'stu-1',
            studentName: 'Bé Nguyễn Gia Bảo',
            identityVerified: true,
            requiresPhoto: false,
            requiresVehicle: false,
            pickerKey: 'opt-1',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(
          bloc.state.submitFailure,
          isA<ConflictFailure>().having((f) => f.code, 'code', 'UNKNOWN_WRITE_OUTCOME_RECONCILE_REQUIRED'),
        );
        verifyNever(() => mockRepo.directHandover(any()));
        verify(() => mockRepo.confirmPickup(any())).called(1);

        // Only the confirmed original target in both read sources releases the lock.
        when(
          () => mockRepo.getPickupRoster(
            classroomId: any(named: 'classroomId'),
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            GuardPickupRoster(
              classroomId: 'cls-1',
              classroomName: 'Mầm 1',
              pickupDate: '2026-12-09',
              totalStudents: 1,
              presentCount: 1,
              departedCount: 1,
              waitingCount: 0,
              items: [
                GuardPickupRosterItem(
                  studentId: 'stu-1',
                  fullName: 'Bé Nguyễn Gia Bảo',
                  departed: true,
                  confirmedPickupId: 'pu-1',
                ),
              ],
            ),
          ),
        );
        when(
          () => mockRepo.getScheduledPickups(
            pickupDate: any(named: 'pickupDate'),
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_sampleConfirmedPickup]));
        when(() => mockRepo.confirmPickup(any())).thenAnswer((_) async => const Result.success(_sampleConfirmedPickup));
        bloc.add(const GuardGateRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.unknownOutcome, isFalse);

        bloc.add(
          const GuardGatePickupConfirmed(
            pickupId: 'pu-1',
            identityVerified: true,
            requiresPhoto: true,
            photoCompared: true,
            requiresVehicle: true,
            vehicleCompared: true,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verify(() => mockRepo.confirmPickup(any())).called(1);
      },
    );

    test('GuardLogsBloc, GuardSafetyBloc & GuardDashboardBloc enforce partial failure, incident lock, and support-staff isolation', () async {
      final mockRepo = _MockGuardOpsRepo();

      // 1. GuardLogsBloc preserves visitors when deliveries endpoint fails (partialFailure).
      when(
        () => mockRepo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_sampleVisitorInside]));
      when(() => mockRepo.getExpectedOrders(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([_sampleExpectedOrder]));
      when(
        () => mockRepo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi tải sổ giao hàng')));

      final logsBloc = GuardLogsBloc(mockRepo, clock: () => _fixedClock);
      addTearDown(logsBloc.close);
      logsBloc.add(const GuardLogsLoaded(dateKey: '2026-12-09'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(logsBloc.state.status, LoadStatus.success);
      expect(logsBloc.state.visitors, [_sampleVisitorInside]);
      expect(logsBloc.state.partialFailure, isA<ServerFailure>());

      // 2. GuardSafetyBloc blocks updating handed_over or closed incident locally with ConflictFailure & tracks unknownOutcome.
      when(() => mockRepo.getEmergencyMode(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(null));
      when(
        () => mockRepo.getIncidents(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_sampleOpenIncident]));
      when(
        () => mockRepo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_sampleHandoverPending]));
      when(() => mockRepo.getReceivers(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([GuardReceiver(id: 'guard-2', name: 'Bảo vệ Minh', role: 'guard')]),
      );

      final safetyBloc = GuardSafetyBloc(mockRepo, clock: () => _fixedClock);
      addTearDown(safetyBloc.close);
      safetyBloc.add(
        const GuardIncidentStatusUpdated(
          incidentId: 'inc-locked',
          currentStatus: 'handed_over',
          nextStatus: GuardIncidentUpdateStatus.inProgress,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(safetyBloc.state.submitFailure, isA<ConflictFailure>());
      verifyNever(
        () => mockRepo.updateIncidentStatus(
          incidentId: any(named: 'incidentId'),
          status: any(named: 'status'),
          resolutionNote: any(named: 'resolutionNote'),
        ),
      );

      when(() => mockRepo.activateEmergencyMode(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      safetyBloc.add(
        const GuardEmergencyActivated(
          ActivateGuardEmergencyParams(
            level: GuardEmergencyLevel.lockdown,
            title: 'Khóa cổng khẩn cấp',
            instructions: 'Giữ học sinh trong lớp',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(safetyBloc.state.unknownOutcome, isTrue);

      // 3. GuardDashboardBloc supportStaffOnly (nurse/cleaner/driver/maintenance) calls ZERO security gate endpoints!
      final isolatedRepo = _MockGuardOpsRepo();
      final dashDisabledBloc = GuardDashboardBloc(isolatedRepo, clock: () => _fixedClock);
      addTearDown(dashDisabledBloc.close);
      dashDisabledBloc.add(
        const GuardDashboardLoaded(dateKey: '2026-12-09', supportStaffOnly: true, guardModuleEnabled: false),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(dashDisabledBloc.state.status, LoadStatus.success);
      verifyZeroInteractions(isolatedRepo);

      when(() => isolatedRepo.getEmergencyMode(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          GuardEmergencyMode(
            id: 'em-1',
            level: GuardEmergencyLevel.medical,
            title: 'Hỗ trợ y tế sân trường',
            instructions: 'Điều dưỡng trực tại phòng y tế',
            status: 'active',
          ),
        ),
      );
      dashDisabledBloc.add(
        const GuardDashboardLoaded(dateKey: '2026-12-09', supportStaffOnly: true, guardModuleEnabled: true),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(dashDisabledBloc.state.activeEmergency?.level, GuardEmergencyLevel.medical);
      verify(() => isolatedRepo.getEmergencyMode(cancellation: any(named: 'cancellation'))).called(1);
      verifyNever(
        () => isolatedRepo.getDashboard(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      );
      verifyNever(
        () => isolatedRepo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      );
      verifyNever(() => isolatedRepo.getIncidents(cancellation: any(named: 'cancellation')));
      verifyNever(
        () => isolatedRepo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      );
    });

    testWidgets(
      'Guard views render cleanly at 320dp + 200% VI/EN Light/Dark including unknownOutcome banner & nurse mode',
      (tester) async {
        await _setSurfaceSize(tester, const Size(320, 900));

        final gateBloc = _MockGuardGatePickupBloc();
        when(() => gateBloc.state).thenReturn(
          const GuardGatePickupState(
            status: LoadStatus.success,
            segment: GuardGateSegment.classroomRoster,
            dateKey: '2026-12-09',
            todayKey: '2026-12-09',
            classrooms: [_sampleGuardClassroom],
            selectedClassroomId: 'cls-1',
            roster: _samplePickupRoster,
          ),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<GuardGatePickupBloc>.value(
              value: gateBloc,
              child: GuardGatePickupView(key: UniqueKey(), clock: () => _fixedClock),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.light,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Also verify unknownOutcome=true renders AppNoticeBanner and dispatches GuardGateRefreshed on action tap.
        await _setSurfaceSize(tester, const Size(390, 960));
        when(() => gateBloc.state).thenReturn(
          const GuardGatePickupState(
            status: LoadStatus.success,
            segment: GuardGateSegment.classroomRoster,
            dateKey: '2026-12-09',
            todayKey: '2026-12-09',
            classrooms: [_sampleGuardClassroom],
            selectedClassroomId: 'cls-1',
            roster: _samplePickupRoster,
            unknownOutcome: true,
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<GuardGatePickupBloc>.value(
              value: gateBloc,
              child: GuardGatePickupView(key: UniqueKey(), clock: () => _fixedClock),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.light,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AppNoticeBanner), findsOneWidget);
        final reloadBannerBtn = find.descendant(of: find.byType(AppNoticeBanner), matching: find.byType(TextButton));
        await tester.tap(reloadBannerBtn);
        await tester.pumpAndSettle();
        verify(() => gateBloc.add(const GuardGateRefreshed())).called(1);

        await _setSurfaceSize(tester, const Size(320, 900));

        final logsBloc = _MockGuardLogsBloc();
        when(() => logsBloc.state).thenReturn(
          const GuardLogsState(
            status: LoadStatus.success,
            dateKey: '2026-12-09',
            visitors: [_sampleVisitorInside],
            expectedOrders: [_sampleExpectedOrder],
            deliveries: [_sampleDeliveryInside],
          ),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<GuardLogsBloc>.value(
              value: logsBloc,
              child: GuardVisitorsDeliveriesView(key: UniqueKey(), now: _fixedClock),
            ),
            locale: const Locale('en'),
            brightness: Brightness.dark,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final safetyBloc = _MockGuardSafetyBloc();
        when(() => safetyBloc.state).thenReturn(
          const GuardSafetyState(
            status: LoadStatus.success,
            dateKey: '2026-12-09',
            incidents: [_sampleOpenIncident],
            handovers: [_sampleHandoverPending],
            receivers: [GuardReceiver(id: 'guard-2', name: 'Bảo vệ Minh', role: 'guard')],
          ),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<GuardSafetyBloc>.value(
              value: safetyBloc,
              child: GuardIncidentsHandoverView(key: UniqueKey(), currentUserId: 'guard-2'),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.dark,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final dashBloc = _MockGuardDashboardBloc();
        when(() => dashBloc.state).thenReturn(
          const GuardDashboardState(
            status: LoadStatus.success,
            dateKey: '2026-12-09',
            supportStaffOnly: true,
            guardModuleEnabled: true,
          ),
        );
        const nurseUser = AuthUser(
          id: 'usr-nurse-1',
          username: 'nurse.mai',
          role: UserRole.guard,
          rawRole: 'guard',
          fullName: 'Điều dưỡng Mai',
          position: 'nurse',
        );
        await _setSurfaceSize(tester, const Size(420, 900));
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<GuardDashboardBloc>.value(
              value: dashBloc,
              child: GuardHomeView(key: UniqueKey(), user: nurseUser, now: _fixedClock),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.light,
            textScale: 1.5,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Guard sheets enforce visitor ID4 format, delivery PO prefill, pickup triple verification & emergency slide lock',
      (tester) async {
        await _setSurfaceSize(tester, const Size(800, 960));
        final logsBloc = _MockGuardLogsBloc();
        final safetyBloc = _MockGuardSafetyBloc();
        final gateBloc = _MockGuardGatePickupBloc();
        when(() => logsBloc.state).thenReturn(const GuardLogsState(status: LoadStatus.success));
        when(() => safetyBloc.state).thenReturn(const GuardSafetyState(status: LoadStatus.success));
        when(() => gateBloc.state).thenReturn(
          const GuardGatePickupState(status: LoadStatus.success, dateKey: '2026-12-09', todayKey: '2026-12-09'),
        );

        late BuildContext hostCtx;
        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: Builder(
                builder: (ctx) {
                  hostCtx = ctx;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        // 1. Visitor sheet blocks invalid 2-digit identityLast4, then submits valid 4-digit ID.
        unawaited(showGuardCreateVisitorSheet(hostCtx, bloc: logsBloc));
        await tester.pumpAndSettle();
        final visitorFields = find.byType(TextField);
        await tester.enterText(visitorFields.at(0), 'Nguyễn Văn Khách');
        await tester.enterText(visitorFields.at(1), 'Kiểm tra PCCC');
        await tester.enterText(visitorFields.at(2), 'Thầy Phó Hiệu Trưởng');
        await tester.enterText(visitorFields.at(6), '12'); // invalid (< 4 digits)
        final visitorSaveBtn = find.byType(AppButton).last;
        await tester.ensureVisible(visitorSaveBtn);
        await tester.tap(visitorSaveBtn);
        await tester.pumpAndSettle();
        verifyNever(() => logsBloc.add(any()));

        await tester.enterText(visitorFields.at(6), '1234');
        await tester.ensureVisible(visitorSaveBtn);
        await tester.tap(visitorSaveBtn);
        await tester.pumpAndSettle();
        verify(
          () => logsBloc.add(
            any(that: isA<GuardVisitorCreated>().having((e) => e.params.identityLast4, 'identityLast4', '1234')),
          ),
        ).called(1);
        Navigator.of(hostCtx).pop();
        await tester.pumpAndSettle();

        // 2. Delivery sheet prefills from GuardExpectedOrder and requires driver + recipient before dispatching.
        unawaited(
          showGuardCreateDeliverySheet(
            hostCtx,
            bloc: logsBloc,
            expectedOrders: const [_sampleExpectedOrder],
            initialOrder: _sampleExpectedOrder,
          ),
        );
        await tester.pumpAndSettle();
        final deliverySaveBtn = find.byType(AppButton).last;
        await tester.ensureVisible(deliverySaveBtn);
        await tester.tap(deliverySaveBtn);
        await tester.pumpAndSettle();
        verifyNever(() => logsBloc.add(any(that: isA<GuardDeliveryCreated>())));

        final deliveryFields = find.byType(TextField);
        await tester.enterText(deliveryFields.at(1), 'Lê Tài Xế');
        await tester.enterText(deliveryFields.at(3), 'Bếp trưởng Mai');
        await tester.ensureVisible(deliverySaveBtn);
        await tester.tap(deliverySaveBtn);
        await tester.pumpAndSettle();
        verify(
          () => logsBloc.add(
            any(that: isA<GuardDeliveryCreated>().having((e) => e.params.purchaseOrderId, 'purchaseOrderId', 'po-1')),
          ),
        ).called(1);
        Navigator.of(hostCtx).pop();
        await tester.pumpAndSettle();

        // 3. Confirm pickup sheet disables LucianMorphActionButton until identity + photo + vehicle checkboxes are all checked.
        unawaited(showGuardConfirmPickupSheet(hostCtx, bloc: gateBloc, record: _sampleScheduledPickup));
        await tester.pumpAndSettle();
        expect(tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton)).onPressed, isNull);
        final checkboxes = find.byType(CheckboxListTile);
        expect(checkboxes, findsNWidgets(3));
        for (var i = 0; i < 3; i++) {
          await tester.ensureVisible(checkboxes.at(i));
          await tester.tap(checkboxes.at(i));
          await tester.pumpAndSettle();
        }
        final morphBtn = find.byType(LucianMorphActionButton);
        expect(tester.widget<LucianMorphActionButton>(morphBtn).onPressed, isNotNull);
        await tester.ensureVisible(morphBtn);
        await tester.tap(morphBtn);
        await tester.pumpAndSettle();
        verify(
          () => gateBloc.add(
            any(
              that: isA<GuardGatePickupConfirmed>()
                  .having((e) => e.identityVerified, 'identityVerified', isTrue)
                  .having((e) => e.photoCompared, 'photoCompared', isTrue)
                  .having((e) => e.vehicleCompared, 'vehicleCompared', isTrue),
            ),
          ),
        ).called(1);

        // 4. Incident sheet displays mandatory on-site emergency alert & explicit validation error on empty submit (S-07);
        // Emergency sheet keeps LucianSlideConfirm disabled until filled.
        unawaited(showGuardCreateIncidentSheet(hostCtx, bloc: safetyBloc));
        await tester.pumpAndSettle();
        expect(find.byType(LucianInlineAlert), findsOneWidget);
        await tester.ensureVisible(find.byType(AppButton).last);
        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();
        expect(find.text('Vui lòng nhập thông tin này'), findsWidgets);
        Navigator.of(hostCtx).pop();
        await tester.pumpAndSettle();

        unawaited(showGuardEmergencyActivateSheet(hostCtx, bloc: safetyBloc));
        await tester.pumpAndSettle();
        expect(tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm)).enabled, isFalse);
        final emergencyFields = find.byType(TextField);
        await tester.enterText(emergencyFields.at(0), 'Cảnh báo an ninh cổng chính');
        await tester.enterText(emergencyFields.at(1), 'Tạm ngưng ra vào cổng A và giữ học sinh tại lớp.');
        await tester.pumpAndSettle();
        expect(tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm)).enabled, isTrue);
        Navigator.of(hostCtx).pop();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'GuardQrOtpTab & showGuardAcceptHandoverSheet validate blank QR/OTP inputs, dispatch OTP verify, and render handover slide confirm',
      (tester) async {
        await _setSurfaceSize(tester, const Size(430, 920));
        final gateBloc = _MockGuardGatePickupBloc();
        final safetyBloc = _MockGuardSafetyBloc();
        const qrOtpState = GuardGatePickupState(
          status: LoadStatus.success,
          segment: GuardGateSegment.qrAndOtp,
          otpChallenge: GuardPickupOtpChallenge(challengeId: 'chal-12', phoneLast4: '8899'),
        );
        when(() => gateBloc.state).thenReturn(qrOtpState);
        when(() => safetyBloc.state).thenReturn(const GuardSafetyState(status: LoadStatus.success));

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: BlocProvider<GuardGatePickupBloc>.value(
                value: gateBloc,
                child: const GuardQrOtpTab(state: qrOtpState),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tapping QR check with empty code shows validation error without dispatching GuardGateQrResolved.
        final buttons = find.byType(AppButton);
        await tester.tap(buttons.first);
        await tester.pumpAndSettle();
        verifyNever(() => gateBloc.add(any(that: isA<GuardGateQrResolved>())));

        // Entering valid QR code and OTP dispatches GuardGateQrResolved & GuardGateOtpVerified.
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'QR-STU-2026');
        await tester.tap(buttons.first);
        await tester.pumpAndSettle();
        verify(() => gateBloc.add(const GuardGateQrResolved('QR-STU-2026'))).called(1);

        await tester.enterText(fields.at(1), '654321');
        final verifyOtpBtn = find.byType(AppButton).at(1);
        await tester.ensureVisible(verifyOtpBtn);
        await tester.tap(verifyOtpBtn);
        await tester.pumpAndSettle();
        verify(() => gateBloc.add(const GuardGateOtpVerified(challengeId: 'chal-12', otp: '654321'))).called(1);

        // showGuardAcceptHandoverSheet renders LucianInlineAlert summary and enabled LucianSlideConfirm.
        final hostContext = tester.element(find.byType(Scaffold));
        unawaited(showGuardAcceptHandoverSheet(hostContext, bloc: safetyBloc, handover: _sampleHandoverPending));
        await tester.pumpAndSettle();
        expect(find.byType(LucianSlideConfirm), findsOneWidget);
        expect(tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm)).enabled, isTrue);
        Navigator.of(hostContext).pop();
        await tester.pumpAndSettle();
      },
    );
  });

  group('2. Personal Profile — Failure Branches, Stale-GET Cancellation & Unknown-Write Lock', () {
    test('PersonalProfileRepositoryImpl & UpdatePersonalProfile validate inputs and map 403 / timeout / malformed failures', () async {
      final api = _MockApiClient();
      final repo = PersonalProfileRepositoryImpl(api);
      final updateUseCase = UpdatePersonalProfile(repo, clock: () => _fixedClock);

      final shortName = await updateUseCase(const UpdatePersonalProfileInput(fullName: 'A'));
      expect(
        shortName.failureOrNull,
        isA<ValidationFailure>().having((f) => f.code, 'code', 'PROFILE_FULLNAME_INVALID'),
      );

      final futureBirth = await updateUseCase(
        const UpdatePersonalProfileInput(fullName: 'Nguyễn Thu Lan', birthDateKey: '2027-01-01'),
      );
      expect(
        futureBirth.failureOrNull,
        isA<ValidationFailure>().having((f) => f.code, 'code', 'PROFILE_BIRTHDATE_INVALID'),
      );

      when(() => api.get(ApiEndpoints.meProfile, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => <String, dynamic>{'data': <dynamic>[]});
      final malformed = await repo.getMyProfile();
      expect(malformed.failureOrNull, isA<MalformedResponseFailure>());

      when(() => api.put(ApiEndpoints.meProfile, body: any(named: 'body')))
          .thenThrow(const AppException(TimeoutFailure(isMutation: true)));
      final putTimeout = await updateUseCase(const UpdatePersonalProfileInput(fullName: 'Nguyễn Thu Lan'));
      expect(putTimeout.failureOrNull, isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue));
    });

    test(
      'PersonalProfileBloc cancels in-flight stale GET upon PUT submission and preserves content on refresh failure',
      () async {
        final mockRepo = _MockPersonalProfileRepo();
        final staleGetCompleter = Completer<Result<PersonalProfile>>();
        Cancellation? capturedGetCancel;

        when(() => mockRepo.getMyProfile(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          capturedGetCancel = inv.namedArguments[#cancellation] as Cancellation?;
          return staleGetCompleter.future;
        });

        final updatedProfile = PersonalProfile(
          userId: _sampleStaffProfile.userId,
          username: _sampleStaffProfile.username,
          role: _sampleStaffProfile.role,
          fullName: 'Nguyễn Thu Lan (Đã lưu PUT)',
          employee: _sampleStaffProfile.employee,
        );
        when(() => mockRepo.updateMyProfile(any())).thenAnswer((_) async => Result.success(updatedProfile));

        final bloc = PersonalProfileBloc(
          getProfile: GetPersonalProfile(mockRepo),
          updateProfile: UpdatePersonalProfile(mockRepo, clock: () => _fixedClock),
          clock: () => _fixedClock,
        );
        addTearDown(bloc.close);

        // Start slow GET, then submit PUT before GET finishes.
        bloc.add(const PersonalProfileStarted());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Nguyễn Thu Lan (Đã lưu PUT)')));
        await Future<void>.delayed(const Duration(milliseconds: 15));

        expect(capturedGetCancel?.isCancelled, isTrue);
        // Stale GET completes with older profile AFTER PUT succeeded — must NOT overwrite updatedProfile!
        staleGetCompleter.complete(const Result.success(_sampleStaffProfile));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(bloc.state.profile?.fullName, 'Nguyễn Thu Lan (Đã lưu PUT)');
        expect(bloc.state.submitStatus, SubmitStatus.success);

        // Refresh failure preserves existing profile instead of wiping to LoadStatus.failure.
        when(() => mockRepo.getMyProfile(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối tạm thời')));
        bloc.add(const PersonalProfileRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.profile?.fullName, 'Nguyễn Thu Lan (Đã lưu PUT)');
        expect(bloc.state.failure, isA<NetworkFailure>());
      },
    );

    testWidgets(
      'PersonalProfileView & PersonalProfileEditPage enforce 320dp+200% rendering, AppUnknownWriteState lock & Parent bank omission',
      (tester) async {
        await _setSurfaceSize(tester, const Size(320, 900));
        final profileBloc = _MockPersonalProfileBloc();
        when(() => profileBloc.state).thenReturn(
          PersonalProfileState(status: LoadStatus.success, profile: _sampleStaffProfile, lastUpdated: _fixedClock),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PersonalProfileBloc>.value(
              value: profileBloc,
              child: PersonalProfileView(key: UniqueKey()),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.light,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // PersonalProfileEditPage locks save button and shows AppUnknownWriteState on TimeoutFailure(isMutation: true).
        await _setSurfaceSize(tester, const Size(430, 920));
        when(() => profileBloc.state).thenReturn(
          const PersonalProfileState(
            status: LoadStatus.success,
            profile: _sampleParentProfile,
            submitStatus: SubmitStatus.failure,
            submitFailure: TimeoutFailure(isMutation: true, message: 'Chưa rõ kết quả lưu hồ sơ'),
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PersonalProfileBloc>.value(
              value: profileBloc,
              child: PersonalProfileEditPage(key: UniqueKey(), initial: _sampleParentProfile),
            ),
            locale: const Locale('en'),
            brightness: Brightness.dark,
            textScale: 1.25,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        await tester.scrollUntilVisible(find.byType(AppButton), 250, scrollable: find.byType(Scrollable).first);
        final lockedSaveBtn = tester.widget<AppButton>(find.byType(AppButton).last);
        expect(lockedSaveBtn.onPressed, isNull);

        // When cleared for Parent (employee == null), submitting keeps bankAccount == null.
        when(() => profileBloc.state)
            .thenReturn(const PersonalProfileState(status: LoadStatus.success, profile: _sampleParentProfile));
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<PersonalProfileBloc>.value(
              value: profileBloc,
              child: PersonalProfileEditPage(key: UniqueKey(), initial: _sampleParentProfile),
            ),
            locale: const Locale('vi'),
            brightness: Brightness.light,
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.byType(AppButton), 250, scrollable: find.byType(Scrollable).first);
        final saveBtn = find.byType(AppButton).last;
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        verify(
          () => profileBloc.add(
            any(that: isA<PersonalProfileSubmitted>().having((e) => e.input.bankAccount, 'bankAccount', isNull)),
          ),
        ).called(1);
      },
    );
  });

  group('3. Role-Boundary Invariants — Teacher Leave Read-Only & Parent Tuition Read-Only / Child Scope', () {
    setUp(() async {
      await sl.reset();
    });

    tearDown(() async {
      await sl.reset();
    });

    test('LeaveRequestRepositoryImpl rejects empty leaveId / classroomId and malformed attendance rows', () async {
      final api = _MockApiClient();
      final repo = LeaveRequestRepositoryImpl(api);

      final emptyCancel = await repo.cancelLeaveRequest('   ');
      expect(emptyCancel.failureOrNull, isA<ValidationFailure>().having((f) => f.code, 'code', 'INVALID_LEAVE_ID'));

      final emptyClass = await repo.getClassAttendanceStatuses(classroomId: '  ', dateKey: '2026-12-09');
      expect(emptyClass.failureOrNull, isA<ValidationFailure>().having((f) => f.code, 'code', 'INVALID_CLASSROOM_ID'));

      when(
        () => api.get(
          ApiEndpoints.attendanceByClass('cls-1'),
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => <String, dynamic>{
          'data': <String, dynamic>{'unexpected': true},
        },
      );
      final malformed = await repo.getClassAttendanceStatuses(classroomId: 'cls-1', dateKey: '2026-12-09');
      expect(malformed.failureOrNull, isA<MalformedResponseFailure>());
    });

    testWidgets(
      'TeacherLeaveRequestsPage & LeaveRequestCard strictly omit student leave approve/reject/cancel actions',
      (tester) async {
        const pendingLeave = LeaveRequest(
          id: 'lv-1',
          studentId: 'stu-1',
          studentName: 'Bé Nguyễn Gia Bảo',
          classroomId: 'cls-1',
          className: 'Mầm 1',
          requesterName: 'PH Phạm Quốc Nam',
          startDate: '2026-12-09',
          endDate: '2026-12-10',
          reason: 'Bé nghỉ khám sức khỏe định kỳ',
          status: 'pending',
        );

        // 1. LeaveRequestCard in teacher read-only mode at 320dp + 200% text scale renders cleanly with zero actions.
        await _setSurfaceSize(tester, const Size(320, 900));
        await tester.pumpWidget(
          _wrapTestApp(
            const Scaffold(
              body: SingleChildScrollView(
                child: LeaveRequestCard(item: pendingLeave, showStudent: true, showRequester: true),
              ),
            ),
            locale: const Locale('en'),
            brightness: Brightness.dark,
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AppButton), findsNothing);

        // 2. Full TeacherLeaveRequestsPage with pending student leave request + attendance cross-check has ZERO approve/reject/cancel buttons.
        await _setSurfaceSize(tester, const Size(390, 900));
        final classBloc = _MockClassSelectorBloc();
        final leaveBloc = _MockLeaveRequestListBloc();

        when(() => classBloc.state).thenReturn(
          const ClassSelectorState(
            status: LoadStatus.success,
            classrooms: [Classroom(id: 'cls-1', name: 'Mầm 1', studentCount: 22)],
            selectedId: 'cls-1',
          ),
        );
        when(() => leaveBloc.state).thenReturn(
          LeaveRequestListState(
            status: LoadStatus.success,
            classroomId: 'cls-1',
            canCancelPendingLeave: false,
            attendanceDateKey: '2026-12-09',
            attendanceByStudent: const {'stu-1': 'absent_permission'},
            lastUpdated: _fixedClock,
            allItems: const [pendingLeave],
          ),
        );
        sl.registerFactory<LeaveRequestListBloc>(() => leaveBloc);

        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<ClassSelectorBloc>.value(value: classBloc, child: const TeacherLeaveRequestsPage()),
            locale: const Locale('vi'),
            brightness: Brightness.light,
            textScale: 1.5,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Bé Nguyễn Gia Bảo'), findsOneWidget);

        // CRITICAL INVARIANT: Teacher NEVER has student leave approval, rejection, or parent-cancel actions.
        for (final forbiddenLabel in ['Duyệt đơn', 'Phê duyệt', 'Từ chối', 'Hủy đơn', 'Approve', 'Reject']) {
          expect(find.widgetWithText(AppButton, forbiddenLabel), findsNothing);
          expect(find.widgetWithText(TextButton, forbiddenLabel), findsNothing);
          expect(find.widgetWithText(FilledButton, forbiddenLabel), findsNothing);
        }
      },
    );

    test(
      'TuitionRepositoryImpl & TuitionDetailBloc block cross-child / cross-invoice leaks and spoofed route extras',
      () async {
        final api = _MockApiClient();
        final repo = TuitionRepositoryImpl(api);

        expect(
          (await repo.getStudentInvoices('  ')).failureOrNull,
          isA<ValidationFailure>().having((f) => f.code, 'code', 'EMPTY_STUDENT_ID'),
        );
        expect(
          (await repo.getInvoicePayments('')).failureOrNull,
          isA<ValidationFailure>().having((f) => f.code, 'code', 'EMPTY_INVOICE_ID'),
        );
        expect(
          (await repo.getPaymentReceipt(' ')).failureOrNull,
          isA<ValidationFailure>().having((f) => f.code, 'code', 'EMPTY_PAYMENT_ID'),
        );

        // Server returning an invoice belonging to stu-other for stu-1 MUST throw ForbiddenFailure(STUDENT_SCOPE_MISMATCH).
        when(() => api.get(ApiEndpoints.tuitionByStudent('stu-1'), cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => <String, dynamic>{
                'data': <dynamic>[
                  <String, dynamic>{
                    '_id': 'inv-leak',
                    'studentId': 'stu-other-child',
                    'period': '12-2026',
                    'totalAmount': 5000000,
                    'paidAmount': 0,
                    'status': 'unpaid',
                  },
                ],
              },
            );
        final leakedInvoices = await repo.getStudentInvoices('stu-1');
        expect(
          leakedInvoices.failureOrNull,
          isA<ForbiddenFailure>().having((f) => f.code, 'code', 'STUDENT_SCOPE_MISMATCH'),
        );

        // Server returning a payment belonging to inv-other for inv-1 MUST throw ForbiddenFailure(INVOICE_SCOPE_MISMATCH).
        when(() => api.get(ApiEndpoints.paymentsByInvoice('inv-1'), cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => <String, dynamic>{
                'data': <dynamic>[
                  <String, dynamic>{
                    '_id': 'pay-leak',
                    'invoiceId': 'inv-other',
                    'receiptNumber': 'PT-001',
                    'amount': 1000000,
                    'method': 'cash',
                  },
                ],
              },
            );
        final leakedPayments = await repo.getInvoicePayments('inv-1');
        expect(
          leakedPayments.failureOrNull,
          isA<ForbiddenFailure>().having((f) => f.code, 'code', 'INVOICE_SCOPE_MISMATCH'),
        );

        // TuitionDetailBloc (AUD-03 / PHX-10): spoofed route extra initialInvoice for stu-foreign is discarded!
        final mockTuitionRepo = _MockTuitionRepo();
        when(() => mockTuitionRepo.getStudentInvoices('stu-1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<TuitionInvoice>[]));
        final detailBloc = TuitionDetailBloc(
          getStudentInvoices: GetStudentInvoices(mockTuitionRepo),
          getInvoicePayments: GetInvoicePayments(mockTuitionRepo),
          getInvoiceAdjustments: GetInvoiceAdjustments(mockTuitionRepo),
          clock: () => _fixedClock,
        );
        addTearDown(detailBloc.close);

        const spoofedForeignExtra = TuitionInvoice(
          id: 'inv-foreign',
          studentId: 'stu-foreign',
          period: '12-2026',
          totalAmount: 6000000,
          paidAmount: 0,
          status: 'unpaid',
        );
        detailBloc.add(
          const TuitionDetailStarted(
            invoiceId: 'inv-foreign',
            initialInvoice: spoofedForeignExtra,
            studentId: 'stu-1',
            candidateStudentIds: ['stu-1'],
            revalidateInitial: true,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(detailBloc.state.status, LoadStatus.failure);
        expect(detailBloc.state.invoice, isNull);
        expect(detailBloc.state.failure, isA<NotFoundFailure>());
        verifyNever(() => mockTuitionRepo.getInvoicePayments(any(), cancellation: any(named: 'cancellation')));
      },
    );

    testWidgets(
      'Parent TuitionListPage & TuitionDetailPage are strictly read-only with zero payment/adjust/refund actions',
      (tester) async {
        await _setSurfaceSize(tester, const Size(390, 860));
        final childBloc = _MockChildSelectorBloc();
        final listBloc = _MockTuitionListBloc();
        final detailBloc = _MockTuitionDetailBloc();

        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(
            status: LoadStatus.success,
            children: [StudentSummary(id: 'stu-1', fullName: 'Bé Nguyễn Gia Bảo', className: 'Mầm 1')],
            selectedId: 'stu-1',
          ),
        );
        when(() => listBloc.state).thenReturn(
          TuitionListState(
            status: LoadStatus.success,
            studentId: 'stu-1',
            invoices: [_sampleUnpaidInvoice],
            lastUpdated: _fixedClock,
          ),
        );
        when(() => detailBloc.state).thenReturn(
          TuitionDetailState(
            status: LoadStatus.success,
            invoiceId: _sampleUnpaidInvoice.id,
            studentId: 'stu-1',
            invoice: _sampleUnpaidInvoice,
            paymentsStatus: LoadStatus.success,
            payments: const [
              TuitionPayment(
                id: 'pay-1',
                invoiceId: 'inv-12-2026',
                receiptNumber: 'PT-2026-001',
                amount: 2000000,
                method: 'bank_transfer',
              ),
            ],
            adjustmentsStatus: LoadStatus.empty,
            lastUpdated: _fixedClock,
          ),
        );

        sl.registerFactory<TuitionListBloc>(() => listBloc);
        sl.registerFactory<TuitionDetailBloc>(() => detailBloc);

        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<ChildSelectorBloc>.value(value: childBloc, child: const TuitionListPage()),
            locale: const Locale('vi'),
            brightness: Brightness.light,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        for (final forbiddenMutation in [
          'Thu tiền',
          'Ghi nhận thanh toán',
          'Điều chỉnh hóa đơn',
          'Hoàn tiền',
          'Tạo biểu phí',
          'Record payment',
          'Refund',
        ]) {
          expect(find.widgetWithText(AppButton, forbiddenMutation), findsNothing);
        }

        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<ChildSelectorBloc>.value(
              value: childBloc,
              child: TuitionDetailPage(invoiceId: _sampleUnpaidInvoice.id, initialInvoice: _sampleUnpaidInvoice),
            ),
            locale: const Locale('en'),
            brightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final forbiddenMutation in [
          'Record payment',
          'Adjust invoice',
          'Create refund',
          'Thu tiền',
          'Hoàn tiền',
        ]) {
          expect(find.widgetWithText(AppButton, forbiddenMutation), findsNothing);
        }
      },
    );
  });

  group('4. Staff Payroll, Timekeeping, Staff Tasks, Announcements & Feedback — Negative & Concurrency Suite', () {
    test(
      'StaffPayrollRepositoryImpl & MyPayrollBloc reject invalid periods and period-mismatched payroll slips',
      () async {
        final api = _MockApiClient();
        final repo = StaffPayrollRepositoryImpl(api);

        final badMonth = await repo.getMyPayroll(month: 13, year: 2026);
        expect(
          badMonth.failureOrNull,
          isA<ValidationFailure>().having((f) => f.code, 'code', 'INVALID_PAYROLL_PERIOD'),
        );

        final badYear = await repo.getMyPayroll(month: 12, year: 1999);
        expect(badYear.failureOrNull, isA<ValidationFailure>().having((f) => f.code, 'code', 'INVALID_PAYROLL_PERIOD'));

        when(
          () => api.get(
            ApiEndpoints.myPayroll,
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => <String, dynamic>{
            'data': <String, dynamic>{
              'month': 12,
              'year': 2026,
              'employee': <String, dynamic>{'_id': 'emp-1', 'fullName': 'Nguyễn Thu Lan'},
              'payroll': <String, dynamic>{
                '_id': 'slip-wrong-month',
                'month': 11,
                'year': 2026,
                'baseSalary': 12000000,
                'netSalary': 11500000,
              },
            },
          },
        );
        final mismatchedRepoRes = await repo.getMyPayroll(month: 12, year: 2026);
        expect(mismatchedRepoRes.failureOrNull, isA<MalformedResponseFailure>());

        // MyPayrollBloc defense-in-depth period mismatch check.
        final mockPayrollRepo = _MockStaffPayrollRepo();
        when(() => mockPayrollRepo.getMyPayroll(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => const Result.success(
                MyPayrollData(
                  employee: StaffEmployeeInfo(id: 'emp-1', fullName: 'Nguyễn Thu Lan'),
                  month: 12,
                  year: 2026,
                  payroll: PayrollSlip(
                    id: 'slip-11',
                    month: 11,
                    year: 2026,
                    baseSalary: 12000000,
                    netSalary: 11500000,
                    actualWorkDays: 22,
                    standardWorkDays: 22,
                  ),
                ),
              ),
            );
        final payrollBloc = MyPayrollBloc(GetMyPayroll(mockPayrollRepo), clock: () => _fixedClock);
        addTearDown(payrollBloc.close);
        payrollBloc.add(const MyPayrollRequested(month: 12, year: 2026));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(payrollBloc.state.status, LoadStatus.failure);
        expect(payrollBloc.state.failure, isA<MalformedResponseFailure>());
        expect(payrollBloc.state.payroll, isNull);
      },
    );

    test(
      'StaffTimekeepingRepositoryImpl & MyTimekeepingBloc enforce REASON_REQUIRED and optimistic version conflict',
      () async {
        final mockTkRepo = _MockStaffTimekeepingRepo();
        final tkBloc = MyTimekeepingBloc(
          getMyTimekeeping: GetMyTimekeeping(mockTkRepo),
          submitCorrection: SubmitTimekeepingCorrection(mockTkRepo),
          repository: mockTkRepo,
          clock: () => _fixedClock,
        );
        addTearDown(tkBloc.close);

        tkBloc.add(
          const TimekeepingCorrectionSubmitted(
            CorrectionRequestInput(
              workDate: '2026-12-09',
              adjustmentType: 'MISSING_CHECK_IN',
              requestedTime: '07:30',
              reason: '   ',
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(tkBloc.state.submitStatus, SubmitStatus.failure);
        expect(tkBloc.state.submitFailure, isA<ValidationFailure>().having((f) => f.code, 'code', 'REASON_REQUIRED'));
        verifyNever(() => mockTkRepo.submitCorrection(any()));

        final api = _MockApiClient();
        final tkRepoImpl = StaffTimekeepingRepositoryImpl(api);
        Map<String, Object?>? sentRespondBody;
        when(
          () => api.patch(
            ApiEndpoints.timesheetRespond('ts-12'),
            body: any(named: 'body'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) async {
          sentRespondBody = inv.namedArguments[#body] as Map<String, Object?>?;
          throw const AppException(
            ConflictFailure(code: 'VERSION_CONFLICT', message: 'Bảng công đã thay đổi phiên bản'),
          );
        });
        final conflictRes = await tkRepoImpl.respondTimesheet(
          id: 'ts-12',
          status: 'confirmed',
          note: '  Đồng ý ngày công  ',
          version: 4,
        );
        expect(sentRespondBody?['version'], 4);
        expect(sentRespondBody?['note'], 'Đồng ý ngày công');
        expect(conflictRes.failureOrNull, isA<ConflictFailure>().having((f) => f.code, 'code', 'VERSION_CONFLICT'));
      },
    );

    test('StaffTasksRepositoryImpl & StaffTasksBloc handle 403/malformed responses, discard stale filter response, preserve list on refresh error, and drop duplicate create', () async {
      final tasksApi = _MockApiClient();
      final tasksRepoImpl = StaffTasksRepositoryImpl(tasksApi);
      when(
        () => tasksApi.get(
          ApiEndpoints.principalTasks,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenThrow(const AppException(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));
      final forbiddenTasks = await tasksRepoImpl.listTasks(department: 'chef');
      expect(forbiddenTasks.failureOrNull, isA<ForbiddenFailure>());

      when(() => tasksApi.post(ApiEndpoints.principalTasks, body: any(named: 'body')))
          .thenAnswer((_) async => <String, dynamic>{'data': 'not-a-map'});
      final malformedTaskCreate = await tasksRepoImpl.createTask(title: 'Kiểm tra bếp', department: 'chef');
      expect(malformedTaskCreate.failureOrNull, isA<MalformedResponseFailure>());

      final mockTasksRepo = _MockStaffTasksRepo();
      final guardFilterCompleter = Completer<Result<List<PrincipalTask>>>();
      Cancellation? firstCancel;

      when(
        () => mockTasksRepo.listTasks(
          department: 'guard',
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return guardFilterCompleter.future;
      });

      const chefTask = PrincipalTask(
        id: 'tsk-chef-1',
        title: 'Kiểm tra mẫu lưu thức ăn 24h',
        description: 'Đối chiếu tủ mẫu trưa',
        department: 'chef',
        status: PrincipalTaskStatus.inProgress,
        priority: PrincipalTaskPriority.high,
      );
      when(
        () => mockTasksRepo.listTasks(
          department: 'chef',
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([chefTask]));

      final tasksBloc = StaffTasksBloc(mockTasksRepo);
      addTearDown(tasksBloc.close);

      tasksBloc.add(const StaffTasksLoaded(departmentFilter: 'guard'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      tasksBloc.add(const StaffTasksLoaded(departmentFilter: 'chef'));
      await Future<void>.delayed(const Duration(milliseconds: 15));

      expect(firstCancel?.isCancelled, isTrue);
      guardFilterCompleter.complete(
        const Result.success([
          PrincipalTask(
            id: 'tsk-guard-stale',
            title: 'Stale task',
            description: '',
            department: 'guard',
            status: PrincipalTaskStatus.pendingAcceptance,
            priority: PrincipalTaskPriority.normal,
          ),
        ]),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(tasksBloc.state.tasks, [chefTask]);

      // Duplicate StaffTaskCreated while in-flight is dropped by droppable() + submitting guard.
      final createCompleter = Completer<Result<PrincipalTask>>();
      when(
        () => mockTasksRepo.createTask(
          title: any(named: 'title'),
          department: any(named: 'department'),
          description: any(named: 'description'),
          assignedTo: any(named: 'assignedTo'),
          dueDate: any(named: 'dueDate'),
          priority: any(named: 'priority'),
        ),
      ).thenAnswer((_) => createCompleter.future);

      tasksBloc
        ..add(const StaffTaskCreated(title: 'Rà soát bếp', department: 'chef'))
        ..add(const StaffTaskCreated(title: 'Rà soát bếp', department: 'chef'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      createCompleter.complete(const Result.success(chefTask));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      verify(
        () => mockTasksRepo.createTask(
          title: any(named: 'title'),
          department: any(named: 'department'),
          description: any(named: 'description'),
          assignedTo: any(named: 'assignedTo'),
          dueDate: any(named: 'dueDate'),
          priority: any(named: 'priority'),
        ),
      ).called(1);

      // Refresh failure keeps chefTask on screen with LoadStatus.success + failure populated.
      when(
        () => mockTasksRepo.listTasks(
          department: 'chef',
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      tasksBloc.add(const StaffTasksRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(tasksBloc.state.status, LoadStatus.success);
      expect(tasksBloc.state.tasks, [chefTask]);
      expect(tasksBloc.state.failure, isA<NetworkFailure>());
    });

    test('Announcements & Feedback repositories block cross-classroom / cross-student leaks and form BLoCs drop duplicate submits', () async {
      final api = _MockApiClient();
      final annRepo = AnnouncementsRepositoryImpl(api);
      final fbRepo = FeedbackRepositoryImpl(api);

      // Cross-classroom announcement leak -> ForbiddenFailure
      when(
        () => api.get(
          ApiEndpoints.announcements,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => <String, dynamic>{
          'data': <dynamic>[
            <String, dynamic>{
              '_id': 'ann-leak',
              'classroomId': 'cls-foreign',
              'className': 'Lá 2',
              'title': 'Thông báo lớp khác',
              'content': 'Không thuộc lớp Mầm 1',
            },
          ],
        },
      );
      final leakedAnn = await annRepo.getAnnouncements(classroomId: 'cls-1');
      expect(leakedAnn.failureOrNull, isA<ForbiddenFailure>());

      // AnnouncementFormBloc validates classroom/title/content and drops duplicate submission.
      final mockAnnRepo = _MockAnnouncementsRepo();
      final annCompleter = Completer<Result<Announcement>>();
      when(
        () => mockAnnRepo.createAnnouncement(
          classroomId: any(named: 'classroomId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenAnswer((_) => annCompleter.future);

      final annFormBloc = AnnouncementFormBloc(CreateAnnouncement(mockAnnRepo));
      addTearDown(annFormBloc.close);

      annFormBloc.add(const AnnouncementSubmitted(classroomId: '  ', title: 'Hợp lệ', content: 'Nội dung'));
      await Future<void>.delayed(Duration.zero);
      expect(annFormBloc.state.failure, isA<ValidationFailure>().having((f) => f.code, 'code', 'CLASSROOM_REQUIRED'));

      annFormBloc.add(const AnnouncementSubmitted(classroomId: 'cls-1', title: '   ', content: 'Nội dung'));
      await Future<void>.delayed(Duration.zero);
      expect(annFormBloc.state.failure, isA<ValidationFailure>().having((f) => f.code, 'code', 'TITLE_INVALID'));

      annFormBloc
        ..add(const AnnouncementSubmitted(classroomId: 'cls-1', title: 'Lịch dã ngoại', content: 'Thứ Sáu tuần này'))
        ..add(const AnnouncementSubmitted(classroomId: 'cls-1', title: 'Lịch dã ngoại', content: 'Thứ Sáu tuần này'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      annCompleter.complete(
        const Result.success(
          Announcement(
            id: 'ann-1',
            classroomId: 'cls-1',
            className: 'Mầm 1',
            title: 'Lịch dã ngoại',
            content: 'Thứ Sáu tuần này',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(annFormBloc.state.status, SubmitStatus.success);
      verify(
        () => mockAnnRepo.createAnnouncement(classroomId: 'cls-1', title: 'Lịch dã ngoại', content: 'Thứ Sáu tuần này'),
      ).called(1);

      // Feedback empty studentId -> ValidationFailure, cross-student leak -> ForbiddenFailure.
      expect((await fbRepo.getFeedback(studentId: '   ')).failureOrNull, isA<ValidationFailure>());
      when(
        () => api.get(
          ApiEndpoints.parentFeedback,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => <String, dynamic>{
          'data': <dynamic>[
            <String, dynamic>{
              '_id': 'fb-leak',
              'studentId': 'stu-other',
              'subject': 'Góp ý của bé khác',
              'message': 'Nội dung góp ý rò rỉ',
              'category': 'general',
              'status': 'pending',
            },
          ],
        },
      );
      final leakedFb = await fbRepo.getFeedback(studentId: 'stu-1');
      expect(leakedFb.failureOrNull, isA<ForbiddenFailure>());

      // FeedbackFormBloc drops duplicate submit and clears unknown timeout state via FeedbackFormUnknownCleared.
      final mockFbRepo = _MockFeedbackRepo();
      when(() => mockFbRepo.submitFeedback(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      final fbFormBloc = FeedbackFormBloc(SubmitFeedback(mockFbRepo));
      addTearDown(fbFormBloc.close);

      fbFormBloc.add(
        const FeedbackSubmitted(
          FeedbackDraft(
            studentId: 'stu-1',
            category: FeedbackCategory.tuition,
            subject: 'Thắc mắc biên lai tháng 12',
            message: 'Nhờ nhà trường kiểm tra giúp biên lai chuyển khoản ngày 08/12.',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(fbFormBloc.state.status, SubmitStatus.failure);
      expect(fbFormBloc.state.failure, isA<TimeoutFailure>());

      fbFormBloc.add(const FeedbackFormUnknownCleared());
      await Future<void>.delayed(Duration.zero);
      expect(fbFormBloc.state.status, SubmitStatus.idle);
      expect(fbFormBloc.state.failure, isNull);
    });
  });

  group('5. All-28-Features / 7-Role RouteGuard, Module Gate & Request-ID Sanitization Matrix', () {
    test('Admin & SuperAdmin are rejected to /unsupported-role while all 7 mobile roles enforce cross-role & module boundaries', () {
      // 1. admin & superadmin always map to UserRole.unsupported and lock to /unsupported-role (except legal pages).
      expect(UserRole.fromApi('admin'), UserRole.unsupported);
      expect(UserRole.fromApi('superadmin'), UserRole.unsupported);

      final adminAuth = _authenticatedFor(role: UserRole.unsupported, rawRole: 'admin');
      expect(resolveRedirect(adminAuth, '/principal/home'), AppPaths.unsupportedRole);
      expect(resolveRedirect(adminAuth, AppPaths.privacy), isNull);
      expect(resolveRedirect(adminAuth, AppPaths.terms), isNull);

      // 2. Cross-role route isolation across all 7 mobile roles.
      final parentAuth = _authenticatedFor(role: UserRole.parent);
      final teacherAuth = _authenticatedFor(role: UserRole.teacher);
      final principalAuth = _authenticatedFor(role: UserRole.principal);
      final chefAuth = _authenticatedFor(role: UserRole.chef);
      final accountantAuth = _authenticatedFor(role: UserRole.accountant);
      final hrAuth = _authenticatedFor(role: UserRole.hr);
      final guardAuth = _authenticatedFor(role: UserRole.guard);
      final nurseSupportAuth = _authenticatedFor(role: UserRole.guard, position: 'nurse');

      expect(resolveRedirect(parentAuth, '/accountant/tuition'), startsWith(AppPaths.parentPrefix));
      expect(resolveRedirect(teacherAuth, '/principal/reports'), startsWith(AppPaths.teacherPrefix));
      expect(resolveRedirect(principalAuth, '/hr/payroll'), startsWith(AppPaths.principalPrefix));
      expect(resolveRedirect(chefAuth, '/parent/tuition'), startsWith(AppPaths.chefPrefix));
      expect(resolveRedirect(accountantAuth, '/principal/operations'), startsWith(AppPaths.accountantPrefix));
      expect(resolveRedirect(hrAuth, '/accountant/cashbook'), startsWith(AppPaths.hrPrefix));
      expect(resolveRedirect(guardAuth, '/teacher/students'), startsWith(AppPaths.guardPrefix));

      // 3. Role subpath & sub-position boundaries (SEC-03 / HN9-013).
      expect(resolveRedirect(nurseSupportAuth, '/guard/gate'), startsWith(AppPaths.guardPrefix));
      expect(resolveRedirect(nurseSupportAuth, '/guard/logs'), startsWith(AppPaths.guardPrefix));
      expect(resolveRedirect(nurseSupportAuth, '/guard/safety'), startsWith(AppPaths.guardPrefix));
      expect(resolveRedirect(principalAuth, '/principal/staff-leave/new'), startsWith(AppPaths.principalPrefix));
      expect(resolveRedirect(accountantAuth, '/accountant/chat'), startsWith(AppPaths.accountantPrefix));
      expect(resolveRedirect(teacherAuth, '/teacher/chat', chatEnabled: false), isNotNull);
      expect(resolveRedirect(parentAuth, '/parent/messages/conv-1', chatEnabled: false), AppPaths.moduleUnavailable);

      // 4. Disabled TenantModules redirect standalone deep links across feature domains to /module-unavailable.
      final parentNoFinanceOrFeedback = _authenticatedFor(
        role: UserRole.parent,
        moduleGateConfigured: true,
        enabledModules: const [TenantModules.students, TenantModules.attendance],
      );
      expect(resolveRedirect(parentNoFinanceOrFeedback, '/parent/tuition/inv-1'), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parentNoFinanceOrFeedback, '/parent/feedback'), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parentNoFinanceOrFeedback, '/parent/pickups/new'), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parentNoFinanceOrFeedback, '/parent/menu'), AppPaths.moduleUnavailable);

      final teacherMinimalModules = _authenticatedFor(
        role: UserRole.teacher,
        moduleGateConfigured: true,
        enabledModules: const [TenantModules.attendance],
      );
      expect(resolveRedirect(teacherMinimalModules, '/teacher/care/history'), AppPaths.moduleUnavailable);
      expect(resolveRedirect(teacherMinimalModules, '/teacher/timekeeping'), AppPaths.moduleUnavailable);
      expect(resolveRedirect(teacherMinimalModules, '/teacher/my-payroll'), AppPaths.moduleUnavailable);
      expect(resolveRedirect(teacherMinimalModules, '/teacher/tasks'), AppPaths.moduleUnavailable);
    });

    test(
      'Failure.sanitizeRequestId strips JWT-like prefixes, phone numbers, 12-digit CCCD, emails & overlong values',
      () {
        expect(Failure.sanitizeRequestId('req-20261209-hoa-nang:01'), 'req-20261209-hoa-nang:01');
        expect(Failure.sanitizeRequestId('   '), isNull);
        expect(Failure.sanitizeRequestId('${'ey'}J.synthetic.token'), isNull);
        expect(Failure.sanitizeRequestId('req-0900000000'), isNull);
        expect(Failure.sanitizeRequestId('000000000000'), isNull);
        expect(Failure.sanitizeRequestId('user@school.invalid'), isNull);
        expect(Failure.sanitizeRequestId('a' * 65), isNull);
      },
    );
  });
}
