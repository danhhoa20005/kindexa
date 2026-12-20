import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_section_switcher.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../auth/presentation/widgets/brand_mark.dart';
import '../widgets/brand_kit_sections.dart';

/// Màn **Thư viện nhận diện & Tài nguyên Kindexa** (`/brand-kit`):
/// trình bày đầy đủ 100% tài nguyên PNG trích xuất từ `Hoa_Nang_App_Asset_Kit (1).zip`
/// gồm Logo & App Icon (19 PNG), Minh họa 3D Glass (10 PNG), Linh vật 2D (29 PNG),
/// Đồ họa & Module (22 PNG), Pattern lặp (3 PNG), Ảnh nền (8 ảnh) và Bảng màu.
class BrandKitPage extends StatefulWidget {
  const BrandKitPage({super.key});

  @override
  State<BrandKitPage> createState() => _BrandKitPageState();
}

class _BrandKitPageState extends State<BrandKitPage> {
  int _tab = 0;

  static List<HnSegmentOption<int>> _tabs(AppLocalizations l) => [
    HnSegmentOption(value: 0, label: l.brandKitTabLogo),
    HnSegmentOption(value: 1, label: l.brandKitTabMascot),
    HnSegmentOption(value: 2, label: l.brandKitTabGraphics),
    HnSegmentOption(value: 3, label: l.brandKitTabBackgrounds),
  ];

  static List<BrandKitEntry> _logoCoreEntries(AppLocalizations l) => [
    BrandKitEntry(l.brandKitLogoAppIconRounded, HoaNangKitAssets.appIconRounded),
    BrandKitEntry(l.brandKitLogoAppIconFullBleed, HoaNangKitAssets.appIconFullBleed),
    BrandKitEntry(l.brandKitLogoGlass3d, HoaNangKitAssets.mascotGlass),
    BrandKitEntry(l.brandKitLogoFlat2d, HoaNangKitAssets.mascotFlat),
    BrandKitEntry(l.brandKitLogoMonoGreen, HoaNangKitAssets.mascotMonoGreen),
    BrandKitEntry(l.brandKitLogoMonoWhite, HoaNangKitAssets.mascotMonoWhite, darkBackdrop: true),
    BrandKitEntry(l.brandKitLogoMonoBlack, HoaNangKitAssets.mascotMonoBlack),
    BrandKitEntry(l.brandKitLogoHorizontalLight, HoaNangKitAssets.logoHorizontalLight),
    BrandKitEntry(l.brandKitLogoHorizontalDark, HoaNangKitAssets.logoHorizontalDark, darkBackdrop: true),
    BrandKitEntry(l.brandKitLogoHorizontalBlack, HoaNangKitAssets.logoHorizontalMonoBlack),
    BrandKitEntry(l.brandKitLogoHorizontalWhite, HoaNangKitAssets.logoHorizontalMonoWhite, darkBackdrop: true),
    BrandKitEntry(l.brandKitLogoVerticalLight, HoaNangKitAssets.logoVerticalLight),
    BrandKitEntry(l.brandKitLogoVerticalDark, HoaNangKitAssets.logoVerticalDark, darkBackdrop: true),
    BrandKitEntry(l.brandKitLogoVerticalBlack, HoaNangKitAssets.logoVerticalMonoBlack),
    BrandKitEntry(l.brandKitLogoVerticalWhite, HoaNangKitAssets.logoVerticalMonoWhite, darkBackdrop: true),
    BrandKitEntry(l.brandKitLogoWordmarkLight, HoaNangKitAssets.logoWordmarkLight),
    BrandKitEntry(l.brandKitLogoWordmarkDark, HoaNangKitAssets.logoWordmarkDark, darkBackdrop: true),
    BrandKitEntry(l.brandKitLogoWordmarkBlack, HoaNangKitAssets.logoWordmarkMonoBlack),
    BrandKitEntry(l.brandKitLogoWordmarkWhite, HoaNangKitAssets.logoWordmarkMonoWhite, darkBackdrop: true),
  ];

