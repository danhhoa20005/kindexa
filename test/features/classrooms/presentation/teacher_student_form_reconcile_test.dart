import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/teacher_student_form_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

const _existingDetail = StudentDetail(
  summary: StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01', classroomId: 'c1', className: 'Mầm 1'),
  healthInsuranceCode: 'DN479000111',
  bloodType: 'O',
  notes: 'Ghi chú cũ',
);

const _createDraftNoCode = CreateStudentInput(
  classroomId: 'c1',
  fullName: 'Bé Nguyễn Minh Khôi',
  birthDateIso: '2023-05-10',
  gender: 'male',
);

const _createDraftWithCode = CreateStudentInput(
  classroomId: 'c1',
  fullName: 'Bé Nguyễn Minh Khôi',
  birthDateIso: '2023-05-10',
  gender: 'male',
  studentCode: 'HS-2026-88',
);

void main() {
  late _MockStudentRepo repo;

  setUpAll(() {
    registerFallbackValue(_createDraftNoCode);
    registerFallbackValue(const UpdateStudentTeacherInput(notes: ''));
  });

  setUp(() => repo = _MockStudentRepo());

  TeacherStudentFormBloc buildBloc() => TeacherStudentFormBloc(
    createStudent: CreateStudent(repo),
    updateStudent: UpdateStudentByTeacher(repo),
    getStudentDetail: GetStudentDetail(repo),
    getClassStudents: GetClassStudents(repo),
    clock: () => DateTime(2026, 12, 8, 9),
  );

  group('HN9-003 — TeacherStudentFormBloc Unknown-Write Lock & Real GET Reconciliation', () {
    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'khi hasUnknownWrite == true: khóa chặt Submitted, BackToEdit, CreatePreview, EditPreview và UnknownWriteCleared',
      build: buildBloc,
      seed: () => const TeacherStudentFormState(
        mode: TeacherStudentFormMode.edit,
        step: TeacherStudentFormStep.preview,
        studentId: 's1',
        classroomId: 'c1',
        initialDetail: _existingDetail,
        editDraft: UpdateStudentTeacherInput(healthInsuranceCode: 'DN479000111', bloodType: 'O', notes: 'Ghi chú mới'),
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
      ),
      act: (b) {
        expect(b.state.hasUnknownWrite, isTrue);
        b
          ..add(const TeacherStudentFormBackToEditRequested())
          ..add(const TeacherStudentFormEditPreviewRequested(UpdateStudentTeacherInput(notes: 'Đổi nháp')))
          ..add(const TeacherStudentFormCreatePreviewRequested(input: _createDraftNoCode))
          ..add(const TeacherStudentFormUnknownWriteCleared())
          ..add(const TeacherStudentFormSubmitted());
      },
      expect: () => <TeacherStudentFormState>[],
      verify: (b) {
        expect(b.state.hasUnknownWrite, isTrue);
        expect(b.state.step, TeacherStudentFormStep.preview);
        expect(b.state.editDraft?.notes, 'Ghi chú mới');
        verifyZeroInteractions(repo);
      },
    );

    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'Edit mode reconcile: GET lỗi giữ khóa; GET khớp editDraft phát SubmitStatus.success không PUT lần 2',
      build: () {
        var calls = 0;
        when(() => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          calls++;
          if (calls == 1) return const Result.failure(NetworkFailure());
          return Result.success(
            StudentDetail(
              summary: _existingDetail.summary,
              healthInsuranceCode: 'DN479000111',
              bloodType: 'O',
              notes: 'Đã cập nhật trên server',
            ),
          );
        });
        return buildBloc();
      },
      seed: () => const TeacherStudentFormState(
        mode: TeacherStudentFormMode.edit,
        step: TeacherStudentFormStep.preview,
        studentId: 's1',
        classroomId: 'c1',
        initialDetail: _existingDetail,
        editDraft: UpdateStudentTeacherInput(
          healthInsuranceCode: 'DN479000111',
          bloodType: 'O',
          notes: 'Đã cập nhật trên server',
        ),
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
      ),
      act: (b) async {
        b.add(const TeacherStudentFormReconcileRequested());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.hasUnknownWrite, isTrue);
        expect(b.state.isReconciling, isFalse);

        b.add(const TeacherStudentFormReconcileRequested());
      },
      wait: const Duration(milliseconds: 25),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.success);
        expect(b.state.savedDetail?.notes, 'Đã cập nhật trên server');
        expect(b.state.hasUnknownWrite, isFalse);
        verifyNever(() => repo.updateStudentByTeacher(any(), any()));
      },
    );

    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'Edit mode reconcile: GET thành công nhưng server vẫn giữ dữ liệu cũ -> mở khóa SubmitStatus.idle để gửi lại an toàn',
      build: () {
        when(() => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_existingDetail));
        return buildBloc();
      },
      seed: () => const TeacherStudentFormState(
        mode: TeacherStudentFormMode.edit,
        step: TeacherStudentFormStep.preview,
        studentId: 's1',
        classroomId: 'c1',
        initialDetail: _existingDetail,
        editDraft: UpdateStudentTeacherInput(
          healthInsuranceCode: 'DN479000111',
          bloodType: 'O',
          notes: 'Ghi chú mới chưa kịp lưu',
        ),
        submitStatus: SubmitStatus.failure,
        submitFailure: NetworkFailure(),
      ),
      act: (b) => b.add(const TeacherStudentFormReconcileRequested()),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.idle);
        expect(b.state.submitFailure, isNull);
        expect(b.state.hasUnknownWrite, isFalse);
        expect(b.state.isReconciling, isFalse);
      },
    );

    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'Create mode reconcile: khớp chính xác mã học sinh thủ công -> tải GetStudentDetail và hoàn tất không POST lần 2',
      build: () {
        when(
          () => repo.getClassStudents(
            classroomId: 'c1',
            search: 'HS-2026-88',
            page: 1,
            limit: 100,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            StudentPage(
              paginationVerified: true,
              items: [
                StudentSummary(
                  id: 's-created',
                  fullName: 'Bé Nguyễn Minh Khôi',
                  studentCode: 'HS-2026-88',
                  classroomId: 'c1',
                  birthDate: DateTime.utc(2023, 5, 10),
                  gender: 'male',
                ),
              ],
              page: 1,
              hasMore: false,
              total: 1,
            ),
          ),
        );
        when(() => repo.getStudentDetail('s-created', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => Result.success(
            StudentDetail(
              summary: StudentSummary(
                id: 's-created',
                fullName: 'Bé Nguyễn Minh Khôi',
                studentCode: 'HS-2026-88',
                classroomId: 'c1',
                birthDate: DateTime.utc(2023, 5, 10),
                gender: 'male',
              ),
            ),
          ),
        );
        return buildBloc();
      },
      seed: () => const TeacherStudentFormState(
        mode: TeacherStudentFormMode.create,
        step: TeacherStudentFormStep.preview,
        classroomId: 'c1',
        createDraft: _createDraftWithCode,
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
      ),
      act: (b) => b.add(const TeacherStudentFormReconcileRequested()),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.success);
        expect(b.state.savedDetail?.summary.id, 's-created');
        expect(b.state.hasUnknownWrite, isFalse);
        verifyNever(() => repo.createStudent(any()));
      },
    );

    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'Create mode reconcile: 0 hồ sơ trùng họ tên + ngày sinh + giới tính -> mở khóa an toàn để gửi lại',
      build: () {
        when(
          () => repo.getClassStudents(
            classroomId: 'c1',
            search: 'Bé Nguyễn Minh Khôi',
            page: 1,
            limit: 100,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async =>
              const Result.success(StudentPage(paginationVerified: true, items: [], page: 1, hasMore: false, total: 0)),
        );
        return buildBloc();
      },
      seed: () => const TeacherStudentFormState(
        mode: TeacherStudentFormMode.create,
        step: TeacherStudentFormStep.preview,
        classroomId: 'c1',
        createDraft: _createDraftNoCode,
        submitStatus: SubmitStatus.failure,
        submitFailure: TimeoutFailure(isMutation: true),
      ),
      act: (b) => b.add(const TeacherStudentFormReconcileRequested()),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.idle);
        expect(b.state.hasUnknownWrite, isFalse);
        expect(b.state.reconcileCandidates, isEmpty);
      },
    );

    testWidgets(
      'Create mode reconcile UI: >= 1 hồ sơ trùng họ tên + ngày sinh giữ khóa, hiện danh sách đối chiếu để GV xác nhận',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final twinCandidate = StudentSummary(
          id: 's-twin-1',
          fullName: 'Bé Nguyễn Minh Khôi',
          studentCode: 'HS-AUTO-01',
          classroomId: 'c1',
          birthDate: DateTime.utc(2023, 5, 9, 17), // 2023-05-10 00:00 UTC+7
          gender: 'male',
        );

        when(() => repo.createStudent(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        when(
          () => repo.getClassStudents(
            classroomId: 'c1',
            search: 'Bé Nguyễn Minh Khôi',
            page: 1,
            limit: 100,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            StudentPage(paginationVerified: true, items: [twinCandidate], page: 1, hasMore: false, total: 1),
          ),
        );
        when(() => repo.getStudentDetail('s-twin-1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => Result.success(StudentDetail(summary: twinCandidate)));

        final bloc = buildBloc();
        TeacherStudentFormOutcome? sheetOutcome;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (ctx) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    sheetOutcome = await showTeacherStudentFormSheet(
                      ctx,
                      classroomId: 'c1',
                      classroomName: 'Mầm 1',
                      bloc: bloc,
                    );
                  },
                  child: const Text('Mở thêm HS'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mở thêm HS'));
        await tester.pumpAndSettle();

        bloc
          ..add(const TeacherStudentFormCreatePreviewRequested(input: _createDraftNoCode))
          ..add(const TeacherStudentFormSubmitted());
        await tester.pumpAndSettle();

        // Đang khóa unknown-write: cả nút Lưu lẫn nút Quay lại đều phải disabled (onPressed == null)
        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Lưu')).onPressed, isNull);
        expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Quay lại')).onPressed, isNull);

        // Bấm đối soát "Tải lại trạng thái" -> gọi GetClassStudents -> phát hiện 1 hồ sơ trùng họ tên & ngày sinh
        await tester.tap(find.text('Tải lại trạng thái'));
        await tester.pumpAndSettle();

        expect(bloc.state.hasUnknownWrite, isTrue);
        expect(bloc.state.reconcileCandidates, [twinCandidate]);
        expect(find.text('Trùng họ tên và ngày sinh'), findsOneWidget);
        expect(find.textContaining('HS-AUTO-01'), findsOneWidget);
        expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Lưu')).onPressed, isNull);

        // Giáo viên xác nhận "Hồ sơ đã tạo rồi — đóng biểu mẫu" -> tải GetStudentDetail & đóng sheet KHÔNG POST lần 2!
        await tester.tap(find.text('Hồ sơ đã tạo rồi — đóng biểu mẫu'));
        await tester.pumpAndSettle();

        expect(sheetOutcome?.saved?.summary.id, 's-twin-1');
        verify(() => repo.createStudent(any())).called(1);
      },
    );

    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'Create mode reconcile: giáo viên chọn clsReconcileConfirmDistinctBtn (bé sinh đôi khác) -> mở khóa gửi lại',
      build: buildBloc,
      seed: () => TeacherStudentFormState(
        mode: TeacherStudentFormMode.create,
        step: TeacherStudentFormStep.preview,
        classroomId: 'c1',
        createDraft: _createDraftNoCode,
        submitStatus: SubmitStatus.failure,
        submitFailure: const TimeoutFailure(isMutation: true),
        reconcileCandidates: [
          StudentSummary(
            id: 's-twin-existing',
            fullName: 'Bé Nguyễn Minh Khôi',
            studentCode: 'HS-AUTO-01',
            birthDate: DateTime(2023, 5, 10),
            gender: 'male',
          ),
        ],
      ),
      act: (b) => b.add(const TeacherStudentFormReconcileDistinctConfirmed()),
      verify: (b) {
        expect(b.state.hasUnknownWrite, isFalse);
        expect(b.state.reconcileCandidates, isEmpty);
        expect(b.state.submitStatus, SubmitStatus.idle);
      },
    );

    test('T053: ghim cùng một Idempotency-Key khi retry cùng bản nháp sau đối soát và xoay key mới khi sửa nội dung nháp (không lọt vào JSON body)', () async {
      final capturedKeys = <String?>[];
      var callCount = 0;
      when(() => repo.createStudent(any())).thenAnswer((inv) async {
        final input = inv.positionalArguments.first as CreateStudentInput;
        capturedKeys.add(input.idempotencyKey);
        expect(input.toJson().containsKey('idempotencyKey'), isFalse);
        callCount++;
        if (callCount == 1) {
          return const Result.failure(TimeoutFailure(isMutation: true));
        }
        return const Result.success(_existingDetail);
      });
      when(
        () => repo.getClassStudents(
          classroomId: 'c1',
          search: any(named: 'search'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            const Result.success(StudentPage(paginationVerified: true, items: [], page: 1, hasMore: false, total: 0)),
      );

      final bloc = buildBloc()
        ..add(const TeacherStudentFormCreateStarted(classroomId: 'c1', classroomName: 'Mầm 1'))
        ..add(const TeacherStudentFormCreatePreviewRequested(input: _createDraftNoCode))
        ..add(const TeacherStudentFormSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 25));

      expect(capturedKeys, hasLength(1));
      final firstKey = capturedKeys.first;
      expect(firstKey, isNotNull);
      expect(firstKey!.length, greaterThanOrEqualTo(16));
      expect(bloc.state.hasUnknownWrite, isTrue);

      // Đối soát GET lớp trống -> mở khóa gửi lại cùng bản nháp -> giữ nguyên Idempotency-Key!
      bloc.add(const TeacherStudentFormReconcileRequested());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.hasUnknownWrite, isFalse);

      bloc.add(const TeacherStudentFormSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(capturedKeys, [firstKey, firstKey]);

      // Mở nháp mới và sửa họ tên -> xoay sang Idempotency-Key mới để không đụng 409 IDEMPOTENCY_PAYLOAD_MISMATCH
      final bloc2 = buildBloc()
        ..add(const TeacherStudentFormCreateStarted(classroomId: 'c1', classroomName: 'Mầm 1'))
        ..add(const TeacherStudentFormCreatePreviewRequested(input: _createDraftNoCode));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final keyDraftA = bloc2.state.draftIdempotencyKey;

      bloc2
        ..add(const TeacherStudentFormBackToEditRequested())
        ..add(
          const TeacherStudentFormCreatePreviewRequested(
            input: CreateStudentInput(
              classroomId: 'c1',
              fullName: 'Bé Nguyễn Minh Khôi Khác',
              birthDateIso: '2023-05-10',
              gender: 'male',
            ),
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc2.state.draftIdempotencyKey, isNot(equals(keyDraftA)));

      await bloc.close();
      await bloc2.close();
    });
  });
}
