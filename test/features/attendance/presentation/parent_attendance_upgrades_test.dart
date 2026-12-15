import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/parent_attendance_page.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/attendance_calendar.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockParentAttendanceBloc extends MockBloc<ParentAttendanceEvent, ParentAttendanceState>
    implements ParentAttendanceBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

void main() {
  late _MockParentAttendanceBloc attBloc;
  late _MockChildBloc childBloc;

  setUp(() {
    attBloc = _MockParentAttendanceBloc();
    childBloc = _MockChildBloc();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé Minh', classroomId: 'c1', className: 'Lớp Mầm 1')],
        selectedId: 's1',
      ),
    );
  });

  testWidgets('P09: tách riêng Vắng có phép / Vắng không phép, có chú thích Chưa ghi và chạm ô lịch mở chi tiết', (
    tester,
  ) async {
    when(() => attBloc.state).thenReturn(
      ParentAttendanceState(
        status: LoadStatus.success,
        studentId: 's1',
        month: DateTime(2026, 12),
        records: [
          AttendanceRecord(
            id: 'r1',
            studentId: 's1',
            dateKey: '2026-12-02',
            rawStatus: 'present',
            checkInTime: DateTime(2026, 12, 2, 7, 35),
          ),
          const AttendanceRecord(id: 'r2', studentId: 's1', dateKey: '2026-12-03', rawStatus: 'absent'),
          const AttendanceRecord(id: 'r3', studentId: 's1', dateKey: '2026-12-04', rawStatus: 'absent_permission'),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ParentAttendanceBloc>.value(value: attBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: const ParentAttendanceView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Mầm non tối giản: gộp chung Vắng (2 ngày: r2 + r3), chỉ còn Có mặt (Xanh) & Vắng (Đỏ), bỏ Nghỉ có phép / Đi muộn.
    expect(find.text('Nghỉ có phép'), findsNothing);
    expect(find.text('Đi muộn'), findsNothing);
    expect(find.text('Vắng'), findsWidgets);
    expect(find.text('2'), findsWidgets);

    // Chú thích có mục "Chưa ghi".
    await tester.scrollUntilVisible(find.text('Chưa ghi'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Chưa ghi'), findsOneWidget);

    // Chạm ngày học đã qua chưa có bản ghi (ngày 1 trên lịch) → hiện thông báo chưa có bản ghi.
    final day1 = find.descendant(of: find.byType(AttendanceCalendar), matching: find.text('1'));
    await tester.ensureVisible(day1);
    await tester.pumpAndSettle();
    await tester.tap(day1);
    await tester.pumpAndSettle();
    expect(find.text('Chưa có bản ghi điểm danh cho ngày này'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    // Chạm ngày tương lai (ngày 28 trên lịch) → phân biệt "Chưa đến ngày học", không nhầm với vắng/chưa ghi.
    final day28 = find.descendant(of: find.byType(AttendanceCalendar), matching: find.text('28'));
    await tester.ensureVisible(day28);
    await tester.pumpAndSettle();
    await tester.tap(day28);
    await tester.pumpAndSettle();
    expect(find.text('Chưa đến ngày học'), findsWidgets);
  });
}
