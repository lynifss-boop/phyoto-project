import 'package:flutter/material.dart';
import 'ar_prop.dart';
import 'booth_layout.dart';
import 'color_filter_preset.dart';
import 'frame_template.dart';
import 'sticker_item.dart';

/// Menyimpan satu hasil slot foto beserta frame burst untuk mode Live/Boomerang.
class CapturedSlot {
  const CapturedSlot({
    required this.slotIndex,
    required this.imagePath,
    this.burstPaths = const [],
    this.capturedAt,
  });

  final int slotIndex;
  final String imagePath;
  final List<String> burstPaths;
  final DateTime? capturedAt;
}

/// State lengkap sesi photobooth dari Step 1 hingga Step 6.
class BoothSession {
  const BoothSession({
    required this.layout,
    required this.frameTemplate,
    this.customFrameColor,
    this.filterPreset = ColorFilterPreset.digicam2003,
    this.filmGrainEnabled = true,
    this.arEnabled = true,
    this.arProp = ArPropType.pixelGlasses,
    this.boomerangMode = false,
    this.showTimestamp = true,
    this.capturedSlots = const [],
    this.stickers = const [],
    this.exportedPngPath,
    this.exportedGifPath,
  });

  final BoothLayout layout;
  final FrameTemplate frameTemplate;
  final Color? customFrameColor;
  final ColorFilterPreset filterPreset;
  final bool filmGrainEnabled;
  final bool arEnabled;
  final ArPropType arProp;
  final bool boomerangMode;
  final bool showTimestamp;
  final List<CapturedSlot?> capturedSlots;
  final List<StickerItem> stickers;
  final String? exportedPngPath;
  final String? exportedGifPath;

  bool get isAllSlotsCaptured =>
      capturedSlots.length == layout.slotCount &&
      capturedSlots.every((slot) => slot != null);

  BoothSession copyWith({
    BoothLayout? layout,
    FrameTemplate? frameTemplate,
    Color? customFrameColor,
    bool clearCustomFrameColor = false,
    ColorFilterPreset? filterPreset,
    bool? filmGrainEnabled,
    bool? arEnabled,
    ArPropType? arProp,
    bool? boomerangMode,
    bool? showTimestamp,
    List<CapturedSlot?>? capturedSlots,
    List<StickerItem>? stickers,
    String? exportedPngPath,
    String? exportedGifPath,
    bool clearExports = false,
  }) {
    return BoothSession(
      layout: layout ?? this.layout,
      frameTemplate: frameTemplate ?? this.frameTemplate,
      customFrameColor: clearCustomFrameColor
          ? null
          : (customFrameColor ?? this.customFrameColor),
      filterPreset: filterPreset ?? this.filterPreset,
      filmGrainEnabled: filmGrainEnabled ?? this.filmGrainEnabled,
      arEnabled: arEnabled ?? this.arEnabled,
      arProp: arProp ?? this.arProp,
      boomerangMode: boomerangMode ?? this.boomerangMode,
      showTimestamp: showTimestamp ?? this.showTimestamp,
      capturedSlots: capturedSlots ?? this.capturedSlots,
      stickers: stickers ?? this.stickers,
      exportedPngPath:
          clearExports ? null : (exportedPngPath ?? this.exportedPngPath),
      exportedGifPath:
          clearExports ? null : (exportedGifPath ?? this.exportedGifPath),
    );
  }
}
