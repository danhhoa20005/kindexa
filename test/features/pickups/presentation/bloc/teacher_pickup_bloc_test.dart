import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

const _today = '2026-11-30';
final _now = DateTime(2026, 11, 30, 16, 30);

const _waitingItem = PickupRosterItem(
  studentId: 's1',
  fullName: 'Bé Gia Hân',
  attendanceStatus: 'present',
  isPresentToday: true,
  pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Mẹ Ngọc', relationship: 'Mẹ')],
);

const _absentItem = PickupRosterItem(
  studentId: 's2',
  fullName: 'Bé Minh Khang',
  attendanceStatus: 'absent',
  isPresentToday: false,
  pickerOptions: [PickupOption(key: 'pk2', pickerId: 'pk2', fullName: 'Bố Dũng', relationship: 'Bố')],
);

const _departedItem = PickupRosterItem(
  studentId: 's3',
  fullName: 'Bé Bảo Ngọc',
  attendanceStatus: 'present',
  isPresentToday: true,
  departed: true,
  confirmedPickupId: 'cp3',
  departedPickerName: 'Mẹ Trang',
);

const _roster = PickupClassRoster(
  classroomId: 'c1',
  classroomName: 'Lớp Mầm 1',
  pickupDate: _today,
  summary: PickupRosterSummary(totalStudents: 3, presentCount: 2, departedCount: 1, waitingCount: 1),
  roster: [_waitingItem, _absentItem, _departedItem],
);

