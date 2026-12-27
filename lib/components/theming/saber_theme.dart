/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saber/components/design_system/opennote_apple_tokens.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/data/prefs.dart';
import 'package:sbn/font_fallbacks.dart';

abstract class SaberTheme {
  /// Builds the flagship Opennote Studio [ThemeData] from [colorScheme] and [platform].
  ///
  /// On iOS/macOS this applies Apple HIG styling: alabaster paper and OLED
  /// grouped surfaces, `0.5px` separators, continuous corners, SF Pro
  /// optical tracking, Cupertino page transitions, and splash-free taps.
  static ThemeData createTheme(
    ColorScheme colorScheme,
    TargetPlatform platform,
  ) {
    colorScheme = _adjustColorScheme(colorScheme, platform);
    final brightness = colorScheme.brightness;
    final isApple = platform.isCupertino;
    final scaffoldBg = isApple
        ? colorScheme.surface
        : Color.lerp(
            colorScheme.surface,
            OpennoteTokens.studioSurface(brightness),
            0.72,
          )!;
    final textTheme = _Components.textTheme(platform, colorScheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      platform: platform,
      splashFactory: isApple ? NoSplash.splashFactory : null,
      splashColor: isApple ? Colors.transparent : null,
      highlightColor: isApple
          ? colorScheme.onSurface.withValues(alpha: 0.05)
          : null,
      pageTransitionsTheme: _Components.pageTransitionsTheme,
      progressIndicatorTheme: _Components.progressIndicatorTheme,
      cardColor: isApple
          ? OpennoteAppleTokens.card(brightness)
          : OpennoteTokens.cardSurface(brightness),
      cardTheme: _Components.cardTheme(colorScheme, isApple),
      dialogTheme: _Components.dialogTheme(colorScheme, isApple),
      bottomSheetTheme: _Components.bottomSheetTheme(colorScheme, isApple),
      navigationRailTheme: _Components.navigationRailTheme(colorScheme),
      cupertinoOverrideTheme: _Components.cupertinoOverrideTheme,
      appBarTheme: _Components.appBarTheme(colorScheme, textTheme, isApple),
      inputDecorationTheme: _Components.inputDecorationTheme(
        colorScheme,
        isApple,
      ),
      chipTheme: _Components.chipTheme(colorScheme, textTheme, isApple),
      filledButtonTheme: _Components.filledButtonTheme(
        textTheme,
        colorScheme,
        isApple,
      ),
      outlinedButtonTheme: _Components.outlinedButtonTheme(
        textTheme,
        colorScheme,
        isApple,
      ),
      textButtonTheme: _Components.textButtonTheme(
        textTheme,
        colorScheme,
        isApple,
      ),
      dividerTheme: _Components.dividerTheme(colorScheme, isApple),
      popupMenuTheme: isApple ? _Components.popupMenuTheme(colorScheme) : null,
      menuTheme: isApple ? _Components.menuTheme(colorScheme) : null,
      snackBarTheme: isApple ? _Components.snackBarTheme(colorScheme) : null,
    );
  }

  /// Creates a [ThemeData] seeded from [seedColor], [brightness], and [platform].
  static ThemeData createThemeFromSeed(
    Color seedColor,
    Brightness brightness,
    TargetPlatform platform, {
    @Deprecated(
      'High contrast is not implemented here. '
      'Use ColorScheme.withHighContrast() instead',
    )
    bool highContrast = false,
  }) {
    final colorScheme = platform.isCupertino
        ? _cupertinoColorScheme(seedColor, brightness)
        : ColorScheme.fromSeed(brightness: brightness, seedColor: seedColor);
    return createTheme(colorScheme, platform);
  }

