import 'package:flutter/material.dart';

enum FramePatternType {
  solidPastel,
  y2kGradient,
  checkerboard,
  retroMagazine,
}

/// Model template frame Y2K untuk membungkus photo strip.
class FrameTemplate {
  const FrameTemplate({
    required this.id,
    required this.name,
    required this.tag,
    required this.patternType,
    required this.primaryColor,
    required this.secondaryColor,
    required this.textColor,
    this.magazineHeadline,
    this.magazineSubline,
  });

  final String id;
  final String name;
  final String tag;
  final FramePatternType patternType;
  final Color primaryColor;
  final Color secondaryColor;
  final Color textColor;
  final String? magazineHeadline;
  final String? magazineSubline;
}
