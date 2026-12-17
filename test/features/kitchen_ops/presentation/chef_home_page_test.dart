import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/hn_management_layout.dart';
import 'package:school_mobile/core/widgets/lucian_bell_button.dart';
import 'package:school_mobile/core/widgets/lucian_segmented_meter.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_home_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_inventory_safety_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChefDailyBloc extends MockBloc<ChefDailyEvent, ChefDailyState> implements ChefDailyBloc {}

class _MockChefSafetyInventoryBloc extends MockBloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState>
    implements ChefSafetyInventoryBloc {}

const _todayKey = '2026-12-03';
final _todayNow = DateTime.utc(2026, 12, 3, 3, 30);

const _loadedDailyState = ChefDailyState(
  status: LoadStatus.success,
  dateKey: _todayKey,
  servingPlan: DailyServingPlan(
    dateKey: _todayKey,
    totalEnrolledStudents: 48,
    totalStudentsPresent: 42,
    totalUnmarkedStudents: 2,
    totalRecommendedServings: 42,
    classBreakdown: [
      ClassroomServingPlan(
        classroomId: 'c1',
        className: 'Lớp Mầm 1',
        totalEnrolledStudents: 24,
        actualPresentStudents: 22,
        unmarkedCount: 0,
        recommendedServings: 22,
        attendanceComplete: true,
      ),
      ClassroomServingPlan(
        classroomId: 'c2',
        className: 'Lớp Chồi 1',
        totalEnrolledStudents: 24,
        actualPresentStudents: 20,
        unmarkedCount: 2,
        recommendedServings: 20,
        attendanceComplete: false,
      ),
    ],
  ),
  operationsByClass: {
    'c1': MealServingOperation(id: 'op1', dateKey: _todayKey, classroomId: 'c1', plannedAtCook: 22, cookedCount: 22),
  },
  allergyByClass: {
    'c1': ClassroomAllergySummary(
      classroomId: 'c1',
      classroomName: 'Lớp Mầm 1',
      count: 1,
      blockedAllergens: ['crustacean'],
      alerts: [
        KitchenDietaryAlert(
          studentId: 's1',
          studentName: 'Bé Minh Anh',
          allergies: [KitchenAllergyItem(allergen: 'crustacean', severity: 'severe')],
        ),
      ],
    ),
  },
  reconciliation: KitchenReconciliationReport(
    dateKey: _todayKey,
    totalPlanned: 42,
    totalCooked: 22,
    totalDelivered: 0,
    totalReceived: 0,
    blockers: [],
  ),
);

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const ChefDailyCookedRecorded(classroomId: 'c2', count: 20));
  });

  testWidgets('ChefHomeView chế độ Bếp trưởng (head_chef) hiển thị KPI, cảnh báo điểm danh, dị ứng và nút chốt sổ', (
    tester,
  ) async {
    final bloc = _MockChefDailyBloc();
    when(() => bloc.state).thenReturn(_loadedDailyState);

    await tester.pumpWidget(
      _wrap(
        BlocProvider<ChefDailyBloc>.value(
          value: bloc,
          child: ChefHomeView(isKitchenHelper: false, now: _todayNow),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Điều phối nhà bếp hôm nay'), findsOneWidget);
    expect(find.textContaining('1 lớp chưa hoàn tất điểm danh'), findsOneWidget);
    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.text('1 bé dị ứng/bệnh lý'), findsOneWidget);
    expect(find.text('Đã giao lớp'), findsOneWidget);

    // Cảnh báo dị ứng đỏ phải đặt ngay dưới thẻ Hero, TRƯỚC HnStatStrip và LucianSegmentedMeter
    final allergyTop = tester.getTopLeft(find.text('Lưu ý 1 bé dị ứng / chế độ ăn riêng')).dy;
    final statStripTop = tester.getTopLeft(find.byType(HnStatStrip)).dy;
    final meterTop = tester.getTopLeft(find.byType(LucianSegmentedMeter)).dy;
    expect(allergyTop, lessThan(statStripTop));
    expect(allergyTop, lessThan(meterTop));

    // Nút chuông thông báo không gắn số cảnh báo vận hành
    final bell = tester.widget<LucianBellButton>(find.byType(LucianBellButton));
    expect(bell.unreadCount, 0);

    await tester.scrollUntilVisible(find.text('Chốt đối soát suất ăn'), 250);
    expect(find.text('Chốt đối soát suất ăn'), findsOneWidget);
  });

  testWidgets('ChefHomeView hiển thị thẻ Thực đơn hôm nay khi có thực đơn ngày', (tester) async {
    final bloc = _MockChefDailyBloc();
    when(() => bloc.state).thenReturn(
      _loadedDailyState.copyWith(
        activeMenu: const KitchenWeeklyMenu(
          id: 'm1',
          classroomId: 'c1',
          className: 'Lớp Mầm 1',
          weekNumber: 49,
          status: 'published',
        ),
        todayMenuDay: const KitchenMenuDay(
          dayOfWeek: 'thursday',
          breakfast: KitchenMenuMeal(items: [KitchenMenuMealItem(dishName: 'Cháo thịt bằm')]),
          lunch: KitchenMenuLunch(
            mainDishes: [KitchenMenuMealItem(dishName: 'Thịt kho trứng')],
            soupDishes: [KitchenMenuMealItem(dishName: 'Canh rau ngót')],
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<ChefDailyBloc>.value(
          value: bloc,
          child: ChefHomeView(isKitchenHelper: false, now: _todayNow),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Thực đơn hôm nay'), 250);
    await tester.pumpAndSettle();
    expect(find.text('Thực đơn hôm nay'), findsOneWidget);
    expect(find.text('Cháo thịt bằm'), findsOneWidget);
    expect(find.textContaining('Thịt kho trứng'), findsOneWidget);
    expect(find.text('Xem thực đơn tuần'), findsOneWidget);
  });

  testWidgets('ChefHomeView chế độ Phụ bếp (kitchen_helper) giữ thao tác bếp ngày nhưng ẩn nút chốt sổ cuối ngày', (
    tester,
  ) async {
    final bloc = _MockChefDailyBloc();
    when(() => bloc.state).thenReturn(_loadedDailyState);

    await tester.pumpWidget(
      _wrap(
        BlocProvider<ChefDailyBloc>.value(
          value: bloc,
          child: ChefHomeView(isKitchenHelper: true, now: _todayNow),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ca phụ bếp hôm nay'), findsOneWidget);
    expect(find.text('Đã giao lớp'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Thao tác chốt đối soát cuối ngày dành cho Bếp trưởng.'), 250);
    expect(find.text('Chốt đối soát suất ăn'), findsNothing);
  });

  testWidgets('ChefInventorySafetyView hiển thị khóa hủy mẫu trước 24h cho mẫu lưu chưa đủ thời gian', (tester) async {
    final bloc = _MockChefSafetyInventoryBloc();
    when(() => bloc.state).thenReturn(
      ChefSafetyInventoryState(
        status: LoadStatus.success,
        dateKey: _todayKey,
        safetyDay: const KitchenSafetyDayReport(
          dateKey: _todayKey,
          expectedByMeal: {
            'lunch': ['Cá hồi áp chảo'],
          },
        ),
        foodSamples: [
          KitchenFoodSample(
            id: 'smp1',
            sampleCode: 'MAU-20261203-01',
            mealType: 'lunch',
            dishName: 'Cá hồi áp chảo',
            storageFridge: 'Tủ 01',
            storedAt: DateTime.utc(2026, 12, 3, 2, 0),
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<ChefSafetyInventoryBloc>.value(
          value: bloc,
          child: ChefInventorySafetyView(now: _todayNow),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Niêm phong / Gửi xét nghiệm (khóa hủy 24h)'), 250);
    expect(find.textContaining('mới đủ 24h'), findsOneWidget);
    expect(find.text('Niêm phong / Gửi xét nghiệm (khóa hủy 24h)'), findsOneWidget);
  });
}
