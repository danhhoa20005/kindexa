import 'package:get_it/get_it.dart';

import '../../core/formatting/formatters.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/pending_write_marker_tracker.dart';
import 'data/repositories/pickup_repository_impl.dart';
import 'domain/repositories/pickup_repository.dart';
import 'domain/usecases/pickup_otp_usecases.dart';
import 'domain/usecases/pickup_usecases.dart';
import 'presentation/bloc/create_pickup_bloc.dart';
import 'presentation/bloc/parent_pickup_bloc.dart';
import 'presentation/bloc/teacher_pickup_bloc.dart';
import 'presentation/bloc/teacher_pickup_otp_bloc.dart';

/// Đăng ký phụ thuộc của feature `pickups`.
void registerPickupsModule(GetIt sl) {
  sl
    ..registerLazySingleton<PickupRepository>(() => PickupRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetStudentPickups(sl()))
    ..registerLazySingleton(() => CreatePickup(sl(), today: SchoolTime.todayKey))
    ..registerLazySingleton(() => CancelPickup(sl()))
    ..registerLazySingleton(() => GetPickupClassRoster(sl()))
    ..registerLazySingleton(() => ConfirmPickup(sl()))
    ..registerLazySingleton(() => DirectHandover(sl()))
    ..registerLazySingleton(() => UndoHandover(sl()))
    ..registerLazySingleton(() => SearchPickupStudents(sl()))
    ..registerLazySingleton(() => RequestPickupOtp(sl()))
    ..registerLazySingleton(() => VerifyPickupOtp(sl()))
    ..registerFactory(() => ParentPickupBloc(getPickups: sl(), getStudentDetail: sl(), cancelPickup: sl()))
    ..registerFactory(() => CreatePickupBloc(getStudentDetail: sl(), createPickup: sl(), getPickups: sl()))
    ..registerFactory(
      () => TeacherPickupBloc(
        getRoster: sl(),
        confirmPickup: sl(),
        directHandover: sl(),
        undoHandover: sl(),
        pendingWriteTracker: sl.isRegistered<ScopedPendingWriteTracker>() ? sl<ScopedPendingWriteTracker>() : null,
      ),
    )
    ..registerFactory(() => TeacherPickupOtpBloc(searchStudents: sl(), requestOtp: sl(), verifyOtp: sl()));
}
