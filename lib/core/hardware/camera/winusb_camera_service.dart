import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:our_memoirs_codebase/core/utils/app_logger.dart';

import 'camera_config.dart';
import 'camera_service.dart';
import 'detected_gphoto_camera.dart';


class _GphotoProcessStopException implements Exception {
  final String message;

  const _GphotoProcessStopException(this.message);

  @override
  String toString() => message;
}


class WinUsbCameraService implements CameraService {
  WinUsbCameraService({required this.config, this.simulatedAutoDetectOutput});

  @override
  CameraConfig config;

  final String? simulatedAutoDetectOutput;

  String? _exePath;
  String? _detectedPort;
  List<DetectedGphotoCamera> _detectedCameras = [];

  bool _connected = false;
  bool _busy = false;
  bool _liveRunning = false;
  int _liveGeneration = 0;

  Process? _previewProcess;
  Future<void>? _previewTask;
  final StreamController<Uint8List> _liveCtrl =
      StreamController<Uint8List>.broadcast();

  static const Duration _frameInterval = Duration(milliseconds: 100);
  static const Duration _firstFrameTimeout = Duration(seconds: 25);
  static const int _maxJpegBytes = 16 * 1024 * 1024;
  bool _validatingFrame = false;
  Future<void>? _frameValidationTask;

  @override
  bool get isConnected => _connected;

  @override
  CameraController? get controller => null;

  @override
  Stream<Uint8List> get liveViewStream => _liveCtrl.stream;

  void log(String message) => AppLogger.log('[Gphoto] $message');

  bool _isValidJpeg(Uint8List bytes) =>
      bytes.length >= 2048 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[bytes.length - 2] == 0xFF &&
      bytes[bytes.length - 1] == 0xD9;

  bool _hasPtpError(ProcessResult result) {
    final output = '${result.stdout}\n${result.stderr}'.toLowerCase();

    const errors = [
      'ptp timeout',
      'could not capture image',
      'error: could not capture',
      'timeout reading from or writing to the port',
      'usb device not responding',
    ];

    return errors.any(output.contains);
  }


  bool _reportedTextModeFix = false;
  int _invalidFrameCount = 0;

