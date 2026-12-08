import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// Mengonversi frame [CameraImage] menjadi [InputImage] untuk Google ML Kit Face Detection.
class CameraImageConverter {
  CameraImageConverter._();

  static InputImage? convert({
    required CameraImage image,
    required CameraDescription camera,
  }) {
    final sensorOrientation = camera.sensorOrientation;
    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);

    if (Platform.isAndroid) {
      final bytes = _extractAndroidBytes(image);
      if (bytes == null) return null;

      return InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: format == InputImageFormat.nv21
              ? InputImageFormat.nv21
              : InputImageFormat.nv21,
          bytesPerRow: image.planes.first.bytesPerRow,
        ),
      );
    }

    if (Platform.isIOS) {
      if (format != InputImageFormat.bgra8888 || image.planes.isEmpty) {
        return null;
      }
      return InputImage.fromBytes(
        bytes: image.planes.first.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.bgra8888,
          bytesPerRow: image.planes.first.bytesPerRow,
        ),
      );
    }

    return null;
  }

  static Uint8List? _extractAndroidBytes(CameraImage image) {
    if (image.planes.isEmpty) return null;
    if (image.planes.length == 1) {
      return image.planes.first.bytes;
    }
    // Konversi YUV_420_888 (3 planes) ke NV21 jika perangkat tidak mengembalikan NV21 tunggal
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final ySize = width * height;
    final uvSize = ySize ~/ 2;
    final nv21 = Uint8List(ySize + uvSize);

    int destIndex = 0;
    for (int row = 0; row < height; row++) {
      final rowStart = row * yPlane.bytesPerRow;
      nv21.setRange(destIndex, destIndex + width, yPlane.bytes, rowStart);
      destIndex += width;
    }

    final uvHeight = height ~/ 2;
    final uvWidth = width ~/ 2;
    final uPixelStride = uPlane.bytesPerPixel ?? 1;
    final vPixelStride = vPlane.bytesPerPixel ?? 1;

    for (int row = 0; row < uvHeight; row++) {
      for (int col = 0; col < uvWidth; col++) {
        final vIndex = row * vPlane.bytesPerRow + col * vPixelStride;
        final uIndex = row * uPlane.bytesPerRow + col * uPixelStride;
        if (vIndex < vPlane.bytes.length && uIndex < uPlane.bytes.length) {
          nv21[destIndex++] = vPlane.bytes[vIndex];
          nv21[destIndex++] = uPlane.bytes[uIndex];
        }
      }
    }
    return nv21;
  }
}