void main() {
  late _MockPickupRepo repo;

  setUpAll(() {
    registerFallbackValue(const ConfirmPickupParams(pickupId: 'p1'));
    registerFallbackValue(const DirectHandoverParams(studentId: 's1', pickupDate: _today, pickerId: 'pk1'));
  });

  setUp(() => repo = _MockPickupRepo());

  TeacherPickupBloc build() => TeacherPickupBloc(
    getRoster: GetPickupClassRoster(repo),
    confirmPickup: ConfirmPickup(repo),
    directHandover: DirectHandover(repo),
    undoHandover: UndoHandover(repo),
    today: () => _today,
    now: () => _now,
  );

  group('TeacherPickupBloc — an toàn đón trả trẻ', () {
    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'bàn giao thất bại (500 / timeout) KHÔNG đổi trạng thái trẻ (no optimistic update)',
      setUp: () {
        when(() => repo.directHandover(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      },
      build: build,
      seed: () => const TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _roster),
      act: (b) => b.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 's1',
            studentName: 'Bé Gia Hân',
            identityVerified: true,
            pickerId: 'pk1',
            pickerKey: 'pk1',
          ),
        ),
      ),
      verify: (b) {
        expect(b.state.actionStatus, SubmitStatus.failure);
        expect(b.state.needsVerificationReload, isTrue);
        expect(b.state.findStudent('s1')!.departed, isFalse);
      },
    );

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'chưa tích đối chiếu danh tính → chặn ngay tại BLoC, không gọi server',
      build: build,
      seed: () => const TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _roster),
      act: (b) => b.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(studentId: 's1', studentName: 'Bé Gia Hân', identityVerified: false, pickerId: 'pk1'),
        ),
      ),
      verify: (b) {
        expect(b.state.actionFailure, const ValidationFailure(code: 'PICKUP_IDENTITY_REQUIRED'));
        verifyNever(() => repo.directHandover(any()));
        verifyNever(() => repo.confirmPickup(any()));
      },
    );

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      '409 trẻ đang điểm danh vắng → yêu cầu xác nhận ngoại lệ, chỉ gửi lại kèm forceAbsentHandover:true khi xác nhận',
      setUp: () {
        when(
          () => repo.directHandover(
            any(that: isA<DirectHandoverParams>().having((p) => p.forceAbsentHandover, 'force', false)),
          ),
        ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Học sinh đang điểm danh Vắng mặt')));
        when(
          () => repo.directHandover(
            any(that: isA<DirectHandoverParams>().having((p) => p.forceAbsentHandover, 'force', true)),
          ),
        ).thenAnswer((_) async => const Result.success('Đã xác nhận bàn giao'));
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_roster));
      },
      build: build,
      seed: () => const TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _roster),
      act: (b) async {
        const req = TeacherHandoverRequest(
          studentId: 's2',
          studentName: 'Bé Minh Khang',
          identityVerified: true,
          pickerId: 'pk2',
          pickerKey: 'pk2',
        );
        b.add(const TeacherPickupHandoverSubmitted(req));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(b.state.pendingAbsentRequest, req);
        expect(b.state.findStudent('s2')!.departed, isFalse);
        b.add(TeacherPickupHandoverSubmitted(req.copyWith(forceAbsentHandover: true)));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.pendingAbsentRequest, isNull);
        expect(b.state.actionStatus, SubmitStatus.success);
        verify(() => repo.directHandover(any())).called(2);
        verify(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'undo bàn giao BẮT BUỘC lý do: lý do rỗng bị chặn, lý do hợp lệ gọi server và reload roster',
      setUp: () {
        when(() => repo.undoHandover(pickupId: 'cp3', reason: 'Bấm nhầm học sinh'))
            .thenAnswer((_) async => const Result.success('Đã hoàn tác'));
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_roster));
      },
      build: build,
      seed: () => const TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _roster),
      act: (b) async {
        b.add(const TeacherPickupUndoRequested(pickupId: 'cp3', reason: '   '));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(b.state.actionFailure, const ValidationFailure(code: 'PICKUP_UNDO_REASON_REQUIRED'));
        expect(b.state.findStudent('s3')!.departed, isTrue);
        b.add(const TeacherPickupUndoRequested(pickupId: 'cp3', reason: 'Bấm nhầm học sinh'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.actionStatus, SubmitStatus.success);
        verify(() => repo.undoHandover(pickupId: 'cp3', reason: 'Bấm nhầm học sinh')).called(1);
        verify(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'double submit bàn giao bị chặn bởi droppable (chỉ gọi API 1 lần)',
      setUp: () {
        when(() => repo.confirmPickup(any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return const Result.success('OK');
        });
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_roster));
      },
      build: build,
      seed: () => const TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _roster),
      act: (b) {
        const req = TeacherHandoverRequest(
          studentId: 's1',
          studentName: 'Bé Gia Hân',
          identityVerified: true,
          scheduledPickupId: 'sp1',
        );
        b
          ..add(const TeacherPickupHandoverSubmitted(req))
          ..add(const TeacherPickupHandoverSubmitted(req));
      },
      wait: const Duration(milliseconds: 70),
      verify: (_) => verify(() => repo.confirmPickup(any())).called(1),
    );

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'đổi lớp hủy request cũ (Cancellation) và bỏ qua roster của lớp cũ',
      setUp: () {
        final slow = Completer<Result<PickupClassRoster>>();
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          final c = inv.namedArguments[#cancellation] as Cancellation?;
          c?.whenCancelled.then((_) {
            if (!slow.isCompleted) slow.complete(const Result.success(_roster));
          });
          return slow.future;
        });
        when(
          () => repo.getClassRoster(
            classroomId: 'c2',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupClassRoster(
              classroomId: 'c2',
              classroomName: 'Chồi 1',
              pickupDate: _today,
              summary: PickupRosterSummary(),
              roster: [],
            ),
          ),
        );
      },
      build: build,
      act: (b) async {
        b.add(const TeacherPickupClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const TeacherPickupClassChanged('c2'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.classroomId, 'c2');
        expect(b.state.status, LoadStatus.empty);
        expect(b.state.roster, isEmpty);
      },
    );

    blocTest<TeacherPickupBloc, TeacherPickupState>(
      'P1-02: 409 không phải ngoại lệ vắng trên học sinh đang vắng KHÔNG mở modal vắng và tự tải lại roster',
      setUp: () {
        when(() => repo.directHandover(any())).thenAnswer(
          (_) async => const Result.failure(
            ConflictFailure(message: 'Học sinh đã được xác nhận đón về trước đó trong ngày hôm nay'),
          ),
        );
        when(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_roster));
      },
      build: build,
      seed: () => const TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: _roster),
      act: (b) => b.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 's2',
            studentName: 'Bé Minh Khang',
            identityVerified: true,
            pickerId: 'pk2',
            pickerKey: 'pk2',
          ),
        ),
      ),
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.pendingAbsentRequest, isNull);
        expect(b.state.actionStatus, SubmitStatus.failure);
        expect(b.state.conflictReloaded, isTrue);
        expect(b.state.actionFailure, isA<ConflictFailure>());
        verify(
          () => repo.getClassRoster(
            classroomId: 'c1',
            pickupDate: _today,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );

    test('P1-08: đóng TeacherPickupBloc giữa lúc bàn giao/hoàn tác không ném StateError', () async {
      final handoverCompleter = Completer<Result<String?>>();
      when(() => repo.directHandover(any())).thenAnswer((_) => handoverCompleter.future);
      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: _today,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(_roster));

      final bloc = build();
      bloc.add(const TeacherPickupClassChanged('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 's1',
            studentName: 'Bé Gia Hân',
            identityVerified: true,
            pickerId: 'pk1',
            pickerKey: 'pk1',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final closeFuture = bloc.close();
      handoverCompleter.complete(const Result.success('Đã xác nhận'));
      await expectLater(closeFuture, completes);
    });

    test('P1-08: đóng TeacherPickupBloc giữa lúc hoàn tác không ném StateError', () async {
      final undoCompleter = Completer<Result<String?>>();
      when(() => repo.undoHandover(pickupId: 'cp3', reason: 'Nhầm bé')).thenAnswer((_) => undoCompleter.future);
      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: _today,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(_roster));

      final bloc = build();
      bloc.add(const TeacherPickupClassChanged('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const TeacherPickupUndoRequested(pickupId: 'cp3', reason: 'Nhầm bé'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final closeFuture = bloc.close();
      undoCompleter.complete(const Result.success('Đã hoàn tác'));
      await expectLater(closeFuture, completes);
    });

    test('T-R06-01: phân hoạch roster rời nhau, tách unmarked khỏi waiting và thống nhất summary với filter chip', () {
      const mixedRoster = PickupClassRoster(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        pickupDate: _today,
        // Cố tình mô phỏng summary backend cũ tính gộp/lệch để đảm bảo state tự nhất quán theo roster.
        summary: PickupRosterSummary(totalStudents: 5, presentCount: 2, departedCount: 1, waitingCount: 4),
        roster: [
          _waitingItem,
          PickupRosterItem(studentId: 's_late', fullName: 'Bé Đi Muộn', attendanceStatus: 'late', isPresentToday: true),
          PickupRosterItem(
            studentId: 's_unmarked',
            fullName: 'Bé Chưa Điểm Danh',
            attendanceStatus: 'unmarked',
            isPresentToday: false,
          ),
          _absentItem,
          _departedItem,
        ],
      );
      const state = TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, classRoster: mixedRoster);

      expect(state.totalCount, 5);
      expect(state.presentCount, 3); // s1 + s_late + s3(departed, present)
      expect(state.waitingCount, 2); // s1 + s_late
      expect(state.unmarkedCount, 1); // s_unmarked
      expect(state.departedCount, 1); // s3
      expect(state.absentCount, 1); // s2
      expect(state.waitingCount + state.unmarkedCount + state.departedCount + state.absentCount, state.totalCount);
      expect(state.countFor(PickupRosterFilter.waiting), state.waitingCount);
      // Mặc định filter = all hiển thị toàn bộ học sinh sắp xếp: Chờ đón -> Chưa ĐD -> Vắng (Đỏ) -> Đã đón về (Xanh).
      expect(state.filter, PickupRosterFilter.all);
      expect(state.visibleRoster.map((e) => e.studentId), ['s1', 's_late', 's_unmarked', 's2', 's3']);

      final waitingState = state.copyWith(filter: PickupRosterFilter.waiting);
      expect(waitingState.visibleRoster.map((e) => e.studentId), ['s1', 's_late']);

      final unmarkedState = state.copyWith(filter: PickupRosterFilter.unmarked);
      expect(unmarkedState.visibleRoster.map((e) => e.studentId), ['s_unmarked']);
    });
  });
}
