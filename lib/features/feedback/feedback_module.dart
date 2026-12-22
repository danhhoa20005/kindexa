import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/feedback_repository_impl.dart';
import 'domain/repositories/feedback_repository.dart';
import 'domain/usecases/feedback_usecases.dart';
import 'presentation/bloc/feedback_form_bloc.dart';
import 'presentation/bloc/feedback_list_bloc.dart';

/// Đăng ký phụ thuộc của feature `feedback`.
void registerFeedbackModule(GetIt sl) {
  sl
    ..registerLazySingleton<FeedbackRepository>(() => FeedbackRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetFeedback(sl()))
    ..registerLazySingleton(() => SubmitFeedback(sl()))
    ..registerFactory(() => FeedbackListBloc(sl()))
    ..registerFactory(() => FeedbackFormBloc(sl(), getFeedback: sl()));
}