  static List<BrandKitEntry> _standaloneEntries(AppLocalizations l) => [
    BrandKitEntry(l.brandKitGlassFullBody, HoaNangKitAssets.glassFullBody),
    BrandKitEntry(l.brandKitGlassBadge, HoaNangKitAssets.glassBadge),
    BrandKitEntry(l.brandKitGlassAppIconTransparent, HoaNangKitAssets.glassAppIconTransparent),
    BrandKitEntry(l.brandKitGlassAppIconLight, HoaNangKitAssets.glassAppIconLight),
    BrandKitEntry(l.brandKitGlassHorizontal, HoaNangKitAssets.glassHorizontal),
    BrandKitEntry(l.brandKitGlassVertical, HoaNangKitAssets.glassVertical),
    BrandKitEntry(l.brandKitRefChubby, HoaNangKitAssets.flatChubbyRef),
    BrandKitEntry(l.brandKitRefFace, HoaNangKitAssets.flatFaceRef),
    BrandKitEntry(l.brandKitRefFullBody, HoaNangKitAssets.flatFullBodyRef),
    BrandKitEntry(l.brandKitRefHalfBody, HoaNangKitAssets.flatHalfBodyRef),
  ];

  static List<BrandKitEntry> _mascotPoseEntries(AppLocalizations l) => [
    BrandKitEntry(l.brandKitPoseFace, HoaNangKitAssets.mascotFace),
    BrandKitEntry(l.brandKitPoseHalfBody, HoaNangKitAssets.mascotHalfBody),
    BrandKitEntry(l.brandKitPoseFullBody, HoaNangKitAssets.mascotFullBody),
    BrandKitEntry(l.brandKitPoseWave, HoaNangKitAssets.mascotWave),
    BrandKitEntry(l.brandKitPoseReading, HoaNangKitAssets.mascotReading),
    BrandKitEntry(l.brandKitPoseCelebrate, HoaNangKitAssets.mascotCelebrate),
    BrandKitEntry(l.brandKitPoseHoldingHeart, HoaNangKitAssets.mascotHoldingHeart),
    BrandKitEntry(l.brandKitPoseSearching, HoaNangKitAssets.mascotSearching),
  ];

  static List<BrandKitEntry> _mascotExpressionEntries(AppLocalizations l) => [
    BrandKitEntry(l.brandKitExpHappy, HoaNangKitAssets.expHappy),
    BrandKitEntry(l.brandKitExpExcited, HoaNangKitAssets.expExcited),
    BrandKitEntry(l.brandKitExpCurious, HoaNangKitAssets.expCurious),
    BrandKitEntry(l.brandKitExpSleep, HoaNangKitAssets.expSleep),
    BrandKitEntry(l.brandKitExpProud, HoaNangKitAssets.expProud),
    BrandKitEntry(l.brandKitExpShy, HoaNangKitAssets.expShy),
    BrandKitEntry(l.brandKitExpLove, HoaNangKitAssets.expLove),
    BrandKitEntry(l.brandKitExpSad, HoaNangKitAssets.expSad),
    BrandKitEntry(l.brandKitExpWink, HoaNangKitAssets.expWink),
  ];

  static List<BrandKitEntry> _mascotStateEntries(AppLocalizations l) => [
    BrandKitEntry(l.brandKitStateEmpty, HoaNangKitAssets.stateEmpty),
    BrandKitEntry(l.brandKitStateError, HoaNangKitAssets.stateError),
    BrandKitEntry(l.brandKitStateLoading, HoaNangKitAssets.stateLoading),
    BrandKitEntry(l.brandKitStateNoResults, HoaNangKitAssets.stateNoResults),
    BrandKitEntry(l.brandKitStateOffline, HoaNangKitAssets.stateOffline),
    BrandKitEntry(l.brandKitStateSuccess, HoaNangKitAssets.stateSuccess),
    BrandKitEntry(l.brandKitLogoSquircle, HoaNangKitAssets.logoSquircle),
    BrandKitEntry(l.brandKitLogoRoundLight, HoaNangKitAssets.logoRoundLight),
    BrandKitEntry(l.brandKitLogoRoundDark, HoaNangKitAssets.logoRoundDark, darkBackdrop: true),
    BrandKitEntry(l.brandKitLogoSquare, HoaNangKitAssets.logoSquare),
    BrandKitEntry(l.brandKitLogoMonoGreen2d, HoaNangKitAssets.logoMonoGreen2d),
    BrandKitEntry(l.brandKitLogoMonoNavy2d, HoaNangKitAssets.logoMonoNavy2d),
  ];

