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
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/features/kitchen_ops/data/repositories/kitchen_ops_repository_impl.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_home_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_inventory_safety_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_menus_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_dish_editor_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_food_sample_sheets.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_ingredient_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_inventory_import_export_sheets.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_inventory_return_dispose_sheets.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_menu_clone_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_requests_sheets.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_safety_step_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_supplier_equipment_sheets.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockKitchenOpsRepository extends Mock implements KitchenOpsRepository {}

class _MockChefMenusBloc extends MockBloc<ChefMenusEvent, ChefMenusState> implements ChefMenusBloc {}

class _MockChefSafetyInventoryBloc extends MockBloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState>
    implements ChefSafetyInventoryBloc {}

class _MockChefDailyBloc extends MockBloc<ChefDailyEvent, ChefDailyState> implements ChefDailyBloc {}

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

const _sampleIngredient = KitchenIngredient(
  id: 'ing-1',
  name: 'Thịt thăn heo sạch',
  code: 'NL-HEO-01',
  category: 'meat',
  unit: 'kg',
  minStockAlert: 5,
  standardPrice: 145000,
);

const _sampleLot = KitchenInventoryLot(
  id: 'lot-1',
  ingredientId: 'ing-1',
  ingredientName: 'Thịt thăn heo sạch',
  batchNumber: 'LO-20261209-01',
  quantity: 12,
  unit: 'kg',
  costPerUnit: 145000,
  supplierId: 'sup-1',
  supplierName: 'Thực phẩm Hoa Nắng',
  storageLocation: 'Kho mát A1',
  status: 'available',
);

const _sampleSupplier = KitchenSupplier(
  id: 'sup-1',
  name: 'Thực phẩm Hoa Nắng',
  code: 'NCC-01',
  phone: '0909111222',
  contactPerson: 'Anh Minh',
  address: 'Quận 7, TP.HCM',
);

const _sampleEquipment = KitchenEquipment(
  id: 'eq-1',
  name: 'Tủ hấp cơm công nghiệp 12 khay',
  code: 'TB-HAP-01',
  category: 'cooking',
  condition: 'maintenance_needed',
  location: 'Bếp chính',
);

