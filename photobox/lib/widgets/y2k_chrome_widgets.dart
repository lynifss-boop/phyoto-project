import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/y2k_theme.dart';

/// Kontainer bergaya Chrome/Silver bevel khas software & gadget era Y2K.
class Y2KChromeBox extends StatelessWidget {
  const Y2KChromeBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.backgroundColor = Y2KColors.bgPanel,
    this.borderRadius = 10,
    this.borderWidth = 2.5,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final double borderRadius;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: Y2KColors.chromeGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Y2KColors.neonPink.withOpacity(0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(borderWidth),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius - 2),
          border: Border.all(color: Colors.black54, width: 1),
        ),
        child: child,
      ),
    );
  }
}

/// Tombol taktil retro Y2K dengan efek bevel 3D.
class Y2KPixelButton extends StatelessWidget {
  const Y2KPixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = Y2KColors.neonPink,
    this.textColor = Colors.white,
    this.expanded = false,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final bool expanded;
  final double height;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: disabled ? Colors.grey.shade700 : color,
            borderRadius: BorderRadius.circular(8),
            border: const Border(
              top: BorderSide(color: Colors.white70, width: 2.5),
              left: BorderSide(color: Colors.white70, width: 2.5),
              right: BorderSide(color: Colors.black54, width: 3),
              bottom: BorderSide(color: Colors.black54, width: 3),
            ),
            boxShadow: disabled
                ? null
                : [
                    BoxShadow(
                      color: color.withOpacity(0.45),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: textColor, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Y2KTheme.pixelTitle(size: 11, color: textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Efek CRT Scanline halus di atas layar atau preview kamera.
class CrtScanlineOverlay extends StatelessWidget {
  const CrtScanlineOverlay({super.key, this.opacity = 0.08});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _ScanlinePainter(opacity: opacity),
        size: Size.infinite,
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(opacity)
      ..strokeWidth = 1.0;

    for (double y = 0; y < size.height; y += 3.5) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// Efek Film Grain retro untuk foto maupun live preview.
class FilmGrainOverlay extends StatelessWidget {
  const FilmGrainOverlay({super.key, this.intensity = 0.14});

  final double intensity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _FilmGrainPainter(intensity: intensity),
        size: Size.infinite,
      ),
    );
  }
}

class _FilmGrainPainter extends CustomPainter {
  const _FilmGrainPainter({required this.intensity});

  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(2003);
    final lightPaint = Paint()..color = Colors.white.withOpacity(intensity);
    final darkPaint = Paint()..color = Colors.black.withOpacity(intensity);

    final count = ((size.width * size.height) / 140).clamp(180, 1400).toInt();
    for (int i = 0; i < count; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final radius = rng.nextDouble() * 1.1 + 0.4;
      canvas.drawCircle(
        Offset(dx, dy),
        radius,
        i.isEven ? lightPaint : darkPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FilmGrainPainter oldDelegate) =>
      oldDelegate.intensity != intensity;
}

/// Indikator HUD ala kamera digital tahun 2000-an (REC, ISO, Baterai, Tanggal).
class DigicamHudOverlay extends StatelessWidget {
  const DigicamHudOverlay({
    super.key,
    required this.filterLabel,
    required this.arActive,
    required this.boomerangActive,
  });

  final String filterLabel;
  final bool arActive;
  final bool boomerangActive;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final yy = (now.year % 100).toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');

    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  color: Colors.black54,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.fiber_manual_record,
                          color: Colors.redAccent, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        boomerangActive ? 'LIVE/GIF' : 'STILL',
                        style: Y2KTheme.lcdMono(
                          size: 16,
                          color: Y2KColors.acidLime,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  color: Colors.black54,
                  child: Text(
                    'CCD $filterLabel${arActive ? ' • AR ON' : ''}',
                    style: Y2KTheme.lcdMono(
                      size: 16,
                      color: Y2KColors.cyberCyan,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ISO 400  F2.8  1/60',
                  style: Y2KTheme.lcdMono(size: 15, color: Colors.white70),
                ),
                Text(
                  "'$yy $mm $dd",
                  style: Y2KTheme.lcdMono(
                    size: 18,
                    color: Y2KColors.digicamOrange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
