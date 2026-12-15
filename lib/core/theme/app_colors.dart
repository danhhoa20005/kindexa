import 'package:flutter/material.dart';

import 'tactile_theme.dart';

export 'activity_colors.dart';
export 'tactile_theme.dart';

/// Bảng màu Kindexa. Nền pastel đi cùng màu mực đậm trong cùng nhóm
/// để giữ độ tương phản của nhãn và trạng thái trên cả hai giao diện.
abstract final class AppPalette {
  // Màu gốc đồng bộ với design-system/tokens.json.
  static const sproutLime = Color(0xFF9DE7A8);
  static const sproutGreen = Color(0xFF52C78B);
  static const sproutVivid = Color(0xFF52C78B);
  static const green = Color(0xFF13744F);
  static const greenHighlight = Color(0xFF9DE7A8);
  static const greenDepth = Color(0xFF095339);
  static const sun = Color(0xFFFFBF42);
  static const sunFace = Color(0xFFFFE28B);
  static const sunGlow = Color(0xFFFFF6D9);
  static const blush = Color(0xFFFFABBB);
  static const orange = Color(0xFFFF9963);
  static const sky = Color(0xFF65B9EF);
  static const red = Color(0xFFF6727C);
  static const purple = Color(0xFFB59AF4);
  static const ink = Color(0xFF26394A);

  // Tông viền & đáy nổi 3D chuẩn Duolingo (Feather, Macaw, Bee, Cardinal)
  static const featherGreen = Color(0xFF52C78B);
  static const featherDepth = Color(0xFF2B9968);
  static const macawBlue = Color(0xFF65B9EF);
  static const macawDepth = Color(0xFF4099CC);
  static const beeGold = Color(0xFFFFBF42);
  static const beeDepth = Color(0xFFE5A800);
  static const cardinalRed = Color(0xFFF6727C);
  static const cardinalDepth = Color(0xFFD14959);

  // Tách nền trang bạc hà khỏi bề mặt thẻ trắng.
  static const background = Color(0xFFF7FBFA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFF0F6F6);
  static const textPrimary = Color(0xFF26394A);
  static const textSecondary = Color(0xFF526375);
  static const brandGreen = Color(0xFF13744F);
  static const onBrand = Color(0xFFFFFFFF);
  static const brandContainer = Color(0xFFD5F7E5);
  static const onBrandContainer = Color(0xFF10543F);
  static const buttonDepth = Color(0xFF095339);
  static const actionStrong = Color(0xFF196598);
  static const onActionStrong = Color(0xFFFFFFFF);
  static const actionContainer = Color(0xFFDEEFFF);
  static const onActionContainer = Color(0xFF204F80);
  static const outlineSubtle = Color(0xFFDBE6E7);
  static const outlineInteractive = Color(0xFF73878C);
  static const focusRing = Color(0xFF1474A8);
  static const linkText = Color(0xFF196598);
  static const danger = Color(0xFFB32843);
  static const dangerAction = Color(0xFFB92745);
  static const dangerDepth = Color(0xFF901F37);
  static const onDangerAction = Color(0xFFFFFFFF);
  static const disabledContainer = Color(0xFFDBE6E7);
  static const disabledText = Color(0xFF526375);
  static const scrimLight = Color(0x66131F24);

