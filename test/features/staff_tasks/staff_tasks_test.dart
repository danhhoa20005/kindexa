import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/staff_tasks/data/mappers/staff_tasks_mapper.dart';
import 'package:school_mobile/features/staff_tasks/data/repositories/staff_tasks_repository_impl.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/domain/repositories/staff_tasks_repository.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';

class _MockStaffTasksRepo extends Mock implements StaffTasksRepository {}

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('StaffTasksMapper & StaffTasksRepositoryImpl', () {
    test('ánh xạ đầy đủ DTO PrincipalTask và truyền query priority lên GET /reports/principal-tasks', () async {
      final task = StaffTasksMapper.task({
        '_id': 't1',
        'title': 'Kiểm tra kho bếp cuối tuần',
        'description': 'Đối chiếu lô thực phẩm sắp hết hạn',
        'department': 'chef',
        'status': 'in_progress',
        'priority': 'urgent',
        'assignedTo': 'u2',
        'assignedToName': 'Bếp trưởng Minh',
        'assignedByName': 'Hiệu trưởng Lan',
        'resultNote': 'Đã đối chiếu 100%',
        'dueDate': '2026-12-05T00:00:00.000Z',
        'isOverdue': true,
      });
      expect(task.id, 't1');
      expect(task.department, 'chef');
      expect(task.status, PrincipalTaskStatus.inProgress);
      expect(task.priority, PrincipalTaskPriority.urgent);
      expect(task.isOverdue, isTrue);

      final opt = StaffTasksMapper.staffOption({'_id': 'u2', 'name': 'Bếp trưởng Minh', 'role': 'chef'});
      expect(opt.id, 'u2');
      expect(opt.name, 'Bếp trưởng Minh');

      final api = _MockApiClient();
      final repoImpl = StaffTasksRepositoryImpl(api);
      when(
        () => api.get(
          ApiEndpoints.principalTasks,
          query: {'limit': 50, 'priority': 'urgent'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': <Object?>[]});

      final res = await repoImpl.getMyTasks(priority: 'urgent');
      expect(res.isSuccess, isTrue);

      when(
        () => api.post(
          ApiEndpoints.principalTasks,
          body: {
            'title': 'Kiểm tra kho',
            'description': '',
            'department': 'chef',
            'priority': 'normal',
            'deduplicationKey': 'dedup-123',
          },
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'_id': 't2', 'title': 'Kiểm tra kho', 'department': 'chef', 'status': 'pending_acceptance'},
        },
      );
      final created = await repoImpl.createTask(
        title: 'Kiểm tra kho',
        department: 'chef',
        deduplicationKey: 'dedup-123',
      );
      expect(created.isSuccess, isTrue);
      expect(created.valueOrNull?.id, 't2');
    });
  });

  group('StaffTasksBloc', () {
    late _MockStaffTasksRepo repo;
    const sampleTask = PrincipalTask(
      id: 't1',
      title: 'Rà soát học phí tháng 12',
      description: 'Báo cáo trước 16h',
      department: 'accountant',
      status: PrincipalTaskStatus.pendingAcceptance,
      priority: PrincipalTaskPriority.high,
    );

    setUp(() {
      repo = _MockStaffTasksRepo();
    });

    blocTest<StaffTasksBloc, StaffTasksState>(
      'tải danh sách nhiệm vụ thành công',
      build: () {
        when(
          () => repo.listTasks(
            status: any(named: 'status'),
            department: any(named: 'department'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([sampleTask]));
        return StaffTasksBloc(repo);
      },
      act: (bloc) => bloc.add(const StaffTasksLoaded()),
      expect: () => [
        isA<StaffTasksState>().having((s) => s.status, 'status', LoadStatus.loading),
        isA<StaffTasksState>()
            .having((s) => s.status, 'status', LoadStatus.success)
            .having((s) => s.tasks.length, 'tasks', 1),
      ],
    );

    blocTest<StaffTasksBloc, StaffTasksState>(
      'STT 85: lọc theo mức độ ưu tiên (priorityFilter) gửi đúng tham số priority lên repository',
      build: () {
        when(
          () => repo.listTasks(
            status: null,
            department: null,
            priority: 'high',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([sampleTask]));
        return StaffTasksBloc(repo);
      },
      act: (bloc) => bloc.add(const StaffTasksLoaded(priorityFilter: 'high')),
      verify: (bloc) {
        expect(bloc.state.priorityFilter, 'high');
        expect(bloc.state.tasks, const [sampleTask]);
      },
    );

    blocTest<StaffTasksBloc, StaffTasksState>(
      'cập nhật trạng thái hoàn tất nhiệm vụ và tải lại danh sách',
      build: () {
        const completed = PrincipalTask(
          id: 't1',
          title: 'Rà soát học phí tháng 12',
          description: 'Báo cáo trước 16h',
          department: 'accountant',
          status: PrincipalTaskStatus.completed,
          priority: PrincipalTaskPriority.high,
          resultNote: 'Đã chốt sổ 100%',
        );
        when(
          () => repo.updateTaskStatus(
            taskId: 't1',
            status: PrincipalTaskStatus.completed,
            note: '',
            resultNote: 'Đã chốt sổ 100%',
          ),
        ).thenAnswer((_) async => const Result.success(completed));
        when(
          () => repo.listTasks(
            status: any(named: 'status'),
            department: any(named: 'department'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([completed]));
        return StaffTasksBloc(repo);
      },
      act: (bloc) => bloc.add(
        const StaffTaskStatusUpdated(
          taskId: 't1',
          status: PrincipalTaskStatus.completed,
          resultNote: 'Đã chốt sổ 100%',
        ),
      ),
      expect: () => [
        isA<StaffTasksState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.submitting),
        isA<StaffTasksState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.success),
        isA<StaffTasksState>().having((s) => s.tasks.first.status, 'status', PrincipalTaskStatus.completed),
        isA<StaffTasksState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
      ],
    );

    test('DATA-03 & STATE-04: PrincipalTaskStatus.unknown, hủy tải cũ khi đổi filter, expose staffFailure & chặn gửi đồng thời', () async {
      expect(PrincipalTaskStatus.fromApi('archived_legacy'), PrincipalTaskStatus.unknown);
      expect(PrincipalTaskStatus.filterableValues.contains(PrincipalTaskStatus.unknown), isFalse);

      final slowPending = Completer<Result<List<PrincipalTask>>>();
      Cancellation? firstCancel;
      when(
        () => repo.listTasks(
          status: PrincipalTaskStatus.pendingAcceptance,
          department: null,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return slowPending.future;
      });
      when(
        () => repo.listTasks(
          status: PrincipalTaskStatus.completed,
          department: null,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.listDepartmentStaff(
          department: 'teacher',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

      final bloc = StaffTasksBloc(repo);
      bloc.add(const StaffTasksLoaded(statusFilter: PrincipalTaskStatus.pendingAcceptance));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const StaffTasksLoaded(statusFilter: PrincipalTaskStatus.completed));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(firstCancel?.isCancelled, isTrue);
      slowPending.complete(const Result.success([sampleTask]));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.statusFilter, PrincipalTaskStatus.completed);
      expect(bloc.state.tasks, isEmpty);
      expect(bloc.state.status, LoadStatus.empty);

      bloc.add(const StaffTasksDepartmentStaffLoaded(department: 'teacher'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.staffFailure, const NetworkFailure());

      await bloc.close();
    });
  });
}
