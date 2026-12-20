import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/change_password_bloc.dart';

/// Đổi mật khẩu. Thành công → buộc đăng nhập lại (authVersion tăng).
class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChangePasswordBloc>(),
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.passwordTitle)),
        body: const SafeArea(child: _ChangePasswordForm()),
      ),
    );
  }
}

class _ChangePasswordForm extends StatefulWidget {
  const _ChangePasswordForm();

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool get _isDirty => _current.text.isNotEmpty || _new.text.isNotEmpty || _confirm.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _current.addListener(_onChanged);
    _new.addListener(_onChanged);
    _confirm.addListener(_onChanged);
  }

  void _onChanged() {
    if (!mounted) return;
    final bloc = context.read<ChangePasswordBloc>();
    if (bloc.state.status == SubmitStatus.failure) {
      bloc.add(const ChangePasswordErrorCleared());
    }
    setState(() {});
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ChangePasswordBloc>().add(
      ChangePasswordSubmitted(currentPassword: _current.text, newPassword: _new.text, confirmPassword: _confirm.text),
    );
  }

  @override
  void dispose() {
    _current
      ..removeListener(_onChanged)
      ..dispose();
    _new
      ..removeListener(_onChanged)
      ..dispose();
    _confirm
      ..removeListener(_onChanged)
      ..dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (a, b) => a.passwordReconciledTick != b.passwordReconciledTick,
      listener: (context, _) => context.read<ChangePasswordBloc>().add(const ChangePasswordUnknownCleared()),
      child: BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
        listenWhen: (a, b) => b.status == SubmitStatus.success && a.status != b.status,
        listener: (context, _) {
          TextInput.finishAutofillContext();
          context.read<AuthBloc>().add(const AuthPasswordChanged());
        },
        builder: (context, state) {
          final busy = state.status == SubmitStatus.submitting;
          final failure = state.status == SubmitStatus.failure ? state.failure : null;
          final isUnknownWrite =
              failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;
          final locked = busy || isUnknownWrite;
          final currentErr = switch (failure) {
            ValidationFailure(code: 'CURRENT_REQUIRED') => l10n.commonRequiredField,
            BadRequestFailure() => l10n.passwordWrongCurrent,
            _ => null,
          };
          final newErr = switch (failure) {
            ValidationFailure(code: 'PASSWORD_LENGTH') => l10n.passwordLength,
            ValidationFailure(code: 'PASSWORD_SAME') => l10n.passwordSame,
            _ => null,
          };
          final confirmErr = switch (failure) {
            ValidationFailure(code: 'PASSWORD_MISMATCH') => l10n.passwordMismatch,
            _ when failure != null && !isUnknownWrite && currentErr == null && newErr == null => failureMessage(
              l10n,
              failure,
            ),
            _ => null,
          };
          final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
          return FormGuardScope(
            isDirty: _isDirty && state.status != SubmitStatus.success,
            saving: locked,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
                child: AutofillGroup(
                  onDisposeAction: AutofillContextAction.cancel,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.xl),
                    children: [
                      if (isUnknownWrite) ...[
                        AppUnknownWriteState(
                          title: l10n.acctUnknownWriteTitle,
                          message: l10n.acctUnknownWriteFallback,
                          reconcileLabel: l10n.attendanceReloadStatus,
                          onReconcile: () => context.read<AuthBloc>().add(const AuthPasswordReconcileRequested()),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(l10n.passwordRule, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: l10n.passwordCurrent,
                        controller: _current,
                        obscure: true,
                        enabled: !locked,
                        errorText: currentErr,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => _newFocus.requestFocus(),
                        autofillHints: const [AutofillHints.password],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.passwordNew,
                        controller: _new,
                        focusNode: _newFocus,
                        obscure: true,
                        enabled: !locked,
                        maxLength: 72,
                        errorText: newErr,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => _confirmFocus.requestFocus(),
                        autofillHints: const [AutofillHints.newPassword],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppTextField(
                        label: l10n.passwordConfirm,
                        controller: _confirm,
                        focusNode: _confirmFocus,
                        obscure: true,
                        enabled: !locked,
                        maxLength: 72,
                        errorText: confirmErr,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!locked) _submit();
                        },
                        autofillHints: const [AutofillHints.newPassword],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppButton(label: l10n.passwordSubmit, loading: busy, onPressed: isUnknownWrite ? null : _submit),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
