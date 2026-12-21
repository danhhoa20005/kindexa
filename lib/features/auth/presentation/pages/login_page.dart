import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/auth_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/brand_mark.dart';
import '../widgets/login_form.dart';
import '../widgets/login_legal_footer.dart';

/// Màn hình đăng nhập tối giản, cân đối tỷ lệ thị giác và giữ chung một cây form
/// để mở bàn phím hoặc xoay ngang/dọc không làm mất dữ liệu đang nhập.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final size = MediaQuery.sizeOf(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final gutter = AppSpacing.screenGutter(size.width);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: Image.asset(
                isDark ? HoaNangBrandAssets.bgDarkSoft : HoaNangBrandAssets.bgLightSoft,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = size.width > size.height && constraints.maxWidth >= AppBreakpoints.mediumMin;
                  final inset = wide || keyboardOpen ? AppSpacing.xs : AppSpacing.md;
                  final bottomInset = wide || keyboardOpen ? inset : AppSpacing.xxl;
                  final maxWidth = wide ? 860.0 : 420.0;
                  final available = (constraints.maxWidth - gutter * 2).clamp(0.0, maxWidth);
                  final brandWidth = wide ? (available - AppSpacing.lg) * 0.42 : available;
                  final formWidth = wide ? available - brandWidth - AppSpacing.lg : available;
                  final cardPadding = formWidth < AppBreakpoints.compactMax ? AppSpacing.md : AppSpacing.lg;
                  return SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(gutter, inset, gutter, bottomInset),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - inset - bottomInset).clamp(0, double.infinity),
                      ),
                      child: Center(
                        child: Flex(
                          direction: wide ? Axis.horizontal : Axis.vertical,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: brandWidth,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!keyboardOpen || wide)
                                    HnStaggerReveal(index: 0, child: _LoginBrand(compact: wide || size.height < 720)),
                                  if (wide) const HnStaggerReveal(index: 2, child: _LoginHelp()),
                                ],
                              ),
                            ),
                            SizedBox(width: AppSpacing.lg, height: keyboardOpen ? 0 : AppSpacing.md),
                            SizedBox(
                              width: formWidth,
                              child: AppCard(
                                elevated3d: true,
                                padding: EdgeInsets.fromLTRB(cardPadding, cardPadding, cardPadding, AppSpacing.sm),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const _SignedOutBanner(),
                                    BlocSelector<AuthBloc, AuthState, String?>(
                                      selector: (s) => s.lastSchoolCode,
                                      builder: (context, lastSchoolCode) =>
                                          LoginForm(initialSchoolCode: lastSchoolCode),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!wide)
                              SizedBox(
                                width: available,
                                child: const HnStaggerReveal(index: 2, child: _LoginHelp()),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginBrand extends StatelessWidget {
  const _LoginBrand({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final diameter = compact ? AppSizes.avatarLg : AppSizes.avatarLg + AppSpacing.lg;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: AppPalette.ink.withValues(alpha: isDark ? 0.30 : 0.10),
                blurRadius: AppSpacing.md,
                offset: const Offset(0, AppSpacing.xxs),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxs),
            child: BrandMark(size: diameter, interactive: true),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        HoaNangLogoLockup(titleSize: compact ? 22 : 26),
      ],
    );
  }
}

class _LoginHelp extends StatelessWidget {
  const _LoginHelp();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Icon(Icons.lock_outline_rounded, size: AppSizes.iconMetadata, color: muted),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Flexible(
                child: Text(
                  context.l10n.authNoRegistration,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const LoginLegalFooter(),
        ],
      ),
    );
  }
}

/// Thông báo ngữ cảnh: hết phiên / khóa trường / trạng thái đăng xuất trung thực / đổi mật khẩu.
class _SignedOutBanner extends StatelessWidget {
  const _SignedOutBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocSelector<AuthBloc, AuthState, (SignedOutReason, Failure?, LogoutOutcome?)>(
      selector: (s) => (s.signedOutReason, s.sessionExpiredFailure, s.lastLogoutOutcome),
      builder: (context, data) {
        final (reason, expiredFailure, logoutOutcome) = data;
        final semantic = context.semantic;
        final (String? text, bool isWarning, bool isError) = switch (reason) {
          SignedOutReason.sessionExpired => (
            expiredFailure != null && expiredFailure is ForbiddenFailure
                ? failureMessage(l10n, expiredFailure)
                : l10n.authSessionExpired,
            true,
            false,
          ),
          SignedOutReason.passwordChanged => (l10n.authPasswordChangedRelogin, false, false),
          SignedOutReason.loggedOut => _logoutBanner(l10n, logoutOutcome),
          SignedOutReason.none => (null, false, false),
        };
        final Widget content;
        if (text == null) {
          content = const SizedBox.shrink();
        } else {
          final bgColor = isError
              ? semantic.dangerContainer
              : (isWarning ? semantic.warningContainer : semantic.infoContainer);
          final fgColor = isError ? semantic.danger : (isWarning ? semantic.warning : semantic.info);
          final icon = isError ? Icons.error_outline : (isWarning ? Icons.warning_amber_rounded : Icons.info_outline);
          content = Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: AppRadius.input,
                  border: Border.all(color: fgColor.withValues(alpha: 0.35), width: 1.2),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: fgColor, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        text,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: fgColor, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (MediaQuery.disableAnimationsOf(context)) {
          return content;
        }
        return AnimatedSize(
          duration: AppDurations.emphasis,
          curve: AppCurves.spatialStandard,
          alignment: Alignment.topCenter,
          child: content,
        );
      },
    );
  }

  /// SECURITY (HN-R02): Không bao giờ khẳng định đã thu hồi tất cả thiết bị
  /// trừ khi server trả xác nhận thành công và bộ nhớ cục bộ đã xóa sạch.
  static (String, bool, bool) _logoutBanner(AppLocalizations l10n, LogoutOutcome? outcome) {
    if (outcome == null) return (l10n.authLoggedOut, false, false);
    if (!outcome.localSessionCleared) {
      return (l10n.authLogoutLocalClearFailed, false, true);
    }
    if (outcome.allDevices) {
      return switch (outcome.remoteRevocation) {
        RemoteRevocationStatus.confirmed => (l10n.authLogoutAllConfirmed, false, false),
        RemoteRevocationStatus.unconfirmed => (l10n.authLogoutAllUnconfirmed, true, false),
        RemoteRevocationStatus.failed => (l10n.authLogoutAllFailed, false, true),
        RemoteRevocationStatus.notRequested => (l10n.authLogoutLocalOnly, true, false),
      };
    }
    if (outcome.remoteRevocation == RemoteRevocationStatus.unconfirmed ||
        outcome.remoteRevocation == RemoteRevocationStatus.failed) {
      return (l10n.authLogoutLocalOnly, true, false);
    }
    return (l10n.authLoggedOut, false, false);
  }
}
