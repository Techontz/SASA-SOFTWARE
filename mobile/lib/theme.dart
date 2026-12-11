import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Status colours. Every badge that uses one also carries a word.
enum Tone { neutral, accent, info, success, warning, danger }

/// The app's colours, in a dark and a light scheme. Dark is the default:
/// deep navy-black like the SASA website hero, with the SASA orange accent.
class Palette {
  const Palette({
    required this.brightness,
    required this.bg,
    required this.card,
    required this.cardHigh,
    required this.ink,
    required this.secondary,
    required this.tertiary,
    required this.separator,
    required this.accent,
    required this.accentSoft,
    required this.brand,
  });

  final Brightness brightness;
  final Color bg;
  final Color card;
  final Color cardHigh;
  final Color ink;
  final Color secondary;
  final Color tertiary;
  final Color separator;
  final Color accent;
  final Color accentSoft;
  final Color brand;

  bool get isDark => brightness == Brightness.dark;

  static const dark = Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF05080F),
    card: Color(0xFF111723),
    cardHigh: Color(0xFF1A2231),
    ink: Color(0xFFF5F7FA),
    secondary: Color(0xFF9AA4B2),
    tertiary: Color(0xFF5E6878),
    separator: Color(0xFF222B3A),
    accent: Color(0xFFEE8A45),
    accentSoft: Color(0x33EE8A45),
    brand: Color(0xFF80C6D2),
  );

  static const light = Palette(
    brightness: Brightness.light,
    bg: Color(0xFFF4F5F7),
    card: Color(0xFFFFFFFF),
    cardHigh: Color(0xFFECEEF2),
    ink: Color(0xFF0B1220),
    secondary: Color(0xFF5B6575),
    tertiary: Color(0xFF8C95A3),
    separator: Color(0xFFE1E4EA),
    accent: Color(0xFFBD591D),
    accentSoft: Color(0x1FBD591D),
    brand: Color(0xFF216B7A),
  );

  /// Foreground and background for a status tone.
  (Color fg, Color bg) tone(Tone tone) {
    switch (tone) {
      case Tone.accent:
        return (accent, accentSoft);
      case Tone.info:
        return isDark ? (const Color(0xFF7CC4FF), const Color(0x297CC4FF)) : (const Color(0xFF1D5FA8), const Color(0x1A1D5FA8));
      case Tone.success:
        return isDark ? (const Color(0xFF6FD69A), const Color(0x296FD69A)) : (const Color(0xFF17703F), const Color(0x1A17703F));
      case Tone.warning:
        return isDark ? (const Color(0xFFF5C35B), const Color(0x29F5C35B)) : (const Color(0xFF8A5A00), const Color(0x1F8A5A00));
      case Tone.danger:
        return isDark ? (const Color(0xFFFF7A70), const Color(0x29FF7A70)) : (const Color(0xFFB3261E), const Color(0x1AB3261E));
      case Tone.neutral:
        return (secondary, cardHigh);
    }
  }
}

/// Lets any widget read the active palette.
class PaletteScope extends InheritedWidget {
  const PaletteScope({super.key, required this.palette, required super.child});
  final Palette palette;

  static Palette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PaletteScope>()?.palette ?? Palette.dark;

  @override
  bool updateShouldNotify(PaletteScope oldWidget) => oldWidget.palette != palette;
}

extension PaletteContext on BuildContext {
  Palette get palette => PaletteScope.of(this);
}

/// Type scale: big, heavy titles with tight tracking, calm body text.
/// The platform's own font is used (San Francisco on iPhone, Roboto on Android).
class Font {
  static const largeTitle = TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1.0, height: 1.1);
  static const title1 = TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.12);
  static const title2 = TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.18);
  static const title3 = TextStyle(fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.35, height: 1.2);
  static const headline = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.2, height: 1.3);
  static const body = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: -0.15, height: 1.4);
  static const subhead = TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400, letterSpacing: -0.1, height: 1.35);
  static const footnote = TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.3);
  static const caption = TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: 0.6, height: 1.2);
}

ThemeData themeFor(Palette p) {
  final base = ThemeData(
    brightness: p.brightness,
    useMaterial3: true,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: p.accent, brightness: p.brightness, primary: p.accent, surface: p.card),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink),
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.accent, selectionHandleColor: p.accent),
    dividerColor: p.separator,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

const double gutter = 20;
