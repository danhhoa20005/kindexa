import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../widgets/brand_mark.dart';
import '../widgets/onboarding_typography.dart';

/// Màn giới thiệu 3 bước chuẩn bộ 4 ảnh `mamnon` kèm nút màu xanh **"Tiếp tục"** dưới đáy:
/// 1. **Khám phá ngôi trường**
/// 2. **Học mà chơi**
/// 3. **Kết nối yêu thương**
///
/// Chỉ giữ tiêu đề nhãn dán gọn sạch trên nền trời xanh và tranh minh họa thoáng mắt,
/// không phủ khung mô tả phụ che bầu trời / đám mây / cầu vồng.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, this.onCompleted});

  /// Callback khi người dùng hoàn tất 3 bước giới thiệu.
  final VoidCallback? onCompleted;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _page = 0;
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    for (final asset in const [
      HoaNangBrandAssets.onboardingArt1,
      HoaNangBrandAssets.onboardingArt2,
      HoaNangBrandAssets.onboardingArt3,
    ]) {
      unawaited(precacheImage(AssetImage(asset), context).catchError((Object _) {}));
    }
  }

  List<_OnboardingSlide> _buildSlides(AppLocalizations l10n) => <_OnboardingSlide>[
    _OnboardingSlide(
      imageAsset: HoaNangBrandAssets.onboardingArt1,
      line1: l10n.authOnboardingSlide1Line1,
      line2: l10n.authOnboardingSlide1Line2,
      sparkleKind: _SlideSparkleKind.flankGold,
    ),
    _OnboardingSlide(
      imageAsset: HoaNangBrandAssets.onboardingArt2,
      line1: l10n.authOnboardingSlide2Line1,
      line2: l10n.authOnboardingSlide2Line2,
      singleLineMixed: true,
      sparkleKind: _SlideSparkleKind.topRightGold,
    ),
    _OnboardingSlide(
      imageAsset: HoaNangBrandAssets.onboardingArt3,
      line1: l10n.authOnboardingSlide3Line1,
      line2: l10n.authOnboardingSlide3Line2,
      sparkleKind: _SlideSparkleKind.flankPink,
    ),
  ];

  static const int _slideCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finish() {
    AppHaptics.selection();
    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppPaths.login);
    }
  }

  void _goToSlide(int index) {
    if (index == _page || index < 0 || index >= _slideCount) return;
    AppHaptics.selection();
    if (context.shouldReduceMotion) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(index, duration: AppDurations.page, curve: AppCurves.spatialPush);
    }
  }

  void _next() {
    AppHaptics.selection();
    if (_page >= _slideCount - 1) {
      _finish();
      return;
    }
    if (context.shouldReduceMotion) {
      _pageController.jumpToPage(_page + 1);
    } else {
      _pageController.nextPage(duration: AppDurations.page, curve: AppCurves.spatialPush);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slides = _buildSlides(l10n);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppPalette.darkBackground : const Color(0xFF1BB8FE),
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: slides.length,
              onPageChanged: (index) => setState(() => _page = index),
              itemBuilder: (context, index) => _OnboardingArtworkSlide(
                slide: slides[index],
                index: index,
                pageController: _pageController,
                isDark: isDark,
              ),
            ),
            // Nút "Bỏ qua" góc trên phải (C02) đạt vùng chạm >= 48dp, tự ẩn gọn ở trang cuối khi đã có nút "Bắt đầu".
            SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs, right: AppSpacing.md),
                  child: IgnorePointer(
                    ignoring: _page >= slides.length - 1,
                    child: AnimatedOpacity(
                      duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.standard,
                      opacity: _page >= slides.length - 1 ? 0.0 : 1.0,
                      child: OnboardingSkipPillButton(label: l10n.authOnboardingSkip, onPressed: _finish),
                    ),
                  ),
                ),
              ),
            ),
            // Khối điều hướng đáy: cụm 3 chấm gọn trong viên nang mờ + nút xanh lá viền trắng "Tiếp tục" / "Bắt đầu".
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppPalette.ink.withValues(alpha: 0.20),
                          borderRadius: AppRadius.chip,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < slides.length; i++)
                                ExcludeSemantics(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _goToSlide(i),
                                    child: AnimatedContainer(
                                      duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.standard,
                                      curve: Curves.easeOutCubic,
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      width: i == _page ? 22 : 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        borderRadius: AppRadius.chip,
                                        color: i == _page ? Colors.white : Colors.white.withValues(alpha: 0.62),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      OnboardingGreenPillButton(
                        label: _page >= slides.length - 1 ? l10n.authOnboardingStart : l10n.authOnboardingContinue,
                        isFinal: _page >= slides.length - 1,
                        onPressed: _next,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _SlideSparkleKind { flankGold, topRightGold, flankPink }

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.imageAsset,
    required this.line1,
    required this.line2,
    required this.sparkleKind,
    this.singleLineMixed = false,
  });

  final String imageAsset;
  final String line1;
  final String line2;
  final _SlideSparkleKind sparkleKind;
  final bool singleLineMixed;
}

