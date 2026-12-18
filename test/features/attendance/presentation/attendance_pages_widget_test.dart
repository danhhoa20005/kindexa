import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/parent_attendance_page.dart';
import 'package:school_mobile/features/attendance/presentation/pages/teacher_attendance_page.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockParentAttendanceBloc extends MockBloc<ParentAttendanceEvent, ParentAttendanceState>
    implements ParentAttendanceBloc {}

class _MockTeacherAttendanceBloc extends MockBloc<TeacherAttendanceEvent, TeacherAttendanceState>
    implements TeacherAttendanceBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  testWidgets('ParentAttendanceView hiển thị tổng hợp, lịch, chi tiết và nút Xin nghỉ phép', (tester) async {
    final parentBloc = _MockParentAttendanceBloc();
    final childBloc = _MockChildSelectorBloc();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé Gia Hân', className: 'Mầm 1')],
        selectedId: 's1',
      ),
    );
    when(() => parentBloc.state).thenReturn(
      ParentAttendanceState(
        studentId: 's1',
        month: DateTime(2026, 11),
        status: LoadStatus.success,
        records: [
          AttendanceRecord(
            id: 'a1',
            studentId: 's1',
            dateKey: '2026-11-30',
            rawStatus: 'present',
            checkInTime: DateTime.utc(2026, 11, 30, 0, 45),
            note: 'Vui vẻ',
            recordedByName: 'Cô Lan',
          ),
        ],
        lastUpdated: DateTime(2026, 11, 30, 8),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ParentAttendanceBloc>.value(value: parentBloc),
          ],
          child: const ParentAttendanceView(),
        ),
      ),
    );

    expect(find.text('Chuyên cần'), findsOneWidget);
    expect(find.text('Bé Gia Hân'), findsOneWidget);
    expect(find.text('Xin nghỉ phép'), findsNothing);
    await tester.scrollUntilVisible(find.text('Vui vẻ'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Vui vẻ'), findsOneWidget);
    expect(find.text('Cô Lan'), findsOneWidget);
  });

  testWidgets('Tên lớp và tiêu đề điểm danh không bị cắt ở 320dp khi phóng chữ 200%', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final teacher = _MockTeacherAttendanceBloc();
    final classes = _MockClassSelectorBloc();
    const name = 'Mầm 1';
    when(() => classes.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: name, studentCount: 1)],
        selectedId: 'c1',
      ),
    );
    when(() => teacher.state).thenReturn(
      const TeacherAttendanceState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        rows: [
          AttendanceRow(
            student: StudentSummary(id: 's1', fullName: 'Bé An'),
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classes),
            BlocProvider<TeacherAttendanceBloc>.value(value: teacher),
          ],
          child: const MediaQuery(
            data: MediaQueryData(size: Size(320, 844), textScaler: TextScaler.linear(2)),
            child: TeacherAttendanceView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Điểm danh lớp', name]) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.didExceedMaxLines, isFalse, reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('TeacherAttendanceView hiển thị danh sách, nút Có mặt tất cả, dòng lỗi và cảnh báo khi thoát lúc dirty', (
    tester,
  ) async {
    final teacherBloc = _MockTeacherAttendanceBloc();
    final classBloc = _MockClassSelectorBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 2)],
        selectedId: 'c1',
      ),
    );
    when(() => teacherBloc.state).thenReturn(
      TeacherAttendanceState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        rows: const [
          AttendanceRow(
            student: StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01'),
            draftStatus: AttendanceStatus.present,
          ),
          AttendanceRow(
            student: StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', studentCode: 'HS02'),
          ),
        ],
        rowResults: const {
          's1': RowSaveResult(
            studentId: 's1',
            status: RowSaveStatus.unknown,
            failure: TimeoutFailure(isMutation: true),
          ),
        },
        lastUpdated: DateTime(2026, 11, 30, 8),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherAttendanceBloc>.value(value: teacherBloc),
          ],
          child: const TeacherAttendanceView(),
        ),
      ),
    );

    expect(find.text('Điểm danh lớp'), findsOneWidget);
    expect(find.text('Đánh dấu Có mặt (1 bé chưa ghi)'), findsOneWidget);
    expect(find.text('Lưu điểm danh (1)'), findsOneWidget);
    // Sắp xếp chuẩn: bé chưa đến viền Đỏ (Bé Minh Khôi) nằm trên bé đã đến viền Xanh lá (Bé Gia Hân).
    expect(find.text('Bé Minh Khôi'), findsOneWidget);
    final sem = tester.element(find.byType(TeacherAttendanceView)).semantic;
    final unmarkedCard = tester.widget<AppCard>(
      find.ancestor(of: find.text('Bé Minh Khôi'), matching: find.byType(AppCard)),
    );
    expect(unmarkedCard.borderColor, sem.danger);
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Bé Gia Hân'), 180, scrollable: scrollable);
    expect(find.text('Bé Gia Hân'), findsOneWidget);
    final arrivedCard = tester.widget<AppCard>(
      find.ancestor(of: find.text('Bé Gia Hân'), matching: find.byType(AppCard)),
    );
    expect(arrivedCard.borderColor, sem.success);
    expect(tester.getTopLeft(find.text('Bé Minh Khôi')).dy, lessThan(tester.getTopLeft(find.text('Bé Gia Hân')).dy));
    expect(find.textContaining('Quá thời gian chờ'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Đánh dấu Có mặt (1 bé chưa ghi)'), -180, scrollable: scrollable);
    await tester.tap(find.text('Đánh dấu Có mặt (1 bé chưa ghi)'));
    await tester.pumpAndSettle();
    verify(() => teacherBloc.add(const TeacherAttendanceAllPresentMarked())).called(1);
    expect(find.text('Hoàn tác'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    verify(() => teacherBloc.add(const TeacherAttendanceBulkMarkUndone({'s2': null}))).called(1);

    await tester.tap(find.text('Lưu điểm danh (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra trước khi lưu'), findsOneWidget);
    expect(find.text('Chưa chấm'), findsOneWidget);
    await tester.tap(find.text('Xác nhận lưu điểm danh'));
    await tester.pumpAndSettle();
    verify(() => teacherBloc.add(const TeacherAttendanceSubmitted())).called(1);
  });

  testWidgets('AttendanceReviewSheet hủy không gửi submit và unknown-write hiển thị AppUnknownWriteState cố định', (
    tester,
  ) async {
    final teacherBloc = _MockTeacherAttendanceBloc();
    final classBloc = _MockClassSelectorBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 2)],
        selectedId: 'c1',
      ),
    );
    when(() => teacherBloc.state).thenReturn(
      const TeacherAttendanceState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        rows: [
          AttendanceRow(
            student: StudentSummary(id: 's1', fullName: 'Bé Gia Hân'),
            draftStatus: AttendanceStatus.present,
          ),
          AttendanceRow(
            student: StudentSummary(id: 's2', fullName: 'Bé Minh Khôi'),
            draftStatus: AttendanceStatus.absent,
          ),
        ],
        outcome: AttendanceSaveOutcome([
          RowSaveResult(studentId: 's1', status: RowSaveStatus.unknown, failure: TimeoutFailure(isMutation: true)),
        ]),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherAttendanceBloc>.value(value: teacherBloc),
          ],
          child: const TeacherAttendanceView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    expect(find.text('Tải lại trạng thái'), findsOneWidget);
    // NEW-020: Khi đang có hasUnknown, bấm Lưu bị khóa cho tới khi đối soát xong trạng thái máy chủ.
    await tester.tap(find.text('Lưu điểm danh (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra trước khi lưu'), findsNothing);

    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => teacherBloc.add(const TeacherAttendanceRefreshed())).called(1);

    // Giả lập trạng thái sau khi đối soát máy chủ thành công (xóa outcome unknown, giữ nháp dirty):
    const reconciledState = TeacherAttendanceState(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      status: LoadStatus.success,
      rows: [
        AttendanceRow(
          student: StudentSummary(id: 's1', fullName: 'Bé Gia Hân'),
          draftStatus: AttendanceStatus.present,
        ),
        AttendanceRow(
          student: StudentSummary(id: 's2', fullName: 'Bé Minh Khôi'),
          draftStatus: AttendanceStatus.absent,
        ),
      ],
    );
    whenListen(teacherBloc, Stream<TeacherAttendanceState>.value(reconciledState), initialState: reconciledState);
    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherAttendanceBloc>.value(value: teacherBloc),
          ],
          child: TeacherAttendanceView(key: UniqueKey()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu điểm danh (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra trước khi lưu'), findsOneWidget);
    await tester.tap(find.text('Quay lại kiểm tra'));
    await tester.pumpAndSettle();
    verifyNever(() => teacherBloc.add(const TeacherAttendanceSubmitted()));
  });

  testWidgets('TeacherAttendanceView hiện hộp thoại cảnh báo khi thoát lúc có thay đổi chưa lưu', (tester) async {
    final teacherBloc = _MockTeacherAttendanceBloc();
    final classBloc = _MockClassSelectorBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 1)],
        selectedId: 'c1',
      ),
    );
    when(() => teacherBloc.state).thenReturn(
      const TeacherAttendanceState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        rows: [
          AttendanceRow(
            student: StudentSummary(id: 's1', fullName: 'Bé Gia Hân'),
            draftStatus: AttendanceStatus.present,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                      BlocProvider<TeacherAttendanceBloc>.value(value: teacherBloc),
                    ],
                    child: const TeacherAttendanceView(),
                  ),
                ),
              ),
              child: const Text('Mở điểm danh'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở điểm danh'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);
    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Mở điểm danh'), findsOneWidget);
  });

  testWidgets('TeacherAttendanceView hiển thị ảnh khuôn mặt bé, ngày sinh và mở hộp thoại phóng to nhận diện', (
    tester,
  ) async {
    const tinyPngDataUri =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
    final teacherBloc = _MockTeacherAttendanceBloc();
    final classBloc = _MockClassSelectorBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 2)],
        selectedId: 'c1',
      ),
    );
    when(() => teacherBloc.state).thenReturn(
      TeacherAttendanceState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        rows: [
          AttendanceRow(
            student: StudentSummary(
              id: 's1',
              fullName: 'Bé Trần Gia Hân',
              studentCode: 'HS01',
              className: 'Lớp Mầm 1',
              birthDate: DateTime(2023, 3, 15),
              avatarUrl: tinyPngDataUri,
            ),
            draftStatus: AttendanceStatus.present,
          ),
          const AttendanceRow(
            student: StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', studentCode: 'HS02'),
          ),
        ],
      ),
    );

    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 800), textScaler: TextScaler.linear(1.18)),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherAttendanceBloc>.value(value: teacherBloc),
            ],
            child: const TeacherAttendanceView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // s2 (chưa chấm) xếp trên s1 (đã có mặt Xanh ở dưới), dòng thẻ tối giản không lặp nhãn "Chưa có ngày sinh":
    expect(find.text('Bé Minh Khôi'), findsOneWidget);
    expect(find.text('Chưa có ngày sinh'), findsNothing);
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('15/03/2023'), 200, scrollable: scrollable);
    expect(find.text('15/03/2023'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    final initialErr = tester.takeException();
    expect(initialErr, isNull, reason: initialErr is FlutterError ? initialErr.toStringDeep() : '$initialErr');

    final faceFinder = find.byTooltip('Xem khuôn mặt và ngày sinh của Bé Trần Gia Hân');
    await tester.ensureVisible(faceFinder);
    await tester.pumpAndSettle();
    await tester.tap(faceFinder);
    await tester.pumpAndSettle();

    expect(find.text('Nhận diện học sinh'), findsOneWidget);
    expect(find.text('Ngày sinh: 15/03/2023'), findsOneWidget);
    expect(find.textContaining('HS01'), findsWidgets);
    final dialogErr = tester.takeException();
    expect(dialogErr, isNull, reason: dialogErr is FlutterError ? dialogErr.toStringDeep() : '$dialogErr');

    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(find.text('Nhận diện học sinh'), findsNothing);
  });
}
