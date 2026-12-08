import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/y2k_constants.dart';
import '../core/theme/y2k_theme.dart';
import '../models/sticker_item.dart';
import '../providers/booth_session_provider.dart';
import '../widgets/photo_strip_canvas.dart';
import '../widgets/y2k_chrome_widgets.dart';
import 'booth_capture_screen.dart';
import 'result_share_screen.dart';

/// Step 4 — Editor Photo Strip:
/// - Selective Retake (ketuk slot untuk foto ulang)
/// - Kustomisasi warna background frame instan
/// - Stiker & teks interaktif (drag, pinch-to-zoom, rotate)
/// - Toggle Timestamp klasik digicam ('26 12 08)
class StripEditorScreen extends ConsumerStatefulWidget {
  const StripEditorScreen({super.key});

  @override
  ConsumerState<StripEditorScreen> createState() => _StripEditorScreenState();
}

class _StripEditorScreenState extends ConsumerState<StripEditorScreen> {
  String? _selectedStickerId;
  Color _selectedStickerColor = Y2KColors.neonPink;

  Future<void> _retakeSlot(int index) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BoothCaptureScreen(retakeSlotIndex: index),
      ),
    );
  }

  Future<void> _showAddTextDialog() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Y2KColors.bgPanel,
        title: Text(
          'TAMBAH TEKS Y2K',
          style: Y2KTheme.pixelTitle(size: 11, color: Y2KColors.cyberCyan),
        ),
        content: TextField(
          controller: controller,
          maxLength: 20,
          autofocus: true,
          style: Y2KTheme.retroMono(size: 14),
          decoration: const InputDecoration(
            hintText: 'Contoh: BFF 2003 ★',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Y2KColors.neonPink,
            ),
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('TAMBAH'),
          ),
        ],
      ),
    );

    if (text != null && text.isNotEmpty) {
      ref.read(boothSessionProvider.notifier).addSticker(
            StickerKind.customText,
            text: text,
            color: _selectedStickerColor,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(boothSessionProvider);
    final notifier = ref.read(boothSessionProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('EDIT & DEKORASI'),
        actions: [
          IconButton(
            tooltip: 'Toggle Timestamp Digicam',
            onPressed: notifier.toggleTimestamp,
            icon: Icon(
              Icons.calendar_today_rounded,
              color: session.showTimestamp
                  ? Y2KColors.digicamOrange
                  : Colors.white38,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Petunjuk singkat
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Y2KColors.bgSurface,
            child: Text(
              'Ketuk slot foto untuk RETAKE • Geser/cubit/putar stiker di kanvas',
              textAlign: TextAlign.center,
              style: Y2KTheme.lcdMono(size: 14, color: Y2KColors.acidLime),
            ),
          ),

          // Area Kanvas Preview Photo Strip
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: session.layout.columns == 1 ? 235 : 320,
                  ),
                  child: PhotoStripCanvas(
                    session: session,
                    editable: true,
                    selectedStickerId: _selectedStickerId,
                    onSlotTap: _retakeSlot,
                    onSelectSticker: (id) =>
                        setState(() => _selectedStickerId = id),
                    onUpdateSticker: notifier.updateSticker,
                    onDeleteSticker: (id) {
                      notifier.removeSticker(id);
                      if (_selectedStickerId == id) {
                        setState(() => _selectedStickerId = null);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),

          // Panel Kontrol Bawah: Warna Frame + Stiker + Teks + Timestamp + Next
          Y2KChromeBox(
            borderRadius: 0,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Warna Background Frame Instan
                Row(
                  children: [
                    Text(
                      'FRAME:',
                      style: Y2KTheme.lcdMono(
                        size: 14,
                        color: Y2KColors.cyberCyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 28,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            GestureDetector(
                              onTap: notifier.resetCustomFrameColor,
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Y2KColors.bgSurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: session.customFrameColor == null
                                        ? Y2KColors.acidLime
                                        : Colors.white38,
                                  ),
                                ),
                                child: Text(
                                  'THEME',
                                  style: Y2KTheme.lcdMono(size: 12),
                                ),
                              ),
                            ),
                            for (final color in Y2KConstants.quickFrameColors)
                              GestureDetector(
                                onTap: () {
                                  notifier.setCustomFrameColor(color);
                                  setState(() => _selectedStickerColor = color);
                                },
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: session.customFrameColor == color
                                          ? Y2KColors.neonPink
                                          : Colors.white,
                                      width: session.customFrameColor == color
                                          ? 3
                                          : 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Baris Stiker Y2K & Teks Kustom
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _StickerAddChip(
                        icon: Icons.star_rounded,
                        label: 'BINTANG',
                        color: Y2KColors.acidLime,
                        onTap: () => notifier.addSticker(
                          StickerKind.star,
                          color: Y2KColors.acidLime,
                        ),
                      ),
                      _StickerAddChip(
                        icon: Icons.favorite,
                        label: 'PIXEL ♥',
                        color: Y2KColors.neonPink,
                        onTap: () => notifier.addSticker(
                          StickerKind.pixelHeart,
                          color: Y2KColors.neonPink,
                        ),
                      ),
                      _StickerAddChip(
                        icon: Icons.flutter_dash_rounded,
                        label: 'KUPU',
                        color: Y2KColors.cyberCyan,
                        onTap: () => notifier.addSticker(
                          StickerKind.butterfly,
                          color: Y2KColors.cyberCyan,
                        ),
                      ),
                      _StickerAddChip(
                        icon: Icons.sentiment_very_satisfied_rounded,
                        label: 'SMILE',
                        color: Colors.amberAccent,
                        onTap: () => notifier.addSticker(
                          StickerKind.retroSmile,
                          color: Colors.amberAccent,
                        ),
                      ),
                      _StickerAddChip(
                        icon: Icons.auto_awesome,
                        label: 'KILAU',
                        color: Y2KColors.pastelLavender,
                        onTap: () => notifier.addSticker(
                          StickerKind.sparkle,
                          color: Y2KColors.pastelLavender,
                        ),
                      ),
                      _StickerAddChip(
                        icon: Icons.text_fields_rounded,
                        label: '+ TEKS',
                        color: Colors.white,
                        onTap: _showAddTextDialog,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    // Toggle Timestamp Oranye
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: session.showTimestamp
                                ? Y2KColors.digicamOrange
                                : Colors.white38,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: notifier.toggleTimestamp,
                        icon: Icon(
                          Icons.schedule,
                          size: 16,
                          color: session.showTimestamp
                              ? Y2KColors.digicamOrange
                              : Colors.white54,
                        ),
                        label: Text(
                          session.showTimestamp ? "'26 DATE ON" : 'DATE OFF',
                          style: Y2KTheme.lcdMono(
                            size: 14,
                            color: session.showTimestamp
                                ? Y2KColors.digicamOrange
                                : Colors.white54,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: Y2KPixelButton(
                        label: 'SELESAI & SIMPAN',
                        icon: Icons.check_circle_outline,
                        color: Y2KColors.neonPink,
                        expanded: true,
                        onPressed: () {
                          setState(() => _selectedStickerId = null);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ResultShareScreen(),
                            ),
                          );
                        },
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

class _StickerAddChip extends StatelessWidget {
  const _StickerAddChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Y2KColors.bgSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: Y2KTheme.retroMono(size: 11, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
