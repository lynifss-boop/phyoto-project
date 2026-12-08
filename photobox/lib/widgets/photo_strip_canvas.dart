import 'dart:io';
import 'package:flutter/material.dart';
import '../core/theme/y2k_theme.dart';
import '../models/booth_session.dart';
import '../models/frame_template.dart';
import '../models/sticker_item.dart';
import 'interactive_sticker.dart';
import 'y2k_chrome_widgets.dart';

/// Kanvas Photo Strip lengkap: frame Y2K, grid foto berfilter, film grain,
/// timestamp digicam klasik, serta lapisan stiker/teks.
class PhotoStripCanvas extends StatelessWidget {
  const PhotoStripCanvas({
    super.key,
    required this.session,
    this.editable = false,
    this.selectedStickerId,
    this.onSlotTap,
    this.onSelectSticker,
    this.onUpdateSticker,
    this.onDeleteSticker,
  });

  final BoothSession session;
  final bool editable;
  final String? selectedStickerId;
  final ValueChanged<int>? onSlotTap;
  final ValueChanged<String?>? onSelectSticker;
  final ValueChanged<StickerItem>? onUpdateSticker;
  final ValueChanged<String>? onDeleteSticker;

  String _formatDigicamDate() {
    final now = DateTime.now();
    final yy = (now.year % 100).toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    return "'$yy $mm $dd";
  }

