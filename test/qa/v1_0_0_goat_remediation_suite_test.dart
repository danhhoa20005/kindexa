import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/constants/preschool_enums.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_fee_schedule_sheet.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:school_mobile/features/announcements/domain/usecases/announcements_usecases.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcement_form_page.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/feedback/domain/entities/parent_feedback.dart';
import 'package:school_mobile/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:school_mobile/features/feedback/domain/usecases/feedback_usecases.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_incidents_handover_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_emergency_banner.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_drilldown_mapper.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_employee_form_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/class_meal_cancellation_sheet.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_edit_page.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/pickup_record_card.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/quick_add_authorized_picker_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/internal_directive_sheet.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:school_mobile/l10n/gen/app_localizations_vi.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSystemNotificationService extends Mock implements SystemNotificationService {}

class _MockAccountingRepo extends Mock implements AccountingOpsRepository {}

class _MockKitchenRepo extends Mock implements KitchenOpsRepository {}

class _MockAnnouncementsRepo extends Mock implements AnnouncementsRepository {}

class _MockChatRepo extends Mock implements ChatRepository {}

class _MockFeedbackRepo extends Mock implements FeedbackRepository {}

class _MockLeaveRequestRepo extends Mock implements LeaveRequestRepository {}

class _MockPersonalProfileRepo extends Mock implements PersonalProfileRepository {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockNutritionBloc extends MockBloc<NutritionEvent, NutritionState> implements NutritionBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockGuardSafetyBloc extends MockBloc<GuardSafetyEvent, GuardSafetyState> implements GuardSafetyBloc {}

Widget _wrapApp(Widget child, {RoleTheme role = RoleTheme.parent, Locale locale = const Locale('vi')}) => MaterialApp(
  theme: AppTheme.build(role, Brightness.light),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(
      const PayRefundInput(refundId: 'rf-1', paidDate: '2026-12-03', method: 'cash', documentNumber: 'PC-1'),
    );
    registerFallbackValue(
      const NutritionMealCancellationCreated(
        CreateClassMealCancellationParams(
          classroomId: 'cls-1',
          targetDateKey: '2026-12-04',
          cancelledMeals: ['lunch'],
          title: 'Liên hoan lớp',
        ),
      ),
    );
    registerFallbackValue(
      const ParentPickupAuthorizedPickerAdded(
        AuthorizedPickerDraftItem(fullName: 'Ông Nội', phone: '0912345678', relationship: 'Ông nội'),
      ),
    );
    registerFallbackValue(
      const FeedbackDraft(
        studentId: 'stu-1',
        category: FeedbackCategory.general,
        subject: 'Góp ý thực đơn',
        message: 'Nội dung góp ý đủ mười ký tự.',
      ),
    );
    registerFallbackValue(
      LeaveRequestDraft(
        studentId: 'stu-1',
        startDate: DateTime(2026, 12, 22),
        endDate: DateTime(2026, 12, 22),
        reason: 'Bé nghỉ ốm tại nhà',
      ),
    );
    registerFallbackValue(const UpdatePersonalProfileInput(fullName: 'Trần Minh Tâm'));
    registerFallbackValue(
      const RequestPickupOtpParams(studentId: 'stu-1', fullName: 'Chú Tuấn', phone: '0912345678', relationship: 'Chú'),
    );
  });

  setUp(() {
    AppLocale.setLanguageCode('vi');
    PrincipalDirectiveDraftMemory.clear();
  });

  group('REM-05 — PushNotificationBloc cold-start 401 & cross-account local tap guard', () {
    test('xóa khay thông báo OS khi phiên chưa đăng nhập và chặn local tap hội thoại ngoài quyền', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
      final service = _MockSystemNotificationService();
      final tapController = StreamController<String>.broadcast();
      addTearDown(tapController.close);

      when(() => service.onNotificationTapRoute).thenAnswer((_) => tapController.stream);
      when(service.getPermissionStatus).thenAnswer((_) async => SystemNotificationPermission.granted);
      when(service.consumeInitialRoute).thenAnswer((_) async => null);
      when(service.cancelAll).thenAnswer((_) async {});

      final verifiedIds = <String>[];
      final bloc = PushNotificationBloc(
        notificationService: service,
        preferences: prefs,
        verifyConversationAccess: (convId) async {
          verifiedIds.add(convId);
          if (convId == 'conv-expired') return PushTargetAccessResult.sessionInvalidated;
          return convId == 'conv-allowed' ? PushTargetAccessResult.allowed : PushTargetAccessResult.forbiddenOrMissing;
        },
      );
      addTearDown(bloc.close);

      // 1) Cold-start 401 / unauthenticated session update phải gọi cancelAll() để dọn khay OS.
      bloc.add(const PushNotificationSessionUpdated(null));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      verify(service.cancelAll).called(1);

      // 2) Khi đăng nhập Phụ huynh Tenant B, chạm thông báo cục bộ cũ conv-foreign bị chặn an toàn.
      const parentSession = PushSessionContext(
        tenantId: 'tenant-b',
        userId: 'parent-b',
        role: UserRole.parent,
        enabledModules: {TenantModules.chat, TenantModules.notifications},
        allowedStudentIds: {'stu-b1'},
        childScopeVerified: true,
      );
      bloc.add(const PushNotificationSessionUpdated(parentSession));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      tapController.add('/parent/messages/conv-foreign');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(verifiedIds, contains('conv-foreign'));
      expect(bloc.state.pendingRoute, isNot('/parent/messages/conv-foreign'));
      expect(bloc.state.pendingRoute, '/parent/messages');

      // 3) Hội thoại thuộc quyền của phiên hiện tại được mở bình thường.
      tapController.add('/parent/messages/conv-allowed');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.pendingRoute, '/parent/messages/conv-allowed');

      // 4) Đồng bộ lại cùng phiên đang giữ pendingRoute -> thẩm định lại qua _authorizeLocalTapRoute.
      bloc.add(const PushNotificationSessionUpdated(parentSession));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.pendingRoute, '/parent/messages/conv-allowed');

      tapController.add('/parent/messages/conv-expired');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      const noChatAndNoNotifSession = PushSessionContext(
        tenantId: 'tenant-b',
        userId: 'parent-b',
        role: UserRole.parent,
        enabledModules: {TenantModules.attendance},
        moduleGateConfigured: true,
        allowedStudentIds: {'stu-b1'},
        childScopeVerified: true,
      );
      bloc.add(const PushNotificationSessionUpdated(noChatAndNoNotifSession));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.pendingRoute, isNull);

      tapController.add('/parent/notifications');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.pendingRoute, isNull);
    });
  });

  group('REM-13 — PrincipalDirectiveDraftMemory cross-tenant & cross-user isolation', () {
    test('tự động xóa sạch nháp chỉ đạo khi chuyển giữa hai tenant hoặc hai tài khoản', () {
      final genA = PrincipalDirectiveDraftMemory.bindToSession(('tenant-a', 'principal-1'));
      PrincipalDirectiveDraftMemory.title = 'Chỉ đạo mật Trường A';
      PrincipalDirectiveDraftMemory.message = 'Nội dung nội bộ Trường A';
      PrincipalDirectiveDraftMemory.requestId = 'req-tenant-a';

      expect(PrincipalDirectiveDraftMemory.bindToSession(('tenant-a', 'principal-1')), genA);
      expect(PrincipalDirectiveDraftMemory.title, 'Chỉ đạo mật Trường A');

      final genB = PrincipalDirectiveDraftMemory.bindToSession(('tenant-b', 'principal-2'));
      expect(genB, greaterThan(genA));
      expect(PrincipalDirectiveDraftMemory.title, isEmpty);
      expect(PrincipalDirectiveDraftMemory.message, isEmpty);
      expect(PrincipalDirectiveDraftMemory.requestId, isNull);
      expect(PrincipalDirectiveDraftMemory.ownerScope, ('tenant-b', 'principal-2'));
    });
  });

  group('REM-06 & REM-14 — Accountant refund idempotency pinning & discount cap validation', () {
    test('giữ nguyên Idempotency-Key khi payRefundRequest timeout qua bước đối soát GET và gửi lại an toàn', () async {
      final repo = _MockAccountingRepo();
      const month = AccountingMonth(year: 2026, month: 12);
      const approvedRefund = TuitionRefundEntry(
        id: 'rf-1',
        invoiceId: 'inv-1',
        studentName: 'Bé Minh Khôi',
        className: 'Lớp Chồi 1',
        period: '12-2026',
        invoicePaidAmount: 3000000,
        amount: 500000,
        reason: 'Nghỉ ốm dài ngày',
        status: 'approved',
        requestedByName: 'KT Lan',
      );
      const paidRefund = TuitionRefundEntry(
        id: 'rf-1',
        invoiceId: 'inv-1',
        studentName: 'Bé Minh Khôi',
        className: 'Lớp Chồi 1',
        period: '12-2026',
        invoicePaidAmount: 3000000,
        amount: 500000,
        reason: 'Nghỉ ốm dài ngày',
        status: 'paid',
        requestedByName: 'KT Lan',
        paidByName: 'KT Lan',
      );

      var refundPaidOnServer = false;
      final capturedInputs = <PayRefundInput>[];

      when(() => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));
      when(() => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([FinanceClassroom(id: 'cls-1', name: 'Lớp Chồi 1')]));
      when(
        () => repo.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(InvoicePageData(items: [], page: 1, total: 0, totalPages: 1)));
      when(
        () => repo.getDebtReport(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0)),
      );
      when(() => repo.getFeeSchedules('12-2026', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success([refundPaidOnServer ? paidRefund : approvedRefund]));

      var attempt = 0;
      var failWithTimeout = true;
      when(() => repo.payRefundRequest(any())).thenAnswer((inv) async {
        final input = inv.positionalArguments.first as PayRefundInput;
        capturedInputs.add(input);
        attempt++;
        if (failWithTimeout) {
          return const Result.failure(TimeoutFailure(isMutation: true));
        }
        refundPaidOnServer = true;
        return const Result.success(null);
      });

      final bloc = AccountantTuitionBloc(repo, initialMonth: month);
      addTearDown(bloc.close);

      const pinnedInput = PayRefundInput(
        refundId: 'rf-1',
        paidDate: '2026-12-20',
        method: 'bank_transfer',
        documentNumber: 'PC-2026-009',
        transactionRef: 'UNC-991',
        idempotencyKey: 'idem-refund-fixed-001',
      );
      bloc.add(const AccountantTuitionRefundPaid(pinnedInput));
      await bloc.stream.firstWhere((s) => s.writeRecoveryFailure != null);
      expect(bloc.state.pendingRefund?.idempotencyKey, 'idem-refund-fixed-001');
      expect(bloc.state.pendingRefundReadSucceeded, isFalse);

      // Trước khi GET đối soát -> từ chối retry mù
      bloc.add(const AccountantTuitionPendingRefundRetried());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(capturedInputs.length, 1);

      // Chạy GET đối soát -> server vẫn đang ở 'approved' -> cho phép gửi lại với đúng Idempotency-Key cũ
      bloc.add(const AccountantTuitionRefreshed());
      await bloc.stream.firstWhere((s) => s.pendingRefundReadSucceeded && !s.status.isBusy);
      expect(bloc.state.pendingRefund?.idempotencyKey, 'idem-refund-fixed-001');

      failWithTimeout = false;
      bloc.add(const AccountantTuitionPendingRefundRetried());
      await bloc.stream.firstWhere((s) => s.pendingRefund == null && s.submitStatus == SubmitStatus.success);
      expect(capturedInputs.length, 2);
      expect(capturedInputs[1].idempotencyKey, 'idem-refund-fixed-001');
      expect(attempt, 2);

      // Trường hợp server đã ghi nhận 'paid' trước khi response kịp về -> GET đối soát tự xóa pendingRefund không cần gửi lại
      failWithTimeout = true;
      refundPaidOnServer = false;
      bloc.add(const AccountantTuitionRefundPaid(pinnedInput));
      await bloc.stream.firstWhere((s) => s.pendingRefund != null);
      refundPaidOnServer = true;
      bloc.add(const AccountantTuitionRefreshed());
      await bloc.stream.firstWhere(
        (s) => s.pendingRefund == null && s.writeRecoveryFailure == null && !s.status.isBusy,
      );
      expect(capturedInputs.length, 3);
    });

    testWidgets('biểu phí từ chối mức miễn giảm vượt quá tổng các khoản thu', (tester) async {
      FeeScheduleInput? saved;
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () async {
                saved = await showFeeScheduleSheet(
                  ctx,
                  month: const AccountingMonth(year: 2026, month: 12),
                  classrooms: const [FinanceClassroom(id: 'cls-1', name: 'Lớp Mầm 1')],
                  initial: const FeeScheduleEntry(
                    id: 'fs-1',
                    period: '12-2026',
                    tuitionBase: 1000000,
                    mealFee: 500000,
                    busFee: 0,
                    extraFee: 0,
                    discount: 2000000,
                  ),
                );
              },
              child: const Text('Mở biểu phí'),
            ),
          ),
          role: RoleTheme.teacher,
        ),
      );
      await tester.tap(find.text('Mở biểu phí'));
      await tester.pumpAndSettle();

      final submitBtn = find.text(AppLocalizationsVi().acctSaveFeeScheduleBtn);
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(saved, isNull);
      expect(find.text(AppLocalizationsVi().acctErrDiscountExceedsRemaining), findsOneWidget);
    });
  });

  group('REM-12 — HR PII & salary masking', () {
    test('HrDrilldownMapper tự động che CCCD, SĐT, Email, TK ngân hàng và mức lương trong nhật ký kiểm toán', () {
      final detail = HrDrilldownMapper.auditDetailFromJson({
        '_id': 'aud-1',
        'action': 'update_employee',
        'changes': [
          {'field': 'idCard', 'before': '001095012345', 'after': '001095099999'},
          {'field': 'phone', 'before': '0912345678', 'after': '0987654321'},
          {'field': 'baseSalary', 'before': 12000000, 'after': 15000000},
          {'field': 'bankAccountNumber', 'before': '19036888999012', 'after': '19036888999777'},
        ],
        'after': {'email': 'giaovien.mamnon@kindexa.vn', 'lunchAllowance': 850000},
      });

      final joined = [
        for (final c in detail.changes) '${c.beforeValue} -> ${c.afterValue}',
        ...detail.afterEntries.values,
      ].join(' | ');

      expect(joined, isNot(contains('001095012345')));
      expect(joined, isNot(contains('001095099999')));
      expect(joined, isNot(contains('0912345678')));
      expect(joined, isNot(contains('15.000.000')));
      expect(joined, isNot(contains('15000000')));
      expect(joined, isNot(contains('19036888999012')));
      expect(joined, isNot(contains('giaovien.mamnon@kindexa.vn')));
      expect(joined, contains('*'));
    });

    testWidgets('HrEmployeeFormSheet mặc định ẩn CCCD, lương và số tài khoản khi mở chế độ sửa hồ sơ', (tester) async {
      const existing = HrEmployee(
        id: 'emp-1',
        employeeCode: 'NV001',
        fullName: 'Nguyễn Thị Hoa',
        position: 'teacher',
        payrollRole: 'teacher',
        status: 'active',
        phone: '0912345678',
        idCard: '001199001234',
        baseSalary: 12000000,
        positionAllowance: 1500000,
        lunchAllowance: 800000,
        bankName: 'VCB',
        bankAccountNumber: '0071001234567',
      );

      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showHrEmployeeFormSheet(ctx, departments: const [], initial: existing),
              child: const Text('Sửa nhân sự'),
            ),
          ),
          role: RoleTheme.teacher,
        ),
      );
      await tester.tap(find.text('Sửa nhân sự'));
      await tester.pumpAndSettle();

      final obscuredTexts = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .where((e) => e.obscureText)
          .map((e) => e.controller.text)
          .toList();
      expect(obscuredTexts, containsAll(['001199001234', '12000000', '0071001234567']));
    });
  });

  group('REM-11 & REM-15 — Guard RBAC & Kitchen food-sample safety / unknown-write lock', () {
    test('KitchenFoodSample.canDisposeNormal fail-closed khi thiếu storedAt và mở khi đủ 24 giờ', () {
      const missingStoredAt = KitchenFoodSample(
        id: 'fs-1',
        sampleCode: 'MS-01',
        mealType: 'lunch',
        dishName: 'Canh tôm bí đỏ',
      );
      expect(missingStoredAt.canDisposeNormal(DateTime.utc(2026, 12, 20, 12)), isFalse);

      final before24h = KitchenFoodSample(
        id: 'fs-2',
        sampleCode: 'MS-02',
        mealType: 'lunch',
        dishName: 'Cháo cá hồi',
        storedAt: DateTime.utc(2026, 12, 19, 5),
      );
      expect(before24h.canDisposeNormal(DateTime.utc(2026, 12, 20, 4, 59)), isFalse);
      expect(before24h.canDisposeNormal(DateTime.utc(2026, 12, 20, 5, 1)), isTrue);
    });

    test('ChefDailyBloc khóa mọi thao tác ghi tiếp theo khi đang ở trạng thái writeRecoveryFailure', () async {
      final repo = _MockKitchenRepo();
      var cookCalls = 0;
      when(
        () => repo.getDailyServingPlan(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          DailyServingPlan(
            dateKey: '2026-12-20',
            totalEnrolledStudents: 20,
            totalStudentsPresent: 18,
            totalRecommendedServings: 18,
            classBreakdown: [
              ClassroomServingPlan(
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                totalEnrolledStudents: 20,
                actualPresentStudents: 18,
                recommendedServings: 18,
              ),
            ],
          ),
        ),
      );
      when(
        () => repo.getServingOperations(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getReconciliation(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(KitchenReconciliationReport(dateKey: '2026-12-20')));
      when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<KitchenWeeklyMenu>[]));
      when(
        () => repo.getClassroomDietaryAlerts(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(ClassroomAllergySummary(classroomId: 'cls-1', classroomName: 'Lớp Mầm 1')),
      );
      when(
        () => repo.recordCooked(
          classroomId: any(named: 'classroomId'),
          dateKey: any(named: 'dateKey'),
          count: any(named: 'count'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async {
        cookCalls++;
        return const Result.failure(TimeoutFailure(isMutation: true));
      });

      final bloc = ChefDailyBloc(repo, clock: () => DateTime.utc(2026, 12, 20, 2));
      addTearDown(bloc.close);

      bloc.add(const ChefDailyLoaded(dateKey: '2026-12-20'));
      await bloc.stream.firstWhere((s) => s.status == LoadStatus.success);

      bloc.add(const ChefDailyCookedRecorded(classroomId: 'cls-1', count: 18));
      await bloc.stream.firstWhere((s) => s.writeRecoveryFailure != null);
      expect(cookCalls, 1);

      // Khi writeRecoveryFailure chưa được đối soát -> chặn ghi lặp
      bloc.add(const ChefDailyCookedRecorded(classroomId: 'cls-1', count: 18));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(cookCalls, 1);
    });

    testWidgets('GuardIncidentsHandoverView không gắn callback onResolve cho GuardEmergencyBanner', (tester) async {
      final safetyBloc = _MockGuardSafetyBloc();
      when(() => safetyBloc.state).thenReturn(
        GuardSafetyState(
          status: LoadStatus.success,
          dateKey: '2026-12-20',
          activeEmergency: GuardEmergencyMode(
            id: 'em-1',
            level: GuardEmergencyLevel.lockdown,
            title: 'Phong tỏa cổng phụ',
            instructions: 'Kiểm soát chặt người ra vào',
            status: 'active',
            activatedAt: DateTime.utc(2026, 12, 20, 1),
          ),
        ),
      );

      await tester.pumpWidget(
        BlocProvider<GuardSafetyBloc>.value(
          value: safetyBloc,
          child: _wrapApp(const GuardIncidentsHandoverView(), role: RoleTheme.teacher),
        ),
      );
      await tester.pumpAndSettle();

      final banner = tester.widget<GuardEmergencyBanner>(find.byType(GuardEmergencyBanner));
      expect(banner.onResolve, isNull);
      expect(
        find.descendant(of: find.byType(GuardEmergencyBanner), matching: find.bySubtype<ButtonStyleButton>()),
        findsNothing,
      );
    });
  });

  group('REM-07, REM-08 & REM-09 — Form & bottom-sheet draft preservation on API failure / timeout', () {
    testWidgets('ClassMealCancellationSheet giữ nguyên ghi chú đã nhập khi API trả lỗi và chỉ đóng khi thành công', (
      tester,
    ) async {
      final nutritionBloc = _MockNutritionBloc();
      final stateCtrl = StreamController<NutritionState>.broadcast();
      addTearDown(stateCtrl.close);
      const initial = NutritionState(status: LoadStatus.success, classroomId: 'cls-1', isTeacher: true);
      when(() => nutritionBloc.state).thenReturn(initial);
      whenListen(nutritionBloc, stateCtrl.stream, initialState: initial);

      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showClassMealCancellationSheet(ctx, classroomId: 'cls-1', bloc: nutritionBloc),
              child: const Text('Mở cắt suất'),
            ),
          ),
          role: RoleTheme.teacher,
        ),
      );
      await tester.tap(find.text('Mở cắt suất'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'Lớp đi bảo tàng thiên nhiên cả ngày');
      final submitBtn = find.text(AppLocalizationsVi().ptUpMealCancelSubmitBtn);
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();

      const failedState = NutritionState(
        status: LoadStatus.success,
        classroomId: 'cls-1',
        isTeacher: true,
        kitchenActionStatus: SubmitStatus.failure,
        kitchenActionFailure: ServerFailure(statusCode: 500),
      );
      when(() => nutritionBloc.state).thenReturn(failedState);
      stateCtrl.add(failedState);
      await tester.pumpAndSettle();

      expect(find.byType(ClassMealCancellationSheet), findsOneWidget);
      expect(find.text('Lớp đi bảo tàng thiên nhiên cả ngày'), findsOneWidget);

      const successState = NutritionState(
        status: LoadStatus.success,
        classroomId: 'cls-1',
        isTeacher: true,
        kitchenActionStatus: SubmitStatus.success,
      );
      when(() => nutritionBloc.state).thenReturn(successState);
      stateCtrl.add(successState);
      await tester.pumpAndSettle();

      expect(find.byType(ClassMealCancellationSheet), findsNothing);
    });

    testWidgets(
      'QuickAddAuthorizedPickerSheet giữ nguyên dữ liệu người đón khi trùng/lỗi và dịch đúng mã lỗi backend',
      (tester) async {
        final vi = AppLocalizationsVi();
        expect(
          pickupFailureMessage(vi, const ConflictFailure(code: 'DUPLICATE_AUTHORIZED_PICKER')),
          vi.ptUpPickerErrDuplicate,
        );
        expect(
          pickupFailureMessage(vi, const BadRequestFailure(code: 'PICKER_LIMIT_EXCEEDED')),
          vi.ptUpPickerErrLimitExceeded,
        );
        expect(
          pickupFailureMessage(vi, const ForbiddenFailure(code: 'PICKERS_NOT_VERIFIED')),
          vi.ptUpPickerErrNotVerified,
        );

        final pickupBloc = _MockParentPickupBloc();
        final stateCtrl = StreamController<ParentPickupState>.broadcast();
        addTearDown(stateCtrl.close);
        const initial = ParentPickupState(status: LoadStatus.success, studentId: 'stu-1');
        when(() => pickupBloc.state).thenReturn(initial);
        whenListen(pickupBloc, stateCtrl.stream, initialState: initial);

        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showQuickAddAuthorizedPickerSheet(ctx, bloc: pickupBloc),
                child: const Text('Thêm người đón'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Thêm người đón'));
        await tester.pumpAndSettle();

        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Nguyễn Văn Hùng');
        await tester.enterText(fields.at(1), '0912345678');

        final submitBtn = find.text(vi.ptUpPickerSubmitBtn);
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pump();

        const failedState = ParentPickupState(
          status: LoadStatus.success,
          studentId: 'stu-1',
          pickerSaveStatus: SubmitStatus.failure,
          pickerSaveFailure: ConflictFailure(code: 'DUPLICATE_AUTHORIZED_PICKER'),
        );
        when(() => pickupBloc.state).thenReturn(failedState);
        stateCtrl.add(failedState);
        await tester.pumpAndSettle();

        expect(find.byType(QuickAddAuthorizedPickerSheet), findsOneWidget);
        expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
        expect(find.text(vi.ptUpPickerErrDuplicate), findsOneWidget);
      },
    );

    testWidgets('AnnouncementFormView đối soát sau TimeoutFailure giữ nguyên tiêu đề & nội dung khi server chưa lưu', (
      tester,
    ) async {
      final repo = _MockAnnouncementsRepo();
      final classBloc = _MockClassSelectorBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'cls-1', name: 'Lớp Lá 1', studentCount: 22)],
          selectedId: 'cls-1',
        ),
      );
      when(
        () => repo.createAnnouncement(
          classroomId: any(named: 'classroomId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      when(
        () => repo.getAnnouncements(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<Announcement>[]));

      final formBloc = AnnouncementFormBloc(CreateAnnouncement(repo), getAnnouncements: GetAnnouncements(repo));

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<AnnouncementFormBloc>(create: (_) => formBloc),
          ],
          child: _wrapApp(const AnnouncementFormView(), role: RoleTheme.teacher),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Thông báo dã ngoại thứ Sáu');
      await tester.enterText(fields.at(1), 'Phụ huynh chuẩn bị mũ rộng vành và bình nước cá nhân cho các con.');
      await tester.pump();

      formBloc.add(
        const AnnouncementSubmitted(
          classroomId: 'cls-1',
          title: 'Thông báo dã ngoại thứ Sáu',
          content: 'Phụ huynh chuẩn bị mũ rộng vành và bình nước cá nhân cho các con.',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);

      await tester.tap(find.text(AppLocalizationsVi().attendanceReloadStatus));
      await tester.pumpAndSettle();

      expect(find.byType(AppUnknownWriteState), findsNothing);
      expect(find.text('Thông báo dã ngoại thứ Sáu'), findsOneWidget);
      expect(find.text('Phụ huynh chuẩn bị mũ rộng vành và bình nước cá nhân cho các con.'), findsOneWidget);
    });

    test(
      'FeedbackFormBloc đối soát sau TimeoutFailure: về idle khi chưa lưu, sang success khi đã có trên server',
      () async {
        final repo = _MockFeedbackRepo();
        var savedOnServer = false;
        const draft = FeedbackDraft(
          studentId: 'stu-1',
          category: FeedbackCategory.service,
          subject: 'Thực đơn bữa xế',
          message: 'Đề xuất bổ sung sữa chua ít đường cho các bé.',
        );
        when(() => repo.submitFeedback(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        when(
          () => repo.getFeedback(
            studentId: any(named: 'studentId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            savedOnServer
                ? const [
                    ParentFeedback(
                      id: 'fb-1',
                      subject: 'Thực đơn bữa xế',
                      message: 'Đề xuất bổ sung sữa chua ít đường cho các bé.',
                      category: FeedbackCategory.service,
                      status: 'pending',
                      studentId: 'stu-1',
                    ),
                  ]
                : const <ParentFeedback>[],
          ),
        );

        final bloc = FeedbackFormBloc(SubmitFeedback(repo), getFeedback: GetFeedback(repo));
        addTearDown(bloc.close);

        bloc.add(const FeedbackSubmitted(draft));
        await bloc.stream.firstWhere((s) => s.isUnknownWrite);

        bloc.add(const FeedbackFormUnknownCleared());
        await bloc.stream.firstWhere((s) => s.status == SubmitStatus.idle);
        expect(bloc.state.failure, isNull);

        bloc.add(const FeedbackSubmitted(draft));
        await bloc.stream.firstWhere((s) => s.isUnknownWrite);
        savedOnServer = true;

        bloc.add(const FeedbackFormUnknownCleared());
        await bloc.stream.firstWhere((s) => s.status == SubmitStatus.success);
      },
    );

    test(
      'LeaveRequestFormBloc đối soát sau TimeoutFailure: về idle khi chưa lưu, sang success khi server đã ghi nhận',
      () async {
        final repo = _MockLeaveRequestRepo();
        var savedOnServer = false;
        final draft = LeaveRequestDraft(
          studentId: 'stu-1',
          startDate: DateTime(2026, 12, 22),
          endDate: DateTime(2026, 12, 23),
          reason: 'Bé sốt virus cần nghỉ ngơi tại nhà',
        );
        when(() => repo.submitLeaveRequest(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        when(() => repo.getLeaveRequests(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => Result.success(
            savedOnServer
                ? const [
                    LeaveRequest(
                      id: 'lr-1',
                      studentId: 'stu-1',
                      studentName: 'Bé An',
                      startDate: '2026-12-22',
                      endDate: '2026-12-23',
                      reason: 'Bé sốt virus cần nghỉ ngơi tại nhà',
                      status: 'pending',
                    ),
                  ]
                : const <LeaveRequest>[],
          ),
        );

        final bloc = LeaveRequestFormBloc(
          SubmitLeaveRequest(repo, clock: () => DateTime.utc(2026, 12, 21, 2)),
          getLeaveRequests: GetLeaveRequests(repo),
        );
        addTearDown(bloc.close);

        bloc.add(LeaveRequestSubmitted(draft));
        await bloc.stream.firstWhere((s) => s.status == SubmitStatus.failure && s.failure is TimeoutFailure);

        bloc.add(const LeaveRequestFormUnknownWriteCleared());
        await bloc.stream.firstWhere((s) => s.status == SubmitStatus.idle);
        expect(bloc.state.failure, isNull);

        bloc.add(LeaveRequestSubmitted(draft));
        await bloc.stream.firstWhere((s) => s.status == SubmitStatus.failure && s.failure is TimeoutFailure);
        savedOnServer = true;

        bloc.add(const LeaveRequestFormUnknownWriteCleared());
        await bloc.stream.firstWhere((s) => s.status == SubmitStatus.success);
      },
    );

    testWidgets(
      'PersonalProfileEditPage đối soát sau TimeoutFailure: giữ nháp khi server chưa cập nhật và đóng trang khi đã khớp',
      (tester) async {
        final repo = _MockPersonalProfileRepo();
        const oldProfile = PersonalProfile(
          userId: 'u-1',
          username: 'ph.an',
          role: 'parent',
          fullName: 'Trần Minh Tâm',
          phone: '0912345678',
          address: 'Số 10 Nguyễn Chí Thanh',
        );
        const committedProfile = PersonalProfile(
          userId: 'u-1',
          username: 'ph.an',
          role: 'parent',
          fullName: 'Trần Minh Tâm Mới',
          phone: '0912345678',
          address: 'Số 10 Nguyễn Chí Thanh',
        );
        var serverCommitted = false;

        when(() => repo.updateMyProfile(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        when(() => repo.getMyProfile(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => Result.success(serverCommitted ? committedProfile : oldProfile));

        final vi = AppLocalizationsVi();
        bool? popResult;

        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  popResult = await Navigator.of(ctx).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => BlocProvider<PersonalProfileBloc>(
                        create: (_) => PersonalProfileBloc(
                          getProfile: GetPersonalProfile(repo),
                          updateProfile: UpdatePersonalProfile(repo, clock: () => DateTime.utc(2026, 12, 20)),
                        ),
                        child: const PersonalProfileEditPage(initial: oldProfile),
                      ),
                    ),
                  );
                },
                child: const Text('Mở sửa hồ sơ'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mở sửa hồ sơ'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, 'Trần Minh Tâm Mới');
        await tester.pumpAndSettle();

        await tester.tap(find.text(vi.commonSave).first);
        await tester.pumpAndSettle();
        expect(find.byType(AppUnknownWriteState), findsOneWidget);

        // Lần 1: server chưa ghi nhận -> giữ nguyên nháp "Trần Minh Tâm Mới" trên biểu mẫu
        await tester.tap(find.text(vi.attendanceReloadStatus));
        await tester.pumpAndSettle();
        expect(find.byType(AppUnknownWriteState), findsNothing);
        expect(find.byType(PersonalProfileEditPage), findsOneWidget);
        expect(find.text('Trần Minh Tâm Mới'), findsOneWidget);

        // Lần 2: gửi lại gặp timeout nhưng server đã commit -> đối soát đóng trang với kết quả true
        await tester.tap(find.text(vi.commonSave).first);
        await tester.pumpAndSettle();
        expect(find.byType(AppUnknownWriteState), findsOneWidget);

        serverCommitted = true;
        await tester.tap(find.text(vi.attendanceReloadStatus));
        await tester.pumpAndSettle();
        expect(find.byType(PersonalProfileEditPage), findsNothing);
        expect(popResult, isTrue);
      },
    );

    testWidgets(
      'TeacherPickupOtpSheet giữ nguyên thông tin người đón hộ và mở khóa form qua TeacherPickupOtpUnknownCleared khi đối soát',
      (tester) async {
        final repo = _MockPickupRepo();
        when(
          () => repo.searchStudents(
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupStudentSearchPage(
              items: [
                PickupStudentSearchItem(id: 'stu-1', fullName: 'Bé An', studentCode: 'HS01', className: 'Lớp Mầm 1'),
              ],
              total: 1,
            ),
          ),
        );
        when(() => repo.requestPickupOtp(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

        final vi = AppLocalizationsVi();
        var reconciledCalls = 0;

        await tester.pumpWidget(
          BlocProvider<TeacherPickupOtpBloc>(
            create: (_) => TeacherPickupOtpBloc(
              searchStudents: SearchPickupStudents(repo),
              requestOtp: RequestPickupOtp(repo),
              verifyOtp: VerifyPickupOtp(repo),
              debounceDuration: Duration.zero,
            )..add(const TeacherPickupOtpSearchChanged('')),
            child: _wrapApp(
              TeacherPickupOtpSheet(now: () => DateTime.utc(2026, 12, 20, 8), onReconcile: () => reconciledCalls++),
              role: RoleTheme.teacher,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Bé An'));
        await tester.pumpAndSettle();

        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Chú Tuấn');
        await tester.enterText(fields.at(1), '0912345678');
        await tester.enterText(fields.at(2), '9876');
        await tester.pump();

        final sendBtn = find.text(vi.pickupsOtpSendAction);
        await tester.ensureVisible(sendBtn);
        await tester.tap(sendBtn);
        await tester.pumpAndSettle();

        expect(find.text(vi.pickupsOtpUnknownOutcome), findsOneWidget);

        final reloadBtn = find.text(vi.attendanceReloadStatus);
        await tester.ensureVisible(reloadBtn);
        await tester.tap(reloadBtn);
        await tester.pumpAndSettle();

        expect(reconciledCalls, 1);
        expect(find.text(vi.pickupsOtpUnknownOutcome), findsNothing);
        expect(find.text('Chú Tuấn'), findsOneWidget);
        expect(find.text('0912345678'), findsOneWidget);
        expect(find.text('9876'), findsOneWidget);
      },
    );
  });

  group('REM-10 & REM-16b — Child allergy safety translation, ChatThreadBloc & inactive pickers preservation', () {
    test(
      'PreschoolEnums.formatAllergyDisplay dịch mã dị nguyên tiếng Anh và hiển thị rõ Sốc phản vệ / Nghiêm trọng',
      () {
        final viText = PreschoolEnums.formatAllergyDisplay(
          allergen: 'crustacean',
          severity: 'anaphylaxis',
          note: 'Mang theo EpiPen',
          locale: 'vi',
        );
        expect(viText, isNot(contains('crustacean')));
        expect(viText, contains('Sốc phản vệ'));
        expect(viText, contains('Mang theo EpiPen'));

        final enText = PreschoolEnums.formatAllergyDisplay(allergen: 'peanut', severity: 'severe', locale: 'en');
        expect(enText, contains('Severe'));
        expect(enText.toLowerCase(), contains('peanut'));
      },
    );

    test('ChatThreadBloc bảo toàn studentAllergies khi lưu trữ, bỏ lưu trữ và gửi tin nhắn', () async {
      final chatRepo = _MockChatRepo();
      const convWithAllergy = Conversation(
        id: 'conv-1',
        otherUserId: 'teacher-1',
        otherName: 'Cô Lan',
        studentId: 'stu-1',
        studentName: 'Bé An',
        className: 'Lớp Mầm 1',
        studentCode: 'HS001',
        studentAllergies: ['crustacean', 'peanut'],
      );

      when(() => chatRepo.getConversation('conv-1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(convWithAllergy));
      when(
        () => chatRepo.getMessages(
          any(),
          before: any(named: 'before'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(MessageBatch(items: [], hasMore: false)));
      when(() => chatRepo.markRead(any(), upTo: any(named: 'upTo'))).thenAnswer((_) async => const Result.success(0));
      when(() => chatRepo.setArchived('conv-1', archived: true)).thenAnswer((_) async => const Result.success(true));
      when(() => chatRepo.sendMessage('conv-1', any())).thenAnswer(
        (_) async => Result.success(
          ChatMessage(
            id: 'm-1',
            senderId: 'parent-1',
            body: 'Con hôm nay ăn ngoan không cô?',
            createdAt: DateTime.utc(2026, 12, 20),
          ),
        ),
      );

      final bloc = ChatThreadBloc(
        getConversation: GetConversation(chatRepo),
        getMessages: GetMessages(chatRepo),
        sendMessage: SendMessage(chatRepo),
        editMessage: EditMessage(chatRepo),
        deleteMessage: DeleteMessage(chatRepo),
        markRead: MarkConversationRead(chatRepo),
        chatRepository: chatRepo,
        pollInterval: const Duration(hours: 1),
        maxPollInterval: const Duration(hours: 1),
      );
      addTearDown(bloc.close);

      bloc.add(const ChatThreadStarted(conversationId: 'conv-1', myUserId: 'parent-1'));
      await bloc.stream.firstWhere((s) => s.conversation != null && !s.status.isBusy);
      expect(bloc.state.conversation?.studentAllergies, ['crustacean', 'peanut']);

      bloc.add(const ChatConversationArchived(archived: true));
      await bloc.stream.firstWhere((s) => s.archived);
      expect(bloc.state.conversation?.studentAllergies, ['crustacean', 'peanut']);

      bloc.add(const ChatMessageSubmitted('Con hôm nay ăn ngoan không cô?'));
      await bloc.stream.firstWhere((s) => !s.archived && s.items.isNotEmpty);
      expect(bloc.state.conversation?.studentAllergies, ['crustacean', 'peanut']);
      expect(bloc.state.conversation?.studentCode, 'HS001');
    });

    test('buildProfileChangesDiff bảo toàn người đón inactive trong hồ sơ gốc khi cập nhật người đón active', () {
      const baseline = StudentDetail(
        summary: StudentSummary(id: 'stu-1', fullName: 'Bé An'),
        authorizedPickers: [
          AuthorizedPicker(id: 'p-active', fullName: 'Mẹ An', phone: '0901112222', relationship: 'Mẹ', isActive: true),
          AuthorizedPicker(
            id: 'p-inactive',
            fullName: 'Bác Hai Cũ',
            phone: '0909998888',
            relationship: 'Cô/Chú/Bác',
            isActive: false,
          ),
        ],
      );

      final diff = buildProfileChangesDiff(
        baseline: baseline,
        input: const ProfileChangeFormInput(
          address: '',
          bloodType: '',
          allergiesRaw: '',
          diseaseNote: '',
          emergencyName: '',
          emergencyPhone: '',
          authorizedPickers: [
            EditablePickerInput(id: 'p-active', fullName: 'Mẹ An', phone: '0901112222', relationship: 'Mẹ'),
            EditablePickerInput(fullName: 'Ông Ngoại', phone: '0912345678', relationship: 'Ông ngoại'),
          ],
        ),
      );

      final submittedPickers = diff['authorizedPickers']! as List<Object?>;
      expect(submittedPickers.length, 3);
      final inactivePreserved = submittedPickers.cast<Map<String, Object?>>().singleWhere(
        (m) => m['_id'] == 'p-inactive',
      );
      expect(inactivePreserved['isActive'], isFalse);
      expect(inactivePreserved['fullName'], 'Bác Hai Cũ');
    });
  });
}
