import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/widgets/hn_role_account_button.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../router/app_paths.dart';

/// Nút avatar tài khoản trên thanh đầu trang vận hành (`HnManagementTopBar`) cho 5 vai trò nghiệp vụ:
/// tự động lấy tên hiển thị từ `AuthBloc` (an toàn khi chạy widget test độc lập) và điều hướng sang `/<role>/account`.
class HnRoleAccountButton extends StatelessWidget {
  const HnRoleAccountButton({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    String displayName = 'Kindexa';
    try {
      final sessionName = context.select<AuthBloc, String>((b) => b.state.session?.user.displayName ?? '');
      if (sessionName.trim().isNotEmpty) {
        displayName = sessionName.trim();
      }
    } on ProviderNotFoundException {
      // Widget test độc lập không bọc AuthBloc.
    }
    return HnTopBarAccountButton(
      displayName: displayName,
      tooltip: context.l10n.navMenu,
      onTap: () => GoRouter.maybeOf(context)?.go(AppPaths.forRole(role, '/account')),
    );
  }
}
