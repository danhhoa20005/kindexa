import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/shell/session_scope.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/hn_management_layout.dart';
import 'package:school_mobile/core/widgets/hn_tactile_button.dart';
import 'package:school_mobile/core/widgets/lucian_inline_alert.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_release_info.dart';
import 'package:school_mobile/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:school_mobile/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/teacher_attendance_page.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/teacher_attendance_row_card.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/widgets/login_form.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/conversations_page.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/class_students_page.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/class_switcher.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_detail_sections.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/teacher_care_page.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/student_note_sheet.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_directory_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_employees_tab.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_home_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_inventory_safety_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/leave_request_form_page.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_today_ribbon.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/pickup_otp_reconciliation_memory.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/parent_pickup_sections.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_roster_tile.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_home_quick_actions.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/presentation/widgets/tuition_cards.dart';
import 'package:school_mobile/features/tuition/presentation/widgets/tuition_detail_sections.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChefDailyBloc extends MockBloc<ChefDailyEvent, ChefDailyState> implements ChefDailyBloc {}

class _MockHrDirectoryBloc extends MockBloc<HrDirectoryEvent, HrDirectoryState> implements HrDirectoryBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherAttendanceBloc extends MockBloc<TeacherAttendanceEvent, TeacherAttendanceState>
    implements TeacherAttendanceBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

class _MockClassStudentsBloc extends MockBloc<ClassStudentsEvent, ClassStudentsState> implements ClassStudentsBloc {}

class _MockTeacherCareBloc extends MockBloc<TeacherCareEvent, TeacherCareState> implements TeacherCareBloc {}

class _MockAuthRepo extends Mock implements AuthRepository {}

class _MockUnreadBadgesBloc extends MockBloc<UnreadBadgesEvent, UnreadBadgesState> implements UnreadBadgesBloc {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockClassroomRepo extends Mock implements ClassroomRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockKitchenOpsRepo extends Mock implements KitchenOpsRepository {}

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

class _MockAccountingOpsRepo extends Mock implements AccountingOpsRepository {}

class _MockChefSafetyInventoryBloc extends MockBloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState>
    implements ChefSafetyInventoryBloc {}

class _FakeAppUpdateRepo extends AppUpdateRepository {
  _FakeAppUpdateRepo({this.dismissedVersion, this.nextRelease});

  @override
  String get currentVersion => '0.3.1';

  @override
  bool get supportsDirectInstall => true;

  @override
  String? dismissedVersion;

  @override
  DateTime? lastAutoCheckAt;

  AppReleaseInfo? nextRelease;

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) async => Result.success(nextRelease);

  @override
  Future<void> dismissVersion(String version) async => dismissedVersion = AppReleaseInfo.normalizeVersion(version);

  @override
  Future<void> markAutoChecked(DateTime at) async => lastAutoCheckAt = at;
}

