import 'package:flutter/material.dart';

/// Màu mặt nút, đáy nổi, viền và tiến độ dùng chung trong Kindexa.
@immutable
class TactileTheme extends ThemeExtension<TactileTheme> {
  const TactileTheme({
    required this.brandFace,
    required this.brandFaceTop,
    required this.onBrandFace,
    required this.brandDepth,
    required this.actionStrong,
    required this.onActionStrong,
    required this.secondaryDepth,
    required this.dangerFace,
    required this.onDangerFace,
    required this.dangerDepth,
    required this.disabledFace,
    required this.onDisabledFace,
    required this.linkText,
    required this.outlineSubtle,
    required this.outlineInteractive,
    required this.progressTrack,
    required this.progressFill,
    required this.progressHighlight,
    required this.cardShadow,
    required this.heroStart,
    required this.heroEnd,
    required this.heroTeacherStart,
    required this.heroTeacherEnd,
    required this.sunGlow,
    required this.sunSurface,
  });

  static const light = TactileTheme(
    brandFace: Color(0xFF1E7238),
    brandFaceTop: Color(0xFF2E8E4A),
    onBrandFace: Color(0xFFFFFFFF),
    brandDepth: Color(0xFF124D24),
    actionStrong: Color(0xFF196598),
    onActionStrong: Color(0xFFFFFFFF),
    secondaryDepth: Color(0xFFD5C5A3),
    dangerFace: Color(0xFFB9253C),
    onDangerFace: Color(0xFFFFFFFF),
    dangerDepth: Color(0xFF8F1A2C),
    disabledFace: Color(0xFFEBE0C2),
    onDisabledFace: Color(0xFF5E5443),
    linkText: Color(0xFF185E31),
    outlineSubtle: Color(0xFFDFD2B5),
    outlineInteractive: Color(0xFF786B52),
    progressTrack: Color(0xFFE6DABF),
    progressFill: Color(0xFF36A853),
    progressHighlight: Color(0xFFC8F28A),
    cardShadow: Color(0xFFDFD2B5),
    heroStart: Color(0xFF36A853),
    heroEnd: Color(0xFF1E7238),
    heroTeacherStart: Color(0xFF2E8E4A),
    heroTeacherEnd: Color(0xFF1E7238),
    sunGlow: Color(0xFFFFCE42),
    sunSurface: Color(0xFFFFF5CC),
  );

  static const dark = TactileTheme(
    brandFace: Color(0xFF75DDAA),
    brandFaceTop: Color(0xFF91E8BD),
    onBrandFace: Color(0xFF131F24),
    brandDepth: Color(0xFF2B9968),
    actionStrong: Color(0xFF49C0F8),
    onActionStrong: Color(0xFF131F24),
    secondaryDepth: Color(0xFF37464F),
    dangerFace: Color(0xFFFF6B6B),
    onDangerFace: Color(0xFF2B0606),
    dangerDepth: Color(0xFFD93636),
    disabledFace: Color(0xFF263740),
    onDisabledFace: Color(0xFF9EB3BF),
    linkText: Color(0xFF49C0F8),
    outlineSubtle: Color(0xFF37464F),
    outlineInteractive: Color(0xFF7C929E),
    progressTrack: Color(0xFF37464F),
    progressFill: Color(0xFF52C78B),
    progressHighlight: Color(0xFF9DE7A8),
    cardShadow: Color(0xFF0A1216),
    heroStart: Color(0xFF163C34),
    heroEnd: Color(0xFF205143),
    heroTeacherStart: Color(0xFF122F42),
    heroTeacherEnd: Color(0xFF19425B),
    sunGlow: Color(0xFFFFBF42),
    sunSurface: Color(0xFF2B2412),
  );

  final Color brandFace;
  final Color brandFaceTop;
  final Color onBrandFace;
  final Color brandDepth;
  final Color actionStrong;
  final Color onActionStrong;
  final Color secondaryDepth;
  final Color dangerFace;
  final Color onDangerFace;
  final Color dangerDepth;
  final Color disabledFace;
  final Color onDisabledFace;
  final Color linkText;
  final Color outlineSubtle;
  final Color outlineInteractive;
  final Color progressTrack;
  final Color progressFill;
  final Color progressHighlight;
  final Color cardShadow;
  final Color heroStart;
  final Color heroEnd;
  final Color heroTeacherStart;
  final Color heroTeacherEnd;
  final Color sunGlow;
  final Color sunSurface;

