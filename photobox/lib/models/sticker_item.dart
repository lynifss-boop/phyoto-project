import 'package:flutter/material.dart';

enum StickerKind {
  star,
  pixelHeart,
  butterfly,
  retroSmile,
  sparkle,
  customText,
}

/// Item stiker atau teks kustom interaktif di atas photo strip.
class StickerItem {
  const StickerItem({
    required this.id,
    required this.kind,
    required this.position,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.text,
    this.color = const Color(0xFFFF4DC4),
  });

  final String id;
  final StickerKind kind;
  final Offset position;
  final double scale;
  final double rotation;
  final String? text;
  final Color color;

  StickerItem copyWith({
    Offset? position,
    double? scale,
    double? rotation,
    String? text,
    Color? color,
  }) {
    return StickerItem(
      id: id,
      kind: kind,
      position: position ?? this.position,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      text: text ?? this.text,
      color: color ?? this.color,
    );
  }
}