  // Tông tối dành cho thành phần hỗ trợ chế độ tối.
  static const darkBackground = Color(0xFF131F24);
  static const darkSurface = Color(0xFF1B2A32);
  static const darkSurfaceSubtle = Color(0xFF202F36);
  static const darkText = Color(0xFFFFFFFF);
  static const darkTextSecondary = Color(0xFFB4C5CE);
  static const darkBrandGreen = Color(0xFF75DDAA);
  static const darkOnBrand = Color(0xFF131F24);
  static const darkBrandContainer = Color(0xFF163C34);
  static const darkOnBrandContainer = Color(0xFFD5F7E5);
  static const darkButtonDepth = Color(0xFF2B9968);
  static const darkActionStrong = Color(0xFF49C0F8);
  static const darkOnActionStrong = Color(0xFF131F24);
  static const darkActionContainer = Color(0xFF122F42);
  static const darkOnActionContainer = Color(0xFF7CE0FF);
  static const darkOutlineSubtle = Color(0xFF37464F);
  static const darkOutlineInteractive = Color(0xFF7C929E);
  static const darkFocusRing = Color(0xFFFFBF42);
  static const darkLinkText = Color(0xFF49C0F8);
  static const darkDanger = Color(0xFFFF7B7B);
  static const darkDangerAction = Color(0xFFFF6B6B);
  static const darkDangerDepth = Color(0xFFD93636);
  static const darkOnDangerAction = Color(0xFF2B0606);
  static const darkDisabledContainer = Color(0xFF263740);
  static const darkDisabledText = Color(0xFF9EB3BF);
  static const scrimDark = Color(0xA6000000);

  static const badgeRed = dangerAction;

  // Tông chuyển sắc nền đầu trang minh họa bầu trời tán lá (`HnSunlitBackdrop`)
  static const backdropDawnStart = Color(0xFFE7F9C8);
  static const backdropDawnEnd = Color(0xFFFFF7D9);
  static const darkBackdropDawnStart = Color(0xFF193048);
  static const darkBackdropDawnEnd = Color(0xFF183635);
  static const backdropParentStart = Color(0xFFEAFAD0);
  static const backdropParentEnd = Color(0xFFFFF8DC);
  static const darkBackdropParentStart = Color(0xFF182E45);
  static const darkBackdropParentEnd = Color(0xFF183534);
  static const backdropTeacherStart = Color(0xFFE4F4FF);
  static const backdropTeacherEnd = Color(0xFFEBFAD2);
  static const darkBackdropTeacherStart = Color(0xFF172D46);
  static const darkBackdropTeacherEnd = Color(0xFF19353B);

  // Tông nghệ thuật màn khởi động chính thức (`SplashPage`)
  static const splashBackground = Color(0xFFEEFDE7);
  static const splashStickerGreen = Color(0xFF1C8E3A);
  static const splashStickerGreenTop = Color(0xFF39C152);
  static const splashStickerAmber = Color(0xFFF37000);
  static const splashStickerAmberTop = Color(0xFFFFB41F);
  static const splashTaglineInk = Color(0xFF1B522D);
  static const splashTaglineShadowDark = Color(0x88000000);
  static const splashTaglineShadowLight = Color(0xE6FFFFFF);

  // Bảng tông avatar 5 sắc Duolingo (đạt >= 5.7:1 trên cả Light và Dark)
  static const avatarLightTones = [
    (Color(0xFFD5F7E5), Color(0xFF10543F)),
    (Color(0xFFDEEFFF), Color(0xFF204F80)),
    (Color(0xFFFFE6CF), Color(0xFF8C451C)),
    (Color(0xFFEFE7FF), Color(0xFF614498)),
    (Color(0xFFFFE2EC), Color(0xFF963256)),
  ];

  static const avatarDarkTones = [
    (Color(0xFF163C34), Color(0xFF96E7B9)),
    (Color(0xFF122F42), Color(0xFF7CE0FF)),
    (Color(0xFF3F2612), Color(0xFFFFB86B)),
    (Color(0xFF2F1D45), Color(0xFFE0B8FF)),
    (Color(0xFF421928), Color(0xFFFFA3BE)),
  ];
}

