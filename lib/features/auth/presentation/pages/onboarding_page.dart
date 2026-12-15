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

  void _next() {
    AppHaptics.selection();
    if (_page >= _slideCount - 1) {
      _finish();
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(_page + 1);
    } else {
      _pageController.nextPage(duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);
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
              itemBuilder: (context, index) => _OnboardingArtworkSlide(slide: slides[index], isDark: isDark),
            ),
            // Nút "Bỏ qua" góc trên phải (C02) đạt vùng chạm >= 48dp, tương phản rõ trên nền trời.
            SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs, right: AppSpacing.sm),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                      minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _finish,
                    child: Text(l10n.authOnboardingSkip, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
            // Khối điều hướng đáy: 3 chấm trượt + nút màu xanh lá "Tiếp tục" / "Bắt đầu".
            Align(
              alignment: Alignment.bottomCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      const Color(0xFF0E3A1B).withValues(alpha: 0.14),
                      const Color(0xFF0E3A1B).withValues(alpha: 0.24),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.md + 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < slides.length; i++)
                              AnimatedContainer(
                                duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.standard,
                                curve: Curves.easeOutCubic,
                                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                                width: i == _page ? 26 : 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  borderRadius: AppRadius.chip,
                                  color: i == _page ? Colors.white : Colors.white.withValues(alpha: 0.62),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isDark ? Theme.of(context).colorScheme.scrim : AppPalette.scrimDark)
                                          .withValues(alpha: 0.18),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OnboardingGreenPillButton(
                          label: _page >= slides.length - 1 ? l10n.authOnboardingStart : l10n.authOnboardingContinue,
                          onPressed: _next,
                        ),
                      ],
                    ),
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
  const _OnboardingArtworkSlide({required this.slide, required this.isDark});

  final _OnboardingSlide slide;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < AppBreakpoints.compactMax;
    final titleSize = compact ? 34.0 : 38.0;
    // Cân giữa cụm tiêu đề nhãn dán trong vùng trời xanh thoáng phía trên tranh minh họa.
    const headerTopPad = AppSizes.minTouch + AppSpacing.md;
    final sparkleColor = slide.sparkleKind == _SlideSparkleKind.flankPink ? const Color(0xFFFF6E9D) : AppPalette.sun;

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: Image.asset(
            slide.imageAsset,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => ColoredBox(color: isDark ? AppPalette.darkBackground : const Color(0xFF1BB8FE)),
          ),
        ),
        if (isDark) ExcludeSemantics(child: ColoredBox(color: AppPalette.darkBackground.withValues(alpha: 0.18))),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, headerTopPad, AppSpacing.md, 136),
            child: Align(
              alignment: Alignment.topCenter,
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
      ],
    );
  }
}
