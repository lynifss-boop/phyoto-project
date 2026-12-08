import 'package:flutter/material.dart';

/// Preset filter warna kamera Digicam & Retro Y2K berbasis ColorFilter.matrix.
enum ColorFilterPreset {
  normal(
    id: 'normal',
    label: 'NORMAL',
    badgeColor: Color(0xFFE0E6F0),
    matrix: <double>[
      1, 0, 0, 0, 0,
      0, 1, 0, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ),
  digicam2003(
    id: 'digicam_2003',
    label: 'DIGICAM 03',
    badgeColor: Color(0xFFFF7A00),
    // Kontras tinggi, highlight hangat sedikit kehijauan/amber khas CCD 2003
    matrix: <double>[
      1.24, 0.06, -0.04, 0, 10,
      0.02, 1.18, 0.02, 0, 6,
      -0.06, 0.04, 1.06, 0, -8,
      0, 0, 0, 1, 0,
    ],
  ),
  warmVintage(
    id: 'warm_vintage',
    label: 'WARM VINTAGE',
    badgeColor: Color(0xFFFFB703),
    matrix: <double>[
      1.16, 0.14, 0.04, 0, 12,
      0.06, 1.04, 0.02, 0, 4,
      -0.04, 0.02, 0.84, 0, -6,
      0, 0, 0, 1, 0,
    ],
  ),
  softPastel(
    id: 'soft_pastel',
    label: 'SOFT PASTEL',
    badgeColor: Color(0xFFFF85E2),
    matrix: <double>[
      0.96, 0.08, 0.10, 0, 20,
      0.06, 0.96, 0.10, 0, 18,
      0.08, 0.10, 1.02, 0, 24,
      0, 0, 0, 1, 0,
    ],
  ),
  highContrastBw(
    id: 'hc_bw',
    label: 'HC B&W',
    badgeColor: Color(0xFF9EA6B8),
    matrix: <double>[
      0.48, 0.88, 0.16, 0, -36,
      0.48, 0.88, 0.16, 0, -36,
      0.48, 0.88, 0.16, 0, -36,
      0, 0, 0, 1, 0,
    ],
  );

  const ColorFilterPreset({
    required this.id,
    required this.label,
    required this.badgeColor,
    required this.matrix,
  });

  final String id;
  final String label;
  final Color badgeColor;
  final List<double> matrix;

  ColorFilter get colorFilter => ColorFilter.matrix(matrix);
}
