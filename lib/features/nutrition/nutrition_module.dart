import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import '../students/domain/usecases/student_usecases.dart';
import 'data/repositories/nutrition_repository_impl.dart';
import 'domain/repositories/nutrition_repository.dart';
import 'domain/usecases/nutrition_usecases.dart';
import 'presentation/bloc/nutrition_bloc.dart';

/// Đăng ký phụ thuộc của feature `nutrition`.
void registerNutritionModule(GetIt sl) {
  sl
    ..registerLazySingleton<NutritionRepository>(() => NutritionRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetWeeklyMenus(sl()))
    ..registerLazySingleton(() => GetClassroomDietaryAlerts(sl()))
    ..registerLazySingleton(() => GetMealServings(sl()))
    ..registerLazySingleton(() => GetPlannedClassServings(sl()))
    ..registerLazySingleton(() => ConfirmMealReceived(sl()))
    ..registerFactory(
      () => NutritionBloc(
        getWeeklyMenus: sl(),
        getDietaryAlerts: sl(),
        getMealServings: sl(),
        getPlannedClassServings: sl(),
        confirmMealReceived: sl(),
        repository: sl(),
        getStudentDetail: sl.isRegistered<GetStudentDetail>() ? sl<GetStudentDetail>() : null,
        isModuleEnabled: sl.isRegistered<AuthBloc>()
            ? (module) => sl<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? true
            : null,
      ),
    );
}
