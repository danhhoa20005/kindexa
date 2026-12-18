import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/attendance_repository_impl.dart';
import 'domain/entities/attendance_entities.dart';
import 'domain/repositories/attendance_repository.dart';
import 'domain/usecases/attendance_usecases.dart';
import 'presentation/bloc/parent_attendance_bloc.dart';
import 'presentation/bloc/teacher_attendance_bloc.dart';

/// Đăng ký phụ thuộc của feature `attendance`.
void registerAttendanceModule(GetIt sl) {
  sl
    ..registerLazySingleton<AttendanceRepository>(() => AttendanceRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetStudentAttendance(sl()))
    ..registerLazySingleton(() => GetClassAttendance(sl()))
    ..registerLazySingleton(() => SaveClassAttendance(sl()))
    ..registerFactory(() => ParentAttendanceBloc(sl()))
    ..registerFactory(
      () => TeacherAttendanceBloc(
        getClassStudents: sl(),
        getClassAttendance: sl(),
        saveClassAttendance: sl(),
        leaveLookup: sl.isRegistered<AttendanceLeaveLookup>() ? sl<AttendanceLeaveLookup>() : null,
      ),
    );
}
