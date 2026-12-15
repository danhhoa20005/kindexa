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
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/teacher_attendance_page.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

class _MockTeacherAttendanceBloc extends MockBloc<TeacherAttendanceEvent, TeacherAttendanceState>
    implements TeacherAttendanceBloc {}

const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 2);

PickupClassRoster _rosterFor(String dateKey, {String classroomId = 'c1'}) => PickupClassRoster(
  classroomId: classroomId,
  classroomName: 'Lớp Mầm 1',
  pickupDate: dateKey,
  summary: const PickupRosterSummary(totalStudents: 2, presentCount: 2, departedCount: 1, waitingCount: 1),
  roster: const [
    PickupRosterItem(
      studentId: 's1',
      fullName: 'Bé Gia Hân',
      attendanceStatus: 'present',
      isPresentToday: true,
      pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Mẹ Ngọc', relationship: 'Mẹ')],
    ),
    PickupRosterItem(
      studentId: 's2',
      fullName: 'Bé Bảo Ngọc',
      attendanceStatus: 'present',
      isPresentToday: true,
      departed: true,
      confirmedPickupId: 'cp2',
      departedPickerName: 'Mẹ Trang',
    ),
  ],
);

void main() {
  late _MockPickupRepo repo;

  setUpAll(() {
    registerFallbackValue(const ConfirmPickupParams(pickupId: 'sp1'));
    registerFallbackValue(const DirectHandoverParams(studentId: 's1', pickupDate: '2026-12-08', pickerId: 'pk1'));
    registerFallbackValue(const TeacherPickupRefreshed());
    registerFallbackValue(const TeacherAttendanceRefreshed());
  });

  setUp(() => repo = _MockPickupRepo());

  group('HN9-002 — TeacherPickupBloc Unknown-Write Lock (canMutate & needsVerificationReload)', () {
    test('canMutate kiểm tra đầy đủ mọi bất biến khóa ghi trên TeacherPickupState', () {
      final valid = TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        classRoster: _rosterFor('2026-12-08'),
      );
      expect(valid.canMutate('2026-12-08'), isTrue);
      expect(valid.isStaleRosterDate('2026-12-08'), isFalse);
      expect(valid.isReadOnlyDate('2026-12-08'), isFalse);

      // Qua nửa đêm sang 2026-12-09 nhưng roster vẫn là 2026-12-08
      expect(valid.effectiveDateKey('2026-12-09'), '2026-12-08');
      expect(valid.isStaleRosterDate('2026-12-09'), isTrue);
      expect(valid.isReadOnlyDate('2026-12-09'), isTrue);
      expect(valid.canMutate('2026-12-09'), isFalse);

      // needsVerificationReload == true khóa canMutate
      expect(valid.copyWith(needsVerificationReload: true).canMutate('2026-12-08'), isFalse);
      // submitting khóa canMutate
      expect(valid.copyWith(actionStatus: SubmitStatus.submitting).canMutate('2026-12-08'), isFalse);
      // thiếu classRoster khóa canMutate
      expect(valid.copyWith(classRoster: () => null).canMutate('2026-12-08'), isFalse);
    });

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'MalformedResponseFailure sau confirm/direct/undo bật needsVerificationReload, khóa mọi ghi tiếp theo và giữ khóa khi GET lỗi',
      build: () {
        when(() => repo.confirmPickup(any()))
            .thenAnswer((_) async => const Result.failure(MalformedResponseFailure(message: 'Corrupted confirm body')));
        return TeacherPickupBloc(
          getRoster: GetPickupClassRoster(repo),
          confirmPickup: ConfirmPickup(repo),
          directHandover: DirectHandover(repo),
          undoHandover: UndoHandover(repo),
          today: () => '2026-12-08',
          now: () => DateTime(2026, 12, 8, 16, 30),
        );
      },
      seed: () =>
          TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _rosterFor('2026-12-08')),
      act: (b) async {
        // 1. Confirm pickup gặp MalformedResponseFailure -> bật khóa needsVerificationReload
        b.add(
          const TeacherPickupHandoverSubmitted(
            TeacherHandoverRequest(
              studentId: 's1',
              studentName: 'Bé Gia Hân',
              identityVerified: true,
              scheduledPickupId: 'sp1',
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.needsVerificationReload, isTrue);
        expect(b.state.canMutate('2026-12-08'), isFalse);

        // 2. Gửi tiếp handover (kể cả lỗi validation identityVerified:false) hay undo đều bị chặn & KHÔNG xóa khóa!
        b.add(
          const TeacherPickupHandoverSubmitted(
            TeacherHandoverRequest(
              studentId: 's1',
              studentName: 'Bé Gia Hân',
              identityVerified: false,
              pickerId: 'pk1',
            ),
          ),
        );
        b.add(const TeacherPickupUndoRequested(pickupId: 'cp2', reason: 'Hoàn tác thử'));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.needsVerificationReload, isTrue);

        // 3. Lần tải đối soát đầu tiên bị lỗi mạng -> khóa PHẢI giữ nguyên!
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: '2026-12-08',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        b.add(const TeacherPickupRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.needsVerificationReload, isTrue);
        expect(b.state.canMutate('2026-12-08'), isFalse);

        // 4. Lần tải đối soát trả sai ngày/lớp -> khóa PHẢI giữ nguyên!
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: '2026-12-08',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(_rosterFor('2026-12-07')));
        b.add(const TeacherPickupRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.needsVerificationReload, isTrue);

        // 5. GET thành công đúng lớp/ngày nhưng s1 VẪN chưa departed -> PHẢI GIỮ KHÓA (KX-02 / AT-05)!
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: '2026-12-08',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(_rosterFor('2026-12-08')));
        b.add(const TeacherPickupRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.needsVerificationReload, isTrue);
        expect(b.state.pendingWrite?.pickupId, 'sp1');
        expect(b.state.canMutate('2026-12-08'), isFalse);

        // 6. Chỉ khi roster xác minh đúng hậu điều kiện s1 đã departed với confirmedPickupId='sp1' -> mới mở khóa (AT-07)!
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: '2026-12-08',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupClassRoster(
              classroomId: 'c1',
              classroomName: 'Lớp Mầm 1',
              pickupDate: '2026-12-08',
              summary: PickupRosterSummary(totalStudents: 2, presentCount: 2, departedCount: 2, waitingCount: 0),
              roster: [
                PickupRosterItem(
                  studentId: 's1',
                  fullName: 'Bé Gia Hân',
                  attendanceStatus: 'present',
                  isPresentToday: true,
                  departed: true,
                  confirmedPickupId: 'sp1',
                  departedPickerName: 'Mẹ Ngọc',
                ),
                PickupRosterItem(
                  studentId: 's2',
                  fullName: 'Bé Bảo Ngọc',
                  attendanceStatus: 'present',
                  isPresentToday: true,
                  departed: true,
                  confirmedPickupId: 'cp2',
                  departedPickerName: 'Mẹ Trang',
                ),
              ],
            ),
          ),
        );
        b.add(const TeacherPickupRefreshed());
      },
      wait: const Duration(milliseconds: 40),
      verify: (b) {
        expect(b.state.needsVerificationReload, isFalse);
        expect(b.state.pendingWrite, isNull);
        expect(b.state.canMutate('2026-12-08'), isTrue);
        verify(() => repo.confirmPickup(any())).called(1);
        verifyNever(() => repo.directHandover(any()));
        verifyNever(
          () => repo.undoHandover(
            pickupId: any(named: 'pickupId'),
            reason: any(named: 'reason'),
          ),
        );
      },
    );
  });

  group('HN9-005 — Cross-Midnight (23:59 -> 00:01 UTC+7) Stale-Roster Lock & Lifecycle Rollover', () {
    test(
      'roster tải lúc 23:59 UTC+7 tự khóa ghi lúc 00:01 UTC+7, giữ nhãn ngày cũ và cho phép tải lại ngày mới',
      () async {
        // 2026-12-08T16:59:00Z == 2026-12-08 23:59:00 UTC+7
        var fakeInstant = DateTime.utc(2026, 12, 8, 16, 59);
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: '2026-12-08',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(_rosterFor('2026-12-08')));
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: '2026-12-09',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(_rosterFor('2026-12-09')));

        final bloc = TeacherPickupBloc(
          getRoster: GetPickupClassRoster(repo),
          confirmPickup: ConfirmPickup(repo),
          directHandover: DirectHandover(repo),
          undoHandover: UndoHandover(repo),
          today: () => SchoolTime.todayKey(fakeInstant),
          now: () => fakeInstant,
        );
        addTearDown(bloc.close);

        bloc.add(const TeacherPickupClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.canMutate(SchoolTime.todayKey(fakeInstant)), isTrue);
        expect(bloc.state.effectiveDateKey(SchoolTime.todayKey(fakeInstant)), '2026-12-08');

        // Bước qua 00:01 UTC+7 ngày 2026-12-09 (2026-12-08T17:01:00Z) mà chưa reload
        fakeInstant = DateTime.utc(2026, 12, 8, 17, 1);
        final newToday = SchoolTime.todayKey(fakeInstant);
        expect(newToday, '2026-12-09');
        expect(bloc.state.effectiveDateKey(newToday), '2026-12-08');
        expect(bloc.state.isStaleRosterDate(newToday), isTrue);
        expect(bloc.state.isReadOnlyDate(newToday), isTrue);
        expect(bloc.state.canMutate(newToday), isFalse);

        // Thử bàn giao hoặc hoàn tác trên dữ liệu ngày cũ -> BLoC chặn tuyệt đối
        bloc
          ..add(
            const TeacherPickupHandoverSubmitted(
              TeacherHandoverRequest(
                studentId: 's1',
                studentName: 'Bé Gia Hân',
                identityVerified: true,
                pickerId: 'pk1',
              ),
            ),
          )
          ..add(const TeacherPickupUndoRequested(pickupId: 'cp2', reason: 'Hoàn tác qua ngày'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verifyNever(() => repo.directHandover(any()));
        verifyNever(
          () => repo.undoHandover(
            pickupId: any(named: 'pickupId'),
            reason: any(named: 'reason'),
          ),
        );

        // Chọn ngày hôm nay mới (2026-12-09) qua DateChanged -> PHẢI tải lại chứ không được bỏ qua!
        bloc.add(const TeacherPickupDateChanged('2026-12-09'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(bloc.state.classRoster?.pickupDate, '2026-12-09');
        expect(bloc.state.canMutate(newToday), isTrue);
      },
    );

    testWidgets('TeacherPickupView vô hiệu hóa toàn bộ nút ghi/OTP khi !canMutate và tự khóa khi resumed qua nửa đêm', (
      tester,
    ) async {
      final classBloc = _MockClassSelectorBloc();
      final pickupBloc = _MockTeacherPickupBloc();
      when(() => classBloc.state)
          .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));

      // 1. Khi needsVerificationReload == true trên ngày hôm nay -> mọi nút bàn giao, quick OTP, bottom OTP đều disabled
      var fakeInstant = DateTime.utc(2026, 12, 8, 16, 59); // 23:59 UTC+7 ngày 2026-12-08
      when(() => pickupBloc.state).thenReturn(
        TeacherPickupState(
          classroomId: 'c1',
          status: LoadStatus.success,
          needsVerificationReload: true,
          classRoster: _rosterFor('2026-12-08'),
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
            child: TeacherPickupView(clock: () => fakeInstant),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Bàn giao'), 150, scrollable: listScrollable);
      await tester.pumpAndSettle();

      final handoverBtn = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Bàn giao'));
      expect(handoverBtn.onPressed, isNull);
      final bottomOtpBtn = tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton));
      expect(bottomOtpBtn.onPressed, isNull);

      // 2. Khi roster bình thường lúc 23:59 UTC+7 rồi app resumed lúc 00:01 UTC+7 -> tự chuyển chỉ đọc ngày cũ!
      when(() => pickupBloc.state).thenReturn(
        TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _rosterFor('2026-12-08')),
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
            child: TeacherPickupView(clock: () => fakeInstant),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Bàn giao'),
        150,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
      );
      expect(find.widgetWithText(AppButton, 'Bàn giao'), findsOneWidget);

      // Qua 00:01 UTC+7 ngày 2026-12-09 và khôi phục app từ nền
      fakeInstant = DateTime.utc(2026, 12, 8, 17, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      // Giữ nguyên nhãn ngày 08/12/2026, hiện banner chỉ đọc và ẩn/khóa hoàn toàn nút Bàn giao + OTP bottom bar
      expect(find.byTooltip('08/12/2026'), findsOneWidget);
      final listScroll = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      tester.state<ScrollableState>(listScroll).position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.textContaining('08/12'), findsWidgets);
      expect(find.text('Đang xem lịch sử đón trả — chỉ bàn giao/hoàn tác trong ngày hôm nay.'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Bàn giao'), findsNothing);
      expect(find.byType(LucianMorphActionButton), findsNothing);
    });

    testWidgets('TeacherAttendanceView phát hiện qua nửa đêm khi resumed và hiện cảnh báo dữ liệu ngày cũ', (
      tester,
    ) async {
      var fakeInstant = DateTime.utc(2026, 12, 8, 16, 59); // 23:59 UTC+7 ngày 2026-12-08
      final classBloc = _MockClassSelectorBloc();
      final attBloc = _MockTeacherAttendanceBloc();
      when(() => classBloc.state)
          .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));
      when(() => attBloc.state).thenReturn(
        const TeacherAttendanceState(
          classroomId: 'c1',
          dateKey: '2026-12-08',
          status: LoadStatus.success,
          rows: [
            AttendanceRow(
              student: StudentSummary(id: 's1', fullName: 'Bé Gia Hân'),
              record: AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-12-08', rawStatus: 'present'),
              draftStatus: AttendanceStatus.present,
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
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherAttendanceBloc>.value(value: attBloc),
            ],
            child: TeacherAttendanceView(clock: () => fakeInstant),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dữ liệu có thể đã cũ — kéo xuống để tải lại'), findsNothing);

      fakeInstant = DateTime.utc(2026, 12, 8, 17, 1); // 00:01 UTC+7 ngày 2026-12-09
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Dữ liệu có thể đã cũ — kéo xuống để tải lại'), findsOneWidget);
    });
  });
}
