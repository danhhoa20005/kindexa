import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/constants/preschool_enums.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/vnd_input_formatter.dart';
import 'package:school_mobile/core/network/allergy_safety_parser.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/lucian_bottom_sheet.dart';
import 'package:school_mobile/features/accounting_ops/data/datasources/accounting_expenses_datasource.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/tuition_ops_mapper.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/payroll_action_sheets.dart';
import 'package:school_mobile/features/attendance/data/mappers/attendance_mapper.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/attendance_record_tile.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/student_attendance_history_sheet.dart';
import 'package:school_mobile/features/auth/data/mappers/auth_mapper.dart';
import 'package:school_mobile/features/chat/data/mappers/chat_mapper.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/guard_ops/data/repositories/guard_ops_repository_impl.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_payroll_comms_mapper.dart';
import 'package:school_mobile/features/hr_ops/data/mappers/hr_staffing_mapper.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/repositories/hr_ops_repository.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_payroll_tab.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_daily_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_menu_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/nutrition/data/mappers/nutrition_mapper.dart';
import 'package:school_mobile/features/nutrition/data/repositories/nutrition_repository_impl.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/class_meal_cancellation_sheet.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/meal_serving_card.dart';
import 'package:school_mobile/features/parent_home/data/mappers/parent_home_mapper.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_status_hero.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_mapper.dart';
import 'package:school_mobile/features/pickups/data/repositories/pickup_repository_impl.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/quick_add_authorized_picker_sheet.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_drilldown_repository.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_module_drilldown_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/data/mappers/staff_timekeeping_mapper.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/timesheets_page.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/tuition/data/mappers/tuition_mapper.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockAccountingRepo extends Mock implements AccountingOpsRepository {}

class _MockGuardRepo extends Mock implements GuardOpsRepository {}

class _MockKitchenRepo extends Mock implements KitchenOpsRepository {}

class _MockHrRepo extends Mock implements HrOpsRepository {}

class _MockPrincipalRepo extends Mock implements PrincipalOpsRepository {}

class _MockPrincipalDrilldownRepo extends Mock implements PrincipalDrilldownRepository {}

class _MockStaffTimekeepingRepo extends Mock implements StaffTimekeepingRepository {}

class _MockTimesheetsBloc extends MockBloc<MyTimesheetsEvent, MyTimesheetsState> implements MyTimesheetsBloc {}

class _MockHrPayrollCommsBloc extends MockBloc<HrPayrollCommsEvent, HrPayrollCommsState>
    implements HrPayrollCommsBloc {}

class _MockParentAttendanceBloc extends MockBloc<ParentAttendanceEvent, ParentAttendanceState>
    implements ParentAttendanceBloc {}

class _MockAccountantExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

class _MockStudentRepo extends Mock implements StudentRepository {}

