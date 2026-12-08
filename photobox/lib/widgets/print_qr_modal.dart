import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/theme/y2k_theme.dart';
import '../utils/pdf_printer.dart';
import 'y2k_chrome_widgets.dart';

/// Step 6 — Modal Cetak Langsung (PDF/Printer) & QR Code Unduhan Instan.
class PrintQrModal extends StatefulWidget {
  const PrintQrModal({
    super.key,
    required this.pngPath,
    this.gifPath,
  });

  final String pngPath;
  final String? gifPath;

  static Future<void> show(
    BuildContext context, {
    required String pngPath,
    String? gifPath,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PrintQrModal(pngPath: pngPath, gifPath: gifPath),
    );
  }

  @override
  State<PrintQrModal> createState() => _PrintQrModalState();
}

class _PrintQrModalState extends State<PrintQrModal> {
  bool _showQr = false;
  bool _isPrinting = false;

  String get _qrPayload {
    final fileName = widget.pngPath.split(RegExp(r'[/\\]')).last;
    return 'y2k-photobox://strip/$fileName?ts=${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> _handlePrint() async {
    setState(() => _isPrinting = true);
    try {
      await PdfPrinter.printPhotoStrip(widget.pngPath);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text('Gagal membuka dialog cetak: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Y2KChromeBox(
        backgroundColor: Y2KColors.bgPanel,
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PRINT & QR SHARE',
                  style: Y2KTheme.pixelTitle(
                    size: 12,
                    color: Y2KColors.cyberCyan,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
            const Divider(color: Colors.white24),
            const SizedBox(height: 10),
            if (!_showQr) ...[
              Text(
                'Cetak photo strip langsung ke printer foto/portable via PDF atau tampilkan QR Code untuk unduhan instan.',
                style: Y2KTheme.retroMono(size: 12, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Y2KPixelButton(
                label: _isPrinting ? 'MEMBUKA PRINTER...' : 'CETAK LANGSUNG (PDF)',
                icon: Icons.print_rounded,
                color: Y2KColors.acidLime,
                textColor: Colors.black,
                expanded: true,
                onPressed: _isPrinting ? null : _handlePrint,
              ),
              const SizedBox(height: 12),
              Y2KPixelButton(
                label: 'TAMPILKAN QR CODE',
                icon: Icons.qr_code_2_rounded,
                color: Y2KColors.cyberCyan,
                textColor: Colors.black,
                expanded: true,
                onPressed: () => setState(() => _showQr = true),
              ),
            ] else ...[
              Text(
                'SCAN UNTUK UNDUHAN INSTAN',
                style: Y2KTheme.lcdMono(
                  size: 18,
                  color: Y2KColors.acidLime,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Y2KColors.neonPink, width: 3),
                ),
                child: QrImageView(
                  data: _qrPayload,
                  version: QrVersions.auto,
                  size: 190,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'ID: ${widget.pngPath.split(RegExp(r'[/\\]')).last}',
                style: Y2KTheme.lcdMono(size: 14, color: Colors.white70),
              ),
              const SizedBox(height: 14),
              Y2KPixelButton(
                label: 'KEMBALI KE OPSI CETAK',
                icon: Icons.arrow_back,
                color: Y2KColors.neonPink,
                expanded: true,
                onPressed: () => setState(() => _showQr = false),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
