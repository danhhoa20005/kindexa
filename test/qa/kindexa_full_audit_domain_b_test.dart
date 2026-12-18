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
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/features/accounting_ops/data/repositories/accounting_ops_repository_impl.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_debts_schedules_tab.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_invoices_tab.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_delivery_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_incident_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_visitor_sheet.dart';
import 'package:school_mobile/features/hr_ops/data/repositories/hr_ops_repository_impl.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_ops_repository.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/pages/hr_payroll_comms_page.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_device_mappings_sheet.dart';
import 'package:school_mobile/features/principal_ops/data/repositories/principal_modules_remote_source.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_operations_page.dart';
import 'package:school_mobile/features/staff_tasks/data/repositories/staff_tasks_repository_impl.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/domain/repositories/staff_tasks_repository.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
import 'package:school_mobile/features/staff_tasks/presentation/pages/staff_tasks_page.dart';
import 'package:school_mobile/features/staff_timekeeping/data/repositories/staff_timekeeping_repository_impl.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/students/data/repositories/student_repository_impl.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockGuardOpsRepository extends Mock implements GuardOpsRepository {}

class _MockStaffTasksRepository extends Mock implements StaffTasksRepository {}

class _MockHrOpsRepository extends Mock implements HrOpsRepository {}

class _MockPrincipalOpsRepository extends Mock implements PrincipalOpsRepository {}

class _MockStaffTimekeepingRepository extends Mock implements StaffTimekeepingRepository {}

class _MockDailyCareRepository extends Mock implements DailyCareRepository {}

class _MockChatRepository extends Mock implements ChatRepository {}

class _MockGuardSafetyBloc extends MockBloc<GuardSafetyEvent, GuardSafetyState> implements GuardSafetyBloc {}

class _MockGuardLogsBloc extends MockBloc<GuardLogsEvent, GuardLogsState> implements GuardLogsBloc {}

class _MockStaffTasksBloc extends MockBloc<StaffTasksEvent, StaffTasksState> implements StaffTasksBloc {}

class _MockHrAttendanceBloc extends MockBloc<HrAttendanceEvent, HrAttendanceState> implements HrAttendanceBloc {}

class _MockHrPayrollCommsBloc extends MockBloc<HrPayrollCommsEvent, HrPayrollCommsState>
    implements HrPayrollCommsBloc {}

class _MockPrincipalOperationsBloc extends MockBloc<PrincipalOperationsEvent, PrincipalOperationsState>
    implements PrincipalOperationsBloc {}

Widget _wrapTestApp(Widget child, {Key? key, double textScale = 1.0}) {
  return MaterialApp(
    key: key,
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, navigator) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: navigator ?? const SizedBox.shrink(),
    ),
    home: child,
  );
}