  /// Creates a clean, native-feeling iOS [ColorScheme] seeded from [seedColor].
  static ColorScheme _cupertinoColorScheme(
    Color seedColor,
    Brightness brightness,
  ) {
    final base = ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: seedColor,
    );
    return _applyCupertinoSurfaces(base);
  }

  /// Applies the Apple HIG grouped surface hierarchy and neutral label inks.
  static ColorScheme _applyCupertinoSurfaces(ColorScheme colorScheme) {
    final brightness = colorScheme.brightness;
    final isDark = brightness == Brightness.dark;
    return colorScheme.copyWith(
      surface: OpennoteAppleTokens.paper(brightness),
      onSurface: OpennoteAppleTokens.label(brightness),
      onSurfaceVariant: OpennoteAppleTokens.secondaryLabel(brightness),
      surfaceTint: Colors.transparent,
      surfaceContainerLowest: isDark
          ? OpennoteAppleTokens.paperDark
          : OpennoteAppleTokens.cardLight,
      surfaceContainerLow: OpennoteAppleTokens.card(brightness),
      surfaceContainer: isDark
          ? OpennoteAppleTokens.cardDark
          : OpennoteAppleTokens.groupedBackgroundLight,
      surfaceContainerHigh: isDark
          ? OpennoteAppleTokens.elevatedDark
          : const Color(0xFFEBEBF0),
      surfaceContainerHighest: isDark
          ? const Color(0xFF3A3A3C)
          : OpennoteAppleTokens.separatorLight,
      outline: isDark ? const Color(0xFF636366) : const Color(0xFFC7C7CC),
      outlineVariant: OpennoteAppleTokens.separator(brightness),
    );
  }

  /// Adjusts surface hierarchy tokens in the [ColorScheme] for studio clarity.
  static ColorScheme _adjustColorScheme(
    ColorScheme colorScheme,
    TargetPlatform platform,
  ) {
    if (platform.isCupertino) {
      return _applyCupertinoSurfaces(colorScheme);
    }
    final brightness = colorScheme.brightness;
    return colorScheme.copyWith(
      surface: Color.lerp(
        colorScheme.surface,
        OpennoteTokens.studioSurface(brightness),
        0.55,
      )!,
      surfaceContainerLowest: OpennoteTokens.cardSurface(brightness),
      surfaceContainerLow: OpennoteTokens.cardSurface(brightness),
      surfaceContainer: Color.lerp(
        OpennoteTokens.subtleSurface(brightness),
        colorScheme.surfaceTint,
        0.02,
      )!,
      surfaceContainerHigh: OpennoteTokens.elevatedSurface(brightness),
    );
  }
}

abstract class _Components {
  static TextTheme textTheme(TargetPlatform platform, ColorScheme colorScheme) {
    final typography = Typography.material2021(
      platform: platform,
      colorScheme: colorScheme,
    );
    final base = colorScheme.brightness == Brightness.dark
        ? typography.white
        : typography.black;
    final geometry = typography.englishLike;
    final isApple = platform.isCupertino;
    final displayFallback = isApple
        ? OpennoteAppleTokens.displayFontFallback
        : null;
    final textFallback = isApple ? OpennoteAppleTokens.textFontFallback : null;

    TextStyle? display(
      TextStyle? style,
      TextStyle? size,
      FontWeight weight,
      double height,
    ) => _optical(style, size)?.copyWith(
      fontWeight: weight,
      height: height,
      fontFamilyFallback: displayFallback,
    );

    TextStyle? text(
      TextStyle? style,
      TextStyle? size, {
      FontWeight? weight,
      double? height,
    }) {
      final tracked = isApple ? _optical(style, size) : style;
      return tracked?.copyWith(
        fontWeight: weight,
        height: height,
        fontFamilyFallback: textFallback,
      );
    }

    final g = geometry;
    final refined = base.copyWith(
      displayLarge: display(
        base.displayLarge,
        g.displayLarge,
        FontWeight.w700,
        1.1,
      ),
      displayMedium: display(
        base.displayMedium,
        g.displayMedium,
        FontWeight.w700,
        1.12,
      ),
      displaySmall: display(
        base.displaySmall,
        g.displaySmall,
        FontWeight.w700,
        1.15,
      ),
      headlineLarge: display(
        base.headlineLarge,
        g.headlineLarge,
        FontWeight.w700,
        1.18,
      ),
      headlineMedium: display(
        base.headlineMedium,
        g.headlineMedium,
        FontWeight.w700,
        1.2,
      ),
      headlineSmall: display(
        base.headlineSmall,
        g.headlineSmall,
        FontWeight.w600,
        1.25,
      ),
      titleLarge: display(base.titleLarge, g.titleLarge, FontWeight.w600, 1.28),
      titleMedium: display(
        base.titleMedium,
        g.titleMedium,
        FontWeight.w600,
        1.32,
      ),
      titleSmall: display(base.titleSmall, g.titleSmall, FontWeight.w600, 1.35),
      bodyLarge: text(base.bodyLarge, g.bodyLarge, height: 1.5),
      bodyMedium: text(base.bodyMedium, g.bodyMedium, height: 1.47),
      bodySmall: text(base.bodySmall, g.bodySmall, height: 1.45),
      labelLarge: text(
        base.labelLarge?.copyWith(letterSpacing: -0.05),
        g.labelLarge,
        weight: FontWeight.w600,
      ),
      labelMedium: text(
        base.labelMedium?.copyWith(letterSpacing: 0.05),
        g.labelMedium,
        weight: FontWeight.w500,
      ),
      labelSmall: text(base.labelSmall, g.labelSmall),
    );

    if (stows.hyperlegibleFont.value) {
      return refined.withFont(
        fontFamily: 'AtkinsonHyperlegibleNext',
        fontFamilyFallback: saberSansSerifFontFallbacks,
      );
    }
    return refined;
  }

