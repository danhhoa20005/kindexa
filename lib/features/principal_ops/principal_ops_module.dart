import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../../core/session/session_events.dart';
import 'data/repositories/principal_drilldown_repository_impl.dart';
import 'data/repositories/principal_ops_repository_impl.dart';
import 'domain/repositories/principal_drilldown_repository.dart';
import 'domain/repositories/principal_ops_repository.dart';
import 'presentation/bloc/principal_approvals_bloc.dart';
import 'presentation/bloc/principal_dashboard_bloc.dart';
import 'presentation/bloc/principal_decision_history_bloc.dart';
import 'presentation/bloc/principal_directive_draft_memory.dart';
import 'presentation/bloc/principal_directives_history_bloc.dart';
import 'presentation/bloc/principal_menu_detail_bloc.dart';
import 'presentation/bloc/principal_module_drilldown_bloc.dart';
import 'presentation/bloc/principal_operations_bloc.dart';
import 'presentation/bloc/principal_reports_bloc.dart';

/// Đăng ký DI cho phân hệ Ban Giám hiệu (`principal_ops`).
void registerPrincipalOpsModule(GetIt sl) {
  if (sl.isRegistered<SessionEvents>()) {
    sl<SessionEvents>().registerCacheClearer(PrincipalDirectiveDraftMemory.clear);
  }
  sl
    ..registerLazySingleton<PrincipalOpsRepository>(() => PrincipalOpsRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton<PrincipalDrilldownRepository>(() => PrincipalDrilldownRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<PrincipalDashboardBloc>(() => PrincipalDashboardBloc(sl<PrincipalOpsRepository>()))
    ..registerFactory<PrincipalApprovalsBloc>(() => PrincipalApprovalsBloc(sl<PrincipalOpsRepository>()))
    ..registerFactory<PrincipalOperationsBloc>(() => PrincipalOperationsBloc(sl<PrincipalOpsRepository>()))
    ..registerFactory<PrincipalReportsBloc>(() => PrincipalReportsBloc(sl<PrincipalOpsRepository>()))
    ..registerFactory<PrincipalDecisionHistoryBloc>(
      () => PrincipalDecisionHistoryBloc(sl<PrincipalDrilldownRepository>()),
    )
    ..registerFactory<PrincipalMenuDetailBloc>(() => PrincipalMenuDetailBloc(sl<PrincipalDrilldownRepository>()))
    ..registerFactory<PrincipalDirectivesHistoryBloc>(
      () => PrincipalDirectivesHistoryBloc(sl<PrincipalDrilldownRepository>()),
    )
    ..registerFactory<PrincipalModuleDrilldownBloc>(
      () => PrincipalModuleDrilldownBloc(
        opsRepository: sl<PrincipalOpsRepository>(),
        drilldownRepository: sl<PrincipalDrilldownRepository>(),
      ),
    );
}
