import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_service.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/windows_printer_service.dart';
import 'package:our_memoirs_codebase/core/utils/app_logger.dart';

import 'printer_config.dart';
import 'printer_config_repository.dart';

enum PrinterStatus { idle, connecting, ready, error }

class PrinterManager {
  PrinterManager(this._repo);
  final PrinterConfigRepository _repo;

  PrinterConfig? _config;
  PrinterService? _service;
  List<String> _availablePrinters = [];

  final _statusCtrl = StreamController<PrinterStatus>.broadcast();
  PrinterStatus _status = PrinterStatus.idle;
  String? lastError;

  Stream<PrinterStatus> get statusStream => _statusCtrl.stream;
  PrinterStatus get status => _status;
  PrinterConfig? get config => _config;
  List<String> get availablePrinters => List.unmodifiable(_availablePrinters);

  void log(String msg) {
    debugPrint('[PrinterManager] $msg');
    AppLogger.log('[PrinterManager] $msg');
  }

  void setStatus(PrinterStatus s) {
    _status = s;
    _statusCtrl.add(s);
    log('status: ${s.name}');
  }

  Future<List<String>> scanPrinters() async {
    if (!Platform.isWindows) {
      throw UnsupportedError('OS Spooler printer hanya untuk Windows');
    }

    log('scan printers via PowerShell Get-Printer');
    final res = await Process.run('powershell', [
      '-NoProfile',
      '-Command',
      'Get-Printer | Select-Object -ExpandProperty Name',
    ]).timeout(const Duration(seconds: 10));

    if (res.exitCode != 0) {
      throw StateError('Get-Printer gagal: ${res.stderr}');
    }

    final list = const LineSplitter()
        .convert(res.stdout.toString())
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    _availablePrinters = list;
    log('ditemukan ${list.length} printer -> $list');
    return list;
  }

  Future<void> start() async {
    final config = await _repo.load();
    await applyConfig(config, persist: false);
  }

  Future<void> applyConfig(PrinterConfig config, {bool persist = true}) async {
    setStatus(PrinterStatus.connecting);
    lastError = null;

    try {
      if (persist) await _repo.save(config);

      final printers = await scanPrinters();
      if (printers.isEmpty) {
        throw StateError('Printer Not Found');
      }

      final preferred = config.preferredPrinterName;
      String selected;
      if (preferred != null && preferred.isNotEmpty) {
        if (!printers.contains(preferred)) {
          throw StateError('Printer "$preferred" not found at computer');
        }
        selected = preferred;
      } else {
        selected = printers.first;
      }

      final activeConfig = config.copyWith(preferredPrinterName: selected);

      await _service?.dispose();
      final service = WindowsPrintingService(config: activeConfig);
      await service.connect();

      _config = activeConfig;
      _service = service;

      log('connected: $selected');
      setStatus(PrinterStatus.ready);
    } catch (e) {
      lastError = e.toString();
      log('error: $e');
      setStatus(PrinterStatus.error);
    }
  }

  Future<String?> printPhotoboxImage(
    Uint8List imageBytes,
    bool isLandscape,
  ) async {
    if (_status != PrinterStatus.ready ||
        _service == null ||
        !_service!.isConnected) {
      final msg = lastError ?? 'Printer not Connected';
      log('Failed Print: $msg');
      throw StateError(msg);
    }

    try {
      log(
        'process print fo ${_config?.preferredPrinterName} (landScape: $isLandscape, copies:${_config?.copies})',
      );
      final savedPath = await _service!.printPhotoboxImage(
        imageBytes,
        isLandscape,
      );
      log('Print Done, file save at: $savedPath');
      return savedPath;
    } catch (e) {
      lastError = e.toString();
      log('error saat print: $e');
      rethrow;
    }
  }

  Future<void> dispose() async {
    await _statusCtrl.close();
  }
}
