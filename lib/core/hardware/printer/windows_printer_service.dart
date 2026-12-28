import 'dart:io';
import 'dart:math' show pi;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'printer_config.dart';
import 'printer_service.dart';

class WindowsPrintingService implements PrinterService {
  WindowsPrintingService({required PrinterConfig config, this._activePrinter})
    : _config = config;

  PrinterConfig _config;
  Printer? _activePrinter;
  bool _isConnected = false;

  @override
  PrinterConfig get config => _config;

  @override
  bool get isConnected => _isConnected && _activePrinter != null;

  @override
  Future<void> connect({PrinterConfig? overrideConfig}) async {
    if (overrideConfig != null) _config = overrideConfig;

    final targetName = _config.preferredPrinterName?.trim() ?? '';
    if (targetName.isEmpty) {
      _isConnected = false;
      throw Exception('Preferred printer name is not set.');
    }

    final printers = await Printing.listPrinters();

    Printer? selectedPrinter;

    for (final printer in printers) {
      if (printer.name.trim().toLowerCase() == targetName.toLowerCase()) {
        selectedPrinter = printer;
        break;
      }
    }

    if (selectedPrinter == null) {
      _isConnected = false;
      throw Exception('Printer "$targetName" tidak ditemukan.');
    }

    _activePrinter = selectedPrinter;
    _isConnected = true;
  }

  @override
  Future<void> printBytes(Uint8List data, {PdfPageFormat? format}) async {
    if (!isConnected || _activePrinter == null) {
      throw StateError('Active printer is not connected.');
    }

    final totalCopies = _config.copies.clamp(1, 10);

    for (var i = 0; i < totalCopies; i++) {
      final success = await Printing.directPrintPdf(
        printer: _activePrinter!,
        format: format ?? _pageFormatFor4R(),
        usePrinterSettings: true,
        onLayout: (_) async => data,
        name: 'Ourmemoirs_photobox_print_${i + 1}',
      );

      if (!success) {
        throw StateError('Printer did not confirm print job ${i + 1}.');
      }
    }
  }

  @override
  Future<String?> printPhotoboxImage(
    Uint8List imageBytes,
    bool isLandscape,
  ) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final filePath =
          '${tempDir.path}\\photobox_${DateTime.now().millisecondsSinceEpoch}.png';

      await File(filePath).writeAsBytes(imageBytes);

      final pdfBytes = await compute(
        _build4RPdfBytesInBackground,
        <String, Object>{'imageBytes': imageBytes, 'isLandscape': isLandscape},
      );

      await printBytes(pdfBytes);

      return filePath;
    } catch (e) {
      debugPrint('Failed to print: $e');
      rethrow;
    }
  }

  // 4R portrait: 101.6 x 152 mm.
  PdfPageFormat _pageFormatFor4R() {
    return const PdfPageFormat(
      10.16 * PdfPageFormat.cm,
      15.2 * PdfPageFormat.cm,
      marginAll: 0,
    );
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

Future<Uint8List> _build4RPdfBytesInBackground(Map<String, Object> args) async {
  const scale = 0.984;

  final imageBytes = args['imageBytes'] as Uint8List;
  final isLandscape = args['isLandscape'] as bool;

  const pageFormat = PdfPageFormat(
    10.16 * PdfPageFormat.cm,
    15.2 * PdfPageFormat.cm,
    marginAll: 0,
  );

  final pdf = pw.Document();
  final image = pw.MemoryImage(imageBytes);

  final imageWidth = pageFormat.width * scale;
  final imageHeight = pageFormat.height * scale;

  pdf.addPage(
    pw.Page(
      pageFormat: pageFormat,
      margin: pw.EdgeInsets.zero,
      build: (_) {
        final content = pw.Image(
          image,
          width: isLandscape ? imageHeight : imageWidth,
          height: isLandscape ? imageWidth : imageHeight,
          fit: pw.BoxFit.fill,
        );

        return pw.Center(
          child: isLandscape
              ? pw.Transform.rotate(angle: pi / 2, child: content)
              : content,
        );
      },
    ),
  );

  return await pdf.save();
}
