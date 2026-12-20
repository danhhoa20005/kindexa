import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/shell/tenant_module_gate.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/hn_management_layout.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_approvals_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approvals_recovery_and_filter.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _sampleExpense = OperatingExpenseApprovalItem(
  id: 'exp-1',
  category: 'utilities',
  payee: 'EVN',
  description: 'Tiền điện',
  amount: 2500000,
  status: 'pending',
  requestedById: 'acc-1',
  requestedByName: 'Kế toán An',
);

const _sampleMenu = WeeklyMenuApprovalItem(
  id: 'menu-1',
  className: 'Mầm 1',
  schoolYear: '2026-2027',
  weekNumber: 49,
  status: 'pending_approval',
  createdById: 'chef-1',
  createdByName: 'Bếp trưởng Hùng',
);

const _sampleKitchenReq = KitchenRequestApprovalItem(
  id: 'kr-1',
  requestCode: 'KR-01',
  requestType: 'ingredient_supplement',
  title: 'Bổ sung sữa hạt',
  requestedByName: 'Bếp trưởng Hùng',
  totalEstimatedCost: 450000,
  priority: 'normal',
  status: 'pending',
);

const _sampleCorrection = TimekeepingCorrectionItem(
  id: 'tc-1',
  userId: 'u-gv01',
  employeeName: 'Cô Lan',
  adjustmentType: 'missing_checkout',
  requestedTime: '17:05',
  reason: 'Quên chấm ra',
  status: 'pending',
  version: 1,
);

const _sampleStudentLeave = StudentLeaveItem(
  id: 'sl-1',
  studentName: 'Bé Minh An',
  className: 'Mầm 1',
  requesterName: 'Phụ huynh Nam',
  startDate: '2026-12-09',
  endDate: '2026-12-10',
  reason: 'Bé sốt nhẹ',
  status: 'pending',
);

const _sampleProfileChange = ProfileChangeRequestItem(
  id: 'pc-1',
  studentName: 'Bé Minh An',
  className: 'Mầm 1',
  requesterName: 'Phụ huynh Nam',
  changedFields: ['phone'],
  status: 'pending',
);

AuthUser _principalUser({bool isVp = false}) => AuthUser(
  id: isVp ? 'vp-1' : 'prin-1',
  username: isVp ? 'vp_user' : 'prin_user',
  role: UserRole.principal,
  rawRole: 'principal',
  fullName: isVp ? 'Phó HT Minh' : 'Hiệu trưởng Lan',
  position: isVp ? 'vice_principal' : 'principal',
);

