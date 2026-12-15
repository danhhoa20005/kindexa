import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../students/domain/usecases/student_usecases.dart';
import 'data/repositories/profile_request_repository_impl.dart';
import 'domain/repositories/profile_request_repository.dart';
import 'domain/usecases/profile_request_usecases.dart';
import 'presentation/bloc/profile_request_form_bloc.dart';
import 'presentation/bloc/profile_requests_bloc.dart';

/// Đăng ký phụ thuộc của feature `profile_requests`.
void registerProfileRequestsModule(GetIt sl) {
  sl
    ..registerLazySingleton<ProfileRequestRepository>(() => ProfileRequestRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetProfileChangeRequests(sl()))
    ..registerLazySingleton(() => CreateProfileChangeRequest(sl()))
    ..registerFactory(
      () => ProfileRequestsBloc(sl<GetProfileChangeRequests>(), getStudentDetail: sl<GetStudentDetail>()),
    )
    ..registerFactory(
      () => ProfileRequestFormBloc(
        getStudentDetail: sl<GetStudentDetail>(),
        createRequest: sl<CreateProfileChangeRequest>(),
        getProfileRequests: sl<GetProfileChangeRequests>(),
      ),
    );
}
