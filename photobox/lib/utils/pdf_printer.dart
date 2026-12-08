import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Utilitas untuk mencetak hasil Photo Strip ke printer foto/portable melalui dialog PDF standar.
class PdfPrinter {
  PdfPrinter._();

  static Future<void> printPhotoStrip(String pngPath) async {
    final file = File(pngPath);
    if (!await file.exists()) {
      throw StateError('File PNG hasil render tidak ditemukan untuk dicetak.');
    }

    final imageBytes = await file.readAsBytes();
    final pdfImage = pw.MemoryImage(imageBytes);

    await Printing.layoutPdf(
      name: 'Y2K_Photobox_Strip.pdf',
      onLayout: (PdfPageFormat format) async {
        final doc = pw.Document();
        doc.addPage(
          pw.Page(
            pageFormat: format,
            margin: const pw.EdgeInsets.all(20),
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Expanded(
                      child: pw.Image(pdfImage, fit: pw.BoxFit.contain),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Y2K PHOTOBOX // DIGICAM EDITION',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              );
            },
          ),
        );
        return doc.save();
      },
    );
  }
}