  @override
  TactileTheme copyWith({
    Color? brandFace,
    Color? brandFaceTop,
    Color? onBrandFace,
    Color? brandDepth,
    Color? actionStrong,
    Color? onActionStrong,
    Color? secondaryDepth,
    Color? dangerFace,
    Color? onDangerFace,
    Color? dangerDepth,
    Color? disabledFace,
    Color? onDisabledFace,
    Color? linkText,
    Color? outlineSubtle,
    Color? outlineInteractive,
    Color? progressTrack,
    Color? progressFill,
    Color? progressHighlight,
    Color? cardShadow,
    Color? heroStart,
    Color? heroEnd,
    Color? heroTeacherStart,
    Color? heroTeacherEnd,
    Color? sunGlow,
    Color? sunSurface,
  }) => TactileTheme(
    brandFace: brandFace ?? this.brandFace,
    brandFaceTop: brandFaceTop ?? this.brandFaceTop,
    onBrandFace: onBrandFace ?? this.onBrandFace,
    brandDepth: brandDepth ?? this.brandDepth,
    actionStrong: actionStrong ?? this.actionStrong,
    onActionStrong: onActionStrong ?? this.onActionStrong,
    secondaryDepth: secondaryDepth ?? this.secondaryDepth,
    dangerFace: dangerFace ?? this.dangerFace,
    onDangerFace: onDangerFace ?? this.onDangerFace,
    dangerDepth: dangerDepth ?? this.dangerDepth,
    disabledFace: disabledFace ?? this.disabledFace,
    onDisabledFace: onDisabledFace ?? this.onDisabledFace,
    linkText: linkText ?? this.linkText,
    outlineSubtle: outlineSubtle ?? this.outlineSubtle,
    outlineInteractive: outlineInteractive ?? this.outlineInteractive,
    progressTrack: progressTrack ?? this.progressTrack,
    progressFill: progressFill ?? this.progressFill,
    progressHighlight: progressHighlight ?? this.progressHighlight,
    cardShadow: cardShadow ?? this.cardShadow,
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
    heroTeacherStart: heroTeacherStart ?? this.heroTeacherStart,
    heroTeacherEnd: heroTeacherEnd ?? this.heroTeacherEnd,
    sunGlow: sunGlow ?? this.sunGlow,
    sunSurface: sunSurface ?? this.sunSurface,
  );

  @override
  TactileTheme lerp(ThemeExtension<TactileTheme>? other, double t) {
    if (other is! TactileTheme) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TactileTheme(
      brandFace: l(brandFace, other.brandFace),
      brandFaceTop: l(brandFaceTop, other.brandFaceTop),
      onBrandFace: l(onBrandFace, other.onBrandFace),
      brandDepth: l(brandDepth, other.brandDepth),
      actionStrong: l(actionStrong, other.actionStrong),
      onActionStrong: l(onActionStrong, other.onActionStrong),
      secondaryDepth: l(secondaryDepth, other.secondaryDepth),
      dangerFace: l(dangerFace, other.dangerFace),
      onDangerFace: l(onDangerFace, other.onDangerFace),
      dangerDepth: l(dangerDepth, other.dangerDepth),
      disabledFace: l(disabledFace, other.disabledFace),
      onDisabledFace: l(onDisabledFace, other.onDisabledFace),
      linkText: l(linkText, other.linkText),
      outlineSubtle: l(outlineSubtle, other.outlineSubtle),
      outlineInteractive: l(outlineInteractive, other.outlineInteractive),
      progressTrack: l(progressTrack, other.progressTrack),
      progressFill: l(progressFill, other.progressFill),
      progressHighlight: l(progressHighlight, other.progressHighlight),
      cardShadow: l(cardShadow, other.cardShadow),
      heroStart: l(heroStart, other.heroStart),
      heroEnd: l(heroEnd, other.heroEnd),
      heroTeacherStart: l(heroTeacherStart, other.heroTeacherStart),
      heroTeacherEnd: l(heroTeacherEnd, other.heroTeacherEnd),
      sunGlow: l(sunGlow, other.sunGlow),
      sunSurface: l(sunSurface, other.sunSurface),
    );
  }
}
