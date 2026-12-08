import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../models/booth_session.dart';

/// Utilitas untuk merender Photo Strip menjadi PNG resolusi tinggi & Boomerang GIF,
/// serta menyimpannya ke galeri perangkat via `gal` dan direktori lokal.
class StripExporter {
  StripExporter._();

  static Future<Directory> _ensureLocalDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/y2k_strips');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Render widget dalam [RepaintBoundary] menjadi PNG (pixelRatio 3.0)
  /// lalu simpan ke lokal & galeri perangkat.
  static Future<String> renderAndSavePng({
    required GlobalKey boundaryKey,
    bool saveToDeviceGallery = true,
  }) async {
    final boundary = boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('RepaintBoundary tidak ditemukan untuk render PNG.');
    }

    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Gagal mengonversi hasil render ke byte PNG.');
    }

    final Uint8List pngBytes = byteData.buffer.asUint8List();
    final dir = await _ensureLocalDir();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'y2k_strip_$timestamp.png';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(pngBytes, flush: true);

    if (saveToDeviceGallery) {
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }
      await Gal.putImageBytes(
        pngBytes,
        album: 'Y2K Photobox',
        name: fileName,
      );
    }

    return file.path;
  }

  /// Membuat animasi GIF Boomerang dari frame burst yang terekam pada setiap slot.
  static Future<String?> exportBoomerangGif({
    required BoothSession session,
    bool saveToDeviceGallery = true,
  }) async {
    final validSlots = session.capturedSlots.whereType<CapturedSlot>().toList();
    if (validSlots.isEmpty) return null;

    // Tentukan jumlah frame burst maksimum (minimal 3 frame agar animasi halus)
    int maxBurst = 1;
    for (final slot in validSlots) {
      if (slot.burstPaths.length > maxBurst) {
        maxBurst = slot.burstPaths.length;
      }
    }

    final cols = session.layout.columns;
    final rows = session.layout.rows;
    const cellW = 220;
    const cellH = 260;
    const pad = 16;
    const gap = 10;

    final canvasW = pad * 2 + cols * cellW + (cols - 1) * gap;
    final canvasH = pad * 2 + rows * cellH + (rows - 1) * gap + 36;

    // Bangun urutan indeks forward -> backward untuk efek Boomerang
    final frameIndices = <int>[
      for (int i = 0; i < maxBurst; i++) i,
      if (maxBurst > 2)
        for (int i = maxBurst - 2; i >= 1; i--) i,
    ];

    final encoder = img.GifEncoder(repeat: 0, samplingFactor: 15);
    final frameBg = img.ColorRgb8(
      session.frameTemplate.primaryColor.red,
      session.frameTemplate.primaryColor.green,
      session.frameTemplate.primaryColor.blue,
    );

    for (final frameIdx in frameIndices) {
      final composite = img.Image(width: canvasW, height: canvasH);
      img.fill(composite, color: frameBg);

      for (int sIdx = 0; sIdx < validSlots.length; sIdx++) {
        final slot = validSlots[sIdx];
        final path = slot.burstPaths.isNotEmpty
            ? slot.burstPaths[frameIdx % slot.burstPaths.length]
            : slot.imagePath;
        final file = File(path);
        if (!await file.exists()) continue;

        final decoded = img.decodeImage(await file.readAsBytes());
        if (decoded == null) continue;

        final resized = img.copyResizeCropSquare(decoded, size: cellW);
        final cropped = img.copyResize(resized, width: cellW, height: cellH);

        final col = sIdx % cols;
        final row = sIdx ~/ cols;
        final dx = pad + col * (cellW + gap);
        final dy = pad + row * (cellH + gap);

        img.compositeImage(composite, cropped, dstX: dx, dstY: dy);
      }

      encoder.addFrame(composite, duration: 15);
    }

    final gifBytes = encoder.finish();
    if (gifBytes == null) return null;

    final dir = await _ensureLocalDir();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final gifFile = File('${dir.path}/y2k_boomerang_$timestamp.gif');
    await gifFile.writeAsBytes(gifBytes, flush: true);

    if (saveToDeviceGallery) {
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }
      await Gal.putImage(gifFile.path, album: 'Y2K Photobox');
    }

    return gifFile.path;
  }
}
