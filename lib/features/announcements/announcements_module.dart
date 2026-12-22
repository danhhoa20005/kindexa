import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'data/repositories/announcements_repository_impl.dart';
import 'domain/repositories/announcements_repository.dart';
import 'domain/usecases/announcements_usecases.dart';
import 'presentation/bloc/announcement_form_bloc.dart';
import 'presentation/bloc/announcements_bloc.dart';

/// Đăng ký phụ thuộc của feature `announcements`.
void registerAnnouncementsModule(GetIt sl) {
  sl
    ..registerLazySingleton<AnnouncementsRepository>(() => AnnouncementsRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetAnnouncements(sl()))
    ..registerLazySingleton(() => CreateAnnouncement(sl()))
    ..registerFactory(
      () => AnnouncementsBloc(
        sl(),
        repository: sl<AnnouncementsRepository>(),
        isModuleEnabled: sl.isRegistered<AuthBloc>()
            ? (module) => sl<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? true
            : null,
      ),
    )
    ..registerFactory(() => AnnouncementFormBloc(sl(), getAnnouncements: sl()));
}