  Future<bool> _canDecode(Uint8List bytes) async {
    if (!_isValidJpeg(bytes)) return false;

    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final valid = frame.image.width > 0 && frame.image.height > 0;
      frame.image.dispose();
      return valid;
    } catch (_) {
      return false;
    } finally {
      codec?.dispose();
    }
  }

  // Beberapa build gphoto2 Windows menulis stdout dalam text mode:
  // setiap byte LF (0x0A) diubah menjadi CRLF (0x0D 0x0A).
  // Coba JPEG asli terlebih dahulu; normalisasi hanya jika decoder menolaknya.
  Future<Uint8List?> _validatedJpeg(Uint8List bytes) async {
    if (await _canDecode(bytes)) return bytes;

    final normalized = BytesBuilder(copy: false);
    for (var i = 0; i < bytes.length; i++) {
      if (bytes[i] == 0x0D &&
          i + 1 < bytes.length &&
          bytes[i + 1] == 0x0A) {
        normalized.addByte(0x0A);
        i++;
      } else {
        normalized.addByte(bytes[i]);
      }
    }

    final repaired = normalized.takeBytes();
    if (repaired.length != bytes.length && await _canDecode(repaired)) {
      if (!_reportedTextModeFix) {
        _reportedTextModeFix = true;
        log('Detected Windows stdout CRLF conversion; JPEG frames repaired.');
      }
      return repaired;
    }

    _invalidFrameCount++;
    if (_invalidFrameCount <= 5 || _invalidFrameCount % 100 == 0) {
      log('Discard invalid JPEG (${bytes.length} bytes), '
          'total=$_invalidFrameCount');
    }
    return null;
  }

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
    env['PATH'] = '$baseDir;${env['PATH'] ?? ''}';
    return env;
  }

  Future<ProcessResult> runGphoto(
    List<String> args, {
    String? workingDirectory,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final exe = _exePath ?? findExe();
    if (exe == null) throw StateError('gphoto2.exe tidak ditemukan');
    _exePath = exe;

    log('run: gphoto2 ${args.join(' ')}');

    final process = await Process.start(
      exe,
      args,
      workingDirectory: workingDirectory ?? File(exe).parent.path,
      environment: buildEnv(exe),
    );

    final stdoutFuture = process.stdout.transform(systemEncoding.decoder).join();
    final stderrFuture = process.stderr.transform(systemEncoding.decoder).join();

    try {
      final exitCode = await process.exitCode.timeout(timeout);
      final stdout = await stdoutFuture;
      final stderr = await stderrFuture;

      log('gphoto2 exit=$exitCode, pid=${process.pid}');
      if (stdout.isNotEmpty) log('gphoto2 stdout: $stdout');
      if (stderr.isNotEmpty) log('gphoto2 stderr: $stderr');

      return ProcessResult(process.pid, exitCode, stdout, stderr);
    } on TimeoutException {
      log('gphoto2 timeout; terminating pid=${process.pid}');

      process.kill();

      try {
        await process.exitCode.timeout(
          const Duration(seconds: 5),
        );
      } on TimeoutException {
        log('Cannot stop gphoto2 pid=${process.pid}');

        throw _GphotoProcessStopException(
          'gphoto2 process ${process.pid} gagal dihentikan. '
          'Capture berikutnya dibatalkan.',
        );
      }

      log('gphoto2 process ${process.pid} terminated');

      throw TimeoutException(
        'gphoto2 timeout (${timeout.inSeconds}s)',
      );
    }

  }

  Future<List<DetectedGphotoCamera>> detectCameras({
    String? simulatedOutput,
  }) async {
    final simulated = simulatedOutput ?? simulatedAutoDetectOutput;
    if (simulated != null) return parseAutoDetectOutput(simulated);

    if (_liveRunning || _busy) {
      return List.unmodifiable(_detectedCameras);
    }

    final exe = _exePath ?? findExe();
    if (exe == null) throw StateError('gphoto2.exe tidak ditemukan');
    _exePath = exe;

    // Deteksi kosong sesaat dapat terjadi ketika perangkat USB/PTP baru pulih.
    // Retry dibatasi, bukan loop tanpa akhir.
    for (var attempt = 1; attempt <= 3; attempt++) {
      final result = await runGphoto(
        ['--auto-detect'],
        timeout: const Duration(seconds: 15),
      );

      if (result.exitCode != 0) {
        throw StateError(
          'gphoto2 --auto-detect gagal (exit=${result.exitCode}): '
          '${result.stderr}',
        );
      }

      final cameras = parseAutoDetectOutput(result.stdout.toString());
      _detectedCameras = cameras;
      log('Detected ${cameras.length} camera(s), attempt $attempt/3: $cameras');

      if (cameras.isNotEmpty) {
        return List.unmodifiable(cameras);
      }

      if (attempt < 3) {
        await Future.delayed(Duration(milliseconds: 800 * attempt));
      }
    }

    return const [];
  }

  @override
  Future<void> connect({CameraConfig? overrideConfig}) async {
    if (overrideConfig != null) config = overrideConfig;
    await disconnect();

    final cameras = await detectCameras();
    if (cameras.isEmpty) {
      throw StateError(
        'Kamera tidak ditemukan setelah 3 percobaan. Periksa koneksi USB, '
        'driver WinUSB, mode kamera, dan aplikasi lain yang memakai kamera.',
      );
    }

    final preferredPort = config.preferredCameraPort;
    final preferredName = config.preferredCameraName;
    final selected = cameras.firstWhere(
      (camera) =>
          (preferredPort != null && camera.port == preferredPort) ||
          (preferredName != null &&
              (camera.name == preferredName || camera.port == preferredName)),
      orElse: () => cameras.first,
    );

    _detectedPort = selected.port;
    _connected = true;
    log('Selected ${selected.name} at ${selected.port}');

    if (simulatedAutoDetectOutput == null) {
      try {
        await startLiveView();
      } catch (_) {
        _connected = false;
        await stopLiveView();
        rethrow;
      }
    }
  }

  Future<void> startLiveView() async {
    if (!_connected || _liveRunning || _busy ||
        simulatedAutoDetectOutput != null) {
      return;
    }

    final exe = _exePath ?? findExe();
    if (exe == null) throw StateError('gphoto2.exe tidak ditemukan');
    _exePath = exe;

    _liveRunning = true;
    final generation = ++_liveGeneration;
    final firstFrame = Completer<void>();

    final task = _runMovieStream(generation, firstFrame);
    _previewTask = task;

    try {
      await firstFrame.future.timeout(_firstFrameTimeout);
      log('Live preview ready (JPEG frame received, max 10 FPS)');
    } on TimeoutException {
      await stopLiveView();
      throw TimeoutException(
        'Kamera terdeteksi, tetapi tidak mengirim frame live preview '
        'dalam ${_firstFrameTimeout.inSeconds} detik.',
      );
    } catch (_) {
      await stopLiveView();
      rethrow;
    }
  }

  Future<void> _emitDecodedFrame(
    Uint8List frame,
    int generation,
    Completer<void> firstFrame, {
    required void Function() onAccepted,
  }) async {
    final validFrame = await _validatedJpeg(frame);
    if (validFrame == null ||
        generation != _liveGeneration ||
        !_liveRunning ||
        _liveCtrl.isClosed) {
      return;
    }

    onAccepted();
    _liveCtrl.add(validFrame);
    if (!firstFrame.isCompleted) firstFrame.complete();
  }

  Future<void> _runMovieStream(
    int generation,
    Completer<void> firstFrame,
  ) async {
    Process? process;
    var frameCount = 0;
    var lastEmitMs = -1000;
    var inFrame = false;
    var previousByte = -1;
    final frameBuffer = BytesBuilder(copy: false);
    final stopwatch = Stopwatch()..start();

    try {
      final exe = _exePath!;
      final args = <String>[
        if (_detectedPort != null) ...['--port', _detectedPort!],
        '--capture-movie',
        '--stdout',
      ];

      log('live stream start: gphoto2 ${args.join(' ')}');
      process = await Process.start(
        exe,
        args,
        workingDirectory: File(exe).parent.path,
        environment: buildEnv(exe),
      );

      if (!_liveRunning || generation != _liveGeneration) {
        process.kill();
        return;
      }
      _previewProcess = process;

      final stdoutDone = Completer<void>();
      final stderrDone = Completer<void>();

      process.stdout.listen(
        (chunk) {
          for (final byte in chunk) {
            if (!inFrame) {
              if (previousByte == 0xFF && byte == 0xD8) {
                inFrame = true;
                frameBuffer.clear();
                frameBuffer.addByte(0xFF);
                frameBuffer.addByte(0xD8);
              }
            } else {
              frameBuffer.addByte(byte);

              if (frameBuffer.length > _maxJpegBytes) {
                frameBuffer.clear();
                inFrame = false;
              } else if (previousByte == 0xFF && byte == 0xD9) {
                inFrame = false;
                final frame = frameBuffer.takeBytes();
                final elapsedMs = stopwatch.elapsedMilliseconds;

                if (elapsedMs - lastEmitMs >=
                        _frameInterval.inMilliseconds &&
                    generation == _liveGeneration &&
                    !_liveCtrl.isClosed &&
                    !_validatingFrame) {
                  lastEmitMs = elapsedMs;
                  _validatingFrame = true;
                  late final Future<void> validation;
                  validation = _emitDecodedFrame(
                    frame,
                    generation,
                    firstFrame,
                    onAccepted: () => frameCount++,
                  ).whenComplete(() {
                    _validatingFrame = false;
                    if (identical(_frameValidationTask, validation)) {
                      _frameValidationTask = null;
                    }
                  });
                  _frameValidationTask = validation;
                  unawaited(validation);
                }
              }
            }
            previousByte = byte;
          }
        },
        onError: (Object error, StackTrace stack) {
          log('live stream stdout error: $error');
        },
        onDone: () {
          if (!stdoutDone.isCompleted) stdoutDone.complete();
        },
        cancelOnError: false,
      );

      process.stderr
          .transform(systemEncoding.decoder)
          .listen(
            (text) {
              final message = text.trim();
              if (message.isNotEmpty) log('live stderr: $message');
            },
            onError: (Object error) => log('live stderr error: $error'),
            onDone: () {
              if (!stderrDone.isCompleted) stderrDone.complete();
            },
            cancelOnError: false,
          );

      final exitCode = await process.exitCode;
      await Future.wait([stdoutDone.future, stderrDone.future]);
      final pendingValidation = _frameValidationTask;
      if (pendingValidation != null) {
        await pendingValidation;
      }

      if (frameCount == 0 && !firstFrame.isCompleted) {
        firstFrame.completeError(
          StateError(
            'gphoto2 --capture-movie berhenti tanpa mengirim JPEG '
            '(exit=$exitCode).',
          ),
        );
      } else if (frameCount > 0 && generation == _liveGeneration &&
          _liveRunning) {
        if (!_liveCtrl.isClosed) {
          _liveCtrl.addError(
            StateError('Live preview process berhenti (exit=$exitCode).'),
          );
        }
      }

      log('live stream exit=$exitCode, validFrames=$frameCount');
    } catch (error, stack) {
      log('live stream failed: $error');
      if (!firstFrame.isCompleted) {
        firstFrame.completeError(error, stack);
      } else if (!_liveCtrl.isClosed) {
        _liveCtrl.addError(error, stack);
      }
    } finally {
      if (identical(_previewProcess, process)) _previewProcess = null;
      if (generation == _liveGeneration) {
        _liveRunning = false;
        _previewTask = null;
        _validatingFrame = false;
        _frameValidationTask = null;
      }
    }
  }

  Future<void> stopLiveView() async {
    _liveGeneration++;
    _liveRunning = false;

    final process = _previewProcess;
    final task = _previewTask;

    if (process != null) {
      log('Stopping live view pid=${process.pid}');
      process.kill();

      try {
        await process.exitCode.timeout(const Duration(seconds: 5));
      } on TimeoutException {
        log('Live view did not stop in 5 seconds');

        process.kill();

        // Jangan lanjut capture jika proses belum dipastikan berhenti.
        await process.exitCode.timeout(const Duration(seconds: 2));
      }
    }

    if (task != null) {
      await task.timeout(const Duration(seconds: 5));
    }

    if (identical(_previewProcess, process)) {
      _previewProcess = null;
    }

    if (identical(_previewTask, task)) {
      _previewTask = null;
    }

    log('Live view fully stopped');
  }

  @override
  Future<Uint8List> capturePhotoBytes() async {
    if (!_connected) {
      throw StateError('Kamera belum terhubung');
    }

    if (_busy) {
      throw StateError('Kamera sedang digunakan');
    }

    _busy = true;

    final restartPreview =
        _connected && simulatedAutoDetectOutput == null;

    Directory? tempDir;
    var captureSucceeded = false;

    try {
      if (simulatedAutoDetectOutput != null) {
        throw StateError('Kamera simulasi tidak mendukung capture.');
      }

      log('Capture sequence started');

      // Hentikan live view sebelum mengakses kamera.
      await stopLiveView();

      await Future.delayed(const Duration(milliseconds: 500));

      tempDir = await Directory.systemTemp.createTemp(
        'our_memoirs_capture_',
      );

      Future<Uint8List> captureOnce(int attempt) async {
        final result = await runGphoto(
          [
            if (_detectedPort != null) ...[
              '--port',
              _detectedPort!,
            ],
            '--capture-image-and-download',
            '--force-overwrite',
            '--filename',
            '${tempDir!.path}\\capture_$attempt.%C',
          ],
          workingDirectory: tempDir.path,
          timeout: const Duration(seconds: 30),
        );

        log(
          'Capture attempt $attempt: exit=${result.exitCode}',
        );

        if (_hasPtpError(result)) {
          throw StateError(
            'PTP error: ${result.stderr}',
          );
        }

        if (result.exitCode != 0) {
          throw StateError(
            'Capture failed (exit=${result.exitCode}): '
            '${result.stderr}',
          );
        }

        final files = await tempDir!
            .list()
            .where((entity) => entity is File)
            .cast<File>()
            .where((file) {
              final name = file.uri.pathSegments.last.toLowerCase();

              return name.startsWith('capture_$attempt.') &&
                  (name.endsWith('.jpg') ||
                      name.endsWith('.jpeg'));
            })
            .toList();

        if (files.isEmpty) {
          throw StateError(
            'Capture attempt $attempt tidak menghasilkan JPEG.',
          );
        }

        final bytes = await files.first.readAsBytes();

        if (!await _canDecode(bytes)) {
          throw StateError(
            'JPEG capture attempt $attempt tidak valid.',
          );
        }

        return bytes;
      }

      Uint8List? capturedBytes;

      for (var attempt = 1; attempt <= 2; attempt++) {
        try {
          log('Starting capture attempt $attempt/2');

          capturedBytes = await captureOnce(attempt);
          break;
        } on _GphotoProcessStopException {
          // Jangan retry jika proses sebelumnya belum berhenti.
          rethrow;
        } catch (error, stackTrace) {
          log('Capture attempt $attempt failed: $error');

          if (attempt == 2) {
            Error.throwWithStackTrace(error, stackTrace);
          }

          log('Waiting 3 seconds before retry');

          await Future.delayed(const Duration(seconds: 3));
        }
      }

      if (capturedBytes == null) {
        throw StateError('Capture gagal setelah 2 percobaan.');
      }

      log('Capture success: ${capturedBytes.length} bytes');

      captureSucceeded = true;
      return capturedBytes;
    } finally {
      if (tempDir != null) {
        try {
          await tempDir.delete(recursive: true);
        } catch (error) {
          log('Temp cleanup failed: $error');
        }
      }

      _busy = false;

      if (restartPreview && _connected && captureSucceeded) {
        try {
          await startLiveView();
        } catch (error) {
          log('Live preview restart failed: $error');
        }
      }

      log(
        'Capture sequence finished: '
        'success=$captureSucceeded',
      );
    }
  }


  @override
  Future<void> disconnect() async {
    await stopLiveView();
    _connected = false;
    _detectedPort = null;
    _detectedCameras = [];
  }

  @override
  Future<void> dispose() async {
    await disconnect();
    await _liveCtrl.close();
  }
}
