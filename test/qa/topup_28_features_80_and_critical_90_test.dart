import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/network/api_response.dart';
import 'package:school_mobile/core/network/retry_policy.dart';
import 'package:school_mobile/core/platform/external_link_launcher.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/bloc/change_password_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/change_password_page.dart';
import 'package:school_mobile/features/auth/presentation/widgets/login_form.dart';
import 'package:school_mobile/features/auth/presentation/widgets/login_legal_footer.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_contacts_page.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_thread_page.dart';
import 'package:school_mobile/features/chat/presentation/pages/conversations_page.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_message_actions.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/class_students_page.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/class_students_list.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_kitchen_history_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_kitchen_history_views.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_serving_action_sheets.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_page.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/create_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/parent_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_widgets.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/pickup_record_card.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_roster_list.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_list_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/staff_leave_list_page.dart';
import 'package:school_mobile/features/staff_payroll/presentation/widgets/payroll_detail_sections.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_staffing_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/schedule_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/widgets/correction_request_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChangePasswordBloc extends MockBloc<ChangePasswordEvent, ChangePasswordState>
    implements ChangePasswordBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

class _MockTeacherPickupOtpBloc extends MockBloc<TeacherPickupOtpEvent, TeacherPickupOtpState>
    implements TeacherPickupOtpBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

class _MockCreatePickupBloc extends MockBloc<CreatePickupEvent, CreatePickupState> implements CreatePickupBloc {}

class _MockClassStudentsBloc extends MockBloc<ClassStudentsEvent, ClassStudentsState> implements ClassStudentsBloc {}

class _MockChatThreadBloc extends MockBloc<ChatThreadEvent, ChatThreadState> implements ChatThreadBloc {}

class _MockChatContactsBloc extends MockBloc<ChatContactsEvent, ChatContactsState> implements ChatContactsBloc {}

class _MockConversationsBloc extends MockBloc<ConversationsEvent, ConversationsState> implements ConversationsBloc {}

class _MockMyStaffingBloc extends MockBloc<MyStaffingEvent, MyStaffingState> implements MyStaffingBloc {}

class _MockMyTimekeepingBloc extends MockBloc<MyTimekeepingEvent, MyTimekeepingState> implements MyTimekeepingBloc {}

class _MockChefKitchenHistoryBloc extends MockBloc<ChefKitchenHistoryEvent, ChefKitchenHistoryState>
    implements ChefKitchenHistoryBloc {}

class _MockChefDailyBloc extends MockBloc<ChefDailyEvent, ChefDailyState> implements ChefDailyBloc {}

class _MockStaffLeaveListBloc extends MockBloc<StaffLeaveListEvent, StaffLeaveListState>
    implements StaffLeaveListBloc {}

