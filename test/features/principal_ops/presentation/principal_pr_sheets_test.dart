import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_dashboard_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_module_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_decision_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_directives_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_incident_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_menu_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_module_drilldown_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_reports_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_reports_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/internal_directive_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_module_drilldown_strip.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_security_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_alerts_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approval_detail_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_attendance_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_decision_history_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_finance_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_hr_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_incident_detail_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_kitchen_drilldown_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_menu_detail_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_report_detail_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockDashboardBloc extends MockBloc<PrincipalDashboardEvent, PrincipalDashboardState>
    implements PrincipalDashboardBloc {}

class _MockDecisionHistoryBloc extends MockBloc<PrincipalDecisionHistoryEvent, PrincipalDecisionHistoryState>
    implements PrincipalDecisionHistoryBloc {}

class _MockMenuDetailBloc extends MockBloc<PrincipalMenuDetailEvent, PrincipalMenuDetailState>
    implements PrincipalMenuDetailBloc {}

class _MockIncidentDetailBloc extends MockBloc<PrincipalIncidentDetailEvent, PrincipalIncidentDetailState>
    implements PrincipalIncidentDetailBloc {}

class _MockModuleDrilldownBloc extends MockBloc<PrincipalModuleDrilldownEvent, PrincipalModuleDrilldownState>
    implements PrincipalModuleDrilldownBloc {}

class _MockDirectivesHistoryBloc extends MockBloc<PrincipalDirectivesHistoryEvent, PrincipalDirectivesHistoryState>
    implements PrincipalDirectivesHistoryBloc {}

