import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/personal_profile_entities.dart';
import '../bloc/personal_profile_bloc.dart';
import '../widgets/personal_profile_sections.dart';
import 'personal_profile_edit_page.dart';

/// Tham số truyền qua `GoRouterState.extra` khi mở `/account/profile/edit` từ màn xem hồ sơ.
final class PersonalProfileEditArgs {
  const PersonalProfileEditArgs({required this.profile, required this.bloc});

  final PersonalProfile profile;
  final PersonalProfileBloc bloc;
}

/// Màn hình Hồ sơ cá nhân (`/account/profile`) dùng chung cho mọi vai trò.
class PersonalProfilePage extends StatelessWidget {
  const PersonalProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PersonalProfileBloc>()..add(const PersonalProfileStarted()),
      child: const PersonalProfileView(),
    );
  }
}

/// Nội dung màn Hồ sơ cá nhân (tách riêng để kiểm thử bằng MockBloc).
class PersonalProfileView extends StatefulWidget {
  const PersonalProfileView({super.key});

  @override
  State<PersonalProfileView> createState() => _PersonalProfileViewState();
}

class _PersonalProfileViewState extends State<PersonalProfileView> {
  bool _revealed = false;

  Future<void> _openEdit(PersonalProfile profile) async {
    final bloc = context.read<PersonalProfileBloc>();
    AuthBloc? authBloc;
    String? originUserId;
    String? originTenantId;
    try {
      authBloc = context.read<AuthBloc>();
      originUserId = authBloc.state.session?.user.id;
      originTenantId = authBloc.state.session?.tenant.id;
    } on ProviderNotFoundException {
      // NOTE: widget dựng độc lập trong test không có AuthBloc.
    }
    bloc.add(const PersonalProfileSubmitCleared());
    final router = GoRouter.maybeOf(context);
    final saved = router != null
        ? await context.push<bool>(
            AppPaths.personalProfileEdit,
            extra: PersonalProfileEditArgs(profile: profile, bloc: bloc),
          )
        : await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => BlocProvider.value(
                value: bloc,
                child: PersonalProfileEditPage(initial: profile),
              ),
            ),
          );
    if (saved == true && mounted) {
      final updated = bloc.state.profile;
      if (updated != null && authBloc != null) {
        authBloc.add(
          AuthUserProfileSynced(
            fullName: updated.fullName,
            phone: updated.phone,
            email: updated.email,
            userId: originUserId,
            tenantId: originTenantId,
          ),
        );
      }
      showLucianPopupToast(context, message: context.l10n.personalProfileSaveSuccess);
    }
  }

  String? _readSchoolName(BuildContext context) {
    try {
      return context.select<AuthBloc, String?>((b) => b.state.session?.tenant.name);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schoolName = _readSchoolName(context);
    return BlocListener<PersonalProfileBloc, PersonalProfileState>(
      listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
      listener: (context, state) =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.personalProfileTitle),
          actions: [
            PrivacyRevealButton(
              revealed: _revealed,
              onToggle: () => setState(() => _revealed = !_revealed),
              onAutoHide: () => setState(() => _revealed = false),
              showLabel: l10n.privacyShowSensitive,
              hideLabel: l10n.privacyHideSensitive,
              compact: true,
            ),
          ],
        ),
        body: BlocBuilder<PersonalProfileBloc, PersonalProfileState>(
          builder: (context, state) => AsyncContent(
            status: state.status,
            failure: state.failure,
            lastUpdated: state.lastUpdated,
            onRetry: () => context.read<PersonalProfileBloc>().add(const PersonalProfileStarted()),
            onRefresh: () async {
              final bloc = context.read<PersonalProfileBloc>()..add(const PersonalProfileRefreshed());
              await awaitBlocIdle(bloc, (s) => s.status.isBusy);
            },
            builder: (context) {
              final profile = state.profile!;
              final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
              return AppResponsiveFrame(
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                  children: [
                    if (state.lastUpdated != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: LastUpdatedLabel(time: state.lastUpdated),
                      ),
                    PersonalProfileSections(profile: profile, revealed: _revealed, schoolName: schoolName),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l10n.personalProfileEditAction,
                      icon: Icons.edit_outlined,
                      onPressed: () => _openEdit(profile),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: l10n.passwordTitle,
                      icon: Icons.key_outlined,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => context.push(AppPaths.changePassword),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
