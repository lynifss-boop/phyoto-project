import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/y2k_theme.dart';
import '../providers/booth_session_provider.dart';
import '../providers/gallery_provider.dart';
import '../utils/strip_exporter.dart';
import '../widgets/photo_strip_canvas.dart';
import '../widgets/print_qr_modal.dart';
import '../widgets/y2k_chrome_widgets.dart';
import 'home_frame_selection_screen.dart';

/// Step 5 — Render PNG Resolusi Tinggi (pixelRatio 3.0), Ekspor Boomerang GIF,
/// Simpan Otomatis ke Galeri (`gal`), dan Bagikan ke Medsos (`share_plus`).
class ResultShareScreen extends ConsumerStatefulWidget {
  const ResultShareScreen({super.key});

  @override
  ConsumerState<ResultShareScreen> createState() => _ResultShareScreenState();
}

class _ResultShareScreenState extends ConsumerState<ResultShareScreen> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _isRendering = true;
  bool _isExportingGif = false;
  String? _statusMessage;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoRenderAndSave());
  }

  Future<void> _autoRenderAndSave() async {
    setState(() {
      _isRendering = true;
      _errorMessage = null;
    });

    try {
      // Beri jeda satu frame agar RepaintBoundary selesai layout
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final pngPath = await StripExporter.renderAndSavePng(
        boundaryKey: _boundaryKey,
        saveToDeviceGallery: true,
      );
      ref.read(boothSessionProvider.notifier).setExportedPaths(pngPath: pngPath);
      await ref.read(localGalleryProvider.notifier).loadGallery();

      if (mounted) {
        setState(() {
          _isRendering = false;
          _statusMessage = 'Tersimpan otomatis ke Galeri (PNG 3x HD)!';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRendering = false;
          _errorMessage = 'Gagal menyimpan otomatis: $e';
        });
      }
    }
  }

  Future<void> _exportBoomerangGif() async {
    setState(() => _isExportingGif = true);
    try {
      final session = ref.read(boothSessionProvider);
      final gifPath = await StripExporter.exportBoomerangGif(
        session: session,
        saveToDeviceGallery: true,
      );
      if (gifPath != null) {
        ref
            .read(boothSessionProvider.notifier)
            .setExportedPaths(gifPath: gifPath);
        await ref.read(localGalleryProvider.notifier).loadGallery();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Y2KColors.neonPink,
              content: Text('Boomerang GIF berhasil disimpan ke Galeri!'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text('Gagal ekspor GIF: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExportingGif = false);
    }
  }

  Future<void> _shareToSocial(String platformLabel) async {
    final session = ref.read(boothSessionProvider);
    final path = session.exportedGifPath ?? session.exportedPngPath;
    if (path == null) return;

    await Share.shareXFiles(
      [XFile(path)],
      text: 'Cek hasil Photobox Retro Y2K aku! ★ ($platformLabel)',
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(boothSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('HASIL & BAGIKAN'),
        actions: [
          IconButton(
            tooltip: 'Kembali ke Home',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const HomeFrameSelectionScreen(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.home_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_statusMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Y2KColors.acidLime.withOpacity(0.18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Y2KColors.acidLime,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _statusMessage!,
                    style: Y2KTheme.lcdMono(
                      size: 15,
                      color: Y2KColors.acidLime,
                    ),
                  ),
                ],
              ),
            )
          else if (_errorMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: Colors.redAccent.withOpacity(0.25),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: Y2KTheme.retroMono(size: 11, color: Colors.redAccent),
              ),
            ),

          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: session.layout.columns == 1 ? 235 : 320,
                    ),
                    child: PhotoStripCanvas(
                      session: session,
                      editable: false,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Y2KChromeBox(
            borderRadius: 0,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pintasan berbagi ke Medsos (Instagram / WhatsApp / TikTok)
                Row(
                  children: [
                    Expanded(
                      child: _SocialShareButton(
                        label: 'INSTAGRAM',
                        color: const Color(0xFFE1306C),
                        onPressed: _isRendering
                            ? null
                            : () => _shareToSocial('Instagram'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SocialShareButton(
                        label: 'WHATSAPP',
                        color: const Color(0xFF25D366),
                        onPressed: _isRendering
                            ? null
                            : () => _shareToSocial('WhatsApp'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SocialShareButton(
                        label: 'TIKTOK',
                        color: const Color(0xFF00F0FF),
                        textColor: Colors.black,
                        onPressed: _isRendering
                            ? null
                            : () => _shareToSocial('TikTok'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: Y2KPixelButton(
                        label: _isExportingGif ? 'RENDER GIF...' : 'BOOMERANG GIF',
                        icon: Icons.gif_box_rounded,
                        color: Y2KColors.pastelLavender,
                        textColor: Colors.black,
                        onPressed:
                            _isExportingGif ? null : _exportBoomerangGif,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Y2KPixelButton(
                        label: 'CETAK / QR',
                        icon: Icons.qr_code_2_rounded,
                        color: Y2KColors.acidLime,
                        textColor: Colors.black,
                        onPressed: session.exportedPngPath == null
                            ? null
                            : () => PrintQrModal.show(
                                  context,
                                  pngPath: session.exportedPngPath!,
                                  gifPath: session.exportedGifPath,
                                ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialShareButton extends StatelessWidget {
  const _SocialShareButton({
    required this.label,
    required this.color,
    required this.onPressed,
    this.textColor = Colors.white,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.share_rounded, size: 14),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Y2KTheme.retroMono(size: 10, color: textColor),
      ),
    );
  }
}
