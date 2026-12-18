import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/staff_leave_form_page.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/internal_notices_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_staffing_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/internal_notices_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/schedule_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/timekeeping_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/timesheets_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/widgets/correction_request_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockTimekeepingBloc extends MockBloc<MyTimekeepingEvent, MyTimekeepingState> implements MyTimekeepingBloc {}

class _MockStaffingBloc extends MockBloc<MyStaffingEvent, MyStaffingState> implements MyStaffingBloc {}

class _MockTimesheetsBloc extends MockBloc<MyTimesheetsEvent, MyTimesheetsState> implements MyTimesheetsBloc {}

class _MockNoticesBloc extends MockBloc<InternalNoticesEvent, InternalNoticesState> implements InternalNoticesBloc {}

class _MockStaffLeaveFormBloc extends MockBloc<StaffLeaveFormEvent, StaffLeaveFormState>
    implements StaffLeaveFormBloc {}

Widget _app(Widget home) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: home,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    registerFallbackValue(MyStaffingLoaded(DateTime(2026, 11, 30)));
    registerFallbackValue(const TimekeepingAdjustmentSubmitted(id: 'a1', version: 1));
    registerFallbackValue(const TimekeepingAdjustmentCancelled(id: 'a1', version: 1));
    registerFallbackValue(
      const TimekeepingCorrectionSubmitted(
        CorrectionRequestInput(
          workDate: '2026-12-05',
          adjustmentType: 'MISSING_CHECK_IN',
          requestedTime: '07:30',
          reason: 'Quên quẹt vân tay',
        ),
      ),
    );
  });

  testWidgets('Giáo viên có thể tải lại sau khi mất kết nối ở 320 px, chữ 200%', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final bloc = _MockTimekeepingBloc();
    when(() => bloc.state).thenReturn(
      const MyTimekeepingState(
        status: LoadStatus.success,
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
      ),
    );
    await tester.pumpWidget(_app(BlocProvider<MyTimekeepingBloc>.value(value: bloc, child: const TimekeepingView())));
    await tester.pumpAndSettle();
    final retry = find.text('Tải lại trạng thái');
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(retry);
    verify(() => bloc.add(const MyTimekeepingRefreshed())).called(1);
  });

  testWidgets('TimekeepingView hiển thị lịch sử chấm công, chạm mở Chi tiết ngày công và lối tắt bù công', (
    tester,
  ) async {
    final bloc = _MockTimekeepingBloc();
    when(() => bloc.state).thenReturn(
      MyTimekeepingState(
        status: LoadStatus.success,
        data: MyTimekeepingData(
          records: [
            TimekeepingRecord(
              id: 'r1',
              workDate: DateTime(2026, 11, 28),
              checkInTime: DateTime.utc(2026, 11, 28, 0, 35),
              workday: 0.5,
              status: 'incomplete',
              lateMinutes: 5,
              shift: const TimekeepingShiftInfo(name: 'Ca sáng', startTime: '07:30', endTime: '17:00'),
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyTimekeepingBloc>.value(value: bloc, child: const TimekeepingView())));
    await tester.pumpAndSettle();

    expect(find.text('Chấm công của tôi'), findsOneWidget);
    expect(find.textContaining('Ca sáng'), findsOneWidget);
    expect(find.text('Gửi điều chỉnh công'), findsOneWidget);

    // Chạm dòng ngày công → mở bottom sheet Chi tiết ngày công + cảnh báo thiếu giờ ra + nút Giải trình.
    await tester.tap(find.textContaining('Ca sáng'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chi tiết ngày công —'), findsOneWidget);
    expect(find.text('Phát hiện thiếu giờ vào/ra hoặc sai lệch công — có thể gửi giải trình bù công.'), findsOneWidget);
    expect(find.text('Giải trình / Bù công ngày này'), findsOneWidget);
  });

  testWidgets('STT 78: Tab Điều chỉnh hiện đối chiếu giờ cũ vs mới, nút DRAFT/PENDING và ẩn nút khi APPROVED', (
    tester,
  ) async {
    final bloc = _MockTimekeepingBloc();
    when(() => bloc.state).thenReturn(
      MyTimekeepingState(
        status: LoadStatus.success,
        data: MyTimekeepingData(
          records: [
            TimekeepingRecord(
              id: 'r1',
              workDate: DateTime(2026, 11, 28),
              checkInTime: DateTime.utc(2026, 11, 28, 0, 45),
              status: 'present',
            ),
          ],
        ),
        adjustments: [
          AttendanceAdjustmentItem(
            id: 'adj-draft',
            workDate: DateTime(2026, 11, 28),
            adjustmentType: 'MISSING_CHECK_IN',
            requestedTime: '07:30',
            reason: 'Quên quẹt vân tay',
            status: 'DRAFT',
            version: 1,
          ),
          AttendanceAdjustmentItem(
            id: 'adj-approved',
            workDate: DateTime(2026, 11, 27),
            adjustmentType: 'MISSING_CHECK_OUT',
            requestedTime: '17:00',
            reason: 'Đã duyệt xong',
            status: 'APPROVED',
            version: 2,
          ),
        ],
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyTimekeepingBloc>.value(value: bloc, child: const TimekeepingView())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Điều chỉnh'));
    await tester.pumpAndSettle();

    expect(find.text('Đơn điều chỉnh / bù công'), findsOneWidget);
    expect(find.text('Giờ ghi nhận cũ: 07:45 → Đề nghị sửa: 07:30'), findsOneWidget);
    expect(find.text('Bản nháp'), findsOneWidget);
    // Chỉ có 1 bộ nút thao tác cho đơn DRAFT, đơn APPROVED hoàn toàn ẩn nút!
    expect(find.text('Gửi duyệt'), findsOneWidget);
    expect(find.text('Sửa đơn'), findsOneWidget);
    expect(find.text('Hủy đơn'), findsOneWidget);

    await tester.tap(find.text('Gửi duyệt'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const TimekeepingAdjustmentSubmitted(id: 'adj-draft', version: 1))).called(1);
  });

  testWidgets('ScheduleView hiển thị điều hướng tuần, nhãn dạy chính/dạy thay, chi tiết ca và thông báo nội bộ', (
    tester,
  ) async {
    final bloc = _MockStaffingBloc();
    when(() => bloc.state).thenReturn(
      MyStaffingState(
        status: LoadStatus.success,
        selectedDate: DateTime(2026, 11, 30),
        data: const MyStaffingData(
          date: '2026-11-30',
          classrooms: [
            StaffingClassroom(id: 'c1', name: 'Lớp Mầm 1', assignedNames: ['Cô Mai']),
            StaffingClassroom(id: 'c2', name: 'Lớp Chồi 2', isCovering: true),
          ],
        ),
        notices: const [
          InternalNotice(id: 'n1', title: 'Thông báo họp chuyên môn', message: 'Chiều Thứ Sáu lúc 16:30'),
        ],
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyStaffingBloc>.value(value: bloc, child: const ScheduleView())));
    await tester.pumpAndSettle();

    expect(find.text('Tuần trước'), findsOneWidget);
    expect(find.text('Tuần sau'), findsOneWidget);
    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.text('Cô Mai'), findsOneWidget);
    expect(find.text('Lịch dạy chính'), findsOneWidget);
    expect(find.text('Lịch dạy thay'), findsOneWidget);
    final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Thông báo nội bộ nhà trường'), 200, scrollable: listScrollable);
    expect(find.text('Thông báo nội bộ nhà trường'), findsOneWidget);
    expect(find.text('Thông báo họp chuyên môn'), findsOneWidget);

    // Chạm vào lớp để mở sheet Chi tiết ca làm & phân công.
    await tester.scrollUntilVisible(find.text('Lớp Mầm 1'), -200, scrollable: listScrollable);
    await tester.ensureVisible(find.text('Lớp Mầm 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lớp Mầm 1'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết ca làm & phân công'), findsOneWidget);
  });

  testWidgets('TimesheetsView hiển thị nút xác nhận và phản hồi cho bảng công pending', (tester) async {
    final bloc = _MockTimesheetsBloc();
    when(() => bloc.state).thenReturn(
      const MyTimesheetsState(
        status: LoadStatus.success,
        items: [MonthlyTimesheet(id: 'ts1', period: '2026-10', totalWorkdays: 26, status: 'pending', version: 0)],
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyTimesheetsBloc>.value(value: bloc, child: const TimesheetsView())));
    await tester.pumpAndSettle();

    expect(find.text('Kỳ công 10/2026'), findsOneWidget);
    expect(find.text('Xác nhận đúng'), findsOneWidget);
    expect(find.text('Phản hồi sai lệch'), findsOneWidget);
  });

  testWidgets('InternalNoticesView hiển thị thông báo nội bộ và badge khẩn', (tester) async {
    final bloc = _MockNoticesBloc();
    when(() => bloc.state).thenReturn(
      const InternalNoticesState(
        status: LoadStatus.success,
        items: [
          InternalNotice(
            id: 'n1',
            title: 'Họp đầu tuần',
            message: 'Mời giáo viên họp lúc 12:15',
            category: 'meeting',
            priority: 'urgent',
            location: 'Phòng Hội đồng',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _app(BlocProvider<InternalNoticesBloc>.value(value: bloc, child: const InternalNoticesView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Họp đầu tuần'), findsOneWidget);
    expect(find.text('Khẩn'), findsOneWidget);
    expect(find.text('Phòng Hội đồng'), findsOneWidget);
  });

  testWidgets('DATA-03: TimekeepingView hiển thị đúng chip trạng thái absent/unknown, không báo xanh 1 công', (
    tester,
  ) async {
    final bloc = _MockTimekeepingBloc();
    when(() => bloc.state).thenReturn(
      MyTimekeepingState(
        status: LoadStatus.success,
        data: MyTimekeepingData(
          records: [
            TimekeepingRecord(id: 'r-abs', workDate: DateTime(2026, 11, 28), workday: 0, status: 'absent'),
            TimekeepingRecord(id: 'r-unk', workDate: DateTime(2026, 11, 29), workday: 0, status: 'weird_status'),
          ],
        ),
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyTimekeepingBloc>.value(value: bloc, child: const TimekeepingView())));
    await tester.pumpAndSettle();

    expect(find.text('Vắng'), findsOneWidget);
    expect(find.text('Không xác định'), findsOneWidget);
    expect(find.text('1 công'), findsNothing);
  });

  testWidgets('C-07: ScheduleView lọc ca làm việc theo weekdays (ẩn ca Thứ 2–Thứ 6 vào Thứ Bảy/Chủ Nhật)', (
    tester,
  ) async {
    final bloc = _MockStaffingBloc();
    const weekdayShift = StaffingShift(
      id: 'sh-mon-fri',
      name: 'Ca hành chính T2-T6',
      startTime: '07:30',
      endTime: '17:00',
      weekdays: [1, 2, 3, 4, 5],
    );

    // Thứ Hai (2026-11-30, weekday % 7 == 1) -> hiển thị ca.
    when(() => bloc.state).thenReturn(
      MyStaffingState(
        status: LoadStatus.success,
        selectedDate: DateTime(2026, 11, 30),
        data: const MyStaffingData(date: '2026-11-30', shifts: [weekdayShift]),
      ),
    );
    await tester.pumpWidget(_app(BlocProvider<MyStaffingBloc>.value(value: bloc, child: const ScheduleView())));
    await tester.pumpAndSettle();
    expect(find.text('Ca hành chính T2-T6'), findsOneWidget);

    // Thứ Bảy (2026-12-05, weekday % 7 == 6) -> ẩn ca T2-T6!
    when(() => bloc.state).thenReturn(
      MyStaffingState(
        status: LoadStatus.success,
        selectedDate: DateTime(2026, 12, 5),
        data: const MyStaffingData(date: '2026-12-05', shifts: [weekdayShift]),
      ),
    );
    await tester.pumpWidget(
      _app(
        KeyedSubtree(
          key: const ValueKey('sat'),
          child: BlocProvider<MyStaffingBloc>.value(value: bloc, child: const ScheduleView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ca hành chính T2-T6'), findsNothing);

    // Chủ Nhật (2026-12-06, weekday % 7 == 0) -> ẩn ca T2-T6!
    when(() => bloc.state).thenReturn(
      MyStaffingState(
        status: LoadStatus.success,
        selectedDate: DateTime(2026, 12, 6),
        data: const MyStaffingData(date: '2026-12-06', shifts: [weekdayShift]),
      ),
    );
    await tester.pumpWidget(
      _app(
        KeyedSubtree(
          key: const ValueKey('sun'),
          child: BlocProvider<MyStaffingBloc>.value(value: bloc, child: const ScheduleView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ca hành chính T2-T6'), findsNothing);
  });

  testWidgets(
    'C-02: TimekeepingView, CorrectionRequestSheet, TimesheetsView và StaffLeaveFormView hiện AppUnknownWriteState khi timeout/mất mạng',
    (tester) async {
      // 1. TimekeepingView
      final tkBloc = _MockTimekeepingBloc();
      when(() => tkBloc.state).thenReturn(
        const MyTimekeepingState(
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: TimeoutFailure(isMutation: true),
        ),
      );
      await tester.pumpWidget(
        _app(BlocProvider<MyTimekeepingBloc>.value(value: tkBloc, child: const TimekeepingView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      await tester.tap(find.text('Tải lại trạng thái'));
      await tester.pumpAndSettle();
      verify(() => tkBloc.add(const MyTimekeepingRefreshed())).called(1);

      // 2. CorrectionRequestSheet
      final sheetController = StreamController<MyTimekeepingState>.broadcast();
      addTearDown(sheetController.close);
      const idleTkState = MyTimekeepingState(status: LoadStatus.success);
      whenListen(tkBloc, sheetController.stream, initialState: idleTkState);
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showCorrectionRequestSheet(ctx, bloc: tkBloc),
                child: const Text('OPEN_CORR'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_CORR'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Quên chấm công buổi sáng');
      await tester.tap(find.text('Gửi'));
      await tester.pump();
      sheetController.add(
        idleTkState.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const NetworkFailure()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      Navigator.of(tester.element(find.byType(AppUnknownWriteState))).pop();
      await tester.pumpAndSettle();

      // 3. TimesheetsView
      final tsBloc = _MockTimesheetsBloc();
      when(() => tsBloc.state).thenReturn(
        const MyTimesheetsState(
          status: LoadStatus.success,
          items: [MonthlyTimesheet(id: 'ts1', period: '2026-10', totalWorkdays: 26, status: 'pending', version: 0)],
          respondStatus: SubmitStatus.failure,
          respondFailure: TimeoutFailure(isMutation: true),
        ),
      );
      await tester.pumpWidget(_app(BlocProvider<MyTimesheetsBloc>.value(value: tsBloc, child: const TimesheetsView())));
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      await tester.tap(find.text('Tải lại trạng thái'));
      await tester.pumpAndSettle();
      verify(() => tsBloc.add(const MyTimesheetsRefreshed())).called(1);

      // 4. StaffLeaveFormView
      final leaveBloc = _MockStaffLeaveFormBloc();
      when(() => leaveBloc.state).thenReturn(
        const StaffLeaveFormState(
          employeeStatus: LoadStatus.success,
          employee: StaffEmployeeInfo(id: 'e1', fullName: 'Cô Mai'),
          submitStatus: SubmitStatus.failure,
          submitFailure: NetworkFailure(),
        ),
      );
      await tester.pumpWidget(
        _app(BlocProvider<StaffLeaveFormBloc>.value(value: leaveBloc, child: const StaffLeaveFormView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      await tester.tap(find.text('Tải lại trạng thái'));
      await tester.pumpAndSettle();
      verify(() => leaveBloc.add(const StaffLeaveFormUnknownCleared())).called(1);
    },
  );
}