Tenant _tenant(List<String> modules, {bool configured = true}) => Tenant(
  id: 't-1',
  code: 'HN01',
  name: 'Mầm non Hoa Nắng',
  status: 'active',
  enabledModules: modules,
  moduleGateConfigured: configured,
);

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  late _MockPrincipalOpsRepo repo;

  setUp(() {
    repo = _MockPrincipalOpsRepo();
  });

  group('HN9-010 PrincipalApprovalsState role × module invariants', () {
    test('mặc định chưa cấu hình moduleGateConfigured cho phép toàn bộ phân mục để tương thích test cô lập', () {
      const principalState = PrincipalApprovalsState();
      expect(principalState.moduleGateConfigured, isFalse);
      expect(principalState.enabledModules, isEmpty);
      expect(principalState.isModuleEnabled(TenantModules.finance), isTrue);
      expect(principalState.allowedPrincipalSegments, PrincipalApprovalSegment.values);
      expect(principalState.hasNoEnabledSegments, isFalse);

      const vpState = PrincipalApprovalsState(isVicePrincipal: true);
      expect(vpState.allowedVpSegments, VicePrincipalApprovalSegment.values);
      expect(vpState.hasNoEnabledSegments, isFalse);
    });

    test('tách biệt chính xác tập phân mục hợp lệ giữa Hiệu trưởng và Phó Hiệu trưởng', () {
      // Trường chỉ bật các module vận hành học sinh/phụ huynh: VP có phân mục, Hiệu trưởng không có phân mục phê duyệt.
      const vpModulesOnly = {TenantModules.attendance, TenantModules.feedback, TenantModules.pickups};
      const prinOnVpModules = PrincipalApprovalsState(
        isVicePrincipal: false,
        moduleGateConfigured: true,
        enabledModules: vpModulesOnly,
      );
      expect(prinOnVpModules.allowedPrincipalSegments, isEmpty);
      expect(prinOnVpModules.hasNoEnabledSegments, isTrue);

      const vpOnVpModules = PrincipalApprovalsState(
        isVicePrincipal: true,
        moduleGateConfigured: true,
        enabledModules: vpModulesOnly,
      );
      expect(vpOnVpModules.allowedVpSegments, [
        VicePrincipalApprovalSegment.leaves,
        VicePrincipalApprovalSegment.parents,
      ]);
      expect(vpOnVpModules.hasNoEnabledSegments, isFalse);

      // Trường chỉ bật tài chính/chấm công: VP không có phân mục nào; bật thêm mua sắm thì VP có phân mục menus (duyệt cấp 1).
      const prinOnlyModules = {TenantModules.finance, TenantModules.timekeeping};
      const vpOnPrinModules = PrincipalApprovalsState(
        isVicePrincipal: true,
        moduleGateConfigured: true,
        enabledModules: prinOnlyModules,
      );
      expect(vpOnPrinModules.allowedVpSegments, isEmpty);
      expect(vpOnPrinModules.hasNoEnabledSegments, isTrue);

      const vpWithProcurement = PrincipalApprovalsState(
        isVicePrincipal: true,
        moduleGateConfigured: true,
        enabledModules: {TenantModules.procurement},
      );
      expect(vpWithProcurement.allowedVpSegments, [VicePrincipalApprovalSegment.menus]);

      const prinOnAllThreeModules = PrincipalApprovalsState(
        isVicePrincipal: false,
        moduleGateConfigured: true,
        enabledModules: {TenantModules.finance, TenantModules.timekeeping, TenantModules.procurement},
      );
      expect(prinOnAllThreeModules.allowedPrincipalSegments, PrincipalApprovalSegment.values);
      expect(prinOnAllThreeModules.hasNoEnabledSegments, isFalse);
    });
  });

  group('HN9-010 PrincipalApprovalsBloc dynamic module gating & revocation', () {
    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'US3/AC1: trường chỉ bật nutrition tự động chọn phân mục kitchen, không gọi finance/procurement và không báo partialFailure giả',
      build: () {
        when(() => repo.getPendingMenus(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleMenu]));
        when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleKitchenReq]));
        return PrincipalApprovalsBloc(repo);
      },
      act: (bloc) => bloc.add(
        const ApprovalsStarted(
          isVicePrincipal: false,
          month: '2026-12',
          enabledModules: {TenantModules.nutrition},
          moduleGateConfigured: true,
        ),
      ),
      expect: () => [
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'loading', LoadStatus.loading)
            .having((s) => s.principalSegment, 'auto kitchen', PrincipalApprovalSegment.kitchen)
            .having((s) => s.moduleGateConfigured, 'configured', isTrue),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.principalSegment, 'kitchen', PrincipalApprovalSegment.kitchen)
            .having((s) => s.menus.length, 'menus', 1)
            .having((s) => s.kitchenRequests.length, 'kitchenRequests', 1)
            .having((s) => s.procurementRequests, 'procurements empty', isEmpty)
            .having((s) => s.partialFailure, 'no false partialFailure', isNull),
      ],
      verify: (_) {
        verify(() => repo.getPendingMenus(cancellation: any(named: 'cancellation'))).called(1);
        verify(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation'))).called(1);
        verifyNever(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')));
        verifyNever(
          () => repo.getPayrolls(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        );
        verifyNever(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')));
        verifyNever(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')));
        verifyNever(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')));
      },
    );

    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'chỉ gọi đúng nguồn con được bật trong finance (chỉ hr), hr (chỉ timekeeping), VP leaves (chỉ attendance) và VP parents (chỉ pickups)',
      build: () {
        when(() => repo.getPendingTimekeepingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleCorrection]));
        when(
          () => repo.getStudentLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_sampleStudentLeave]));
        when(
          () => repo.getProfileChangeRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_sampleProfileChange]));
        return PrincipalApprovalsBloc(repo);
      },
      act: (bloc) async {
        bloc.add(
          const ApprovalsStarted(
            isVicePrincipal: false,
            month: '2026-12',
            enabledModules: {TenantModules.timekeeping},
            moduleGateConfigured: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const ApprovalsStarted(
            isVicePrincipal: true,
            month: '2026-12',
            enabledModules: {TenantModules.attendance, TenantModules.pickups},
            moduleGateConfigured: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const VicePrincipalSegmentChanged(VicePrincipalApprovalSegment.parents));
      },
      expect: () => [
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'loading hr', LoadStatus.loading)
            .having((s) => s.principalSegment, 'auto hr', PrincipalApprovalSegment.hr),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'success hr', LoadStatus.success)
            .having((s) => s.timekeepingCorrections.length, 'corrections', 1)
            .having((s) => s.staffLeaves, 'no staff leaves', isEmpty)
            .having((s) => s.partialFailure, 'no partialFailure', isNull),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'loading vp leaves', LoadStatus.loading)
            .having((s) => s.isVicePrincipal, 'vp', isTrue)
            .having((s) => s.vpSegment, 'auto leaves', VicePrincipalApprovalSegment.leaves),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'success vp leaves', LoadStatus.success)
            .having((s) => s.studentLeaves.length, 'studentLeaves', 1)
            .having((s) => s.staffLeaves, 'no staffLeaves', isEmpty)
            .having((s) => s.partialFailure, 'no partialFailure', isNull),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'loading vp parents', LoadStatus.loading)
            .having((s) => s.vpSegment, 'parents', VicePrincipalApprovalSegment.parents),
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'success vp parents', LoadStatus.success)
            .having((s) => s.profileChanges.length, 'profileChanges', 1)
            .having((s) => s.parentFeedbacks, 'no feedbacks', isEmpty)
            .having((s) => s.partialFailure, 'no partialFailure', isNull),
      ],
      verify: (_) {
        verifyNever(() => repo.getStaffLeaveRequests(cancellation: any(named: 'cancellation')));
        verifyNever(
          () => repo.getParentFeedback(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        );
        verifyNever(() => repo.getPendingMenus(cancellation: any(named: 'cancellation')));
      },
    );

    test('US3/AC3: thu hồi phân hệ giữa phiên hủy ngay Cancellation đang chạy, xóa dữ liệu phân hệ tắt, chuyển phân mục và xử lý 0 module', () async {
      final financeCompleter = Completer<Result<List<OperatingExpenseApprovalItem>>>();
      Cancellation? capturedFinanceCancel;

      when(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
        capturedFinanceCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return financeCompleter.future;
      });
      when(
        () => repo.getPayrolls(
          month: any(named: 'month'),
          year: any(named: 'year'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));
      when(() => repo.getPendingMenus(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([_sampleMenu]));
      when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));

      final bloc = PrincipalApprovalsBloc(repo);
      addTearDown(bloc.close);

      // Khởi chạy với finance + nutrition (finance đang tải dở).
      bloc.add(
        const ApprovalsStarted(
          isVicePrincipal: false,
          month: '2026-12',
          enabledModules: {TenantModules.finance, TenantModules.nutrition},
          moduleGateConfigured: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(capturedFinanceCancel, isNotNull);
      expect(capturedFinanceCancel!.isCancelled, isFalse);
      expect(bloc.state.principalSegment, PrincipalApprovalSegment.finance);

      // Thu hồi finance giữa phiên → hủy yêu cầu cũ ngay lập tức và chuyển sang kitchen.
      bloc.add(const ApprovalsModulesChanged(enabledModules: {TenantModules.nutrition}, moduleGateConfigured: true));
      await Future<void>.delayed(Duration.zero);
      expect(capturedFinanceCancel!.isCancelled, isTrue);

      // Phản hồi cũ của finance về trễ không được ghi đè lên state mới.
      financeCompleter.complete(const Result.success([_sampleExpense]));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.principalSegment, PrincipalApprovalSegment.kitchen);
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.operatingExpenses, isEmpty);
      expect(bloc.state.accountingPeriod, isNull);
      expect(bloc.state.menus.length, 1);

      // Thu hồi tiếp nutrition → không còn phân mục nào hợp lệ, xóa sạch dữ liệu và phát 0 API call mới.
      clearInteractions(repo);
      bloc.add(const ApprovalsModulesChanged(enabledModules: {}, moduleGateConfigured: true));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.hasNoEnabledSegments, isTrue);
      expect(bloc.state.status, LoadStatus.empty);
      expect(bloc.state.failure, isNull);
      expect(bloc.state.menus, isEmpty);
      verifyZeroInteractions(repo);
    });

    blocTest<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      'Phó Hiệu trưởng mở trang khi trường chỉ bật finance/timekeeping phát trạng thái rỗng an toàn với 0 API call',
      build: () => PrincipalApprovalsBloc(repo),
      act: (bloc) => bloc.add(
        const ApprovalsStarted(
          isVicePrincipal: true,
          month: '2026-12',
          enabledModules: {TenantModules.finance, TenantModules.timekeeping},
          moduleGateConfigured: true,
        ),
      ),
      expect: () => [
        isA<PrincipalApprovalsState>()
            .having((s) => s.status, 'empty', LoadStatus.empty)
            .having((s) => s.hasNoEnabledSegments, 'no vp segments', isTrue)
            .having((s) => s.failure, 'no failure', isNull),
      ],
      verify: (_) => verifyZeroInteractions(repo),
    );
  });

  group('HN9-010 PrincipalApprovalsPage error-safe tabs & AuthBloc synchronization', () {
    testWidgets(
      'US3/AC2: khi phân mục hiện tại tải lỗi (LoadStatus.failure), tiêu đề, thống kê và HnSegmentedTabs vẫn hiển thị ngoài vùng lỗi để chuyển sang phân mục khác',
      (tester) async {
        when(
          () => repo.getPayrolls(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối máy chủ')));
        when(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối máy chủ')));
        when(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối máy chủ')));
        when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối máy chủ')));
        when(() => repo.getPendingMenus(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleMenu]));
        when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));

        final bloc = PrincipalApprovalsBloc(repo)
          ..add(
            const ApprovalsStarted(
              isVicePrincipal: false,
              month: '2026-12',
              enabledModules: {TenantModules.finance, TenantModules.nutrition},
              moduleGateConfigured: true,
            ),
          );
        addTearDown(bloc.close);

        await tester.pumpWidget(
          _wrap(
            BlocProvider<PrincipalApprovalsBloc>.value(
              value: bloc,
              child: const PrincipalApprovalsView(isVicePrincipal: false, currentUserId: 'prin-1'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Đang ở trạng thái lỗi tải phân mục Tài chính.
        expect(bloc.state.status, LoadStatus.failure);
        expect(find.byType(AppErrorState), findsOneWidget);

        // Tiêu đề, thanh thống kê và thanh chuyển phân mục vẫn hiển thị ngoài vùng lỗi (ẩn Nhân sự đã tắt).
        expect(find.byType(HnPageHeading), findsOneWidget);
        expect(find.byType(PrincipalApprovalsStatStrip), findsOneWidget);
        expect(find.byType(HnSegmentedTabs<PrincipalApprovalSegment>), findsOneWidget);
        expect(find.textContaining('Nhân sự'), findsNothing);

        // Người dùng bấm sang tab Bếp & Mua sắm hợp lệ ngay từ màn hình đang lỗi.
        await tester.tap(find.textContaining('Bếp'));
        await tester.pumpAndSettle();

        expect(bloc.state.principalSegment, PrincipalApprovalSegment.kitchen);
        expect(bloc.state.status, LoadStatus.success);
        expect(find.byType(AppErrorState), findsNothing);
        expect(find.textContaining('Mầm 1'), findsOneWidget);
      },
    );

    testWidgets(
      'PrincipalApprovalsPage đọc enabledModules ban đầu từ AuthBloc, đồng bộ khi thu hồi phân hệ và hiện ModuleUnavailableView khi 0 phân mục',
      (tester) async {
        await sl.reset();
        addTearDown(sl.reset);
        sl.registerFactory<PrincipalApprovalsBloc>(() => PrincipalApprovalsBloc(repo));

        when(() => repo.getPendingMenus(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleMenu]));
        when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));

        final authBloc = _MockAuthBloc();
        final authStream = StreamController<AuthState>.broadcast();
        addTearDown(authStream.close);

        final initialAuth = AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(user: _principalUser(isVp: false), tenant: _tenant(const [TenantModules.nutrition])),
        );
        whenListen(authBloc, authStream.stream, initialState: initialAuth);

        await tester.pumpWidget(
          _wrap(BlocProvider<AuthBloc>.value(value: authBloc, child: const PrincipalApprovalsPage())),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ModuleUnavailableView), findsNothing);
        expect(find.textContaining('Mầm 1'), findsOneWidget);
        verifyNever(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')));
        verifyNever(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')));

        // SuperAdmin thu hồi nốt nutrition trong phiên → hiển thị ModuleUnavailableView.
        final revokedAuth = AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(user: _principalUser(isVp: false), tenant: _tenant(const [])),
        );
        when(() => authBloc.state).thenReturn(revokedAuth);
        authStream.add(revokedAuth);
        await tester.pumpAndSettle();

        expect(find.byType(ModuleUnavailableView), findsOneWidget);
      },
    );
  });
}
