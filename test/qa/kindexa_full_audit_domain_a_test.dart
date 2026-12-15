import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/app/theme/app_tokens.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/hn_card_grid.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_inventory_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_safety_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/kitchen_ops_module.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_home_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_inventory_safety_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_menus_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_classroom_serving_card.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_food_sample_dispose_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_inventory_import_export_sheets.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_menu_clone_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_requests_sheets.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:school_mobile/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/meal_receipt_sheet.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/pickup_otp_reconciliation_memory.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/parent_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_roster_list.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/domain/repositories/profile_request_repository.dart';
import 'package:school_mobile/features/profile_requests/domain/usecases/profile_request_usecases.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_requests_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/pages/profile_requests_page.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockKitchenOpsRepository extends Mock implements KitchenOpsRepository {}

class _MockPickupRepository extends Mock implements PickupRepository {}

class _MockProfileRequestRepository extends Mock implements ProfileRequestRepository {}

class _MockNutritionRepository extends Mock implements NutritionRepository {}

class _MockStudentRepository extends Mock implements StudentRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChefSafetyInventoryBloc extends MockBloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState>
    implements ChefSafetyInventoryBloc {}

class _MockChefMenusBloc extends MockBloc<ChefMenusEvent, ChefMenusState> implements ChefMenusBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

class _MockTeacherPickupOtpBloc extends MockBloc<TeacherPickupOtpEvent, TeacherPickupOtpState>
    implements TeacherPickupOtpBloc {}

class _MockProfileRequestsBloc extends MockBloc<ProfileRequestsEvent, ProfileRequestsState>
    implements ProfileRequestsBloc {}

class _MockNutritionBloc extends MockBloc<NutritionEvent, NutritionState> implements NutritionBloc {}