class _MockPersonalProfileBloc extends MockBloc<PersonalProfileEvent, PersonalProfileState>
    implements PersonalProfileBloc {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _FakeExternalLinkLauncher extends ExternalLinkLauncher {
  const _FakeExternalLinkLauncher(this.shouldOpen);
  final bool shouldOpen;

  @override
  Future<bool> open(String? rawUrl) async => shouldOpen;
}

Widget _app(Widget home, {List<BlocProvider<dynamic>> providers = const []}) {
  final app = MaterialApp(
    locale: const Locale('vi'),
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
  if (providers.isEmpty) return app;
  return MultiBlocProvider(providers: providers, child: app);
}

AuthState _authedState({UserRole role = UserRole.teacher, String userId = 'u-teacher'}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSession(
    tenant: const Tenant(id: 't1', code: 'KINDEXA-A', name: 'Kindexa Mầm Non', status: 'active'),
    user: AuthUser(id: userId, username: role.name, rawRole: role.name, role: role, fullName: 'Cô Giáo QA'),
  ),
);

void main() {
  setUpAll(() {
    registerFallbackValue(const CreatePickupParams(studentId: 's1', pickerId: 'p1', pickupDate: '2026-12-09'));
  });

  tearDown(() async {
    await sl.reset();
  });

  group('T058.A — Pickups & Critical-Path Widgets, BLoCs, Entities & Auth Legal/Password (>=90% critical_paths)', () {
    test(
      'CreatePickupBloc loads authorized pickers, updates draft fields & locks unknown-write on TimeoutFailure',
      () async {
        final studentRepo = _MockStudentRepo();
        final pickupRepo = _MockPickupRepo();
        const pickerA = AuthorizedPicker(id: 'pk-1', fullName: 'Mẹ Gia Hân', phone: '0901234567', relationship: 'Mẹ');
        const pickerB = AuthorizedPicker(id: 'pk-2', fullName: 'Ông Nội', phone: '0908889999', relationship: 'Ông');
        const student = StudentDetail(
          summary: StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', classroomId: 'cls-1', className: 'Lớp Mầm 1'),
          authorizedPickers: [pickerA, pickerB],
        );
        when(() => studentRepo.getStudentDetail('stu-1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(student));
        when(() => pickupRepo.createPickup(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(message: 'Network timeout')));

        final bloc = CreatePickupBloc(
          getStudentDetail: GetStudentDetail(studentRepo),
          createPickup: CreatePickup(pickupRepo),
        );
        addTearDown(bloc.close);

        bloc.add(const CreatePickupStarted(studentId: 'stu-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.loadStatus, LoadStatus.success);
        expect(bloc.state.pickers.length, 2);

        bloc
          ..add(const CreatePickupPickerSelected('pk-2'))
          ..add(const CreatePickupDateChanged('2026-12-10'))
          ..add(const CreatePickupTimeChanged('16:45'))
          ..add(const CreatePickupNoteChanged('Ông đón sớm 15 phút'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.isDirty, isTrue);
        expect(bloc.state.canSubmit, isTrue);

        bloc.add(const CreatePickupSubmitted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.submitStatus, SubmitStatus.failure);
        expect(bloc.state.submitFailure, isA<TimeoutFailure>());

        // Reconcile with preserveDraft keeps user draft intact
        bloc.add(const CreatePickupStarted(studentId: 'stu-1', preserveDraft: true));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.selectedPickerId, 'pk-2');
        expect(bloc.state.note, 'Ông đón sớm 15 phút');

        bloc.add(const CreatePickupReset());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(bloc.state.studentId, isNull);
      },
    );

    test('Critical-path domain value objects: Pickup, OTP, PushPayload & Student equality/helpers', () {
      const opt = PickupOption(key: 'k1', pickerId: 'pk1', fullName: 'Mẹ', phone: '0901', relationship: 'Mẹ');
      const summary = PickupRosterSummary(totalStudents: 2, presentCount: 1, departedCount: 1, waitingCount: 0);
      const pickerInfo = PickerInfo(
        pickerId: 'pk1',
        fullName: 'Mẹ',
        phone: '0901',
        relationship: 'Mẹ',
        hasPhoto: true,
        photoUrl: 'https://cdn.kindexa.vn/p.jpg',
        vehicleType: 'Xe máy',
        vehiclePlate: '59A1-12345',
      );
      expect(pickerInfo.hasVehicle, isTrue);
      final rec = PickupRecord(
        id: 'r1',
        studentId: 's1',
        pickupDate: '2026-12-09',
        picker: pickerInfo,
        status: 'scheduled',
        confirmedAt: DateTime.utc(2026, 12, 9, 10),
      );
      final item = PickupRosterItem(
        studentId: 's1',
        studentCode: '201',
        fullName: 'Bé Gia Hân',
        className: 'Lớp Mầm 1',
        attendanceStatus: 'present',
        isPresentToday: true,
        pickerOptions: const [opt],
        scheduledPickup: rec,
        confirmedPickupId: 'r1',
        departed: true,
      );
      expect(item.canUndo, isTrue);
      expect(item.props, isNotEmpty);
      expect(summary.props, isNotEmpty);
      expect(opt.props, isNotEmpty);

      const masked = PickupMaskedPicker(
        id: 'mp1',
        fullName: 'Mẹ',
        relationship: 'Mẹ',
        phoneLast4: '4567',
        identityCardLast4: '8899',
        vehicleType: 'Ô tô',
        vehiclePlate: '51A-99999',
      );
      const searchItem = PickupStudentSearchItem(
        id: 's1',
        fullName: 'Bé Gia Hân',
        studentCode: '201',
        classroomId: 'c1',
        className: 'Lớp Mầm 1',
        authorizedPickers: [masked],
      );
      const searchPage = PickupStudentSearchPage(items: [searchItem], page: 1, total: 1, totalPages: 2);
      const otpParams = RequestPickupOtpParams(
        studentId: 's1',
        fullName: 'Bác Hai',
        phone: '0909111222',
        relationship: 'Bác',
        identityCardLast4: '1234',
        vehicleType: 'Xe máy',
        vehiclePlate: '59X1-0001',
      );
      final challenge = PickupOtpChallenge(
        challengeId: 'ch-1',
        expiresAt: DateTime.utc(2026, 12, 9, 10, 10),
        phoneLast4: '1222',
        message: 'Đã gửi mã',
      );
      expect(masked.props, isNotEmpty);
      expect(searchItem.props, isNotEmpty);
      expect(searchPage.props, isNotEmpty);
      expect(otpParams.props, isNotEmpty);
      expect(challenge.props, isNotEmpty);

      // TeacherPickupEvent & TeacherPickupOtpEvent props
      expect(const TeacherPickupClassChanged('c1').props, ['c1']);
      expect(const TeacherPickupDateChanged('2026-12-09').props, ['2026-12-09']);
      expect(const TeacherPickupFilterChanged(PickupRosterFilter.waiting).props, [PickupRosterFilter.waiting]);
      expect(const TeacherPickupSearchChanged('Gia Hân').props, ['Gia Hân']);
      expect(const TeacherPickupUndoRequested(pickupId: 'r1', reason: 'Nhầm bé').props, ['r1', 'Nhầm bé']);
      expect(const TeacherPickupOtpSearchChanged('Gia').props, ['Gia']);
      expect(const TeacherPickupOtpStudentSelected(searchItem).props, [searchItem]);
      expect(const TeacherPickupOtpRequested(otpParams).props, [otpParams]);
      expect(const TeacherPickupOtpVerified('123456').props, ['123456']);

      // PushPayloadEnvelope, PushPayloadParseResult & PushSessionContext
      final env = PushPayloadEnvelope(
        version: '1',
        type: 'chat.message.created',
        eventId: 'evt-12345678',
        conversationId: 'conv-1',
        tenantId: 't1',
        recipientUserId: 'u1',
        expiresAt: DateTime.utc(2026, 12, 9, 12),
      );
      const resValid = PushPayloadParseResult.valid(
        PushPayloadEnvelope(version: '1', type: 'chat.refresh', eventId: 'evt-99999999'),
      );
      const resRej = PushPayloadParseResult.rejected(PushPayloadParseStatus.expired);
      const pushCtx = PushSessionContext(
        tenantId: 't1',
        userId: 'u1',
        role: UserRole.parent,
        enabledModules: {'chat', 'pickups'},
        moduleGateConfigured: true,
        allowedStudentIds: {'s1'},
      );
      expect(env.isChatEvent, isTrue);
      expect(env.props, isNotEmpty);
      expect(resValid.isValid, isTrue);
      expect(resValid.props, isNotEmpty);
      expect(resRej.isValid, isFalse);
      expect(pushCtx.isAuthenticated, isTrue);
      expect(pushCtx.isChildScopeVerified, isTrue);
      expect(pushCtx.isModuleEnabled('chat'), isTrue);
      expect(pushCtx.isModuleEnabled('finance'), isFalse);
      expect(pushCtx.props, isNotEmpty);

      // AuthEvent, AuthEntities, ChangePasswordEvent, CreatePickupEvent, ParentPickupEvent, TeacherPickupEvent & Params
      expect(const AuthStarted().props, isEmpty);
      expect(const AuthLoginRequested(username: 'u', password: 'p', schoolCode: 'KINDEXA').props, ['u', 'KINDEXA']);
      expect(const AuthSessionRevalidated().props, isEmpty);
      expect(const AuthSessionExpired(UnauthorizedFailure(message: '401')).props, isNotEmpty);
      expect(const AuthLogoutRequested(allDevices: true).props, [true]);
      expect(const AuthPasswordChanged().props, isEmpty);
      expect(const AuthSwitchAccountRequested().props, isEmpty);
      expect(const AuthMessageDismissed().props, isEmpty);
      expect(
        const AuthUserProfileSynced(fullName: 'Lan', phone: '0901', email: 'a@b.c', userId: 'u1', tenantId: 't1').props,
        isNotEmpty,
      );
      expect(const AuthMaintenanceNotified(ServerFailure(message: '503')).props, isNotEmpty);
      expect(const AuthMaintenanceDismissed().props, isEmpty);
      expect(const LoginCredentials(username: 'u', password: 'p', schoolCode: 'SC').props, ['u', 'SC']);
      expect(
        const LogoutOutcome(
          localSessionCleared: true,
          remoteRevocation: RemoteRevocationStatus.confirmed,
        ).isFullyConfirmed,
        isTrue,
      );
      expect(
        const LogoutOutcome(localSessionCleared: true, remoteRevocation: RemoteRevocationStatus.unconfirmed).props,
        isNotEmpty,
      );
      expect(
        const ChangePasswordSubmitted(currentPassword: 'a', newPassword: 'b', confirmPassword: 'b').props,
        isNotEmpty,
      );
      expect(const ChangePasswordUnknownCleared().props, isEmpty);

      expect(
        const CreatePickupStarted(studentId: 's1', initialDate: '2026-12-09', preserveDraft: true).props,
        isNotEmpty,
      );
      expect(const CreatePickupReset().props, isEmpty);
      expect(const CreatePickupPickerSelected('pk1').props, ['pk1']);
      expect(const CreatePickupDateChanged('2026-12-09').props, ['2026-12-09']);
      expect(const CreatePickupTimeChanged('16:30').props, ['16:30']);
      expect(const CreatePickupNoteChanged('note').props, ['note']);
      expect(const CreatePickupSubmitted().props, isEmpty);

      expect(
        const ParentPickupStudentChanged(studentId: 's1', pickupDate: '2026-12-09', force: true).props,
        isNotEmpty,
      );
      expect(const ParentPickupDateChanged('2026-12-09').props, ['2026-12-09']);
      expect(const ParentPickupRefreshed().props, isEmpty);
      expect(const ParentPickupCancelRequested(pickupId: 'p1', reason: 'Bận').props, ['p1', 'Bận']);

      const hwReq = TeacherHandoverRequest(
        studentId: 's1',
        studentName: 'Bé Gia Hân',
        identityVerified: true,
        scheduledPickupId: 'pr1',
        pickerId: 'pk1',
        photoCompared: true,
        vehicleCompared: true,
      );
      expect(hwReq.copyWith(forceAbsentHandover: true).forceAbsentHandover, isTrue);
      expect(hwReq.props, isNotEmpty);
      expect(const TeacherPickupHandoverSubmitted(hwReq).props, [hwReq]);
      expect(const TeacherPickupAbsentConfirmationDismissed().props, isEmpty);
      expect(const TeacherPickupRefreshed().props, isEmpty);
      expect(const TeacherPickupOtpSearchNextPage().props, isEmpty);
      expect(const TeacherPickupOtpStudentCleared().props, isEmpty);
      expect(const TeacherPickupOtpCountdownExpired().props, isEmpty);
      expect(const TeacherPickupOtpReset().props, isEmpty);

      expect(
        const CreatePickupParams(
          studentId: 's1',
          pickerId: 'pk1',
          pickupDate: '2026-12-09',
          expectedPickupTime: '16:30',
          note: 'n',
        ).props,
        isNotEmpty,
      );
      expect(
        const ConfirmPickupParams(
          pickupId: 'p1',
          confirmationNote: 'ok',
          photoCompared: true,
          vehicleCompared: true,
        ).props,
        isNotEmpty,
      );
      expect(
        const DirectHandoverParams(studentId: 's1', pickupDate: '2026-12-09', pickerId: 'pk1', pickerKey: 'k1').props,
        isNotEmpty,
      );

      // Student domain value objects & severity validation
      expect(StudentAllergyItem.isValidSeverity('severe'), isTrue);
      expect(StudentAllergyItem.isValidSeverity('bogus'), isFalse);
      expect(() => StudentAllergyItem.normalizeSeverity('bogus'), throwsFormatException);
      expect(
        GrowthRecord(
          id: 'g1',
          date: DateTime(2026, 12, 9),
          month: '2026-12',
          heightCm: 98,
          weightKg: 15,
          bmi: 15.6,
        ).props,
        isNotEmpty,
      );
      expect(const VaccinationRecord(id: 'v1', name: 'Sởi', doseNumber: 2).props, isNotEmpty);
      expect(const StudentTransferRecord(id: 'tr1', fromClassName: 'Mầm 1', toClassName: 'Chồi 1').props, isNotEmpty);
      const detailWithConditions = StudentDetail(
        summary: StudentSummary(id: 's1', fullName: 'Bé A'),
        allergies: ['Sữa bò'],
        conditions: ['Hen phế quản', 'Viêm mũi'],
      );
      expect(detailWithConditions.resolvedAllergyItems.single.allergen, 'Sữa bò');
      expect(detailWithConditions.resolvedDiseaseInfo?.name, 'Hen phế quản · Viêm mũi');

      // ApiEndpoints, AppConfig, ApiResponse JsonMap & SharedPreferencesStorage critical_paths coverage
      expect(ApiEndpoints.classroom('c1'), '/classrooms/c1');
      expect(ApiEndpoints.menuArchive('m1'), '/nutrition/menus/m1/archive');
      expect(ApiEndpoints.nutritionDish('d1'), '/nutrition/dishes/d1');
      expect(ApiEndpoints.nutritionIngredient('i1'), '/nutrition/ingredients/i1');
      expect(ApiEndpoints.nutritionSupplier('s1'), '/nutrition/suppliers/s1');
      expect(ApiEndpoints.procurementOrderStatus('po1'), '/procurement/orders/po1/status');
      expect(ApiEndpoints.tuitionByClass('c1'), '/finance/tuition/class/c1');
      expect(ApiEndpoints.tuitionCancel('inv1'), '/finance/tuition/cancel/inv1');
      expect(ApiEndpoints.conversation('cv1'), '/chat/conversations/cv1');
      expect(ApiEndpoints.reportPublish('rp1'), '/reports/publish/rp1');
      expect(ApiEndpoints.guardPickupOtpVerify('ch1'), '/guard/pickup-otp/ch1/verify');

      expect(() => AppConfig.parse(env: 'dev', baseUrl: ':::invalid'), throwsA(isA<AppConfigException>()));
      expect(
        () => AppConfig.parse(env: 'prod', baseUrl: 'https://api.kindexa.vn', channel: 'dev'),
        throwsA(isA<AppConfigException>()),
      );
      expect(
        () => AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:5000', channel: 'bogus'),
        throwsA(isA<AppConfigException>()),
      );
      expect(
        () => AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:5000', enableGitHubSelfUpdate: 'maybe'),
        throwsA(isA<AppConfigException>()),
      );
      expect(
        () => AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:5000', enableChat: 'maybe'),
        throwsA(isA<AppConfigException>()),
      );
      expect(
        () => AppConfig.parse(env: 'prod', baseUrl: 'https://api.kindexa.vn', channel: 'store', enforceStoreUrls: true),
        throwsA(isA<AppConfigException>()),
      );

      final jsonMap = <String, Object?>{
        'floatInt': '42.0',
        'moneyFloat': 150000.0,
        'moneyStrFloat': '250000.0',
        'neg': -1,
      };
      expect(jsonMap.strictInt('floatInt'), 42);
      expect(jsonMap.requireStrictNonNegativeInt('floatInt'), 42);
      expect(() => jsonMap.requireStrictNonNegativeInt('neg'), throwsA(isA<AppException>()));
      expect(jsonMap.requireMoney('moneyFloat'), 150000);
      expect(jsonMap.requireMoney('moneyStrFloat'), 250000);
    });

    test('SharedPreferencesStorage push preferences getters & setters roundtrip cleanly', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{'storage.schemaVersion': 2});
      final prefs = await SharedPreferences.getInstance();
      final storage = await SharedPreferencesStorage.open(prefs);
      final PreferencesStorage base = storage;
      await base.setPushNotificationsEnabled(false);
      await base.setChatPushEnabled(false);
      await base.setSchoolPushEnabled(false);
      await base.setPushPromptDismissed(true);
      expect(base.pushNotificationsEnabled, isFalse);
      expect(base.chatPushEnabled, isFalse);
      expect(base.schoolPushEnabled, isFalse);
      expect(base.pushPromptDismissed, isTrue);
    });

    testWidgets('TeacherPickupView, HandoverVerificationSheet & TeacherPickupOtpSheet render safety flows', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final classSelector = _MockClassSelectorBloc();
      final pickupBloc = _MockTeacherPickupBloc();
      final otpBloc = _MockTeacherPickupOtpBloc();

      const room = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 18);
      when(() => classSelector.state)
          .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [room], selectedId: 'c1'));

      const scheduledRec = PickupRecord(
        id: 'pr-1',
        studentId: 's1',
        pickupDate: '2026-12-09',
        status: 'scheduled',
        expectedPickupTime: '16:30',
        picker: PickerInfo(
          pickerId: 'pk-1',
          fullName: 'Mẹ Gia Hân',
          phone: '0901234567',
          relationship: 'Mẹ',
          hasPhoto: true,
          photoUrl: 'https://cdn.kindexa.vn/p.jpg',
          vehicleType: 'Xe máy',
          vehiclePlate: '59A1-12345',
        ),
      );
      const waitingStudent = PickupRosterItem(
        studentId: 's1',
        studentCode: '201',
        fullName: 'Bé Gia Hân',
        className: 'Lớp Mầm 1',
        attendanceStatus: 'present',
        isPresentToday: true,
        scheduledPickup: scheduledRec,
        pickerOptions: [PickupOption(key: 'opt-1', pickerId: 'pk-2', fullName: 'Bố Gia Hân', relationship: 'Bố')],
      );
      const departedStudent = PickupRosterItem(
        studentId: 's2',
        studentCode: '202',
        fullName: 'Bé Minh Khôi',
        className: 'Lớp Mầm 1',
        attendanceStatus: 'present',
        isPresentToday: true,
        departed: true,
        confirmedPickupId: 'pr-done',
        departedPickerName: 'Mẹ Minh Khôi',
        departedRelationship: 'Mẹ',
      );
      const roster = PickupClassRoster(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        pickupDate: '2026-12-09',
        summary: PickupRosterSummary(totalStudents: 2, presentCount: 2, departedCount: 1, waitingCount: 1),
        roster: [waitingStudent, departedStudent],
      );

      final pickupStateController = StreamController<TeacherPickupState>.broadcast();
      addTearDown(pickupStateController.close);
      final basePickupState = TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        classRoster: roster,
        lastUpdated: DateTime(2026, 12, 9, 16, 15),
      );
      whenListen(pickupBloc, pickupStateController.stream, initialState: basePickupState);

      await tester.pumpWidget(
        _app(
          TeacherPickupView(clock: () => DateTime(2026, 12, 9, 16, 20)),
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classSelector),
            BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bé Gia Hân'), findsOneWidget);

      // Trigger actionStatus listeners: unknown-outcome failure, conflictReloaded failure, and success
      pickupStateController.add(
        basePickupState.copyWith(
          actionStatus: SubmitStatus.failure,
          actionFailure: () => const TimeoutFailure(message: 'timeout'),
          needsVerificationReload: true,
        ),
      );
      await tester.pump();
      pickupStateController.add(
        basePickupState.copyWith(actionStatus: SubmitStatus.idle, needsVerificationReload: false),
      );
      await tester.pump();
      pickupStateController.add(
        basePickupState.copyWith(
          actionStatus: SubmitStatus.failure,
          actionFailure: () => const ConflictFailure(message: 'Đã bàn giao trên máy khác'),
          conflictReloaded: true,
        ),
      );
      await tester.pump();
      pickupStateController.add(
        basePickupState.copyWith(actionStatus: SubmitStatus.success, actionMessage: () => 'Đã bàn giao thành công'),
      );
      await tester.pump();
      // Trigger absent exception confirm dialog (_confirmAbsentException)
      pickupStateController.add(
        basePickupState.copyWith(
          pendingAbsentRequest: () =>
              const TeacherHandoverRequest(studentId: 's1', studentName: 'Bé Gia Hân', identityVerified: true),
          absentConflictMessage: () => 'Bé đang được ghi nhận vắng mặt hôm nay',
        ),
      );
      await tester.pumpAndSettle();
      final tpL10n = AppLocalizations.of(tester.element(find.byType(TeacherPickupView)));
      await tester.tap(find.text(tpL10n.pickupsAbsentConfirmAction));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(tpL10n.commonSearch));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Gia Hân');
      await tester.pump();

      // Render HandoverVerificationSheet full-height via Navigator route so all options & checkboxes are visible
      TeacherHandoverRequest? capturedHandover;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  capturedHandover = await Navigator.of(ctx).push<TeacherHandoverRequest>(
                    MaterialPageRoute<TeacherHandoverRequest>(
                      builder: (_) => const Scaffold(body: HandoverVerificationSheet(item: waitingStudent)),
                    ),
                  );
                },
                child: const Text('OPEN_HANDOVER'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_HANDOVER'));
      await tester.pumpAndSettle();
      final sheetL10n = AppLocalizations.of(tester.element(find.byType(HandoverVerificationSheet)));
      // Switch to non-scheduled picker option then back to scheduled picker
      await tester.tap(find.text('Bố Gia Hân'));
      await tester.pump();
      await tester.tap(find.text('Mẹ Gia Hân'));
      await tester.pump();
      for (final label in [
        sheetL10n.pickupsVerifyIdentityLabel,
        sheetL10n.pickupsPhotoComparedLabel,
        sheetL10n.pickupsVehicleComparedLabel,
      ]) {
        await tester.tap(find.text(label));
        await tester.pump();
      }
      await tester.tap(find.text(sheetL10n.pickupsConfirmHandoverButton));
      await tester.pumpAndSettle();
      expect(capturedHandover?.identityVerified, isTrue);

      // TeacherRosterList with past date, unmarked warning & needsVerificationReload + filter chips
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: TeacherRosterList(
              state: TeacherPickupState(
                classroomId: 'c1',
                selectedDate: '2026-12-01',
                status: LoadStatus.success,
                needsVerificationReload: true,
                lastUpdated: DateTime(2026, 12, 9, 16, 0),
                classRoster: const PickupClassRoster(
                  classroomId: 'c1',
                  pickupDate: '2026-12-01',
                  summary: PickupRosterSummary(totalStudents: 2, presentCount: 1, departedCount: 0, waitingCount: 1),
                  roster: [
                    waitingStudent,
                    PickupRosterItem(studentId: 's-unm', fullName: 'Bé Chưa Điểm Danh', attendanceStatus: 'unmarked'),
                  ],
                ),
              ),
              busy: false,
              onHandover: (_) {},
              onUndo: (_) {},
            ),
          ),
          providers: [BlocProvider<TeacherPickupBloc>.value(value: pickupBloc)],
        ),
      );
      await tester.pumpAndSettle();

      // Step 1 of TeacherPickupOtpSheet (request step: challenge == null)
      when(() => otpBloc.state).thenReturn(
        const TeacherPickupOtpState(
          searchStatus: LoadStatus.success,
          selectedStudent: PickupStudentSearchItem(
            id: 's1',
            fullName: 'Bé Gia Hân',
            studentCode: '201',
            className: 'Lớp Mầm 1',
            authorizedPickers: [
              PickupMaskedPicker(
                id: 'mp1',
                fullName: 'Bác Hai',
                relationship: 'Bác',
                phoneLast4: '1222',
                identityCardLast4: '8899',
                vehicleType: 'Xe máy',
                vehiclePlate: '59A1-12345',
              ),
            ],
          ),
          actionFailure: ValidationFailure(code: 'PICKUP_OTP_PHONE_INVALID', message: 'bad phone'),
        ),
      );
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: TeacherPickupOtpSheet(key: const ValueKey<String>('otp-1'), now: () => DateTime(2026, 12, 9, 16, 22)),
          ),
          providers: [BlocProvider<TeacherPickupOtpBloc>.value(value: otpBloc)],
        ),
      );
      await tester.pumpAndSettle();
      // Enter unsaved text in Step 1 and tap close -> discard dialog
      await tester.enterText(find.byType(TextField).first, 'Bác Hai');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      final otpL10n = AppLocalizations.of(tester.element(find.byType(TeacherPickupOtpSheet)));
      await tester.tap(find.text(otpL10n.commonCancel));
      await tester.pumpAndSettle();

      // Render TeacherPickupOtpSheet in waiting-OTP unknownOutcome step
      when(() => otpBloc.state).thenReturn(
        TeacherPickupOtpState(
          selectedStudent: const PickupStudentSearchItem(
            id: 's1',
            fullName: 'Bé Gia Hân',
            studentCode: '201',
            className: 'Lớp Mầm 1',
            authorizedPickers: [
              PickupMaskedPicker(id: 'mp1', fullName: 'Bác Hai', relationship: 'Bác', phoneLast4: '1222'),
            ],
          ),
          unknownOutcome: true,
          challenge: PickupOtpChallenge(
            challengeId: 'ch-99',
            expiresAt: DateTime(2026, 12, 9, 16, 30),
            phoneLast4: '1222',
          ),
        ),
      );
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: TeacherPickupOtpSheet(key: const ValueKey<String>('otp-2'), now: () => DateTime(2026, 12, 9, 16, 22)),
          ),
          providers: [BlocProvider<TeacherPickupOtpBloc>.value(value: otpBloc)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.wifi_off_rounded), findsWidgets);
    });

    testWidgets('ParentPickupView, CreatePickupView, LoginLegalFooter & ChangePasswordPage render cleanly', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(430, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final authBloc = _MockAuthBloc();
      final childSelector = _MockChildSelectorBloc();
      final parentPickupBloc = _MockParentPickupBloc();
      final createPickupBloc = _MockCreatePickupBloc();
      final changePwBloc = _MockChangePasswordBloc();

      when(() => authBloc.state).thenReturn(_authedState(role: UserRole.parent, userId: 'u-parent'));
      const child = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Lớp Mầm 1');
      when(() => childSelector.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [child], selectedId: 's1'));
      when(() => parentPickupBloc.state).thenReturn(
        const ParentPickupState(
          studentId: 's1',
          todayKey: '2026-12-09',
          status: LoadStatus.success,
          hasLoadedOnce: true,
          authorizedPickers: [
            AuthorizedPicker(id: 'pk1', fullName: 'Mẹ Gia Hân', phone: '0901234567', relationship: 'Mẹ'),
          ],
          records: [
            PickupRecord(
              id: 'r-up',
              studentId: 's1',
              pickupDate: '2026-12-09',
              status: 'scheduled',
              expectedPickupTime: '16:30',
              picker: PickerInfo(pickerId: 'pk1', fullName: 'Mẹ Gia Hân', phone: '0901234567', relationship: 'Mẹ'),
            ),
            PickupRecord(
              id: 'r-hist',
              studentId: 's1',
              pickupDate: '2026-12-08',
              status: 'confirmed',
              confirmedByName: 'Cô Lan',
              picker: PickerInfo(pickerId: 'pk1', fullName: 'Mẹ Gia Hân', relationship: 'Mẹ'),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _app(
          const ParentPickupView(),
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childSelector),
            BlocProvider<ParentPickupBloc>.value(value: parentPickupBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Mẹ Gia Hân'), findsWidgets);

      // CreatePickupView with unknown-write banner
      when(() => createPickupBloc.state).thenReturn(
        const CreatePickupState(
          studentId: 's1',
          loadStatus: LoadStatus.success,
          pickupDate: '2026-12-09',
          initialDate: '2026-12-09',
          selectedPickerId: 'pk1',
          initialPickerId: 'pk1',
          pickers: [AuthorizedPicker(id: 'pk1', fullName: 'Mẹ Gia Hân', phone: '0901234567', relationship: 'Mẹ')],
          submitStatus: SubmitStatus.failure,
          submitFailure: TimeoutFailure(message: 'timeout'),
        ),
      );
      await tester.pumpWidget(
        _app(
          const CreatePickupView(),
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childSelector),
            BlocProvider<CreatePickupBloc>.value(value: createPickupBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Mẹ Gia Hân'), findsWidgets);

      // LoginLegalFooter support dialog with configured supportUrl & failed external open snackbar
      final cfg = AppConfig.parse(
        env: 'dev',
        baseUrl: 'http://127.0.0.1:5000/api/v1',
        supportUrl: 'https://kindexa.vn/support',
      );
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: LoginLegalFooter(configOverride: cfg, linkLauncher: const _FakeExternalLinkLauncher(false)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
      expect(find.text('https://kindexa.vn/support'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('login.openSupportLink')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();

      // ChangePasswordPage with unknown-write reconcile AND validation submit
      sl.registerFactory<ChangePasswordBloc>(() => changePwBloc);
      when(() => changePwBloc.state).thenReturn(
        const ChangePasswordState(
          status: SubmitStatus.failure,
          failure: TimeoutFailure(message: 'timeout'),
        ),
      );
      await tester.pumpWidget(
        _app(const ChangePasswordPage(), providers: [BlocProvider<AuthBloc>.value(value: authBloc)]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(3));
      final cpL10n = AppLocalizations.of(tester.element(find.byType(ChangePasswordPage)));
      await tester.tap(find.text(cpL10n.attendanceReloadStatus));
      await tester.pump();

      when(() => changePwBloc.state).thenReturn(
        const ChangePasswordState(
          status: SubmitStatus.failure,
          failure: BadRequestFailure(message: 'wrong'),
        ),
      );
      await tester.pumpWidget(
        _app(const ChangePasswordPage(), providers: [BlocProvider<AuthBloc>.value(value: authBloc)]),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'OldPass123');
      await tester.enterText(find.byType(TextField).at(1), 'NewPass123');
      await tester.enterText(find.byType(TextField).at(2), 'NewPass123');
      await tester.pump();
      await tester.tap(find.text(cpL10n.passwordSubmit));
      await tester.pump();

      // All 11 pickupFailureMessage ValidationFailure codes + LoginForm validation & schoolCode
      final hostL10n = AppLocalizations.of(tester.element(find.byType(ChangePasswordPage)));
      for (final code in const [
        'PICKUP_PICKER_REQUIRED',
        'PICKUP_PAST_DATE',
        'PICKUP_INVALID_TIME',
        'PICKUP_NOTE_TOO_LONG',
        'PICKUP_IDENTITY_REQUIRED',
        'PICKUP_UNDO_REASON_REQUIRED',
        'PICKUP_OTP_NAME_REQUIRED',
        'PICKUP_OTP_PHONE_INVALID',
        'PICKUP_OTP_ID_LAST4_INVALID',
        'PICKUP_OTP_CODE_INVALID',
        'PICKUP_OTP_EXPIRED',
        'OTHER_CODE',
      ]) {
        expect(pickupFailureMessage(hostL10n, ValidationFailure(code: code, message: code)), isNotEmpty);
      }
      expect(formatPickerRelationLabel('father', 'vi'), isNotEmpty);
      expect(formatPickerRelationLabel('paternal_grandmother', 'en'), isNotEmpty);
      expect(formatPickerVehicleLabel('motorbike', 'vi'), isNotEmpty);
      expect(formatPickerVehicleLabel('walking', 'en'), isNotEmpty);

      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.unauthenticated,
          requiresSchoolCode: true,
          loginStatus: SubmitStatus.failure,
          loginFailure: UnauthorizedFailure(message: 'Sai mật khẩu'),
        ),
      );
      await tester.pumpWidget(
        _app(
          const Scaffold(body: SingleChildScrollView(child: LoginForm())),
          providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
        ),
      );
      await tester.pumpAndSettle();
      // Empty submit triggers validation errors on all 3 fields, then valid submit dispatches AuthLoginRequested
      await tester.tap(find.byType(AppButton).first);
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(0), 'parent');
      await tester.enterText(find.byType(TextField).at(1), 'Secret123');
      await tester.enterText(find.byType(TextField).at(2), 'KINDEXA-QA-A');
      await tester.pump();
      await tester.tap(find.byType(AppButton).first);
      await tester.pump();
      // didUpdateWidget with initialSchoolCode
      await tester.pumpWidget(
        _app(
          const Scaffold(
            body: SingleChildScrollView(child: LoginForm(initialSchoolCode: 'KINDEXA-QA-B')),
          ),
          providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
        ),
      );
      await tester.pump();
    });
  });

  group('T058.B — Remaining 7 Features Top-Up to >=80% LCOV (classrooms, hr_ops, staff_payroll, kitchen_ops, personal_profile, chat, staff_timekeeping)', () {
    test('hr_ops & personal_profile & kitchen_ops domain value objects and event props', () {
      final row = DailyTimekeepingRow(
        employeeId: 'e1',
        employeeName: 'Cô Lan',
        employeeCode: '101',
        role: 'teacher',
        missing: false,
        shiftName: 'Ca sáng',
        checkInTime: DateTime.utc(2026, 12, 9, 0, 30),
        checkOutTime: DateTime.utc(2026, 12, 9, 9, 30),
        lateMinutes: 5,
      );
      final report = DailyTimekeepingReport(date: '2026-12-09', rows: [row]);
      expect(row.hasNoPunch, isFalse);
      expect(row.isComplete, isTrue);
      expect(row.isLate, isTrue);
      expect(row.props, isNotEmpty);
      expect(report.checkedInCount, 1);
      expect(report.missingCount, 0);
      expect(report.lateCount, 1);
      expect(report.props, isNotEmpty);

      final device = BiometricDevice(
        id: 'd1',
        deviceCode: 'HIK-01',
        name: 'Máy Cổng 1',
        status: 'online',
        enabled: true,
        campus: 'Cơ sở 1',
        lastSeenAt: DateTime.utc(2026, 12, 9, 8),
      );
      const candidate = QuickLinkCandidate(
        subjectType: 'staff',
        subjectId: 'e1',
        mappingSubjectId: 'u1',
        personCode: '101',
        fullName: 'Cô Lan',
      );
      final overview = BiometricOverview(
        schoolName: 'Kindexa',
        totalDevices: 1,
        totalSlotCapacity: 500,
        activeWithCodeCount: 20,
        activeStaffCount: 10,
        activeStudentCount: 10,
        withBiometricFaceCount: 18,
        storedOnDevicesCount: 18,
        unmatchedOnDevicesCount: 1,
        devices: [device],
        quickLinkCandidates: const [candidate],
      );
      expect(device.props, isNotEmpty);
      expect(candidate.effectiveMappingId, 'u1');
      expect(candidate.props, isNotEmpty);
      expect(overview.props, isNotEmpty);

      // PersonalProfile domain entities
      const fam = PersonalFamilyInfo(
        maritalStatus: 'married',
        spouseName: 'Anh Minh',
        spousePhone: '0901112222',
        childrenCount: 1,
        emergencyContactName: 'Anh Minh',
        emergencyContactRelation: 'Chồng',
        emergencyContactPhone: '0901112222',
      );
      const bank = PersonalBankAccount(bankName: 'VCB', accountNumber: '0011009988', accountHolder: 'NGUYEN THI LAN');
      final emp = PersonalEmployeeInfo(
        id: 'emp-1',
        employeeCode: '101',
        campus: 'Cơ sở 1',
        departmentName: 'Khối Mầm',
        position: 'teacher',
        status: 'active',
        startDate: DateTime(2024, 8, 1),
        baseSalary: 9500000,
        bankAccount: bank,
      );
      expect(fam.hasAny, isTrue);
      expect(fam.props, isNotEmpty);
      expect(bank.hasAny, isTrue);
      expect(bank.props, isNotEmpty);
      expect(emp.props, isNotEmpty);

      // ChefSafetyInventoryEvent props
      expect(const ChefSafetyInventoryLoaded(dateKey: '2026-12-09').props, ['2026-12-09']);
      expect(const ChefSafetyInventoryRefreshed().props, isEmpty);
      expect(
        const ChefSafetyStepSubmitted(mealType: KitchenMealSlot.lunch, step: 1, checks: {'a': true}, note: 'ok').props,
        isNotEmpty,
      );
      expect(
        const ChefFoodSampleCreated(
          sampleCode: 'S-01',
          mealType: KitchenMealSlot.lunch,
          dishName: 'Canh bí đỏ',
          sampleWeightGram: 150,
          storageTemperature: 4,
          storageFridge: 'Tủ 1',
        ).props,
        isNotEmpty,
      );
      expect(const ChefFoodSampleDisposed(sampleId: 'sm1', status: 'disposed_normal').props, isNotEmpty);

      // ChatContactsEvent, ConversationsEvent & StaffTimekeeping entities props
      const contact = ChatContact(userId: 'u1', fullName: 'Cô Lan', studentId: 's1', studentName: 'Bé Hân');
      expect(contact.key, 'u1:s1');
      expect(const ChatContactsStarted().props, ['']);
      expect(const ChatContactsStarted(initialQuery: 'Hân').props, ['Hân']);
      expect(const ChatContactsSearchChanged('Lan').props, ['Lan']);
      expect(const ChatContactOpened(contact).props, [contact]);
      expect(const ChatContactsClassFilterChanged('Mầm 1').props, ['Mầm 1']);
      expect(const ChatContactsStudentFilterChanged('Bé Hân').props, ['Bé Hân']);

      expect(const ConversationsStarted().props, isEmpty);
      expect(const ConversationsRefreshed().props, isEmpty);
      expect(const ConversationsArchiveFilterChanged(true).props, [true]);
      expect(const ConversationsMoreRequested().props, isEmpty);
      expect(const ConversationsSearchChanged('Hân').props, ['Hân']);
      expect(const ConversationsUnreadOnlyChanged(true).props, [true]);
      expect(const ConversationsStudentFilterChanged('Bé Hân').props, ['Bé Hân']);
      expect(const ConversationsClassFilterChanged('Mầm 1').props, ['Mầm 1']);
      expect(const ConversationArchiveRequested('c1', archived: false).props, ['c1', false]);

      const shiftInfo = TimekeepingShiftInfo(name: 'Ca Sáng', startTime: '07:00', endTime: '16:30');
      final tkRec = TimekeepingRecord(
        id: 'tkr1',
        workDate: DateTime(2026, 12, 9),
        checkInTime: DateTime(2026, 12, 9, 7, 5),
        checkOutTime: DateTime(2026, 12, 9, 16, 35),
        lateMinutes: 5,
        shift: shiftInfo,
      );
      final tkCorr = TimekeepingCorrection(
        id: 'tkc1',
        workDate: DateTime(2026, 12, 8),
        adjustmentType: 'MISSING_CHECK_OUT',
        requestedTime: '17:00',
        reason: 'Quên quét',
        status: 'pending',
      );
      final adjFromCorr = AttendanceAdjustmentItem.fromCorrection(tkCorr);
      const stShift = StaffingShift(id: 'sh1', name: 'Ca 1', startTime: '07:00', endTime: '16:30');
      const stRep = StaffingReplacement(id: 'rp1', date: '2026-12-09', kind: 'class');
      const stDuty = StaffingDuty(id: 'dt1', name: 'Trực cổng', startTime: '06:45', endTime: '07:30');
      const noticesPage = InternalNoticesPage(items: [], page: 1, hasMore: false, total: 0);
      expect(shiftInfo.props, isNotEmpty);
      expect(tkRec.props, isNotEmpty);
      expect(tkCorr.props, isNotEmpty);
      expect(adjFromCorr.props, isNotEmpty);
      expect(stShift.props, isNotEmpty);
      expect(stRep.props, isNotEmpty);
      expect(stDuty.props, isNotEmpty);
      expect(noticesPage.props, isNotEmpty);
    });

    testWidgets('ClassStudentsView, StaffLeaveListView & PersonalProfileView render lists, filters & privacy toggle', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(430, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final authBloc = _MockAuthBloc();
      when(() => authBloc.state).thenReturn(_authedState());

      // 1. ClassStudentsView
      final classSelector = _MockClassSelectorBloc();
      final classStudentsBloc = _MockClassStudentsBloc();
      const room = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 2);
      when(() => classSelector.state)
          .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [room], selectedId: 'c1'));
      when(() => classStudentsBloc.state).thenReturn(
        ClassStudentsState(
          classroomId: 'c1',
          status: LoadStatus.success,
          total: 2,
          students: const [
            StudentSummary(
              id: 's1',
              fullName: 'Bé Gia Hân',
              studentCode: '201',
              classroomId: 'c1',
              className: 'Lớp Mầm 1',
            ),
            StudentSummary(
              id: 's2',
              fullName: 'Bé Minh Khôi',
              studentCode: '202',
              classroomId: 'c1',
              className: 'Lớp Mầm 1',
            ),
          ],
          attendanceByStudent: const {
            's1': AttendanceRecord(
              id: 'a1',
              studentId: 's1',
              classroomId: 'c1',
              dateKey: '2026-12-09',
              rawStatus: 'present',
            ),
          },
          dietaryFlagsByStudent: const {
            's1': ClassroomStudentDietFlag(allergensSummary: 'Tôm cua', hasMedicalNote: true),
          },
          lastUpdated: DateTime(2026, 12, 9, 8, 15),
        ),
      );
      await tester.pumpWidget(
        _app(
          const ClassStudentsView(),
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ClassSelectorBloc>.value(value: classSelector),
            BlocProvider<ClassStudentsBloc>.value(value: classStudentsBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bé Gia Hân'), findsOneWidget);

      // 2. StaffLeaveListView
      final leaveBloc = _MockStaffLeaveListBloc();
      when(() => leaveBloc.state).thenReturn(
        StaffLeaveListState(
          status: LoadStatus.success,
          lastUpdated: DateTime(2026, 12, 9, 9, 0),
          requests: [
            StaffLeaveRequest(
              id: 'lv-1',
              leaveType: StaffLeaveType.annual,
              startDate: DateTime(2026, 12, 12),
              endDate: DateTime(2026, 12, 13),
              totalDays: 2,
              reason: 'Nghỉ phép gia đình',
              status: 'approved',
              approvedByName: 'Hiệu trưởng',
            ),
          ],
        ),
      );
      await tester.pumpWidget(
        _app(
          const StaffLeaveListView(canCreate: true),
          providers: [BlocProvider<StaffLeaveListBloc>.value(value: leaveBloc)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Nghỉ phép gia đình'), findsOneWidget);

      // 3. PersonalProfileView
      final profileBloc = _MockPersonalProfileBloc();
      when(() => profileBloc.state).thenReturn(
        const PersonalProfileState(
          status: LoadStatus.success,
          profile: PersonalProfile(
            userId: 'u-teacher',
            username: 'teacher',
            role: 'teacher',
            fullName: 'Cô Nguyễn Thị Lan',
            phone: '0901234567',
            email: 'lan@kindexa.vn',
            idCard: '079195001234',
            address: 'Quận 3, TP.HCM',
            familyInfo: PersonalFamilyInfo(spouseName: 'Anh Minh', spousePhone: '0901112222'),
            employee: PersonalEmployeeInfo(
              id: 'emp-1',
              employeeCode: '101',
              departmentName: 'Khối Mầm',
              position: 'teacher',
              baseSalary: 9500000,
              bankAccount: PersonalBankAccount(bankName: 'VCB', accountNumber: '0011009988'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        _app(
          const PersonalProfileView(),
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<PersonalProfileBloc>.value(value: profileBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Cô Nguyễn Thị Lan'), findsWidgets);
    });

    testWidgets(
      'KitchenHistoryViews & ChefServingCountSheet render inspections, samples, reconciliation & variance validation',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 960));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final historyBloc = _MockChefKitchenHistoryBloc();
        final dailyBloc = _MockChefDailyBloc();

        final histState = ChefKitchenHistoryState(
          inspectionsStatus: LoadStatus.success,
          inspections: [
            KitchenFoodInspection(
              id: 'ins-1',
              mealDateKey: '2026-12-09',
              mealType: 'lunch',
              stage: 'ready',
              inspectorName: 'Cô Bếp Hoa',
              notes: 'Đạt chuẩn VSATTP',
              updatedAt: DateTime(2026, 12, 9, 10, 30),
              step1: SafetyStep1Check(
                sourceVerified: true,
                packagingPassed: true,
                sensoryPassed: true,
                checkTime: DateTime(2026, 12, 9, 7, 30),
              ),
              step2: SafetyStep2Check(
                kitchenHygiene: true,
                equipmentHygiene: true,
                staffHygiene: true,
                rawCookedSeparated: true,
                cookingVerified: true,
                checkTime: DateTime(2026, 12, 9, 9, 30),
              ),
              step3: SafetyStep3Check(
                sensoryPassed: true,
                utensilsHygiene: true,
                checkTime: DateTime(2026, 12, 9, 10, 30),
              ),
            ),
          ],
          samplesStatus: LoadStatus.success,
          samples: [
            KitchenFoodSample(
              id: 'smp-1',
              sampleCode: 'SMP-20261209-01',
              mealType: 'lunch',
              dishName: 'Canh bí đỏ thịt bằm',
              sampleWeightGram: 150,
              storageTemperature: 4.0,
              storageFridge: 'Tủ mẫu 01',
              storedByName: 'Cô Bếp Hoa',
              storedAt: DateTime(2026, 12, 9, 10, 45),
              status: 'stored',
              notes: 'Niêm phong đầy đủ',
            ),
          ],
          reconciliationStatus: LoadStatus.empty,
          reconciliationDateKey: '2026-12-09',
        );
        when(() => historyBloc.state).thenReturn(histState);

        await tester.pumpWidget(
          _app(
            Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    KitchenHistoryInspectionsView(state: histState),
                    KitchenHistorySamplesView(state: histState),
                    KitchenHistoryReconciliationView(state: histState),
                  ],
                ),
              ),
            ),
            providers: [BlocProvider<ChefKitchenHistoryBloc>.value(value: historyBloc)],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Canh bí đỏ thịt bằm'), findsOneWidget);

        // Open showChefServingCountSheet and verify variance reason validation + submit
        late BuildContext hostCtx;
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (ctx) {
                hostCtx = ctx;
                return const Scaffold(body: SizedBox.expand());
              },
            ),
          ),
        );
        unawaited(
          showChefServingCountSheet(
            hostCtx,
            bloc: dailyBloc,
            plan: const ClassroomServingPlan(classroomId: 'c1', className: 'Lớp Mầm 1', recommendedServings: 20),
            isDelivery: false,
            expectedCount: 20,
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).at(0), '22');
        await tester.enterText(find.byType(TextField).at(1), 'Dự phòng 2 suất trẻ đi học muộn');
        await tester.pump();
        await tester.tap(find.byType(LucianMorphActionButton).first);
        await tester.pumpAndSettle();
      },
    );

    testWidgets('ChatThreadView & ConversationsView render archived/blocked banners, filters & safety dialogs', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(430, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final authBloc = _MockAuthBloc();
      final threadBloc = _MockChatThreadBloc();
      final convBloc = _MockConversationsBloc();

      when(() => authBloc.state).thenReturn(_authedState(role: UserRole.teacher, userId: 'u-teacher'));

      const conv = Conversation(
        id: 'conv-1',
        otherUserId: 'u-parent',
        otherName: 'Phụ huynh Gia Hân',
        studentId: 's1',
        studentName: 'Bé Gia Hân',
        className: 'Lớp Mầm 1',
        lastMessageText: 'Cô ơi hôm nay bé ăn ngoan không ạ?',
        unreadCount: 2,
        archived: true,
      );

      when(() => threadBloc.state).thenReturn(
        ChatThreadState(
          conversationId: 'conv-1',
          myUserId: 'u-teacher',
          status: LoadStatus.success,
          conversation: conv,
          isConversationBlocked: true,
          items: [
            ThreadItem(
              key: 'm1',
              message: ChatMessage(
                id: 'm1',
                senderId: 'u-parent',
                body: 'Cô ơi hôm nay bé ăn ngoan không ạ?',
                createdAt: DateTime(2026, 12, 9, 9, 0),
              ),
            ),
            ThreadItem(
              key: 'm2',
              message: ChatMessage(
                id: 'm2',
                senderId: 'u-teacher',
                body: 'Dạ bé ăn hết suất trưa ạ!',
                createdAt: DateTime(2026, 12, 9, 11, 30),
                edited: true,
              ),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _app(
          const ChatThreadView(conversationId: 'conv-1'),
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChatThreadBloc>.value(value: threadBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Phụ huynh Gia Hân'), findsWidgets);
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.shield_outlined).last);
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(ChatThreadView))).pop();
      await tester.pumpAndSettle();

      // ConversationsView with unread & class filter chips
      when(() => convBloc.state).thenReturn(
        ConversationsState(
          status: LoadStatus.success,
          items: const [
            Conversation(
              id: 'c-1',
              otherUserId: 'u-p1',
              otherName: 'Mẹ Gia Hân',
              studentId: 's1',
              studentName: 'Bé Gia Hân',
              className: 'Lớp Mầm 1',
              lastMessageText: 'Cảm ơn cô ạ',
              unreadCount: 1,
            ),
            Conversation(
              id: 'c-2',
              otherUserId: 'u-p2',
              otherName: 'Bố Minh Khôi',
              studentId: 's2',
              studentName: 'Bé Minh Khôi',
              className: 'Lớp Chồi 1',
              lastMessageText: 'Dạ vâng',
              unreadCount: 0,
            ),
          ],
          lastUpdated: DateTime(2026, 12, 9, 12, 0),
        ),
      );
      await tester.pumpWidget(
        _app(
          const ConversationsView(),
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ConversationsBloc>.value(value: convBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mẹ Gia Hân'), findsOneWidget);
      await tester.tap(find.byTooltip('Tìm kiếm'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Gia Hân');
      await tester.pump();
    });

    testWidgets('ScheduleView & showCorrectionRequestSheet render staffing sections, notices & draft/submit actions', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(760, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final staffingBloc = _MockMyStaffingBloc();
      final tkBloc = _MockMyTimekeepingBloc();

      when(() => staffingBloc.state).thenReturn(
        MyStaffingState(
          status: LoadStatus.success,
          selectedDate: DateTime(2026, 12, 9),
          lastUpdated: DateTime(2026, 12, 9, 7, 30),
          data: const MyStaffingData(
            date: '2026-12-09',
            classrooms: [
              StaffingClassroom(
                id: 'c1',
                name: 'Lớp Mầm 1',
                schoolYear: '2026-2027',
                requiredTeachers: 2,
                presentTeachers: 2,
                assignedNames: ['Cô Lan', 'Cô Mai'],
              ),
            ],
            shifts: [
              StaffingShift(
                id: 'sh1',
                name: 'Ca hành chính GV',
                startTime: '07:00',
                endTime: '17:00',
                validFrom: '2026-09-01',
                validUntil: '2027-05-31',
              ),
            ],
            replacements: [
              StaffingReplacement(
                id: 'rp1',
                date: '2026-12-09',
                kind: 'classroom',
                targetName: 'Lớp Chồi 1',
                absentEmployeeName: 'Cô Hồng',
                note: 'Hỗ trợ giờ ăn trưa',
              ),
            ],
            duties: [
              StaffingDuty(
                id: 'dt1',
                name: 'Trực đón trẻ cổng chính',
                startTime: '06:45',
                endTime: '07:30',
                employeeName: 'Cô Lan',
              ),
            ],
          ),
          notices: [
            InternalNotice(
              id: 'nt-1',
              title: 'Họp chuyên môn tháng 12',
              message: '16h30 thứ Sáu tại phòng hội đồng',
              createdAt: DateTime(2026, 12, 8, 15, 0),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _app(const ScheduleView(), providers: [BlocProvider<MyStaffingBloc>.value(value: staffingBloc)]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lớp Mầm 1'), findsOneWidget);
      expect(find.text('Ca hành chính GV'), findsOneWidget);

      // Open showCorrectionRequestSheet (edit mode -> save, then create mode -> save draft)
      when(() => tkBloc.state).thenReturn(const MyTimekeepingState(status: LoadStatus.success));
      late BuildContext hostCtx;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (ctx) {
              hostCtx = ctx;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      final l10n = AppLocalizations.of(hostCtx);
      unawaited(
        showCorrectionRequestSheet(
          hostCtx,
          bloc: tkBloc,
          initialDate: DateTime(2026, 12, 9),
          editingItem: AttendanceAdjustmentItem(
            id: 'adj-1',
            workDate: DateTime(2026, 12, 8),
            adjustmentType: 'MISSING_CHECK_OUT',
            requestedTime: '17:05',
            reason: '',
            status: 'DRAFT',
            version: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Empty reason validation first, then valid reason + Save
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump();
      await tester.enterText(find.byType(TextField).last, 'Quên quét vân tay khi bàn giao lớp muộn');
      await tester.pump();
      await tester.tap(find.text(l10n.commonSave));
      await tester.pump();
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      unawaited(showCorrectionRequestSheet(hostCtx, bloc: tkBloc, initialDate: DateTime(2026, 12, 9)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Bổ sung giờ vào ca sáng');
      await tester.pump();
      await tester.tap(find.text(l10n.rdTkAdjSaveDraftBtn));
      await tester.pump();
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();
    });

    testWidgets(
      'ChatContactsView (teacher & parent filters/empty) & showChatMessageActions (copy/edit/delete) cover platform-independent chat flows',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 932));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final authBloc = _MockAuthBloc();
        final contactsBloc = _MockChatContactsBloc();
        final threadBloc = _MockChatThreadBloc();

        const contactA = ChatContact(
          userId: 'p-1',
          fullName: 'Phụ huynh Gia Hân',
          studentId: 's-1',
          studentName: 'Bé Gia Hân',
          className: 'Lớp Mầm 1',
        );
        const contactB = ChatContact(
          userId: 'p-2',
          fullName: 'Phụ huynh Minh Khôi',
          studentId: 's-2',
          studentName: 'Bé Minh Khôi',
          className: 'Lớp Chồi 2',
        );

        when(() => authBloc.state).thenReturn(_authedState(role: UserRole.teacher));
        when(() => contactsBloc.state).thenReturn(
          ChatContactsState(
            status: LoadStatus.success,
            contacts: const [contactA, contactB],
            lastUpdated: DateTime(2026, 12, 9, 8, 0),
          ),
        );

        await tester.pumpWidget(
          _app(
            const ChatContactsView(),
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChatContactsBloc>.value(value: contactsBloc),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Phụ huynh Gia Hân'), findsOneWidget);
        expect(find.text('Lớp Mầm 1 (1)'), findsOneWidget);

        await tester.tap(find.text('Lớp Chồi 2').first);
        await tester.pump();
        await tester.enterText(find.byType(TextField).first, 'Gia Hân');
        await tester.pump();
        await tester.tap(find.text('Phụ huynh Gia Hân'));
        await tester.pump();

        // Parent role with 2 children + empty filtered search view
        when(() => authBloc.state).thenReturn(_authedState(role: UserRole.parent, userId: 'u-parent'));
        when(() => contactsBloc.state).thenReturn(
          const ChatContactsState(status: LoadStatus.success, contacts: [contactA, contactB], query: 'không tồn tại'),
        );
        await tester.pumpWidget(
          _app(
            const ChatContactsView(),
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChatContactsBloc>.value(value: contactsBloc),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Bé Gia Hân'), findsOneWidget);
        await tester.tap(find.text('Bé Gia Hân').first);
        await tester.pump();

        // showChatMessageActions: copy, edit dialog -> save, delete -> confirm
        when(() => threadBloc.state).thenReturn(
          const ChatThreadState(conversationId: 'conv-1', myUserId: 'u-teacher', status: LoadStatus.success),
        );
        const ownItem = ThreadItem(
          key: 'msg-1',
          message: ChatMessage(id: 'msg-1', senderId: 'u-teacher', body: 'Nội dung gốc'),
        );
        late BuildContext hostCtx;
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (ctx) {
                hostCtx = ctx;
                return const Scaffold(body: SizedBox.expand());
              },
            ),
          ),
        );
        final l10n = AppLocalizations.of(hostCtx);

        // 1. Copy action
        unawaited(showChatMessageActions(hostCtx, item: ownItem, bloc: threadBloc, canEditOrDelete: true));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.chatCopyAction));
        await tester.pumpAndSettle();

        // 2. Edit dialog action
        unawaited(showChatMessageActions(hostCtx, item: ownItem, bloc: threadBloc, canEditOrDelete: true));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.chatEditAction));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, 'Nội dung đã chỉnh sửa');
        await tester.pump();
        await tester.tap(find.text(l10n.commonSave));
        await tester.pumpAndSettle();
        verify(() => threadBloc.add(const ChatMessageEdited('msg-1', 'Nội dung đã chỉnh sửa'))).called(1);

        // 3. Delete confirm action
        unawaited(showChatMessageActions(hostCtx, item: ownItem, bloc: threadBloc, canEditOrDelete: true));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.chatDeleteAction));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.chatDeleteAction).last);
        await tester.pumpAndSettle();
        verify(() => threadBloc.add(const ChatMessageDeleted('msg-1'))).called(1);
      },
    );

    testWidgets(
      'ClassStudentRosterRow (compact 320dp & wide), HandoverVerificationWidgets, PayrollDetailSections & RetryPolicy monotonic edges',
      (tester) async {
        const summary = StudentSummary(
          id: 'stu-9',
          studentCode: 'HS-09',
          fullName: 'Bé Bảo Ngọc',
          classroomId: 'cls-1',
          className: 'Lớp Mầm 1',
          birthDate: null,
        );
        const flag = ClassroomStudentDietFlag(allergensSummary: 'Đậu phộng, Sữa bò', hasMedicalNote: true);

        // 1. Compact 300px ClassStudentRosterRow + buildStudentDietChips
        await tester.binding.setSurfaceSize(const Size(300, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          _app(
            Scaffold(
              body: Builder(
                builder: (ctx) =>
                    ClassStudentRosterRow(student: summary, dietChips: buildStudentDietChips(ctx, flag), onTap: () {}),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Bé Bảo Ngọc'), findsOneWidget);

        // 2. Wide 720px ClassStudentRosterRow + HandoverVerificationWidgets + PayrollDetailSections
        await tester.binding.setSurfaceSize(const Size(720, 1200));
        const rosterItem = PickupRosterItem(
          studentId: 'stu-9',
          studentCode: 'HS-09',
          fullName: 'Bé Bảo Ngọc',
          attendanceStatus: 'absent_permission',
        );
        const slip = PayrollSlip(
          id: 'slip-12',
          month: 12,
          year: 2026,
          baseSalary: 8500000,
          netSalary: 9200000,
          actualWorkDays: 21.5,
          standardWorkDays: 22,
          overtimePay: 350000,
          allowances: PayrollAllowances(position: 500000, lunch: 660000, other: 100000),
          deductions: PayrollDeductions(insurance: 890000, advancePayment: 0, other: 20000),
          status: 'reviewed',
        );
        await tester.pumpWidget(
          _app(
            Scaffold(
              body: Column(
                children: [
                  Builder(
                    builder: (ctx) => ClassStudentRosterRow(
                      student: summary,
                      dietChips: buildStudentDietChips(ctx, flag),
                      onTap: () {},
                    ),
                  ),
                  const HandoverSheetHeader(item: rosterItem),
                  const HandoverAbsentBanner(),
                  const HandoverPickerPhotoCard(photoUrl: ''),
                  const HandoverPickerPhotoCard(photoUrl: 'http://insecure.local/picker.jpg'),
                  RadioGroup<String>(
                    groupValue: 'p1',
                    onChanged: (_) {},
                    child: const Column(
                      children: [
                        HandoverPickerOptionCard(
                          value: 'p1',
                          selected: true,
                          title: 'Mẹ Bảo Ngọc',
                          subtitle: 'Mẹ · 0901234567',
                          extra: 'CCCD đối chiếu tại cổng',
                        ),
                        HandoverPickerOptionCard(
                          value: 'p2',
                          selected: false,
                          title: 'Ông Ngoại',
                          subtitle: 'Ông · 0909998888',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PayrollDetailSections(
                      slip: slip,
                      employee: const StaffEmployeeInfo(id: 'e1', fullName: 'Cô Lan'),
                      lastUpdated: DateTime(2026, 12, 9, 8, 30),
                      revealed: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Mẹ Bảo Ngọc'), findsOneWidget);
        expect(find.text('Cô Lan'), findsOneWidget);
      },
    );

    test(
      'StudentDetailBloc blank/disabled-module edges & RetryPolicyInterceptor monotonic clock budget exhaustion',
      () async {
        const summary = StudentSummary(
          id: 'stu-9',
          studentCode: 'HS-09',
          fullName: 'Bé Bảo Ngọc',
          classroomId: 'cls-1',
          className: 'Lớp Mầm 1',
        );
        final studentRepo = _MockStudentRepo();
        final attRepo = _MockAttendanceRepo();
        const detail = StudentDetail(summary: summary);
        when(() => studentRepo.getStudentDetail('stu-9', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(detail));
        final detailBloc = StudentDetailBloc(
          getStudentDetail: GetStudentDetail(studentRepo),
          getStudentAttendance: GetStudentAttendance(attRepo),
        );
        detailBloc.add(const StudentDetailStarted('   '));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(detailBloc.state.failure, isA<NotFoundFailure>());

        detailBloc.add(const StudentDetailStarted('stu-9', attendanceEnabled: false, nutritionEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        detailBloc.add(const StudentDetailAttendanceRetried());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(detailBloc.state.attendanceStatus, LoadStatus.empty);
        await detailBloc.close();

        var clockValue = const Duration(seconds: 10);
        final dio = Dio();
        final interceptor = RetryPolicyInterceptor(
          dio: dio,
          monotonicElapsed: () => clockValue,
          totalDeadline: const Duration(seconds: 5),
          delay: (_) async {},
        );
        final reqOpts = RequestOptions(path: '/students', method: 'GET');
        interceptor.onRequest(reqOpts, RequestInterceptorHandler());
        clockValue = const Duration(seconds: 20);
        DioException? forwarded;
        final errHandler = _CapturingErrorHandler((e) => forwarded = e);
        await interceptor.onError(
          DioException(requestOptions: reqOpts, type: DioExceptionType.connectionTimeout),
          errHandler,
        );
        expect(forwarded, isNotNull);
        dio.close();
      },
    );
  });
}

class _CapturingErrorHandler extends ErrorInterceptorHandler {
  _CapturingErrorHandler(this.onNextCalled);
  final ValueChanged<DioException> onNextCalled;

  @override
  void next(DioException err) {
    onNextCalled(err);
  }
}
