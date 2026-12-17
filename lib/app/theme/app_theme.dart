import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/lucian_push_transition.dart';
import 'app_colors.dart';
import 'app_tokens.dart';

/// Màu nhấn theo ngữ cảnh của gia đình và nhà trường.
enum RoleTheme { neutral, parent, teacher }

/// Chủ đề Material 3 dùng chung bảng màu Kindexa và chữ Nunito.
abstract final class AppTheme {
  static const String brandFontFamily = 'Nunito';
  static final Map<(RoleTheme, Brightness), ThemeData> _themeCache = <(RoleTheme, Brightness), ThemeData>{};

  static ThemeData build(RoleTheme role, Brightness brightness) =>
      _themeCache.putIfAbsent((role, brightness), () => _buildUncached(role, brightness));

  static ThemeData _buildUncached(RoleTheme role, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = isDark ? _darkScheme(role) : _lightScheme(role);
    final tactile = isDark ? TactileTheme.dark : TactileTheme.light;
    final semantic = isDark ? SemanticColors.dark : SemanticColors.light;
    final activity = isDark ? ActivityColors.dark : ActivityColors.light;
    final background = isDark ? AppPalette.darkBackground : AppPalette.background;
    final focusRing = isDark ? AppPalette.darkFocusRing : AppPalette.focusRing;
    final typography = AppTypography.forColor(scheme.onSurface);
    final text = typography.toTextTheme();
    final roleVisual = role == RoleTheme.teacher ? RoleVisualStyle.staff : RoleVisualStyle.family;
    const duoBorderWidth = AppSizes.borderWidth;

    return ThemeData(
      useMaterial3: true,
      fontFamily: brandFontFamily,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      textTheme: text,
      extensions: [semantic, activity, tactile, typography, roleVisual],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? background : scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: AppSizes.headerMinHeight,
        centerTitle: false,
        titleSpacing: AppSpacing.md,
        titleTextStyle: typography.appBarTitle,
        foregroundColor: scheme.onSurface,
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        shape: Border(bottom: BorderSide(color: tactile.outlineSubtle, width: 1.5)),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle,
        constraints: const BoxConstraints(minHeight: AppSizes.inputMinHeight),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 3),
        floatingLabelStyle: text.labelLarge?.copyWith(
          color: isDark ? focusRing : AppPalette.actionStrong,
          fontWeight: FontWeight.w800,
        ),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        // Viền 2dp phong cách Duolingo: sắc nét trên nền Polar/Night và bật sáng Macaw/Bee khi focus.
        border: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: focusRing, width: duoBorderWidth),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: scheme.error, width: duoBorderWidth),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: scheme.error, width: duoBorderWidth),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.buttonFaceMinHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          backgroundColor: tactile.brandFace,
          foregroundColor: tactile.onBrandFace,
          disabledBackgroundColor: tactile.disabledFace,
          disabledForegroundColor: tactile.onDisabledFace,
          elevation: 0,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.buttonFaceMinHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          foregroundColor: tactile.linkText,
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.25),
          disabledForegroundColor: tactile.onDisabledFace,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
          foregroundColor: tactile.linkText,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tactile.brandFace,
        foregroundColor: tactile.onBrandFace,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
          side: BorderSide(color: tactile.brandDepth, width: duoBorderWidth),
        ),
        extendedTextStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.row),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer, size: AppSizes.icon + 1),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: AppSizes.icon),
        selectedLabelTextStyle: text.labelSmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: text.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
            size: selected ? AppSizes.icon + 1 : AppSizes.icon,
          );
        }),
        // NOTE: Không khóa cứng height để font scaling 200% không cắt nhãn tab.
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
        side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        selectedColor: scheme.secondaryContainer,
        checkmarkColor: scheme.onSecondaryContainer,
        labelStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: tactile.outlineSubtle,
        dragHandleSize: const Size(44, 5),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: scheme.surface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
        actionTextColor: scheme.primary,
        closeIconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: tactile.outlineInteractive, width: duoBorderWidth),
        ),
      ),
      dividerTheme: DividerThemeData(color: tactile.outlineSubtle, thickness: 2, space: 2),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: LucianPushPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ColorScheme _lightScheme(RoleTheme role) {
    final isTeacher = role == RoleTheme.teacher;
    final primaryContainer = isTeacher ? AppPalette.actionContainer : AppPalette.brandContainer;
    final onPrimaryContainer = isTeacher ? AppPalette.onActionContainer : AppPalette.onBrandContainer;
    return ColorScheme.light(
      primary: AppPalette.brandGreen,
      onPrimary: AppPalette.onBrand,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: AppPalette.actionStrong,
      onSecondary: AppPalette.onActionStrong,
      secondaryContainer: AppPalette.actionContainer,
      onSecondaryContainer: AppPalette.onActionContainer,
      tertiary: AppPalette.focusRing,
      onTertiary: Colors.white,
      tertiaryContainer: SemanticColors.light.infoContainer,
      onTertiaryContainer: SemanticColors.light.info,
      error: AppPalette.danger,
      onError: Colors.white,
      errorContainer: SemanticColors.light.dangerContainer,
      onErrorContainer: SemanticColors.light.danger,
      surface: AppPalette.surface,
      onSurface: AppPalette.textPrimary,
      onSurfaceVariant: AppPalette.textSecondary,
      surfaceContainerLowest: AppPalette.surface,
      surfaceContainerLow: AppPalette.background,
      surfaceContainer: AppPalette.surfaceSubtle,
      surfaceContainerHigh: AppPalette.surfaceSubtle,
      surfaceContainerHighest: AppPalette.outlineSubtle,
      outline: AppPalette.outlineInteractive,
      outlineVariant: AppPalette.outlineSubtle,
      scrim: AppPalette.scrimLight,
      shadow: TactileTheme.light.cardShadow,
      surfaceTint: Colors.transparent,
    );
  }

  static ColorScheme _darkScheme(RoleTheme role) {
    final isTeacher = role == RoleTheme.teacher;
    final primaryContainer = isTeacher ? AppPalette.darkActionContainer : AppPalette.darkBrandContainer;
    final onPrimaryContainer = isTeacher ? AppPalette.darkOnActionContainer : AppPalette.darkOnBrandContainer;
    return ColorScheme.dark(
      primary: AppPalette.darkBrandGreen,
      onPrimary: AppPalette.darkOnBrand,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: AppPalette.darkActionStrong,
      onSecondary: AppPalette.darkOnActionStrong,
      secondaryContainer: AppPalette.darkActionContainer,
      onSecondaryContainer: AppPalette.darkOnActionContainer,
      tertiary: AppPalette.darkFocusRing,
      onTertiary: AppPalette.darkBackground,
      tertiaryContainer: SemanticColors.dark.infoContainer,
      onTertiaryContainer: SemanticColors.dark.info,
      error: AppPalette.darkDanger,
      onError: AppPalette.darkOnDangerAction,
      errorContainer: SemanticColors.dark.dangerContainer,
      onErrorContainer: AppPalette.darkDanger,
      surface: AppPalette.darkSurface,
      onSurface: AppPalette.darkText,
      onSurfaceVariant: AppPalette.darkTextSecondary,
      surfaceContainerLowest: AppPalette.darkBackground,
      surfaceContainerLow: AppPalette.darkBackground,
      surfaceContainer: AppPalette.darkSurface,
      surfaceContainerHigh: AppPalette.darkSurfaceSubtle,
      surfaceContainerHighest: AppPalette.darkOutlineSubtle,
      outline: AppPalette.darkOutlineInteractive,
      outlineVariant: AppPalette.darkOutlineSubtle,
      scrim: AppPalette.scrimDark,
      shadow: TactileTheme.dark.cardShadow,
      surfaceTint: Colors.transparent,
    );
  }
}
