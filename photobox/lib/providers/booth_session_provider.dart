import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/y2k_constants.dart';
import '../models/ar_prop.dart';
import '../models/booth_layout.dart';
import '../models/booth_session.dart';
import '../models/color_filter_preset.dart';
import '../models/frame_template.dart';
import '../models/sticker_item.dart';

class BoothSessionNotifier extends StateNotifier<BoothSession> {
  BoothSessionNotifier()
      : super(
          BoothSession(
            layout: BoothLayout.strip1x4,
            frameTemplate: Y2KConstants.frameTemplates.first,
            capturedSlots: List<CapturedSlot?>.filled(
              BoothLayout.strip1x4.slotCount,
              null,
            ),
          ),
        );

  void selectLayout(BoothLayout layout) {
    state = state.copyWith(
      layout: layout,
      capturedSlots: List<CapturedSlot?>.filled(layout.slotCount, null),
      stickers: const [],
      clearExports: true,
    );
  }

  void selectFrameTemplate(FrameTemplate template) {
    state = state.copyWith(
      frameTemplate: template,
      clearCustomFrameColor: true,
      clearExports: true,
    );
  }

  void setCustomFrameColor(Color color) {
    state = state.copyWith(customFrameColor: color, clearExports: true);
  }

  void resetCustomFrameColor() {
    state = state.copyWith(clearCustomFrameColor: true, clearExports: true);
  }

  void selectFilter(ColorFilterPreset filter) {
    state = state.copyWith(filterPreset: filter, clearExports: true);
  }

  void toggleFilmGrain() {
    state = state.copyWith(
      filmGrainEnabled: !state.filmGrainEnabled,
      clearExports: true,
    );
  }

  void toggleAr() {
    state = state.copyWith(arEnabled: !state.arEnabled);
  }

  void selectArProp(ArPropType prop) {
    state = state.copyWith(
      arProp: prop,
      arEnabled: prop != ArPropType.none,
    );
  }

  void toggleBoomerangMode() {
    state = state.copyWith(
      boomerangMode: !state.boomerangMode,
      clearExports: true,
    );
  }

  void toggleTimestamp() {
    state = state.copyWith(
      showTimestamp: !state.showTimestamp,
      clearExports: true,
    );
  }

  void resetCapturedSlots() {
    state = state.copyWith(
      capturedSlots: List<CapturedSlot?>.filled(state.layout.slotCount, null),
      clearExports: true,
    );
  }

  void setSlotPhoto(int index, CapturedSlot slot) {
    if (index < 0 || index >= state.layout.slotCount) return;
    final updated = List<CapturedSlot?>.from(state.capturedSlots);
    updated[index] = slot;
    state = state.copyWith(capturedSlots: updated, clearExports: true);
  }

  void addSticker(StickerKind kind, {String? text, Color? color}) {
    final newSticker = StickerItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: kind,
      position: const Offset(110, 140),
      scale: 1.0,
      rotation: 0.0,
      text: text,
      color: color ?? const Color(0xFFFF4DC4),
    );
    state = state.copyWith(
      stickers: [...state.stickers, newSticker],
      clearExports: true,
    );
  }

  void updateSticker(StickerItem updated) {
    state = state.copyWith(
      stickers: [
        for (final s in state.stickers)
          if (s.id == updated.id) updated else s,
      ],
      clearExports: true,
    );
  }

  void removeSticker(String id) {
    state = state.copyWith(
      stickers: state.stickers.where((s) => s.id != id).toList(),
      clearExports: true,
    );
  }

  void setExportedPaths({String? pngPath, String? gifPath}) {
    state = state.copyWith(
      exportedPngPath: pngPath ?? state.exportedPngPath,
      exportedGifPath: gifPath ?? state.exportedGifPath,
    );
  }
}

final boothSessionProvider =
    StateNotifierProvider<BoothSessionNotifier, BoothSession>(
  (ref) => BoothSessionNotifier(),
);
