import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_mascot.dart';
import '../../../../core/widgets/lucian_section_switcher.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/brand_mark.dart';
import '../widgets/onboarding_typography.dart';

/// Màn khởi động (S01) chuẩn ảnh 1 (`Chào mừng đến Kindexa`):
/// sử dụng ảnh gốc chính thức (`splash_welcome.webp`) với lá xanh non, icon Mầm Non tỏa sáng
/// ở chính giữa và đồi cỏ xanh dưới chân; phủ chữ nhãn dán **"Chào mừng đến Kindexa"**
/// phía trên icon, giữ nền sạch thoáng (không hiển thị khung chữ kiểm tra đăng nhập làm rối UI/UX).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _titleFade;
  late final Animation<double> _titleSlide;
  late final Animation<double> _artScale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 680));
    _artScale = Tween<double>(
      begin: 1.03,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 0.85, curve: Curves.easeOut),
    );
    _titleSlide = Tween<double>(begin: -10.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.90, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Giải mã trước ảnh Splash và 3 trang Onboarding để chuyển cảnh mượt, không chớp nền.
    for (final asset in const [
      HoaNangBrandAssets.splashWelcomeArt,
      HoaNangBrandAssets.onboardingArt1,
      HoaNangBrandAssets.onboardingArt2,
      HoaNangBrandAssets.onboardingArt3,
    ]) {
      unawaited(precacheImage(AssetImage(asset), context).catchError((Object _) {}));
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final size = MediaQuery.sizeOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final compact = size.width < AppBreakpoints.compactMax;
    // Đặt khối tiêu đề "Chào mừng đến Kindexa" cân đối trong khoảng sáng giữa tán lá và icon Mầm Non.
    final headerTopGap = (size.height * 0.135 - safeTop * 0.55).clamp(48.0, 114.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppPalette.darkBackground : AppPalette.splashBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  if (reducedMotion || _controller.isCompleted) return child!;
                  return Transform.scale(scale: _artScale.value, child: child);
                },
                child: Image.asset(
                  HoaNangBrandAssets.splashWelcomeArt,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: isDark ? AppPalette.darkBackground : AppPalette.splashBackground,
                    child: const Center(child: BrandMark(size: 148, variant: BrandMarkVariant.appIcon)),
                  ),
                ),
              ),
            ),
            if (isDark) ExcludeSemantics(child: ColoredBox(color: AppPalette.darkBackground.withValues(alpha: 0.28))),
            SafeArea(
              child: BlocBuilder<AuthBloc, AuthState>(
                buildWhen: (a, b) => a.restoreFailure != b.restoreFailure || a.status != b.status,
                builder: (context, state) {
                  final offline = state.restoreFailure != null;
                  return LucianSectionSwitcher(
                    sectionKey: ValueKey<bool>(offline),
                    child: offline
                        ? ColoredBox(
                            color: (isDark ? AppPalette.darkBackground : AppPalette.ink).withValues(alpha: 0.56),
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 400),
                                  child: AppCard(
                                    elevated3d: true,
                                    padding: const EdgeInsets.all(AppSpacing.lg),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        const Center(
                                          child: HnMascot(
                                            pose: HnMascotPose.patient,
                                            size: 112,
                                            animateEntrance: false,
                                            interactive: true,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.md),
                                        Text(
                                          state.restoreFailure is NetworkFailure
                                              ? l10n.authSplashOffline
                                              : failureMessage(l10n, state.restoreFailure!),
                                          style: theme.textTheme.bodyLarge,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        AppButton(
                                          label: l10n.commonRetry,
                                          icon: Icons.refresh_rounded,
                                          onPressed: () => context.read<AuthBloc>().add(const AuthStarted()),
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        AppButton(
                                          label: l10n.authSwitchAccount,
                                          variant: AppButtonVariant.outlined,
                                          onPressed: () =>
                                              context.read<AuthBloc>().add(const AuthSwitchAccountRequested()),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(AppSpacing.lg, headerTopGap, AppSpacing.lg, AppSpacing.xl),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 460),
                                child: AnimatedBuilder(
                                  animation: _controller,
                                  builder: (context, child) {
                                    if (reducedMotion || _controller.isCompleted) return child!;
                                    return FadeTransition(
                                      opacity: _titleFade,
                                      child: Transform.translate(offset: Offset(0, _titleSlide.value), child: child),
                                    );
                                  },
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const StickerSparkleRays(width: 58, height: 22),
                                      const SizedBox(height: 2),
                                      StickerText(
                                        l10n.authSplashWelcomePrefix,
                                        color: AppPalette.splashStickerGreen,
                                        topColor: AppPalette.splashStickerGreenTop,
                                        fontSize: compact ? 27 : 30,
                                        strokeWidth: 9.5,
                                      ),
                                      StickerText(
                                        l10n.authBrandShort,
                                        color: AppPalette.splashStickerAmber,
                                        topColor: AppPalette.splashStickerAmberTop,
                                        fontSize: compact ? 44 : 50,
                                        strokeWidth: 11.8,
                                        lineHeight: 1.04,
                                      ),
                                      const SizedBox(height: 2),
                                      const StickerSmileArc(width: 118, height: 11),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        l10n.authSplashTagline,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.bodyLarge?.copyWith(
                                          fontSize: compact ? 14.5 : 15.5,
                                          height: 1.32,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : AppPalette.splashTaglineInk,
                                          shadows: isDark
                                              ? const [Shadow(color: AppPalette.splashTaglineShadowDark, blurRadius: 8)]
                                              : const [
                                                  Shadow(color: AppPalette.splashTaglineShadowLight, blurRadius: 8),
                                                ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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
