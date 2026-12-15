import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/attendance_calendar.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/teacher_attendance_row_card.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
  });

  group('HN9-009 Attendance SemanticsAction.tap accessibility', () {
    testWidgets('AttendanceCalendar phát SemanticsAction.tap đúng 1 lần khi có onDayTap và gỡ bỏ khi chỉ đọc', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        final tappedDays = <DateTime>[];
        final targetDay = DateTime(2026, 12, 9);
        final targetPattern = RegExp('^${RegExp.escape(Formatters.date(targetDay))}:');

        await tester.pumpWidget(
          _wrap(
            AttendanceCalendar(
              month: DateTime(2026, 12),
              todayKey: '2026-12-10',
              byDateKey: const {
                '2026-12-09': AttendanceRecord(
                  id: 'att-1',
                  studentId: 's-1',
                  dateKey: '2026-12-09',
                  rawStatus: 'present',
                ),
              },
              onDayTap: tappedDays.add,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final dayFinder = find.bySemanticsLabel(targetPattern);
        final daySem = find.semantics.byLabel(targetPattern);
        expect(dayFinder, findsOneWidget);
        expect(daySem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

        // Thực thi qua dịch vụ trình đọc màn hình → gọi đúng 1 lần.
        tester.semantics.performAction(daySem, SemanticsAction.tap);
        await tester.pumpAndSettle();
        expect(tappedDays, [targetDay]);

        // Chạm cảm ứng trực tiếp → gọi đúng 1 lần (không double-fire).
        await tester.tap(dayFinder);
        await tester.pumpAndSettle();
        expect(tappedDays, [targetDay, targetDay]);

        // Khi onDayTap == null, ô lịch không phơi bày SemanticsAction.tap.
        await tester.pumpWidget(
          _wrap(AttendanceCalendar(month: DateTime(2026, 12), todayKey: '2026-12-10', byDateKey: const {})),
        );
        await tester.pumpAndSettle();
        expect(daySem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets(
      'TeacherAttendanceRowCard cung cấp SemanticsAction.tap cho ảnh nhận diện trẻ và 4 nút trạng thái khi enabled, gỡ bỏ khi disabled',
      (tester) async {
        final semanticsHandle = tester.ensureSemantics();
        try {
          final selectedStatuses = <AttendanceStatus>[];
          var enabled = true;
          const student = StudentSummary(id: 's-1', fullName: 'Bé Gia Hân', studentCode: 'HS01');

          late StateSetter updateState;
          await tester.pumpWidget(
            _wrap(
              StatefulBuilder(
                builder: (context, setState) {
                  updateState = setState;
                  return TeacherAttendanceRowCard(
                    row: const AttendanceRow(student: student, draftStatus: AttendanceStatus.present),
                    enabled: enabled,
                    onStatusSelected: selectedStatuses.add,
                    onEditNote: () {},
                  );
                },
              ),
            ),
          );
          await tester.pumpAndSettle();

          final l10n = AppLocalizations.of(tester.element(find.byType(TeacherAttendanceRowCard)));

          // 1. Khung ảnh nhận diện trẻ (_ChildFaceBadge) hỗ trợ cả SemanticsAction.tap lẫn chạm trực tiếp.
          final faceLabel = l10n.attendanceViewChildIdentity(student.fullName);
          final faceFinder = find.bySemanticsLabel(faceLabel);
          final faceSem = find.semantics.byLabel(faceLabel);
          expect(faceSem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

          tester.semantics.performAction(faceSem, SemanticsAction.tap);
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          Navigator.of(tester.element(find.byType(Dialog))).pop();
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsNothing);

          await tester.tap(faceFinder);
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          Navigator.of(tester.element(find.byType(Dialog))).pop();
          await tester.pumpAndSettle();

          // 2. Chỉ có 2 nút trạng thái mầm non (Có mặt / Vắng) khi enabled == true (bỏ Đi muộn & Xin phép):
          expect(find.bySemanticsLabel('Bé Gia Hân, ${l10n.statusLate}'), findsNothing);
          expect(find.bySemanticsLabel('Bé Gia Hân, ${l10n.statusAbsentPermission}'), findsNothing);
          final presentLabel = 'Bé Gia Hân, ${l10n.statusPresent}';
          final absentLabel = 'Bé Gia Hân, ${l10n.statusAbsent}';
          final absentFinder = find.bySemanticsLabel(absentLabel);
          final presentSem = find.semantics.byLabel(presentLabel);
          final absentSem = find.semantics.byLabel(absentLabel);

          final presentData = presentSem.evaluate().single.getSemanticsData();
          final absentData = absentSem.evaluate().single.getSemanticsData();
          expect(presentData.hasAction(SemanticsAction.tap), isTrue);
          expect(presentData.flagsCollection.isSelected, Tristate.isTrue);
          expect(absentData.hasAction(SemanticsAction.tap), isTrue);
          expect(absentData.flagsCollection.isSelected, Tristate.isFalse);

          // Kích hoạt SemanticsAction.tap → đúng 1 lần.
          tester.semantics.performAction(absentSem, SemanticsAction.tap);
          await tester.pumpAndSettle();
          expect(selectedStatuses, [AttendanceStatus.absent]);

          // Chạm cảm ứng → đúng 1 lần (không gọi lặp).
          await tester.tap(absentFinder);
          await tester.pumpAndSettle();
          expect(selectedStatuses, [AttendanceStatus.absent, AttendanceStatus.absent]);

          // 3. Khi enabled == false → gỡ bỏ SemanticsAction.tap trên toàn bộ _StatusOption, 0 lần gọi thêm.
          updateState(() => enabled = false);
          await tester.pumpAndSettle();
          expect(presentSem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
          expect(absentSem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);

          await tester.tap(absentFinder, warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(selectedStatuses.length, 2);
        } finally {
          semanticsHandle.dispose();
        }
      },
    );
  });
}