class _MockReportsBloc extends MockBloc<PrincipalReportsEvent, PrincipalReportsState> implements PrincipalReportsBloc {}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const DecisionHistoryLoaded());
    registerFallbackValue(const MenuDetailLoaded(''));
    registerFallbackValue(const IncidentInstructionAdded(''));
    registerFallbackValue(const AttendanceOverviewLoaded());
    registerFallbackValue(const ClassAttendanceDetailLoaded(classroomId: ''));
    registerFallbackValue(const HrDrilldownLoaded());
    registerFallbackValue(const FinanceDrilldownLoaded(month: '', isVicePrincipal: false));
    registerFallbackValue(const KitchenDrilldownLoaded());
    registerFallbackValue(const SavedReportsLoaded());
    registerFallbackValue(const SavedReportDetailLoaded(''));
    registerFallbackValue(const SentDirectivesLoaded());
    registerFallbackValue(const DirectiveReceiptsLoaded(''));
    registerFallbackValue(const ReportsRefreshed());
    registerFallbackValue(
      const InternalDirectiveSent(category: 'directive', priority: 'high', title: '', message: '', roles: []),
    );
  });

  group('PR03 Approval & Menu Detail Sheets', () {
    testWidgets('renders line items, profile changes key-value, masked salary toggle, and approval actions', (
      tester,
    ) async {
      var approved = false;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showPrincipalApprovalDetailSheet(
                  context,
                  title: 'Chi tiết phê duyệt',
                  subtitle: 'Hồ sơ kiểm tra',
                  rows: const [('Người đề xuất', 'Cô Mai')],
                  lineItems: const [
                    ApprovalLineItem(name: 'Rau cải ngọt', quantity: 5, unit: 'kg', estimatedCost: 150000),
                  ],
                  profileChanges: const {'address': '12 Lê Lợi, Q1'},
                  maskedGrossSalary: 16000000,
                  maskedNetSalary: 14500000,
                  onApprove: () => approved = true,
                  onReject: () {},
                ),
                child: const Text('OPEN_SHEET'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_SHEET'));
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết phê duyệt'), findsOneWidget);
      expect(find.text('Rau cải ngọt (5.0 kg)'), findsOneWidget);
      expect(find.text('12 Lê Lợi, Q1'), findsOneWidget);
      expect(find.textContaining('14.500.000'), findsNothing);

      await tester.tap(find.text('Hiện mức lương'));
      await tester.pumpAndSettle();
      expect(find.textContaining('14.500.000'), findsOneWidget);

      await tester.ensureVisible(find.text('Phê duyệt'));
      await tester.tap(find.text('Phê duyệt'));
      await tester.pumpAndSettle();
      expect(approved, isTrue);
    });

    testWidgets('showPrincipalMenuDetailSheet displays days, allergyWarnings, medicalNotes, and allergensExcluded', (
      tester,
    ) async {
      final menuBloc = _MockMenuDetailBloc();
      when(() => menuBloc.state).thenReturn(
        const PrincipalMenuDetailState(
          status: LoadStatus.success,
          detail: WeeklyMenuDetail(
            id: 'm1',
            className: 'Khối Mầm',
            schoolYear: '2026-2027',
            weekNumber: 49,
            status: 'pending_approval',
            dietaryType: 'standard',
            createdByName: 'Bếp trưởng Hùng',
            medicalNotes: 'Giảm đường cho bé dị ứng sữa',
            allergensExcluded: ['Đậu phộng'],
            allergyWarnings: [
              MenuAllergyWarningAlert(
                studentName: 'Bé An',
                dishName: 'Cháo tôm',
                allergenMatched: 'Tôm',
                diseaseMatched: '',
                dayOfWeek: 'monday',
                mealType: 'lunch',
                resolved: false,
              ),
            ],
            days: [
              WeeklyMenuDayMeal(
                dayOfWeek: 'monday',
                breakfast: ['Phở gà'],
                lunch: ['Cá hồi sốt cam', 'Canh bí đỏ'],
                totalCalories: 920,
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showPrincipalMenuDetailSheet(
                  context,
                  item: const WeeklyMenuApprovalItem(
                    id: 'm1',
                    className: 'Khối Mầm',
                    schoolYear: '2026-2027',
                    weekNumber: 49,
                    status: 'pending_approval',
                    createdById: 'u-chef',
                    createdByName: 'Bếp trưởng Hùng',
                  ),
                  isSelf: false,
                  busy: false,
                  onApprove: () {},
                  onReturn: () {},
                  bloc: menuBloc,
                ),
                child: const Text('OPEN_MENU'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_MENU'));
      await tester.pumpAndSettle();

      verify(() => menuBloc.add(const MenuDetailLoaded('m1'))).called(1);
      expect(find.textContaining('Cảnh báo dị ứng'), findsOneWidget);
      expect(find.textContaining('Bé An: Cháo tôm (Tôm)'), findsOneWidget);
      expect(find.text('Giảm đường cho bé dị ứng sữa'), findsOneWidget);
      expect(find.text('Đậu phộng'), findsOneWidget);
      expect(find.text('Phở gà'), findsOneWidget);
      expect(find.text('Cá hồi sốt cam, Canh bí đỏ'), findsOneWidget);
    });
  });

  group('PR06 Operational Alerts & PR07 Incident Detail', () {
    testWidgets('PrincipalAlertsSheetContent distinguishes fetch error from empty and filters finance overdue for VP', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Scaffold(
            body: PrincipalAlertsSheetContent(
              isVicePrincipal: true,
              alertsFailure: ServerFailure(message: 'Lỗi tải cảnh báo'),
              alerts: PrincipalAlerts(
                date: '2026-12-03',
                overdueItems: [
                  OverdueAlertItem(
                    id: 'ov-pay',
                    type: 'payroll',
                    typeLabel: 'Bảng lương',
                    title: 'Lương T12',
                    daysOverdue: 5,
                  ),
                  OverdueAlertItem(
                    id: 'ov-leave',
                    type: 'leave',
                    typeLabel: 'Nghỉ phép',
                    title: 'Đơn nghỉ Cô Mai',
                    daysOverdue: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không thể tải dữ liệu cảnh báo'), findsOneWidget);
      expect(find.textContaining('Đơn nghỉ Cô Mai'), findsOneWidget);
      expect(find.textContaining('Lương T12'), findsNothing);
    });

    testWidgets('OpsSecuritySection status filter reveals closed incidents and PR07 sheet shows managementNotes', (
      tester,
    ) async {
      const openInc = SecurityIncidentItem(
        id: 'inc-open',
        incidentDate: '2026-12-03',
        category: 'unauthorized_person',
        severity: 'serious',
        location: 'Cổng chính',
        description: 'Người lạ hỏi vào lớp',
        status: 'open',
        reportedByName: 'Bảo vệ Sơn',
      );
      const closedInc = SecurityIncidentItem(
        id: 'inc-closed',
        incidentDate: '2026-12-02',
        category: 'gate_issue',
        severity: 'normal',
        location: 'Cổng phụ',
        description: 'Đã sửa khóa cổng',
        status: 'closed',
        reportedByName: 'Bảo vệ Minh',
        resolutionNote: 'Thợ khóa đã xử lý xong',
      );

      await tester.pumpWidget(
        _app(
          Scaffold(
            body: SingleChildScrollView(
              child: OpsSecuritySection(
                busy: false,
                incidents: const [openInc, closedInc],
                onAcknowledgeIncident: (_) {},
                onCloseIncident: (_) {},
                onResolveEmergency: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Cổng chính'), findsOneWidget);
      expect(find.textContaining('Cổng phụ'), findsNothing);

      await tester.tap(find.text('Đã đóng (1)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cổng phụ'), findsOneWidget);

      final detailBloc = _MockIncidentDetailBloc();
      when(() => detailBloc.state).thenReturn(
        PrincipalIncidentDetailState(
          incident: SecurityIncidentItem(
            id: 'inc-open',
            incidentDate: '2026-12-03',
            category: 'unauthorized_person',
            severity: 'serious',
            location: 'Cổng chính',
            description: 'Người lạ hỏi vào lớp',
            actionTaken: 'Mời ra khu vực tiếp đón',
            studentName: 'Bé Minh An',
            status: 'in_progress',
            reportedByName: 'Bảo vệ Sơn',
            occurredAt: DateTime.utc(2026, 12, 3, 7, 30),
            managementNotes: const [
              IncidentManagementNote(authorName: 'Cô Thảo', authorRole: 'principal', note: 'Kiểm tra camera cổng'),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showPrincipalIncidentDetailSheet(context, incident: openInc, bloc: detailBloc),
                child: const Text('OPEN_INCIDENT'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_INCIDENT'));
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết sự cố an ninh'), findsOneWidget);
      expect(find.text('Mời ra khu vực tiếp đón'), findsOneWidget);
      expect(find.text('Bé Minh An'), findsOneWidget);
      expect(find.text('Kiểm tra camera cổng'), findsOneWidget);
      expect(find.text('Thêm chỉ đạo quản lý'), findsOneWidget);
    });
  });

  group('PR04, PR08–PR11 Read-Only Executive Drill-Downs', () {
    testWidgets('OpsModuleDrilldownStrip hides Tài chính for Vice Principal', (tester) async {
      await tester.pumpWidget(_app(const Scaffold(body: OpsModuleDrilldownStrip(isVicePrincipal: true))));
      await tester.pumpAndSettle();
      expect(find.text('Điểm danh'), findsOneWidget);
      expect(find.text('Nhân sự'), findsOneWidget);
      expect(find.text('Bếp & Kho'), findsOneWidget);
      expect(find.text('Tài chính'), findsNothing);

      await tester.pumpWidget(_app(const Scaffold(body: OpsModuleDrilldownStrip(isVicePrincipal: false))));
      await tester.pumpAndSettle();
      expect(find.text('Tài chính'), findsOneWidget);
    });

    testWidgets('PR08 attendance sheet loads class exceptions on tap with zero edit controls', (tester) async {
      final bloc = _MockModuleDrilldownBloc();
      const summary = ExecutiveSummary(
        workspaceMode: 'principal',
        selectedMonth: '2026-12',
        today: '2026-12-03',
        actorName: 'Cô Thảo',
        actorPositionLabel: 'Hiệu trưởng',
        campus: 'CS1',
        students: StudentAttendanceOverview(
          totalEnrolled: 25,
          totalClassrooms: 1,
          totalCapacity: 28,
          occupancyRate: 89,
          attendedToday: 23,
          presentToday: 22,
          lateToday: 1,
          excusedAbsentToday: 1,
          unexcusedAbsentToday: 1,
          notCheckedInToday: 0,
          pickedUpToday: 0,
          atSchoolWaitingPickup: 23,
          todayAttendanceRate: 92,
          classesCompletedAttendance: 1,
          classesWithDailyCare: 1,
          byClass: [
            ClassAttendanceSummaryItem(
              classroomId: 'c1',
              className: 'Mầm 1',
              ageGroup: '3-4',
              ageBucket: 'kindergarten',
              homeroomTeacherName: 'Cô Mai',
              enrolled: 25,
              capacity: 28,
              attendedToday: 23,
              presentToday: 22,
              lateToday: 1,
              absentToday: 2,
              notCheckedInToday: 0,
              pickedUpToday: 0,
              waitingPickupToday: 23,
              allergyCount: 1,
              attendanceRate: 92,
              hasDailyCareToday: true,
            ),
          ],
        ),
        hr: HrPayrollOverview(
          totalStaff: 10,
          activeStaffCount: 10,
          checkedInStaffToday: 10,
          lateStaffToday: 0,
          shortageClassCount: 0,
          missingTeacherTotal: 0,
          pendingLeaveCount: 0,
        ),
        boarding: BoardingOverview(
          activeMenuName: 'Tuần 49',
          hasApprovedMenuToday: true,
          plannedMealsToday: 23,
          cookedMealsToday: 23,
          deliveredMealsToday: 23,
          receivedMealsToday: 23,
          mealDiscrepanciesCount: 0,
          storedSamplesCount: 4,
          heldInspectionsCount: 0,
          isSample24hComplete: true,
          allergyStudentCount: 1,
          nearExpiryCount: 0,
        ),
      );
      when(() => bloc.state).thenReturn(
        const PrincipalModuleDrilldownState(
          status: LoadStatus.success,
          detailStatus: LoadStatus.success,
          classAttendance: ClassAttendanceReport(
            classroomId: 'c1',
            className: 'Mầm 1',
            totalStudents: 25,
            present: 22,
            absent: 2,
            late: 1,
            absentPermission: 0,
            details: [
              ClassAttendanceStudentRow(studentId: 's1', studentName: 'Bé Nam', status: 'late', note: 'Kẹt xe'),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showPrincipalAttendanceDrilldownSheet(context, initialSummary: summary, bloc: bloc),
                child: const Text('OPEN_ATT'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_ATT'));
      await tester.pumpAndSettle();

      expect(find.text('Điểm danh toàn trường (Chỉ đọc)'), findsOneWidget);
      await tester.tap(find.text('Mầm 1'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(const ClassAttendanceDetailLoaded(classroomId: 'c1', date: '2026-12-03'))).called(1);
      expect(find.text('Bé Nam'), findsOneWidget);
      expect(find.text('Lưu'), findsNothing);
    });

    testWidgets(
      'PR09 HR, PR10 Finance (VP blocked, zero individual salary), PR11 Kitchen (zero cook/deliver buttons)',
      (tester) async {
        final bloc = _MockModuleDrilldownBloc();
        when(() => bloc.state).thenReturn(
          const PrincipalModuleDrilldownState(
            status: LoadStatus.success,
            month: '2026-12',
            date: '2026-12-03',
            hrStaffing: HrStaffingSnapshot(
              date: '2026-12-03',
              totalClassrooms: 6,
              missingTeacherTotal: 1,
              uncoveredShiftsCount: 0,
              activeReplacementsCount: 0,
              teacherShortages: [
                TeacherShortageAlert(
                  classroomId: 'c1',
                  className: 'Chồi 1',
                  schoolYear: '2026-2027',
                  requiredTeachers: 2,
                  presentTeachers: 1,
                  missingTeachers: 1,
                ),
              ],
            ),
            dailyTimekeeping: DailyTimekeepingSummary(date: '2026-12-03', rows: []),
            accountingSummary: AccountingSummaryReport(
              month: '2026-12',
              period: '12-2026',
              invoiceCount: 50,
              billed: 300000000,
              paidToDate: 260000000,
              remaining: 40000000,
              overdue: 10000000,
              payrollCount: 20,
              payrollTotalNet: 150000000,
              tuitionIncome: 260000000,
              payrollOutflow: 150000000,
              operatingOutflow: 20000000,
              purchaseOutflow: 15000000,
              refundOutflow: 0,
              recordedNet: 75000000,
            ),
            financeDebts: FinanceDebtsReport(
              totalInvoices: 1,
              totalDebt: 4000000,
              overdueDebt: 4000000,
              items: [
                FinanceDebtItem(
                  id: 'd1',
                  studentName: 'Bé Gia Bảo',
                  className: 'Lá 1',
                  period: '12-2026',
                  totalAmount: 5000000,
                  paidAmount: 1000000,
                  remainingAmount: 4000000,
                  status: 'partial',
                  overdue: true,
                ),
              ],
            ),
            kitchenReconciliation: KitchenReconciliationReport(
              dateKey: '2026-12-03',
              plannedTotal: 110,
              cookedTotal: 110,
              deliveredTotal: 110,
              receivedTotal: 110,
              hasVariance: false,
              isClosed: false,
            ),
            inventoryAlerts: InventoryAlertsReport(
              lowStockAlerts: [
                InventoryLowStockItem(
                  ingredientId: 'i1',
                  name: 'Gạo ST25',
                  code: 'GAO',
                  unit: 'kg',
                  currentStock: 5,
                  minStockAlert: 20,
                ),
              ],
            ),
          ),
        );

        // PR09 HR
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (context) => Scaffold(
                body: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => showPrincipalHrDrilldownSheet(context, date: '2026-12-03', bloc: bloc),
                      child: const Text('OPEN_HR'),
                    ),
                    ElevatedButton(
                      onPressed: () => showPrincipalFinanceDrilldownSheet(
                        context,
                        isVicePrincipal: true,
                        month: '2026-12',
                        bloc: bloc,
                      ),
                      child: const Text('OPEN_FIN_VP'),
                    ),
                    ElevatedButton(
                      onPressed: () => showPrincipalFinanceDrilldownSheet(
                        context,
                        isVicePrincipal: false,
                        month: '2026-12',
                        bloc: bloc,
                      ),
                      child: const Text('OPEN_FIN_P'),
                    ),
                    ElevatedButton(
                      onPressed: () => showPrincipalKitchenDrilldownSheet(context, date: '2026-12-03', bloc: bloc),
                      child: const Text('OPEN_KITCHEN'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_HR'));
        await tester.pumpAndSettle();
        expect(find.text('Nhân sự toàn trường (Chỉ đọc)'), findsOneWidget);
        expect(find.text('Thiếu GV: Chồi 1'), findsOneWidget);
        await tester.tap(find.byTooltip('Đóng'));
        await tester.pumpAndSettle();

        // PR10 VP blocked
        await tester.tap(find.text('OPEN_FIN_VP'));
        await tester.pumpAndSettle();
        expect(find.text('Tài chính tổng hợp (Chỉ đọc)'), findsNothing);

        // PR10 Principal read-only, zero individual salary
        await tester.tap(find.text('OPEN_FIN_P'));
        await tester.pumpAndSettle();
        expect(find.text('Tài chính tổng hợp (Chỉ đọc)'), findsOneWidget);
        expect(find.text('Bé Gia Bảo · Lá 1'), findsOneWidget);
        expect(find.textContaining('Lương cá nhân'), findsNothing);
        await tester.tap(find.byTooltip('Đóng'));
        await tester.pumpAndSettle();

        // PR11 Kitchen read-only, zero cook/deliver/close actions
        await tester.tap(find.text('OPEN_KITCHEN'));
        await tester.pumpAndSettle();
        expect(find.text('Dinh dưỡng & Kho bếp (Chỉ đọc)'), findsOneWidget);
        expect(find.text('Tồn kho thấp: Gạo ST25'), findsOneWidget);
        expect(find.text('Nấu xong'), findsNothing);
        expect(find.text('Giao suất'), findsNothing);
        expect(find.text('Chốt ngày bếp'), findsNothing);
      },
    );
  });

  group('PR12 Decision History, PR05/PR13 Reports & PR15 Directive Guard', () {
    testWidgets('PR12 decision history is read-only and hides finance types for VP', (tester) async {
      final bloc = _MockDecisionHistoryBloc();
      final now = DateTime.now();
      when(() => bloc.state).thenReturn(
        PrincipalDecisionHistoryState(
          status: LoadStatus.success,
          records: [
            PrincipalDecisionRecord(
              id: 'r1',
              type: 'payroll',
              title: 'Duyệt lương T12',
              subject: 'Cô Lan',
              actor: 'Cô Thảo',
              status: 'approved',
              at: now,
            ),
            PrincipalDecisionRecord(
              id: 'r2',
              type: 'leave',
              title: 'Duyệt nghỉ phép',
              subject: 'Cô Mai',
              actor: 'Cô Hương',
              status: 'approved',
              at: now,
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showPrincipalDecisionHistorySheet(context, isVicePrincipal: true, bloc: bloc),
                child: const Text('OPEN_HIST'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_HIST'));
      await tester.pumpAndSettle();

      expect(find.text('Lịch sử quyết định (Chỉ đọc)'), findsOneWidget);
      expect(find.textContaining('Cô Mai'), findsOneWidget);
      expect(find.textContaining('Cô Lan'), findsNothing);
      expect(find.text('Lương'), findsNothing);
      expect(find.text('Phê duyệt'), findsNothing);
    });

    testWidgets('PR05/PR13 PrincipalReportsView shows 5 segments, today badge on Servings, and partialFailure banner', (
      tester,
    ) async {
      final reportsBloc = _MockReportsBloc();
      when(() => reportsBloc.state).thenReturn(
        const PrincipalReportsState(
          status: LoadStatus.success,
          isVicePrincipal: false,
          month: '2026-11',
          executiveSegment: ExecutiveReportSegment.servings,
          partialFailure: ServerFailure(message: 'Tải thiếu một phân hệ'),
          dailyServings: DailyServingsReport(
            dateKey: '2026-12-03',
            totalEnrolled: 100,
            totalPresent: 92,
            totalAbsent: 8,
            totalUnmarked: 0,
            totalRecommendedServings: 92,
          ),
        ),
      );

      await tester.pumpWidget(
        _app(
          BlocProvider<PrincipalReportsBloc>.value(
            value: reportsBloc,
            child: const PrincipalReportsView(isVicePrincipal: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tài chính'), findsOneWidget);
      expect(find.text('Chất lượng'), findsOneWidget);
      expect(find.text('Vắng mặt'), findsOneWidget);
      expect(find.text('Suất ăn'), findsOneWidget);
      expect(find.text('An ninh & HR'), findsOneWidget);
      expect(find.textContaining('Ngày suất ăn:'), findsOneWidget);
      expect(find.text('Một phần dữ liệu báo cáo chưa tải được'), findsOneWidget);

      // PR13 Saved Reports hides finance/hr for VP and has zero export button
      final modBloc = _MockModuleDrilldownBloc();
      when(() => modBloc.state).thenReturn(
        const PrincipalModuleDrilldownState(
          status: LoadStatus.success,
          savedReports: [
            SavedReportSummary(
              id: 's1',
              reportType: 'finance',
              period: 'monthly',
              periodValue: '2026-11',
              generatedByName: 'Cô Thảo',
              status: 'published',
            ),
            SavedReportSummary(
              id: 's2',
              reportType: 'academic',
              period: 'monthly',
              periodValue: '2026-11',
              generatedByName: 'Cô Hương',
              status: 'published',
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showPrincipalSavedReportsSheet(context, isVicePrincipal: true, bloc: modBloc),
                child: const Text('OPEN_SAVED'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_SAVED'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Chuyên môn'), findsOneWidget);
      expect(find.textContaining('Tài chính'), findsNothing);
      expect(find.textContaining('Xuất PDF'), findsNothing);
    });

    testWidgets('PR15 directive sheet enforces confirmation dialog with scope and supports Sent history + receipts', (
      tester,
    ) async {
      PrincipalDirectiveDraftMemory.clear();
      final dashBloc = _MockDashboardBloc();
      final histBloc = _MockDirectivesHistoryBloc();
      final dashStream = StreamController<PrincipalDashboardState>.broadcast();
      addTearDown(dashStream.close);
      var dashState = const PrincipalDashboardState();
      when(() => dashBloc.state).thenAnswer((_) => dashState);
      when(() => dashBloc.stream).thenAnswer((_) => dashStream.stream);
      when(() => dashBloc.add(any())).thenAnswer((inv) {
        if (inv.positionalArguments.first is InternalDirectiveSent) {
          dashState = dashState.copyWith(submitStatus: SubmitStatus.success, actionTick: dashState.actionTick + 1);
          dashStream.add(dashState);
        }
      });
      when(() => histBloc.state).thenReturn(
        const PrincipalDirectivesHistoryState(
          status: LoadStatus.success,
          receiptsStatus: LoadStatus.success,
          directives: [
            SentInternalDirective(
              id: 'ann-1',
              category: 'directive',
              priority: 'urgent',
              title: 'Rà soát an toàn cổng',
              message: 'Kiểm tra ngay',
              targetRoles: ['guard'],
              recipientCount: 4,
            ),
          ],
          receipts: DirectiveReceiptsReport(
            announcementId: 'ann-1',
            title: 'Rà soát an toàn cổng',
            total: 4,
            readCount: 3,
            unreadCount: 1,
            readPercent: 75,
            recipients: [DirectiveRecipientReceipt(userId: 'u1', fullName: 'Bảo vệ Sơn', role: 'guard', isRead: true)],
          ),
        ),
      );

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showInternalDirectiveSheet(context, bloc: dashBloc, historyBloc: histBloc),
                child: const Text('OPEN_DIR'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_DIR'));
      await tester.pumpAndSettle();

      // Switch to Lịch họp without picking date/time -> blocks with validation error
      await tester.tap(find.text('Lịch họp'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Họp giao ban');
      await tester.enterText(find.byType(TextField).at(1), 'Toàn thể cán bộ có mặt');
      await tester.ensureVisible(find.text('Tiếp tục & Xác nhận gửi'));
      await tester.tap(find.text('Tiếp tục & Xác nhận gửi'));
      await tester.pumpAndSettle();
      expect(find.text('Vui lòng chọn đầy đủ ngày và giờ họp.'), findsOneWidget);
      verifyNever(() => dashBloc.add(any()));

      // Switch back to Chỉ đạo -> single tap opens confirmation dialog with scope, NOT immediate dispatch!
      await tester.ensureVisible(find.text('Chỉ đạo'));
      await tester.tap(find.text('Chỉ đạo'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tiếp tục & Xác nhận gửi'));
      await tester.tap(find.text('Tiếp tục & Xác nhận gửi'));
      await tester.pumpAndSettle();

      expect(find.text('Xác nhận phát hành thông báo?'), findsOneWidget);
      expect(find.textContaining('Phạm vi gửi (5 bộ phận)'), findsOneWidget);
      verifyNever(() => dashBloc.add(any()));

      await tester.tap(find.text('Xác nhận gửi'));
      await tester.pumpAndSettle();
      verify(() => dashBloc.add(any(that: isA<InternalDirectiveSent>()))).called(1);

      // Re-open and verify Đã gửi tab + receipts drill-down
      await tester.tap(find.text('OPEN_DIR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đã gửi'));
      await tester.pumpAndSettle();

      verify(() => histBloc.add(const SentDirectivesLoaded())).called(1);
      expect(find.text('Rà soát an toàn cổng'), findsOneWidget);

      await tester.tap(find.text('Rà soát an toàn cổng'));
      await tester.pumpAndSettle();
      verify(() => histBloc.add(const DirectiveReceiptsLoaded('ann-1'))).called(1);
      expect(find.text('Bảo vệ Sơn'), findsOneWidget);
    });
  });
}
