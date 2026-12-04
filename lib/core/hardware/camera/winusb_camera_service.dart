import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:our_memoirs_codebase/core/utils/app_logger.dart';

import 'camera_config.dart';
import 'camera_service.dart';
import 'detected_gphoto_camera.dart';

class WinUsbCameraService implements CameraService {
  WinUsbCameraService({required this.config, this.simulatedAutoDetectOutput});

  @override
  CameraConfig config;
  final String? simulatedAutoDetectOutput;

  String? _exePath;
  String? _detectedPort;
  bool _connected = false;
  bool _busy = false;

  @override
  bool get isConnected => _connected;

  @override
  CameraController? get controller => null;

  @override
  Stream<Uint8List> get liveViewStream => const Stream.empty();

  void log(String msg) => AppLogger.log('[Gphoto] $msg');

  String? findExe() {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final candidates = <String>[
      '$exeDir\\gphoto\\gphoto2.exe',
      '${Directory.current.path}\\windows\\gphoto\\gphoto2.exe',
      'C:\\gphoto_test\\gphoto2.exe',
    ];

    for (final path in candidates) {
      if (File(path).existsSync()) return path;
    }
    return null;
  }

  Map<String, String> buildEnv(String exePath) {
    final baseDir = File(exePath).parent.path;
    final env = Map<String, String>.from(Platform.environment);
    env['CAMLIBS'] = '$baseDir\\camlibs';
    env['IOLIBS'] = '$baseDir\\iolibs';
    final oldPath = env['PATH'] ?? '';
    env['PATH'] = '$baseDir;$oldPath';
    return env;
  }

  Future<ProcessResult> runGphoto(
    List<String> args, {
    String? workingDirectory,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final exe = _exePath;
    if (exe == null) {
      throw StateError('gphoto2.exe not found');
    }

    log('run: gphoto2 ${args.join('')}');

    final process = await Process.start(
      exe,
      args,
      workingDirectory: workingDirectory ?? File(exe).parent.path,
      environment: buildEnv(exe),
    );

    final stdoutFuture = process.stdout.transform(utf8.decoder).join();
    final stderrFuture = process.stderr.transform(utf8.decoder).join();

    final exitCode = await process.exitCode.timeout(
      timeout,
      onTimeout: () {
        process.kill();
        throw TimeoutException('gphoto2 timeout (${timeout.inSeconds}s)');
      },
    );

    final stdoutStr = await stdoutFuture;
    final stderrStr = await stderrFuture;

    return ProcessResult(process.pid, exitCode, stdoutStr, stderrStr);
  }

  Future<List<DetectedGphotoCamera>> detectCameras({
    String? simulatedOutput,
  }) async {
    final effectiveSim = simulatedOutput ?? simulatedAutoDetectOutput;
    if (effectiveSim != null) {
      final simList = parseAutoDetectOutput(effectiveSim);
      log('simulasi auto-detect: ${simList.length} camera -> $simList');
      return simList;
    }

    final exe = _exePath ?? findExe();
    if (exe == null) {
      throw StateError('gphoto2.exe not found at folder gphoto');
    }

    _exePath = exe;

    final res = await runGphoto(['--auto-detect']);
    log('auto-detect exit=${res.exitCode} out=${res.stdout}');
    if (res.exitCode != 0) {
      throw StateError('gphoto2 --auto-detect failed: ${res.stderr}');
    }

    final parsed = parseAutoDetectOutput(res.stdout.toString());
    log('Found ${parsed.length} camera -> $parsed');

    return parsed;
  }

  @override
  Future<void> connect({CameraConfig? overrideConfig}) async {
    if (overrideConfig != null) config = overrideConfig;
    await disconnect();

    try {
      final cameras = await detectCameras();
      if (cameras.isEmpty) {
        throw StateError(
          'Camera not found at gphoto2 --auto-detect'
          'Check driver WinUsb(Zadig), cable and no one app use camera',
        );
      }

      DetectedGphotoCamera selected = cameras.first;
      final preferred = config.preferredCameraName;
      if (preferred != null && preferred.isNotEmpty) {
        selected = cameras.firstWhere(
          (c) => c.name == preferred || c.port == preferred,
          orElse: () => cameras.first,
        );
      }

      _detectedPort = selected.port;
      _connected = true;
      log('Connected camera ${selected.name} at port ${selected.port}');
    } catch (e) {
      log('Failed to Connect: $e');
      await disconnect();
      rethrow;
    }
  }

  @override
  Future<Uint8List> capturePhotoBytes() async {
    if (!_connected) {
      throw StateError('Camera WinUSB not Connected');
    }

    if (_busy) {
      throw StateError('Camera Busy');
    }

    _busy = true;
    Directory? tempDir;
    try {
      if (simulatedAutoDetectOutput != null) {
        log('Simulated capturePhotoBytes without gphoto2.exe');
        return Uint8List(0);
      }

      final exe = _exePath ?? findExe();

      if (exe == null) {
        throw StateError('gphoto2.exe not found');
      }

      _exePath = exe;
      tempDir = await Directory.systemTemp.createTemp('our_memoirs_cap_');
      final outPath = '${tempDir.path}\\captured.jpg';

      final args = <String>[
        if (_detectedPort != null) ...['--port', _detectedPort!],
        '--capture-image-and-download',
        '--force-overwrite',
        '--filename',
        outPath,
      ];

      final res = await runGphoto(
        args,
        workingDirectory: tempDir.path,
        timeout: const Duration(seconds: 20),
      );

      log('capture exit=${res.exitCode} out=${res.stdout} err=${res.stderr}');

      if (res.exitCode != 0) {
        throw StateError("Failed Capture via Gphoto2: ${res.stderr}");
      }

      final file = File(outPath);

      if (!await file.exists()) {
        throw StateError('File Capture not found $outPath');
      }

      return await file.readAsBytes();
    } finally {
      _busy = false;
      if (tempDir != null) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    _detectedPort = null;
  }

  @override
  Future<void> dispose() async {
    await disconnect();
  }
}
