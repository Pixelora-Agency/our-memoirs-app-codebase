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
  final _liveCtrl = StreamController<Uint8List>.broadcast();

  Process? _liveProc;
  bool _liveRunning = false;
  int _liveGen = 0;

  @override
  bool get isConnected => _connected;

  @override
  CameraController? get controller => null;

  @override
  Stream<Uint8List> get liveViewStream => _liveCtrl.stream;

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

    log('run: gphoto2 ${args.join(' ')}');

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
          'Camera not found at gphoto2 --auto-detect.'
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
      unawaited(startLiveView());
    } catch (e) {
      log('Failed to Connect: $e');
      await disconnect();
      rethrow;
    }
  }

  Future<void> startLiveView() async {
    if (_liveRunning || !_connected || simulatedAutoDetectOutput != null) {
      return;
    }

    final exe = _exePath ?? findExe();
    if (exe == null) return;
    _exePath = exe;

    _liveRunning = true;
    final gen = ++_liveGen;

    final args = <String>[
      if (_detectedPort != null) ...['--port', _detectedPort!],
      '--capture-movie',
      '--stdout',
    ];

    log('live view start: gphoto2 ${args.join(' ')}');

    try {
      final proc = await Process.start(
        exe,
        args,
        workingDirectory: File(exe).parent.path,
        environment: buildEnv(exe),
      );

      // Kalau selama menunggu ada stop, proses ini tidak dibutuhkan lagi
      if (gen != _liveGen || !_connected) {
        log('live view dibatalkan sebelum jalan');
        proc.kill();
        return;
      }

      _liveProc = proc;

      final buf = BytesBuilder(copy: false);
      final sw = Stopwatch()..start();
      var lastEmit = 0;
      var inFrame = false;
      var prev = 0;

      proc.stdout.listen((chunk) {
        for (final b in chunk) {
          if (!inFrame) {
            if (prev == 0xFF && b == 0xD8) {
              inFrame = true;
              buf.clear();
              buf.addByte(0xFF);
              buf.addByte(0xD8);
            }
          } else {
            buf.addByte(b);
            if (prev == 0xFF && b == 0xD9) {
              inFrame = false;
              final frame = buf.takeBytes();
              final now = sw.elapsedMilliseconds;
              if (now - lastEmit >= 66 && !_liveCtrl.isClosed) {
                lastEmit = now;
                _liveCtrl.add(frame);
              }
            }
          }
          prev = b;
        }
      });

      proc.stderr.transform(utf8.decoder).listen((e) => log('live err: $e'));

      unawaited(
        proc.exitCode.then((code) {
          log('live view exit=$code');
          if (identical(_liveProc, proc)) {
            _liveProc = null;
            _liveRunning = false;
          }
        }),
      );
    } catch (e) {
      if (gen == _liveGen) {
        _liveRunning = false;
        _liveProc = null;
      }
      log('live view failed: $e');
    }
  }

  Future<void> stopLiveView() async {
    _liveGen++; // batalkan start yang masih menunggu Process.start
    final p = _liveProc;
    _liveRunning = false;
    if (p == null) return;
    _liveProc = null;
    p.kill();
    try {
      await p.exitCode.timeout(const Duration(seconds: 3));
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 1000));
    log('live view stopped');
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
    final hadLiveView = _liveRunning;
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

      // USB hanya boleh dipegang satu proses gphoto2
      await stopLiveView();

      tempDir = await Directory.systemTemp.createTemp('our_memoirs_cap_');
      // %C = ekstensi asli, jadi .jpg dan .cr3 tidak saling menimpa
      final base = '${tempDir.path}\\captured';

      final args = <String>[
        if (_detectedPort != null) ...['--port', _detectedPort!],
        '--capture-image-and-download',
        '--force-overwrite',
        '--filename',
        '$base.%C',
      ];

      final res = await runGphoto(
        args,
        workingDirectory: tempDir.path,
        timeout: const Duration(seconds: 20),
      );

      log('capture exit=${res.exitCode} out=${res.stdout} err=${res.stderr}');

      if (res.exitCode != 0) {
        throw StateError('Failed Capture via Gphoto2: ${res.stderr}');
      }

      final files = tempDir.listSync().whereType<File>().toList();
      final jpg = files.firstWhere(
        (f) {
          final p = f.path.toLowerCase();
          return p.endsWith('.jpg') || p.endsWith('.jpeg');
        },
        orElse: () => throw StateError(
          'JPEG tidak ditemukan: ${files.map((f) => f.path).join(', ')}',
        ),
      );

      return await jpg.readAsBytes();
    } finally {
      _busy = false;
      if (tempDir != null) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
      if (hadLiveView && _connected) {
        unawaited(startLiveView());
      }
    }
  }

  @override
  Future<void> disconnect() async {
    await stopLiveView();
    _connected = false;
    _detectedPort = null;
  }

  @override
  Future<void> dispose() async {
    await disconnect();
    await _liveCtrl.close();
  }
}