void main() {
  group('Wave 1 — Formatter, Close-Button Sheet, Anaphylaxis, RFID, Multi-Campus & Endpoints', () {
    test('VndThousandsInputFormatter formats live dot-thousands and parses digits cleanly', () {
      const fmt = VndThousandsInputFormatter();
      final res = fmt.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '1500000', selection: TextSelection.collapsed(offset: 7)),
      );
      expect(res.text, '1.500.000');
      expect(VndThousandsInputFormatter.parseDigits('1.500.000'), 1500000);
      expect(VndThousandsInputFormatter.parseDigits('abc'), isNull);
      expect(VndThousandsInputFormatter.formatDigits(0), '0');
      expect(VndThousandsInputFormatter.formatDigits(-25000), '-25.000');
      expect(fmt.formatEditUpdate(TextEditingValue.empty, const TextEditingValue(text: '0005000')).text, '5.000');
    });

    testWidgets('LucianBottomSheet renders 48dp top-right close icon when showCloseButton is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showLucianBottomSheet<void>(
                  ctx,
                  showCloseButton: true,
                  builder: (_) => const Padding(padding: EdgeInsets.all(24), child: Text('Nội dung bảng chọn')),
                ),
                child: const Text('Mở sheet'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở sheet'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Nội dung bảng chọn'), findsNothing);
    });

    test(
      'AllergySafetyParser, StudentMapper, PreschoolEnums, AuthMapper & ApiEndpoints support upgraded contracts',
      () {
        expect(AllergySafetyParser.parseStrictSeverity('anaphylaxis'), 'anaphylaxis');
        expect(AllergySafetyParser.isHighDangerSeverity('anaphylaxis'), isTrue);
        expect(StudentAllergyItem.isValidSeverity('anaphylaxis'), isTrue);
        expect(StudentAllergyItem.normalizeSeverity('anaphylaxis'), 'anaphylaxis');
        expect(const StudentAllergyItem(allergen: 'Tôm', severity: 'anaphylaxis').isHighDanger, isTrue);

        final detail = StudentMapper.detail({
          '_id': 'st-1',
          'studentCode': 'HS-001',
          'fullName': 'Bé Minh Khôi',
          'attendanceCardId': 'RFID-8899',
          'mealProvisionMode': 'bring_own_meal',
          'dietaryRestrictions': 'Hạn chế gluten',
          'foodTexture': 'minced',
          'allergies': [
            {'allergen': 'Tôm', 'severity': 'anaphylaxis', 'note': 'Mang bút tiêm EpiPen'},
          ],
        });
        expect(detail.summary.hasAttendanceCard, isTrue);
        expect(detail.summary.attendanceCardId, 'RFID-8899');
        expect(detail.bringsOwnMeal, isTrue);
        expect(detail.dietaryRestrictions, 'Hạn chế gluten');
        expect(detail.foodTexture, 'minced');

        expect(PreschoolEnums.pickerRelations.contains('Phụ huynh'), isFalse);
        expect(PreschoolEnums.pickerRelationLabel('Phụ huynh', 'vi'), 'Phụ huynh');
        expect(PreschoolEnums.staffPositionLabelsFor('vi')['general_supervisor'], isNotEmpty);
        expect(PreschoolEnums.staffPositionLabelsFor('vi')['campus_admin'], isNotEmpty);
        expect(PreschoolEnums.allergenLabel('crustacean', 'vi'), 'Tôm, cua, giáp xác');
        expect(PreschoolEnums.allergenLabel('milk', 'vi'), 'Sữa bò & chế phẩm sữa');
        expect(PreschoolEnums.allergenLabel('egg', 'vi'), 'Trứng');
        expect(PreschoolEnums.allergenLabel('peanut', 'vi'), 'Đậu phộng (Lạc)');
        expect(PreschoolEnums.allergenLabel('mollusc', 'en'), isNotEmpty);
        expect(PreschoolEnums.allergenLabel('seafood', 'vi'), 'Hải sản');
        expect(PreschoolEnums.allergenLabel('fish', 'vi'), 'Cá');
        expect(PreschoolEnums.allergenLabel('tree_nut', 'vi'), contains('Hạt cây'));
        expect(PreschoolEnums.allergenLabel('soy', 'vi'), 'Đậu nành');
        expect(PreschoolEnums.allergenLabel('gluten', 'vi'), 'Lúa mì / Gluten');
        expect(PreschoolEnums.allergenLabel('sesame', 'vi'), 'Mè (Vừng)');
        expect(PreschoolEnums.allergenLabel('beef', 'vi'), 'Thịt bò');
        expect(PreschoolEnums.allergenLabel('chicken', 'vi'), 'Thịt gà');
        expect(PreschoolEnums.allergenLabel('pork', 'vi'), 'Thịt heo');
        expect(PreschoolEnums.allergenCsvLabel('crustacean, peanut', 'vi'), 'Tôm, cua, giáp xác, Đậu phộng (Lạc)');
        expect(PreschoolEnums.foodTextureLabel('minced', 'vi'), 'Băm nhỏ');
        expect(PreschoolEnums.foodTextureLabel('porridge', 'vi'), 'Cháo');
        expect(PreschoolEnums.foodTextureLabel('pureed', 'vi'), 'Xay nhuyễn');
        expect(PreschoolEnums.foodTextureLabel('soft', 'vi'), 'Cơm mềm');
        expect(PreschoolEnums.pickerNameWithRelation('Nguyễn Thị Lan (Bà nội)', 'Bà nội'), 'Nguyễn Thị Lan (Bà nội)');
        expect(PreschoolEnums.pickerNameWithRelation('Nguyễn Văn Hùng', 'Bố'), 'Nguyễn Văn Hùng (Bố)');

        final user = AuthMapper.user({
          '_id': 'u-guard',
          'username': 'bv_vanhoa',
          'role': 'guard',
          'position': 'security',
          'mustChangePassword': true,
          'campusCode': 'CS1',
          'campusScope': 'CS1,CS2',
        });
        expect(user.role.canSubmitTimekeepingCorrection, isTrue);
        expect(user.mustChangePassword, isTrue);
        expect(user.campusCode, 'CS1');
        expect(user.campusScope, 'CS1,CS2');

        final supUser = AuthMapper.user({'_id': 'u-sup', 'role': 'teacher', 'position': 'general_supervisor'});
        expect(supUser.isGeneralSupervisor, isTrue);

        final tenant = AuthMapper.tenant({
          'tenantId': 'HOANANG-A',
          'name': 'Mầm non Hoa Nắng',
          'campuses': [
            {'code': 'CS1', 'name': 'Cơ sở 1', 'isActive': true},
            {'code': 'CS2', 'name': 'Cơ sở 2 (Khóa)', 'isLocked': true},
            {'code': 'CS3', 'name': 'Cơ sở 3 (Ngừng)', 'status': 'inactive'},
          ],
        });
        expect(tenant.campuses, ['Cơ sở 1']);

        expect(TenantModules.payrollAnyOf, containsAll([TenantModules.hr, TenantModules.finance]));
        expect(TenantModules.timesheetAnyOf, containsAll([TenantModules.hr, TenantModules.timekeeping]));
        expect(TenantModules.salaryConfigAnyOf, containsAll([TenantModules.finance, TenantModules.hr]));
        expect(ApiEndpoints.teacherContinuityOverview, '/teacher-continuity/overview');
        expect(ApiEndpoints.teacherContinuityReconcile, '/teacher-continuity/reconcile');
        expect(ApiEndpoints.monthlyTimesheet, '/timekeeping/timesheet/monthly');
        expect(ApiEndpoints.myTimesheetCalendar, '/timekeeping/timesheet/me');
        expect(ApiEndpoints.payrollSalaryConfigByEmployee('emp-1'), '/timekeeping/payroll-salary-configs/emp-1');
        expect(ApiEndpoints.studentAttendanceCard('st-1'), '/timekeeping/student-cards/st-1');
        expect(ApiEndpoints.guardEmergencyModeResolve('em-1'), '/guard/emergency-mode/em-1/resolve');
      },
    );
  });

  group('Wave 2 — Accounting Payroll/SalaryConfig, HR Timesheet/Continuity/RFID, Personal Calendar & Principal', () {
    test(
      'AccountingExpensesRemoteDataSource & AccountantExpensesBloc generate payroll and update salary config',
      () async {
        final api = _MockApiClient();
        final ds = AccountingExpensesDatasource(api);

        when(() => api.post(ApiEndpoints.hrPayrollGenerate, body: {'month': 12, 'year': 2026}))
            .thenAnswer((_) async => {'message': 'Đã lập 12 phiếu lương tháng 12/2026'});
        when(() => api.get(ApiEndpoints.payrollSalaryConfigs, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': [
              {
                'employeeId': 'emp-1',
                'employeeCode': 'GV01',
                'fullName': 'Cô Mai',
                'position': 'teacher',
                'baseSalary': 9500000,
                'positionAllowance': 500000,
                'lunchAllowance': 650000,
              },
            ],
          },
        );
        when(() => api.patch(ApiEndpoints.payrollSalaryConfigByEmployee('emp-1'), body: any(named: 'body')))
            .thenAnswer((_) async => {'success': true});

        expect(await ds.generateMonthlyPayroll(month: 12, year: 2026), contains('12/2026'));
        final configs = await ds.getSalaryConfigs();
        expect(configs.single.baseSalary, 9500000);
        await ds.updateSalaryConfig(
          const UpdateSalaryConfigInput(
            employeeId: 'emp-1',
            baseSalary: 10500000,
            positionAllowance: 600000,
            lunchAllowance: 650000,
          ),
        );

        final repo = _MockAccountingRepo();
        const month = AccountingMonth(year: 2026, month: 12);
        const updateInput = UpdateSalaryConfigInput(
          employeeId: 'emp-1',
          baseSalary: 10500000,
          positionAllowance: 600000,
          lunchAllowance: 650000,
        );
        when(() => repo.generateMonthlyPayroll(month: 12, year: 2026))
            .thenAnswer((_) async => const Result.success('Đã tính bảng lương T12'));
        when(() => repo.getSalaryConfigs(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => Result.success(configs));
        when(() => repo.updateSalaryConfig(updateInput)).thenAnswer((_) async => const Result.success(null));
        when(() => repo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(PayrollMonthSummary(payrolls: [], totalEmployees: 1, totalNet: 9900000)),
        );
        when(() => repo.getExpenseOrders(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getPurchaseExpenses(month.periodKey, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(PurchaseExpensePageData(items: [], count: 0, total: 0)));
        when(() => repo.getOperatingExpenseRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getOperatingExpenses(month.monthKey, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(OperatingExpensePageData(items: [], count: 0, total: 0)));
        when(() => repo.getAccountingPeriod(month.monthKey, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(AccountingPeriodInfo(month: '2026-12', status: 'open')));

        final bloc = AccountantExpensesBloc(repo, initialMonth: month);
        bloc.add(const AccountantSalaryConfigsRequested());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(bloc.state.salaryConfigs.single.employeeCode, 'GV01');

        bloc.add(const AccountantPayrollGenerated());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        bloc.add(const AccountantSalaryConfigUpdated(updateInput));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        verify(() => repo.generateMonthlyPayroll(month: 12, year: 2026)).called(1);
        verify(() => repo.updateSalaryConfig(updateInput)).called(1);
        await bloc.close();
      },
    );

    test('HR mappers, HrStaffingBloc continuity + RFID, MyTimesheetsBloc calendar & Principal continuity', () async {
      final tsReport = HrPayrollCommsMapper.monthlyTimesheetReportFromJson({
        'month': 12,
        'year': 2026,
        'standardWorkDays': 26,
        'summary': {'totalEmployees': 2, 'activeWorkers': 2, 'totalCong': 50.5, 'totalAlerts': 1},
        'rows': [
          {
            'employeeId': 'e1',
            'employeeCode': 'GV01',
            'fullName': 'Cô Lan',
            'position': 'teacher',
            'actualPresentDays': 25,
            'paidLeaveDays': 1,
            'totalCong': 26,
            'normalHours': 200,
            'overtimeHours': 2.5,
            'lateCount': 1,
            'totalLateMinutes': 10,
          },
        ],
      });
      expect(tsReport.totalEmployees, 2);
      expect(tsReport.totalAlerts, 1);
      expect(tsReport.rows.single.hasAlerts, isTrue);

      final continuity = HrStaffingMapper.teacherContinuityFromJson({
        'date': '2026-12-20',
        'summary': {'totalClassrooms': 4, 'criticalUnassignedCount': 1, 'absentTeacherClassCount': 1},
        'alerts': [
          {'classroomId': 'cls-1', 'classroomName': 'Lớp Mầm 1'},
        ],
      });
      expect(continuity.hasActionableAlert, isTrue);

      final hrRepo = _MockHrRepo();
      when(
        () => hrRepo.getTeacherContinuity(
          date: any(named: 'date'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(continuity));
      when(() => hrRepo.reconcileTeacherContinuity(classroomId: any(named: 'classroomId'), autoPromoteSupport: true))
          .thenAnswer((_) async => const Result.success('Đã đồng bộ GVCN tự động'));
      when(
        () => hrRepo.getStaffing(
          date: any(named: 'date'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          StaffingOverview(
            date: '2026-12-20',
            totalClassrooms: 1,
            missingTeacherTotal: 0,
            uncoveredShifts: 0,
            activeReplacements: 0,
          ),
        ),
      );
      when(() => hrRepo.getClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => hrRepo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => hrRepo.getEmployees(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => hrRepo.searchStudents(
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            const Result.success([HrStudentItem(id: 'st-1', studentCode: 'HS01', fullName: 'Bé An', status: 'active')]),
      );
      when(() => hrRepo.updateStudentAttendanceCard('st-1', attendanceCardId: 'RFID-01'))
          .thenAnswer((_) async => const Result.success('Đã gán thẻ từ'));

      final staffingBloc = HrStaffingBloc(hrRepo, initialDate: DateTime(2026, 12, 20));
      staffingBloc.add(const HrStaffingStarted());
      staffingBloc.add(const HrTeacherContinuityRequested());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(staffingBloc.state.continuityReport?.alertCount, 1);

      staffingBloc.add(const HrTeacherContinuityReconciled(autoPromoteSupport: true));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      staffingBloc.add(const HrStudentRfidCardUpdated(studentId: 'st-1', attendanceCardId: 'RFID-01'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(staffingBloc.state.students.single.attendanceCardId, 'RFID-01');
      await staffingBloc.close();

      // Staff personal timesheet calendar
      final cal = StaffTimekeepingMapper.personalTimesheetCalendar({
        'period': {'month': 12, 'year': 2026, 'standardWorkDays': 26},
        'timesheet': {
          'actualPresentDays': 18,
          'paidLeaveDays': 1,
          'totalCong': 19,
          'normalHours': 144,
          'lateCount': 1,
          'missingCheckoutCount': 0,
        },
      })!;
      expect(cal.totalCong, 19);

      final tkRepo = _MockStaffTimekeepingRepo();
      when(() => tkRepo.getMyTimesheets(page: 1, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(TimesheetPage(items: [], page: 1, hasMore: false, total: 0)));
      when(() => tkRepo.getMyTimesheetCalendar(month: 12, year: 2026, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success(cal));

      final tsBloc = MyTimesheetsBloc(
        getMyTimesheets: GetMyTimesheets(tkRepo),
        respondTimesheet: RespondTimesheet(tkRepo),
        repository: tkRepo,
        clock: () => DateTime(2026, 12, 20),
      );
      tsBloc.add(const MyTimesheetCalendarLoaded(month: 12, year: 2026));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(tsBloc.state.calendarSummary?.actualPresentDays, 18);
      await tsBloc.close();

      // Principal VP HrDrilldown skips daily timekeeping + PrincipalOperationsBloc continuity
      final prinRepo = _MockPrincipalRepo();
      final drillRepo = _MockPrincipalDrilldownRepo();
      when(() => drillRepo.getHrStaffingSnapshot(date: any(named: 'date'))).thenAnswer(
        (_) async => const Result.success(
          HrStaffingSnapshot(
            date: '2026-12-20',
            totalClassrooms: 2,
            missingTeacherTotal: 0,
            uncoveredShiftsCount: 0,
            activeReplacementsCount: 0,
          ),
        ),
      );
      final drillBloc = PrincipalModuleDrilldownBloc(opsRepository: prinRepo, drilldownRepository: drillRepo);
      drillBloc.add(const HrDrilldownLoaded(date: '2026-12-20', isVicePrincipal: true));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(drillBloc.state.status, LoadStatus.success);
      verifyNever(() => drillRepo.getDailyTimekeeping(date: any(named: 'date')));
      await drillBloc.close();

      when(
        () => prinRepo.getTeacherContinuity(
          date: any(named: 'date'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          PrincipalTeacherContinuitySummary(date: '2026-12-20', criticalUnassignedCount: 1, alertCount: 1),
        ),
      );
      when(() => prinRepo.reconcileTeacherContinuity(autoPromoteSupport: true))
          .thenAnswer((_) async => const Result.success('Đã đôn giáo viên hỗ trợ'));
      when(() => prinRepo.getClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => prinRepo.getTeacherCandidates(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => prinRepo.getStudents(
          classroomId: any(named: 'classroomId'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final opsBloc = PrincipalOperationsBloc(prinRepo);
      opsBloc.add(const OpsTeacherContinuityLoaded());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(opsBloc.state.continuitySummary?.hasAlerts, isTrue);
      opsBloc.add(const OpsTeacherContinuityReconciled(autoPromoteSupport: true));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      verify(() => prinRepo.reconcileTeacherContinuity(autoPromoteSupport: true)).called(1);
      await opsBloc.close();
    });
  });

  group('Wave 3 — Nutrition Dinner/Substitute, Kitchen Serialize/Helper, Guard Resolve, Chat & Tuition Memo', () {
    test(
      'NutritionMapper, ParentHomeMapper & KitchenMenuMapper preserve 5 meal slots including dinner & substitutes',
      () {
        final menuJson = <String, Object?>{
          '_id': 'm-1',
          'classroomId': 'cls-1',
          'className': 'Lớp Mầm 1',
          'weekNumber': 51,
          'startDate': '2026-12-14T00:00:00.000Z',
          'endDate': '2026-12-20T23:59:59.000Z',
          'status': 'published',
          'dietaryType': 'allergy_adjusted',
          'allergyWarnings': [
            {
              'studentId': 'st-1',
              'studentName': 'Bé Minh Khôi',
              'allergenMatched': 'Tôm',
              'dishName': 'Canh tôm bầu',
              'dayOfWeek': 'monday',
              'mealType': 'lunch',
              'resolved': true,
              'replacementDishId': 'd-rep',
              'replacementDishName': 'Canh thịt bằm bầu',
              'warningType': 'substituted',
            },
          ],
          'days': [
            {
              'dayOfWeek': 'monday',
              'breakfast': {
                'items': [
                  {'dishName': 'Cháo gà'},
                ],
              },
              'lunch': {
                'mainDishes': [
                  {'dishName': 'Cá kho'},
                ],
                'soupDishes': [
                  {'dishName': 'Canh tôm bầu'},
                ],
              },
              'afternoonSnack': {
                'items': [
                  {'dishName': 'Sữa chua'},
                ],
              },
              'dinner': {
                'items': [
                  {'dishId': 'd-din', 'dishName': 'Miến gà buổi tối'},
                ],
                'notes': 'Ăn lúc 17:15',
              },
              'totalCalories': 1150,
            },
          ],
        };

        final parsedNutr = NutritionMapper.weeklyMenu(menuJson);
        expect(parsedNutr.days.single.dinner.dishes, ['Miến gà buổi tối']);
        expect(parsedNutr.allergyWarnings.single.hasReplacement, isTrue);
        expect(parsedNutr.allergyWarnings.single.replacementDishName, 'Canh thịt bằm bầu');

        final homeSummary = ParentHomeMapper.todayMenu(
          [menuJson],
          classroomId: 'cls-1',
          today: DateTime(2026, 12, 14, 9),
        );
        expect(homeSummary?.dinner, 'Miến gà buổi tối');

        final kMenu = KitchenMenuMapper.menu(menuJson);
        expect(kMenu.dietaryTypeLabel, isNotEmpty);
        expect(kMenu.days.single.dinner.summaryText, 'Miến gà buổi tối');
        expect(kMenu.allergyWarnings.single.replacementDishName, 'Canh thịt bằm bầu');
        final serialized = KitchenMenuMapper.serializeDays(kMenu.days);
        final dinnerMap = serialized.single['dinner']! as Map<String, Object?>;
        expect((dinnerMap['items']! as List).length, 1);
        expect(dinnerMap['notes'], 'Ăn lúc 17:15');

        expect(KitchenMealSlot.fromApi('dinner'), KitchenMealSlot.dinner);
        expect(KitchenMealSlot.dinner.label, isNotEmpty);

        final rec = KitchenDailyMapper.reconciliation({
          'data': {
            'dateKey': '2026-12-20',
            'warnings': ['Lớp Mầm 2 chưa chốt nhận'],
            'scopedClassesCount': 3,
            'skippedUnpublishedClasses': 1,
            'hasVariance': true,
            'closing': {'_id': 'cl-1', 'dateKey': '2026-12-20', 'explanationNote': 'Giải trình hao hụt 2 suất'},
          },
        });
        expect(rec.warnings, ['Lớp Mầm 2 chưa chốt nhận']);
        expect(rec.skippedUnpublishedClasses, 1);
        expect(rec.closing?.note, 'Giải trình hao hụt 2 suất');
      },
    );

    test('ChefMenusBloc & ChefSafetyInventoryBloc skip restricted catalog/stock calls for kitchen_helper', () async {
      final kRepo = _MockKitchenRepo();
      when(() => kRepo.getKitchenClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([KitchenClassroomSummary(id: 'cls-1', name: 'Mầm 1')]));
      when(
        () => kRepo.getMenus(
          classroomId: 'cls-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => kRepo.getClassroomDietaryAlerts(
          classroomId: 'cls-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(ClassroomAllergySummary(classroomId: 'cls-1', classroomName: 'Mầm 1')),
      );

      final menusBloc = ChefMenusBloc(kRepo, isKitchenHelper: true)..add(const ChefMenusStarted());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(menusBloc.state.status, LoadStatus.success);
      verifyNever(
        () => kRepo.getDishes(
          search: any(named: 'search'),
          category: any(named: 'category'),
          cancellation: any(named: 'cancellation'),
        ),
      );
      await menusBloc.close();

      when(
        () => kRepo.getSafetyDay(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(KitchenSafetyDayReport(dateKey: '2026-12-20')));
      when(() => kRepo.getFoodSamples(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));

      final safetyBloc = ChefSafetyInventoryBloc(kRepo, clock: () => DateTime(2026, 12, 20, 9), isKitchenHelper: true)
        ..add(const ChefSafetyInventoryLoaded());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(safetyBloc.state.status, LoadStatus.success);
      verifyNever(() => kRepo.getInventory(cancellation: any(named: 'cancellation')));
      verifyNever(() => kRepo.getSuppliers(cancellation: any(named: 'cancellation')));
      verifyNever(() => kRepo.getEquipments(cancellation: any(named: 'cancellation')));
      await safetyBloc.close();
    });

    test('Guard resolveEmergencyMode, Attendance/Pickup fields, ChatMapper & Tuition transferMemo', () async {
      final api = _MockApiClient();
      final guardRepoImpl = GuardOpsRepositoryImpl(api);
      when(
        () => api.patch(
          ApiEndpoints.guardEmergencyModeResolve('em-1'),
          body: {'resolutionNote': 'Đã kiểm tra an toàn khu vực cổng'},
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'_id': 'em-1', 'level': 'security', 'title': 'Diễn tập', 'status': 'resolved'},
        },
      );
      final resolvedRes = await guardRepoImpl.resolveEmergencyMode(
        emergencyId: 'em-1',
        resolutionNote: '  Đã kiểm tra an toàn khu vực cổng  ',
      );
      expect(resolvedRes.isSuccess, isTrue);

      final mockGuardRepo = _MockGuardRepo();
      when(
        () =>
            mockGuardRepo.resolveEmergencyMode(emergencyId: 'em-1', resolutionNote: 'Đã kiểm tra an toàn khu vực cổng'),
      ).thenAnswer((_) async => const Result.success(null));
      when(() => mockGuardRepo.getEmergencyMode(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(null));
      when(() => mockGuardRepo.getIncidents(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => mockGuardRepo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => mockGuardRepo.getReceivers(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));

      final guardBloc = GuardSafetyBloc(mockGuardRepo, clock: () => DateTime(2026, 12, 20, 10));
      guardBloc.add(
        const GuardEmergencyResolved(emergencyId: 'em-1', resolutionNote: 'Đã kiểm tra an toàn khu vực cổng'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(guardBloc.state.activeEmergency, isNull);
      await guardBloc.close();

      // Attendance & Pickup new fields
      final att = AttendanceMapper.record({
        '_id': 'att-1',
        'studentId': 'st-1',
        'attendanceDateKey': '2026-12-20',
        'status': 'present',
        'attendanceMethod': 'card',
        'skipAfternoonSnack': true,
      });
      expect(att.attendanceMethod, 'card');
      expect(att.skipAfternoonSnack, isTrue);

      final handoverBody = PickupMapper.directHandoverBody(
        const DirectHandoverParams(
          studentId: 'st-1',
          pickupDate: '2026-12-20',
          pickerId: 'pk-1',
          skipAfternoonSnack: true,
        ),
      );
      expect(handoverBody['skipAfternoonSnack'], isTrue);

      // ChatMapper & isMineHint
      final conv = ChatMapper.conversation({
        '_id': 'c-1',
        'lastMessageText': 'Bé hôm nay ăn ngoan ạ',
        'lastMessageByMe': true,
        'otherUser': {
          '_id': 'u-2',
          'relationLabel': 'Giáo viên trợ giảng',
          'profile': {'fullName': 'Cô Thảo'},
        },
        'student': {
          '_id': 'st-1',
          'studentCode': 'HS01',
          'fullName': 'Bé Minh Khôi',
          'className': 'Mầm 1',
          'allergies': [
            {'allergen': 'Tôm'},
            'Đậu phộng',
          ],
        },
      });
      expect(conv.lastMessageByMe, isTrue);
      expect(conv.isHomeroom, isFalse);
      expect(conv.otherRelationLabel, 'Giáo viên trợ giảng');
      expect(conv.studentAllergies, ['Tôm', 'Đậu phộng']);

      final msg = ChatMapper.message({'_id': 'm-1', 'senderId': 'u-me', 'body': 'Dạ cảm ơn cô', 'isMine': true});
      expect(const ChatThreadState(myUserId: '').isMine(msg), isTrue);

      // Tuition transferMemo & FeeSchedule campus fields
      final invoice = TuitionMapper.invoiceFromJson({
        '_id': 'inv-1',
        'studentId': 'st-1',
        'studentCode': 'HS001',
        'studentName': 'Nguyễn Minh Khôi',
        'period': '12-2026',
        'totalAmount': 4500000,
        'paidAmount': 1500000,
        'status': 'partial',
      });
      expect(invoice.transferMemo, 'HS001 Nguyễn Minh Khôi HP 12-2026');

      final schedule = TuitionOpsMapper.feeScheduleFromJson({
        '_id': 'fs-1',
        'period': '12-2026',
        'campusCode': 'CS1',
        'campus': 'Cơ sở 1',
        'isActive': true,
        'tuitionBase': 3000000,
      });
      expect(schedule.campusCode, 'CS1');
      expect(schedule.campus, 'Cơ sở 1');
      expect(schedule.isActive, isTrue);
    });

    testWidgets('TimesheetsView live calendar card & HrPayrollTab monthly timesheet segregation render cleanly', (
      tester,
    ) async {
      // 1) Entity & Event props coverage for hr_ops & staff_timekeeping upgrades
      const row1 = HrMonthlyTimesheetRow(
        employeeId: 'e1',
        employeeCode: 'NV01',
        fullName: 'Trần Thu Hà',
        position: 'teacher',
        departmentName: 'Tổ Giáo viên',
        campus: 'Cơ sở 1',
        actualPresentDays: 22,
        normalHours: 176,
        overtimeHours: 4.5,
        workCong: 22,
        paidLeaveDays: 1,
        unpaidLeaveDays: 0,
        totalCong: 23,
        lateCount: 1,
        totalLateMinutes: 10,
        missingCheckoutCount: 0,
      );
      const report = HrMonthlyTimesheetSummaryReport(
        month: 12,
        year: 2026,
        standardWorkDays: 26,
        totalEmployees: 8,
        activeWorkers: 8,
        totalPresentDays: 170,
        totalNormalHours: 1360,
        totalCong: 176.5,
        totalAlerts: 1,
        rows: [row1],
      );
      expect(row1.hasAlerts, isTrue);
      expect(row1.props, isNotEmpty);
      expect(report.props, isNotEmpty);

      const repl = StaffReplacementItem(
        id: 'r1',
        date: '2026-12-20',
        kind: 'classroom',
        classroomId: 'c1',
        classroomName: 'Mầm 1',
        shiftId: null,
        shiftName: '',
        absentEmployeeId: 'e1',
        absentEmployeeName: 'Cô Hà',
        replacementEmployeeId: 'e2',
        replacementEmployeeName: 'Cô Lan',
        note: 'Dạy thay sáng',
        status: 'active',
      );
      const overview = StaffingOverview(
        date: '2026-12-20',
        totalClassrooms: 4,
        missingTeacherTotal: 0,
        uncoveredShifts: 0,
        activeReplacements: 1,
        replacements: [repl],
      );
      const continuity = HrTeacherContinuityReport(
        date: '2026-12-20',
        totalClassrooms: 4,
        criticalUnassignedCount: 1,
        alertCount: 1,
      );
      expect(repl.props, isNotEmpty);
      expect(overview.props, isNotEmpty);
      expect(continuity.hasActionableAlert, isTrue);
      expect(continuity.props, isNotEmpty);

      expect(HrStaffingStarted(date: DateTime(2026, 12, 20)).props, isNotEmpty);
      expect(const HrStaffingRefreshed().props, isEmpty);
      expect(HrStaffingDateChanged(DateTime(2026, 12, 20)).props, isNotEmpty);
      expect(const HrStaffingSegmentChanged(HrStaffingSegment.transfers).props, [HrStaffingSegment.transfers]);
      expect(const HrHomeroomAssigned(classroomId: 'c1', teacherId: 't1').props, ['c1', 't1']);
      expect(const HrClassroomStaffAssigned(classroomId: 'c1').props, isNotEmpty);
      expect(
        const HrShiftCreated(
          employeeId: 'e1',
          name: 'Ca sáng',
          startTime: '07:00',
          endTime: '11:30',
          weekdays: [1, 2, 3, 4, 5],
          validFrom: '2026-12-01',
          validUntil: '2026-12-31',
        ).props,
        isNotEmpty,
      );
      expect(const HrShiftCancelled('sh1').props, ['sh1']);
      expect(
        const HrReplacementCreated(
          date: '2026-12-20',
          kind: 'classroom',
          absentEmployeeId: 'e1',
          replacementEmployeeId: 'e2',
        ).props,
        isNotEmpty,
      );
      expect(const HrReplacementCancelled('r1').props, ['r1']);
      expect(const HrStudentSearchChanged('HS01').props, ['HS01']);
      expect(const HrStudentTransferHistoryRequested('st1').props, ['st1']);
      expect(
        const HrStudentTransferred(studentId: 'st1', toClassroomId: 'c2', reason: 'Chuyển cơ sở').props,
        isNotEmpty,
      );
      expect(const HrStaffingFeedbackCleared().props, isEmpty);
      expect(HrTeacherContinuityRequested(date: DateTime(2026, 12, 20)).props, isNotEmpty);
      expect(const HrTeacherContinuityReconciled(classroomId: 'c1', autoPromoteSupport: true).props, ['c1', true]);
      expect(const HrStudentRfidCardUpdated(studentId: 'st1', attendanceCardId: 'RFID-01').props, ['st1', 'RFID-01']);

      expect(const MyTimesheetsLoaded().props, isEmpty);
      expect(const MyTimesheetsRefreshed().props, isEmpty);
      expect(const MyTimesheetsLoadMore().props, isEmpty);
      expect(const TimesheetResponded(id: 'ts1', status: 'confirmed', note: 'OK', version: 2).props, [
        'ts1',
        'confirmed',
        'OK',
        2,
      ]);
      expect(const MyTimesheetCalendarLoaded(month: 12, year: 2026).props, [12, 2026]);

      // 2) Render TimesheetsView with _LiveCalendarSummaryCard & MonthlyTimesheet
      const calSummary = PersonalMonthlyTimesheetSummary(
        month: 12,
        year: 2026,
        standardWorkDays: 26,
        actualPresentDays: 21,
        totalCong: 22.5,
        normalHours: 168,
        paidLeaveDays: 1.5,
        unpaidLeaveDays: 0,
      );
      expect(calSummary.props, isNotEmpty);

      final tkBloc = _MockTimesheetsBloc();
      when(() => tkBloc.state).thenReturn(
        MyTimesheetsState(
          status: LoadStatus.success,
          calendarSummary: calSummary,
          hasMore: true,
          items: [
            MonthlyTimesheet(
              id: 'ts-12',
              period: '2026-12',
              totalWorkdays: 22.5,
              status: 'confirmed',
              version: 1,
              employeeNote: 'Đủ ngày công',
              days: [
                TimesheetDay(
                  workDate: '2026-12-01',
                  checkInTime: DateTime(2026, 12, 1, 7, 15),
                  checkOutTime: DateTime(2026, 12, 1, 16, 45),
                ),
              ],
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: BlocProvider<MyTimesheetsBloc>.value(value: tkBloc, child: const TimesheetsView()),
        ),
      );
      await tester.pump();
      expect(find.textContaining('22.5/26'), findsWidgets);

      // 3) Render HrPayrollTab with HrMonthlyTimesheetSummaryReport and error fallback
      final hrBloc = _MockHrPayrollCommsBloc();
      const loadedHrState = HrPayrollCommsState(
        month: HrPayrollMonth(year: 2026, month: 12),
        status: LoadStatus.success,
        monthlyTimesheetReport: report,
      );
      when(() => hrBloc.state).thenReturn(loadedHrState);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocProvider<HrPayrollCommsBloc>.value(
                value: hrBloc,
                child: const HrPayrollTab(state: loadedHrState),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('Trần Thu Hà'), findsOneWidget);

      const errHrState = HrPayrollCommsState(
        month: HrPayrollMonth(year: 2026, month: 12),
        status: LoadStatus.failure,
        failure: ForbiddenFailure(),
      );
      when(() => hrBloc.state).thenReturn(errHrState);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocProvider<HrPayrollCommsBloc>.value(
                value: hrBloc,
                child: const HrPayrollTab(state: errHrState),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    });
  });

  group('Wave 4 — Parent & Teacher Priority Workflows, Kitchen Loop & Live Timesheet Day Log', () {
    test('Parent quick-add authorized picker, DirectHandover skipAfternoonSnack, Teacher Nutrition loop & Timesheet day log', () async {
      final api = _MockApiClient();
      final pickupRepo = PickupRepositoryImpl(api);
      final savePickers = SaveParentAuthorizedPickers(pickupRepo);
      final directHandover = DirectHandover(pickupRepo);

      // Validation guards on SaveParentAuthorizedPickers
      expect(
        (await savePickers(const SaveAuthorizedPickersParams(studentId: '', authorizedPickers: []))).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(
        (await savePickers(
          const SaveAuthorizedPickersParams(
            studentId: 'st-1',
            authorizedPickers: [AuthorizedPickerDraftItem(fullName: 'Bà Nội', identityCard: '12345')],
          ),
        )).failureOrNull,
        isA<ValidationFailure>(),
      );

      when(() => api.post(ApiEndpoints.pickups, body: any(named: 'body')))
          .thenAnswer((_) async => {'success': true, 'message': 'Đã gửi duyệt người đón'});
      final saveRes = await savePickers(
        const SaveAuthorizedPickersParams(
          studentId: 'st-1',
          authorizedPickers: [
            AuthorizedPickerDraftItem(
              fullName: 'Bà Nội Nguyễn Thị Hoa',
              phone: '0908889999',
              relationship: 'Bà nội',
              identityCard: '012345678901',
              vehiclePlate: '30h-12345',
            ),
          ],
        ),
      );
      expect(saveRes.valueOrNull, 'Đã gửi duyệt người đón');

      // DirectHandover preserves skipAfternoonSnack = true end-to-end
      Map<String, Object?>? capturedHandoverBody;
      when(() => api.post(ApiEndpoints.directHandover, body: any(named: 'body'))).thenAnswer((inv) async {
        capturedHandoverBody = inv.namedArguments[#body] as Map<String, Object?>?;
        return {
          'success': true,
          'message': 'Đã bàn giao và cắt bữa xế',
          'data': {'_id': 'pk-rec-1', 'studentId': 'st-1', 'status': 'confirmed', 'pickupDate': '2026-12-20'},
        };
      });
      final handoverRes = await directHandover(
        const DirectHandoverParams(
          studentId: 'st-1',
          pickupDate: '2026-12-20',
          pickerKey: 'parent:0',
          skipAfternoonSnack: true,
        ),
      );
      expect(handoverRes.isSuccess, isTrue);
      expect(capturedHandoverBody?['skipAfternoonSnack'], isTrue);

      // ParentPickupBloc handles ParentPickupAuthorizedPickerAdded cleanly
      final studentRepo = _MockStudentRepo();
      when(
        () => api.get(
          ApiEndpoints.pickups,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': <Object?>[]});
      when(() => studentRepo.getStudentDetail('st-1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          StudentDetail(
            summary: StudentSummary(id: 'st-1', fullName: 'Bé Minh Khôi'),
            authorizedPickers: [
              AuthorizedPicker(id: 'p1', fullName: 'Mẹ Ngọc', phone: '0909888777', hasIdentityCard: true),
            ],
          ),
        ),
      );
      final parentPickupBloc = ParentPickupBloc(
        getPickups: GetStudentPickups(pickupRepo),
        getStudentDetail: GetStudentDetail(studentRepo),
        cancelPickup: CancelPickup(pickupRepo),
        saveAuthorizedPickers: savePickers,
        today: () => '2026-12-20',
      )..add(const ParentPickupStudentChanged(studentId: 'st-1'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      parentPickupBloc.add(
        const ParentPickupAuthorizedPickerAdded(
          AuthorizedPickerDraftItem(fullName: 'Ông Nội', phone: '0901112222', identityCard: '8899'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(parentPickupBloc.state.pickerSaveStatus, SubmitStatus.success);
      await parentPickupBloc.close();

      // Teacher Nutrition Repository + NutritionBloc morning report & meal cancellations
      final nutrRepo = NutritionRepositoryImpl(api);
      expect(
        (await nutrRepo.confirmMorningMealReport(classroomId: '  ', dateKey: '2026-12-20')).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect((await nutrRepo.getMealCancellations(classroomId: '  ')).valueOrNull, isEmpty);
      expect(
        (await nutrRepo.createMealCancellation(
          const CreateClassMealCancellationParams(
            classroomId: '',
            targetDateKey: '2026-12-21',
            cancelledMeals: [],
            title: '',
          ),
        )).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect((await nutrRepo.revokeMealCancellation('  ')).failureOrNull, isA<ValidationFailure>());
      when(() => api.post(ApiEndpoints.mealServingReportMorning('cls-1'), body: {'date': '2026-12-20'}))
          .thenAnswer((_) async => {'message': 'Đã chốt báo sĩ số sáng'});
      when(
        () => api.get(
          ApiEndpoints.nutritionMealCancellations,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'mc-1',
              'classroomId': 'cls-1',
              'targetDateKey': '2026-12-21',
              'title': 'Liên hoan lớp',
              'eventType': 'class_party',
              'cancelledMeals': ['lunch', 'afternoonSnack'],
              'billingPolicy': 'convert_to_party_fund',
              'status': 'pending',
            },
          ],
        },
      );
      when(() => api.post(ApiEndpoints.nutritionMealCancellations, body: any(named: 'body')))
          .thenAnswer((_) async => {'message': 'Đã tạo phiếu cắt suất'});
      when(() => api.delete(ApiEndpoints.nutritionMealCancellationById('mc-1')))
          .thenAnswer((_) async => {'message': 'Đã hủy phiếu cắt suất'});
      when(
        () => api.get(
          ApiEndpoints.menus,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': <Object?>[]});
      when(() => api.get(ApiEndpoints.dietaryAlerts('cls-1'), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {'classroomName': 'Mầm 1', 'count': 0, 'blockedAllergens': <Object?>[], 'data': <Object?>[]},
      );
      when(
        () => api.get(
          ApiEndpoints.mealServingsOperations,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'ms-1',
              'dateKey': '2026-12-20',
              'classroomId': 'cls-1',
              'plannedAtCook': 25,
              'standardServingsCount': 23,
              'allergyTraysCount': 2,
              'morningReport': {'status': 'teacher_confirmed'},
              'history': <Object?>[],
            },
          ],
        },
      );
      when(
        () => api.get(
          ApiEndpoints.mealServingsDaily,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'classBreakdown': <Object?>[]},
        },
      );

      final nutrBloc = NutritionBloc(
        getWeeklyMenus: GetWeeklyMenus(nutrRepo),
        getDietaryAlerts: GetClassroomDietaryAlerts(nutrRepo),
        getMealServings: GetMealServings(nutrRepo),
        getPlannedClassServings: GetPlannedClassServings(nutrRepo),
        confirmMealReceived: ConfirmMealReceived(nutrRepo),
        repository: nutrRepo,
        clock: () => DateTime(2026, 12, 20, 8),
      )..add(const NutritionRequested(classroomId: 'cls-1', isTeacher: true));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(nutrBloc.state.mealServing?.standardServingsCount, 23);
      expect(nutrBloc.state.mealServing?.allergyTraysCount, 2);
      expect(nutrBloc.state.mealServing?.morningReported, isTrue);
      expect(nutrBloc.state.mealCancellations.single.title, 'Liên hoan lớp');

      nutrBloc.add(const NutritionMorningReportConfirmed());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(nutrBloc.state.kitchenActionStatus, SubmitStatus.success);

      nutrBloc.add(
        const NutritionMealCancellationCreated(
          CreateClassMealCancellationParams(
            classroomId: 'cls-1',
            targetDateKey: '2026-12-22',
            cancelledMeals: ['lunch'],
            title: 'Dã ngoại',
            eventType: 'field_trip',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 25));
      nutrBloc.add(const NutritionMealCancellationRevoked('mc-1'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      await nutrBloc.close();

      // ParentHomeMapper & StaffTimekeepingMapper day log
      final todayAtt = ParentHomeMapper.todayAttendance(
        [
          {
            'studentId': 'st-1',
            'attendanceDateKey': '2026-12-20',
            'status': 'present',
            'checkInTime': '07:35',
            'attendanceMethod': 'card',
            'skipAfternoonSnack': true,
          },
        ],
        '2026-12-20',
        studentId: 'st-1',
      );
      expect(todayAtt?.isRfidCheckIn, isTrue);
      expect(todayAtt?.skipAfternoonSnack, isTrue);

      final cal = StaffTimekeepingMapper.personalTimesheetCalendar({
        'period': {'month': 12, 'year': 2026, 'standardWorkDays': 26},
        'timesheet': {
          'actualPresentDays': 1,
          'totalCong': 1,
          'days': [
            {
              'dateKey': '2026-12-20',
              'checkInTime': '2026-12-20T00:15:00.000Z',
              'checkOutTime': '2026-12-20T09:45:00.000Z',
              'dailyCong': 1.0,
              'statusCode': 'DONE',
              'isFuture': false,
            },
          ],
        },
      });
      expect(cal?.days.length, 1);
      expect(cal?.days.single.workDate, '2026-12-20');
    });

    testWidgets(
      'Parent & Teacher new UI components (RFID/Snack badges, QuickAddPicker, HandoverSkipSnack, History & MealServing)',
      (tester) async {
        // 1) ParentTodayStatusHero + AttendanceRecordTile RFID & Early-Snack chips
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: ListView(
                children: [
                  ParentTodayStatusHero(
                    attendance: const HomeSectionState(
                      status: LoadStatus.success,
                      data: TodayAttendance(status: 'present', attendanceMethod: 'card', skipAfternoonSnack: true),
                    ),
                    onTap: () {},
                  ),
                  const AttendanceRecordTile(
                    record: AttendanceRecord(
                      id: 'a1',
                      studentId: 's1',
                      dateKey: '2026-12-20',
                      rawStatus: 'present',
                      attendanceMethod: 'card',
                      skipAfternoonSnack: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Quẹt thẻ RFID'), findsNWidgets(2));
        expect(find.text('Đón sớm · Cắt bữa xế'), findsNWidgets(2));

        // 2) QuickAddAuthorizedPickerSheet validation & valid submit
        AuthorizedPickerDraftItem? addedPicker;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () async => addedPicker = await showQuickAddAuthorizedPickerSheet(ctx),
                  child: const Text('OpenQuickPicker'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OpenQuickPicker'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lưu & Gửi duyệt người đón'));
        await tester.pump();
        expect(find.textContaining('họ tên người đón'), findsOneWidget);

        final pFields = find.byType(TextField);
        await tester.enterText(pFields.at(0), 'Bà Ngoại Trần Thị Thu');
        await tester.enterText(pFields.at(1), '0912345678');
        await tester.enterText(pFields.at(2), '1234');
        await tester.tap(find.text('Lưu & Gửi duyệt người đón'));
        await tester.pumpAndSettle();
        expect(addedPicker?.fullName, 'Bà Ngoại Trần Thị Thu');
        expect(addedPicker?.identityCard, '1234');

        // 3) Teacher HandoverVerificationSheet skipAfternoonSnack chip
        TeacherHandoverRequest? handoverReq;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () async {
                    handoverReq = await showHandoverVerificationSheet(
                      ctx,
                      item: const PickupRosterItem(
                        studentId: 's1',
                        fullName: 'Bé Minh Khôi',
                        isPresentToday: true,
                        attendanceStatus: 'present',
                        pickerOptions: [
                          PickupOption(key: 'parent:0', fullName: 'Mẹ Ngọc', relationship: 'Mẹ', phone: '0909888777'),
                        ],
                      ),
                    );
                  },
                  child: const Text('OpenHandover'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OpenHandover'));
        await tester.pumpAndSettle();
        final skipChip = find.byKey(const ValueKey('handover_skip_afternoon_snack_chip'));
        await tester.ensureVisible(skipChip);
        await tester.tap(skipChip);
        await tester.pump();
        await tester.tap(find.byType(CheckboxListTile).first);
        await tester.pump();
        await tester.tap(find.text('Xác nhận bàn giao'));
        await tester.pumpAndSettle();
        expect(handoverReq?.skipAfternoonSnack, isTrue);

        // 4) StudentAttendanceHistorySheet + MealServingCard + ClassMealCancellationSheet
        final attBloc = _MockParentAttendanceBloc();
        when(() => attBloc.state).thenReturn(
          const ParentAttendanceState(
            status: LoadStatus.success,
            records: [
              AttendanceRecord(
                id: 'r1',
                studentId: 's1',
                dateKey: '2026-12-20',
                rawStatus: 'present',
                attendanceMethod: 'card',
              ),
            ],
          ),
        );
        var reportedMorning = false;
        var revokedId = '';
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    BlocProvider<ParentAttendanceBloc>.value(
                      value: attBloc,
                      child: const StudentAttendanceHistorySheet(
                        student: StudentSummary(id: 's1', fullName: 'Bé Minh Khôi', studentCode: 'HS01'),
                      ),
                    ),
                    MealServingCard(
                      servingStatus: LoadStatus.success,
                      todayKey: '2026-12-20',
                      selectedDateKey: '2026-12-20',
                      record: const MealServingRecord(
                        id: 'ms1',
                        dateKey: '2026-12-20',
                        classroomId: 'cls-1',
                        plannedAtCook: 25,
                        standardServingsCount: 23,
                        allergyTraysCount: 2,
                      ),
                      mealCancellations: const [
                        ClassMealCancellationNotice(
                          id: 'mc-1',
                          classroomId: 'cls-1',
                          targetDateKey: '2026-12-21',
                          title: 'Liên hoan lớp',
                        ),
                      ],
                      onReportMorning: () => reportedMorning = true,
                      onRevokeMealCancellation: (id) => revokedId = id,
                      onOpenMealCancellation: () {},
                    ),
                    const ClassMealCancellationSheet(classroomId: 'cls-1'),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.textContaining('Có mặt: 1 · Vắng: 0 · Quẹt thẻ: 1'), findsOneWidget);
        expect(find.text('Suất thường: 23 · Khay dị ứng: 2'), findsOneWidget);
        await tester.ensureVisible(find.text('Chốt báo sĩ số ăn sáng cho Bếp'));
        await tester.tap(find.text('Chốt báo sĩ số ăn sáng cho Bếp'));
        await tester.ensureVisible(find.text('Hủy phiếu'));
        await tester.tap(find.text('Hủy phiếu'));
        expect(reportedMorning, isTrue);
        expect(revokedId, 'mc-1');

        // 5) Interactive ClassMealCancellationSheet validation, toggles, dropdowns & submit
        CreateClassMealCancellationParams? mealCancelParams;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () async {
                    mealCancelParams = await showClassMealCancellationSheet(ctx, classroomId: 'cls-1');
                  },
                  child: const Text('OpenMealCancelSheet'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OpenMealCancelSheet'));
        await tester.pumpAndSettle();
        // Deselect default 'Bữa trưa' -> submit -> shows empty meal error
        await tester.tap(find.text('Bữa trưa'));
        await tester.pump();
        final sendCancelBtn = find.text('Gửi phiếu báo cắt suất');
        await tester.ensureVisible(sendCancelBtn);
        await tester.tap(sendCancelBtn);
        await tester.pump();
        expect(find.text('Vui lòng chọn ít nhất 1 bữa ăn cần cắt.'), findsOneWidget);

        // Re-select Bữa trưa & Bữa xế chiều, pick event & billing dropdowns, enter reason, submit
        await tester.tap(find.text('Bữa trưa'));
        await tester.pump();
        await tester.tap(find.text('Bữa xế chiều'));
        await tester.pump();
        await tester.tap(find.text('Liên hoan lớp'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dã ngoại / Ngoại khóa').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quỹ liên hoan lớp'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hoàn / trừ tiền ăn').last);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, 'Cả lớp đi tham quan bảo tàng');
        await tester.ensureVisible(sendCancelBtn);
        await tester.tap(sendCancelBtn);
        await tester.pumpAndSettle();
        expect(mealCancelParams?.classroomId, 'cls-1');
        expect(mealCancelParams?.eventType, 'field_trip');
        expect(mealCancelParams?.billingPolicy, 'refund_to_parent');
        expect(mealCancelParams?.cancelledMeals, containsAll(['lunch', 'afternoonSnack']));
        expect(mealCancelParams?.props, isNotEmpty);

        // 6) Accountant showAccountantSalaryConfigsSheet & single salary config edit sheet
        final acctBloc = _MockAccountantExpensesBloc();
        const salaryEntry = AccountantSalaryConfigEntry(
          employeeId: 'emp-1',
          employeeCode: 'GV01',
          fullName: 'Cô Nguyễn Thị Mai',
          position: 'teacher',
          baseSalary: 9500000,
          positionAllowance: 500000,
          lunchAllowance: 650000,
          standardWorkDays: 26,
        );
        when(() => acctBloc.state).thenReturn(
          AccountantExpensesState(
            month: const AccountingMonth(year: 2026, month: 12),
            status: LoadStatus.success,
            salaryRevealed: true,
            salaryConfigs: const [salaryEntry],
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showAccountantSalaryConfigsSheet(ctx, bloc: acctBloc),
                  child: const Text('OpenSalaryConfigsSheet'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OpenSalaryConfigsSheet'));
        await tester.pumpAndSettle();
        verify(() => acctBloc.add(const AccountantSalaryConfigsRequested())).called(1);
        expect(find.text('Cô Nguyễn Thị Mai'), findsOneWidget);

        await tester.tap(find.text('Cô Nguyễn Thị Mai'));
        await tester.pumpAndSettle();
        final editFields = find.byType(TextField);
        await tester.enterText(editFields.at(0), '10500000');
        await tester.pump();
        final saveCfgBtn = find.text('Lưu định mức lương');
        await tester.ensureVisible(saveCfgBtn);
        await tester.tap(saveCfgBtn);
        await tester.pumpAndSettle();
        verify(
          () => acctBloc.add(
            const AccountantSalaryConfigUpdated(
              UpdateSalaryConfigInput(
                employeeId: 'emp-1',
                baseSalary: 10500000,
                positionAllowance: 500000,
                lunchAllowance: 650000,
                standardWorkDays: 26,
              ),
            ),
          ),
        ).called(1);
      },
    );
  });
}
