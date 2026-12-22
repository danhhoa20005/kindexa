import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/leave_request_repository_impl.dart';
import 'domain/repositories/leave_request_repository.dart';
import 'domain/usecases/leave_request_usecases.dart';
import 'presentation/bloc/leave_request_form_bloc.dart';
import 'presentation/bloc/leave_request_list_bloc.dart';

/// Đăng ký phụ thuộc của feature `leave_requests`.
void registerLeaveRequestsModule(GetIt sl) {
  sl
    ..registerLazySingleton<LeaveRequestRepository>(() => LeaveRequestRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetLeaveRequests(sl()))
    ..registerLazySingleton(() => SubmitLeaveRequest(sl()))
    ..registerLazySingleton(() => CancelLeaveRequest(sl()))
    ..registerFactory(
      () => LeaveRequestListBloc(
        sl(),
        cancelLeaveRequest: sl(),
        repository: sl<LeaveRequestRepository>(),
        canCancelPendingLeave: false,
      ),
    )
    ..registerFactory(() => LeaveRequestFormBloc(sl(), getLeaveRequests: sl()));
}
