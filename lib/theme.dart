import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const blue = Color(0xFF2563EB);
  static const blueLight = Color(0xFF4F93F2);
  static const ink = Color(0xFF141926);
  static const gray = Color(0xFF6B7280);
  static const bg = Color(0xFFF4F6FB);
  static const field = Color(0xFFEDEEF3);
  static const cream = Color(0xFFF5EADB);
  static const canvasBg = Color(0xFFE6EAF4);
  static const chip = Color(0xFFF1F3F9);
  static const tint = Color(0xFFE8EFFF);
  static const red = Color(0xFFE5484D);
  static const track = Color(0xFFDDE3EF);
}

const blueGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [C.blueLight, C.blue],
);
const buttonGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF2D73F0), Color(0xFF1B58D8)],
);
const softShadow = [
  BoxShadow(color: Color(0x12000000), blurRadius: 18, offset: Offset(0, 6)),
];

TextStyle fig(double size, {FontWeight w = FontWeight.w600, Color c = C.ink, double? h}) =>
    GoogleFonts.figtree(fontSize: size, fontWeight: w, color: c, height: h);

/// Typeface used by editor text layers: Figtree, Georgia (metric twin Gelasio), Mono.
TextStyle faceStyle(String font,
    {required double size,
    required FontWeight weight,
    required Color color,
    double spacing = 0,
    double height = 1.1,
    List<Shadow>? shadows}) {
  switch (font) {
    case 'Georgia':
      return GoogleFonts.gelasio(fontSize: size, fontWeight: weight, color: color, letterSpacing: spacing, height: height, shadows: shadows);
    case 'Mono':
      return GoogleFonts.robotoMono(fontSize: size, fontWeight: weight, color: color, letterSpacing: spacing, height: height, shadows: shadows);
    default:
      return GoogleFonts.figtree(fontSize: size, fontWeight: weight, color: color, letterSpacing: spacing, height: height, shadows: shadows);
  }
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.blue, primary: C.blue, surface: Colors.white),
    scaffoldBackgroundColor: C.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.figtreeTextTheme(base.textTheme).apply(bodyColor: C.ink, displayColor: C.ink),
    sliderTheme: SliderThemeData(
      activeTrackColor: C.blue,
      inactiveTrackColor: C.track,
      thumbColor: Colors.white,
      trackHeight: 6,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 13, elevation: 3),
      overlayShape: SliderComponentShape.noOverlay,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? C.blue : const Color(0xFFB8BFCC)),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.ink,
      contentTextStyle: GoogleFonts.figtree(color: Colors.white, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
