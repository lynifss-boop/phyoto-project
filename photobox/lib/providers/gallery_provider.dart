import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Mengelola daftar hasil photo strip & GIF yang tersimpan di penyimpanan lokal aplikasi.
class LocalGalleryNotifier extends StateNotifier<AsyncValue<List<File>>> {
  LocalGalleryNotifier() : super(const AsyncValue.loading()) {
    loadGallery();
  }

  Future<Directory> _getGalleryDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/y2k_strips');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> loadGallery() async {
    state = const AsyncValue.loading();
    try {
      final dir = await _getGalleryDir();
      final entities = await dir.list().toList();
      final files = entities
          .whereType<File>()
          .where((f) {
            final lower = f.path.toLowerCase();
            return lower.endsWith('.png') || lower.endsWith('.gif');
          })
          .toList()
        ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      state = AsyncValue.data(files);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteFile(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
    await loadGallery();
  }
}

final localGalleryProvider =
    StateNotifierProvider<LocalGalleryNotifier, AsyncValue<List<File>>>(
  (ref) => LocalGalleryNotifier(),
);
