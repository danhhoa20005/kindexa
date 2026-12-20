import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_auth_motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../bloc/auth_bloc.dart';

/// Form đăng nhập chuẩn Green & Sunshine (Spec §6.2 & §11.1).
/// - `L-01`: Chỉ xác nhận lưu mật khẩu Autofill sau khi `AuthStatus.authenticated`, hủy ngữ cảnh khi thất bại/mất mạng.
/// - `L-02`: Tô viền lỗi trên ô nhưng đặt thông báo lỗi bên dưới nút `Đăng nhập` để các ô và nút không bị nhảy vị trí.
/// - `S-04`: Tự bôi đen toàn bộ Mã trường được nhớ sẵn khi chạm vào + nút xóa nhanh, chống nhập chồng (`HOANANGHOANANG-A-A`).
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, this.initialSchoolCode});

  final String? initialSchoolCode;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  late final _schoolCode = TextEditingController(text: widget.initialSchoolCode ?? '');
  final _passwordFocus = FocusNode();
  final _schoolCodeFocus = FocusNode();
  int _shakeTick = 0;
  String? _usernameError;
  String? _passwordError;
  String? _schoolCodeError;
  String? _schoolCodeLockedUsername;

  @override
  void initState() {
    super.initState();
    _schoolCodeFocus.addListener(_onSchoolCodeFocusChanged);
  }

  void _onSchoolCodeFocusChanged() {
    if (!_schoolCodeFocus.hasFocus || _schoolCode.text.isEmpty) return;
    final len = _schoolCode.text.length;
    _schoolCode.selection = TextSelection(baseOffset: 0, extentOffset: len);
  }

  @override
  void didUpdateWidget(covariant LoginForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = (widget.initialSchoolCode ?? '').trim();
    if (incoming.isNotEmpty && incoming != (oldWidget.initialSchoolCode ?? '').trim()) {
      if (_schoolCode.text.trim().isEmpty) {
        _schoolCode.text = incoming;
      }
    }
  }

  @override
  void dispose() {
    _schoolCodeFocus.removeListener(_onSchoolCodeFocusChanged);
    _username.dispose();
    _password.dispose();
    _schoolCode.dispose();
    _passwordFocus.dispose();
    _schoolCodeFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final bloc = context.read<AuthBloc>();
    final requiresCode = bloc.state.requiresSchoolCode;
    final usernameErr = _username.text.trim().isEmpty ? l10n.authUsernameRequired : null;
    final passwordErr = _password.text.trim().isEmpty ? l10n.authPasswordRequired : null;
    final schoolCodeErr = (requiresCode && _schoolCode.text.trim().isEmpty) ? l10n.authSchoolCodeRequired : null;
    if (usernameErr != null || passwordErr != null || schoolCodeErr != null) {
      TextInput.finishAutofillContext(shouldSave: false);
      AppHaptics.light();
      setState(() {
        _usernameError = usernameErr;
        _passwordError = passwordErr;
        _schoolCodeError = schoolCodeErr;
        _shakeTick++;
      });
      return;
    }
    if (_usernameError != null || _passwordError != null || _schoolCodeError != null) {
      setState(() {
        _usernameError = null;
        _passwordError = null;
        _schoolCodeError = null;
      });
    }
    bloc.add(
      AuthLoginRequested(
        username: _username.text,
        password: _password.text,
        schoolCode: requiresCode ? _schoolCode.text : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (a, b) =>
          (a.loginStatus != b.loginStatus && b.loginStatus == SubmitStatus.failure) ||
          (a.status != b.status && b.status == AuthStatus.authenticated),
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          TextInput.finishAutofillContext();
          return;
        }
        if (state.loginStatus == SubmitStatus.failure) {
          TextInput.finishAutofillContext(shouldSave: false);
          AppHaptics.light();
          setState(() {
            if (state.requiresSchoolCode) {
              _schoolCodeLockedUsername = _username.text.trim().toLowerCase();
            }
            _shakeTick++;
          });
        }
      },
      buildWhen: (a, b) =>
          a.loginStatus != b.loginStatus ||
          a.loginFailure != b.loginFailure ||
          a.requiresSchoolCode != b.requiresSchoolCode,
      builder: (context, state) {
        final needsCode = state.requiresSchoolCode;
        final submitting = state.loginStatus == SubmitStatus.submitting;
        final fieldErrors = <String>[?_usernameError, ?_passwordError, ?_schoolCodeError];

        return LucianErrorShake(
          shakeTrigger: _shakeTick,
          child: AutofillGroup(
            onDisposeAction: AutofillContextAction.cancel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.authUsername,
                  hint: l10n.ptCalmAuthUsernameHint,
                  controller: _username,
                  hasErrorOverride: _usernameError != null,
                  prefixIcon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  onChanged: (value) {
                    if (_usernameError != null) setState(() => _usernameError = null);
                    if (needsCode) {
                      final locked = _schoolCodeLockedUsername ?? _username.text.trim().toLowerCase();
                      if (value.trim().toLowerCase() != locked) {
                        _schoolCodeLockedUsername = null;
                        _schoolCode.clear();
                        if (_schoolCodeError != null) setState(() => _schoolCodeError = null);
                        context.read<AuthBloc>().add(const AuthSchoolCodeRequirementReset());
                      }
                    }
                  },
                  onSubmitted: (_) => _passwordFocus.requestFocus(),
                  enabled: !submitting,
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                AppTextField(
                  label: l10n.authPassword,
                  hint: l10n.ptCalmAuthPasswordHint,
                  controller: _password,
                  hasErrorOverride: _passwordError != null,
                  focusNode: _passwordFocus,
                  obscure: true,
                  prefixIcon: Icons.lock_outline_rounded,
                  textInputAction: needsCode ? TextInputAction.next : TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) {
                    if (_passwordError != null) setState(() => _passwordError = null);
                  },
                  onSubmitted: (_) => needsCode ? _schoolCodeFocus.requestFocus() : _submit(),
                  enabled: !submitting,
                ),
                AnimatedSize(
                  duration: reducedMotion ? const Duration(milliseconds: 1) : AppDurations.standard,
                  curve: Curves.easeOut,
                  child: needsCode
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm + 2),
                          child: AppTextField(
                            label: l10n.authSchoolCode,
                            hint: l10n.authSchoolCodeHint,
                            controller: _schoolCode,
                            focusNode: _schoolCodeFocus,
                            hasErrorOverride: _schoolCodeError != null,
                            prefixIcon: Icons.school_outlined,
                            textCapitalization: TextCapitalization.characters,
                            helperText: state.requiresSchoolCode ? l10n.authSchoolCodeRequired : null,
                            suffixOverride: _schoolCode.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: l10n.commonClose,
                                    onPressed: submitting
                                        ? null
                                        : () {
                                            _schoolCode.clear();
                                            setState(() => _schoolCodeError = null);
                                            _schoolCodeFocus.requestFocus();
                                          },
                                    icon: const Icon(Icons.cancel_outlined, size: 18),
                                  ),
                            onChanged: (_) {
                              setState(() {
                                if (_schoolCodeError != null) _schoolCodeError = null;
                              });
                            },
                            onSubmitted: (_) => _submit(),
                            enabled: !submitting,
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(label: l10n.authSubmit, onPressed: _submit, loading: submitting),
                for (final err in fieldErrors) _ErrorBanner(message: err),
                if (state.loginFailure != null) _ErrorBanner(message: _loginError(l10n, state.loginFailure!)),
                const SizedBox(height: AppSpacing.xxs),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    ),
                    onPressed: () => _showForgotPassword(context, l10n),
                    child: Text(l10n.authForgotPassword),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Thông điệp lỗi đăng nhập theo mã backend (đồng bộ `schoolAuthController.js`).
  static String _loginError(AppLocalizations l10n, Failure failure) => switch (failure.code) {
    'SCHOOL_CODE_REQUIRED' => l10n.authSchoolCodeRequired,
    'ACCOUNT_LOCKED' => l10n.authAccountLocked,
    'CAMPUS_LOCKED' => AppLocale.serverMessageOr(failure.message, l10n.authCampusLocked, locale: l10n.localeName),
    'TENANT_SUSPENDED' => l10n.authTenantSuspended,
    'MAINTENANCE_MODE' => AppLocale.serverMessageOr(failure.message, l10n.errorMaintenance, locale: l10n.localeName),
    'BOT_DETECTED' => l10n.errorForbidden,
    'EMPTY_CREDENTIALS' => l10n.authEmptyCredentials,
    _ when failure is UnauthorizedFailure => AppLocale.serverMessageOr(
      failure.message,
      l10n.authInvalidCredentials,
      locale: l10n.localeName,
    ),
    _ => failureMessage(l10n, failure),
  };

  void _showForgotPassword(BuildContext context, AppLocalizations l10n) {
    showAppInfoDialog(
      context,
      title: l10n.authForgotPassword,
      message: l10n.authForgotPasswordMessage,
      actionLabel: l10n.commonClose,
      icon: Icons.lock_reset_rounded,
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs + 2),
          decoration: BoxDecoration(
            color: semantic.dangerContainer,
            borderRadius: AppRadius.input,
            border: Border.all(color: semantic.danger.withValues(alpha: 0.45), width: AppSizes.borderWidth),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, color: semantic.danger, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: semantic.danger, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
