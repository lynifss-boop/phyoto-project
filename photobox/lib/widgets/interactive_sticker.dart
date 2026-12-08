import 'package:flutter/material.dart';
import '../core/theme/y2k_theme.dart';
import '../models/sticker_item.dart';

/// Visual stiker Y2K menggunakan ikon vektor & CustomPainter bawaan Flutter.
class StickerGraphic extends StatelessWidget {
  const StickerGraphic({super.key, required this.item});

  final StickerItem item;

  @override
  Widget build(BuildContext context) {
    switch (item.kind) {
      case StickerKind.star:
        return Icon(Icons.star_rounded, color: item.color, size: 46);
      case StickerKind.pixelHeart:
        return CustomPaint(
          size: const Size(40, 36),
          painter: _PixelHeartPainter(color: item.color),
        );
      case StickerKind.butterfly:
        return Icon(Icons.flutter_dash_rounded, color: item.color, size: 42);
      case StickerKind.retroSmile:
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: item.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2.5),
          ),
          child: const Icon(
            Icons.sentiment_very_satisfied_rounded,
            color: Colors.black,
            size: 32,
          ),
        );
      case StickerKind.sparkle:
        return Icon(Icons.auto_awesome, color: item.color, size: 44);
      case StickerKind.customText:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: item.color, width: 2),
          ),
          child: Text(
            item.text?.isNotEmpty == true ? item.text! : 'Y2K★',
            style: Y2KTheme.pixelTitle(size: 11, color: item.color),
          ),
        );
    }
  }
}

class _PixelHeartPainter extends CustomPainter {
  const _PixelHeartPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = [
      '01100110',
      '11111111',
      '11111111',
      '01111110',
      '00111100',
      '00011000',
    ];
    final cellW = size.width / 8;
    final cellH = size.height / 6;
    final fill = Paint()..color = color;
    final border = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (int r = 0; r < grid.length; r++) {
      for (int c = 0; c < grid[r].length; c++) {
        if (grid[r][c] == '1') {
          final rect = Rect.fromLTWH(c * cellW, r * cellH, cellW, cellH);
          canvas.drawRect(rect, fill);
          canvas.drawRect(rect, border);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelHeartPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Stiker interaktif di atas kanvas editor yang mendukung gesture:
/// drag (geser), pinch-to-zoom (skala), dan rotate (putar).
class InteractiveSticker extends StatefulWidget {
  const InteractiveSticker({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onSelect,
    required this.onChanged,
    required this.onDelete,
  });

  final StickerItem item;
  final bool isSelected;
  final VoidCallback onSelect;
  final ValueChanged<StickerItem> onChanged;
  final VoidCallback onDelete;

  @override
  State<InteractiveSticker> createState() => _InteractiveStickerState();
}

class _InteractiveStickerState extends State<InteractiveSticker> {
  late Offset _startFocal;
  late Offset _startPosition;
  late double _startScale;
  late double _startRotation;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.item.position.dx,
      top: widget.item.position.dy,
      child: GestureDetector(
        onTap: widget.onSelect,
        onScaleStart: (details) {
          widget.onSelect();
          _startFocal = details.focalPoint;
          _startPosition = widget.item.position;
          _startScale = widget.item.scale;
          _startRotation = widget.item.rotation;
        },
        onScaleUpdate: (details) {
          final delta = details.focalPoint - _startFocal;
          widget.onChanged(
            widget.item.copyWith(
              position: _startPosition + delta,
              scale: (_startScale * details.scale).clamp(0.5, 3.2),
              rotation: _startRotation + details.rotation,
            ),
          );
        },
        child: Transform.rotate(
          angle: widget.item.rotation,
          child: Transform.scale(
            scale: widget.item.scale,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: widget.isSelected
                      ? BoxDecoration(
                          border: Border.all(
                            color: Y2KColors.cyberCyan,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        )
                      : null,
                  child: StickerGraphic(item: widget.item),
                ),
                if (widget.isSelected)
                  Positioned(
                    top: -10,
                    right: -10,
                    child: GestureDetector(
                      onTap: widget.onDelete,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