  static List<BrandKitEntry> _moduleEntries(AppLocalizations l) => [
    BrandKitEntry(l.brandKitModHome, HoaNangKitAssets.moduleHome),
    BrandKitEntry(l.brandKitModSchool, HoaNangKitAssets.moduleSchool),
    BrandKitEntry(l.brandKitModAttendance, HoaNangKitAssets.moduleAttendance),
    BrandKitEntry(l.navPickup, HoaNangKitAssets.modulePickup),
    BrandKitEntry(l.rdMenuShortcutCareHistory, HoaNangKitAssets.moduleCareHistory),
    BrandKitEntry(l.brandKitModMeal, HoaNangKitAssets.moduleMeal),
    BrandKitEntry(l.kitchQuickAllergyDirectory, HoaNangKitAssets.moduleAllergyAlert),
    BrandKitEntry(l.brandKitModHealth, HoaNangKitAssets.moduleHealth),
    BrandKitEntry(l.brandKitModGrowth, HoaNangKitAssets.moduleGrowth),
    BrandKitEntry(l.brandKitModLearning, HoaNangKitAssets.moduleLearning),
    BrandKitEntry(l.brandKitModGallery, HoaNangKitAssets.moduleGallery),
    BrandKitEntry(l.brandKitModProfile, HoaNangKitAssets.moduleProfile),
    BrandKitEntry(l.settingsProfileRequests, HoaNangKitAssets.moduleProfileEdit),
    BrandKitEntry(l.leaveRequestsTitle, HoaNangKitAssets.moduleLeave),
    BrandKitEntry(l.brandKitModFees, HoaNangKitAssets.moduleFees),
    BrandKitEntry(l.settingsPayroll, HoaNangKitAssets.modulePayroll),
    BrandKitEntry(l.navReports, HoaNangKitAssets.moduleAnalytics),
    BrandKitEntry(l.brandKitModMessages, HoaNangKitAssets.moduleMessages),
    BrandKitEntry(l.settingsClassAnnouncements, HoaNangKitAssets.moduleAnnouncements),
    BrandKitEntry(l.settingsInternalNotices, HoaNangKitAssets.moduleInternalNews),
    BrandKitEntry(l.brandKitModNotifications, HoaNangKitAssets.moduleNotifications),
    BrandKitEntry(l.settingsFeedback, HoaNangKitAssets.moduleFeedback),
    BrandKitEntry(l.navTasks, HoaNangKitAssets.moduleTasks),
    BrandKitEntry(l.settingsTimekeeping, HoaNangKitAssets.moduleTimekeeping),
    BrandKitEntry(l.brandKitModCalendar, HoaNangKitAssets.moduleCalendar),
    BrandKitEntry(l.settingsTimesheets, HoaNangKitAssets.moduleTimesheets),
    BrandKitEntry(l.settingsStaffLeave, HoaNangKitAssets.moduleStaffLeave),
    BrandKitEntry(l.navGateDuty, HoaNangKitAssets.moduleGateSecurity),
    BrandKitEntry(l.brandKitModSettings, HoaNangKitAssets.moduleSettings),
    BrandKitEntry(l.settingsTextSize, HoaNangKitAssets.moduleTextSize),
    BrandKitEntry(l.settingsLanguage, HoaNangKitAssets.moduleLanguage),
    BrandKitEntry(l.settingsHaptics, HoaNangKitAssets.moduleHaptics),
    BrandKitEntry(l.authLogoutAllDevices, HoaNangKitAssets.moduleDevicesLogout),
    BrandKitEntry(l.settingsSupport, HoaNangKitAssets.moduleSupport),
    BrandKitEntry(l.settingsCheckForUpdates, HoaNangKitAssets.moduleAppUpdate),
    BrandKitEntry(l.diagnosticsButtonLabel, HoaNangKitAssets.moduleDiagnostics),
    BrandKitEntry(l.settingsPrivacy, HoaNangKitAssets.modulePrivacyLegal),
  ];