/// Màu ngữ nghĩa (success/info/warning/danger/neutral) chuẩn Duolingo đạt WCAG 2.2 AA/AAA Light & Dark.
///
/// NOTE: Trạng thái không bao giờ chỉ biểu diễn bằng màu — luôn kèm icon và nhãn chữ (`AppStatusChip`).
@immutable
class SemanticColors extends ThemeExtension<SemanticColors> {
  const SemanticColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.infoContainer,
    required this.neutral,
    required this.neutralContainer,
    required this.muted,
    required this.border,
  });

  static const light = SemanticColors(
    success: Color(0xFF10543F),
    successContainer: Color(0xFFD5F7E5),
    warning: Color(0xFF754C0D),
    warningContainer: Color(0xFFFFF1C5),
    danger: Color(0xFF9D233A),
    dangerContainer: Color(0xFFFFE4E7),
    info: Color(0xFF204F80),
    infoContainer: Color(0xFFDEEFFF),
    neutral: Color(0xFF26394A),
    neutralContainer: Color(0xFFF0F6F6),
    muted: AppPalette.textSecondary,
    border: AppPalette.outlineSubtle,
  );

  static const dark = SemanticColors(
    success: Color(0xFF96E7B9),
    successContainer: Color(0xFF163C34),
    warning: Color(0xFFFFD94A),
    warningContainer: Color(0xFF3B2D0E),
    danger: Color(0xFFFFA3A6),
    dangerContainer: Color(0xFF42191D),
    info: Color(0xFF7CE0FF),
    infoContainer: Color(0xFF122F42),
    neutral: Color(0xFFFFFFFF),
    neutralContainer: Color(0xFF202F36),
    muted: AppPalette.darkTextSecondary,
    border: AppPalette.darkOutlineSubtle,
  );

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color infoContainer;
  final Color neutral;
  final Color neutralContainer;
  final Color muted;
  final Color border;

  @override
  SemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? info,
    Color? infoContainer,
    Color? neutral,
    Color? neutralContainer,
    Color? muted,
    Color? border,
  }) => SemanticColors(
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    danger: danger ?? this.danger,
    dangerContainer: dangerContainer ?? this.dangerContainer,
    info: info ?? this.info,
    infoContainer: infoContainer ?? this.infoContainer,
    neutral: neutral ?? this.neutral,
    neutralContainer: neutralContainer ?? this.neutralContainer,
    muted: muted ?? this.muted,
    border: border ?? this.border,
  );

  @override
  SemanticColors lerp(ThemeExtension<SemanticColors>? other, double t) {
    if (other is! SemanticColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SemanticColors(
      success: l(success, other.success),
      successContainer: l(successContainer, other.successContainer),
      warning: l(warning, other.warning),
      warningContainer: l(warningContainer, other.warningContainer),
      danger: l(danger, other.danger),
      dangerContainer: l(dangerContainer, other.dangerContainer),
      info: l(info, other.info),
      infoContainer: l(infoContainer, other.infoContainer),
      neutral: l(neutral, other.neutral),
      neutralContainer: l(neutralContainer, other.neutralContainer),
      muted: l(muted, other.muted),
      border: l(border, other.border),
    );
  }
}

/// Quy ước hiển thị minh họa theo vai trò: ẩn linh vật trang trí trên không gian làm việc của Giáo viên/Nhân sự.
@immutable
class RoleVisualStyle extends ThemeExtension<RoleVisualStyle> {
  const RoleVisualStyle({required this.showMascots});

  final bool showMascots;

  static const RoleVisualStyle family = RoleVisualStyle(showMascots: true);
  static const RoleVisualStyle staff = RoleVisualStyle(showMascots: false);

  @override
  RoleVisualStyle copyWith({bool? showMascots}) => RoleVisualStyle(showMascots: showMascots ?? this.showMascots);

  @override
  RoleVisualStyle lerp(ThemeExtension<RoleVisualStyle>? other, double t) {
    if (other is! RoleVisualStyle) return this;
    return t < 0.5 ? this : other;
  }
}

extension SemanticColorsX on BuildContext {
  SemanticColors get semantic => Theme.of(this).extension<SemanticColors>() ?? SemanticColors.light;
  TactileTheme get tactile => Theme.of(this).extension<TactileTheme>() ?? TactileTheme.light;
  bool get showMascots => Theme.of(this).extension<RoleVisualStyle>()?.showMascots ?? true;
}
