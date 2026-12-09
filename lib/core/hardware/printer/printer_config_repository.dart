import 'package:shared_preferences/shared_preferences.dart';

import 'printer_config.dart';

class PrinterConfigRepository {
  PrinterConfigRepository({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;

  static const _keyPreferredPrinterName = 'printer_config_preferred_name';
  static const _keyCopies = 'printer_config_copies';

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<PrinterConfig> load() async {
    final prefs = await _getPrefs();
    final name = prefs.getString(_keyPreferredPrinterName);
    final copies = prefs.getInt(_keyCopies) ?? 1;

    return PrinterConfig(
      preferredPrinterName: (name != null && name.isNotEmpty) ? name : null,
      copies: copies < 1 ? 1 : copies,
    );
  }

  Future<void> save(PrinterConfig config) async {
    final prefs = await _getPrefs();
    if (config.preferredPrinterName != null &&
        config.preferredPrinterName!.isNotEmpty) {
      await prefs.setString(
        _keyPreferredPrinterName,
        config.preferredPrinterName!,
      );
    } else {
      await prefs.remove(_keyPreferredPrinterName);
    }
    await prefs.setInt(_keyCopies, config.copies < 1 ? 1 : config.copies);
  }
}
