import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/staff_timekeeping_repository_impl.dart';
import 'domain/repositories/staff_timekeeping_repository.dart';
import 'domain/usecases/staff_timekeeping_usecases.dart';
import 'presentation/bloc/internal_notices_bloc.dart';
import 'presentation/bloc/my_staffing_bloc.dart';
import 'presentation/bloc/my_timekeeping_bloc.dart';
import 'presentation/bloc/my_timesheets_bloc.dart';

/// Đăng ký phụ thuộc của feature `staff_timekeeping`.
void registerStaffTimekeepingModule(GetIt sl) {
  sl
    ..registerLazySingleton<StaffTimekeepingRepository>(() => StaffTimekeepingRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetMyTimekeeping(sl()))
    ..registerLazySingleton(() => SubmitTimekeepingCorrection(sl()))
    ..registerLazySingleton(() => GetMyStaffing(sl()))
    ..registerLazySingleton(() => GetMyTimesheets(sl()))
    ..registerLazySingleton(() => RespondTimesheet(sl()))
    ..registerLazySingleton(() => GetMyInternalNotices(sl()))
    ..registerFactory(
      () => MyTimekeepingBloc(
        getMyTimekeeping: sl(),
        submitCorrection: sl(),
        repository: sl<StaffTimekeepingRepository>(),
      ),
    )
    ..registerFactory(() => MyStaffingBloc(sl(), getInternalNotices: sl()))
    ..registerFactory(
      () =>
          MyTimesheetsBloc(getMyTimesheets: sl(), respondTimesheet: sl(), repository: sl<StaffTimekeepingRepository>()),
    )
    ..registerFactory(() => InternalNoticesBloc(sl()));
}
