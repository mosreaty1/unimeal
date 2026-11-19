import 'material.dart';

/// Design tokens. Override [ProductUiTokens.fontFamily] to use your own font.
class ProductUiTokens {
  static String? fontFamily; // e.g. 'Thmanyah'

  static const ink = Color(0xFF0B1220);
  static const sky = Color(0xFFBFE6FF);
  static const accent = Color(0xFF2EB5F5);
  static const surface = Color(0xFFF3F6FA);
  static const line = Color(0xFFE6ECF3);
  static const muted = Color(0xFF7B8794);
  static const good = Color(0xFF22A06B);

  static TextStyle get h2 => TextStyle(
      fontFamily: fontFamily, fontSize: 24, fontWeight: FontWeight.w700, height: 1.2, color: ink);
  static TextStyle get h3 => TextStyle(
      fontFamily: fontFamily, fontSize: 18, fontWeight: FontWeight.w700, color: ink);
  static TextStyle get body => TextStyle(fontFamily: fontFamily, fontSize: 15, color: ink);
  static TextStyle get small => TextStyle(fontFamily: fontFamily, fontSize: 12.5, color: muted);
}

/// Soft pastel version of a product colour (card background).
Color pastel(Color c) => Color.lerp(c, Colors.white, .78)!;