Widget _wrap(Widget child, {RoleTheme role = RoleTheme.teacher}) => MaterialApp(
  theme: AppTheme.build(role, Brightness.light),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  setUpAll(() {
    registerFallbackValue(const LoginCredentials(username: 'u', password: 'p'));
    registerFallbackValue(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
    registerFallbackValue(const ChefSafetyInventoryRefreshed());
  });

  group('Post-v0.3.1 Deep Audit Regressions — Safety, Concurrency & Preschool UX', () {
    testWidgets(
      '1. TeacherAttendanceRowCard giữ nguyên absent_permission & late trên giao diện 2 nút để bảo toàn hoàn tiền ăn',
      (tester) async {
        const student = StudentSummary(id: 's1', fullName: 'Bé Minh Khôi');
        const excusedRecord = AttendanceRecord(
          id: 'att-1',
          studentId: 's1',
          dateKey: '2026-12-17',
          rawStatus: 'absent_permission',
        );
        final selectedStatuses = <AttendanceStatus>[];

        await tester.pumpWidget(
          _wrap(
            TeacherAttendanceRowCard(
              row: AttendanceRow.fromServer(student, excusedRecord),
              enabled: true,
              onStatusSelected: selectedStatuses.add,
              onEditNote: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Có mặt'));
        await tester.pump();
        await tester.tap(find.text('Vắng'));
        await tester.pump();

        expect(selectedStatuses, [AttendanceStatus.present, AttendanceStatus.absentPermission]);
      },
    );

    testWidgets('2. SessionScope khi resume ở vai trò Phụ huynh giữ nguyên con đang chọn và làm mới UnreadBadgesBloc', (
      tester,
    ) async {
      await sl.reset();
      addTearDown(sl.reset);

      final auth = _MockAuthBloc();
      final unread = _MockUnreadBadgesBloc();
      final studentRepo = _MockStudentRepo();
      final classRepo = _MockClassroomRepo();
      final resumeNotifier = ValueNotifier<int>(0);
      addTearDown(resumeNotifier.dispose);

      const childA = StudentSummary(id: 'child-a', fullName: 'Bé Anh');
      const childB = StudentSummary(id: 'child-b', fullName: 'Bé Em');
      const session = AuthSession(
        user: AuthUser(
          id: 'p1',
          username: '0901234567',
          role: UserRole.parent,
          rawRole: 'parent',
          fullName: 'Phụ huynh',
          linkedStudentIds: ['child-a', 'child-b'],
        ),
        tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Kindexa A', status: 'active'),
      );

      when(() => auth.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: session));
      when(() => unread.state).thenReturn(const UnreadBadgesState());
      when(() => studentRepo.getMyChildren(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([childA, childB]));

      final unreadEvents = <UnreadBadgesEvent>[];
      when(() => unread.add(any())).thenAnswer((inv) {
        unreadEvents.add(inv.positionalArguments.single as UnreadBadgesEvent);
      });

      sl
        ..registerFactory<ChildSelectorBloc>(() => ChildSelectorBloc(GetMyChildren(studentRepo)))
        ..registerFactory<ClassSelectorBloc>(() => ClassSelectorBloc(GetMyClassrooms(classRepo)))
        ..registerFactory<UnreadBadgesBloc>(() => unread);

      final observedSelectedIds = <String?>[];
      late ChildSelectorBloc liveChildBloc;

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: auth,
          child: MaterialApp(
            home: SessionScope(
              resumeListenable: resumeNotifier,
              child: Builder(
                builder: (context) {
                  liveChildBloc = context.watch<ChildSelectorBloc>();
                  observedSelectedIds.add(liveChildBloc.state.selectedId);
                  return Text(liveChildBloc.state.selectedId ?? 'NONE');
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      liveChildBloc.add(const ChildSelected('child-b'));
      await tester.pumpAndSettle();
      expect(find.text('child-b'), findsOneWidget);

      observedSelectedIds.clear();
      unreadEvents.clear();

      // Giả lập app quay lại từ nền -> giữ nguyên child-b (không nháy qua null / child-a) và phát UnreadBadgesRefreshed!
      resumeNotifier.value++;
      await tester.pumpAndSettle();

      expect(find.text('child-b'), findsOneWidget);
      expect(observedSelectedIds.contains(null), isFalse);
      expect(observedSelectedIds.contains('child-a'), isFalse);
      expect(unreadEvents.whereType<UnreadBadgesRefreshed>(), isNotEmpty);
    });

    testWidgets('3. LoginForm tự thu gọn ô Mã trường khi người dùng sửa sang tài khoản khác sau SCHOOL_CODE_REQUIRED', (
      tester,
    ) async {
      final authRepo = _MockAuthRepo();
      final sessionEvents = SessionEvents();

      when(() => authRepo.login(any())).thenAnswer(
        (_) async => const Result.failure(ValidationFailure(code: 'SCHOOL_CODE_REQUIRED', message: 'Cần mã trường')),
      );

      final authBloc = AuthBloc(login: LoginUseCase(authRepo), repository: authRepo, sessionEvents: sessionEvents);

      await tester.pumpWidget(
        BlocProvider<AuthBloc>(
          create: (_) => authBloc,
          child: _wrap(const SingleChildScrollView(child: LoginForm())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mã trường'), findsNothing);

      await tester.enterText(find.byType(TextField).at(0), 'gv_trungten');
      await tester.enterText(find.byType(TextField).at(1), 'MatKhau@2026');
      await tester.tap(find.text('Đăng nhập'));
      await tester.pumpAndSettle();

      expect(authBloc.state.requiresSchoolCode, isTrue);
      expect(find.text('Mã trường'), findsOneWidget);

      // Đổi sang số điện thoại phụ huynh khác -> tự động ẩn ô Mã trường để hệ thống tự dò lại từ đầu.
      await tester.enterText(find.byType(TextField).at(0), '0901234567');
      await tester.pumpAndSettle();

      expect(authBloc.state.requiresSchoolCode, isFalse);
      expect(find.text('Mã trường'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await sessionEvents.dispose();
    });

    testWidgets('4. HandoverVerificationSheet xóa sạch các ô tích đối chiếu cũ khi đổi sang người đón khác', (
      tester,
    ) async {
      const item = PickupRosterItem(
        studentId: 's1',
        fullName: 'Bé Gia Hân',
        attendanceStatus: 'present',
        isPresentToday: true,
        scheduledPickup: PickupRecord(
          id: 'sp1',
          studentId: 's1',
          pickupDate: '2026-12-17',
          status: 'scheduled',
          picker: PickerInfo(
            pickerId: 'pk-uncle',
            fullName: 'Chú Tuấn',
            relationship: 'Chú',
            hasPhoto: true,
            photoUrl: 'https://example.com/uncle.jpg',
            vehicleType: 'car',
            vehiclePlate: '30H-123.45',
          ),
        ),
        pickerOptions: [PickupOption(key: 'pk-mom', pickerId: 'pk-mom', fullName: 'Mẹ Ngọc', relationship: 'mother')],
      );

      await tester.pumpWidget(_wrap(const HandoverVerificationSheet(item: item)));
      await tester.pumpAndSettle();

      for (final label in [
        'Đã đối chiếu danh tính người đón',
        'Đã đối chiếu ảnh người đón',
        'Đã đối chiếu phương tiện / biển số',
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      HnTactileButton confirmBtn() => tester.widget<HnTactileButton>(
        find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(HnTactileButton)),
      );
      expect(confirmBtn().onPressed, isNotNull);

      // Chuyển sang chọn Mẹ Ngọc -> mọi ô tích đối chiếu cũ của Chú Tuấn phải tự hủy để bắt buộc đối chiếu lại!
      await tester.ensureVisible(find.text('Mẹ Ngọc'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mẹ Ngọc'));
      await tester.pumpAndSettle();

      expect(confirmBtn().onPressed, isNull);
    });

    testWidgets(
      '5. TeacherRosterTile cho phép bấm nút Bàn giao ngoại lệ trên bé vắng (không kích hoạt chạm nhầm toàn thẻ) & cô lập OTP memory theo lớp',
      (tester) async {
        var handoverTapped = 0;
        const absentItem = PickupRosterItem(
          studentId: 's-absent',
          fullName: 'Bé Vắng Sáng',
          attendanceStatus: 'absent',
          isPresentToday: false,
          pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Mẹ Trang', relationship: 'mother')],
        );

        await tester.pumpWidget(
          _wrap(
            TeacherRosterTile(
              item: absentItem,
              busy: false,
              allowUndo: false,
              onHandover: () => handoverTapped++,
              onUndo: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final card = tester.widget<AppCard>(find.byType(AppCard));
        expect(card.onTap, isNull, reason: 'Không cho chạm nhầm nền thẻ đỏ của bé đang điểm danh vắng');
        expect(find.text('Bàn giao'), findsOneWidget);
        await tester.tap(find.text('Bàn giao'));
        await tester.pump();
        expect(handoverTapped, 1);

        // Kiểm chứng cô lập đối soát OTP giữa Lớp A và Lớp B.
        PickupOtpReconciliationMemory.clear();
        final exp = DateTime.now().add(const Duration(minutes: 5));
        PickupOtpReconciliationMemory.markUnknown('ch-class-a', expiresAt: exp, studentId: 'stu-a');
        PickupOtpReconciliationMemory.markUnknown('ch-class-b', expiresAt: exp, studentId: 'stu-b');
        PickupOtpReconciliationMemory.clearForRosterStudents({'stu-a'});
        expect(PickupOtpReconciliationMemory.isUnknown('ch-class-a'), isFalse);
        expect(PickupOtpReconciliationMemory.isUnknown('ch-class-b'), isTrue);
        PickupOtpReconciliationMemory.clear();
      },
    );

    testWidgets('6. ChefInventorySafetyView hiện cảnh báo đối soát khi hasUnknownWrite == true', (tester) async {
      final bloc = _MockChefSafetyInventoryBloc();
      when(() => bloc.state).thenReturn(
        const ChefSafetyInventoryState(
          status: LoadStatus.success,
          dateKey: '2026-12-17',
          unknownOutcome: true,
          submitFailure: TimeoutFailure(isMutation: true),
        ),
      );

      await tester.pumpWidget(
        BlocProvider<ChefSafetyInventoryBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ChefInventorySafetyView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LucianInlineAlert), findsWidgets);
      await tester.tap(find.byIcon(Icons.refresh_rounded).first);
      await tester.pump();
      verify(() => bloc.add(const ChefSafetyInventoryRefreshed())).called(1);
    });

    test(
      '7. ChefSafetyInventoryBloc giữ khóa unknownOutcome nếu getProcurementRequests lỗi khi đối soát lại',
      () async {
        final repo = _MockKitchenOpsRepo();
        when(
          () => repo.createProcurementRequest(
            category: any(named: 'category'),
            reason: any(named: 'reason'),
            items: any(named: 'items'),
            urgency: any(named: 'urgency'),
          ),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        when(
          () => repo.getSafetyDay(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(KitchenSafetyDayReport(dateKey: '2026-12-17')));
        when(() => repo.getFoodSamples(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenFoodSample>[]));
        when(() => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(KitchenInventoryAlerts()));
        when(() => repo.getInventory(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenInventoryLot>[]));
        when(() => repo.getInventoryTransactions(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenInventoryTransaction>[]));
        when(() => repo.getIngredients(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenIngredient>[]));
        when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenRequest>[]));
        when(() => repo.getProcurementItems(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<ProcurementCatalogItem>[]));
        when(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(() => repo.getSuppliers(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenSupplier>[]));
        when(() => repo.getEquipments(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenEquipment>[]));

        final bloc = ChefSafetyInventoryBloc(repo, clock: () => DateTime(2026, 12, 17, 9));
        addTearDown(bloc.close);

        bloc.add(const ChefProcurementRequestCreated(category: 'food', reason: 'Bổ sung sữa', items: []));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.hasUnknownWrite, isTrue);

        // Làm mới nhưng getProcurementRequests bị lỗi mạng -> PHẢI giữ nguyên khóa unknownOutcome!
        bloc.add(const ChefSafetyInventoryRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(bloc.state.hasUnknownWrite, isTrue);
      },
    );

    test('8. PrincipalOperationsBloc, AccountantTuitionBloc & ClassStudentsBloc không làm mất dữ liệu gốc khi lọc/tìm kiếm sớm lúc đang tải lần đầu', () async {
      // 8a. PrincipalOperationsBloc: lọc sớm khi classrooms đang rỗng vẫn nạp đủ classrooms + students.
      final prinRepo = _MockPrincipalOpsRepo();
      when(() => prinRepo.getClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([
          PrincipalClassroom(
            id: 'c1',
            name: 'Mầm 1',
            fullName: 'Lớp Mầm 1',
            ageGroup: '3-4',
            schoolYear: '2026-2027',
            campus: 'Cơ sở A',
            maxSize: 25,
            currentStudents: 1,
            status: 'active',
          ),
        ]),
      );
      when(
        () => prinRepo.getStudents(
          classroomId: any(named: 'classroomId'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          PrincipalStudent(
            id: 's1',
            studentCode: 'HS001',
            fullName: 'Bé Khôi',
            classroomId: 'c1',
            className: 'Mầm 1',
            status: 'enrolled',
          ),
        ]),
      );
      when(() => prinRepo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(<TeacherCandidate>[]));

      final prinBloc = PrincipalOperationsBloc(prinRepo);
      addTearDown(prinBloc.close);
      prinBloc
        ..add(const OperationsStarted())
        ..add(const OperationsStudentFilterChanged(search: 'Khôi'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(prinBloc.state.status, LoadStatus.success);
      expect(prinBloc.state.classrooms, hasLength(1));
      expect(prinBloc.state.students, hasLength(1));

      // 8b. AccountantTuitionBloc: tìm kiếm sớm khi periodInfo chưa kịp về vẫn nạp đầy đủ periodInfo (isClosed: true).
      final acctRepo = _MockAccountingOpsRepo();
      const month = AccountingMonth(year: 2026, month: 12);
      when(() => acctRepo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'closed')));
      when(() => acctRepo.getFinanceClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(<FinanceClassroom>[]));
      when(
        () => acctRepo.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(InvoicePageData(items: const [])));
      when(
        () => acctRepo.getDebtReport(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0)),
      );
      when(() => acctRepo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(<FeeScheduleEntry>[]));
      when(() => acctRepo.getRefundRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(<TuitionRefundEntry>[]));

      final acctBloc = AccountantTuitionBloc(acctRepo, initialMonth: month);
      addTearDown(acctBloc.close);
      acctBloc
        ..add(const AccountantTuitionStarted(month: month))
        ..add(const AccountantTuitionSearchChanged('Bảo'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(acctBloc.state.periodInfo?.isClosed, isTrue);

      // 8c. ClassStudentsBloc: tìm kiếm hủy ScopeChanged đang bay vẫn tải đủ cảnh báo dị ứng & điểm danh.
      final stuRepo = _MockStudentRepo();
      final attRepo = _MockAttendanceRepo();
      final clsRepo = _MockClassroomRepo();
      final firstCall = Completer<Result<StudentPage>>();
      var studentCalls = 0;
      when(
        () => stuRepo.getClassStudents(
          classroomId: 'c1',
          search: any(named: 'search'),
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) {
        studentCalls++;
        if (studentCalls == 1) return firstCall.future;
        return Future.value(
          const Result.success(
            StudentPage(
              items: [StudentSummary(id: 's1', fullName: 'Bé Khôi')],
              page: 1,
              hasMore: false,
              total: 1,
            ),
          ),
        );
      });
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-12-17', rawStatus: 'present'),
        ]),
      );
      when(() => clsRepo.getClassroomDietaryAlertMap('c1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success({
          's1': ClassroomStudentDietFlag(allergensSummary: 'Đậu phộng', hasMedicalNote: false),
        }),
      );

      final clsBloc = ClassStudentsBloc(
        getClassStudents: GetClassStudents(stuRepo),
        getClassAttendance: GetClassAttendance(attRepo),
        getDietaryAlerts: GetClassroomDietaryAlertMap(clsRepo),
        clock: () => DateTime(2026, 12, 17, 8),
        debounceDuration: Duration.zero,
      );
      addTearDown(clsBloc.close);
      clsBloc
        ..add(const ClassStudentsScopeChanged('c1'))
        ..add(const ClassStudentsSearchChanged('Khôi'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(clsBloc.state.dietFlagFor('s1')?.allergensSummary, 'Đậu phộng');
      expect(clsBloc.state.attendanceByStudent['s1']?.status, AttendanceStatus.present);
    });

    test(
      '9. AppUpdateBloc auto-check nạp availableRelease cho thẻ Menu thụ động mà không bật lại popup đã Để sau',
      () async {
        const release032 = AppReleaseInfo(
          tagName: 'v0.3.2',
          version: '0.3.2',
          releaseNotes: 'Sửa lỗi & tối ưu',
          htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.3.2',
        );
        final repo = _FakeAppUpdateRepo(dismissedVersion: '0.3.2', nextRelease: release032);
        final bloc = AppUpdateBloc(repository: repo, now: () => DateTime.utc(2026, 12, 17, 8));
        addTearDown(bloc.close);

        bloc.add(const AppUpdateAutoCheckRequested());
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.autoPromptTick, 0, reason: 'Không bật lại hộp thoại tự động cho bản đã bấm Để sau');
        expect(bloc.state.availableRelease, release032, reason: 'Vẫn cung cấp release cho thẻ Có phiên bản mới ở Menu');
      },
    );

    testWidgets(
      '10. Fast-First Mobile & 100% Full Access: Chef ưu tiên Suất ăn lên đầu, bảng đối soát mở 1 chạm & HR giới hạn danh bạ thông minh',
      (tester) async {
        // 10a. ChefHomeView: Suất ăn theo lớp nằm TRÊN Thực đơn hôm nay & bảng chi tiết đối soát mở rộng 1 chạm
        final chefBloc = _MockChefDailyBloc();
        when(() => chefBloc.state).thenReturn(
          const ChefDailyState(
            status: LoadStatus.success,
            dateKey: '2026-12-17',
            servingPlan: DailyServingPlan(
              dateKey: '2026-12-17',
              totalEnrolledStudents: 24,
              totalStudentsPresent: 22,
              totalRecommendedServings: 22,
              classBreakdown: [
                ClassroomServingPlan(
                  classroomId: 'c1',
                  className: 'Lớp Mầm 1',
                  totalEnrolledStudents: 24,
                  actualPresentStudents: 22,
                  recommendedServings: 22,
                  attendanceComplete: true,
                ),
              ],
            ),
            todayMenuDay: KitchenMenuDay(
              dayOfWeek: 'thursday',
              breakfast: KitchenMenuMeal(items: [KitchenMenuMealItem(dishName: 'Cháo yến mạch')]),
            ),
            reconciliation: KitchenReconciliationReport(
              dateKey: '2026-12-17',
              totalPlanned: 22,
              totalCooked: 22,
              totalDelivered: 22,
              totalReceived: 22,
              rows: [ReconciliationRow(classroomId: 'c1', className: 'Lớp Mầm 1', planned: 22, cooked: 22)],
            ),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<ChefDailyBloc>.value(
              value: chefBloc,
              child: ChefHomeView(now: DateTime.utc(2026, 12, 17, 2)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Thực đơn hôm nay'), 200);
        final servingsTop = tester.getTopLeft(find.text('Suất ăn theo lớp')).dy;
        final menuTop = tester.getTopLeft(find.text('Thực đơn hôm nay')).dy;
        expect(servingsTop, lessThan(menuTop));

        final recCollapsible = find.byKey(const ValueKey('chef_reconciliation_detail_collapsible'));
        await tester.scrollUntilVisible(recCollapsible, 200);
        await tester.ensureVisible(recCollapsible);
        await tester.pumpAndSettle();
        await tester.tap(recCollapsible);
        await tester.pumpAndSettle();
        expect(find.textContaining('Đối chiếu suất theo lớp'), findsOneWidget);

        // 10b. HrEmployeesTab: danh sách > 5 nhân sự không lọc mặc định hiện 5 thẻ + nút Xem tất cả (7)
        final hrBloc = _MockHrDirectoryBloc();
        final employees7 = [
          for (var i = 1; i <= 7; i++)
            HrEmployee(
              id: 'e$i',
              employeeCode: 'NV0$i',
              fullName: 'Nhân sự Kiểm thử $i',
              position: 'teacher',
              payrollRole: 'teacher',
              status: 'active',
            ),
        ];
        final hrState = HrDirectoryState(status: LoadStatus.success, employees: employees7);
        when(() => hrBloc.state).thenReturn(hrState);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<HrDirectoryBloc>.value(
              value: hrBloc,
              child: Scaffold(
                body: SingleChildScrollView(child: HrEmployeesTab(state: hrState)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Nhân sự Kiểm thử 5'), findsOneWidget);
        expect(find.text('Nhân sự Kiểm thử 7'), findsNothing);
        expect(find.text('Xem tất cả (7)'), findsOneWidget);

        await tester.ensureVisible(find.text('Xem tất cả (7)'));
        await tester.tap(find.text('Xem tất cả (7)'));
        await tester.pumpAndSettle();
        expect(find.text('Nhân sự Kiểm thử 7'), findsOneWidget);
        expect(find.text('Thu gọn danh sách'), findsOneWidget);

        // 10c. HnCollapsibleSection hỗ trợ reducedMotion = true
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: _wrap(
              const HnCollapsibleSection(
                title: 'Chi tiết thử nghiệm',
                subtitle: 'Bấm để mở',
                child: Text('Nội dung bên trong ngăn kéo'),
              ),
            ),
          ),
        );
        expect(find.text('Nội dung bên trong ngăn kéo'), findsNothing);
        await tester.tap(find.text('Chi tiết thử nghiệm'));
        await tester.pump();
        expect(find.text('Nội dung bên trong ngăn kéo'), findsOneWidget);
      },
    );

    testWidgets(
      '11. Preschool Child-Watching Speed: ẩn thanh tìm kiếm mặc định trên 3 màn lớp, mở qua kính lúp & ưu tiên trẻ có lưu ý/người đón không cần cuộn',
      (tester) async {
        final classBloc = _MockClassSelectorBloc();
        when(() => classBloc.state).thenReturn(
          const ClassSelectorState(
            status: LoadStatus.success,
            classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 2)],
            selectedId: 'c1',
          ),
        );

        // 11a. TeacherAttendanceView ẩn AppSearchBar mặc định, bấm kính lúp mới mở
        final attBloc = _MockTeacherAttendanceBloc();
        when(() => attBloc.state).thenReturn(
          const TeacherAttendanceState(
            classroomId: 'c1',
            dateKey: '2026-12-17',
            status: LoadStatus.success,
            rows: [
              AttendanceRow(
                student: StudentSummary(id: 's1', fullName: 'Bé Minh Khôi'),
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          _wrap(
            MultiBlocProvider(
              providers: [
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherAttendanceBloc>.value(value: attBloc),
              ],
              child: const TeacherAttendanceView(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsNothing);
        await tester.tap(find.byTooltip('Tìm kiếm'));
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsOneWidget);

        // 11b. ClassStudentsView ẩn AppSearchBar mặc định + có nút Bàn giao trả trẻ 1 chạm
        final clsStudentsBloc = _MockClassStudentsBloc();
        when(() => clsStudentsBloc.state).thenReturn(
          const ClassStudentsState(
            classroomId: 'c1',
            status: LoadStatus.success,
            students: [StudentSummary(id: 's1', fullName: 'Bé Minh Khôi')],
            total: 1,
          ),
        );
        await tester.pumpWidget(
          _wrap(
            MultiBlocProvider(
              providers: [
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<ClassStudentsBloc>.value(value: clsStudentsBloc),
              ],
              child: const ClassStudentsView(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsNothing);
        expect(find.text('Bàn giao trả trẻ'), findsOneWidget);
        await tester.tap(find.byTooltip('Tìm kiếm'));
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsOneWidget);

        // 11c. TeacherPickupView ẩn AppSearchBar mặc định & tìm được theo tên người đón khi bấm kính lúp
        final pickupBloc = _MockTeacherPickupBloc();
        const pickupState = TeacherPickupState(
          classroomId: 'c1',
          status: LoadStatus.success,
          classRoster: PickupClassRoster(
            classroomId: 'c1',
            classroomName: 'Mầm 1',
            pickupDate: '2026-12-17',
            summary: PickupRosterSummary(totalStudents: 1, presentCount: 1, waitingCount: 1),
            roster: [
              PickupRosterItem(
                studentId: 's1',
                fullName: 'Bé Gia Hân',
                attendanceStatus: 'present',
                isPresentToday: true,
                pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Bà Ngoại Lan')],
              ),
            ],
          ),
        );
        when(() => pickupBloc.state).thenReturn(pickupState);
        expect(pickupState.copyWith(searchQuery: 'bà ngoại lan').visibleRoster.single.fullName, 'Bé Gia Hân');

        await tester.pumpWidget(
          _wrap(
            MultiBlocProvider(
              providers: [
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
              ],
              child: TeacherPickupView(clock: () => DateTime.utc(2026, 12, 17, 8)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsNothing);
        await tester.tap(find.byTooltip('Tìm kiếm'));
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsOneWidget);

        // 11d. HandoverVerificationSheet với 5 người thân vẫn giữ ô tích đối chiếu ngay phía trên người đón phụ
        final item5Pickers = PickupRosterItem(
          studentId: 's1',
          fullName: 'Bé Gia Hân',
          attendanceStatus: 'present',
          isPresentToday: true,
          pickerOptions: [
            for (var i = 1; i <= 5; i++)
              PickupOption(key: 'pk$i', pickerId: 'pk$i', fullName: 'Người thân $i', relationship: 'other'),
          ],
        );
        await tester.pumpWidget(_wrap(HandoverVerificationSheet(item: item5Pickers)));
        await tester.pumpAndSettle();
        final verifyTop = tester.getTopLeft(find.text('Đã đối chiếu danh tính người đón')).dy;
        final extraTop = tester.getTopLeft(find.text('Người đón trong hồ sơ bé')).dy;
        expect(verifyTop, lessThan(extraTop));

        // 11e. TeacherCareView tự động đẩy bé có lưu ý riêng lên trên bé chưa có lưu ý
        final careBloc = _MockTeacherCareBloc();
        when(() => careBloc.state).thenReturn(
          const TeacherCareState(
            classroomId: 'c1',
            dateKey: '2026-12-17',
            status: LoadStatus.success,
            students: [
              StudentSummary(id: 's-normal', fullName: 'Bé Bình Thường'),
              StudentSummary(id: 's-note', fullName: 'Bé Cần Chú Ý'),
            ],
            draft: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-17', notes: {'s-note': 'Ho nhẹ buổi trưa'}),
            baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-17'),
          ),
        );
        await tester.pumpWidget(
          _wrap(
            MultiBlocProvider(
              providers: [
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherCareBloc>.value(value: careBloc),
              ],
              child: const TeacherCareView(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final customScroll = find
            .descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
            .first;
        await tester.scrollUntilVisible(find.text('Bé Cần Chú Ý'), 200, scrollable: customScroll);
        await tester.scrollUntilVisible(find.text('Bé Bình Thường'), 200, scrollable: customScroll);
        expect(
          tester.getTopLeft(find.text('Bé Cần Chú Ý')).dy,
          lessThan(tester.getTopLeft(find.text('Bé Bình Thường')).dy),
        );
      },
    );

    test('12a. CreatePickupBloc tự chọn sẵn người đón đầu tiên & TeacherAttendanceBloc gắn đơn xin nghỉ vào dòng điểm danh', () async {
      final stuRepo = _MockStudentRepo();
      final pickRepo = _MockPickupRepoForCreate();
      when(() => stuRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          StudentDetail(
            summary: StudentSummary(id: 's1', fullName: 'Bé Minh Anh'),
            authorizedPickers: [
              AuthorizedPicker(id: 'pk-first', fullName: 'Ông Nội', relationship: 'Ông'),
              AuthorizedPicker(id: 'pk-second', fullName: 'Bà Ngoại', relationship: 'Bà'),
            ],
          ),
        ),
      );
      final createBloc = CreatePickupBloc(
        getStudentDetail: GetStudentDetail(stuRepo),
        createPickup: CreatePickup(pickRepo),
        today: () => '2026-12-17',
      )..add(const CreatePickupStarted(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(createBloc.state.selectedPickerId, 'pk-first');
      expect(createBloc.state.isDirty, isFalse);
      await createBloc.close();

      final attRepo = _MockAttendanceRepo();
      when(
        () => stuRepo.getClassStudents(
          classroomId: 'c1',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          StudentPage(
            items: [StudentSummary(id: 's1', fullName: 'Bé Minh Anh')],
            page: 1,
            hasMore: false,
            total: 1,
          ),
        ),
      );
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: '2026-12-17',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final attBloc = TeacherAttendanceBloc(
        getClassStudents: GetClassStudents(stuRepo),
        getClassAttendance: GetClassAttendance(attRepo),
        saveClassAttendance: SaveClassAttendance(attRepo),
        clock: () => DateTime.utc(2026, 12, 17, 1),
        leaveLookup: ({required classroomId, required dateKey, cancellation}) async => const {
          's1': AttendanceLeaveNotice(studentId: 's1', status: 'pending', reason: 'Bé sốt nhẹ'),
        },
      )..add(const TeacherAttendanceScopeChanged(classroomId: 'c1', dateKey: '2026-12-17'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(attBloc.state.rows.single.leaveNotice?.reason, 'Bé sốt nhẹ');
      await attBloc.close();
    });

    testWidgets('12b. Parent & Teacher Friction Busters UI: nhập lý do nghỉ và lưu ý riêng, '
        'đối chiếu đơn nghỉ trên thẻ điểm danh, nhắc nháp chưa lưu & sao chép tiền/SĐT 1 chạm', (tester) async {
      await sl.reset();
      addTearDown(sl.reset);

      final copiedTexts = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments;
            if (args is Map && args['text'] is String) {
              copiedTexts.add(args['text'] as String);
            }
          }
          return null;
        },
      );
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      // 1. Thẻ điểm danh hiển thị đơn xin nghỉ & thanh đáy nhắc rõ bản nháp chưa lưu
      final classBloc = _MockClassSelectorBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 1)],
          selectedId: 'c1',
        ),
      );
      final attBloc = _MockTeacherAttendanceBloc();
      final dirtyRow = AttendanceRow.fromServer(
        const StudentSummary(id: 's1', fullName: 'Bé Minh Anh'),
        null,
        leaveNotice: const AttendanceLeaveNotice(studentId: 's1', status: 'pending', reason: 'Bé sốt nhẹ'),
      ).withDraft(status: AttendanceStatus.present);
      when(() => attBloc.state).thenReturn(
        TeacherAttendanceState(classroomId: 'c1', dateKey: '2026-12-17', status: LoadStatus.success, rows: [dirtyRow]),
      );
      await tester.pumpWidget(
        _wrap(
          MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherAttendanceBloc>.value(value: attBloc),
            ],
            child: TeacherAttendanceView(clock: () => DateTime.utc(2026, 12, 17, 1)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đơn nghỉ chờ duyệt: Bé sốt nhẹ'), findsOneWidget);
      expect(find.textContaining('Chưa lưu · 1 bé'), findsOneWidget);

      // 2. TuitionSummaryCard, TuitionBreakdownCard & StudentParentsSection có nút sao chép 1 chạm
      await tester.pumpWidget(
        _wrap(
          const SingleChildScrollView(
            child: Column(
              children: [
                TuitionSummaryCard(totalRemaining: 2290000, unpaidCount: 1),
                TuitionBreakdownCard(
                  invoice: TuitionInvoice(
                    id: 'inv-1',
                    studentId: 's1',
                    period: '2026-12',
                    status: 'unpaid',
                    tuitionBase: 2000000,
                    mealFee: 290000,
                    totalAmount: 2290000,
                    paidAmount: 0,
                  ),
                ),
                StudentParentsSection(
                  parents: [StudentParentContact(fullName: 'Chị Ngọc', relationship: 'mother', phone: '0901234567')],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sao chép số tiền'), findsNWidgets(2));
      expect(find.byTooltip('Sao chép số điện thoại'), findsOneWidget);
      await tester.tap(find.text('Sao chép số tiền').first);
      await tester.pump();
      expect(find.textContaining('Đã sao chép số tiền'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Sao chép số điện thoại'));
      await tester.tap(find.byTooltip('Sao chép số điện thoại'));
      await tester.pump();
      expect(copiedTexts, ['2290000', '0901234567']);

      // 3. LeaveRequestFormPage & showStudentNoteSheet chỉ ghi nhận nội dung tự nhập
      final leaveFormBloc = _MockLeaveFormBlocForFast();
      when(() => leaveFormBloc.state).thenReturn(const LeaveRequestFormState());
      sl.registerFactory<LeaveRequestFormBloc>(() => leaveFormBloc);
      final childBloc = _MockChildSelectorBloc();
      when(() => childBloc.state).thenReturn(
        const ChildSelectorState(
          status: LoadStatus.success,
          children: [StudentSummary(id: 's1', fullName: 'Bé Minh Anh', className: 'Lớp Mầm 1')],
          selectedId: 's1',
        ),
      );
      await tester.pumpWidget(
        _wrap(
          BlocProvider<ChildSelectorBloc>.value(
            value: childBloc,
            child: LeaveRequestFormPage(clock: () => DateTime.utc(2026, 12, 18)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nghỉ hôm nay'), findsOneWidget);
      expect(find.text('Bé sốt / mệt, xin nghỉ ở nhà theo dõi'), findsNothing);
      await tester.enterText(find.byType(TextField), 'Bé sốt / mệt, xin nghỉ ở nhà theo dõi');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Bé sốt / mệt, xin nghỉ ở nhà theo dõi',
      );

      String? savedNote;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => TextButton(
              onPressed: () async {
                savedNote = await showStudentNoteSheet(ctx, studentName: 'Bé Minh Anh', initialNote: '');
              },
              child: const Text('OPEN_NOTE'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_NOTE'));
      await tester.pumpAndSettle();
      expect(find.text('Bé ăn ngon miệng, hết suất'), findsNothing);
      await tester.enterText(find.byType(TextField), 'Bé ăn ngon miệng, hết suất');
      await tester.pump();
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(savedNote, 'Bé ăn ngon miệng, hết suất');
    });

    testWidgets('13. Chống ngợp người dùng mới (cỡ chữ tiêu chuẩn): gợi ý đăng nhập rõ, không lặp Điểm danh ở cuối '
        'TeacherHome, gom 1 thẻ chăm sóc riêng êm dịu, thu gọn danh sách lớp đông, ẩn lọc rỗng ở Chat & Đón trẻ', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 't1', username: 'gv1', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan'),
            tenant: Tenant(id: 'tn1', code: 'HN', name: 'Kindexa', status: 'active'),
          ),
        ),
      );

      // 13a. LoginForm hiển thị gợi ý nhập SĐT/tài khoản và mật khẩu bàn giao
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: _wrap(const SingleChildScrollView(child: LoginForm())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Số điện thoại hoặc tài khoản trường cấp'), findsOneWidget);
      expect(find.text('Nhập mật khẩu được bàn giao'), findsOneWidget);

      // 13b. TeacherQuickActionsSection bỏ ô Điểm danh lặp lần 4, chỉ giữ 2 ô bổ trợ gọn
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(value: authBloc, child: _wrap(const TeacherQuickActionsSection())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Điểm danh'), findsNothing);
      expect(find.text('Sổ chăm sóc'), findsOneWidget);
      expect(find.text('Thông báo lớp'), findsOneWidget);

      // 13c. ParentTodayRibbonSection khi chưa có ghi nhận riêng chỉ hiện 1 thẻ êm dịu thay vì 4 hộp rỗng
      await tester.pumpWidget(
        _wrap(
          ParentTodayRibbonSection(
            attendance: const HomeSectionState(
              status: LoadStatus.success,
              data: TodayAttendance(status: 'present'),
            ),
            personalCare: const HomeSectionState(status: LoadStatus.empty),
            classCare: const HomeSectionState(
              status: LoadStatus.success,
              data: TodayClassCare(dateKey: '2026-12-17', meals: 'Lớp ăn hết suất'),
            ),
            showAttendance: true,
            showCare: true,
            showAttendanceBadge: false,
            onSeeDetail: () {},
            onAttendanceTap: () {},
            onCareTap: () {},
            onRetryAttendance: () {},
          ),
          role: RoleTheme.parent,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('parent_personal_care_calm_empty')), findsOneWidget);
      expect(find.text('Chưa có ghi nhận riêng cho bé'), findsOneWidget);

      // 13d. TeacherCareView khi lớp đông (> 6 bé) thu gọn danh sách học sinh sau 3 bé đầu + nút mở rộng 1 chạm
      final classBloc = _MockClassSelectorBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 8)],
          selectedId: 'c1',
        ),
      );
      final careBloc = _MockTeacherCareBloc();
      when(() => careBloc.state).thenReturn(
        TeacherCareState(
          classroomId: 'c1',
          dateKey: '2026-12-17',
          status: LoadStatus.success,
          students: [for (var i = 1; i <= 8; i++) StudentSummary(id: 's$i', fullName: 'Bé Thứ $i')],
          draft: const CareReportDraft(classroomId: 'c1', dateKey: '2026-12-17'),
          baseline: const CareReportDraft(classroomId: 'c1', dateKey: '2026-12-17'),
        ),
      );
      await tester.pumpWidget(
        _wrap(
          MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherCareBloc>.value(value: careBloc),
            ],
            child: const TeacherCareView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nhận xét cả lớp'), findsOneWidget);
      expect(find.textContaining('gợi ý nhanh'), findsNothing);
      final careScroll = find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('teacher_care_toggle_students')),
        220,
        scrollable: careScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Xem danh sách (5 bé)'), findsOneWidget);
      expect(find.text('Bé Thứ 8'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('teacher_care_toggle_students')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Bé Thứ 8'), 220, scrollable: careScroll);
      expect(find.text('Bé Thứ 8'), findsOneWidget);

      // 13e. ConversationsView mới tinh (0 hội thoại) ẩn thanh tìm kiếm & chip lọc thừa; bấm kính lúp mới mở
      final convBloc = _MockConversationsBlocForCalm();
      when(() => convBloc.state).thenReturn(const ConversationsState(status: LoadStatus.empty));
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ConversationsBloc>.value(value: convBloc),
          ],
          child: _wrap(const ConversationsView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppSearchBar), findsNothing);
      expect(find.text('Đã lưu trữ'), findsNothing);
      await tester.tap(find.byTooltip('Tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.byType(AppSearchBar), findsOneWidget);

      // 13f. ParentPickupSections mới tinh (0 bản ghi) ẩn 4 chip lọc ngày & hộp lịch sử rỗng
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: _wrap(
            ParentPickupSections(
              state: const ParentPickupState(
                studentId: 's1',
                todayKey: '2026-12-17',
                status: LoadStatus.success,
                authorizedPickers: [AuthorizedPicker(id: 'p1', fullName: 'Mẹ Bé', relationship: 'mother')],
              ),
              onRequestChangePickers: () {},
              onDateChanged: (_) {},
              onPickDate: () {},
              onCancelPickup: (_) {},
              onRetry: () {},
              onSchedulePickup: () {},
            ),
            role: RoleTheme.parent,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chọn ngày'), findsNothing);
      expect(find.text('Lịch sử bàn giao gần đây'), findsNothing);
      expect(find.text('Đăng ký người đón'), findsOneWidget);
      expect(find.text('Người được phép đón'), findsOneWidget);
    });

    testWidgets(
      '14. Deep Bug Audit Regressions: lịch điểm danh trên màn < 500dp & vuốt Back đóng tìm kiếm, '
      'chip xin nghỉ tối Chủ nhật chuẩn Thứ Hai, đổi lớp đón trả < 440dp khi lớp trống, lọc SĐT bị che & giữ dấu câu ghi chú',
      (tester) async {
        await sl.reset();
        addTearDown(sl.reset);

        final copiedTexts = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              final args = call.arguments;
              if (args is Map && args['text'] is String) {
                copiedTexts.add(args['text'] as String);
              }
            }
            return null;
          },
        );
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        // 14a. Điện thoại < 500dp (390x844): TeacherAttendanceView luôn hiển thị AppDateSelector trên hôm nay
        // và vuốt Back đóng ô tìm kiếm trước thay vì thoát trang hay bật hộp thoại hủy nháp.
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final authBloc = _MockAuthBloc();
        when(() => authBloc.state).thenReturn(
          const AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(id: 't1', username: 'gv1', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan'),
              tenant: Tenant(id: 'tn1', code: 'HN', name: 'Kindexa', status: 'active'),
            ),
          ),
        );

        final classBloc = _MockClassSelectorBloc();
        when(() => classBloc.state).thenReturn(
          const ClassSelectorState(
            status: LoadStatus.success,
            classrooms: [
              Classroom(id: 'c1', name: 'Mầm 1', studentCount: 0),
              Classroom(id: 'c2', name: 'Mầm 2', studentCount: 15),
            ],
            selectedId: 'c1',
          ),
        );

        final attBloc = _MockTeacherAttendanceBloc();
        final dirtyRow = AttendanceRow.fromServer(
          const StudentSummary(id: 's1', fullName: 'Bé Minh Anh'),
          null,
        ).withDraft(status: AttendanceStatus.present);
        when(() => attBloc.state).thenReturn(
          TeacherAttendanceState(
            classroomId: 'c1',
            dateKey: '2026-12-17',
            status: LoadStatus.success,
            rows: [dirtyRow],
          ),
        );

        await tester.pumpWidget(
          _wrap(
            MultiBlocProvider(
              providers: [
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherAttendanceBloc>.value(value: attBloc),
              ],
              child: TeacherAttendanceView(clock: () => DateTime.utc(2026, 12, 17, 1)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AppDateSelector), findsOneWidget);

        await tester.tap(find.byTooltip('Tìm kiếm'));
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(AppSearchBar), findsNothing);
        expect(find.text('Bỏ thay đổi chưa lưu?'), findsNothing);

        // 14b. TeacherPickupView ở màn < 440dp khi lớp hiện tại trống vẫn hiển thị ClassSwitcher để đổi sang lớp khác
        final pickupBloc = _MockTeacherPickupBloc();
        when(() => pickupBloc.state).thenReturn(const TeacherPickupState(classroomId: 'c1', status: LoadStatus.empty));
        await tester.pumpWidget(
          _wrap(
            MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
              ],
              child: TeacherPickupView(clock: () => DateTime.utc(2026, 12, 17, 8)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ClassSwitcher), findsOneWidget);

        // 14c. Tối Chủ nhật (20/12/2026): LeaveRequestFormPage ẩn chip "Nghỉ hôm nay", chip "Ngày mai" chọn đúng Thứ Hai 21/12/2026
        final leaveFormBloc = _MockLeaveFormBlocForFast();
        when(() => leaveFormBloc.state).thenReturn(const LeaveRequestFormState());
        sl.registerFactory<LeaveRequestFormBloc>(() => leaveFormBloc);
        final childBloc = _MockChildSelectorBloc();
        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(
            status: LoadStatus.success,
            children: [StudentSummary(id: 's1', fullName: 'Bé Minh Anh', className: 'Lớp Mầm 1')],
            selectedId: 's1',
          ),
        );
        // 2026-12-20 13:00 UTC = 20:00 ICT tối Chủ nhật
        await tester.pumpWidget(
          _wrap(
            BlocProvider<ChildSelectorBloc>.value(
              value: childBloc,
              child: LeaveRequestFormPage(clock: () => DateTime.utc(2026, 12, 20, 13)),
            ),
            role: RoleTheme.parent,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Nghỉ hôm nay'), findsNothing);
        expect(find.text('Ngày mai'), findsOneWidget);
        await tester.tap(find.text('Ngày mai'));
        await tester.pumpAndSettle();
        expect(find.text('21/12/2026'), findsNWidgets(2));
        expect(find.text('22/12/2026'), findsNothing);

        // 14d. StudentParentsSection ẩn nút sao chép khi SĐT bị che (090****567) / khoảng trắng, và chuẩn hóa SĐT có dấu cách
        await tester.pumpWidget(
          _wrap(
            const SingleChildScrollView(
              child: StudentParentsSection(
                parents: [
                  StudentParentContact(fullName: 'Mẹ Đã Che', relationship: 'mother', phone: '090****567'),
                  StudentParentContact(fullName: 'Bố Rỗng', relationship: 'father', phone: '   '),
                  StudentParentContact(fullName: 'Bố Số Thật', relationship: 'father', phone: '090 123-4567'),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byTooltip('Sao chép số điện thoại'), findsOneWidget);
        await tester.tap(find.byTooltip('Sao chép số điện thoại'));
        await tester.pump();
        expect(copiedTexts, ['0901234567']);

        // 14e. showStudentNoteSheet giữ nguyên dấu câu khi lưu lại
        String? finalNote;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (ctx) => TextButton(
                onPressed: () async {
                  finalNote = await showStudentNoteSheet(
                    ctx,
                    studentName: 'Bé Minh Anh',
                    initialNote: 'Sáng nay bé ngoan.',
                  );
                },
                child: const Text('OPEN_SHEET'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OPEN_SHEET'));
        await tester.pumpAndSettle();
        expect(find.text('Bé ăn ngon miệng, hết suất'), findsNothing);
        expect(find.text('Sáng nay bé ngoan.'), findsOneWidget);
        await tester.tap(find.text('Lưu'));
        await tester.pumpAndSettle();
        expect(finalNote, 'Sáng nay bé ngoan.');

        // 14f. AccountPage khi tìm kiếm tìm thấy mục Hỗ trợ/Chẩn đoán và ẩn nút Đăng xuất bên dưới kết quả
        final settingsBloc = _MockSettingsBlocForAudit();
        when(() => settingsBloc.state).thenReturn(const SettingsState());
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
            ],
            child: _wrap(const AccountPage()),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Tìm trong Menu'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'chẩn đoán');
        await tester.pumpAndSettle();
        expect(find.text('Mã chẩn đoán hỗ trợ'), findsOneWidget);
        expect(find.text('Đăng xuất'), findsNothing);
      },
    );
  });
}

class _MockPickupRepoForCreate extends Mock implements PickupRepository {}

class _MockLeaveFormBlocForFast extends MockBloc<LeaveRequestFormEvent, LeaveRequestFormState>
    implements LeaveRequestFormBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockConversationsBlocForCalm extends MockBloc<ConversationsEvent, ConversationsState>
    implements ConversationsBloc {}

class _MockSettingsBlocForAudit extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}
