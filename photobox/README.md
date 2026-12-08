# Y2K Photobox (Flutter)

Aplikasi mobile **Photobox Retro Y2K** bergaya Digicam era 2000-an menggunakan **Flutter** + **Riverpod**.

## Fitur Utama (6 Tahapan Storyboard)
1. **Home & Pilih Frame (`home_frame_selection_screen.dart`)**: Pilihan layout grid (`1x4`, `2x2`, `3x2`), template frame Y2K (solid pastel, Y2K gradient, checkerboard, retro magazine), tombol **START BOOTH**, dan akses Galeri Lokal.
2. **Filter & AR Face Tracking (`camera_setup_overlay.dart`)**: Live camera preview, filter `ColorFilter.matrix` (*Normal*, *Digicam 03*, *Warm Vintage*, *Soft Pastel*, *HC B&W*), toggle *Film Grain*, toggle *Boomerang/Live Strip*, serta AR Face Props (*Pixel Shades*, *Star Bando*, *Y2K Sparkle*) berbasis `google_mlkit_face_detection`.
3. **Sesi Foto Multi-Shot (`booth_capture_screen.dart`)**: Pemotretan beruntun otomatis dengan hitung mundur `3... 2... 1... SMILE!`, efek *Screen Flash* putih penuh, dan rekaman frame burst untuk mode Boomerang.
4. **Edit, Retake & Dekorasi (`strip_editor_screen.dart`)**: Ketuk slot foto untuk selective retake, ubah warna frame instan, kanvas stiker/teks interaktif (drag, pinch-to-zoom, rotate), serta toggle timestamp oranye klasik (`'26 12 08`).
5. **Render, Simpan & Bagikan (`result_share_screen.dart`)**: Render PNG resolusi tinggi (`RepaintBoundary` `pixelRatio: 3.0`), ekspor animasi Boomerang GIF, simpan otomatis ke galeri via `gal`, dan bagikan ke medsos via `share_plus`.
6. **Cetak Langsung & QR Code (`print_qr_modal.dart`)**: Cetak PDF ke printer foto/portable via `printing` + `pdf` dan tampilkan QR Code unduhan instan via `qr_flutter`.

## Cara Menjalankan
```bash
flutter pub get
flutter run
```
> **Catatan**: Uji fitur kamera dan ML Kit Face Detection pada perangkat fisik Android (minSdk 21) atau iOS.
