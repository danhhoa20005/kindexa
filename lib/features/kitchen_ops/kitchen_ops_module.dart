import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/kitchen_ops_repository_impl.dart';
import 'domain/repositories/kitchen_ops_repository.dart';
import 'presentation/bloc/chef_daily_bloc.dart';
import 'presentation/bloc/chef_kitchen_history_bloc.dart';
import 'presentation/bloc/chef_menus_bloc.dart';
import 'presentation/bloc/chef_safety_inventory_bloc.dart';

/// Đăng ký DI cho phân hệ Bếp & Dinh dưỡng (`kitchen_ops`).
void registerKitchenOpsModule(GetIt sl) {
  sl
    ..registerLazySingleton<KitchenOpsRepository>(() => KitchenOpsRepositoryImpl(sl<ApiClient>()))
    ..registerFactoryParam<ChefDailyBloc, bool?, void>(
      (isKitchenHelper, _) => ChefDailyBloc(sl<KitchenOpsRepository>(), isKitchenHelper: isKitchenHelper ?? false),
    )
    ..registerFactoryParam<ChefMenusBloc, bool?, void>(
      (isKitchenHelper, _) => ChefMenusBloc(sl<KitchenOpsRepository>(), isKitchenHelper: isKitchenHelper ?? false),
    )
    ..registerFactoryParam<ChefSafetyInventoryBloc, bool?, void>(
      (isKitchenHelper, _) =>
          ChefSafetyInventoryBloc(sl<KitchenOpsRepository>(), isKitchenHelper: isKitchenHelper ?? false),
    )
    ..registerFactory<ChefKitchenHistoryBloc>(() => ChefKitchenHistoryBloc(sl<KitchenOpsRepository>()));
}