  static List<BrandKitEntry> _stickerEntries(AppLocalizations l) => [
    BrandKitEntry(l.brandKitStickerBook, HoaNangKitAssets.stickerBook),
    BrandKitEntry(l.brandKitStickerCloud, HoaNangKitAssets.stickerCloud),
    BrandKitEntry(l.brandKitStickerFlower, HoaNangKitAssets.stickerFlower),
    BrandKitEntry(l.brandKitStickerHeart, HoaNangKitAssets.stickerHeart),
    BrandKitEntry(l.brandKitStickerHills, HoaNangKitAssets.stickerHills),
    BrandKitEntry(l.brandKitStickerLeafPair, HoaNangKitAssets.stickerLeafPair),
    BrandKitEntry(l.brandKitStickerStar, HoaNangKitAssets.stickerStar),
    BrandKitEntry(l.brandKitStickerSun, HoaNangKitAssets.stickerSun),
  ];

  void _openOnboarding() {
    try {
      context.push(AppPaths.onboarding);
    } on Object {
      // Fallback an toàn khi dựng độc lập trong widget test không có GoRouter.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandMark(size: 30, variant: BrandMarkVariant.appIcon),
            const SizedBox(width: AppSpacing.xs),
            Flexible(child: AppReadableText(l10n.brandKitTitle, singleLineOnly: true)),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.sm, gutter, AppSpacing.xl),
            children: [
              BrandKitHeroBanner(onReplayOnboarding: _openOnboarding),
              const SizedBox(height: AppSpacing.md),
              HnSegmentedTabs<int>(
                options: _tabs(l10n),
                selected: _tab,
                onChanged: (index) => setState(() => _tab = index),
              ),
              const SizedBox(height: AppSpacing.sm),
              LucianSectionSwitcher(
                child: Column(
                  key: ValueKey<int>(_tab),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_tab == 0) ...[
                      AppSectionHeader(title: l10n.brandKitSectionGlass, topPadding: AppSpacing.xs),
                      BrandKitAssetGrid(
                        entries: _standaloneEntries(l10n),
                        columns: 2,
                        imageHeight: 84,
                        aspectRatio: 1.02,
                      ),
                      AppSectionHeader(title: l10n.brandKitSectionLogoCore, topPadding: AppSpacing.md),
                      BrandKitAssetGrid(entries: _logoCoreEntries(l10n), columns: 3, imageHeight: 56, aspectRatio: 0.9),
                    ] else if (_tab == 1) ...[
                      AppSectionHeader(title: l10n.brandKitSectionMascotPose, topPadding: AppSpacing.xs),
                      BrandKitAssetGrid(entries: _mascotPoseEntries(l10n), columns: 3),
                      AppSectionHeader(title: l10n.brandKitSectionMascotExpression, topPadding: AppSpacing.md),
                      BrandKitAssetGrid(entries: _mascotExpressionEntries(l10n), columns: 3),
                      AppSectionHeader(title: l10n.brandKitSectionMascotState, topPadding: AppSpacing.md),
                      BrandKitAssetGrid(entries: _mascotStateEntries(l10n), columns: 3),
                    ] else if (_tab == 2) ...[
                      AppSectionHeader(title: l10n.brandKitSectionModules, topPadding: AppSpacing.xs),
                      BrandKitAssetGrid(entries: _moduleEntries(l10n), columns: 3, imageHeight: 52),
                      AppSectionHeader(title: l10n.brandKitSectionStickers, topPadding: AppSpacing.md),
                      BrandKitAssetGrid(entries: _stickerEntries(l10n), columns: 4, imageHeight: 46, aspectRatio: 0.86),
                    ] else ...[
                      const BrandKitPatternsAndBackgrounds(),
                      const BrandKitColorAndShapes(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
