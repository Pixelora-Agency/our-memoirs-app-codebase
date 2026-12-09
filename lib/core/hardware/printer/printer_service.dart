import 'dart:typed_data';

import 'printer_config.dart';

abstract class PrinterService {
  PrinterConfig get config;
  bool get isConnected;

  Future<void> connect({PrinterConfig? overrideConfig});
  Future<void> printBytes(Uint8List data);
  Future<String?> printPhotoboxImage(Uint8List imageBytes, bool isLandscape);
  Future<void> disconnect();
  Future<void> dispose();
}
