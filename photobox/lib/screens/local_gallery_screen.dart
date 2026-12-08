import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/y2k_theme.dart';
import '../providers/gallery_provider.dart';
import '../widgets/print_qr_modal.dart';
import '../widgets/y2k_chrome_widgets.dart';

/// Galeri lokal untuk melihat, membagikan, mencetak, atau menghapus hasil foto.
class LocalGalleryScreen extends ConsumerWidget {
  const LocalGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final galleryState = ref.watch(localGalleryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('LOCAL GALLERY'),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(localGalleryProvider.notifier).loadGallery(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: galleryState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Y2KColors.cyberCyan),
        ),
        error: (err, _) => Center(
          child: Text(
            'Gagal memuat galeri: $err',
            style: Y2KTheme.retroMono(color: Colors.redAccent),
          ),
        ),
        data: (files) {
          if (files.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Y2KChromeBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.photo_album_outlined,
                        size: 48,
                        color: Y2KColors.neonPink,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'BELUM ADA PHOTO STRIP',
                        style: Y2KTheme.pixelTitle(
                          size: 11,
                          color: Y2KColors.cyberCyan,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Mulai sesi foto di booth untuk menyimpan kenangan Y2K pertamamu!',
                        textAlign: TextAlign.center,
                        style: Y2KTheme.retroMono(
                          size: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: files.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final file = files[index];
              final isGif = file.path.toLowerCase().endsWith('.gif');
              return GestureDetector(
                onTap: () => _openPreviewDialog(context, ref, file, isGif),
                child: Y2KChromeBox(
                  padding: const EdgeInsets.all(6),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.file(file, fit: BoxFit.cover),
                      ),
                      if (isGif)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            color: Y2KColors.neonPink,
                            child: Text(
                              'GIF',
                              style: Y2KTheme.pixelTitle(size: 8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openPreviewDialog(
    BuildContext context,
    WidgetRef ref,
    File file,
    bool isGif,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Y2KColors.bgPanel,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(file, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Y2KPixelButton(
                      label: 'SHARE',
                      icon: Icons.share,
                      color: Y2KColors.cyberCyan,
                      textColor: Colors.black,
                      onPressed: () {
                        Share.shareXFiles(
                          [XFile(file.path)],
                          text: 'Y2K Photobox Strip ★',
                        );
                      },
                    ),
                  ),
                  if (!isGif) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Y2KPixelButton(
                        label: 'PRINT/QR',
                        icon: Icons.print,
                        color: Y2KColors.acidLime,
                        textColor: Colors.black,
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          PrintQrModal.show(context, pngPath: file.path);
                        },
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await ref
                      .read(localGalleryProvider.notifier)
                      .deleteFile(file);
                },
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                label: Text(
                  'HAPUS',
                  style: Y2KTheme.retroMono(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
