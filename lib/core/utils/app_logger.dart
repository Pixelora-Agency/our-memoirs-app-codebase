import 'dart:io';

import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static File? _file;

  static String? get path => _file?.path;

  static Future<void> init() async {
    try {
      final base =
          Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path;
      final dir = Directory('$base\\OurMemoirs\\logs');
      await dir.create(recursive: true);

      final file = File('${dir.path}\\app.log');

      // Kalau file kebesaran (> 2 MB), kosongkan supaya nggak numpuk
      if (await file.exists() && await file.length() > 2 * 1024 * 1024) {
        await file.writeAsString('');
      }

      _file = file;
      log('=== App start ===');
    } catch (e) {
      debugPrint('[AppLogger] gagal init: $e');
    }
  }

  static void log(String message) {
    final line = '${DateTime.now().toIso8601String()} $message';
    debugPrint(line);
    try {
      _file?.writeAsStringSync('$line\n', mode: FileMode.append, flush: true);
    } catch (_) {}
  }
}
