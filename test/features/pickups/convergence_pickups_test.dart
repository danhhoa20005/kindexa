import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/create_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/parent_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockCreatePickupBloc extends MockBloc<CreatePickupEvent, CreatePickupState> implements CreatePickupBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

const _childA = StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Lớp Mầm 1');
const _childB = StudentSummary(id: 's2', fullName: 'Bé Bình', classroomId: 'c2', className: 'Lớp Chồi 1');

void main() {
  setUpAll(() {
    registerFallbackValue(const CreatePickupStarted(studentId: 's1'));
    registerFallbackValue(const CreatePickupReset());
    registerFallbackValue(const ParentPickupRefreshed());
  });

  testWidgets('B-01: CreatePickupView đổi con xóa ghi chú, tải lại danh sách đón và chặn mở preview lệch con', (
    tester,
  ) async {
    final childController = StreamController<ChildSelectorState>.broadcast();
    addTearDown(childController.close);

    final childBloc = _MockChildBloc();
    final createBloc = _MockCreatePickupBloc();

    const initialChildState = ChildSelectorState(
      status: LoadStatus.success,
      children: [_childA, _childB],
      selectedId: 's1',
    );
    whenListen(childBloc, childController.stream, initialState: initialChildState);
    when(() => createBloc.state).thenReturn(
      const CreatePickupState(
        studentId: 's1',
        loadStatus: LoadStatus.success,
        pickers: [AuthorizedPicker(id: 'pk1', fullName: 'Ông Nội An', relationship: 'Ông nội', phone: '0901111111')],
        selectedPickerId: 'pk1',
        pickupDate: '2026-12-05',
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
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<CreatePickupBloc>.value(value: createBloc),
          ],
          child: const CreatePickupView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.byType(TextField), 200, scrollable: find.byType(Scrollable).first);
    await tester.enterText(find.byType(TextField), 'Đón sớm 16h');
    await tester.pump();
    expect(find.text('Đón sớm 16h'), findsOneWidget);
    clearInteractions(createBloc);

    // Chuyển sang Bé B trong khi state của CreatePickupBloc vẫn đang giữ s1 (chưa kịp chuyển).
    const switchedChildState = ChildSelectorState(
      status: LoadStatus.success,
      children: [_childA, _childB],
      selectedId: 's2',
    );
    when(() => childBloc.state).thenReturn(switchedChildState);
    childController.add(switchedChildState);
    await tester.pump();

    verify(() => createBloc.add(const CreatePickupStarted(studentId: 's2'))).called(1);
    // Không thể bấm gửi hoặc mở preview của Bé A dưới tên Bé B khi state.studentId != child.id.
    expect(find.text('Kiểm tra lịch đón'), findsNothing);
    expect(find.text('Đón sớm 16h'), findsNothing);
  });

  blocTest<ParentPickupBloc, ParentPickupState>(
    'B-04: hủy lịch đón gặp 409 ConflictFailure phát cancelFailure và tự động tải lại danh sách từ server',
    build: () {
      final pickupRepo = _MockPickupRepo();
      final studentRepo = _MockStudentRepo();
      when(
        () => pickupRepo.cancelPickup(pickupId: 'p1', reason: 'Đổi kế hoạch'),
      ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Lịch đón đã được giáo viên xác nhận')));
      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(StudentDetail(summary: _childA)));
      when(
        () => pickupRepo.getPickups(
          studentId: 's1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          PickupRecord(
            id: 'p1',
            studentId: 's1',
            pickupDate: '2026-12-05',
            picker: PickerInfo(pickerId: 'pk1', fullName: 'Mẹ An'),
            status: 'confirmed',
          ),
        ]),
      );
      return ParentPickupBloc(
        getPickups: GetStudentPickups(pickupRepo),
        getStudentDetail: GetStudentDetail(studentRepo),
        cancelPickup: CancelPickup(pickupRepo),
        today: () => '2026-12-05',
        now: () => DateTime(2026, 12, 5, 16),
      );
    },
    seed: () => const ParentPickupState(
      studentId: 's1',
      selectedDate: '2026-12-05',
      todayKey: '2026-12-05',
      status: LoadStatus.success,
      hasLoadedOnce: true,
      records: [
        PickupRecord(
          id: 'p1',
          studentId: 's1',
          pickupDate: '2026-12-05',
          picker: PickerInfo(pickerId: 'pk1', fullName: 'Mẹ An'),
          status: 'scheduled',
        ),
      ],
    ),
    act: (b) => b.add(const ParentPickupCancelRequested(pickupId: 'p1', reason: 'Đổi kế hoạch')),
    wait: const Duration(milliseconds: 30),
    verify: (b) {
      expect(b.state.cancelFailure, isA<ConflictFailure>());
      expect(b.state.records.single.status, 'confirmed');
    },
  );

  testWidgets('B-11: TeacherPickupView khóa chọn ngày tối đa ở ngày hôm nay (không cho chọn tương lai)', (
    tester,
  ) async {
    final classBloc = _MockClassBloc();
    final pickupBloc = _MockTeacherPickupBloc();
    final todayKey = SchoolTime.todayKey();
    final todayDate = SchoolTime.parseDateKey(todayKey)!;
    final tomorrow = todayDate.add(const Duration(days: 1));

    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 10)],
        selectedId: 'c1',
      ),
    );
    when(() => pickupBloc.state).thenReturn(
      TeacherPickupState(
        classroomId: 'c1',
        selectedDate: todayKey,
        status: LoadStatus.success,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          pickupDate: todayKey,
          summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
          roster: const [PickupRosterItem(studentId: 's1', fullName: 'Bé An', attendanceStatus: 'present')],
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
          ],
          child: const TeacherPickupView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();

    final calendarPicker = tester.widget<CalendarDatePicker>(find.byType(CalendarDatePicker));
    expect(calendarPicker.lastDate, DateTime(todayDate.year, todayDate.month, todayDate.day));
    expect(calendarPicker.lastDate.isBefore(tomorrow), isTrue);
  });

  testWidgets('B-02: CreatePickupView và ParentPickupView hiển thị AppUnknownWriteState khi TimeoutFailure', (
    tester,
  ) async {
    final childBloc = _MockChildBloc();
    final createBloc = _MockCreatePickupBloc();
    final parentBloc = _MockParentPickupBloc();

    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_childA], selectedId: 's1'));
    when(() => createBloc.state).thenReturn(
      const CreatePickupState(
        studentId: 's1',
        loadStatus: LoadStatus.success,
        pickers: [AuthorizedPicker(id: 'pk1', fullName: 'Mẹ An', relationship: 'Mẹ', phone: '0901111111')],
        selectedPickerId: 'pk1',
        pickupDate: '2026-12-05',
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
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
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<CreatePickupBloc>.value(value: createBloc),
          ],
          child: const CreatePickupView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => createBloc.add(const CreatePickupStarted(studentId: 's1', preserveDraft: true))).called(1);

    // Kiểm tra ParentPickupView khi hủy lịch bị NetworkFailure.
    when(() => parentBloc.state).thenReturn(
      const ParentPickupState(
        studentId: 's1',
        todayKey: '2026-12-05',
        status: LoadStatus.success,
        cancelStatus: SubmitStatus.failure,
        cancelFailure: NetworkFailure(),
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
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ParentPickupBloc>.value(value: parentBloc),
          ],
          child: const ParentPickupView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => parentBloc.add(const ParentPickupRefreshed())).called(1);
  });
}