class _OnboardingArtworkSlide extends StatelessWidget {
  const _OnboardingArtworkSlide({
    required this.slide,
    required this.index,
    required this.pageController,
    required this.isDark,
  });

  final _OnboardingSlide slide;
  final int index;
  final PageController pageController;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < AppBreakpoints.compactMax;
    final reducedMotion = context.shouldReduceMotion;
    final titleSize = compact ? 34.0 : 38.0;
    // Cân giữa cụm tiêu đề nhãn dán trong vùng trời xanh thoáng phía trên tranh minh họa.
    const headerTopPad = AppSizes.minTouch + AppSpacing.md;
    final sparkleColor = slide.sparkleKind == _SlideSparkleKind.flankPink ? const Color(0xFFFF6E9D) : AppPalette.sun;

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: AnimatedBuilder(
            animation: pageController,
            builder: (context, child) {
              if (reducedMotion || !pageController.hasClients || !pageController.position.haveDimensions) {
                return child!;
              }
              final page = pageController.page ?? index.toDouble();
              final delta = (page - index).clamp(-1.0, 1.0);
              if (delta.abs() < 0.001) return child!;
              return Transform.translate(
                offset: Offset(delta * size.width * 0.14, 0),
                child: Transform.scale(scale: 1.0 + delta.abs() * 0.03, child: child),
              );
            },
            child: Image.asset(
              slide.imageAsset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) =>
                  ColoredBox(color: isDark ? AppPalette.darkBackground : const Color(0xFF1BB8FE)),
            ),
          ),
        ),
        if (isDark)
          ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppPalette.darkBackground.withValues(alpha: 0.36),
                    AppPalette.darkBackground.withValues(alpha: 0.16),
                    AppPalette.darkBackground.withValues(alpha: 0.28),
                  ],
                ),
              ),
            ),
          ),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, headerTopPad, AppSpacing.md, 136),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: AnimatedBuilder(
                  animation: pageController,
                  builder: (context, child) {
                    if (reducedMotion || !pageController.hasClients || !pageController.position.haveDimensions) {
                      return child!;
                    }
                    final page = pageController.page ?? index.toDouble();
                    final delta = (page - index).clamp(-1.0, 1.0);
                    if (delta.abs() < 0.001) return child!;
                    return Opacity(
                      opacity: (1.0 - delta.abs() * 0.5).clamp(0.0, 1.0),
                      child: Transform.translate(offset: Offset(delta * -18.0, delta.abs() * 8.0), child: child),
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (slide.sparkleKind == _SlideSparkleKind.topRightGold) ...[
                        // Đặt 3 tia nắng đúng phía trên chữ "chơi" như ảnh mẫu gốc.
                        Padding(
                          padding: EdgeInsets.only(left: compact ? 112 : 132),
                          child: const StickerSparkleRays(width: 54, height: 19),
                        ),
                        const SizedBox(height: 1),
                      ],
                      if (slide.singleLineMixed)
                        StickerMixedLine(
                          firstText: slide.line1,
                          firstColor: const Color(0xFF1B8F3A),
                          firstTopColor: const Color(0xFF39C152),
                          secondText: slide.line2,
                          secondColor: const Color(0xFFF37000),
                          secondTopColor: const Color(0xFFFFB41F),
                          fontSize: titleSize + 2,
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: AppSpacing.xxs, bottom: AppSpacing.sm),
                              child: StickerSparkleRays(
                                color: sparkleColor,
                                style: StickerSparkleStyle.flankLeft,
                                width: 26,
                                height: 22,
                              ),
                            ),
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StickerText(
                                    slide.line1,
                                    color: const Color(0xFF1B8F3A),
                                    topColor: const Color(0xFF39C152),
                                    fontSize: titleSize,
                                    lineHeight: 1.02,
                                  ),
                                  StickerText(
                                    slide.line2,
                                    color: const Color(0xFFF37000),
                                    topColor: const Color(0xFFFFB41F),
                                    fontSize: titleSize,
                                    lineHeight: 1.02,
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: AppSpacing.xxs, bottom: AppSpacing.sm),
                              child: StickerSparkleRays(
                                color: sparkleColor,
                                style: StickerSparkleStyle.flankRight,
                                width: 26,
                                height: 22,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
