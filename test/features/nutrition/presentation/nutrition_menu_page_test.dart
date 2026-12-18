import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/pages/nutrition_menu_page.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/class_day_meal_detail_sheet.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/meal_serving_card.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/parent_menu_body.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart' show StudentSummary;
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockNutritionBloc extends MockBloc<NutritionEvent, NutritionState> implements NutritionBloc {}

const _todayKey = '2026-11-30';

final _readyRecord = MealServingRecord(
  id: 'ms-1',
  dateKey: _todayKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
  deliveredCount: 20,
  deliveredAt: DateTime.utc(2026, 11, 30, 3, 30),
);

final _confirmedRecord = MealServingRecord(
  id: 'ms-1',
  dateKey: _todayKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
  deliveredCount: 20,
  deliveredAt: DateTime.utc(2026, 11, 30, 3, 30),
  receivedCount: 20,
  receivedAt: DateTime.utc(2026, 11, 30, 3, 45),
);

Widget _wrap(Widget child, {RoleTheme role = RoleTheme.teacher}) {
  return MaterialApp(
    theme: AppTheme.build(role, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: child,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(const NutritionMealReceiptSubmitted(count: 20));
    registerFallbackValue(const NutritionMealReceiptStatusCleared());
    registerFallbackValue(const NutritionMealServingRefreshed());
    registerFallbackValue(const NutritionServingDateSelected(_todayKey));
  });

  testWidgets('NutritionMenuView giáo viên hiển thị cảnh báo dị ứng, thẻ suất ăn, lịch sử và chi tiết bữa ăn lớp', (
    tester,
  ) async {
    final classBloc = _MockClassSelectorBloc();
    final nutritionBloc = _MockNutritionBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Lớp Mầm 1')],
        selectedId: 'c1',
      ),
    );
    when(() => nutritionBloc.state).thenReturn(
      NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        selectedMenuId: 'm1',
        servingStatus: LoadStatus.success,
        mealServing: _confirmedRecord,
        plannedServings: 22,
        servingDateKey: _todayKey,
        dietaryAlerts: const ClassroomDietaryAlerts(
          classroomName: 'Lớp Mầm 1',
          count: 1,
          blockedAllergens: ['tôm'],
          alerts: [
            StudentDietaryAlert(
              studentId: 's1',
              studentName: 'Bé Mẫu',
              allergies: [StudentAllergyItem(allergen: 'Tôm', severity: 'severe')],
            ),
          ],
        ),
        menus: const [
          WeeklyMenu(
            id: 'm1',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            weekNumber: 47,
            days: [
              DayMenu(
                dayOfWeek: 'monday',
                breakfast: MealEntry(dishes: ['Cháo tôm thịt']),
                lunch: LunchMeal(mainDishes: ['Cá hồi áp chảo'], soupDishes: ['Canh bí đỏ']),
                totalCalories: 850,
              ),
            ],
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<NutritionBloc>.value(value: nutritionBloc),
          ],
          child: const NutritionMenuView(isTeacher: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nhận suất ăn của lớp'), findsOneWidget);
    expect(find.text('Suất dự kiến theo sĩ số: 22'), findsOneWidget);
    expect(find.text('Đã xác nhận nhận suất'), findsOneWidget);
    expect(find.text('Lớp đã nhận: 20 suất'), findsOneWidget);
    expect(find.text('Bé Mẫu'), findsOneWidget);
    final menuListScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Cháo tôm thịt'), 250, scrollable: menuListScrollable);
    await tester.ensureVisible(find.text('Cháo tôm thịt'));
    await tester.pumpAndSettle();
    expect(find.text('850 kcal'), findsOneWidget);
    expect(find.text('Cháo tôm thịt'), findsOneWidget);
    expect(find.textContaining('Cá hồi áp chảo'), findsOneWidget);

    // Mở sheet Chi tiết bữa ăn lớp của ngày Thứ Hai → hiện tên bé dị ứng khớp món Cháo tôm thịt.
    await tester.tap(find.text('Cháo tôm thịt'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chi tiết bữa ăn lớp —'), findsOneWidget);
    expect(find.text('Bé cần lưu ý dị ứng: Bé Mẫu'), findsOneWidget);
  });

  testWidgets('NutritionMenuView phụ huynh KHÔNG hiển thị thẻ nhận suất ăn của giáo viên', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final nutritionBloc = _MockNutritionBloc();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1')],
        selectedId: 's1',
      ),
    );
    when(() => nutritionBloc.state).thenReturn(
      NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: false,
        selectedMenuId: 'm1',
        servingStatus: LoadStatus.success,
        mealServing: _readyRecord,
        servingDateKey: _todayKey,
        menus: const [WeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Mầm 1', weekNumber: 47)],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<NutritionBloc>.value(value: nutritionBloc),
          ],
          child: const NutritionMenuView(isTeacher: false),
        ),
        role: RoleTheme.parent,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nhận suất ăn của lớp'), findsNothing);
    expect(find.text('Xác nhận nhận suất'), findsNothing);
  });

  testWidgets(
    'STT 32.1, 32.3, 32.4, 34.4: ParentMenuBody tách biệt tuần chưa công bố vs ngày rỗng & cảnh báo dị ứng bé',
    (tester) async {
      // 1. Tuần chưa công bố (draft) → hiện rõ trạng thái chưa công bố.
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: ParentMenuBody(
              state: NutritionState(
                status: LoadStatus.success,
                menus: [WeeklyMenu(id: 'm-draft', status: 'draft')],
                selectedMenuId: 'm-draft',
              ),
            ),
          ),
          role: RoleTheme.parent,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thực đơn tuần chưa được công bố'), findsOneWidget);
      expect(find.text('Nhà trường đang hoàn thiện và duyệt thực đơn cho tuần này.'), findsOneWidget);

      // 2. Tuần đã công bố + dị ứng thực tế của bé + 1 ngày không có món + thanh chọn ngày.
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: ParentMenuBody(
              state: NutritionState(
                status: LoadStatus.success,
                studentId: 's1',
                childAllergies: [StudentAllergyItem(allergen: 'Tôm', severity: 'severe')],
                selectedMenuId: 'm-pub',
                menus: [
                  WeeklyMenu(
                    id: 'm-pub',
                    status: 'published',
                    className: 'Mầm 1',
                    weekNumber: 48,
                    days: [
                      DayMenu(
                        dayOfWeek: 'monday',
                        breakfast: MealEntry(dishes: ['Cháo tôm tươi']),
                      ),
                      DayMenu(dayOfWeek: 'tuesday'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          role: RoleTheme.parent,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cả tuần'), findsOneWidget);
      expect(find.text('Tuần 48 · Mầm 1'), findsOneWidget);
      expect(find.text('Lưu ý dị ứng của bé: Tôm'), findsWidgets);
      expect(find.textContaining('Cháo tôm tươi — Lưu ý dị ứng của bé: Tôm'), findsOneWidget);
      expect(find.text('Ngày này không có món ăn trong thực đơn.'), findsOneWidget);

      // 3. C-04: Chỉ có thực đơn tuần cũ (không bao phủ todayKey) -> hiện rõ banner cảnh báo tuần này chưa công bố + khoảng ngày.
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: ParentMenuBody(
              state: NutritionState(
                status: LoadStatus.success,
                studentId: 's1',
                selectedMenuId: 'm-old-week',
                lastUpdated: DateTime.utc(2026, 12, 5, 2),
                menus: [
                  WeeklyMenu(
                    id: 'm-old-week',
                    status: 'published',
                    className: 'Mầm 1',
                    weekNumber: 46,
                    startDate: DateTime.utc(2026, 11, 9),
                    endDate: DateTime.utc(2026, 11, 15),
                    days: const [
                      DayMenu(
                        dayOfWeek: 'monday',
                        breakfast: MealEntry(dishes: ['Phở gà']),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          role: RoleTheme.parent,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thực đơn tuần chưa được công bố'), findsOneWidget);
      expect(find.text('Tuần 46 · Mầm 1'), findsOneWidget);
    },
  );

  testWidgets('C-03: ClassDayMealDetailSheet mở date picker cho ngày tương lai trong tuần không crash AssertionError', (
    tester,
  ) async {
    final nutritionBloc = _MockNutritionBloc();
    final futureDate = DateTime.now().add(const Duration(days: 5));
    when(() => nutritionBloc.state).thenReturn(
      const NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        menus: [WeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Lớp Mầm 1', weekNumber: 49)],
        selectedMenuId: 'm1',
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<NutritionBloc>.value(
          value: nutritionBloc,
          child: Builder(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showClassDayMealDetailSheet(ctx, initialDate: futureDate),
                child: const Text('OPEN_FUTURE_DAY'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN_FUTURE_DAY'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('MealServingCard hiển thị trạng thái chờ bếp khi chưa giao suất', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Scaffold(
          body: MealServingCard(servingStatus: LoadStatus.empty, todayKey: _todayKey),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bếp chưa giao suất ăn cho lớp hôm nay.'), findsOneWidget);
    expect(find.text('Xác nhận nhận suất'), findsNothing);
  });

  testWidgets('MealServingCard không cho xác nhận khi bản ghi không phải ngày hôm nay', (tester) async {
    final yesterdayRecord = MealServingRecord(
      id: 'ms-old',
      dateKey: '2026-11-29',
      classroomId: 'c1',
      plannedAtCook: 20,
      cookedCount: 20,
      deliveredCount: 20,
      deliveredAt: DateTime.utc(2026, 11, 29, 3, 30),
    );
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: MealServingCard(servingStatus: LoadStatus.success, record: yesterdayRecord, todayKey: _todayKey),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chỉ xác nhận nhận suất cho ngày hôm nay.'), findsOneWidget);
    expect(find.text('Xác nhận nhận suất'), findsNothing);
  });

  testWidgets('MealServingCard sheet qua bước Xem lại, hiện AppUnknownWriteState khi timeout và tự đóng khi xong', (
    tester,
  ) async {
    final nutritionBloc = _MockNutritionBloc();
    final stateController = StreamController<NutritionState>.broadcast();
    addTearDown(stateController.close);

    final baseState = NutritionState(
      status: LoadStatus.success,
      classroomId: 'c1',
      isTeacher: true,
      servingStatus: LoadStatus.success,
      mealServing: _readyRecord,
      servingDateKey: _todayKey,
    );
    whenListen(nutritionBloc, stateController.stream, initialState: baseState);

    await tester.pumpWidget(
      _wrap(
        BlocProvider<NutritionBloc>.value(
          value: nutritionBloc,
          child: Scaffold(
            body: MealServingCard(
              servingStatus: LoadStatus.success,
              record: _readyRecord,
              todayKey: _todayKey,
              className: 'Lớp Mầm 1',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bếp đã giao: 20 suất'), findsOneWidget);
    await tester.tap(find.text('Xác nhận nhận suất'));
    await tester.pumpAndSettle();

    // Đổi số suất sang 18 nhưng để trống ghi chú → báo lỗi cục bộ, không sang bước Xem lại.
    await tester.enterText(find.byType(TextField).first, '18');
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();
    expect(find.text('Nêu lý do nếu số suất nhận khác số bếp giao.'), findsOneWidget);
    verifyNever(() => nutritionBloc.add(any(that: isA<NutritionMealReceiptSubmitted>())));

    // Nhập ghi chú và bấm Xác nhận → chuyển sang bước Xem lại trước khi gửi.
    await tester.enterText(find.byType(TextField).last, 'Thiếu 2 suất');
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();
    expect(find.text('Xem lại xác nhận nhận suất ăn'), findsOneWidget);
    expect(find.textContaining('Lớp: Lớp Mầm 1'), findsOneWidget);
    verifyNever(() => nutritionBloc.add(any(that: isA<NutritionMealReceiptSubmitted>())));

    // Bấm "Xác nhận gửi" → dispatch event PUT .../received.
    await tester.tap(find.text('Xác nhận gửi'));
    await tester.pumpAndSettle();
    verify(() => nutritionBloc.add(const NutritionMealReceiptSubmitted(count: 18, note: 'Thiếu 2 suất'))).called(1);

    // Timeout thao tác ghi → hiển thị AppUnknownWriteState chống gửi trùng.
    stateController.add(
      baseState.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const TimeoutFailure(isMutation: true)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppUnknownWriteState), findsOneWidget);

    // Lỗi rớt mạng khi ghi (NetworkFailure) cũng phải hiển thị AppUnknownWriteState!
    stateController.add(baseState.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const NetworkFailure()));
    await tester.pumpAndSettle();
    expect(find.byType(AppUnknownWriteState), findsOneWidget);

    // Server trả lỗi 409 → sheet VẪN MỞ và hiển thị lỗi server.
    stateController.add(
      baseState.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: const ConflictFailure(message: 'Ngày bếp đã chốt'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ngày bếp đã chốt'), findsOneWidget);
    expect(find.text('Xem lại xác nhận nhận suất ăn'), findsOneWidget);

    // Server trả thành công → sheet TỰ ĐÓNG.
    stateController.add(baseState.copyWith(submitStatus: SubmitStatus.success, mealServing: _confirmedRecord));
    await tester.pumpAndSettle();
    expect(find.text('Xem lại xác nhận nhận suất ăn'), findsNothing);
  });

  testWidgets(
    'P-08 & PT-02: ParentMenuBody chặn báo an toàn giả khi dị ứng lỗi, mặc định thứ hôm nay và phản ứng khi đổi classroomId',
    (tester) async {
      // 1. Khi childAllergiesStatus == failure: hiện cảnh báo không cho đóng, TUYỆT ĐỐI KHÔNG hiện "chưa ghi nhận dị ứng".
      final wednesdayUtc = DateTime.utc(2026, 12, 2, 2); // Thứ Tư 02/12/2026 theo giờ trường
      final currentWeekMenu = WeeklyMenu(
        id: 'm-cur',
        classroomId: 'c1',
        className: 'Lớp Mầm 1',
        weekNumber: 49,
        status: 'published',
        startDate: DateTime.utc(2026, 11, 30),
        endDate: DateTime.utc(2026, 12, 6),
        days: const [
          DayMenu(
            dayOfWeek: 'monday',
            breakfast: MealEntry(dishes: ['Phở bò thứ Hai']),
          ),
          DayMenu(
            dayOfWeek: 'wednesday',
            breakfast: MealEntry(dishes: ['Cháo cá hồi thứ Tư']),
          ),
        ],
      );

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: ParentMenuBody(
              state: NutritionState(
                status: LoadStatus.success,
                studentId: 's1',
                classroomId: 'c1',
                childAllergiesStatus: LoadStatus.failure,
                childAllergiesFailure: const NetworkFailure(),
                lastUpdated: wednesdayUtc,
                menus: [currentWeekMenu],
                selectedMenuId: 'm-cur',
              ),
            ),
          ),
          role: RoleTheme.parent,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa xác minh được hồ sơ dị ứng của bé'), findsOneWidget);
      expect(find.text('Hồ sơ hiện tại chưa ghi nhận dị ứng thực phẩm cho bé.'), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      // Mặc định lọc đúng Thứ Tư hôm nay (ẩn món Thứ Hai cho tới khi bấm Cả tuần).
      expect(find.textContaining('Cháo cá hồi thứ Tư'), findsOneWidget);
      expect(find.textContaining('Phở bò thứ Hai'), findsNothing);

      // 2. Chỉ khi childAllergiesStatus == success && empty mới hiện "Hồ sơ hiện tại chưa ghi nhận dị ứng thực phẩm cho bé."
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: ParentMenuBody(
              state: NutritionState(
                status: LoadStatus.success,
                studentId: 's1',
                classroomId: 'c1',
                childAllergiesStatus: LoadStatus.success,
                lastUpdated: wednesdayUtc,
                menus: [currentWeekMenu],
                selectedMenuId: 'm-cur',
              ),
            ),
          ),
          role: RoleTheme.parent,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hồ sơ hiện tại chưa ghi nhận dị ứng thực phẩm cho bé.'), findsOneWidget);
    },
  );

  testWidgets('PT-02: NutritionMenuView bọc ChildScope (phản ứng đổi classroomId) và ClassScope', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final nutritionBloc = _MockNutritionBloc();
    final childController = StreamController<ChildSelectorState>.broadcast();
    addTearDown(childController.close);

    const loadingState = ChildSelectorState(status: LoadStatus.loading);
    whenListen(childBloc, childController.stream, initialState: loadingState);
    when(() => nutritionBloc.state).thenReturn(const NutritionState(status: LoadStatus.success));

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<NutritionBloc>.value(value: nutritionBloc),
          ],
          child: const NutritionMenuView(isTeacher: false),
        ),
        role: RoleTheme.parent,
      ),
    );
    await tester.pump();
    expect(find.byType(AppSkeleton), findsOneWidget);

    const c1State = ChildSelectorState(
      status: LoadStatus.success,
      children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Mầm 1')],
      selectedId: 's1',
    );
    childController.add(c1State);
    await tester.pumpAndSettle();
    verify(() => nutritionBloc.add(const NutritionRequested(classroomId: 'c1', studentId: 's1', isTeacher: false)))
        .called(1);

    // Bé chuyển lớp (classroomId c1 -> c2, giữ nguyên id s1) -> ChildScope vẫn phát lại NutritionRequested(classroomId: 'c2')!
    const c2State = ChildSelectorState(
      status: LoadStatus.success,
      children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c2', className: 'Mầm 2')],
      selectedId: 's1',
    );
    childController.add(c2State);
    await tester.pumpAndSettle();
    verify(() => nutritionBloc.add(const NutritionRequested(classroomId: 'c2', studentId: 's1', isTeacher: false)))
        .called(1);
  });

  testWidgets('T-10: MealServingCard & ClassDayMealDetailSheet hiện "—" khi null và bảo toàn lỗi số liệu/dị ứng', (
    tester,
  ) async {
    final nutritionBloc = _MockNutritionBloc();
    const nullCountsServing = MealServingRecord(
      id: 'ms-null',
      dateKey: _todayKey,
      classroomId: 'c1',
      plannedAtCook: null,
      cookedCount: null,
    );
    when(() => nutritionBloc.state).thenReturn(
      const NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        servingStatus: LoadStatus.success,
        mealServing: nullCountsServing,
        servingDateKey: _todayKey,
        dailySummaryFailure: ServerFailure(message: 'Lỗi tải bảng suất ngày'),
        dietaryAlertsFailure: NetworkFailure(),
        menus: [WeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Lớp Mầm 1', weekNumber: 49)],
        selectedMenuId: 'm1',
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<NutritionBloc>.value(
          value: nutritionBloc,
          child: Builder(
            builder: (ctx) => Scaffold(
              body: MealServingCard(
                servingStatus: LoadStatus.success,
                record: nullCountsServing,
                todayKey: _todayKey,
                onOpenDayDetail: () => showClassDayMealDetailSheet(ctx, initialDate: DateTime(2026, 11, 30)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Suất dự kiến theo sĩ số: —'), findsOneWidget);
    expect(find.text('Bếp đã nấu: — suất'), findsOneWidget);
    expect(find.text('Suất dự kiến theo sĩ số: 0'), findsNothing);
    expect(find.text('Bếp đã nấu: 0 suất'), findsNothing);

    await tester.tap(find.text('Chi tiết bữa ăn & suất lớp'));
    await tester.pumpAndSettle();

    expect(find.text('Không cập nhật được cảnh báo dị ứng'), findsOneWidget);
    expect(find.text('Chưa tải được số liệu suất ăn chi tiết của ngày này.'), findsOneWidget);
    expect(find.text('Suất dự kiến theo sĩ số: —'), findsNWidgets(2));
    expect(find.text('Bếp đã nấu: — suất'), findsNWidgets(2));
  });
}
