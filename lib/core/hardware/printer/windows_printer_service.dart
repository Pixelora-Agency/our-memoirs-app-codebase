import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'printer_config.dart';
import 'printer_service.dart';

class WindowsPrintingService implements PrinterService {
  WindowsPrintingService({
    required PrinterConfig config,
    Printer? activePrinter,
  }) : _config = config,
       _activePrinter = activePrinter;

  PrinterConfig _config;
  Printer? _activePrinter;
  bool _isConnected = false;

  @override
  PrinterConfig get config => _config;

  @override
  bool get isConnected => _isConnected && _activePrinter != null;

  @override
  Future<void> connect({PrinterConfig? overrideConfig}) async {
    if (overrideConfig != null) {
      _config = overrideConfig;
    }

    final targetName = _config.preferredPrinterName?.trim() ?? '';
    if (targetName.isEmpty) {
      _isConnected = false;
      throw Exception('Preferred printer name is not set.');
    }

    _activePrinter = Printer(url: targetName, name: targetName);
    _isConnected = true;
  }

  @override
  Future<void> printBytes(Uint8List data) async {
    if (!isConnected || _activePrinter == null) {
      throw Exception('Active printer is not connected.');
    }

    final totalCopies = _config.copies < 1 ? 1 : _config.copies;

    try {
      for (var i = 0; i < totalCopies; i++) {
        await Printing.directPrintPdf(
          printer: _activePrinter!,
          onLayout: (PdfPageFormat format) async => data,
          name: 'Ourmemoirs_photobox_print_${i + 1}',
        );
      }
    } catch (e) {
      debugPrint('Failed to print bytes: $e');
      rethrow;
    }
  }

  @override
  Future<String?> printPhotoboxImage(
    Uint8List imageBytes,
    bool isLandscape,
  ) async {
    try {
      final Directory tempDir = await getTemporaryDirectory();
      final String filePath =
          '${tempDir.path}\\photobox_${DateTime.now().millisecondsSinceEpoch}.png';

      final File imageFile = File(filePath);
      await imageFile.writeAsBytes(imageBytes);

      final pdfBytes = await _build4RPdfBytes(imageBytes, isLandscape);
      await printBytes(pdfBytes);

      return filePath;
    } catch (e) {
      debugPrint('Failed to print: $e');
      rethrow;
    }
  }

  Future<Uint8List> _build4RPdfBytes(
    Uint8List imageBytes,
    bool isLandscape,
  ) async {
    final pdf = pw.Document();
    final image = pw.MemoryImage(imageBytes);
    const PdfPageFormat(
      4 * PdfPageFormat.inch,
      6 * PdfPageFormat.inch,
      marginAll: 0,
    );

    final pageFormat = isLandscape
        ? const PdfPageFormat(
            15.24 * PdfPageFormat.cm,
            10.16 * PdfPageFormat.cm,
            marginAll: 0,
          )
        : const PdfPageFormat(
            10.16 * PdfPageFormat.cm,
            15.24 * PdfPageFormat.cm,
            marginAll: 0,
          );

    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (pw.Context context) {
          return pw.Center(child: pw.Image(image, fit: pw.BoxFit.fill));
        },
      ),
    );

    return pdf.save();
  }

  @override
  Future<void> disconnect() async {
    _isConnected = false;
    _activePrinter = null;
  }

  @override
  Future<void> dispose() async {
    await disconnect();
  }
}
