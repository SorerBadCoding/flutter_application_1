import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Inter for English, Noto Sans Khmer for Khmer letters
/// (see pubspec.yaml > fonts). Flutter uses the fallback font
/// automatically for any letter Inter doesn't have.
const String appFont = 'Inter';
const List<String> appFontFallback = ['NotoSansKhmer'];

/// App name shown on the login screen and app bar.
const String appName = 'ABA Clone';

/// Brand colors, picked to match the ABA Mobile app.
class AppColors {
  static const Color navyDark = Color(0xFF0C1A26);
  static const Color navy = Color(0xFF14283A);
  static const Color navyLight = Color(0xFF2A4257);
  static const Color teal = Color(0xFF4FB8D6);
  static const Color tealDark = Color(0xFF2B7FA3);
  static const Color red = Color(0xFFE0524A);
  static const Color green = Color(0xFF3BA776);
  static const Color navi = Color(0xFFB9A6FF);

  // Older names still used by some screens.
  static const Color primary = tealDark;
  static const Color primaryDark = navyDark;
  static const Color accent = red;
  static const Color income = green;
}

/// Colors for the ABA-style screens. Changes with light / dark mode.
class AbaPalette {
  final Color background; // page background
  final Color backgroundTop; // top of the home panel gradient
  final Color panel; // bottom of the home panel, section panels
  final Color tile; // black tiles and cards
  final Color card; // notification cards
  final Color text;
  final Color subtext;
  final Color divider;

  const AbaPalette({
    required this.background,
    required this.backgroundTop,
    required this.panel,
    required this.tile,
    required this.card,
    required this.text,
    required this.subtext,
    required this.divider,
  });

  static const dark = AbaPalette(
    background: Color(0xFF14283A),
    backgroundTop: Color(0xFF0C1A26),
    panel: Color(0xFF243B50),
    tile: Color(0xFF000000),
    card: Color(0xFF1F3447),
    text: Colors.white,
    subtext: Color(0xFF9FB0BF),
    divider: Color(0x33FFFFFF),
  );

  static const light = AbaPalette(
    background: Color(0xFFE9EFF4),
    backgroundTop: Color(0xFFD5E2EC),
    panel: Color(0xFFF6F9FB),
    tile: Colors.white,
    card: Colors.white,
    text: Color(0xFF0C1A26),
    subtext: Color(0xFF5B6B79),
    divider: Color(0x22000000),
  );

  static AbaPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// The current theme mode. The Settings screen changes it,
/// and main.dart listens to it to rebuild the whole app.
/// Starts in dark mode, like the real ABA app.
final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.dark);

ThemeData buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final palette = isLight ? AbaPalette.light : AbaPalette.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.tealDark,
    brightness: brightness,
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: appFont,
    fontFamilyFallback: appFontFallback,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    appBarTheme: AppBarTheme(
      backgroundColor: isLight ? AppColors.tealDark : AppColors.navyDark,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    // iPhone-style slide animation when opening screens (on Android too).
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    cardTheme: CardThemeData(
      color: palette.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: AppColors.tealDark,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: isLight ? AppColors.tealDark : AppColors.teal,
      unselectedItemColor: palette.subtext,
      backgroundColor: isLight ? Colors.white : AppColors.navyDark,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