Widget _wrapApp(
  Widget child, {
  double textScale = 1.0,
  Locale locale = const Locale('vi'),
  RoleTheme role = RoleTheme.teacher,
}) {
  return MaterialApp(
    key: UniqueKey(),
    theme: AppTheme.build(role, Brightness.light),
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

void _stubKitchenSafetyBundle(_MockKitchenOpsRepository repo, {Result<List<KitchenInventoryLot>>? lotsRes}) {
  when(
    () => repo.getSafetyDay(
      dateKey: any(named: 'dateKey'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => const Result.success(KitchenSafetyDayReport(dateKey: '2026-12-10')));
  when(() => repo.getFoodSamples(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success(KitchenInventoryAlerts()));
  when(() => repo.getInventory(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => lotsRes ?? const Result.success([]));
  when(() => repo.getInventoryTransactions(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getIngredients(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getProcurementItems(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getSuppliers(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getEquipments(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
}

void main() {
  setUpAll(() {
    registerFallbackValue(KitchenMealSlot.lunch);
    registerFallbackValue(const CreatePickupParams(studentId: 's1', pickerId: 'pk1', pickupDate: '2026-12-10'));
    registerFallbackValue(const RequestPickupOtpParams(studentId: 's1', fullName: 'A', phone: '0901234567'));
    registerFallbackValue(const ChefSafetyInventoryLoaded());
    registerFallbackValue(
      const ChefInventoryImported(
        ingredientId: 'ing-1',
        quantity: 10,
        unit: 'kg',
        costPerUnit: 45000,
        expiryDateKey: '2026-12-20',
        supplierName: 'NCC',
        storageLocation: 'Kho A',
      ),
    );
    registerFallbackValue(
      const ChefKitchenRequestCreated(requestCode: 'KR-1', requestType: 'ingredient_purchase', title: 'T', items: []),
    );
    registerFallbackValue(const ChefProcurementRequestCreated(category: 'food', reason: 'R', items: []));
    registerFallbackValue(const TeacherPickupRefreshed());
    registerFallbackValue(const NutritionMealReceiptStatusCleared());
    registerFallbackValue(const NutritionMealReceiptSubmitted(count: 20));
    registerFallbackValue(const NutritionMealServingRefreshed());
  });

  tearDown(() async {
    TeacherPickupOtpSessionMemory.clear();
    PickupOtpReconciliationMemory.clear();
    await GetIt.I.reset();
  });

  group('H1 — kitchen_ops RBAC (isKitchenHelper) & ChefSafetyInventoryBloc unknown-write lock', () {
    test(
      'ChefSafetyInventoryBloc(isKitchenHelper: true) blocks ALL stock & resource writes with ForbiddenFailure',
      () async {
        final repo = _MockKitchenOpsRepository();
        final bloc = ChefSafetyInventoryBloc(repo, isKitchenHelper: true, clock: () => DateTime.utc(2026, 12, 10, 2));
        addTearDown(bloc.close);

        final events = <ChefSafetyInventoryEvent>[
          const ChefIngredientCreated(name: 'Carrot', category: 'vegetable', unit: 'kg'),
          const ChefInventoryImported(
            ingredientId: 'ing-1',
            quantity: 5,
            unit: 'kg',
            costPerUnit: 30000,
            expiryDateKey: '2026-12-20',
            supplierName: 'Sup',
            storageLocation: 'Cold',
          ),
          const ChefInventoryExported(ingredientId: 'ing-1', quantity: 2),
          const ChefInventoryReturned(lotId: 'lot-1', quantity: 1, sourceExportTransactionId: 'tx-1'),
          const ChefInventoryDisposed(lotId: 'lot-1', reason: 'Expired'),
          const ChefKitchenRequestCreated(
            requestCode: 'KR-01',
            requestType: 'ingredient_purchase',
            title: 'Buy',
            items: [],
          ),
          const ChefProcurementRequestCreated(category: 'food', reason: 'Need', items: []),
          const ChefSupplierCreated(name: 'Sup', code: 'S1', phone: '0901234567'),
          const ChefEquipmentCreated(name: 'Oven', code: 'EQ1', category: 'cooking'),
          const ChefEquipmentMaintenanceLogged(equipmentId: 'eq-1', description: 'Fix'),
        ];

        for (final event in events) {
          bloc.add(event);
          await Future<void>.delayed(Duration.zero);
          expect(bloc.state.submitStatus, SubmitStatus.failure, reason: 'Expected failure for ${event.runtimeType}');
          expect(bloc.state.submitFailure, isA<ForbiddenFailure>(), reason: 'Expected 403 for ${event.runtimeType}');
        }

        verifyZeroInteractions(repo);
      },
    );

    test('ChefSafetyInventoryBloc locks mutations on unknown write until a clean reload succeeds', () async {
      final repo = _MockKitchenOpsRepository();
      _stubKitchenSafetyBundle(repo);
      when(
        () => repo.createIngredient(
          name: any(named: 'name'),
          category: any(named: 'category'),
          unit: any(named: 'unit'),
          minStockAlert: any(named: 'minStockAlert'),
          description: any(named: 'description'),
        ),
      ).thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Truncated JSON')));

      final bloc = ChefSafetyInventoryBloc(repo, clock: () => DateTime.utc(2026, 12, 10, 2));
      addTearDown(bloc.close);

      bloc.add(const ChefIngredientCreated(name: 'Beef', category: 'meat', unit: 'kg'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.unknownOutcome, isTrue);

      // Clearing UI feedback toast MUST NOT unlock unknown-write protection.
      bloc.add(const ChefSafetyInventoryFeedbackCleared());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.hasUnknownWrite, isTrue);

      // Second mutation attempt while locked MUST be blocked before calling repository.
      bloc.add(const ChefIngredientCreated(name: 'Beef', category: 'meat', unit: 'kg'));
      await Future<void>.delayed(Duration.zero);
      verify(
        () => repo.createIngredient(
          name: 'Beef',
          category: 'meat',
          unit: 'kg',
          minStockAlert: any(named: 'minStockAlert'),
          description: any(named: 'description'),
        ),
      ).called(1);

      // Failed reload MUST NOT clear unknownOutcome.
      when(
        () => repo.getSafetyDay(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(() => repo.getInventory(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));

      bloc.add(const ChefSafetyInventoryRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.status, LoadStatus.failure);
      expect(bloc.state.hasUnknownWrite, isTrue);

      // Successful reload clears unknownOutcome and unlocks mutations.
      _stubKitchenSafetyBundle(repo);
      bloc.add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.hasUnknownWrite, isFalse);
    });

    test(
      'ChefDailyBloc & ChefMenusBloc enforce ForbiddenFailure for kitchen_helper while allowing cook/deliver',
      () async {
        final repo = _MockKitchenOpsRepository();
        when(
          () => repo.getDailyServingPlan(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(DailyServingPlan(dateKey: '2026-12-10')));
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
        ).thenAnswer((_) async => const Result.success(KitchenReconciliationReport(dateKey: '2026-12-10')));
        when(() => repo.getMenus(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.recordCooked(
            classroomId: 'c1',
            dateKey: '2026-12-10',
            count: 20,
            note: any(named: 'note'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            MealServingOperation(
              id: 'op1',
              dateKey: '2026-12-10',
              classroomId: 'c1',
              plannedAtCook: 20,
              cookedCount: 20,
            ),
          ),
        );
        when(
          () => repo.recordDelivered(
            classroomId: 'c1',
            dateKey: '2026-12-10',
            count: 20,
            note: any(named: 'note'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            MealServingOperation(
              id: 'op1',
              dateKey: '2026-12-10',
              classroomId: 'c1',
              plannedAtCook: 20,
              cookedCount: 20,
              deliveredCount: 20,
            ),
          ),
        );

        final dailyBloc = ChefDailyBloc(repo, isKitchenHelper: true, clock: () => DateTime.utc(2026, 12, 10, 2));
        addTearDown(dailyBloc.close);

        dailyBloc.add(const ChefDailyCookedRecorded(classroomId: 'c1', count: 20));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        verify(() => repo.recordCooked(classroomId: 'c1', dateKey: '2026-12-10', count: 20, note: '')).called(1);

        dailyBloc.add(const ChefDailyDeliveredRecorded(classroomId: 'c1', count: 20));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        verify(() => repo.recordDelivered(classroomId: 'c1', dateKey: '2026-12-10', count: 20, note: '')).called(1);

        dailyBloc.add(const ChefDailyReconciliationClosed(leftoverCookedCount: 0, disposedCookedCount: 0));
        await Future<void>.delayed(Duration.zero);
        expect(dailyBloc.state.submitStatus, SubmitStatus.failure);
        expect(dailyBloc.state.submitFailure, isA<ForbiddenFailure>());
        verifyNever(
          () => repo.closeReconciliation(
            dateKey: any(named: 'dateKey'),
            leftoverCookedCount: any(named: 'leftoverCookedCount'),
            disposedCookedCount: any(named: 'disposedCookedCount'),
            note: any(named: 'note'),
          ),
        );

        final menusBloc = ChefMenusBloc(repo, isKitchenHelper: true);
        addTearDown(menusBloc.close);

        final menuMutations = <ChefMenusEvent>[
          const ChefMenuCreated(classroomId: 'c1', startDateKey: '2026-12-07', days: []),
          const ChefMenuUpdated(menuId: 'm1', days: []),
          const ChefMenuCloned(
            sourceMenuId: 'm1',
            targetClassroomId: 'c2',
            targetWeekNumber: 50,
            targetSchoolYear: '2026-2027',
            targetStartDateKey: '2026-12-07',
            targetEndDateKey: '2026-12-11',
          ),
          const ChefMenuSubmitted(menuId: 'm1'),
          const ChefDishSaved(name: 'Soup', category: 'soup'),
          const ChefDishDeleted('d1'),
        ];

        for (final m in menuMutations) {
          menusBloc.add(m);
          await Future<void>.delayed(Duration.zero);
          expect(menusBloc.state.submitStatus, SubmitStatus.failure, reason: 'Expected failure for ${m.runtimeType}');
          expect(menusBloc.state.submitFailure, isA<ForbiddenFailure>(), reason: 'Expected 403 for ${m.runtimeType}');
        }
      },
    );

    testWidgets('ChefInventorySafetyPage, ChefHomePage & ChefMenusPage wire isKitchenHelper from AuthBloc into BLoCs', (
      tester,
    ) async {
      final api = _MockApiClient();
      sl.registerSingleton<ApiClient>(api);
      registerKitchenOpsModule(sl);
      final repo = _MockKitchenOpsRepository();
      await sl.unregister<KitchenOpsRepository>();
      sl.registerSingleton<KitchenOpsRepository>(repo);

      _stubKitchenSafetyBundle(repo);
      when(
        () => repo.getDailyServingPlan(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(DailyServingPlan(dateKey: '2026-12-10')));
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
      ).thenAnswer((_) async => const Result.success(KitchenReconciliationReport(dateKey: '2026-12-10')));
      when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.getKitchenClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getDishes(
          search: any(named: 'search'),
          category: any(named: 'category'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final authBloc = _MockAuthBloc();
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: 'u-helper',
              username: 'helper1',
              role: UserRole.chef,
              rawRole: 'chef',
              position: 'kitchen_helper',
              fullName: 'Helper',
            ),
            tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
          ),
        ),
      );

      // 1. ChefInventorySafetyPage
      await tester.pumpWidget(
        _wrapApp(BlocProvider<AuthBloc>.value(value: authBloc, child: const ChefInventorySafetyPage())),
      );
      await tester.pumpAndSettle();
      final invCtx = tester.element(find.byType(ChefInventorySafetyView));
      final invBloc = invCtx.read<ChefSafetyInventoryBloc>();
      invBloc.add(const ChefSupplierCreated(name: 'S', code: 'C', phone: '0901234567'));
      await tester.pump();
      expect(invBloc.state.submitFailure, isA<ForbiddenFailure>());

      // 2. ChefHomePage
      await tester.pumpWidget(_wrapApp(BlocProvider<AuthBloc>.value(value: authBloc, child: const ChefHomePage())));
      await tester.pumpAndSettle();
      final homeCtx = tester.element(find.byType(ChefHomeView));
      final dailyBloc = homeCtx.read<ChefDailyBloc>();
      dailyBloc.add(const ChefDailyReconciliationClosed(leftoverCookedCount: 0, disposedCookedCount: 0));
      await tester.pump();
      expect(dailyBloc.state.submitFailure, isA<ForbiddenFailure>());

      // 3. ChefMenusPage
      await tester.pumpWidget(_wrapApp(BlocProvider<AuthBloc>.value(value: authBloc, child: const ChefMenusPage())));
      await tester.pumpAndSettle();
      final menusCtx = tester.element(find.byType(ChefMenusView));
      final menusBloc = menusCtx.read<ChefMenusBloc>();
      menusBloc.add(const ChefDishDeleted('d1'));
      await tester.pump();
      expect(menusBloc.state.submitFailure, isA<ForbiddenFailure>());
    });
  });

  group('H7 + UI-2.2 + UI-4.2 — kitchen_ops VND parsing, scrollable sheets & 48dp allergy tray', () {
    test(
      'parseStrictNonNegativeVnd parses plain and grouped VND digits and rejects negative, decimal or corrupt text',
      () {
        expect(parseStrictNonNegativeVnd('0'), 0);
        expect(parseStrictNonNegativeVnd('45000'), 45000);
        expect(parseStrictNonNegativeVnd('45.000'), 45000);
        expect(parseStrictNonNegativeVnd('1,250,000'), 1250000);
        expect(parseStrictNonNegativeVnd('145 000'), 145000);
        expect(parseStrictNonNegativeVnd(''), isNull);
        expect(parseStrictNonNegativeVnd('-500'), isNull);
        expect(parseStrictNonNegativeVnd('abc'), isNull);
        expect(parseStrictNonNegativeVnd('45.50'), isNull);
        expect(parseStrictNonNegativeVnd('0.500'), isNull);
      },
    );

    testWidgets(
      'Procurement, KitchenRequest & ImportInventory sheets reject negative/corrupt VND and parse formatted VND',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final invBloc = _MockChefSafetyInventoryBloc();
        when(() => invBloc.state).thenReturn(const ChefSafetyInventoryState(status: LoadStatus.success));

        await tester.pumpWidget(
          _wrapApp(
            BlocProvider<ChefSafetyInventoryBloc>.value(
              value: invBloc,
              child: const Scaffold(body: SizedBox.expand()),
            ),
          ),
        );
        final hostCtx = tester.element(find.byType(Scaffold));

        // 1. Procurement sheet
        unawaited(showCreateProcurementRequestSheet(hostCtx, bloc: invBloc, catalogItems: const []));
        await tester.pumpAndSettle();
        final procFields = find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppTextField));
        await tester.enterText(procFields.at(0), 'Rice ST25');
        await tester.enterText(procFields.at(3), '-500');
        await tester.enterText(procFields.at(4), 'Weekly stock');
        await tester.tap(find.byIcon(Icons.shopping_cart_checkout_rounded));
        await tester.pumpAndSettle();
        verifyNever(() => invBloc.add(any(that: isA<ChefProcurementRequestCreated>())));

        await tester.enterText(procFields.at(3), '45.000');
        await tester.tap(find.byIcon(Icons.shopping_cart_checkout_rounded));
        await tester.pumpAndSettle();
        final procEvent =
            verify(() => invBloc.add(captureAny(that: isA<ChefProcurementRequestCreated>()))).captured.single
                as ChefProcurementRequestCreated;
        expect(procEvent.items.single.estimatedPrice, 45000);

        // 2. KitchenRequest sheet
        unawaited(showCreateKitchenRequestSheet(hostCtx, bloc: invBloc));
        await tester.pumpAndSettle();
        final krFields = find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppTextField));
        await tester.enterText(krFields.at(1), 'Buy trays');
        await tester.enterText(krFields.at(2), 'Stainless tray');
        await tester.enterText(krFields.at(5), 'abc');
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();
        verifyNever(() => invBloc.add(any(that: isA<ChefKitchenRequestCreated>())));

        await tester.enterText(krFields.at(5), '1,250,000');
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();
        final krEvent =
            verify(() => invBloc.add(captureAny(that: isA<ChefKitchenRequestCreated>()))).captured.single
                as ChefKitchenRequestCreated;
        expect(krEvent.items.single.estimatedCost, 1250000);

        // 3. ImportInventory sheet
        unawaited(
          showImportInventorySheet(
            hostCtx,
            bloc: invBloc,
            ingredients: const [KitchenIngredient(id: 'ing-1', name: 'Pork', code: 'P1', category: 'meat', unit: 'kg')],
            suppliers: const [KitchenSupplier(id: 'sup-1', name: 'Clean Food', code: 'CF1', phone: '0901112222')],
          ),
        );
        await tester.pumpAndSettle();
        final impFields = find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppTextField));
        await tester.enterText(impFields.at(1), '-100');
        await tester.tap(find.byIcon(Icons.move_to_inbox_rounded));
        await tester.pumpAndSettle();
        verifyNever(() => invBloc.add(any(that: isA<ChefInventoryImported>())));

        await tester.enterText(impFields.at(1), '145.000');
        await tester.tap(find.byIcon(Icons.move_to_inbox_rounded));
        await tester.pumpAndSettle();
        final impEvent =
            verify(() => invBloc.add(captureAny(that: isA<ChefInventoryImported>()))).captured.single
                as ChefInventoryImported;
        expect(impEvent.costPerUnit, 145000);
      },
    );

    testWidgets('3 bottom sheets scroll cleanly at 320x568 @ 200% and 568x320 landscape without overflow', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      final invBloc = _MockChefSafetyInventoryBloc();
      when(() => invBloc.state).thenReturn(const ChefSafetyInventoryState(status: LoadStatus.success));
      final menusBloc = _MockChefMenusBloc();
      when(() => menusBloc.state).thenReturn(const ChefMenusState(status: LoadStatus.success));

      final sample = KitchenFoodSample(
        id: 's1',
        sampleCode: 'SMP-01',
        mealType: 'lunch',
        dishName: 'Braised Salmon With Long Descriptive Kitchen Name',
        storedAt: DateTime.utc(2026, 12, 10, 2),
      );
      const ingredient = KitchenIngredient(
        id: 'ing-1',
        name: 'Organic Salmon Fillet Extra Long Label',
        code: 'ING-01',
        category: 'seafood',
        unit: 'kg',
      );
      final menu = KitchenWeeklyMenu(
        id: 'm1',
        classroomId: 'c1',
        className: 'Preschool Class With Very Long Display Name',
        weekNumber: 50,
        startDate: DateTime(2026, 12, 7),
        endDate: DateTime(2026, 12, 11),
      );

      for (final (size, scale) in [(const Size(320, 568), 2.0), (const Size(568, 320), 1.5)]) {
        tester.view.physicalSize = size;

        await tester.pumpWidget(_wrapApp(const Scaffold(body: SizedBox.expand()), textScale: scale));
        final ctx = tester.element(find.byType(Scaffold));

        unawaited(showDisposeFoodSampleSheet(ctx, bloc: invBloc, sample: sample, now: DateTime.utc(2026, 12, 10, 6)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final scroll1 = tester.widget<SingleChildScrollView>(
          find.descendant(of: find.byType(BottomSheet), matching: find.byType(SingleChildScrollView)).first,
        );
        expect(scroll1.keyboardDismissBehavior, ScrollViewKeyboardDismissBehavior.onDrag);
        Navigator.of(ctx).pop();
        await tester.pumpAndSettle();

        unawaited(showExportInventorySheet(ctx, bloc: invBloc, ingredients: const [ingredient]));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final scroll2 = tester.widget<SingleChildScrollView>(
          find.descendant(of: find.byType(BottomSheet), matching: find.byType(SingleChildScrollView)).first,
        );
        expect(scroll2.keyboardDismissBehavior, ScrollViewKeyboardDismissBehavior.onDrag);
        Navigator.of(ctx).pop();
        await tester.pumpAndSettle();

        unawaited(
          showChefMenuCloneSheet(
            ctx,
            bloc: menusBloc,
            sourceMenu: menu,
            classrooms: const [KitchenClassroomSummary(id: 'c1', name: 'Preschool Class With Very Long Display Name')],
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final scroll3 = tester.widget<SingleChildScrollView>(
          find.descendant(of: find.byType(BottomSheet), matching: find.byType(SingleChildScrollView)).first,
        );
        expect(scroll3.keyboardDismissBehavior, ScrollViewKeyboardDismissBehavior.onDrag);
        Navigator.of(ctx).pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('ChefClassroomServingCard collapsible allergy tray has button+toggled Semantics and >= 48dp height', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: ChefClassroomServingCard(
              plan: const ClassroomServingPlan(
                classroomId: 'c1',
                className: 'Class A1',
                totalEnrolledStudents: 20,
                actualPresentStudents: 19,
                unmarkedCount: 0,
                recommendedServings: 19,
                attendanceComplete: true,
              ),
              allergySummary: const ClassroomAllergySummary(
                classroomId: 'c1',
                classroomName: 'Class A1',
                count: 1,
                blockedAllergens: ['egg'],
                alerts: [
                  KitchenDietaryAlert(
                    studentId: 's1',
                    studentName: 'Kid One',
                    allergies: [KitchenAllergyItem(allergen: 'egg', severity: 'severe')],
                  ),
                ],
              ),
              canOperateToday: true,
              busy: false,
              onRecordCooked: () {},
              onRecordDelivered: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final trayInkWell = find.ancestor(of: find.byIcon(Icons.no_meals_rounded).last, matching: find.byType(InkWell));
      expect(tester.getSize(trayInkWell).height, greaterThanOrEqualTo(AppSizes.minTouch));

      final traySemanticsFinder = find
          .ancestor(of: trayInkWell, matching: find.byType(Semantics))
          .evaluate()
          .map((e) => e.widget as Semantics)
          .where((s) => s.properties.toggled != null);
      expect(traySemanticsFinder, isNotEmpty);
      expect(traySemanticsFinder.first.properties.button, isTrue);
      expect(traySemanticsFinder.first.properties.toggled, isFalse);

      await tester.tap(trayInkWell);
      await tester.pumpAndSettle();

      final traySemanticsAfter = find
          .ancestor(of: trayInkWell, matching: find.byType(Semantics))
          .evaluate()
          .map((e) => e.widget as Semantics)
          .where((s) => s.properties.toggled != null);
      expect(traySemanticsAfter.first.properties.button, isTrue);
      expect(traySemanticsAfter.first.properties.toggled, isTrue);
      semanticsHandle.dispose();
    });
  });

  group('H2 + H5 + UI-2.3/2.4 — pickups & profile_requests reconciliation and responsive widgets', () {
    test('H2: TeacherPickupOtpBloc._onRequestOtp marks MalformedResponseFailure as unknownOutcome', () async {
      final repo = _MockPickupRepository();
      when(() => repo.requestPickupOtp(any()))
          .thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Bad challenge JSON')));
      final bloc = TeacherPickupOtpBloc(
        searchStudents: SearchPickupStudents(repo),
        requestOtp: RequestPickupOtp(repo),
        verifyOtp: VerifyPickupOtp(repo),
        debounceDuration: Duration.zero,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const TeacherPickupOtpStudentSelected(PickupStudentSearchItem(id: 's1', fullName: 'Kid A')))
        ..add(
          const TeacherPickupOtpRequested(
            RequestPickupOtpParams(studentId: 's1', fullName: 'Uncle B', phone: '0909123456'),
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state.requestStatus, SubmitStatus.failure);
      expect(bloc.state.unknownOutcome, isTrue);
    });

    testWidgets('H2: OTP sheet reconcile keeps memory locked on failed refresh and clears on fresh today roster load', (
      tester,
    ) async {
      final now = DateTime.utc(2026, 12, 10, 3, 0);
      final today = SchoolTime.todayKey(now);
      final expires = now.add(const Duration(minutes: 8));
      const challenge1 = PickupOtpChallenge(challengeId: 'ch-s1', phoneLast4: '1111');
      final challengeWithExp1 = PickupOtpChallenge(challengeId: 'ch-s1', phoneLast4: '1111', expiresAt: expires);
      final challengeWithExp2 = PickupOtpChallenge(challengeId: 'ch-s2', phoneLast4: '2222', expiresAt: expires);

      TeacherPickupOtpSessionMemory.save(
        const PickupStudentSearchItem(id: 's1', fullName: 'Kid S1'),
        challengeWithExp1,
        now: now,
      );
      TeacherPickupOtpSessionMemory.save(
        const PickupStudentSearchItem(id: 's2', fullName: 'Kid S2'),
        challengeWithExp2,
        now: now,
      );
      PickupOtpReconciliationMemory.markUnknown('ch-s1', expiresAt: expires);

      // 1. Tapping Reconcile on TeacherPickupOtpSheet MUST NOT synchronously clear PickupOtpReconciliationMemory.
      var reconcileCalled = false;
      final otpBloc = _MockTeacherPickupOtpBloc();
      when(() => otpBloc.state).thenReturn(
        TeacherPickupOtpState(
          selectedStudent: const PickupStudentSearchItem(id: 's1', fullName: 'Kid S1'),
          requestStatus: SubmitStatus.success,
          challenge: challengeWithExp1,
          verifyStatus: SubmitStatus.failure,
          actionFailure: const TimeoutFailure(isMutation: true),
          unknownOutcome: true,
        ),
      );

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: BlocProvider<TeacherPickupOtpBloc>.value(
              value: otpBloc,
              child: TeacherPickupOtpSheet(now: () => now, onReconcile: () => reconcileCalled = true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();
      expect(reconcileCalled, isTrue);
      expect(
        PickupOtpReconciliationMemory.isUnknown(challenge1.challengeId, now: now),
        isTrue,
        reason: 'Memory must remain unknown until TeacherPickupPage confirms a fresh today roster load',
      );

      // 2. TeacherPickupView: failed refresh keeps memory locked; fresh today load clears unknown memory and active pickup session.
      final classBloc = _MockClassSelectorBloc();
      final pickupBloc = _MockTeacherPickupBloc();
      final pickupStream = StreamController<TeacherPickupState>.broadcast();
      addTearDown(pickupStream.close);

      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Class 1', studentCount: 2)],
          selectedId: 'c1',
        ),
      );

      final initialRosterState = TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        lastUpdated: now,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          pickupDate: today,
          summary: const PickupRosterSummary(totalStudents: 2, presentCount: 2, waitingCount: 2),
          roster: const [
            PickupRosterItem(studentId: 's1', fullName: 'Kid S1', attendanceStatus: 'present', isPresentToday: true),
            PickupRosterItem(studentId: 's2', fullName: 'Kid S2', attendanceStatus: 'present', isPresentToday: true),
          ],
        ),
      );
      whenListen(pickupBloc, pickupStream.stream, initialState: initialRosterState);

      await tester.pumpWidget(
        _wrapApp(
          MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
            ],
            child: TeacherPickupView(clock: () => now),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Emit refreshing -> refresh failure: MUST NOT clear PickupOtpReconciliationMemory.
      pickupStream.add(initialRosterState.copyWith(status: LoadStatus.refreshing));
      await tester.pump();
      pickupStream.add(initialRosterState.copyWith(status: LoadStatus.success, failure: () => const NetworkFailure()));
      await tester.pump();
      expect(PickupOtpReconciliationMemory.isUnknown('ch-s1', now: now), isTrue);

      // Emit refreshing -> fresh today roster load where s1 now has scheduledPickup, s2 still waiting without schedule.
      pickupStream.add(initialRosterState.copyWith(status: LoadStatus.refreshing, failure: () => null));
      await tester.pump();
      pickupStream.add(
        TeacherPickupState(
          classroomId: 'c1',
          status: LoadStatus.success,
          lastUpdated: now.add(const Duration(seconds: 5)),
          classRoster: PickupClassRoster(
            classroomId: 'c1',
            pickupDate: today,
            summary: const PickupRosterSummary(totalStudents: 2, presentCount: 2, waitingCount: 2),
            roster: const [
              PickupRosterItem(
                studentId: 's1',
                fullName: 'Kid S1',
                attendanceStatus: 'present',
                isPresentToday: true,
                scheduledPickup: PickupRecord(
                  id: 'pr-s1',
                  studentId: 's1',
                  pickupDate: '2026-12-10',
                  picker: PickerInfo(fullName: 'Uncle B'),
                  status: 'scheduled',
                  authorizationMethod: 'otp',
                ),
              ),
              PickupRosterItem(studentId: 's2', fullName: 'Kid S2', attendanceStatus: 'present', isPresentToday: true),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(PickupOtpReconciliationMemory.isUnknown('ch-s1', now: now), isFalse);
      expect(TeacherPickupOtpSessionMemory.readUnexpired('s1', now: now), isNull);
      expect(TeacherPickupOtpSessionMemory.readUnexpired('s2', now: now), isNotNull);
    });

    test('H5: ProfileRequestFormBloc reconciles via GetProfileChangeRequests safely (fail / matched / not found)', () async {
      final studentRepo = _MockStudentRepository();
      final profileRepo = _MockProfileRequestRepository();
      const baseline = StudentDetail(
        summary: StudentSummary(id: 's1', fullName: 'Kid A'),
        address: 'Old Address',
        bloodType: 'O+',
      );

      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(baseline));
      when(
        () => profileRepo.createRequest(
          studentId: 's1',
          changes: {'address': 'New Address 123'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Half response')));

      final bloc = ProfileRequestFormBloc(
        getStudentDetail: GetStudentDetail(studentRepo),
        createRequest: CreateProfileChangeRequest(profileRepo),
        getProfileRequests: GetProfileChangeRequests(profileRepo),
      );
      addTearDown(bloc.close);

      bloc.add(const ProfileRequestFormStarted('s1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      const draftInput = ProfileChangeFormInput(
        address: 'New Address 123',
        bloodType: 'O+',
        allergiesRaw: '',
        diseaseNote: '',
        emergencyName: '',
        emergencyPhone: '',
        authorizedPickers: [],
      );

      bloc.add(const ProfileRequestFormSubmitted(studentId: 's1', input: draftInput));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.submitFailure, isA<MalformedResponseFailure>());

      // Duplicate submit while unknown-write is unresolved MUST be blocked.
      bloc.add(const ProfileRequestFormSubmitted(studentId: 's1', input: draftInput));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      verify(
        () => profileRepo.createRequest(
          studentId: 's1',
          changes: any(named: 'changes'),
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);

      // 1. Reconcile GET fails with ServerFailure -> MUST keep original MalformedResponseFailure & hasUnknownWrite!
      when(
        () => profileRepo.getRequests(
          studentId: 's1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: '502 Bad Gateway')));
      bloc.add(const ProfileRequestFormReconcileRequested('s1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.submitFailure, isA<MalformedResponseFailure>());

      // 2. Reconcile GET succeeds with NO matching pending request -> clears submitFailure so user can resubmit!
      when(
        () => profileRepo.getRequests(
          studentId: 's1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          ProfileChangeRequest(
            id: 'r-other',
            studentId: 's1',
            studentName: 'Kid A',
            status: 'pending',
            changes: [ProfileChangeEntry(field: 'bloodType', displayValue: 'A+')],
          ),
        ]),
      );
      bloc.add(const ProfileRequestFormReconcileRequested('s1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.hasUnknownWrite, isFalse);
      expect(bloc.state.submitStatus, SubmitStatus.idle);
      expect(bloc.state.submitFailure, isNull);

      // Trigger another timeout, then reconcile when matching pending request DOES exist -> emits SubmitStatus.success!
      when(
        () => profileRepo.createRequest(
          studentId: 's1',
          changes: {'address': 'New Address 123'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      bloc.add(const ProfileRequestFormSubmitted(studentId: 's1', input: draftInput));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.hasUnknownWrite, isTrue);

      when(
        () => profileRepo.getRequests(
          studentId: 's1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          ProfileChangeRequest(
            id: 'r-matched',
            studentId: 's1',
            studentName: 'Kid A',
            status: 'pending',
            changes: [ProfileChangeEntry(field: 'address', displayValue: 'New Address 123')],
          ),
        ]),
      );
      bloc.add(const ProfileRequestFormReconcileRequested('s1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.submitStatus, SubmitStatus.success);
      expect(bloc.state.hasUnknownWrite, isFalse);
    });

    test('H5: CreatePickupBloc locks edits on unknown write and reconciles via GetStudentPickups', () async {
      const today = '2026-12-10';
      const picker1 = AuthorizedPicker(id: 'pk1', fullName: 'Mom', relationship: 'Mother');
      const picker2 = AuthorizedPicker(id: 'pk2', fullName: 'Dad', relationship: 'Father');
      const detail = StudentDetail(
        summary: StudentSummary(id: 's1', fullName: 'Kid A'),
        authorizedPickers: [picker1, picker2],
      );

      final studentRepo = _MockStudentRepository();
      final pickupRepo = _MockPickupRepository();

      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(detail));
      when(() => pickupRepo.createPickup(any()))
          .thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Socket closed')));

      final bloc = CreatePickupBloc(
        getStudentDetail: GetStudentDetail(studentRepo),
        createPickup: CreatePickup(pickupRepo, today: () => today),
        getPickups: GetStudentPickups(pickupRepo),
        today: () => today,
      );
      addTearDown(bloc.close);

      bloc.add(const CreatePickupStarted(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc
        ..add(const CreatePickupPickerSelected('pk1'))
        ..add(const CreatePickupTimeChanged('16:45'))
        ..add(const CreatePickupNoteChanged('Gate B'))
        ..add(const CreatePickupSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.submitFailure, isA<MalformedResponseFailure>());

      // Field edit events MUST NOT mutate draft or clear hasUnknownWrite while locked!
      bloc
        ..add(const CreatePickupPickerSelected('pk2'))
        ..add(const CreatePickupDateChanged('2026-12-11'))
        ..add(const CreatePickupTimeChanged('17:15'))
        ..add(const CreatePickupNoteChanged('Changed'))
        ..add(const CreatePickupSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.selectedPickerId, 'pk1');
      expect(bloc.state.pickupDate, today);
      expect(bloc.state.expectedPickupTime, '16:45');
      expect(bloc.state.note, 'Gate B');
      verify(() => pickupRepo.createPickup(any())).called(1);

      // 1. Reconcile started -> MUST NOT wipe submitFailure while HTTP is in flight, and MUST preserve if GET fails!
      final pickupsCompleter = Completer<Result<List<PickupRecord>>>();
      when(
        () => pickupRepo.getPickups(
          studentId: 's1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => pickupsCompleter.future);

      bloc.add(const CreatePickupStarted(studentId: 's1', preserveDraft: true));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.hasUnknownWrite, isTrue, reason: 'Must not wipe submitFailure before HTTP completes');

      pickupsCompleter.complete(const Result.failure(ServerFailure(message: '500')));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.submitFailure, isA<MalformedResponseFailure>());

      // 2. Reconcile GET succeeds with NO matching non-cancelled pickup -> clears hasUnknownWrite, keeps draft intact!
      when(
        () => pickupRepo.getPickups(
          studentId: 's1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          PickupRecord(
            id: 'p-cancelled',
            studentId: 's1',
            pickupDate: today,
            picker: PickerInfo(pickerId: 'pk1', fullName: 'Mom'),
            status: 'cancelled',
          ),
        ]),
      );
      bloc.add(const CreatePickupStarted(studentId: 's1', preserveDraft: true));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.hasUnknownWrite, isFalse);
      expect(bloc.state.submitStatus, SubmitStatus.idle);
      expect(bloc.state.selectedPickerId, 'pk1');
      expect(bloc.state.note, 'Gate B');

      // 3. Submit times out again, then reconcile finds matching non-cancelled pickup -> emits SubmitStatus.success!
      when(() => pickupRepo.createPickup(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      bloc.add(const CreatePickupSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.hasUnknownWrite, isTrue);

      when(
        () => pickupRepo.getPickups(
          studentId: 's1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          PickupRecord(
            id: 'p-live',
            studentId: 's1',
            pickupDate: today,
            picker: PickerInfo(pickerId: 'pk1', fullName: 'Mom'),
            status: 'scheduled',
          ),
        ]),
      );
      bloc.add(const CreatePickupStarted(studentId: 's1', preserveDraft: true));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.submitStatus, SubmitStatus.success);
      expect(bloc.state.createdRecord?.id, 'p-live');
      expect(bloc.state.hasUnknownWrite, isFalse);
    });

    testWidgets(
      'UI-2.3 & UI-2.4: ParentPickupPage, ProfileRequestsPage FAB & TeacherRosterList HnCardGrid at 320@200%',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final childBloc = _MockChildSelectorBloc();
        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(
            status: LoadStatus.success,
            children: [StudentSummary(id: 's1', fullName: 'Kid A', className: 'Class A')],
            selectedId: 's1',
          ),
        );
        final parentPickupBloc = _MockParentPickupBloc();
        when(() => parentPickupBloc.state).thenReturn(const ParentPickupState(status: LoadStatus.empty));

        await tester.pumpWidget(
          _wrapApp(
            MultiBlocProvider(
              providers: [
                BlocProvider<ChildSelectorBloc>.value(value: childBloc),
                BlocProvider<ParentPickupBloc>.value(value: parentPickupBloc),
              ],
              child: const ParentPickupView(),
            ),
            textScale: 2.0,
            role: RoleTheme.parent,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final parentFab = tester.widget<FloatingActionButton>(find.byType(FloatingActionButton));
        expect(parentFab.isExtended, isFalse);
        expect(parentFab.tooltip, isNotEmpty);

        final profileRequestsBloc = _MockProfileRequestsBloc();
        when(() => profileRequestsBloc.state)
            .thenReturn(const ProfileRequestsState(status: LoadStatus.empty, studentId: 's1'));

        await tester.pumpWidget(
          _wrapApp(
            MultiBlocProvider(
              providers: [
                BlocProvider<ChildSelectorBloc>.value(value: childBloc),
                BlocProvider<ProfileRequestsBloc>.value(value: profileRequestsBloc),
              ],
              child: const ProfileRequestsView(),
            ),
            textScale: 2.0,
            role: RoleTheme.parent,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final profileFab = tester.widget<FloatingActionButton>(find.byType(FloatingActionButton));
        expect(profileFab.isExtended, isFalse);
        expect(profileFab.tooltip, isNotEmpty);

        final teacherPickupBloc = _MockTeacherPickupBloc();
        final teacherState = TeacherPickupState(
          classroomId: 'c1',
          status: LoadStatus.success,
          classRoster: PickupClassRoster(
            classroomId: 'c1',
            pickupDate: SchoolTime.todayKey(),
            summary: const PickupRosterSummary(totalStudents: 22, presentCount: 22, waitingCount: 15, departedCount: 7),
            roster: const [],
          ),
        );
        when(() => teacherPickupBloc.state).thenReturn(teacherState);

        await tester.pumpWidget(
          _wrapApp(
            BlocProvider<TeacherPickupBloc>.value(
              value: teacherPickupBloc,
              child: Scaffold(
                body: TeacherRosterList(state: teacherState, busy: false, onHandover: (_) {}, onUndo: (_) {}),
              ),
            ),
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(HnCardGrid), findsOneWidget);
      },
    );
  });

  group('H4 — nutrition MealReceiptSheet & NutritionBloc unknown-write lock', () {
    test(
      'NutritionBloc blocks clear & duplicate submit during unknown write (including MalformedResponseFailure)',
      () async {
        const todayKey = '2026-12-10';
        final now = DateTime.utc(2026, 12, 10, 3);
        final delivered = MealServingRecord(
          id: 'ms1',
          dateKey: todayKey,
          classroomId: 'c1',
          plannedAtCook: 20,
          cookedCount: 20,
          deliveredCount: 20,
          deliveredAt: now,
        );

        final repo = _MockNutritionRepository();
        when(() => repo.confirmMealReceived(classroomId: 'c1', dateKey: todayKey, count: 20, note: ''))
            .thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Corrupt 200 body')));

        final bloc = NutritionBloc(
          getWeeklyMenus: GetWeeklyMenus(repo),
          getDietaryAlerts: GetClassroomDietaryAlerts(repo),
          getMealServings: GetMealServings(repo),
          confirmMealReceived: ConfirmMealReceived(repo),
          clock: () => now,
        );
        addTearDown(bloc.close);

        when(
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(() => repo.getClassroomDietaryAlerts('c1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(ClassroomDietaryAlerts(classroomName: 'C1', count: 0)));
        when(
          () => repo.getMealServings(
            dateKey: todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success([delivered]));

        bloc.add(const NutritionRequested(classroomId: 'c1', isTeacher: true));
        await Future<void>.delayed(const Duration(milliseconds: 10));

        bloc.add(const NutritionMealReceiptSubmitted(count: 20));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(bloc.state.hasUnknownWrite, isTrue);

        // NutritionMealReceiptStatusCleared MUST be a no-op while unknown-write is unresolved!
        bloc.add(const NutritionMealReceiptStatusCleared());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.hasUnknownWrite, isTrue);

        // Duplicate NutritionMealReceiptSubmitted MUST be blocked while unknown-write is unresolved!
        bloc.add(const NutritionMealReceiptSubmitted(count: 20));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        verify(() => repo.confirmMealReceived(classroomId: 'c1', dateKey: todayKey, count: 20, note: '')).called(1);

        // Failed getMealServings reload keeps unknown-write locked!
        when(
          () => repo.getMealServings(
            dateKey: todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        bloc.add(const NutritionMealServingRefreshed(dateKey: todayKey));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(bloc.state.hasUnknownWrite, isTrue);

        // Successful getMealServings reload clears unknown-write!
        when(
          () => repo.getMealServings(
            dateKey: todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success([delivered]));
        bloc.add(const NutritionMealServingRefreshed(dateKey: todayKey));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(bloc.state.hasUnknownWrite, isFalse);
        expect(bloc.state.submitStatus, SubmitStatus.idle);
      },
    );

    testWidgets('MealReceiptSheet shows AppUnknownWriteState on MalformedResponseFailure and disables Back button', (
      tester,
    ) async {
      final record = MealServingRecord(
        id: 'ms1',
        dateKey: '2026-12-10',
        classroomId: 'c1',
        plannedAtCook: 20,
        cookedCount: 20,
        deliveredCount: 20,
        deliveredAt: DateTime.utc(2026, 12, 10, 3),
      );
      final nutritionBloc = _MockNutritionBloc();
      final stream = StreamController<NutritionState>.broadcast();
      addTearDown(stream.close);

      final initialState = NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        servingStatus: LoadStatus.success,
        mealServing: record,
        servingDateKey: '2026-12-10',
      );
      whenListen(nutritionBloc, stream.stream, initialState: initialState);

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider<NutritionBloc>.value(
            value: nutritionBloc,
            child: Builder(
              builder: (ctx) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showMealReceiptSheet(ctx, record: record, className: 'Class A1'),
                  child: const Text('OPEN_RECEIPT'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_RECEIPT'));
      await tester.pumpAndSettle();

      // Advance to preview step.
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();

      // Emit MalformedResponseFailure during submit.
      stream.add(
        initialState.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const MalformedResponseFailure(message: 'Bad payload'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      final backBtn = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Quay lại'));
      final sendBtn = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Xác nhận gửi'));
      expect(backBtn.onPressed, isNull, reason: 'Back button must be disabled while isUnknownWrite is true');
      expect(sendBtn.onPressed, isNull, reason: 'Send button must be disabled while isUnknownWrite is true');
    });
  });

  group('M13 — students & kitchen_ops strict safety mappers', () {
    test('StudentMapper enforces strict vaccinations list/status and strict boolean picker.isActive', () {
      Matcher throwsMalformed() =>
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>()));

      // 1. Non-list or non-object vaccinations rejected
      expect(() => StudentMapper.detail({'_id': 's1', 'vaccinations': 'corrupted'}), throwsMalformed());
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'vaccinations': ['bad-item'],
        }),
        throwsMalformed(),
      );

      // 2. Empty or unknown vaccination status rejected instead of fabricating 'completed'
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'vaccinations': [
            {'_id': 'v1', 'vaccineName': 'MMR'},
          ],
        }),
        throwsMalformed(),
      );
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'vaccinations': [
            {'_id': 'v1', 'vaccineName': 'MMR', 'status': 'done'},
          ],
        }),
        throwsMalformed(),
      );

      // Valid statuses ('completed' | 'scheduled' | 'missed') accepted
      final valid = StudentMapper.detail({
        '_id': 's1',
        'vaccinations': [
          {'_id': 'v1', 'vaccineName': 'MMR', 'status': 'completed'},
          {'_id': 'v2', 'vaccineName': 'Flu', 'status': 'scheduled'},
          {'_id': 'v3', 'vaccineName': 'HepB', 'status': 'missed'},
        ],
      });
      expect(valid.vaccinations.map((v) => v.status), ['completed', 'scheduled', 'missed']);

      // 3. StudentMapper.picker rejects non-bool isActive
      expect(() => StudentMapper.picker({'_id': 'p1', 'fullName': 'Uncle', 'isActive': 'false'}), throwsMalformed());
      expect(() => StudentMapper.picker({'_id': 'p1', 'fullName': 'Uncle', 'isActive': 0}), throwsMalformed());
      expect(StudentMapper.picker({'_id': 'p1', 'fullName': 'Uncle', 'isActive': false}).isActive, isFalse);
      expect(StudentMapper.picker({'_id': 'p1', 'fullName': 'Uncle'}).isActive, isTrue);
    });

    test(
      'KitchenSafetyMapper.foodSample & KitchenInventoryMapper reject malformed/non-positive/negative quantities',
      () {
        Matcher throwsMalformed() =>
            throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>()));

        // 1. KitchenSafetyMapper.foodSample sampleWeightGram
        expect(() => KitchenSafetyMapper.foodSample({'_id': 'fs1', 'sampleWeightGram': 0}), throwsMalformed());
        expect(() => KitchenSafetyMapper.foodSample({'_id': 'fs1', 'sampleWeightGram': -100}), throwsMalformed());
        expect(() => KitchenSafetyMapper.foodSample({'_id': 'fs1', 'sampleWeightGram': 'abc'}), throwsMalformed());
        expect(KitchenSafetyMapper.foodSample({'_id': 'fs1', 'sampleWeightGram': '125.5'}).sampleWeightGram, 125.5);

        // 2. KitchenInventoryMapper negative or non-numeric stock/quantity fields
        expect(() => KitchenInventoryMapper.inventoryLot({'_id': 'lot1', 'quantity': -2}), throwsMalformed());
        expect(() => KitchenInventoryMapper.inventoryLot({'_id': 'lot1', 'quantity': 'corrupt'}), throwsMalformed());
        expect(() => KitchenInventoryMapper.ingredient({'_id': 'ing1', 'minStockAlert': -1}), throwsMalformed());
        expect(
          () => KitchenInventoryMapper.inventoryAlerts({
            'data': {
              'lowStockAlerts': [
                {'ingredientId': 'ing1', 'currentStock': 'nan-stock'},
              ],
            },
          }),
          throwsMalformed(),
        );
        expect(() => KitchenInventoryMapper.transaction({'_id': 'tx1', 'quantity': -5}), throwsMalformed());
      },
    );
  });
}