void main() {
  setUpAll(() {
    registerFallbackValue(KitchenMealSlot.lunch);
    registerFallbackValue(const ChefMenusStarted());
    registerFallbackValue(const ChefMenusRefreshed());
    registerFallbackValue(const ChefMenusClassroomSelected('cls-1'));
    registerFallbackValue(
      const ChefMenuCloned(
        sourceMenuId: 'm-1',
        targetClassroomId: 'cls-2',
        targetWeekNumber: 50,
        targetSchoolYear: '2026-2027',
        targetStartDateKey: '2026-12-07',
        targetEndDateKey: '2026-12-11',
      ),
    );
    registerFallbackValue(const ChefDishSaved(name: 'Fallback', category: 'main_course'));
    registerFallbackValue(const ChefSafetyInventoryLoaded());
    registerFallbackValue(const ChefSafetyInventoryRefreshed());
    registerFallbackValue(const ChefSafetyStepSubmitted(mealType: KitchenMealSlot.lunch, step: 1, checks: {}));
    registerFallbackValue(
      const ChefFoodSampleCreated(
        sampleCode: 'MAU-01',
        mealType: KitchenMealSlot.lunch,
        dishName: 'Canh bí đỏ',
        sampleWeightGram: 120,
        storageTemperature: 4,
        storageFridge: 'Tủ mẫu 1',
      ),
    );
    registerFallbackValue(const ChefFoodSampleDisposed(sampleId: 'smp-1', status: 'disposed_normal'));
    registerFallbackValue(const ChefIngredientCreated(name: 'Cà rốt', category: 'vegetable', unit: 'kg'));
    registerFallbackValue(
      const ChefInventoryImported(
        ingredientId: 'ing-1',
        quantity: 10,
        unit: 'kg',
        costPerUnit: 140000,
        expiryDateKey: '2026-12-20',
        supplierName: 'NCC',
        storageLocation: 'Kho mát',
      ),
    );
    registerFallbackValue(const ChefInventoryExported(ingredientId: 'ing-1', quantity: 2));
    registerFallbackValue(const ChefInventoryReturned(lotId: 'lot-1', quantity: 1, sourceExportTransactionId: 'tx-1'));
    registerFallbackValue(const ChefInventoryDisposed(lotId: 'lot-1', reason: 'Hết hạn'));
    registerFallbackValue(
      const ChefKitchenRequestCreated(requestCode: 'KR-1', requestType: 'ingredient_purchase', title: 'T', items: []),
    );
    registerFallbackValue(const ChefProcurementRequestCreated(category: 'food', reason: 'R', items: []));
    registerFallbackValue(const ChefSupplierCreated(name: 'S', code: 'C', phone: '0900000000'));
    registerFallbackValue(const ChefEquipmentCreated(name: 'E', code: 'EC', category: 'cooking'));
    registerFallbackValue(const ChefEquipmentMaintenanceLogged(equipmentId: 'eq-1', description: 'Bảo trì'));
  });

  group('KitchenOpsRepositoryImpl — Malformed Fail-Closed, 403, Validation & Timeout Branches', () {
    late _MockApiClient api;
    late KitchenOpsRepositoryImpl repo;

    setUp(() {
      api = _MockApiClient();
      repo = KitchenOpsRepositoryImpl(api);
    });

    test('trả MalformedResponseFailure khi response sai hợp đồng hoặc dị ứng chứa phần tử hỏng', () async {
      when(
        () => api.get(
          ApiEndpoints.mealServingsDaily,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => 'invalid-daily-plan');

      when(
        () => api.get(
          ApiEndpoints.nutritionSafetyDay,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => 12345);

      when(() => api.get(ApiEndpoints.dietaryAlerts('cls-1'), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {
            'alerts': [
              {'studentId': 'st-1', 'studentName': 'Bé An', 'allergies': 'not-a-list'},
            ],
          },
        },
      );

      when(() => api.post(ApiEndpoints.nutritionInventoryImport, body: any(named: 'body')))
          .thenAnswer((_) async => {'data': 'not-a-lot-map'});

      final planRes = await repo.getDailyServingPlan(dateKey: '2026-12-09');
      final safetyRes = await repo.getSafetyDay(dateKey: '2026-12-09');
      final allergyRes = await repo.getClassroomDietaryAlerts(classroomId: 'cls-1');
      final importRes = await repo.importInventory(
        ingredientId: 'ing-1',
        quantity: 10,
        unit: 'kg',
        costPerUnit: 145000,
        expiryDateKey: '2026-12-20',
        supplierName: 'NCC',
        storageLocation: 'Kho mát',
      );

      expect(planRes.failureOrNull, isA<MalformedResponseFailure>());
      expect(safetyRes.failureOrNull, isA<MalformedResponseFailure>());
      expect(allergyRes.failureOrNull, isA<MalformedResponseFailure>());
      expect(importRes.failureOrNull, isA<MalformedResponseFailure>());
    });

    test(
      'bảo toàn TimeoutFailure(isMutation: true), ForbiddenFailure & ValidationFailure trên các thao tác ghi bếp',
      () async {
        when(() => api.post(ApiEndpoints.menuSubmit('m-1'), body: any(named: 'body')))
            .thenThrow(const AppException(ValidationFailure(message: 'Thực đơn chưa đủ 5 ngày chuẩn')));

        when(() => api.post(ApiEndpoints.menusClone, body: any(named: 'body')))
            .thenThrow(const AppException(ConflictFailure(message: 'Tuần đích đã có thực đơn')));

        when(() => api.post(ApiEndpoints.menusCheckAllergies, body: any(named: 'body')))
            .thenThrow(const AppException(NetworkFailure(message: 'Mất kết nối kiểm tra dị ứng')));

        when(() => api.post(ApiEndpoints.nutritionInventoryExport, body: any(named: 'body')))
            .thenThrow(const AppException(ValidationFailure(message: 'Không đủ tồn kho khả dụng FEFO')));

        when(() => api.post(ApiEndpoints.nutritionInventoryReturn('lot-1'), body: any(named: 'body')))
            .thenThrow(const AppException(TimeoutFailure(isMutation: true, message: 'Timeout hoàn kho')));

        when(() => api.post(ApiEndpoints.nutritionInventoryDispose('lot-1'), body: any(named: 'body')))
            .thenThrow(const AppException(ForbiddenFailure(message: 'Phụ bếp không được hủy lô')));

        when(() => api.put(ApiEndpoints.nutritionFoodSampleDispose('smp-1'), body: any(named: 'body')))
            .thenThrow(const AppException(ValidationFailure(message: 'Chưa đủ 24 giờ lưu mẫu')));

        when(() => api.post(ApiEndpoints.procurementRequests, body: any(named: 'body')))
            .thenThrow(const AppException(ModuleUnavailableFailure(message: 'Module mua sắm chưa bật')));

        expect((await repo.submitMenu(menuId: 'm-1')).failureOrNull, isA<ValidationFailure>());
        expect(
          (await repo.cloneMenu(
            sourceMenuId: 'm-1',
            targetClassroomId: 'cls-2',
            targetWeekNumber: 50,
            targetSchoolYear: '2026-2027',
            targetStartDateKey: '2026-12-07',
            targetEndDateKey: '2026-12-11',
          )).failureOrNull,
          isA<ConflictFailure>(),
        );
        expect(
          (await repo.checkMenuAllergies(classroomId: 'cls-1', days: const [])).failureOrNull,
          isA<NetworkFailure>(),
        );
        expect(
          (await repo.exportInventoryFefo(
            ingredientId: 'ing-1',
            quantity: 50,
            mealDateKey: '2026-12-09',
          )).failureOrNull,
          isA<ValidationFailure>(),
        );
        expect(
          (await repo.returnInventoryLot(lotId: 'lot-1', quantity: 2, sourceExportTransactionId: 'tx-1')).failureOrNull,
          isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue),
        );
        expect((await repo.disposeInventoryLot(lotId: 'lot-1', reason: 'Hỏng')).failureOrNull, isA<ForbiddenFailure>());
        expect(
          (await repo.disposeFoodSample(sampleId: 'smp-1', status: 'disposed_normal')).failureOrNull,
          isA<ValidationFailure>(),
        );
        expect(
          (await repo.createProcurementRequest(category: 'food', reason: 'Mua gạo', items: const [])).failureOrNull,
          isA<ModuleUnavailableFailure>(),
        );
      },
    );
  });

  group('ChefMenusBloc, ChefSafetyInventoryBloc & ChefDailyBloc — Behavioral Workflows', () {
    late _MockKitchenOpsRepository repo;

    setUp(() {
      repo = _MockKitchenOpsRepository();
    });

    blocTest<ChefMenusBloc, ChefMenusState>(
      'xử lý lỗi tải lớp, lọc món ăn, kiểm tra dị ứng, tạo/sửa/sao chép/gửi duyệt thực đơn & xóa món',
      setUp: () {
        var firstClassLoad = true;
        when(() => repo.getKitchenClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          if (firstClassLoad) {
            firstClassLoad = false;
            return const Result.failure(NetworkFailure(message: 'Lỗi mạng tải lớp'));
          }
          return const Result.success([
            KitchenClassroomSummary(id: 'cls-1', name: 'Lớp Mầm 1', schoolYear: '2026-2027'),
            KitchenClassroomSummary(id: 'cls-2', name: 'Lớp Chồi 1', schoolYear: '2026-2027'),
          ]);
        });
        when(
          () => repo.getDishes(
            search: any(named: 'search'),
            category: any(named: 'category'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async =>
              const Result.success([KitchenDish(id: 'd-1', name: 'Cháo cá hồi', category: 'breakfast', calories: 210)]),
        );
        when(
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([
            KitchenWeeklyMenu(id: 'm-1', classroomId: 'cls-1', className: 'Lớp Mầm 1', weekNumber: 50),
          ]),
        );
        when(
          () => repo.getClassroomDietaryAlerts(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure(message: 'Timeout sổ dị ứng')));
        when(
          () => repo.checkMenuAllergies(
            classroomId: 'cls-1',
            days: any(named: 'days'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([
            KitchenMenuAllergyWarning(
              studentId: 's-1',
              studentName: 'Bé An',
              allergenMatched: 'seafood',
              dishName: 'Cháo tôm',
            ),
          ]),
        );
        when(
          () => repo.createMenu(
            classroomId: 'cls-1',
            startDateKey: '2026-12-07',
            days: any(named: 'days'),
            dietaryType: any(named: 'dietaryType'),
            medicalNotes: any(named: 'medicalNotes'),
            allergensExcluded: any(named: 'allergensExcluded'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenWeeklyMenu(id: 'm-2', classroomId: 'cls-1', className: 'Lớp Mầm 1', weekNumber: 50),
          ),
        );
        when(
          () => repo.cloneMenu(
            sourceMenuId: 'm-1',
            targetClassroomId: 'cls-2',
            targetWeekNumber: 51,
            targetSchoolYear: '2026-2027',
            targetStartDateKey: '2026-12-14',
            targetEndDateKey: '2026-12-18',
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenWeeklyMenu(id: 'm-3', classroomId: 'cls-2', className: 'Lớp Chồi 1', weekNumber: 51),
          ),
        );
        when(
          () => repo.submitMenu(menuId: 'm-1', note: 'Trình duyệt'),
        ).thenAnswer((_) async => const Result.failure(ValidationFailure(message: 'Còn cảnh báo dị ứng chưa xử lý')));
        when(
          () => repo.createDish(
            name: 'Canh rau ngót',
            category: 'soup',
            calories: any(named: 'calories'),
            servingSizeGram: any(named: 'servingSizeGram'),
            protein: any(named: 'protein'),
            fat: any(named: 'fat'),
            carbs: any(named: 'carbs'),
            allergens: any(named: 'allergens'),
            recipe: any(named: 'recipe'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(KitchenDish(id: 'd-2', name: 'Canh rau ngót', category: 'soup')),
        );
        when(() => repo.deleteDish(dishId: 'd-2')).thenAnswer((_) async => const Result.success('Đã xóa món'));
      },
      build: () => ChefMenusBloc(repo),
      act: (bloc) async {
        bloc.add(const ChefMenusStarted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.status, LoadStatus.failure);

        bloc.add(const ChefMenusRefreshed());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.failedAllergyClassroomIds, ['cls-1']);

        bloc.add(const ChefMenuAllergiesChecked(classroomId: 'cls-1', days: []));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.hasCheckedAllergies, isTrue);
        expect(bloc.state.checkedWarnings.length, 1);

        bloc.add(const ChefMenusFeedbackCleared());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.hasCheckedAllergies, isFalse);

        bloc.add(const ChefMenuCreated(classroomId: 'cls-1', startDateKey: '2026-12-07', days: []));
        await Future<void>.delayed(Duration.zero);

        bloc.add(
          const ChefMenuCloned(
            sourceMenuId: 'm-1',
            targetClassroomId: 'cls-2',
            targetWeekNumber: 51,
            targetSchoolYear: '2026-2027',
            targetStartDateKey: '2026-12-14',
            targetEndDateKey: '2026-12-18',
          ),
        );
        await Future<void>.delayed(Duration.zero);

        bloc.add(const ChefMenuSubmitted(menuId: 'm-1', note: 'Trình duyệt'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.submitFailure, isA<ValidationFailure>());

        bloc.add(const ChefDishesFiltered(search: 'Canh', category: 'soup'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChefDishSaved(name: 'Canh rau ngót', category: 'soup', calories: 95));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChefDishDeleted('d-2'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChefMenusClassroomSelected('cls-2'));
      },
      verify: (bloc) {
        expect(bloc.state.selectedClassroomId, 'cls-2');
        verify(
          () => repo.createMenu(
            classroomId: 'cls-1',
            startDateKey: '2026-12-07',
            days: any(named: 'days'),
            dietaryType: any(named: 'dietaryType'),
            medicalNotes: any(named: 'medicalNotes'),
            allergensExcluded: any(named: 'allergensExcluded'),
          ),
        ).called(1);
        verify(() => repo.deleteDish(dishId: 'd-2')).called(1);
      },
    );

    test('ChefSafetyInventoryBloc chặn phụ bếp ghi ATTP/mẫu lưu và chặn chạm đúp nhập kho qua droppable()', () async {
      void stubBundle() {
        when(
          () => repo.getSafetyDay(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(KitchenSafetyDayReport(dateKey: '2026-12-09')));
        when(() => repo.getFoodSamples(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(KitchenInventoryAlerts()));
        when(() => repo.getInventory(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleLot]));
        when(() => repo.getInventoryTransactions(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getIngredients(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleIngredient]));
        when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getProcurementItems(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ModuleUnavailableFailure(message: 'Module chưa bật')));
        when(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ModuleUnavailableFailure(message: 'Module chưa bật')));
        when(() => repo.getSuppliers(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleSupplier]));
        when(() => repo.getEquipments(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleEquipment]));
      }

      stubBundle();

      // 1. Phụ bếp (isKitchenHelper = true) bị chặn chefOnly mutations
      final helperBloc = ChefSafetyInventoryBloc(repo, clock: () => DateTime(2026, 12, 9, 8), isKitchenHelper: true);
      addTearDown(helperBloc.close);

      helperBloc.add(
        const ChefSafetyStepSubmitted(mealType: KitchenMealSlot.lunch, step: 1, checks: {'sourceVerified': true}),
      );
      await Future<void>.delayed(Duration.zero);
      expect(helperBloc.state.submitFailure, isA<ForbiddenFailure>());
      verifyNever(
        () => repo.recordSafetyStep(
          dateKey: any(named: 'dateKey'),
          mealType: any(named: 'mealType'),
          step: any(named: 'step'),
          checks: any(named: 'checks'),
        ),
      );

      // 2. Bếp chính tải bundle (procurementAvailable = false khi 501) + droppable() chặn chạm đúp nhập kho
      final importCompleter = Completer<Result<KitchenInventoryLot>>();
      when(
        () => repo.importInventory(
          ingredientId: 'ing-1',
          quantity: 10,
          unit: 'kg',
          costPerUnit: 145000,
          expiryDateKey: '2026-12-20',
          supplierName: 'Thực phẩm Hoa Nắng',
          storageLocation: 'Kho mát A1',
          supplierId: any(named: 'supplierId'),
          batchNumber: any(named: 'batchNumber'),
        ),
      ).thenAnswer((_) => importCompleter.future);

      final chefBloc = ChefSafetyInventoryBloc(repo, clock: () => DateTime(2026, 12, 9, 8));
      addTearDown(chefBloc.close);

      chefBloc.add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-09'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(chefBloc.state.status, LoadStatus.success);
      expect(chefBloc.state.procurementAvailable, isFalse);

      const importEvent = ChefInventoryImported(
        ingredientId: 'ing-1',
        quantity: 10,
        unit: 'kg',
        costPerUnit: 145000,
        expiryDateKey: '2026-12-20',
        supplierName: 'Thực phẩm Hoa Nắng',
        storageLocation: 'Kho mát A1',
      );
      chefBloc.add(importEvent);
      chefBloc.add(importEvent);
      await Future<void>.delayed(Duration.zero);

      verify(
        () => repo.importInventory(
          ingredientId: 'ing-1',
          quantity: 10,
          unit: 'kg',
          costPerUnit: 145000,
          expiryDateKey: '2026-12-20',
          supplierName: 'Thực phẩm Hoa Nắng',
          storageLocation: 'Kho mát A1',
          supplierId: null,
          batchNumber: null,
        ),
      ).called(1);

      importCompleter.complete(
        const Result.failure(TimeoutFailure(isMutation: true, message: 'Timeout ghi phiếu nhập kho')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(chefBloc.state.submitStatus, SubmitStatus.failure);
      expect(chefBloc.state.submitFailure, isA<TimeoutFailure>());

      chefBloc.add(const ChefSafetyInventoryFeedbackCleared());
      await Future<void>.delayed(Duration.zero);
      expect(chefBloc.state.submitStatus, SubmitStatus.idle);
    });

    blocTest<ChefDailyBloc, ChefDailyState>(
      'ghi nhận writeRecoveryFailure khi giao/chốt suất ăn bị TimeoutFailure nhưng xóa khi gặp ValidationFailure',
      setUp: () {
        when(
          () => repo.getDailyServingPlan(
            dateKey: '2026-12-09',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(DailyServingPlan(dateKey: '2026-12-09', totalRecommendedServings: 0)),
        );
        when(
          () => repo.getServingOperations(
            dateKey: '2026-12-09',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getReconciliation(
            dateKey: '2026-12-09',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(KitchenReconciliationReport(dateKey: '2026-12-09')));
        when(() => repo.getMenus(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.recordDelivered(
            classroomId: 'cls-1',
            dateKey: '2026-12-09',
            count: 20,
            note: any(named: 'note'),
          ),
        ).thenAnswer(
          (_) async => const Result.failure(TimeoutFailure(isMutation: true, message: 'Timeout giao suất ăn')),
        );
        when(
          () => repo.closeReconciliation(
            dateKey: '2026-12-09',
            leftoverCookedCount: 2,
            disposedCookedCount: 5,
            note: any(named: 'note'),
          ),
        ).thenAnswer((_) async => const Result.failure(ValidationFailure(message: 'Số hủy vượt số dư thực tế')));
      },
      build: () => ChefDailyBloc(repo, clock: () => DateTime(2026, 12, 9, 10)),
      act: (bloc) async {
        bloc.add(const ChefDailyLoaded(dateKey: '2026-12-09'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.status, LoadStatus.empty);

        bloc.add(const ChefDailyDeliveredRecorded(classroomId: 'cls-1', count: 20));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.writeRecoveryFailure, isA<TimeoutFailure>());

        bloc.add(const ChefDailyReconciliationClosed(leftoverCookedCount: 2, disposedCookedCount: 5));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.submitFailure, isA<ValidationFailure>());
        expect(bloc.state.writeRecoveryFailure, isNull);

        bloc.add(const ChefDailyFeedbackCleared());
      },
      verify: (bloc) {
        expect(bloc.state.submitStatus, SubmitStatus.idle);
      },
    );
  });

  group('Kitchen Pages & Operational Action Sheets — Interactive Workflows', () {
    testWidgets('ChefMenusView chuyển đổi Thực đơn tuần / Danh mục món & kiểm tra sheet Sao chép + Soạn món ăn', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final menusBloc = _MockChefMenusBloc();
      final stream = StreamController<ChefMenusState>.broadcast();
      addTearDown(stream.close);

      const failState = ChefMenusState(
        status: LoadStatus.failure,
        failure: NetworkFailure(message: 'Không tải được thực đơn'),
      );
      final loadedState = ChefMenusState(
        status: LoadStatus.success,
        classrooms: const [
          KitchenClassroomSummary(id: 'cls-1', name: 'Lớp Mầm 1', schoolYear: '2026-2027'),
          KitchenClassroomSummary(id: 'cls-2', name: 'Lớp Chồi 1', schoolYear: '2026-2027'),
        ],
        selectedClassroomId: 'cls-1',
        menus: [
          KitchenWeeklyMenu(
            id: 'm-1',
            classroomId: 'cls-1',
            className: 'Lớp Mầm 1',
            weekNumber: 50,
            schoolYear: '2026-2027',
            startDate: DateTime(2026, 12, 7),
            endDate: DateTime(2026, 12, 11),
          ),
        ],
        dishes: const [
          KitchenDish(
            id: 'd-1',
            name: 'Cá hồi áp chảo sốt cam',
            category: 'main_course',
            calories: 260,
            servingSizeGram: 120,
            allergens: ['seafood'],
          ),
        ],
      );

      whenListen(menusBloc, stream.stream, initialState: failState);

      await tester.pumpWidget(
        _wrapApp(BlocProvider<ChefMenusBloc>.value(value: menusBloc, child: const ChefMenusView())),
      );
      await tester.pumpAndSettle();

      // Bấm Thử lại khi lỗi tải
      await tester.tap(find.text('Thử lại'));
      verify(() => menusBloc.add(const ChefMenusStarted())).called(1);

      // Phát trạng thái thành công & chuyển sang Danh mục món ăn
      stream.add(loadedState);
      await tester.pumpAndSettle();
      expect(find.textContaining('Lớp Mầm 1'), findsWidgets);

      await tester.tap(find.byIcon(Icons.restaurant_menu_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Cá hồi áp chảo sốt cam'), findsOneWidget);

      final hostCtx = tester.element(find.byType(ChefMenusView));

      // Kiểm tra showChefMenuCloneSheet
      unawaited(
        showChefMenuCloneSheet(
          hostCtx,
          bloc: menusBloc,
          sourceMenu: loadedState.menus.single,
          classrooms: loadedState.classrooms,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.copy_rounded));
      await tester.pumpAndSettle();
      final cloned =
          verify(() => menusBloc.add(captureAny(that: isA<ChefMenuCloned>()))).captured.single as ChefMenuCloned;
      expect(cloned.sourceMenuId, 'm-1');
      expect(cloned.targetStartDateKey, '2026-12-14');
      expect(cloned.targetEndDateKey, '2026-12-18');

      // Kiểm tra showChefDishEditorSheet: chặn tên rỗng -> chọn dị nguyên -> lưu thành công
      unawaited(showChefDishEditorSheet(hostCtx, bloc: menusBloc));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.save_outlined));
      await tester.pumpAndSettle();
      verifyNever(() => menusBloc.add(any(that: isA<ChefDishSaved>())));

      await tester.enterText(
        find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppTextField)).first,
        'Tôm hấp nước dừa',
      );
      final chipInSheet = find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppFilterChip)).first;
      await tester.ensureVisible(chipInSheet);
      await tester.tap(chipInSheet);
      await tester.pumpAndSettle();
      final saveDishBtn = find.byIcon(Icons.save_outlined);
      await tester.ensureVisible(saveDishBtn);
      await tester.tap(saveDishBtn);
      await tester.pumpAndSettle();

      final dishSaved =
          verify(() => menusBloc.add(captureAny(that: isA<ChefDishSaved>()))).captured.single as ChefDishSaved;
      expect(dishSaved.name, 'Tôm hấp nước dừa');
      expect(dishSaved.allergens, isNotEmpty);
    });

    testWidgets('ATTP 3 bước & Lưu mẫu 24h: chặn thiếu ghi chú sự cố, kiểm định nhiệt độ/khối lượng và khóa 24h', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final invBloc = _MockChefSafetyInventoryBloc();
      final now = DateTime.utc(2026, 12, 9, 4, 0);
      when(() => invBloc.state).thenReturn(const ChefSafetyInventoryState(status: LoadStatus.success));

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider<ChefSafetyInventoryBloc>.value(
            value: invBloc,
            child: ChefInventorySafetyView(now: now),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final hostCtx = tester.element(find.byType(ChefInventorySafetyView));

      // 1. showChefSafetyStepSheet (Bước 3 — S-24): mọi công tắc mặc định tắt (false);
      // nút Xác nhận đạt bị khóa cho tới khi bật đủ các công tắc; bấm Ghi nhận tạm giữ khi chưa nhập ghi chú bị chặn.
      unawaited(showChefSafetyStepSheet(hostCtx, bloc: invBloc, mealType: KitchenMealSlot.lunch, step: 3));
      await tester.pumpAndSettle();
      expect(find.byType(LucianMorphActionButton), findsOneWidget);
      expect(tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton)).onPressed, isNull);

      await tester.tap(find.byIcon(Icons.pause_circle_outline_rounded));
      await tester.pumpAndSettle();
      verifyNever(() => invBloc.add(any(that: isA<ChefSafetyStepSubmitted>())));

      await tester.enterText(find.byType(AppTextField).first, 'Khay chia suất cần tráng nước sôi lại');
      await tester.tap(find.byIcon(Icons.pause_circle_outline_rounded));
      await tester.pumpAndSettle();
      final safetySubmitted =
          verify(() => invBloc.add(captureAny(that: isA<ChefSafetyStepSubmitted>()))).captured.single
              as ChefSafetyStepSubmitted;
      expect(safetySubmitted.step, 3);
      expect(safetySubmitted.checks['sensoryPassed'], isFalse);
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      // 2. showCreateFoodSampleSheet: kiểm tra minWeight (>=100g) & nhiệt độ chuẩn (2-8°C)
      const safetyDay = KitchenSafetyDayReport(
        dateKey: '2026-12-09',
        expectedByMeal: {
          'lunch': ['Thịt kho trứng cút', 'Canh bí đỏ'],
        },
      );
      unawaited(showCreateFoodSampleSheet(hostCtx, bloc: invBloc, safetyDay: safetyDay, now: now));
      await tester.pumpAndSettle();
      expect(find.text('Thịt kho trứng cút'), findsWidgets);

      final sampleFields = find.byType(AppTextField);
      // Nhập khối lượng 50g (< 100g) -> bị chặn
      await tester.enterText(sampleFields.at(2), '50');
      await tester.tap(find.byIcon(Icons.science_outlined));
      await tester.pumpAndSettle();
      verifyNever(() => invBloc.add(any(that: isA<ChefFoodSampleCreated>())));

      // Sửa khối lượng 120g nhưng nhiệt độ 12°C (> 8°C) -> bị chặn
      await tester.enterText(sampleFields.at(2), '120');
      await tester.enterText(sampleFields.at(3), '12');
      await tester.tap(find.byIcon(Icons.science_outlined));
      await tester.pumpAndSettle();
      verifyNever(() => invBloc.add(any(that: isA<ChefFoodSampleCreated>())));

      // Sửa nhiệt độ 4°C hợp lệ -> lưu thành công
      await tester.enterText(sampleFields.at(3), '4');
      await tester.tap(find.byIcon(Icons.science_outlined));
      await tester.pumpAndSettle();
      final createdSample =
          verify(() => invBloc.add(captureAny(that: isA<ChefFoodSampleCreated>()))).captured.single
              as ChefFoodSampleCreated;
      expect(createdSample.dishName, 'Thịt kho trứng cút');
      expect(createdSample.sampleWeightGram, 120);
      expect(createdSample.storageTemperature, 4);

      // 3. showDisposeFoodSampleSheet: mẫu < 24h khóa hủy thường, bắt buộc nhập lý do niêm phong
      final freshSample = KitchenFoodSample(
        id: 'smp-fresh',
        sampleCode: 'MAU-FRESH',
        mealType: 'lunch',
        dishName: 'Canh bí đỏ',
        storedAt: now.subtract(const Duration(hours: 6)),
      );
      unawaited(showDisposeFoodSampleSheet(hostCtx, bloc: invBloc, sample: freshSample, now: now));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.check_circle_outline_rounded));
      await tester.pumpAndSettle();
      verifyNever(() => invBloc.add(any(that: isA<ChefFoodSampleDisposed>())));

      await tester.enterText(find.byType(AppTextField).first, 'Niêm phong kiểm tra theo yêu cầu y tế');
      await tester.tap(find.byIcon(Icons.check_circle_outline_rounded));
      await tester.pumpAndSettle();
      final sealedEvent =
          verify(() => invBloc.add(captureAny(that: isA<ChefFoodSampleDisposed>()))).captured.single
              as ChefFoodSampleDisposed;
      expect(sealedEvent.status, 'investigating');
    });

    testWidgets('Kho FEFO (Nhập/Xuất/Hoàn/Hủy) & Tab Đề xuất/Mua sắm/Nhà cung cấp/Thiết bị', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final invBloc = _MockChefSafetyInventoryBloc();
      const fullState = ChefSafetyInventoryState(
        status: LoadStatus.success,
        dateKey: '2026-12-09',
        ingredients: [_sampleIngredient],
        inventoryLots: [_sampleLot],
        suppliers: [_sampleSupplier],
        equipments: [_sampleEquipment],
        procurementAvailable: true,
        procurementItems: [
          ProcurementCatalogItem(
            id: 'cat-1',
            name: 'Gạo ST25 túi 25kg',
            category: 'food',
            unit: 'bao',
            defaultUnitPrice: 520000,
          ),
        ],
        kitchenRequests: [
          KitchenRequest(
            id: 'kr-1',
            requestCode: 'KR-01',
            requestType: 'ingredient_purchase',
            title: 'Bổ sung rau củ tuần 50',
            totalEstimatedCost: 1500000,
            approvalNotes: 'Đã duyệt ngân sách',
            status: 'approved',
          ),
        ],
        procurementRequests: [
          KitchenProcurementRequest(
            id: 'pr-1',
            category: 'food',
            reason: 'Dự trữ gạo tháng 12',
            totalEstimatedCost: 2600000,
            status: 'approved_l1',
            items: [ProcurementRequestItem(itemName: 'Gạo ST25', quantity: 5, unit: 'bao')],
          ),
        ],
      );
      when(() => invBloc.state).thenReturn(fullState);

      await tester.pumpWidget(
        _wrapApp(BlocProvider<ChefSafetyInventoryBloc>.value(value: invBloc, child: const ChefInventorySafetyView())),
      );
      await tester.pumpAndSettle();

      // Chuyển sang phân đoạn 3: Đề xuất & Thiết bị (ChefOpsResourcesTab)
      await tester.tap(find.byIcon(Icons.build_circle_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Bổ sung rau củ tuần 50'), findsOneWidget);
      expect(find.textContaining('Gạo ST25'), findsOneWidget);
      expect(find.textContaining('Tủ hấp cơm công nghiệp 12 khay'), findsOneWidget);

      // Mở sheet bảo trì thiết bị từ thẻ thiết bị
      await tester.tap(find.byIcon(Icons.build_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.build_circle_outlined).last);
      await tester.pumpAndSettle();
      verifyNever(() => invBloc.add(any(that: isA<ChefEquipmentMaintenanceLogged>())));

      await tester.enterText(find.byType(AppTextField).first, 'Vệ sinh gioăng nhiệt & van xả áp');
      await tester.tap(find.byIcon(Icons.build_circle_outlined).last);
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefEquipmentMaintenanceLogged>()))).called(1);

      final hostCtx = tester.element(find.byType(ChefInventorySafetyView));

      // 1. showCreateIngredientSheet
      unawaited(showCreateIngredientSheet(hostCtx, bloc: invBloc));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AppTextField).first, 'Bí đỏ Đà Lạt');
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefIngredientCreated>()))).called(1);

      // 2. showImportInventorySheet (kiểm tra chặn số lượng <= 0 rồi nhập hợp lệ)
      unawaited(
        showImportInventorySheet(
          hostCtx,
          bloc: invBloc,
          ingredients: const [_sampleIngredient],
          suppliers: const [_sampleSupplier],
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AppTextField).first, '0');
      await tester.tap(find.byIcon(Icons.move_to_inbox_rounded));
      await tester.pumpAndSettle();
      verifyNever(() => invBloc.add(any(that: isA<ChefInventoryImported>())));

      await tester.enterText(find.byType(AppTextField).first, '15');
      await tester.tap(find.byIcon(Icons.move_to_inbox_rounded));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefInventoryImported>()))).called(1);

      // 3. showExportInventorySheet
      unawaited(
        showExportInventorySheet(
          hostCtx,
          bloc: invBloc,
          ingredients: const [_sampleIngredient],
          inventoryLots: const [_sampleLot],
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AppTextField).first, '4');
      await tester.tap(find.byIcon(Icons.outbox_rounded));
      await tester.pumpAndSettle();
      final exported =
          verify(() => invBloc.add(captureAny(that: isA<ChefInventoryExported>()))).captured.single
              as ChefInventoryExported;
      expect(exported.quantity, 4);

      // 4. showReturnInventoryLotSheet: bỏ tích rawAndSafe -> bị chặn -> tích lại -> gửi thành công
      final exportTx = KitchenInventoryTransaction(
        id: 'tx-exp-1',
        type: 'export',
        ingredientId: 'ing-1',
        ingredientName: 'Thịt thăn heo sạch',
        quantity: 4,
        unit: 'kg',
        createdAt: DateTime(2026, 12, 9, 7, 30),
      );
      unawaited(showReturnInventoryLotSheet(hostCtx, bloc: invBloc, lot: _sampleLot, exportTransactions: [exportTx]));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.undo_rounded));
      await tester.pumpAndSettle();
      verifyNever(() => invBloc.add(any(that: isA<ChefInventoryReturned>())));

      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.undo_rounded));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefInventoryReturned>()))).called(1);

      // 5. showDisposeInventoryLotDialog
      unawaited(showDisposeInventoryLotDialog(hostCtx, bloc: invBloc, lot: _sampleLot));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'Bao bì rách khi kiểm kho',
      );
      await tester.pump();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(const ChefInventoryDisposed(lotId: 'lot-1', reason: 'Bao bì rách khi kiểm kho')))
          .called(1);

      // 6. showCreateProcurementRequestSheet, showCreateKitchenRequestSheet, showCreateSupplierSheet & showCreateEquipmentSheet
      unawaited(showCreateProcurementRequestSheet(hostCtx, bloc: invBloc, catalogItems: fullState.procurementItems));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String?>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gạo ST25 túi 25kg').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AppTextField).last, 'Bổ sung gạo tuần tới');
      await tester.tap(find.byIcon(Icons.shopping_cart_checkout_rounded));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefProcurementRequestCreated>()))).called(1);

      unawaited(showCreateKitchenRequestSheet(hostCtx, bloc: invBloc));
      await tester.pumpAndSettle();
      final krFields = find.byType(AppTextField);
      await tester.enterText(krFields.at(1), 'Đề xuất mua khay inox');
      await tester.enterText(krFields.at(2), 'Khay inox 304 có nắp');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefKitchenRequestCreated>()))).called(1);

      unawaited(showCreateSupplierSheet(hostCtx, bloc: invBloc));
      await tester.pumpAndSettle();
      final supFields = find.byType(AppTextField);
      await tester.enterText(supFields.at(0), 'Rau Sạch Đà Lạt');
      await tester.enterText(supFields.at(1), 'NCC-DL');
      await tester.enterText(supFields.at(2), '0912345678');
      await tester.tap(find.byIcon(Icons.storefront_rounded));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefSupplierCreated>()))).called(1);

      unawaited(showCreateEquipmentSheet(hostCtx, bloc: invBloc));
      await tester.pumpAndSettle();
      final eqFields = find.byType(AppTextField);
      await tester.enterText(eqFields.at(0), 'Máy sấy chén tiệt trùng UV');
      await tester.enterText(eqFields.at(1), 'TB-UV-02');
      await tester.tap(find.byIcon(Icons.kitchen_rounded));
      await tester.pumpAndSettle();
      verify(() => invBloc.add(any(that: isA<ChefEquipmentCreated>()))).called(1);
    });
  });

  group('Kitchen Accessibility Matrix — 320x720 @ 200% TextScaler (VI/EN × Light/Dark, 0 Overflow)', () {
    const matrix = <(Locale, Brightness)>[
      (Locale('vi'), Brightness.light),
      (Locale('vi'), Brightness.dark),
      (Locale('en'), Brightness.light),
      (Locale('en'), Brightness.dark),
    ];

    for (final (locale, brightness) in matrix) {
      testWidgets(
        'ChefHomeView, ChefMenusView & ChefInventorySafetyView không tràn ở 320x720 @200% ($locale, $brightness)',
        (tester) async {
          tester.view.physicalSize = const Size(320, 720);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final dailyBloc = _MockChefDailyBloc();
          final menusBloc = _MockChefMenusBloc();
          final invBloc = _MockChefSafetyInventoryBloc();

          when(() => dailyBloc.state).thenReturn(
            const ChefDailyState(
              status: LoadStatus.empty,
              dateKey: '2026-12-09',
              servingPlan: DailyServingPlan(dateKey: '2026-12-09', totalRecommendedServings: 0),
            ),
          );

          when(() => menusBloc.state).thenReturn(
            ChefMenusState(
              status: LoadStatus.success,
              classrooms: const [KitchenClassroomSummary(id: 'c1', name: 'Lớp Mẫu Giáo Nhỡ 1')],
              selectedClassroomId: 'c1',
              menus: [
                KitchenWeeklyMenu(
                  id: 'm1',
                  classroomId: 'c1',
                  className: 'Lớp Mẫu Giáo Nhỡ 1',
                  weekNumber: 50,
                  schoolYear: '2026-2027',
                  startDate: DateTime(2026, 12, 7),
                  endDate: DateTime(2026, 12, 11),
                ),
              ],
            ),
          );

          when(() => invBloc.state).thenReturn(
            const ChefSafetyInventoryState(
              status: LoadStatus.success,
              dateKey: '2026-12-09',
              safetyDay: KitchenSafetyDayReport(dateKey: '2026-12-09'),
              inventoryLots: [_sampleLot],
              ingredients: [_sampleIngredient],
            ),
          );

          for (final screen in <Widget>[
            BlocProvider<ChefDailyBloc>.value(
              value: dailyBloc,
              child: ChefHomeView(now: DateTime.utc(2026, 12, 9, 3)),
            ),
            BlocProvider<ChefMenusBloc>.value(value: menusBloc, child: const ChefMenusView()),
            BlocProvider<ChefSafetyInventoryBloc>.value(
              value: invBloc,
              child: ChefInventorySafetyView(now: DateTime.utc(2026, 12, 9, 3)),
            ),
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
