import 'package:flutter/widgets.dart';

export 'app_motion_tokens.dart';

/// Design tokens dùng chung chuẩn **Duolingo × Kindexa v7.1** (`design-system/tokens.json`).
/// Lưới cơ sở 4dp; mọi kích thước là logical minimum thích ứng font scaling & bàn phím.
abstract final class AppSpacing {
  /// 4dp — Tiêu đề và mô tả ngắn.
  static const double xxs = 4;

  /// 8dp — Icon và chữ.
  static const double xs = 8;

  /// 12dp — Thành phần trong nhóm.
  static const double sm = 12;

  /// 16dp — Padding card, khoảng cách form.
  static const double md = 16;

  /// 20dp — Lề ngang màn hình.
  static const double lg = 20;

  /// 24dp — Phân chia section.
  static const double xl = 24;

  /// 32dp — Phân chia nhóm lớn.
  static const double xxl = 32;

  /// 40dp — Bố cục mở rộng.
  static const double xxxl = 40;

  /// 48dp — Vùng chạm tối thiểu.
  static const double touch = 48;

  /// 64dp — Khu vực hero, onboarding.
  static const double sectionLarge = 64;

  static const double authPreferredGutter = xl;
  static const double paragraphNormal = sm;
  static const double paragraphLong = md;
  static const double gridGap = sm;
  static const double cardPaddingCompact = sm;
  static const double cardPaddingStandard = md;

  static const EdgeInsets page = EdgeInsets.fromLTRB(lg, xs, lg, xl);
  static const EdgeInsets card = EdgeInsets.all(md);

  /// Lề ngang thích ứng theo bề rộng màn hình (Spec §5: <360 → 16, 360..599 → 20, ≥600 → 24dp).
  static double screenGutter(double width) {
    if (width < AppBreakpoints.compactMax) return md;
    if (width < AppBreakpoints.mediumMin) return lg;
    return xl;
  }
}

/// Breakpoints responsive theo cửa sổ hiển thị (Spec §5 & Micro Standard §5.3).
abstract final class AppBreakpoints {
  static const double compactMax = 360;
  static const double mediumMin = 600;
  static const double expandedMin = 840;
  static const double wideMin = 1200;
}

/// Độ bo góc chuẩn Green & Sunshine (Spec §6 & tokens.json).
abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double button = 14;
  static const double md = 16;
  static const double lg = 20;
  static const double sheet = 24;
  static const double pill = 999;

  static const BorderRadius statusChip = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius input = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(button));
  static const BorderRadius row = BorderRadius.all(Radius.circular(button));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius dialog = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(pill));
}

/// Kích thước chuẩn cross-platform (Spec §6, §15 & Micro Standard §6 — tất cả là logical minimum).
abstract final class AppSizes {
  static const double minTouch = 48;
  static const double buttonFaceMinHeight = 50;
  static const double buttonDepth = 4;
  static const double buttonMinHeight = 54;
  static const double inputMinHeight = 54;
  static const double searchMinHeight = 48;
  static const double textAreaMinHeight = 112;
  static const double rowOneLineMinHeight = 56;
  static const double rowTwoLineMinHeight = 72;
  static const double rowThreeLineMinHeight = 88;
  static const double statusBadgeVisualMinHeight = 24;
  static const double chipVisualMinHeight = 32;
  static const double fabMinSize = 56;
  static const double dividerWidth = 1;
  static const double borderWidth = 2;
  static const double focusRingWidth = 2;
  static const double focusRingOffset = 2;
  static const double iconMetadata = 16;
  static const double iconSm = 18;
  static const double icon = 24;
  static const double iconFeature = 32;
  static const double featureIcon = 48;
  static const double avatarCompact = 32;
  static const double avatarSm = 40;
  static const double avatarMd = 48;
  static const double avatarLg = 64;
  static const double mascotAuth = 128;
  static const double mascotWelcome = 192;
  static const double gridTileMinWidthDefault = 152;
  static const double dialogMaxWidthPhone = 400;
  static const double dialogMaxWidthWide = 480;
  static const double maxFormWidth = 560;
  static const double maxContentWidth = 640;
  static const double tabBarMinHeight = 56;
  static const double headerMinHeight = 56;
  static const double progressHeight = 16;
}

/// Token thời lượng chuyển động chuẩn Green & Sunshine (Spec §9 & tokens.json).
abstract final class AppDurations {
  static const Duration press = Duration(milliseconds: 80);
  static const Duration release = Duration(milliseconds: 120);
  static const Duration selection = Duration(milliseconds: 150);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration micro = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 200);
  static const Duration settled = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 240);
  static const Duration dialog = Duration(milliseconds: 250);
  static const Duration navigation = Duration(milliseconds: 260);
  static const Duration page = navigation;
  static const Duration sheet = Duration(milliseconds: 280);
  static const Duration progress = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration emphasis = Duration(milliseconds: 360);
  static const Duration spring = Duration(milliseconds: 420);
  static const Duration springSlow = Duration(milliseconds: 480);
  static const Duration morph = Duration(milliseconds: 600);
  static const Duration success = Duration(milliseconds: 650);
  static const Duration wave = Duration(milliseconds: 800);
  static const Duration celebration = Duration(milliseconds: 900);
  static const Duration pulseHold = Duration(milliseconds: 1250);
  static const Duration copyReset = Duration(milliseconds: 1800);
  static const Duration bannerAutoAdvance = Duration(milliseconds: 4000);
  static const Duration toastHold = Duration(milliseconds: 4500);
  static const Duration reducedMotion = Duration.zero;
}
