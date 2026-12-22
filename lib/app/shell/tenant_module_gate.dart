import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/failure.dart';
import '../../core/localization/l10n.dart';
import '../../core/session/tenant_modules.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_states.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../config/app_config.dart';
import '../di/injector.dart';

/// Kiểm tra cờ cấp bản dựng `CHAT_ENABLED` (`AppConfig.enableChat`, mặc định `true` — `HN9-013`).
bool isBuildChatEnabled() => !sl.isRegistered<AppConfig>() || sl<AppConfig>().enableChat;

/// Kiểm tra một module có đang bật cho tenant trong phiên hiện tại hay không.
///
/// NOTE: Trả `true` khi widget được dựng độc lập trong test không có `AuthBloc`,
/// trừ khi `module == TenantModules.chat` bị tắt cứng bởi `AppConfig.enableChat == false`.
bool isTenantModuleEnabled(BuildContext context, String module) {
  if (module == TenantModules.chat && !isBuildChatEnabled()) return false;
  try {
    return context.select<AuthBloc, bool>((b) => b.state.session?.tenant.isModuleEnabled(module) ?? true);
  } on ProviderNotFoundException {
    return true;
  }
}

/// Kiểm tra quy tắc `{ anyOf: [...] }` khớp `schoolAuthMiddleware.js:50-58` trên Khoa.
bool isAnyTenantModuleEnabled(BuildContext context, List<String> modules) {
  final effectiveModules = isBuildChatEnabled()
      ? modules
      : modules.where((m) => m != TenantModules.chat).toList(growable: false);
  if (effectiveModules.isEmpty) return false;
  try {
    return context.select<AuthBloc, bool>((b) => b.state.session?.tenant.isAnyModuleEnabled(effectiveModules) ?? true);
  } on ProviderNotFoundException {
    return true;
  }
}

/// Kiểm tra nhanh không đăng ký rebuild (dùng trong callback/event).
bool readTenantModuleEnabled(BuildContext context, String module) {
  if (module == TenantModules.chat && !isBuildChatEnabled()) return false;
  try {
    return context.read<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? true;
  } on ProviderNotFoundException {
    return true;
  }
}

/// Màn hình thông báo phân hệ đang bị SuperAdmin tắt cho trường (`MODULE_DISABLED_BY_SUPERADMIN`),
/// dùng chung cho cả [TenantModuleGate] trong tab shell và route `/module-unavailable`.
class ModuleUnavailableView extends StatelessWidget {
  const ModuleUnavailableView({super.key, this.title, this.onBackHome});

  final String? title;
  final VoidCallback? onBackHome;

  @override
  Widget build(BuildContext context) {
    const failure = ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN');
    return Scaffold(
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              leading: onBackHome == null ? null : BackButton(onPressed: onBackHome),
            ),
      body: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.page,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppErrorState(failure: failure),
              if (onBackHome != null) ...[
                const SizedBox(height: AppSpacing.xs),
                AppButton(label: context.l10n.commonBackHome, expand: false, onPressed: onBackHome),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Cổng bảo vệ giao diện cho các tab/màn hình theo `tenant.enabledModules`.
///
/// Hỗ trợ cả module đơn ([module]) lẫn nhóm điều kiện OR ([anyOf]).
/// Khi bị SuperAdmin tắt, hiển thị `MODULE_DISABLED_BY_SUPERADMIN` và KHÔNG
/// khởi tạo child (tránh gọi API 403 thừa), đồng thời giữ nguyên chỉ số tab.
class TenantModuleGate extends StatelessWidget {
  const TenantModuleGate({super.key, this.module, this.anyOf, this.anyOfForUser, required this.child, this.title})
    : assert(
        module != null || anyOf != null || anyOfForUser != null,
        'Either module, anyOf, or anyOfForUser must be provided',
      );

  final String? module;
  final List<String>? anyOf;
  final List<String> Function(AuthUser? user)? anyOfForUser;
  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    List<String>? resolvedAnyOf = anyOf;
    if (anyOfForUser != null) {
      AuthUser? user;
      try {
        user = context.select<AuthBloc, AuthUser?>((b) => b.state.session?.user);
      } on ProviderNotFoundException {
        user = null;
      }
      resolvedAnyOf = anyOfForUser!(user);
    }
    final enabled = resolvedAnyOf != null
        ? isAnyTenantModuleEnabled(context, resolvedAnyOf)
        : isTenantModuleEnabled(context, module!);
    if (enabled) return child;
    return ModuleUnavailableView(title: title);
  }
}
