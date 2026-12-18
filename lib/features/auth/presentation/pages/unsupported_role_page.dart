import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';
import '../bloc/auth_bloc.dart';

/// Vai trò không phải parent/teacher (S03 — Spec §12): giải thích trung tính, không cho vào app.
class UnsupportedRolePage extends StatelessWidget {
  const UnsupportedRolePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (role, isSigningOut) = context.select<AuthBloc, (String, bool)>(
      (b) => (b.state.session?.user.rawRole ?? '', b.state.isSigningOut),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: AppEmptyState(
                icon: Icons.desktop_windows_outlined,
                illustrationAsset: AppAssets.illustrationSchool,
                title: l10n.authUnsupportedRoleTitle,
                message: l10n.authUnsupportedRoleMessage(role),
                action: AppButton(
                  label: l10n.authLogout,
                  icon: Icons.logout_rounded,
                  expand: false,
                  loading: isSigningOut,
                  onPressed: isSigningOut ? null : () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
