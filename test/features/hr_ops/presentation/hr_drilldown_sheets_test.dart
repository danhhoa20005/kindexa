import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_drilldown_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_audit_detail_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_timetable_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_audit_detail_sheet.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_audit_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_classroom_staffing_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_daily_attendance_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_employee_form_sheet.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_leave_correction_sheets.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_payroll_detail_sheet.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_payroll_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_shortage_sheet.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_timetable_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStaffingBloc extends MockBloc<HrStaffingEvent, HrStaffingState> implements HrStaffingBloc {}

class _MockPayrollBloc extends MockBloc<HrPayrollCommsEvent, HrPayrollCommsState> implements HrPayrollCommsBloc {}

class _MockTimetableBloc extends MockBloc<HrTimetableEvent, HrTimetableState> implements HrTimetableBloc {}

class _MockAuditDetailBloc extends MockBloc<HrAuditDetailEvent, HrAuditDetailState> implements HrAuditDetailBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const HrAuditCategoryChanged(null));
    registerFallbackValue(const HrTimetableDaySelected('2026-12-03'));
    registerFallbackValue(const HrAuditDetailRequested(source: 'security', id: 'au-1'));
  });

  testWidgets(
    'HR02 + HR03: HrClassroomStaffingTab sắp xếp lớp thiếu lên đầu, hiện duties, tìm kiếm và mở HR03 an toàn',
    (tester) async {
      final staffingBloc = _MockStaffingBloc();
      final state = HrStaffingState(
        date: DateTime(2026, 12, 3),
        status: LoadStatus.success,
        activeEmployees: const [
          HrEmployee(
            id: 'e-1',
            employeeCode: 'GV01',
            fullName: 'Cô Hồng Nhung',
            position: 'teacher',
            payrollRole: 'teacher',
            status: 'active',
            departmentName: 'Tổ Mầm Non',
            idCard: '079095001234',
            bankAccountNumber: '007100999888',
            baseSalary: 9500000,
          ),
        ],
        overview: const StaffingOverview(
          date: '2026-12-03',
          totalClassrooms: 2,
          missingTeacherTotal: 1,
          uncoveredShifts: 1,
          activeReplacements: 0,
          classrooms: [
            ClassroomStaffingItem(
              id: 'c-ok',
              name: 'Lớp Chồi Đủ',
              schoolYear: '2026-2027',
              requiredTeachers: 1,
              teachingWeekdays: [1, 2, 3, 4, 5],
              schoolDay: true,
              presentTeachers: 1,
              missingTeachers: 0,
              quotaStatus: 'sufficient',
            ),
            ClassroomStaffingItem(
              id: 'c-short',
              name: 'Lớp Mầm Thiếu',
              schoolYear: '2026-2027',
              requiredTeachers: 2,
              teachingWeekdays: [1, 2, 3, 4, 5],
              schoolDay: true,
              presentTeachers: 1,
              missingTeachers: 1,
              quotaStatus: 'shortage',
              assigned: [AssignedTeacherRef(employeeId: 'e-1', name: 'Cô Hồng Nhung')],
            ),
          ],
          duties: [
            StaffShiftItem(
              id: 'd-1',
              employeeId: 'e-bep',
              employeeName: 'Cô Bếp Sáng',
              role: 'chef',
              name: 'Ca Bếp Sáng',
              startTime: '06:00',
              endTime: '14:00',
              weekdays: [1, 2, 3, 4, 5],
              validFrom: '2026-12-01',
              validUntil: '2026-12-31',
              uncovered: true,
            ),
          ],
        ),
      );
      when(() => staffingBloc.state).thenReturn(state);

      await tester.pumpWidget(
        _wrap(
          BlocProvider<HrStaffingBloc>.value(
            value: staffingBloc,
            child: Scaffold(
              body: SingleChildScrollView(child: HrClassroomStaffingTab(state: state)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Lớp thiếu GV đứng TRÊN lớp đủ GV
      final shortY = tester.getTopLeft(find.textContaining('Lớp Mầm Thiếu')).dy;
      final okY = tester.getTopLeft(find.textContaining('Lớp Chồi Đủ')).dy;
      expect(shortY, lessThan(okY));
      expect(find.textContaining('Ca Bếp Sáng'), findsOneWidget);

      // Chạm tên GV mở HR03 hồ sơ an toàn (không có CCCD / STK / lương)
      await tester.tap(find.text('Cô Hồng Nhung'));
      await tester.pumpAndSettle();
      expect(find.text('Chế độ bảo vệ quyền riêng tư'), findsOneWidget);
      expect(find.text('079095001234'), findsNothing);
      expect(find.text('007100999888'), findsNothing);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Lọc rỗng hiện AppFilterEmptyState
      await tester.enterText(find.byType(AppSearchBar), 'khong-ton-tai');
      await tester.pumpAndSettle();
      expect(find.byType(AppFilterEmptyState), findsOneWidget);
    },
  );

  testWidgets('HR04 + HR05 + HR08: lọc trạng thái chấm công, mở bản công chỉ xem và mở chi tiết bù công', (
    tester,
  ) async {
    final attState = HrAttendanceState(
      date: DateTime(2026, 12, 3),
      status: LoadStatus.success,
      dailyReport: DailyTimekeepingReport(
        date: '2026-12-03',
        rows: [
          DailyTimekeepingRow(
            employeeId: 'e1',
            employeeName: 'Cô Hoa',
            employeeCode: 'GV01',
            role: 'teacher',
            shiftName: 'Ca sáng',
            shiftStart: '07:00',
            shiftEnd: '17:00',
            scheduledStartTime: '07:00',
            checkInTime: DateTime.utc(2026, 12, 3, 0, 15),
            checkOutTime: DateTime.utc(2026, 12, 3, 10, 5),
            source: 'merged',
            checkInSource: 'biometric',
            checkOutSource: 'manual',
            workingMinutes: 590,
            lateMinutes: 15,
            note: 'Đi muộn do kẹt xe',
            missing: false,
            finalized: true,
          ),
          const DailyTimekeepingRow(
            employeeId: 'e2',
            employeeName: 'Cô Lan',
            employeeCode: 'GV02',
            role: 'teacher',
            missing: true,
          ),
        ],
      ),
      pendingCorrections: [
        PendingCorrectionItem(
          id: 'corr-1',
          employeeName: 'Cô Hoa',
          username: 'gv_hoa',
          workDate: DateTime(2026, 12, 3),
          adjustmentType: 'MISSING_CHECK_OUT',
          requestType: 'DEVICE_FAILURE',
          requestedTime: '17:05',
          version: 2,
          reason: 'Máy chấm công bị treo',
          status: 'PENDING',
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SingleChildScrollView(child: HrDailyAttendanceTab(state: attState)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Lọc trạng thái Chưa chấm chỉ giữ Cô Lan
    await tester.tap(find.widgetWithText(AppFilterChip, 'Chưa chấm'));
    await tester.pumpAndSettle();
    expect(find.text('Cô Lan'), findsOneWidget);

    // Chuyển về Đủ lượt và chạm vào Cô Hoa mở HR05 chỉ xem
    await tester.tap(find.widgetWithText(AppFilterChip, 'Đủ lượt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cô Hoa').first);
    await tester.pumpAndSettle();
    expect(find.text('Bản công chỉ xem đối với HR'), findsOneWidget);
    expect(find.text('07:15 · Máy chấm công'), findsOneWidget);
    expect(find.text('17:05 · Thủ công'), findsOneWidget);
    expect(find.text('Đã chốt công'), findsOneWidget);
    expect(find.text('Đi muộn do kẹt xe'), findsOneWidget);
    expect(find.text('Phê duyệt'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Chạm đơn bù công mở HR08 chỉ xem
    await tester.scrollUntilVisible(
      find.textContaining('Máy chấm công bị treo'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('Máy chấm công bị treo'));
    await tester.pumpAndSettle();
    expect(find.text('Phiên bản v2'), findsOneWidget);
    expect(find.text('Chờ Hiệu trưởng duyệt'), findsWidgets);
    expect(find.text('Phê duyệt'), findsNothing);
    expect(find.text('Từ chối'), findsNothing);
  });

  testWidgets('HR07: showHrLeaveDetailSheet hiển thị workDates, rejectionReason, chỉ xem và không có nút duyệt', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showHrLeaveDetailSheet(
                ctx,
                request: HrLeaveRequestItem(
                  id: 'lr-1',
                  employeeId: 'e1',
                  employeeCode: 'GV01',
                  employeeName: 'Cô Lan',
                  departmentName: 'Tổ Mầm Non',
                  leaveType: 'sick',
                  startDate: DateTime(2026, 12, 3),
                  endDate: DateTime(2026, 12, 4),
                  workDates: const ['2026-12-03', '2026-12-04'],
                  totalDays: 2,
                  reason: 'Sốt cao cần nghỉ dưỡng',
                  status: 'rejected',
                  rejectionReason: 'Cần bổ sung giấy khám bệnh',
                ),
                overview: const LeaveOverviewReport(
                  year: 2026,
                  date: '2026-12-03',
                  missingTeacherTotal: 1,
                  shortageClassroomNames: ['Lớp Mầm 1'],
                ),
              ),
              child: const Text('Mở đơn nghỉ'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở đơn nghỉ'));
    await tester.pumpAndSettle();

    expect(find.text('Quyền duyệt thuộc Hiệu trưởng'), findsOneWidget);
    expect(find.text('Cần bổ sung giấy khám bệnh'), findsOneWidget);
    expect(find.textContaining('Lớp Mầm 1'), findsOneWidget);
    // Không có bất kỳ nút Phê duyệt / Từ chối nào cho vai trò HR (chip trạng thái 'Từ chối' là chỉ xem)
    expect(find.text('Phê duyệt'), findsNothing);
    expect(find.widgetWithText(AppButton, 'Từ chối'), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'Từ chối'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Từ chối'), findsNothing);
    expect(find.widgetWithText(TextButton, 'Từ chối'), findsNothing);
    expect(find.text('Điều động thay thế'), findsNothing);
  });

  testWidgets('HR09 + HR10: showHrShortageSheet và showHrTimetableSheet hiển thị đầy đủ dữ liệu', (tester) async {
    final timetableBloc = _MockTimetableBloc();
    when(() => timetableBloc.state).thenReturn(
      HrTimetableState(
        startDate: DateTime(2026, 12, 3),
        status: LoadStatus.success,
        selectedDateKey: '2026-12-03',
        report: const HrTimetableReport(
          startDate: '2026-12-03',
          daysCount: 7,
          dates: ['2026-12-03'],
          days: [
            HrTimetableDay(
              date: '2026-12-03',
              weekday: 4,
              shortages: 1,
              classrooms: [
                ClassroomStaffingItem(
                  id: 'c1',
                  name: 'Lớp Mầm 1',
                  schoolYear: '2026-2027',
                  requiredTeachers: 2,
                  teachingWeekdays: [1, 2, 3, 4, 5],
                  schoolDay: true,
                  presentTeachers: 1,
                  missingTeachers: 1,
                  quotaStatus: 'shortage',
                ),
              ],
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showHrShortageSheet(
                    ctx,
                    dateKey: '2026-12-03',
                    overview: const StaffingOverview(
                      date: '2026-12-03',
                      totalClassrooms: 1,
                      missingTeacherTotal: 1,
                      uncoveredShifts: 0,
                      activeReplacements: 0,
                      classrooms: [
                        ClassroomStaffingItem(
                          id: 'c1',
                          name: 'Lớp Mầm 1',
                          schoolYear: '2026-2027',
                          requiredTeachers: 2,
                          teachingWeekdays: [1, 2, 3, 4, 5],
                          schoolDay: true,
                          presentTeachers: 1,
                          missingTeachers: 1,
                          quotaStatus: 'shortage',
                        ),
                      ],
                    ),
                    employees: const [
                      HrEmployee(
                        id: 'e1',
                        employeeCode: 'GV01',
                        fullName: 'Cô A',
                        position: 'teacher',
                        payrollRole: 'teacher',
                        status: 'active',
                      ),
                      HrEmployee(
                        id: 'e2',
                        employeeCode: 'GV02',
                        fullName: 'Cô B',
                        position: 'teacher',
                        payrollRole: 'teacher',
                        status: 'active',
                      ),
                    ],
                    onCreateReplacement: (_) {},
                  ),
                  child: const Text('Mở HR09'),
                ),
                ElevatedButton(
                  onPressed: () => showHrTimetableSheet(ctx, bloc: timetableBloc),
                  child: const Text('Mở HR10'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở HR09'));
    await tester.pumpAndSettle();
    expect(find.text('Lớp thiếu giáo viên'), findsOneWidget);
    expect(find.text('Điều động thay thế'), findsWidgets);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở HR10'));
    await tester.pumpAndSettle();
    expect(find.text('Lịch nhiều ngày chỉ xem trên di động'), findsOneWidget);
    expect(find.text('Lớp Mầm 1'), findsOneWidget);
  });

  testWidgets('HR12 + HR13: chi tiết ngoại lệ lương (PrivacyMask, chỉ xem) & nhật ký diff before/after', (
    tester,
  ) async {
    final payrollBloc = _MockPayrollBloc();
    final auditDetailBloc = _MockAuditDetailBloc();
    const flaggedEntry = HrPayrollEntry(
      id: 'pr-1',
      employeeId: 'e1',
      employeeCode: 'GV01',
      employeeName: 'Cô Hồng Nhung',
      position: 'teacher',
      payrollRole: 'teacher',
      month: 12,
      year: 2026,
      baseSalary: 500000,
      standardWorkDays: 26,
      actualWorkDays: 25,
      paidLeaveDays: 1,
      unpaidLeaveDays: 0,
      grossSalary: 1200000,
      netSalary: 0,
      insuranceDeduction: 800000,
      deductionShortfall: 200000,
      insuranceConfirmed: false,
      status: 'draft',
    );
    const payrollState = HrPayrollCommsState(
      month: HrPayrollMonth(year: 2026, month: 12),
      status: LoadStatus.success,
      salaryRevealed: false,
      payrollReport: HrPayrollReport(totalEmployees: 1, totalNet: 0, salaryReviewCount: 1, payrolls: [flaggedEntry]),
      auditRows: [
        HrAuditEntry(
          id: 'au-1',
          source: 'security',
          category: 'leave',
          operation: 'change',
          action: 'EMPLOYEE_LEAVE_APPROVED',
          actorName: 'Cô Hiệu Trưởng',
          actorRole: 'principal',
          changes: ['status'],
        ),
        HrAuditEntry(
          id: 'au-2',
          source: 'payroll',
          category: 'payroll',
          operation: 'change',
          action: 'PAYROLL_UPDATED',
          actorName: 'Kế toán',
          actorRole: 'accountant',
        ),
      ],
    );
    when(() => payrollBloc.state).thenReturn(payrollState);
    when(() => auditDetailBloc.state).thenReturn(
      const HrAuditDetailState(
        detailStatus: LoadStatus.success,
        detail: HrAuditDetail(
          id: 'au-1',
          source: 'security',
          category: 'leave',
          operation: 'change',
          action: 'EMPLOYEE_LEAVE_APPROVED',
          actorName: 'Cô Hiệu Trưởng',
          actorRole: 'principal',
          changes: [HrAuditChangeField(field: 'status', beforeValue: 'pending', afterValue: 'approved')],
        ),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrPayrollCommsBloc>.value(
          value: payrollBloc,
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const HrPayrollTab(state: payrollState),
                  const HrAuditTab(state: payrollState),
                  Builder(
                    builder: (ctx) => ElevatedButton(
                      onPressed: () => showHrPayrollExceptionDetailSheet(
                        ctx,
                        entry: flaggedEntry,
                        revealed: false,
                        flaggedEntries: const [flaggedEntry],
                      ),
                      child: const Text('Mở HR12'),
                    ),
                  ),
                  Builder(
                    builder: (ctx) => ElevatedButton(
                      onPressed: () =>
                          showHrAuditDetailSheet(ctx, entry: payrollState.auditRows.first, bloc: auditDetailBloc),
                      child: const Text('Mở HR13'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Bảng công tháng hiển thị thông báo tách quyền và mở HR12 chỉ xem
    expect(find.text('Tách quyền Bảng công & Lương'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mở HR12'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Mở HR12'));
    await tester.pumpAndSettle();
    expect(find.text('Chỉ xem đối với Nhân sự (HR)'), findsOneWidget);
    expect(find.textContaining('Lương cơ bản thấp bất thường'), findsOneWidget);
    expect(find.textContaining('Tổng khấu trừ vượt lương gộp'), findsOneWidget);
    expect(find.textContaining('Chưa xác nhận căn cứ bảo hiểm'), findsOneWidget);
    expect(find.textContaining('***.***.*** ₫'), findsWidgets);
    expect(find.text('Phê duyệt'), findsNothing);
    expect(find.text('Xác nhận bảng lương'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Bộ lọc preset "Duyệt nghỉ & Công" chỉ giữ bản ghi leave/timekeeping
    await tester.scrollUntilVisible(find.text('Duyệt nghỉ & Công'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Duyệt nghỉ & Công'));
    await tester.pumpAndSettle();
    expect(find.text('EMPLOYEE_LEAVE_APPROVED'), findsOneWidget);
    expect(find.text('PAYROLL_UPDATED'), findsNothing);

    // Mở chi tiết diff before -> after (HR13)
    await tester.scrollUntilVisible(find.text('Mở HR13'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Mở HR13'));
    await tester.pumpAndSettle();
    expect(find.text('Nhật ký bất biến · Chỉ xem'), findsOneWidget);
    expect(find.text('pending'), findsOneWidget);
    expect(find.text('approved'), findsOneWidget);
  });

  testWidgets('F-26 P0-1: showHrEmployeeFormSheet yêu cầu xác nhận khi lương < 1.000.000 và chặn đóng nhầm khi bẩn', (
    tester,
  ) async {
    EmployeeDraftInput? submitted;

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () async {
                submitted = await showHrEmployeeFormSheet(ctx, departments: const []);
              },
              child: const Text('Mở form nhân sự'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở form nhân sự'));
    await tester.pumpAndSettle();

    // Nhập họ tên + lương cơ bản bất thường 500000
    await tester.enterText(find.widgetWithText(TextField, 'Họ và tên *'), 'Cô Minh Thư');
    final salaryField = find.widgetWithText(TextField, 'Lương cơ bản tháng (VNĐ)');
    await tester.ensureVisible(salaryField);
    await tester.pumpAndSettle();
    await tester.enterText(salaryField, '500000');

    final submitBtn = find.text('Tạo hồ sơ');
    await tester.ensureVisible(submitBtn);
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // Phải mở hộp thoại cảnh báo lương thấp, hủy thì KHÔNG đóng sheet và KHÔNG submit
    expect(find.text('Lương CB thấp'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(submitted, isNull);
    expect(find.text('Tạo hồ sơ'), findsOneWidget);

    // Thử quay lại khi form đã chỉnh sửa -> phải mở xác nhận hủy thay đổi (FormGuardScope)
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo hồ sơ'), findsOneWidget);

    // Bấm lưu lần 2 và xác nhận lương thấp -> submit với lowMonthlySalaryConfirmed = true
    await tester.ensureVisible(submitBtn);
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    expect(submitted!.baseSalary, 500000);
    expect(submitted!.lowMonthlySalaryConfirmed, isTrue);
  });
}
