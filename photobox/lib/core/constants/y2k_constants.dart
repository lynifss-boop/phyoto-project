import 'package:flutter/material.dart';
import '../../models/frame_template.dart';
import '../theme/y2k_theme.dart';

class Y2KConstants {
  Y2KConstants._();

  static const List<FrameTemplate> frameTemplates = [
    FrameTemplate(
      id: 'pastel_bubblegum',
      name: 'BUBBLEGUM 00',
      tag: 'SOLID PASTEL',
      patternType: FramePatternType.solidPastel,
      primaryColor: Color(0xFFFFB6E6),
      secondaryColor: Color(0xFFFF4DC4),
      textColor: Color(0xFF2B0A3D),
    ),
    FrameTemplate(
      id: 'pastel_mint',
      name: 'CYBER MINT',
      tag: 'SOLID PASTEL',
      patternType: FramePatternType.solidPastel,
      primaryColor: Color(0xFFA8F9FF),
      secondaryColor: Color(0xFF00B4D8),
      textColor: Color(0xFF0A2239),
    ),
    FrameTemplate(
      id: 'y2k_hologram',
      name: 'HOLO AURA',
      tag: 'Y2K GRADIENT',
      patternType: FramePatternType.y2kGradient,
      primaryColor: Color(0xFFFF4DC4),
      secondaryColor: Color(0xFF00F0FF),
      textColor: Colors.white,
    ),
    FrameTemplate(
      id: 'y2k_sunset',
      name: 'DIGI SUNSET',
      tag: 'Y2K GRADIENT',
      patternType: FramePatternType.y2kGradient,
      primaryColor: Color(0xFFFF7A00),
      secondaryColor: Color(0xFF9B5DE5),
      textColor: Colors.white,
    ),
    FrameTemplate(
      id: 'checker_lime',
      name: 'ACID CHECKER',
      tag: 'CHECKERBOARD',
      patternType: FramePatternType.checkerboard,
      primaryColor: Color(0xFFC8FF00),
      secondaryColor: Color(0xFF1A1033),
      textColor: Colors.white,
    ),
    FrameTemplate(
      id: 'checker_pink',
      name: 'SKATER PINK',
      tag: 'CHECKERBOARD',
      patternType: FramePatternType.checkerboard,
      primaryColor: Color(0xFFFF4DC4),
      secondaryColor: Color(0xFFFFFFFF),
      textColor: Color(0xFF120B24),
    ),
    FrameTemplate(
      id: 'mag_pop2000',
      name: 'TEEN POP 2003',
      tag: 'RETRO ZINE',
      patternType: FramePatternType.retroMagazine,
      primaryColor: Color(0xFFFFE600),
      secondaryColor: Color(0xFFFF2E93),
      textColor: Color(0xFF120B24),
      magazineHeadline: 'Y2K POP★STAR',
      magazineSubline: 'ISSUE #08 • EXCLUSIVE DIGICAM',
    ),
    FrameTemplate(
      id: 'mag_chrome',
      name: 'CHROME CLUB',
      tag: 'RETRO ZINE',
      patternType: FramePatternType.retroMagazine,
      primaryColor: Color(0xFFD8DCE6),
      secondaryColor: Color(0xFF00F0FF),
      textColor: Color(0xFF120B24),
      magazineHeadline: 'CYBER☆BOOTH',
      magazineSubline: 'VOL.2000 • HI-RES CCD',
    ),
  ];

  static const List<Color> quickFrameColors = [
    Color(0xFFFFB6E6),
    Color(0xFFA8F9FF),
    Color(0xFFD5B8FF),
    Color(0xFFC8FF00),
    Color(0xFFFFC8A2),
    Color(0xFF1A1033),
    Color(0xFFFFFFFF),
    Y2KColors.neonPink,
    Y2KColors.cyberCyan,
  ];
}