  /// Applies [OpennoteAppleTokens.opticalTracking] to [style] using the font
  /// size from the localized-geometry-independent [size] style.
  static TextStyle? _optical(TextStyle? style, TextStyle? size) {
    final fontSize = size?.fontSize;
    if (style == null || fontSize == null) return style;
    return style.copyWith(
      letterSpacing: OpennoteAppleTokens.opticalTracking(fontSize),
    );
  }

  static final pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      ...const PageTransitionsTheme().builders,
      TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: const CupertinoPageTransitionsBuilder(),
    },
  );

  static const progressIndicatorTheme = ProgressIndicatorThemeData(
    // ignore: deprecated_member_use
    year2023: false,
    stopIndicatorColor: Colors.transparent,
  );

  static BorderSide _hairline(ColorScheme colorScheme, bool isApple) => isApple
      ? OpennoteAppleTokens.hairlineSide(colorScheme.brightness)
      : OpennoteTokens.hairlineBorder(colorScheme);

  static OutlinedBorder _shape(
    double radius,
    bool isApple, {
    BorderSide side = BorderSide.none,
  }) {
    if (isApple) return OpennoteAppleTokens.continuousShape(radius, side: side);
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      side: side,
    );
  }

  static CardThemeData cardTheme(ColorScheme colorScheme, bool isApple) {
    final brightness = colorScheme.brightness;
    return CardThemeData(
      elevation: 0,
      color: isApple
          ? OpennoteAppleTokens.card(brightness)
          : OpennoteTokens.cardSurface(brightness),
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: _shape(
        isApple ? OpennoteAppleTokens.radiusCard : OpennoteTokens.radiusMd,
        isApple,
        side: _hairline(colorScheme, isApple),
      ),
    );
  }

  static DialogThemeData dialogTheme(ColorScheme colorScheme, bool isApple) {
    final brightness = colorScheme.brightness;
    if (isApple) {
      return DialogThemeData(
        elevation: 16,
        shadowColor: Colors.black.withValues(alpha: 0.22),
        backgroundColor: OpennoteAppleTokens.elevated(brightness),
        surfaceTintColor: Colors.transparent,
        barrierColor: Colors.black.withValues(
          alpha: brightness == Brightness.dark ? 0.48 : 0.22,
        ),
        shape: OpennoteAppleTokens.continuousShape(OpennoteTokens.radiusLg),
      );
    }
    return DialogThemeData(
      elevation: 4,
      backgroundColor: OpennoteTokens.cardSurface(brightness),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: OpennoteTokens.borderRadiusLg,
        side: OpennoteTokens.hairlineBorder(colorScheme),
      ),
    );
  }

  static BottomSheetThemeData bottomSheetTheme(
    ColorScheme colorScheme,
    bool isApple,
  ) {
    final brightness = colorScheme.brightness;
    if (isApple) {
      return BottomSheetThemeData(
        elevation: 0,
        backgroundColor: OpennoteAppleTokens.elevated(brightness),
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        dragHandleColor: OpennoteAppleTokens.grabber(brightness),
        dragHandleSize: OpennoteAppleTokens.grabberSize,
        modalBarrierColor: Colors.black.withValues(
          alpha: brightness == Brightness.dark ? 0.48 : 0.22,
        ),
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(OpennoteAppleTokens.radiusSheet),
          ),
        ),
      );
    }
    return BottomSheetThemeData(
      elevation: 4,
      backgroundColor: OpennoteTokens.cardSurface(brightness),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      dragHandleColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.28),
      dragHandleSize: OpennoteAppleTokens.grabberSize,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OpennoteTokens.radiusLg),
        ),
      ),
    );
  }

  static NavigationRailThemeData navigationRailTheme(ColorScheme colorScheme) {
    return NavigationRailThemeData(
      backgroundColor: Colors.transparent,
      indicatorColor: colorScheme.primary.withValues(alpha: 0.14),
      selectedIconTheme: IconThemeData(color: colorScheme.primary, size: 22),
      unselectedIconTheme: IconThemeData(
        color: colorScheme.onSurfaceVariant,
        size: 22,
      ),
      selectedLabelTextStyle: TextStyle(
        color: colorScheme.primary,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
        fontSize: 13,
      ),
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: OpennoteTokens.borderRadiusSm,
      ),
    );
  }

  static const cupertinoOverrideTheme = NoDefaultCupertinoThemeData(
    applyThemeToAll: true,
  );

  static AppBarTheme appBarTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
    bool isApple,
  ) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final titleStyle = textTheme.titleLarge?.copyWith(
      color: colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    return AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: colorScheme.onSurface,
      iconTheme: IconThemeData(color: colorScheme.onSurface, size: 22),
      systemOverlayStyle:
          (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      titleTextStyle: isApple
          ? titleStyle
          : titleStyle?.copyWith(letterSpacing: -0.25),
    );
  }

  static InputDecorationTheme inputDecorationTheme(
    ColorScheme colorScheme,
    bool isApple,
  ) {
    if (isApple) return _appleInputDecorationTheme(colorScheme);
    final hairline = OpennoteTokens.hairlineBorder(colorScheme);
    final errorBorder = BorderSide(
      color: colorScheme.error,
      width: OpennoteTokens.hairlineWidth,
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: OpennoteTokens.subtleSurface(colorScheme.brightness),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OpennoteTokens.s3 + 2,
        vertical: OpennoteTokens.s3,
      ),
      border: OutlineInputBorder(
        borderRadius: OpennoteTokens.borderRadiusSm,
        borderSide: hairline,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: OpennoteTokens.borderRadiusSm,
        borderSide: hairline,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: OpennoteTokens.borderRadiusSm,
        borderSide: OpennoteTokens.focusBorder(colorScheme),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: OpennoteTokens.borderRadiusSm,
        borderSide: errorBorder,
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: OpennoteTokens.borderRadiusSm,
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    );
  }

  static InputDecorationTheme _appleInputDecorationTheme(
    ColorScheme colorScheme,
  ) {
    const radius = BorderRadius.all(Radius.circular(10));
    const none = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: OpennoteAppleTokens.fill(colorScheme.brightness),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OpennoteTokens.s3 + 2,
        vertical: OpennoteTokens.s3,
      ),
      border: none,
      enabledBorder: none,
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.7),
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: colorScheme.error,
          width: OpennoteAppleTokens.hairlineWidth,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.error),
      ),
      hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    );
  }

  static ChipThemeData chipTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
    bool isApple,
  ) {
    return ChipThemeData(
      elevation: 0,
      pressElevation: 0,
      backgroundColor: isApple
          ? OpennoteAppleTokens.card(colorScheme.brightness)
          : OpennoteTokens.cardSurface(colorScheme.brightness),
      selectedColor: colorScheme.primary.withValues(alpha: 0.14),
      surfaceTintColor: Colors.transparent,
      side: _hairline(colorScheme, isApple),
      shape: _shape(OpennoteTokens.radiusSm, isApple),
      labelStyle: textTheme.labelMedium?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(
        color: colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: OpennoteTokens.s2,
        vertical: OpennoteTokens.s1,
      ),
    );
  }

  static double _buttonRadius(bool isApple) =>
      isApple ? OpennoteAppleTokens.radiusControl : OpennoteTokens.radiusSm;

  static TextStyle? _buttonTextStyle(TextTheme textTheme, bool isApple) =>
      textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: isApple ? OpennoteAppleTokens.opticalTracking(15) : -0.1,
      );

  static FilledButtonThemeData filledButtonTheme(
    TextTheme textTheme,
    ColorScheme colorScheme,
    bool isApple,
  ) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        minimumSize: const Size(0, OpennoteAppleTokens.minTapTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: OpennoteTokens.s4,
          vertical: OpennoteTokens.s2 + 2,
        ),
        splashFactory: isApple ? NoSplash.splashFactory : null,
        shape: _shape(_buttonRadius(isApple), isApple),
        textStyle: _buttonTextStyle(textTheme, isApple),
      ),
    );
  }

  static OutlinedButtonThemeData outlinedButtonTheme(
    TextTheme textTheme,
    ColorScheme colorScheme,
    bool isApple,
  ) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        elevation: 0,
        minimumSize: const Size(0, OpennoteAppleTokens.minTapTarget),
        foregroundColor: colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(
          horizontal: OpennoteTokens.s4,
          vertical: OpennoteTokens.s2 + 2,
        ),
        side: _hairline(colorScheme, isApple),
        splashFactory: isApple ? NoSplash.splashFactory : null,
        shape: _shape(_buttonRadius(isApple), isApple),
        textStyle: _buttonTextStyle(textTheme, isApple),
      ),
    );
  }

  static TextButtonThemeData textButtonTheme(
    TextTheme textTheme,
    ColorScheme colorScheme,
    bool isApple,
  ) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: Size(0, isApple ? OpennoteAppleTokens.minTapTarget : 40),
        padding: const EdgeInsets.symmetric(
          horizontal: OpennoteTokens.s3,
          vertical: OpennoteTokens.s2,
        ),
        splashFactory: isApple ? NoSplash.splashFactory : null,
        shape: _shape(_buttonRadius(isApple), isApple),
        textStyle: _buttonTextStyle(textTheme, isApple),
      ),
    );
  }

  static DividerThemeData dividerTheme(ColorScheme colorScheme, bool isApple) {
    if (isApple) {
      return DividerThemeData(
        color: OpennoteAppleTokens.separator(colorScheme.brightness),
        thickness: OpennoteAppleTokens.hairlineWidth,
        space: 1,
      );
    }
    return DividerThemeData(
      color: OpennoteTokens.hairlineColor(colorScheme),
      thickness: OpennoteTokens.hairlineWidth,
      space: 1,
    );
  }

  static PopupMenuThemeData popupMenuTheme(ColorScheme colorScheme) {
    final brightness = colorScheme.brightness;
    return PopupMenuThemeData(
      color: OpennoteAppleTokens.elevated(brightness),
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      shape: OpennoteAppleTokens.continuousShape(
        13,
        side: OpennoteAppleTokens.hairlineSide(brightness),
      ),
    );
  }

  static MenuThemeData menuTheme(ColorScheme colorScheme) {
    final brightness = colorScheme.brightness;
    return MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          OpennoteAppleTokens.elevated(brightness),
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(10),
        shadowColor: WidgetStatePropertyAll(
          Colors.black.withValues(alpha: 0.2),
        ),
        shape: WidgetStatePropertyAll(
          OpennoteAppleTokens.continuousShape(
            13,
            side: OpennoteAppleTokens.hairlineSide(brightness),
          ),
        ),
      ),
    );
  }

  static SnackBarThemeData snackBarTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: isDark
          ? OpennoteAppleTokens.elevatedDark
          : const Color(0xF21D1D1F),
      contentTextStyle: const TextStyle(
        color: OpennoteAppleTokens.labelDark,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      shape: OpennoteAppleTokens.continuousShape(
        OpennoteAppleTokens.radiusCard,
      ),
    );
  }
}

extension SaberThemePlatform on TargetPlatform {
  bool get isCupertino => switch (this) {
    TargetPlatform.iOS => true,
    TargetPlatform.macOS => true,
    _ => false,
  };
}
