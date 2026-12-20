import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/staff_tasks/data/mappers/staff_tasks_mapper.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
import 'package:school_mobile/features/staff_tasks/presentation/pages/staff_tasks_page.dart';
import 'package:school_mobile/features/staff_tasks/presentation/widgets/staff_task_cards.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStaffTasksBloc extends MockBloc<StaffTasksEvent, StaffTasksState> implements StaffTasksBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const StaffTasksLoaded());
    registerFallbackValue(const StaffTasksRefreshed());
  });

  test('S08/CH09: StaffTasksMapper ánh xạ đầy đủ history[] và sourceType', () {
    final task = StaffTasksMapper.task({
      '_id': 't1',
      'title': 'Kiểm kê kho thực phẩm',
      'description': 'Đối chiếu phiếu nhập kho tuần 49',
      'department': 'chef',
      'sourceType': 'incident',
      'status': 'in_progress',
      'priority': 'high',
      'assignedByName': 'Cô Hiệu Trưởng',
      'assignedToName': 'Cô Bếp',
      'resultNote': 'Đang đối chiếu chứng từ',
      'dueDate': '2026-12-03T10:00:00.000Z',
      'createdAt': '2026-12-01T08:00:00.000Z',
      'isOverdue': true,
      'history': [
        {
          'action': 'created',
          'actorName': 'Cô Hiệu Trưởng',
          'actorRole': 'principal',
          'note': 'Giao khẩn cuối tuần',
          'at': '2026-12-01T08:00:00.000Z',
        },
        {
          'action': 'accepted',
          'actorName': 'Cô Bếp',
          'actorRole': 'chef',
          'note': 'Đã nhận việc',
          'at': '2026-12-01T09:00:00.000Z',
        },
      ],
    });

    expect(task.sourceType, 'incident');
    expect(task.assignedByName, 'Cô Hiệu Trưởng');
    expect(task.history, hasLength(2));
    expect(task.history.first.actionLabel, 'Tạo nhiệm vụ');
    expect(task.history.last.actorName, 'Cô Bếp');
  });

  testWidgets('Nhiệm vụ chỉ xuất hiện một lần cho giáo viên và vẫn có bảng tổng hợp khi quản lý', (tester) async {
    final bloc = _MockStaffTasksBloc();
    final today = SchoolTime.now();
    final tasks = [
      for (final status in PrincipalTaskStatus.filterableValues)
        PrincipalTask(
          id: status.name,
          title: 'Học liệu ${status.name}',
          description: 'Chuẩn bị giấy màu',
          department: 'teacher',
          assignedToName: 'Cô Lan',
          status: status,
          priority: PrincipalTaskPriority.normal,
          dueDate: today,
        ),
    ];
    when(() => bloc.state).thenReturn(StaffTasksState(status: LoadStatus.success, tasks: tasks));
    Future<void> openView({required bool executive}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(executive ? RoleTheme.neutral : RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<StaffTasksBloc>.value(
            value: bloc,
            child: StaffTasksView(
              key: ValueKey(executive),
              role: executive ? UserRole.principal : UserRole.teacher,
              isExecutive: executive,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openView(executive: false);
    expect(find.byType(StaffTasksChecklistCard), findsNothing);
    for (final task in tasks) {
      expect(find.text(task.title), findsOneWidget);
    }
    final todayFilter = find.text('Hôm nay (${tasks.length})');
    await tester.ensureVisible(todayFilter);
    await tester.pumpAndSettle();
    await tester.tap(todayFilter);
    await tester.pumpAndSettle();
    expect(find.byType(StaffTaskDetailCard), findsNWidgets(tasks.length));

    await openView(executive: true);
    final list = find.byType(StaffTasksChecklistCard);
    expect(list, findsOneWidget);
    final first = find.descendant(of: list, matching: find.text(tasks.first.title));
    await tester.ensureVisible(first);
    await tester.pumpAndSettle();
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text(tasks.first.title)), findsOneWidget);
  });

  testWidgets('Bộ lọc nhiệm vụ tiếng Anh cuộn được ở 320 × 568 với chữ 200%', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final bloc = _MockStaffTasksBloc();
    when(() => bloc.state).thenReturn(const StaffTasksState(status: LoadStatus.empty));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: false)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final last = find.text(PrincipalTaskStatus.filterableValues.last.label);
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
  });

  testWidgets('S08/CH09: StaffTasksView có bộ lọc Hôm nay/Quá hạn, hiện Người giao và chạm thẻ mở sheet lịch sử', (
    tester,
  ) async {
    final bloc = _MockStaffTasksBloc();
    final now = SchoolTime.now();
    final taskToday = PrincipalTask(
      id: 't1',
      title: 'Kiểm tra mẫu lưu thực phẩm',
      description: 'Lưu đầy đủ mẫu 24h theo quy định',
      department: 'chef',
      sourceType: 'incident',
      status: PrincipalTaskStatus.pendingAcceptance,
      priority: PrincipalTaskPriority.urgent,
      assignedByName: 'Hiệu trưởng Lan',
      assignedToName: 'Bếp trưởng Hùng',
      dueDate: now,
      createdAt: now.subtract(const Duration(hours: 2)),
      history: [
        PrincipalTaskHistoryItem(
          action: 'created',
          actorName: 'Hiệu trưởng Lan',
          actorRole: 'principal',
          note: 'Thực hiện trong sáng nay',
          at: now.subtract(const Duration(hours: 2)),
        ),
      ],
    );
    final taskOverdue = PrincipalTask(
      id: 't2',
      title: 'Gửi báo cáo vật tư',
      description: 'Chốt số lượng cuối tháng',
      department: 'chef',
      status: PrincipalTaskStatus.inProgress,
      priority: PrincipalTaskPriority.normal,
      assignedByName: 'Hiệu trưởng Lan',
      dueDate: now.subtract(const Duration(days: 2)),
      isOverdue: true,
    );

    when(() => bloc.state).thenReturn(StaffTasksState(status: LoadStatus.success, tasks: [taskToday, taskOverdue]));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: false)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Người giao: Hiệu trưởng Lan'), findsWidgets);

    // Lọc "Quá hạn" chỉ giữ lại task quá hạn.
    await tester.ensureVisible(find.text('Quá hạn (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quá hạn (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Gửi báo cáo vật tư'), findsWidgets);
    expect(find.text('Kiểm tra mẫu lưu thực phẩm'), findsNothing);

    // Quay lại "Tất cả" và chạm thẻ chi tiết để mở bottom sheet lịch sử.
    await tester.ensureVisible(find.text('Tất cả (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tất cả (2)'));
    await tester.pumpAndSettle();
    final mainScrollable = find
        .descendant(of: find.byType(SingleChildScrollView), matching: find.byType(Scrollable))
        .at(1);
    await tester.scrollUntilVisible(find.text('Lưu đầy đủ mẫu 24h theo quy định'), 200, scrollable: mainScrollable);
    await tester.ensureVisible(find.text('Lưu đầy đủ mẫu 24h theo quy định'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu đầy đủ mẫu 24h theo quy định'));
    await tester.pumpAndSettle();

    expect(find.text('Lịch sử cập nhật'), findsOneWidget);
    expect(find.text('Thực hiện trong sáng nay'), findsOneWidget);
    expect(find.text('Hiệu trưởng Lan'), findsWidgets);
  });

  testWidgets('STT 85: StaffTasksView có chip lọc mức ưu tiên và lối tắt mở /teacher/internal-notices', (tester) async {
    final bloc = _MockStaffTasksBloc();
    when(() => bloc.state).thenReturn(const StaffTasksState(status: LoadStatus.empty));

    final router = GoRouter(
      initialLocation: '/teacher/tasks',
      routes: [
        GoRoute(
          path: '/teacher/tasks',
          builder: (_, _) =>
              BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: false)),
        ),
        GoRoute(
          path: '/teacher/internal-notices',
          builder: (_, _) => const Scaffold(body: Text('NOTICES_PAGE')),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mọi mức ưu tiên'), findsOneWidget);
    await tester.ensureVisible(find.text('Khẩn cấp'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khẩn cấp'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const StaffTasksLoaded(priorityFilter: 'urgent'))).called(1);

    await tester.ensureVisible(find.text('Thông báo nội bộ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thông báo nội bộ'));
    await tester.pumpAndSettle();
    expect(find.text('NOTICES_PAGE'), findsOneWidget);
  });

  testWidgets(
    'DATA-03 & STATE-04: chip lọc trạng thái vẫn hiện khi danh sách rỗng và task unknown không có nút Tiếp nhận',
    (tester) async {
      final bloc = _MockStaffTasksBloc();
      when(() => bloc.state)
          .thenReturn(const StaffTasksState(status: LoadStatus.empty, statusFilter: PrincipalTaskStatus.completed));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: false)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mọi trạng thái'), findsOneWidget);
      expect(find.text(PrincipalTaskStatus.completed.label), findsOneWidget);

      final blocUnknown = _MockStaffTasksBloc();
      when(() => blocUnknown.state).thenReturn(
        const StaffTasksState(
          status: LoadStatus.success,
          tasks: [
            PrincipalTask(
              id: 't-unk',
              title: 'Nhiệm vụ trạng thái lạ',
              description: 'Mô tả',
              department: 'chef',
              status: PrincipalTaskStatus.unknown,
              priority: PrincipalTaskPriority.normal,
            ),
          ],
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('unknown-task-app'),
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<StaffTasksBloc>.value(value: blocUnknown, child: const StaffTasksView(isExecutive: false)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhiệm vụ trạng thái lạ'), findsWidgets);
      expect(find.text('Tiếp nhận'), findsNothing);
    },
  );

  testWidgets('C-02: StaffTasksView hiển thị AppUnknownWriteState khi TimeoutFailure/NetworkFailure và tải lại', (
    tester,
  ) async {
    final bloc = _MockStaffTasksBloc();
    when(() => bloc.state).thenReturn(
      const StaffTasksState(
        status: LoadStatus.success,
        tasks: [
          PrincipalTask(
            id: 't1',
            title: 'Báo cáo tuần',
            description: 'Tổng kết',
            department: 'teacher',
            status: PrincipalTaskStatus.inProgress,
            priority: PrincipalTaskPriority.normal,
          ),
        ],
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: false)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const StaffTasksRefreshed())).called(1);
  });

  testWidgets('FR-011: StaffTaskDetailCard ẩn dòng Bộ phận rỗng khi nhiệm vụ không gắn bộ phận', (tester) async {
    final bloc = _MockStaffTasksBloc();
    when(() => bloc.state).thenReturn(
      const StaffTasksState(
        status: LoadStatus.success,
        tasks: [
          PrincipalTask(
            id: 't-no-dept',
            title: 'Chuẩn bị góc đọc sách',
            description: 'Sắp xếp kệ truyện tranh lớp Mầm 1',
            department: '',
            status: PrincipalTaskStatus.inProgress,
            priority: PrincipalTaskPriority.normal,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: false)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chuẩn bị góc đọc sách'), findsOneWidget);
    expect(find.textContaining('Bộ phận:'), findsNothing);
  });
}