AccountantInvoice _makeInvoice({
  required String id,
  required String studentName,
  required String status,
  required DateTime dueDate,
  int remaining = 1500000,
}) {
  return AccountantInvoice(
    id: id,
    studentId: 'st-$id',
    studentName: studentName,
    classroomId: 'c1',
    className: 'Lá 1',
    period: '12-2026',
    tuitionBase: 1500000,
    mealFee: 500000,
    busFee: 0,
    extraFee: 0,
    discount: 0,
    totalAmount: 2000000,
    paidAmount: 2000000 - remaining,
    remainingAmount: remaining,
    status: status,
    dueDate: dueDate,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const CreateGuardIncidentParams(category: 'other', severity: 'normal', location: 'Gate', description: 'Desc'),
    );
    registerFallbackValue(GuardIncidentUpdateStatus.inProgress);
    registerFallbackValue(const CreateGuardHandoverParams(shiftName: GuardShiftName.morning, receiverId: 'r1'));
    registerFallbackValue(
      const ActivateGuardEmergencyParams(
        level: GuardEmergencyLevel.security,
        title: 'Emergency',
        instructions: 'Stay put',
      ),
    );
    registerFallbackValue(const CreateGuardVisitorParams(fullName: 'Visitor', purpose: 'Meeting', hostName: 'Host'));
    registerFallbackValue(
      const CreateGuardDeliveryParams(
        supplierName: 'Supplier',
        driverName: 'Driver',
        itemsDescription: 'Milk',
        recipientName: 'Chef',
      ),
    );
    registerFallbackValue(
      const DailyReconciliationInput(
        workDate: '2026-12-15',
        actual: CashMethodTotals.empty,
        evidenceReference: 'BB-01',
      ),
    );
    registerFallbackValue(
      const CorrectionRequestInput(
        workDate: '2026-12-15',
        adjustmentType: 'MISSING_CHECK_OUT',
        requestedTime: '17:00',
        reason: 'Quên quét',
      ),
    );
    registerFallbackValue(const CareReportDraft(classroomId: 'c1', dateKey: '2026-12-15', content: CareContent()));
    registerFallbackValue(const CareContent());
    registerFallbackValue(PrincipalTaskPriority.normal);
    registerFallbackValue(PrincipalTaskStatus.completed);
  });

  group('1. H6 — guard_ops unknown-write locks & partial-refresh safety', () {
    test('GuardSafetyBloc locks all writes on MalformedResponseFailure & survives partial refresh failure', () async {
      final repo = _MockGuardOpsRepository();
      when(() => repo.getEmergencyMode(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(null));
      when(() => repo.getReceivers(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.createIncident(any()))
          .thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Truncated JSON')));

      final bloc = GuardSafetyBloc(repo, clock: () => DateTime.utc(2026, 12, 15, 3));
      bloc.add(
        const GuardIncidentCreated(
          CreateGuardIncidentParams(
            category: 'other',
            severity: 'normal',
            location: 'Main gate',
            description: 'Fence check',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.unknownOutcome, isTrue);

      bloc
        ..add(
          const GuardIncidentCreated(
            CreateGuardIncidentParams(
              category: 'other',
              severity: 'normal',
              location: 'Main gate',
              description: 'Retry',
            ),
          ),
        )
        ..add(
          const GuardIncidentStatusUpdated(
            incidentId: 'inc-1',
            currentStatus: 'open',
            nextStatus: GuardIncidentUpdateStatus.inProgress,
          ),
        )
        ..add(
          const GuardHandoverCreated(CreateGuardHandoverParams(shiftName: GuardShiftName.morning, receiverId: 'r1')),
        )
        ..add(const GuardHandoverAccepted(handoverId: 'ho-1'))
        ..add(
          const GuardEmergencyActivated(
            ActivateGuardEmergencyParams(level: GuardEmergencyLevel.fire, title: 'Fire', instructions: 'Evacuate'),
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verify(() => repo.createIncident(any())).called(1);
      verifyNever(
        () => repo.updateIncidentStatus(
          incidentId: any(named: 'incidentId'),
          status: any(named: 'status'),
          resolutionNote: any(named: 'resolutionNote'),
        ),
      );
      verifyNever(() => repo.createHandover(any()));
      verifyNever(
        () => repo.acceptHandover(
          handoverId: any(named: 'handoverId'),
          acceptanceNote: any(named: 'acceptanceNote'),
        ),
      );
      verifyNever(() => repo.activateEmergencyMode(any()));

      when(() => repo.getIncidents(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => repo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      bloc.add(const GuardSafetyRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.unknownOutcome, isTrue);

      when(() => repo.getIncidents(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      bloc.add(const GuardSafetyRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.unknownOutcome, isFalse);

      await bloc.close();
    });

    test(
      'GuardLogsBloc tracks unknownOutcome, blocks mutations, and clears only when all target lists succeed',
      () async {
        final repo = _MockGuardOpsRepository();
        when(() => repo.createVisitor(any()))
            .thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Bad JSON')));
        when(() => repo.getExpectedOrders(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));

        final bloc = GuardLogsBloc(repo, clock: () => DateTime.utc(2026, 12, 15, 3));
        bloc.add(
          const GuardVisitorCreated(
            CreateGuardVisitorParams(fullName: 'Guest A', purpose: 'Visit', hostName: 'Principal'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.unknownOutcome, isTrue);

        bloc
          ..add(
            const GuardVisitorCreated(
              CreateGuardVisitorParams(fullName: 'Guest B', purpose: 'Visit', hostName: 'Principal'),
            ),
          )
          ..add(const GuardVisitorCheckedOut('v-1'))
          ..add(
            const GuardDeliveryCreated(
              CreateGuardDeliveryParams(
                supplierName: 'Fresh Milk',
                driverName: 'Driver 1',
                itemsDescription: '10 boxes',
                recipientName: 'Chef',
              ),
            ),
          )
          ..add(const GuardDeliveryCheckedOut('d-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        verify(() => repo.createVisitor(any())).called(1);
        verifyNever(() => repo.checkoutVisitor(any()));
        verifyNever(() => repo.createDelivery(any()));
        verifyNever(() => repo.checkoutDelivery(any()));

        when(
          () => repo.getVisitors(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(
          () => repo.getDeliveries(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        bloc.add(const GuardLogsRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.unknownOutcome, isTrue);

        when(
          () => repo.getVisitors(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        bloc.add(const GuardLogsRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.unknownOutcome, isFalse);

        await bloc.close();
      },
    );

    testWidgets(
      'GuardIncidentSheet, GuardVisitorSheet & GuardDeliverySheet render AppUnknownWriteState & disable submit',
      (tester) async {
        final safetyBloc = _MockGuardSafetyBloc();
        when(() => safetyBloc.state).thenReturn(
          const GuardSafetyState(
            status: LoadStatus.success,
            dateKey: '2026-12-15',
            submitStatus: SubmitStatus.failure,
            submitFailure: TimeoutFailure(isMutation: true),
            unknownOutcome: true,
          ),
        );

        final logsBloc = _MockGuardLogsBloc();
        when(() => logsBloc.state).thenReturn(
          const GuardLogsState(
            status: LoadStatus.success,
            dateKey: '2026-12-15',
            submitStatus: SubmitStatus.failure,
            submitFailure: NetworkFailure(),
            unknownOutcome: true,
          ),
        );

        Future<BuildContext> mountHost(Key key) async {
          late BuildContext ctx;
          await tester.pumpWidget(
            _wrapTestApp(
              key: key,
              Scaffold(
                body: Builder(
                  builder: (c) {
                    ctx = c;
                    return const SizedBox.expand();
                  },
                ),
              ),
            ),
          );
          await tester.pump();
          return ctx;
        }

        final ctx1 = await mountHost(const ValueKey('host-1'));
        unawaited(showGuardCreateIncidentSheet(ctx1, bloc: safetyBloc));
        await tester.pumpAndSettle();
        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        final incSubmit = tester
            .widgetList<AppButton>(find.byType(AppButton))
            .where((b) => b.icon == Icons.report_problem_outlined)
            .single;
        expect(incSubmit.onPressed, isNull);

        final ctx2 = await mountHost(const ValueKey('host-2'));
        unawaited(showGuardCreateVisitorSheet(ctx2, bloc: logsBloc));
        await tester.pumpAndSettle();
        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        final visSubmit = tester
            .widgetList<AppButton>(find.byType(AppButton))
            .where((b) => b.icon == Icons.person_add_alt_1_rounded)
            .single;
        expect(visSubmit.onPressed, isNull);

        final ctx3 = await mountHost(const ValueKey('host-3'));
        unawaited(showGuardCreateDeliverySheet(ctx3, bloc: logsBloc, expectedOrders: const []));
        await tester.pumpAndSettle();
        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        final delSubmit = tester
            .widgetList<AppButton>(find.byType(AppButton))
            .where((b) => b.icon == Icons.local_shipping_rounded)
            .single;
        expect(delSubmit.onPressed, isNull);
      },
    );
  });

  group('2. H3 + M10 + UI-2.3 — staff_tasks', () {
    test(
      'StaffTasksBloc preserves unknown-write offline, blocks mutations, and clears stale staffOptions on dept error',
      () async {
        final repo = _MockStaffTasksRepository();
        when(
          () => repo.createTask(
            title: any(named: 'title'),
            department: any(named: 'department'),
            description: any(named: 'description'),
            assignedTo: any(named: 'assignedTo'),
            dueDate: any(named: 'dueDate'),
            priority: any(named: 'priority'),
          ),
        ).thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

        final bloc = StaffTasksBloc(repo)..add(const StaffTaskCreated(title: 'Audit kitchen', department: 'chef'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.hasUnknownWrite, isTrue);

        bloc
          ..add(const StaffTaskCreated(title: 'Duplicate', department: 'chef'))
          ..add(const StaffTaskStatusUpdated(taskId: 't1', status: PrincipalTaskStatus.completed));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verify(
          () => repo.createTask(
            title: any(named: 'title'),
            department: any(named: 'department'),
            description: any(named: 'description'),
            assignedTo: any(named: 'assignedTo'),
            dueDate: any(named: 'dueDate'),
            priority: any(named: 'priority'),
          ),
        ).called(1);
        verifyNever(
          () => repo.updateTaskStatus(
            taskId: any(named: 'taskId'),
            status: any(named: 'status'),
            note: any(named: 'note'),
            resultNote: any(named: 'resultNote'),
          ),
        );

        when(
          () => repo.listTasks(
            department: any(named: 'department'),
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        bloc.add(const StaffTasksRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.hasUnknownWrite, isTrue);

        when(
          () => repo.listTasks(
            department: any(named: 'department'),
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        bloc.add(const StaffTasksRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.hasUnknownWrite, isFalse);

        when(
          () => repo.listDepartmentStaff(
            department: 'teacher',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([DepartmentStaffOption(id: 'u-t1', name: 'Teacher Lan', role: 'teacher')]),
        );
        when(
          () => repo.listDepartmentStaff(
            department: 'chef',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

        bloc.add(const StaffTasksDepartmentStaffLoaded(department: 'teacher'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.staffOptions.single.id, 'u-t1');

        bloc.add(const StaffTasksDepartmentStaffLoaded(department: 'chef'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.staffOptions, isEmpty);
        expect(bloc.state.staffFailure, isA<NetworkFailure>());

        await bloc.close();
      },
    );

    test('StaffTasksRepositoryImpl.listTasks drains multiple pages up to maxPages and deduplicates by id', () async {
      final api = _MockApiClient();
      final repo = StaffTasksRepositoryImpl(api);

      when(
        () => api.get(
          ApiEndpoints.principalTasks,
          query: {'limit': 50, 'department': 'teacher'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            for (var i = 1; i <= 50; i++)
              {'_id': 'task-$i', 'title': 'Task $i', 'department': 'teacher', 'status': 'assigned'},
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 52, 'totalPages': 2},
        },
      );
      when(
        () => api.get(
          ApiEndpoints.principalTasks,
          query: {'limit': 50, 'page': 2, 'department': 'teacher'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'task-50', 'title': 'Duplicate 50', 'department': 'teacher', 'status': 'assigned'},
            {'_id': 'task-51', 'title': 'Task 51', 'department': 'teacher', 'status': 'assigned'},
            {'_id': 'task-52', 'title': 'Task 52', 'department': 'teacher', 'status': 'assigned'},
          ],
          'pagination': {'page': 2, 'limit': 50, 'total': 52, 'totalPages': 2},
        },
      );

      final res = await repo.listTasks(department: 'teacher');
      expect(res.valueOrNull?.length, 52);
      expect(res.valueOrNull?.last.id, 'task-52');
    });

    testWidgets('StaffTasksView khóa nút tạo khi kết quả gửi chưa xác định', (tester) async {
      final bloc = _MockStaffTasksBloc();
      when(() => bloc.state).thenReturn(
        const StaffTasksState(
          status: LoadStatus.empty,
          submitStatus: SubmitStatus.failure,
          submitFailure: MalformedResponseFailure(),
        ),
      );
      await tester.pumpWidget(
        _wrapTestApp(BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: true))),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FloatingActionButton>(find.byType(FloatingActionButton)).onPressed, isNull);
      expect(find.byType(AppTextField), findsNothing);
    });

    testWidgets('CreateTaskSheet disables submit on MalformedResponseFailure & StaffTasksView adapts FAB at 320dp', (
      tester,
    ) async {
      final bloc = _MockStaffTasksBloc();
      final states = StreamController<StaffTasksState>.broadcast();
      addTearDown(states.close);
      whenListen(bloc, states.stream, initialState: const StaffTasksState(status: LoadStatus.empty));

      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapTestApp(BlocProvider<StaffTasksBloc>.value(value: bloc, child: const StaffTasksView(isExecutive: true))),
      );
      await tester.pumpAndSettle();

      final fab = tester.widget<FloatingActionButton>(find.byType(FloatingActionButton));
      expect(fab.isExtended, isFalse);
      expect(fab.tooltip, isNotNull);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(AppTextField).first, 'Task title');
      await tester.pump();
      expect(tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton)).onPressed, isNotNull);
      states.add(
        const StaffTasksState(
          status: LoadStatus.empty,
          submitStatus: SubmitStatus.failure,
          submitFailure: MalformedResponseFailure(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsAtLeastNWidgets(1));
      final morphBtn = tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton));
      expect(morphBtn.onPressed, isNull);
    });
  });

  group('3. M9 + M10 — hr_ops', () {
    test(
      'HrAttendanceBloc clears deviceMappings on device switch & HrPayrollCommsBloc emits failure on empty month error',
      () async {
        final repo = _MockHrOpsRepository();
        when(() => repo.getDevicePersonMappings('dev-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            DevicePersonMapping(
              id: 'm1',
              deviceId: 'dev-1',
              externalPersonId: '100',
              subjectType: 'EMPLOYEE',
              subjectId: 'e1',
              displayName: 'Staff A',
            ),
          ]),
        );
        when(() => repo.getDevicePersonMappings('dev-2', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));

        final attBloc = HrAttendanceBloc(repo, initialDate: DateTime(2026, 12, 15))
          ..add(const HrDeviceMappingsRequested('dev-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(attBloc.state.deviceMappings.length, 1);

        attBloc.add(const HrDeviceMappingsRequested('dev-2'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(attBloc.state.selectedDeviceId, 'dev-2');
        expect(attBloc.state.deviceMappings, isEmpty);
        expect(attBloc.state.mappingsStatus, LoadStatus.failure);
        expect(attBloc.state.mappingsFailure, isA<NetworkFailure>());
        await attBloc.close();

        when(() => repo.getPayroll(month: 1, year: 2027, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        final payBloc = HrPayrollCommsBloc(repo, initialMonth: const HrPayrollMonth(year: 2026, month: 12))
          ..add(const HrPayrollMonthChanged(HrPayrollMonth(year: 2027, month: 1)));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(payBloc.state.status, LoadStatus.failure);
        expect(payBloc.state.failure, isA<NetworkFailure>());
        await payBloc.close();
      },
    );

    testWidgets('HrDeviceMappingsSheet renders error/retry on failure & preserves text fields until success', (
      tester,
    ) async {
      final bloc = _MockHrAttendanceBloc();
      final stateCtrl = StreamController<HrAttendanceState>.broadcast();
      addTearDown(stateCtrl.close);
      final initialState = HrAttendanceState(
        date: DateTime(2026, 12, 15),
        selectedDeviceId: 'dev-2',
        mappingsStatus: LoadStatus.failure,
        mappingsFailure: const NetworkFailure(),
      );
      var currentState = initialState;
      whenListen(bloc, stateCtrl.stream, initialState: initialState);
      when(() => bloc.state).thenAnswer((_) => currentState);

      const device = BiometricDevice(
        id: 'dev-2',
        deviceCode: 'DEV-02',
        name: 'Gate 2',
        campus: 'Main',
        location: 'Lobby',
        status: 'online',
        enabled: true,
        currentStoredUsers: 0,
        maxUserCapacity: 100,
        currentStoredFaces: 0,
        unmappedCount: 0,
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
      unawaited(showHrDeviceMappingsSheet(hostCtx, bloc: bloc, device: device, candidates: const []));
      await tester.pumpAndSettle();

      expect(find.byType(AppErrorState), findsOneWidget);

      final fields = find.byType(AppTextField);
      await tester.enterText(fields.at(0), '202');
      await tester.enterText(fields.at(1), 'emp-2');
      await tester.enterText(fields.at(2), 'Keep this note on error');
      final saveBtn = find.byIcon(Icons.add_link_rounded);
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pump();

      currentState = currentState.copyWith(
        submitStatus: SubmitStatus.failure,
        actionFailure: const ServerFailure(message: 'Save failed'),
      );
      stateCtrl.add(currentState);
      await tester.pump();

      expect(tester.widget<AppTextField>(fields.at(0)).controller?.text, '202');
      expect(tester.widget<AppTextField>(fields.at(2)).controller?.text, 'Keep this note on error');

      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pump();

      currentState = currentState.copyWith(submitStatus: SubmitStatus.success, clearActionFailure: true);
      stateCtrl.add(currentState);
      await tester.pump();

      expect(tester.widget<AppTextField>(fields.at(0)).controller?.text, isEmpty);
      expect(tester.widget<AppTextField>(fields.at(2)).controller?.text, isEmpty);
    });

    testWidgets('HrPayrollCommsView renders AppErrorState instead of Generate Draft Payroll when month load fails', (
      tester,
    ) async {
      final bloc = _MockHrPayrollCommsBloc();
      when(() => bloc.state).thenReturn(
        const HrPayrollCommsState(
          month: HrPayrollMonth(year: 2027, month: 1),
          status: LoadStatus.failure,
          failure: NetworkFailure(),
        ),
      );
      await tester.pumpWidget(
        _wrapTestApp(BlocProvider<HrPayrollCommsBloc>.value(value: bloc, child: const HrPayrollCommsView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.byIcon(Icons.calculate_outlined), findsNothing);
    });

    test('HrDirectoryRemote.getInternalAccounts & HrStaffingRemote.searchStudents drain pages #51+', () async {
      final api = _MockApiClient();
      final repo = HrOpsRepositoryImpl(api);

      when(
        () => api.get(
          ApiEndpoints.systemAccounts,
          query: {'limit': 50, 'search': null, 'role': null, 'status': 'active'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            for (var i = 1; i <= 50; i++)
              {
                '_id': 'acc-$i',
                'username': 'u$i',
                'role': 'teacher',
                'position': 'teacher',
                'profile': {'fullName': 'User $i'},
              },
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 51, 'totalPages': 2},
        },
      );
      when(
        () => api.get(
          ApiEndpoints.systemAccounts,
          query: {'limit': 50, 'page': 2, 'search': null, 'role': null, 'status': 'active'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'acc-50',
              'username': 'u50',
              'role': 'teacher',
              'position': 'teacher',
              'profile': {'fullName': 'User 50'},
            },
            {
              '_id': 'acc-51',
              'username': 'u51',
              'role': 'teacher',
              'position': 'teacher',
              'profile': {'fullName': 'User 51'},
            },
          ],
          'pagination': {'page': 2, 'limit': 50, 'total': 51, 'totalPages': 2},
        },
      );

      final accounts = await repo.getInternalAccounts(status: 'active');
      expect(accounts.valueOrNull?.length, 51);

      when(
        () => api.get(
          ApiEndpoints.students,
          query: {'search': null, 'classroomId': 'c1', 'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            for (var i = 1; i <= 50; i++) {'_id': 'st-$i', 'studentCode': 'HS$i', 'fullName': 'Student $i'},
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 51, 'totalPages': 2},
        },
      );
      when(
        () => api.get(
          ApiEndpoints.students,
          query: {'search': null, 'classroomId': 'c1', 'limit': 50, 'page': 2},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'st-51', 'studentCode': 'HS51', 'fullName': 'Student 51'},
          ],
          'pagination': {'page': 2, 'limit': 50, 'total': 51, 'totalPages': 2},
        },
      );

      final students = await repo.searchStudents(classroomId: 'c1');
      expect(students.valueOrNull?.length, 51);
    });
  });

  group('4. M10 + M11 + UI-2.3 — principal_ops', () {
    test('PrincipalModulesRemoteSource.getStudents drains pages #61+ with deduplication', () async {
      final api = _MockApiClient();
      final remote = PrincipalModulesRemoteSource(api);

      when(
        () => api.get(
          ApiEndpoints.students,
          query: {'classroomId': 'c1', 'search': null, 'status': 'all', 'limit': 60},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            for (var i = 1; i <= 60; i++) {'_id': 'ps-$i', 'fullName': 'Student $i', 'status': 'studying'},
          ],
          'pagination': {'page': 1, 'limit': 60, 'total': 62, 'totalPages': 2},
        },
      );
      when(
        () => api.get(
          ApiEndpoints.students,
          query: {'classroomId': 'c1', 'search': null, 'status': 'all', 'limit': 60, 'page': 2},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'ps-60', 'fullName': 'Student 60', 'status': 'studying'},
            {'_id': 'ps-61', 'fullName': 'Student 61', 'status': 'studying'},
            {'_id': 'ps-62', 'fullName': 'Student 62', 'status': 'studying'},
          ],
          'pagination': {'page': 2, 'limit': 60, 'total': 62, 'totalPages': 2},
        },
      );

      final res = await remote.getStudents(classroomId: 'c1');
      expect(res.valueOrNull?.length, 62);
    });

    test(
      'PrincipalApprovalsBloc locks mutations on MalformedResponseFailure & preserves lock on partial refresh',
      () async {
        final repo = _MockPrincipalOpsRepository();
        when(
          () => repo.reviewStaffLeave(
            id: 'l1',
            approved: true,
            rejectionReason: any(named: 'rejectionReason'),
          ),
        ).thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

        final bloc = PrincipalApprovalsBloc(repo)
          ..emit(
            const PrincipalApprovalsState(status: LoadStatus.success, principalSegment: PrincipalApprovalSegment.hr),
          )
          ..add(const StaffLeaveReviewed(id: 'l1', approved: true));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isA<MalformedResponseFailure>());

        bloc.add(const StaffLeaveReviewed(id: 'l2', approved: true));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verifyNever(
          () => repo.reviewStaffLeave(
            id: 'l2',
            approved: any(named: 'approved'),
            rejectionReason: any(named: 'rejectionReason'),
          ),
        );

        when(() => repo.getStaffLeaveRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getPendingTimekeepingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        bloc.add(const ApprovalsRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isA<MalformedResponseFailure>());

        when(() => repo.getPendingTimekeepingCorrections(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        bloc.add(const ApprovalsRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isNull);

        await bloc.close();
      },
    );

    testWidgets('PrincipalOperationsView collapses extended FAB at 320dp and sets tooltip', (tester) async {
      final bloc = _MockPrincipalOperationsBloc();
      when(() => bloc.state).thenReturn(
        const PrincipalOperationsState(
          status: LoadStatus.success,
          segment: PrincipalOpsSegment.classes,
          classrooms: [
            PrincipalClassroom(
              id: 'c1',
              name: 'Mầm 1',
              fullName: 'Lớp Mầm 1',
              ageGroup: '3-4',
              campus: 'Main',
              maxSize: 25,
              currentStudents: 20,
              status: 'active',
              schoolYear: '2026-2027',
              homeroomTeacherName: 'Teacher A',
            ),
          ],
        ),
      );

      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrapTestApp(BlocProvider<PrincipalOperationsBloc>.value(value: bloc, child: const PrincipalOperationsView())),
      );
      await tester.pump();

      final fab = tester.widget<FloatingActionButton>(find.byType(FloatingActionButton));
      expect(fab.isExtended, isFalse);
      expect(fab.tooltip, isNotNull);
    });
  });

  group('5. M8 + M11 + M12 — accounting_ops, staff_timekeeping, daily_care, chat', () {
    test('AccountantTuitionBloc auto-drains overdue pages & merges loadMoreDebts deduplicated by invoice.id', () async {
      final api = _MockApiClient();
      final repo = AccountingOpsRepositoryImpl(api);
      const month = AccountingMonth(year: 2026, month: 12);
      final futureDue = DateTime.now().add(const Duration(days: 15)).toIso8601String();
      final pastDue = DateTime.now().subtract(const Duration(days: 10)).toIso8601String();

      when(
        () => api.get(
          any(that: contains('invoice')),
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) async {
        final q = inv.namedArguments[#query]! as Map<String, Object?>;
        final page = q['page'] as int? ?? 1;
        if (page == 1) {
          return {
            'data': [
              {
                '_id': 'inv-1',
                'studentId': {'_id': 'st-1', 'fullName': 'Not Overdue'},
                'classroomId': {'_id': 'c1', 'name': 'Lá 1'},
                'period': '12-2026',
                'tuitionBase': 2000000,
                'mealFee': 0,
                'busFee': 0,
                'extraFee': 0,
                'discount': 0,
                'totalAmount': 2000000,
                'paidAmount': 0,
                'remainingAmount': 2000000,
                'status': 'unpaid',
                'dueDate': futureDue,
              },
            ],
            'pagination': {'page': 1, 'limit': 20, 'total': 3, 'totalPages': 3},
          };
        }
        return {
          'data': [
            {
              '_id': 'inv-2',
              'studentId': {'_id': 'st-2', 'fullName': 'Overdue Child'},
              'classroomId': {'_id': 'c1', 'name': 'Lá 1'},
              'period': '12-2026',
              'tuitionBase': 2000000,
              'mealFee': 0,
              'busFee': 0,
              'extraFee': 0,
              'discount': 0,
              'totalAmount': 2000000,
              'paidAmount': 0,
              'remainingAmount': 2000000,
              'status': 'unpaid',
              'dueDate': pastDue,
            },
          ],
          'pagination': {'page': 2, 'limit': 20, 'total': 3, 'totalPages': 3},
        };
      });

      final d1 = _makeInvoice(
        id: 'd-1',
        studentName: 'Debtor 1',
        status: 'unpaid',
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
      );
      when(
        () => api.get(
          any(that: contains('debt')),
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'summary': {'totalDebt': 3000000, 'overdueDebt': 3000000, 'totalInvoices': 2},
          'data': [
            {
              '_id': 'd-1',
              'studentId': {'_id': 'st-d1', 'fullName': 'Debtor 1'},
              'classroomId': {'_id': 'c1', 'name': 'Lá 1'},
              'period': '12-2026',
              'tuitionBase': 1500000,
              'mealFee': 500000,
              'busFee': 0,
              'extraFee': 0,
              'discount': 0,
              'totalAmount': 2000000,
              'paidAmount': 500000,
              'remainingAmount': 1500000,
              'status': 'partial',
              'dueDate': pastDue,
              'overdue': true,
            },
            {
              '_id': 'd-2',
              'studentId': {'_id': 'st-d2', 'fullName': 'Debtor 2'},
              'classroomId': {'_id': 'c1', 'name': 'Lá 1'},
              'period': '12-2026',
              'tuitionBase': 1500000,
              'mealFee': 500000,
              'busFee': 0,
              'extraFee': 0,
              'discount': 0,
              'totalAmount': 2000000,
              'paidAmount': 500000,
              'remainingAmount': 1500000,
              'status': 'partial',
              'dueDate': pastDue,
              'overdue': true,
            },
          ],
          'pagination': {'page': 2, 'limit': 20, 'total': 2, 'totalPages': 2},
        },
      );

      final bloc = AccountantTuitionBloc(repo, initialMonth: month)
        ..emit(
          AccountantTuitionState(
            month: month,
            status: LoadStatus.success,
            debtReport: DebtReportData(
              totalDebt: 3000000,
              overdueDebt: 3000000,
              totalInvoices: 2,
              page: 1,
              totalPages: 2,
              items: [DebtInvoiceItem(invoice: d1, remainingAmount: 1500000, overdue: true)],
            ),
          ),
        )
        ..add(const AccountantTuitionStatusFilterChanged('overdue'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.partialFailure, isNull);
      expect(bloc.state.invoices.map((i) => i.id), ['inv-2']);
      expect(bloc.state.invoicePage, 2);

      bloc.add(const AccountantTuitionRefreshed(loadMoreDebts: true));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.partialFailure, isNull);
      expect(bloc.state.debtReport?.items.map((e) => e.invoice.id), ['d-1', 'd-2']);
      expect(bloc.state.debtReport?.hasMore, isFalse);

      await bloc.close();
    });

    testWidgets(
      'TuitionInvoicesTab renders Load More when empty+hasMore & TuitionDebtsSchedulesTab renders Load More',
      (tester) async {
        const month = AccountingMonth(year: 2026, month: 12);
        final searchCtrl = TextEditingController();
        addTearDown(searchCtrl.dispose);

        var loadMoreInvoicesTapped = false;
        var loadMoreDebtsTapped = false;

        final emptyOverdueState = AccountantTuitionState(
          month: month,
          status: LoadStatus.success,
          statusFilter: 'overdue',
          invoices: const [],
          invoicePage: 10,
          invoiceTotalPages: 12,
          invoiceTotal: 240,
        );

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: SingleChildScrollView(
                child: TuitionInvoicesTab(
                  state: emptyOverdueState,
                  searchController: searchCtrl,
                  onClassroomChanged: (_) {},
                  onStatusChanged: (_) {},
                  onSearchChanged: (_) {},
                  onClearFilters: () {},
                  onOpenBulkCreate: () {},
                  onOpenInvoiceActions: (_) {},
                  onLoadMoreInvoices: () => loadMoreInvoicesTapped = true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        final invMore = find.byIcon(Icons.expand_more_rounded);
        await tester.ensureVisible(invMore);
        await tester.tap(invMore);
        expect(loadMoreInvoicesTapped, isTrue);

        final d1 = _makeInvoice(
          id: 'd-1',
          studentName: 'Debtor 1',
          status: 'unpaid',
          dueDate: DateTime.now().subtract(const Duration(days: 5)),
        );
        final debtState = AccountantTuitionState(
          month: month,
          status: LoadStatus.success,
          debtReport: DebtReportData(
            totalDebt: 3000000,
            overdueDebt: 3000000,
            totalInvoices: 2,
            page: 1,
            totalPages: 2,
            items: [DebtInvoiceItem(invoice: d1, remainingAmount: 1500000, overdue: true)],
          ),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: SingleChildScrollView(
                child: TuitionDebtsSchedulesTab(
                  state: debtState,
                  onRemindDebts: (_) {},
                  onAddOrEditSchedule: (_) {},
                  onDeleteSchedule: (_) {},
                  onCollectDebt: (_) {},
                  onLoadMoreDebts: () => loadMoreDebtsTapped = true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        final debtMore = find.byIcon(Icons.expand_more_rounded);
        await tester.ensureVisible(debtMore);
        await tester.tap(debtMore);
        expect(loadMoreDebtsTapped, isTrue);
      },
    );

    test(
      'AccountantCashbookBloc locks month change & preserves MalformedResponseFailure until cashRes succeeds',
      () async {
        final api = _MockApiClient();
        final repo = AccountingOpsRepositoryImpl(api);
        const dec = AccountingMonth(year: 2026, month: 12);
        const nov = AccountingMonth(year: 2026, month: 11);

        when(() => api.put('/finance/cashbook/reconciliation', body: any(named: 'body')))
            .thenAnswer((_) async => 'NOT_A_JSON_MAP');

        final bloc = AccountantCashbookBloc(repo, initialMonth: dec)
          ..add(
            const AccountantReconciliationSaved(
              DailyReconciliationInput(
                workDate: '2026-12-15',
                actual: CashMethodTotals.empty,
                evidenceReference: 'BB-15',
              ),
            ),
          );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isA<MalformedResponseFailure>());

        bloc.add(const AccountantCashbookMonthChanged(nov));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isA<MalformedResponseFailure>());

        var cashbookShouldSucceed = false;
        when(
          () => api.get(
            '/finance/cashbook',
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          if (!cashbookShouldSucceed) throw const AppException(MalformedResponseFailure());
          return {'data': const <Object?>[], 'daily': const <Object?>[], 'overall': const <String, Object?>{}};
        });
        when(
          () => api.get(
            '/reports/accounting-summary',
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => {
            'data': {
              'month': '2026-12',
              'period': '12-2026',
              'invoicePeriod': {'billed': 0, 'paidToDate': 0},
              'cashFlow': {'tuitionIncome': 0, 'payrollOutflow': 0, 'recordedNet': 0},
            },
          },
        );
        when(() => api.get('/finance/accounting-period/2026-12', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': {'month': '2026-12', 'status': 'open', 'revision': 1},
          },
        );
        when(
          () => api.get(
            '/hr/audit',
            query: any(named: 'query'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => {
            'data': {'page': 1, 'pageSize': 10, 'total': 0, 'rows': const <Object?>[]},
          },
        );

        bloc.add(const AccountantCashbookRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isA<MalformedResponseFailure>());

        cashbookShouldSucceed = true;
        bloc.add(const AccountantCashbookRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isNull);

        await bloc.close();
      },
    );

    test('MyTimekeepingBloc preserves unknown-write across partial refresh & blocks new adjustments until adjResult succeeds', () async {
      final api = _MockApiClient();
      final realRepo = StaffTimekeepingRepositoryImpl(api);
      final mockRepo = _MockStaffTimekeepingRepository();
      when(() => mockRepo.submitCorrection(any()))
          .thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

      final bloc =
          MyTimekeepingBloc(
            getMyTimekeeping: GetMyTimekeeping(realRepo),
            submitCorrection: SubmitTimekeepingCorrection(mockRepo),
            repository: mockRepo,
          )..add(
            const TimekeepingCorrectionSubmitted(
              CorrectionRequestInput(
                workDate: '2026-12-15',
                adjustmentType: 'MISSING_CHECK_OUT',
                requestedTime: '17:00',
                reason: 'Quên quét',
              ),
            ),
          );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<MalformedResponseFailure>());

      bloc.add(
        const TimekeepingCorrectionSubmitted(
          CorrectionRequestInput(
            workDate: '2026-12-15',
            adjustmentType: 'MISSING_CHECK_OUT',
            requestedTime: '17:00',
            reason: 'Retry',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verify(() => mockRepo.submitCorrection(any())).called(1);

      when(
        () => api.get(
          ApiEndpoints.myTimekeeping,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <String, Object?>{}});
      when(() => api.get(ApiEndpoints.myTimekeeping, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => {'data': const <String, Object?>{}});
      when(() => mockRepo.getAdjustments(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      bloc.add(const MyTimekeepingRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<MalformedResponseFailure>());

      when(() => mockRepo.getAdjustments(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      bloc.add(const MyTimekeepingRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isNull);

      await bloc.close();
    });

    test('TeacherCareBloc & StudentDailyReportBloc protect hasUnknownWrite across edits and failed reloads', () async {
      final careRepo = _MockDailyCareRepository();
      final api = _MockApiClient();
      final studentRepo = StudentRepositoryImpl(api);
      when(() => careRepo.getClassCareReports('c1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => api.get(
          ApiEndpoints.students,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'fullName': 'Child 1', 'classroomId': 'c1'},
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 1, 'totalPages': 1},
        },
      );
      when(() => careRepo.saveClassCareReport(any()))
          .thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

      final careBloc = TeacherCareBloc(
        getReports: GetClassCareReports(careRepo),
        saveReport: SaveClassCareReport(careRepo),
        getStudents: GetClassStudents(studentRepo),
        today: () => '2026-12-15',
      )..add(const TeacherCareClassChanged('c1', loadDietaryAlerts: false));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      careBloc
        ..add(const TeacherCareFieldChanged(CareField.meals, 'Good appetite'))
        ..add(const TeacherCareSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(careBloc.state.hasUnknownWrite, isTrue);

      careBloc
        ..add(const TeacherCareFieldChanged(CareField.sleep, 'Slept well'))
        ..add(const TeacherCareNoteChanged('s1', 'Happy'))
        ..add(const TeacherCareDraftDiscarded())
        ..add(const TeacherCareSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(careBloc.state.hasUnknownWrite, isTrue);
      expect(careBloc.state.submitStatus, SubmitStatus.failure);
      verify(() => careRepo.saveClassCareReport(any())).called(1);
      await careBloc.close();

      when(() => careRepo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => careRepo.saveStudentDailyReport(
          studentId: 's1',
          dateKey: '2026-12-15',
          content: any(named: 'content'),
        ),
      ).thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));

      final dailyBloc = StudentDailyReportBloc(
        getReports: GetStudentDailyReports(careRepo),
        saveReport: SaveStudentDailyReport(careRepo),
      )..add(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-12-15'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      dailyBloc.add(const StudentDailyReportSubmitted(CareContent(meals: 'Ate all')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(dailyBloc.state.hasUnknownWrite, isTrue);

      dailyBloc.add(const StudentDailyReportSubmitted(CareContent(meals: 'Retry')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verify(
        () => careRepo.saveStudentDailyReport(
          studentId: 's1',
          dateKey: '2026-12-15',
          content: any(named: 'content'),
        ),
      ).called(1);

      when(() => careRepo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      dailyBloc.add(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-12-15'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(dailyBloc.state.hasUnknownWrite, isTrue);

      when(() => careRepo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      dailyBloc.add(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-12-15'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(dailyBloc.state.hasUnknownWrite, isFalse);
      expect(dailyBloc.state.submitFailure, isNull);

      await dailyBloc.close();
    });

    test('ChatThreadBloc classifies NetworkFailure & MalformedResponseFailure as DeliveryState.unknown', () async {
      final chatRepo = _MockChatRepository();
      when(() => chatRepo.getConversation('conv-1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          Conversation(
            id: 'conv-1',
            otherUserId: 'u-2',
            otherName: 'Parent B',
            studentId: 's1',
            studentName: 'Child 1',
            unreadCount: 0,
          ),
        ),
      );
      when(
        () => chatRepo.getMessages(
          'conv-1',
          before: any(named: 'before'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(MessageBatch(items: [], hasMore: false)));

      var call = 0;
      when(() => chatRepo.sendMessage('conv-1', any())).thenAnswer((_) async {
        call++;
        if (call == 1) return const Result.failure(NetworkFailure());
        return const Result.failure(MalformedResponseFailure());
      });

      final bloc = ChatThreadBloc(
        getConversation: GetConversation(chatRepo),
        getMessages: GetMessages(chatRepo),
        sendMessage: SendMessage(chatRepo),
        editMessage: EditMessage(chatRepo),
        deleteMessage: DeleteMessage(chatRepo),
        markRead: MarkConversationRead(chatRepo),
        chatRepository: chatRepo,
        pollInterval: const Duration(hours: 1),
      )..add(const ChatThreadStarted(conversationId: 'conv-1', myUserId: 'u-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc.add(const ChatMessageSubmitted('Hello 1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.items.first.delivery, DeliveryState.unknown);

      bloc.add(ChatMessageRetried(bloc.state.items.first.key));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verify(() => chatRepo.sendMessage('conv-1', 'Hello 1')).called(1);

      bloc.add(const ChatMessageSubmitted('Hello 2'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.items.last.delivery, DeliveryState.unknown);

      await bloc.close();
    });
  });
}
