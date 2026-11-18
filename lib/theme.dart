import 'package:material_ui/material_ui.dart';

/// Brand font. Drop the Thmanyah font files into assets/fonts and declare
/// them in pubspec.yaml (see assets/fonts/README.md). Until then the system
/// font is used automatically.
const kFont = 'Thmanyah';

class C {
  static const ink = Color(0xFF0B1220);
  static const sky = Color(0xFFBFE6FF);
  static const skyDeep = Color(0xFF8CCBFF);
  static const accent = Color(0xFF2EB5F5);
  static const teal = Color(0xFF14B8D4);
  static const surface = Color(0xFFF3F6FA);
  static const line = Color(0xFFE6ECF3);
  static const muted = Color(0xFF7B8794);
  static const good = Color(0xFF22A06B);
  static const warn = Color(0xFFE0952B);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: kFont,
      colorScheme: ColorScheme.fromSeed(seedColor: C.accent, primary: C.ink),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: C.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(color: C.accent, width: 1.5)),
        hintStyle: const TextStyle(color: C.muted),
      ),
    );

const h1 = TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1.15, color: C.ink);
const h2 = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.2, color: C.ink);
const h3 = TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.ink);
const body = TextStyle(fontSize: 15, color: C.ink);
const small = TextStyle(fontSize: 12.5, color: C.muted);
