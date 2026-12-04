import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

abstract final class HayaloColors {
  static const Color pencil = Color(0xFFFFB703);
  static const Color ink = Color(0xFF233142);
  static const Color cream = Color(0xFFFFF8EC);
  static const Color sea = Color(0xFF8ECAE6);
  static const Color deepSea = Color(0xFF219EBC);
  static const Color sand = Color(0xFFFFE8B8);
  static const Color leaf = Color(0xFF52B788);
  static const Color eraser = Color(0xFFFF8FA3);
}

/// [emojiFont]: a font family to draw emoji with where the platform brings
/// none (the store screenshot tool); phones use their own.
ThemeData hayaloTheme({String? emojiFont}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: HayaloColors.pencil,
    primary: HayaloColors.deepSea,
    onPrimary: Colors.white,
    surface: HayaloColors.cream,
  );
  final textTheme = Typography.blackMountainView.apply(
    bodyColor: HayaloColors.ink,
    displayColor: HayaloColors.ink,
    fontFamilyFallback: emojiFont == null ? null : [emojiFont],
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: HayaloColors.cream,
    appBarTheme: const AppBarThemeData(
      backgroundColor: HayaloColors.cream,
      foregroundColor: HayaloColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        // Based on the theme style so the font family is kept.
        textStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        shape: const StadiumBorder(),
      ),
    ),
    textTheme: textTheme,
  );
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Language code used to resolve lesson texts and narration.
  String get lang => Localizations.localeOf(this).languageCode;
}
