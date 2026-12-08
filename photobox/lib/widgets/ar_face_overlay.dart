import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../core/theme/y2k_theme.dart';
import '../models/ar_prop.dart';

/// Overlay AR Face Tracking yang menempelkan aksesoris digital Y2K
/// mengikuti koordinat mata, hidung, dahi, dan kemiringan wajah dari ML Kit.
class ArFaceOverlay extends StatelessWidget {
  const ArFaceOverlay({
    super.key,
    required this.faces,
    required this.imageSize,
    required this.propType,
    required this.isFrontCamera,
  });

  final List<Face> faces;
  final Size imageSize;
  final ArPropType propType;
  final bool isFrontCamera;

  @override
  Widget build(BuildContext context) {
    if (propType == ArPropType.none ||
        faces.isEmpty ||
        imageSize == Size.zero) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: CustomPaint(
        painter: _ArFacePainter(
          faces: faces,
          imageSize: imageSize,
          propType: propType,
          isFrontCamera: isFrontCamera,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _ArFacePainter extends CustomPainter {
  const _ArFacePainter({
    required this.faces,
    required this.imageSize,
    required this.propType,
    required this.isFrontCamera,
  });

  final List<Face> faces;
  final Size imageSize;
  final ArPropType propType;
  final bool isFrontCamera;

  Offset _mapPoint(math.Point<int> pt, Size canvasSize) {
    final scaleX = canvasSize.width / imageSize.width;
    final scaleY = canvasSize.height / imageSize.height;
    final scale = math.max(scaleX, scaleY);

    final scaledW = imageSize.width * scale;
    final scaledH = imageSize.height * scale;
    final offsetX = (canvasSize.width - scaledW) / 2;
    final offsetY = (canvasSize.height - scaledH) / 2;

    double x = pt.x * scale + offsetX;
    final double y = pt.y * scale + offsetY;
    if (isFrontCamera) {
      x = canvasSize.width - x;
    }
    return Offset(x, y);
  }

  Rect _mapRect(Rect rect, Size canvasSize) {
    final topLeft = _mapPoint(
      math.Point<int>(rect.left.toInt(), rect.top.toInt()),
      canvasSize,
    );
    final bottomRight = _mapPoint(
      math.Point<int>(rect.right.toInt(), rect.bottom.toInt()),
      canvasSize,
    );
    return Rect.fromLTRB(
      math.min(topLeft.dx, bottomRight.dx),
      math.min(topLeft.dy, bottomRight.dy),
      math.max(topLeft.dx, bottomRight.dx),
      math.max(topLeft.dy, bottomRight.dy),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final face in faces) {
      final box = _mapRect(face.boundingBox, size);
      final leftEyeLm = face.landmarks[FaceLandmarkType.leftEye];
      final rightEyeLm = face.landmarks[FaceLandmarkType.rightEye];
      final noseLm = face.landmarks[FaceLandmarkType.noseBase];

      final eyeA = leftEyeLm != null
          ? _mapPoint(leftEyeLm.position, size)
          : Offset(box.left + box.width * 0.32, box.top + box.height * 0.38);
      final eyeB = rightEyeLm != null
          ? _mapPoint(rightEyeLm.position, size)
          : Offset(box.left + box.width * 0.68, box.top + box.height * 0.38);

      final eyeCenter = Offset(
        (eyeA.dx + eyeB.dx) / 2,
        (eyeA.dy + eyeB.dy) / 2,
      );
      final eyeDistance = (eyeB - eyeA).distance.clamp(40.0, size.width * 0.7);
      final angleRad = (face.headEulerAngleZ ?? 0) *
          (isFrontCamera ? 1 : -1) *
          math.pi /
          180.0;

      switch (propType) {
        case ArPropType.pixelGlasses:
          _drawPixelGlasses(canvas, eyeCenter, eyeDistance, angleRad);
          break;
        case ArPropType.starHeadband:
          final forehead = Offset(
            eyeCenter.dx,
            box.top - box.height * 0.06,
          );
          _drawStarHeadband(canvas, forehead, box.width, angleRad);
          break;
        case ArPropType.sparkleAura:
          final nose = noseLm != null
              ? _mapPoint(noseLm.position, size)
              : Offset(box.center.dx, box.center.y);
          _drawSparkleAura(canvas, box, nose);
          break;
        case ArPropType.none:
          break;
      }
    }
  }

  void _drawPixelGlasses(
    Canvas canvas,
    Offset center,
    double eyeDist,
    double angle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final lensW = eyeDist * 0.78;
    final lensH = eyeDist * 0.42;
    final bridge = eyeDist * 0.16;

    final framePaint = Paint()..color = const Color(0xFF120B24);
    final lensPaint = Paint()
      ..color = Y2KColors.cyberCyan.withOpacity(0.72);
    final shinePaint = Paint()..color = Colors.white.withOpacity(0.85);

    // Lensa kiri & kanan bergaya piksel kotak Y2K
    final leftOuter = Rect.fromLTWH(-bridge / 2 - lensW, -lensH / 2, lensW, lensH);
    final rightOuter = Rect.fromLTWH(bridge / 2, -lensH / 2, lensW, lensH);

    canvas.drawRect(leftOuter, framePaint);
    canvas.drawRect(rightOuter, framePaint);
    canvas.drawRect(leftOuter.deflate(4), lensPaint);
    canvas.drawRect(rightOuter.deflate(4), lensPaint);

    // Jembatan hidung & gagang piksel
    canvas.drawRect(
      Rect.fromLTWH(-bridge / 2, -lensH * 0.28, bridge, 6),
      framePaint,
    );

    // Kilau piksel putih diagonal
    canvas.drawRect(
      Rect.fromLTWH(leftOuter.left + 7, leftOuter.top + 7, 8, 4),
      shinePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(rightOuter.left + 7, rightOuter.top + 7, 8, 4),
      shinePaint,
    );

    canvas.restore();
  }

  void _drawStarHeadband(
    Canvas canvas,
    Offset forehead,
    double faceWidth,
    double angle,
  ) {
    canvas.save();
    canvas.translate(forehead.dx, forehead.dy);
    canvas.rotate(angle);

    final arcPaint = Paint()
      ..color = Y2KColors.neonPink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCenter(
      center: Offset(0, faceWidth * 0.22),
      width: faceWidth * 0.92,
      height: faceWidth * 0.56,
    );
    canvas.drawArc(arcRect, math.pi * 1.12, math.pi * 0.76, false, arcPaint);

    // Telinga / Bintang di kiri dan kanan bando
    _drawStar(
      canvas,
      Offset(-faceWidth * 0.28, -faceWidth * 0.14),
      faceWidth * 0.14,
      Y2KColors.acidLime,
    );
    _drawStar(
      canvas,
      Offset(faceWidth * 0.28, -faceWidth * 0.14),
      faceWidth * 0.14,
      Y2KColors.cyberCyan,
    );
    _drawStar(
      canvas,
      Offset(0, -faceWidth * 0.18),
      faceWidth * 0.17,
      Y2KColors.neonPink,
    );

    canvas.restore();
  }

  void _drawSparkleAura(Canvas canvas, Rect box, Offset nose) {
    final offsets = [
      Offset(box.left - 10, box.top + 12),
      Offset(box.right + 12, box.top + 18),
      Offset(box.left - 14, box.center.dy),
      Offset(box.right + 14, box.center.dy - 8),
      Offset(nose.dx - box.width * 0.25, nose.dy + 4),
      Offset(nose.dx + box.width * 0.25, nose.dy + 4),
    ];

    final colors = [
      Y2KColors.acidLime,
      Y2KColors.cyberCyan,
      Y2KColors.neonPink,
      Colors.white,
      Y2KColors.pastelLavender,
      Y2KColors.acidLime,
    ];

    for (int i = 0; i < offsets.length; i++) {
      _drawFourPointSparkle(canvas, offsets[i], 12 + (i % 3) * 4, colors[i]);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    const spikes = 5;
    final inner = radius * 0.45;
    for (int i = 0; i < spikes * 2; i++) {
      final r = i.isEven ? radius : inner;
      final a = (i * math.pi / spikes) - math.pi / 2;
      final pt = Offset(
        center.dx + r * math.cos(a),
        center.dy + r * math.sin(a),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawFourPointSparkle(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ArFacePainter oldDelegate) {
    return oldDelegate.faces != faces ||
        oldDelegate.propType != propType ||
        oldDelegate.imageSize != imageSize;
  }
}
