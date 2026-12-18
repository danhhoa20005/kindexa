import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/student_detail_page.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_growth_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockStudentDetailBloc extends MockBloc<StudentDetailEvent, StudentDetailState> implements StudentDetailBloc {}

const _studentA = StudentDetail(
  summary: StudentSummary(id: 's1', fullName: 'Bé Học Sinh A', studentCode: 'HS01', className: 'Mầm 1'),
);

const _studentB = StudentDetail(
  summary: StudentSummary(id: 's2', fullName: 'Bé Học Sinh B', studentCode: 'HS02', className: 'Mầm 1'),
);

void main() {
  late _MockStudentRepo studentRepo;
  late _MockAttendanceRepo attRepo;

  setUpAll(() {
    registerFallbackValue(const UpsertGrowthRecordInput(month: '2026-12', weightKg: 15, heightCm: 98));
    registerFallbackValue(const CreateVaccinationInput(vaccineName: 'Cúm mùa'));
    registerFallbackValue(const StudentDetailRefreshed());
    registerFallbackValue(const StudentDetailMutationCleared());
  });

  setUp(() {
    studentRepo = _MockStudentRepo();
    attRepo = _MockAttendanceRepo();
    when(
      () => attRepo.getStudentAttendance(
        any(),
        startDateKey: any(named: 'startDateKey'),
        endDateKey: any(named: 'endDateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
  });

  StudentDetailBloc buildBloc() => StudentDetailBloc(
    getStudentDetail: GetStudentDetail(studentRepo),
    getStudentAttendance: GetStudentAttendance(attRepo),
    upsertGrowthRecord: UpsertStudentGrowthRecord(studentRepo),
    deleteGrowthRecord: DeleteStudentGrowthRecord(studentRepo),
    addVaccination: AddStudentVaccination(studentRepo),
    deleteVaccination: DeleteStudentVaccination(studentRepo),
    clock: () => DateTime(2026, 12, 8, 9),
  );

  group('HN9-007 — StudentDetailBloc Post-Mutation Identity & hasUnknownMutation Guard', () {
    blocTest<StudentDetailBloc, StudentDetailState>(
      'phản hồi sau khi ghi bị lệch studentId hoặc MalformedResponseFailure -> KHÔNG ghi đè hồ sơ bé B lên bé A, bật hasUnknownMutation, giữ khóa qua đóng/mở sheet và refresh lỗi',
      build: () {
        when(() => studentRepo.upsertGrowthRecord('s1', any()))
            .thenAnswer((_) async => const Result.success(_studentB));
        return buildBloc();
      },
      seed: () => const StudentDetailState(studentId: 's1', status: LoadStatus.success, detail: _studentA),
      act: (b) async {
        // 1. Ghi cân đo cho s1 nhưng nhận nhầm detail của s2 -> chặn và bật hasUnknownMutation!
        b.add(
          const StudentGrowthUpsertSubmitted(UpsertGrowthRecordInput(month: '2026-12', weightKg: 15.5, heightCm: 99)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.detail?.summary.id, 's1');
        expect(b.state.detail?.summary.fullName, 'Bé Học Sinh A');
        expect(b.state.hasUnknownMutation, isTrue);
        expect(b.state.mutationFailure, isA<MalformedResponseFailure>());

        // 2. Đóng/mở sheet gửi StudentDetailMutationCleared -> PHẢI bỏ qua khi hasUnknownMutation == true!
        b.add(const StudentDetailMutationCleared());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(b.state.hasUnknownMutation, isTrue);

        // 3. Mọi thao tác ghi sức khỏe tiếp theo đều bị khóa cứng!
        b.add(const StudentVaccinationAddSubmitted(CreateVaccinationInput(vaccineName: 'Sởi')));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        verifyNever(() => studentRepo.addVaccination(any(), any()));

        // 4. StudentDetailUpdated từ form sửa HS mang nhầm s2 -> cũng bị chặn, không ghi đè!
        b.add(const StudentDetailUpdated(_studentB));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(b.state.detail?.summary.id, 's1');

        // 5. Refresh đối soát bị lỗi mạng -> giữ nguyên hasUnknownMutation: true!
        when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        b.add(const StudentDetailRefreshed(attendanceEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.hasUnknownMutation, isTrue);

        // 6. Refresh trả lệch s2 -> vẫn giữ nguyên hasUnknownMutation: true và không ghi đè s1!
        when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_studentB));
        b.add(const StudentDetailRefreshed(attendanceEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.hasUnknownMutation, isTrue);
        expect(b.state.detail?.summary.id, 's1');

        // 7. Refresh thành công đúng s1 -> gỡ khóa hasUnknownMutation!
        when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_studentA));
        b.add(const StudentDetailRefreshed(attendanceEnabled: false));
      },
      wait: const Duration(milliseconds: 30),
      verify: (b) {
        expect(b.state.hasUnknownMutation, isFalse);
        expect(b.state.mutationStatus, SubmitStatus.idle);
        expect(b.state.detail?.summary.id, 's1');
      },
    );

    test(
      'đổi sang xem học sinh B giữa lúc thao tác ghi của học sinh A đang chờ -> loại bỏ hoàn toàn phản hồi trễ của A',
      () async {
        final slowMutationA = Completer<Result<StudentDetail>>();
        when(() => studentRepo.upsertGrowthRecord('s1', any())).thenAnswer((_) => slowMutationA.future);
        when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_studentA));
        when(() => studentRepo.getStudentDetail('s2', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_studentB));

        final bloc = buildBloc();
        addTearDown(bloc.close);

        bloc.add(const StudentDetailStarted('s1', attendanceEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        bloc.add(
          const StudentGrowthUpsertSubmitted(UpsertGrowthRecordInput(month: '2026-12', weightKg: 15, heightCm: 98)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));

        // Chuyển sang học sinh s2 trước khi kết quả ghi của s1 trả về
        bloc.add(const StudentDetailStarted('s2', attendanceEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(bloc.state.studentId, 's2');
        expect(bloc.state.detail?.summary.id, 's2');

        // Phản hồi trễ của s1 hoàn tất (kể cả timeout hay success) -> không được làm bẩn state của s2!
        slowMutationA.complete(const Result.failure(TimeoutFailure(isMutation: true)));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(bloc.state.studentId, 's2');
        expect(bloc.state.detail?.summary.id, 's2');
        expect(bloc.state.hasUnknownMutation, isFalse);
      },
    );

    testWidgets(
      'StudentDetailView và StudentGrowthSheet khóa nút ghi khi hasUnknownMutation == true và đối soát KHÔNG gọi MutationCleared trước khi tải xong',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final detailBloc = _MockStudentDetailBloc();
        final detailWithRecords = StudentDetail(
          summary: _studentA.summary,
          growthRecords: [GrowthRecord(id: 'g1', date: DateTime(2026, 11, 1), month: '2026-11', weightKg: 15)],
          vaccinations: [VaccinationRecord(id: 'v1', name: 'Cúm mùa', doseNumber: 1, date: DateTime(2026, 10, 1))],
        );

        when(() => detailBloc.state).thenReturn(
          StudentDetailState(
            studentId: 's1',
            status: LoadStatus.success,
            detail: detailWithRecords,
            attendanceStatus: LoadStatus.empty,
            transferStatus: LoadStatus.empty,
            mutationStatus: SubmitStatus.failure,
            mutationFailure: const MalformedResponseFailure(message: 'Post-write corrupted payload'),
            hasUnknownMutation: true,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<StudentDetailBloc>.value(value: detailBloc, child: const StudentDetailView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Cập nhật hồ sơ')).onPressed, isNull);

        final scrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
        await tester.scrollUntilVisible(find.widgetWithText(AppButton, 'Ghi cân đo'), 200, scrollable: scrollable);
        expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Ghi cân đo')).onPressed, isNull);

        await tester.scrollUntilVisible(find.text('Tải lại trạng thái'), -250, scrollable: scrollable);
        clearInteractions(detailBloc);
        await tester.tap(find.text('Tải lại trạng thái'));
        await tester.pump();

        verify(() => detailBloc.add(any(that: isA<StudentDetailRefreshed>()))).called(1);
        verifyNever(() => detailBloc.add(const StudentDetailMutationCleared()));

        // Kiểm tra thêm trong StudentGrowthSheet
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (ctx) => Scaffold(
                body: TextButton(
                  onPressed: () => showStudentGrowthSheet(ctx, detail: detailWithRecords, bloc: detailBloc),
                  child: const Text('Mở sheet cân đo'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Mở sheet cân đo'));
        await tester.pumpAndSettle();

        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Xem trước')).onPressed, isNull);
        clearInteractions(detailBloc);
        await tester.tap(find.text('Tải lại trạng thái'));
        await tester.pump();
        verify(() => detailBloc.add(any(that: isA<StudentDetailRefreshed>()))).called(1);
        verifyNever(() => detailBloc.add(const StudentDetailMutationCleared()));
      },
    );
  });
}
