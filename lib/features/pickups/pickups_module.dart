import 'package:get_it/get_it.dart';

import '../../core/formatting/formatters.dart';
import '../../core/network/api_client.dart';
import '../../core/session/session_events.dart';
import '../../core/storage/pending_write_marker_tracker.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'data/repositories/pickup_repository_impl.dart';
import 'domain/repositories/pickup_repository.dart';
import 'domain/usecases/pickup_otp_usecases.dart';
import 'domain/usecases/pickup_usecases.dart';
import 'presentation/bloc/create_pickup_bloc.dart';
import 'presentation/bloc/parent_pickup_bloc.dart';
import 'presentation/bloc/pickup_otp_reconciliation_memory.dart';
import 'presentation/bloc/teacher_pickup_bloc.dart';
import 'presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'presentation/bloc/teacher_pickup_otp_session_memory.dart';

/// Đăng ký phụ thuộc của feature `pickups`.
void registerPickupsModule(GetIt sl) {
  PickupOtpAccountScope? resolveOtpAccountScope() {
    if (!sl.isRegistered<AuthBloc>()) return null;
    final session = sl<AuthBloc>().state.session;
    if (session == null) return null;
    return (tenantId: session.tenant.id, userId: session.user.id);
  }

  PickupOtpReconciliationMemory.configureAccountResolver(resolveOtpAccountScope);
  TeacherPickupOtpSessionMemory.configureAccountResolver(resolveOtpAccountScope);
  if (sl.isRegistered<SessionEvents>()) {
    sl<SessionEvents>()
      ..registerCacheClearer(TeacherPickupOtpSessionMemory.clear)
      ..registerCacheClearer(PickupOtpReconciliationMemory.clear);
  }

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
    ..registerLazySingleton(() => SaveParentAuthorizedPickers(sl()))
    ..registerFactory(
      () => ParentPickupBloc(getPickups: sl(), getStudentDetail: sl(), cancelPickup: sl(), saveAuthorizedPickers: sl()),
    )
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