  @override
  Widget build(BuildContext context) {
    final template = session.frameTemplate;
    final overrideColor = session.customFrameColor;
    final dateText = _formatDigicamDate();

    return GestureDetector(
      onTap: editable ? () => onSelectSticker?.call(null) : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.55),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              // Latar belakang pola frame Y2K
              Positioned.fill(
                child: _FrameBackground(
                  template: template,
                  overrideColor: overrideColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (template.patternType ==
                        FramePatternType.retroMagazine) ...[
                      _MagazineHeader(template: template),
                      const SizedBox(height: 10),
                    ],
                    _buildPhotoGrid(dateText),
                    const SizedBox(height: 12),
                    _StripFooter(
                      template: template,
                      overrideColor: overrideColor,
                      dateText: dateText,
                    ),
                  ],
                ),
              ),
              // Lapisan stiker & teks kustom
              for (final sticker in session.stickers)
                if (editable)
                  InteractiveSticker(
                    item: sticker,
                    isSelected: sticker.id == selectedStickerId,
                    onSelect: () => onSelectSticker?.call(sticker.id),
                    onChanged: (updated) => onUpdateSticker?.call(updated),
                    onDelete: () => onDeleteSticker?.call(sticker.id),
                  )
                else
                  Positioned(
                    left: sticker.position.dx,
                    top: sticker.position.dy,
                    child: Transform.rotate(
                      angle: sticker.rotation,
                      child: Transform.scale(
                        scale: sticker.scale,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: StickerGraphic(item: sticker),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoGrid(String dateText) {
    final cols = session.layout.columns;
    final rows = session.layout.rows;
    final total = session.layout.slotCount;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < rows; r++) ...[
          Row(
            children: [
              for (int c = 0; c < cols; c++) ...[
                Expanded(
                  child: _buildSlotTile(
                    index: r * cols + c,
                    isLastSlot: (r * cols + c) == total - 1,
                    dateText: dateText,
                  ),
                ),
                if (c < cols - 1) const SizedBox(width: 8),
              ],
            ],
          ),
          if (r < rows - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildSlotTile({
    required int index,
    required bool isLastSlot,
    required String dateText,
  }) {
    final slot = index < session.capturedSlots.length
        ? session.capturedSlots[index]
        : null;

    return GestureDetector(
      onTap: editable && onSlotTap != null ? () => onSlotTap!(index) : null,
      child: AspectRatio(
        aspectRatio: session.layout.columns == 1 ? 1.32 : 0.92,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white.withOpacity(0.85), width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (slot != null && File(slot.imagePath).existsSync())
                  ColorFiltered(
                    colorFilter: session.filterPreset.colorFilter,
                    child: Image.file(
                      File(slot.imagePath),
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    color: Y2KColors.bgSurface,
                    child: Center(
                      child: Text(
                        'POSE ${index + 1}',
                        style: Y2KTheme.lcdMono(
                          size: 16,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  ),
                if (session.filmGrainEnabled && slot != null)
                  const FilmGrainOverlay(intensity: 0.13),
                if (session.showTimestamp && isLastSlot && slot != null)
                  Positioned(
                    right: 6,
                    bottom: 4,
                    child: Text(
                      dateText,
                      style: Y2KTheme.lcdMono(
                        size: 15,
                        color: Y2KColors.digicamOrange,
                      ).copyWith(
                        shadows: const [
                          Shadow(
                            color: Colors.black87,
                            blurRadius: 4,
                            offset: Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (editable)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.refresh,
                            size: 11,
                            color: Y2KColors.cyberCyan,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '#${index + 1}',
                            style: Y2KTheme.lcdMono(
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ],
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

class _FrameBackground extends StatelessWidget {
  const _FrameBackground({
    required this.template,
    required this.overrideColor,
  });

  final FrameTemplate template;
  final Color? overrideColor;

  @override
  Widget build(BuildContext context) {
    if (overrideColor != null) {
      return ColoredBox(color: overrideColor!);
    }

    switch (template.patternType) {
      case FramePatternType.solidPastel:
        return ColoredBox(color: template.primaryColor);
      case FramePatternType.y2kGradient:
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [template.primaryColor, template.secondaryColor],
            ),
          ),
        );
      case FramePatternType.checkerboard:
        return CustomPaint(
          painter: _CheckerboardPainter(
            colorA: template.primaryColor,
            colorB: template.secondaryColor,
          ),
        );
      case FramePatternType.retroMagazine:
        return Container(
          decoration: BoxDecoration(
            color: template.primaryColor,
            border: Border.all(color: template.secondaryColor, width: 5),
          ),
        );
    }
  }
}

class _CheckerboardPainter extends CustomPainter {
  const _CheckerboardPainter({required this.colorA, required this.colorB});

  final Color colorA;
  final Color colorB;

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 18.0;
    final paintA = Paint()..color = colorA;
    final paintB = Paint()..color = colorB;

    final cols = (size.width / cell).ceil();
    final rows = (size.height / cell).ceil();

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        canvas.drawRect(
          Rect.fromLTWH(c * cell, r * cell, cell, cell),
          (r + c).isEven ? paintA : paintB,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerboardPainter oldDelegate) =>
      oldDelegate.colorA != colorA || oldDelegate.colorB != colorB;
}

class _MagazineHeader extends StatelessWidget {
  const _MagazineHeader({required this.template});

  final FrameTemplate template;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: template.secondaryColor,
      child: Column(
        children: [
          Text(
            template.magazineHeadline ?? 'Y2K POP★STAR',
            textAlign: TextAlign.center,
            style: Y2KTheme.pixelTitle(size: 12, color: Colors.white),
          ),
          const SizedBox(height: 3),
          Text(
            template.magazineSubline ?? '2000s DIGICAM EDITION',
            textAlign: TextAlign.center,
            style: Y2KTheme.lcdMono(size: 13, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _StripFooter extends StatelessWidget {
  const _StripFooter({
    required this.template,
    required this.overrideColor,
    required this.dateText,
  });

  final FrameTemplate template;
  final Color? overrideColor;
  final String dateText;

  @override
  Widget build(BuildContext context) {
    final textColor = overrideColor != null
        ? (overrideColor!.computeLuminance() > 0.5
            ? Colors.black87
            : Colors.white)
        : (template.patternType == FramePatternType.checkerboard
            ? Colors.white
            : template.textColor);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: template.patternType == FramePatternType.checkerboard &&
              overrideColor == null
          ? BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '★ Y2K PHOTOBOX',
            style: Y2KTheme.pixelTitle(size: 8, color: textColor),
          ),
          Text(
            dateText,
            style: Y2KTheme.lcdMono(size: 15, color: textColor),
          ),
        ],
      ),
    );
  }
}
