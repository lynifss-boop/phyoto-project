import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna & tipografi bergaya Retro Y2K / Digicam 2000-an.
class Y2KColors {
  Y2KColors._();

  static const Color bgDark = Color(0xFF120B24);
  static const Color bgPanel = Color(0xFF1D1338);
  static const Color bgSurface = Color(0xFF281B4B);

  static const Color neonPink = Color(0xFFFF4DC4);
  static const Color cyberCyan = Color(0xFF00F0FF);
  static const Color acidLime = Color(0xFFC8FF00);
  static const Color pastelLavender = Color(0xFFD5B8FF);
  static const Color pastelMint = Color(0xFFA8F9FF);
  static const Color pastelPeach = Color(0xFFFFC8A2);
  static const Color digicamOrange = Color(0xFFFF7A00);

  // Chrome & Silver metallic gradients
  static const Color chromeLight = Color(0xFFF5F7FA);
  static const Color chromeMid = Color(0xFFC3C9D6);
  static const Color chromeDark = Color(0xFF6B7385);

  static const LinearGradient chromeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFD0D6E2),
      Color(0xFF8E97AB),
      Color(0xFFE9EDF5),
    ],
  );

  static const LinearGradient y2kAuraGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF4DC4),
      Color(0xFF9B5DE5),
      Color(0xFF00F0FF),
    ],
  );
}

class Y2KTheme {
  Y2KTheme._();

  static TextStyle pixelTitle({double size = 16, Color color = Colors.white}) {
    return GoogleFonts.pressStart2p(
      fontSize: size,
      color: color,
      height: 1.35,
      letterSpacing: 0.8,
    );
  }

  static TextStyle lcdMono({
    double size = 18,
    Color color = Y2KColors.acidLime,
    FontWeight weight = FontWeight.bold,
  }) {
    return GoogleFonts.vt323(
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: 1.2,
    );
  }

  static TextStyle retroMono({
    double size = 13,
    Color color = Colors.white,
    FontWeight weight = FontWeight.w600,
  }) {
    return GoogleFonts.spaceMono(
      fontSize: size,
      color: color,
      fontWeight: weight,
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: Y2KColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: Y2KColors.neonPink,
        secondary: Y2KColors.cyberCyan,
        surface: Y2KColors.bgPanel,
        tertiary: Y2KColors.acidLime,
      ),
      textTheme: GoogleFonts.spaceMonoTextTheme(base.textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Y2KColors.bgPanel,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: pixelTitle(size: 13, color: Y2KColors.cyberCyan),
        iconTheme: const IconThemeData(color: Y2KColors.cyberCyan),
      ),
    );
  }
}
