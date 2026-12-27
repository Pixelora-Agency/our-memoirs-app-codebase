import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:our_memoirs_codebase/core/utils/app_logger.dart';

import 'camera_config.dart';
import 'camera_config_repository.dart';
import 'camera_service.dart';
import 'detected_gphoto_camera.dart';
import 'webcam_camera_service.dart';
import 'winusb_camera_service.dart';

enum CameraStatus { idle, connecting, ready, error }

class CameraManager {
  CameraManager(this._repo);

  final CameraConfigRepository _repo;

  CameraService? _service;
  CameraConfig? _config;

  final _statusCtrl = StreamController<CameraStatus>.broadcast();
  CameraStatus _status = CameraStatus.idle;

  // Semua operasi hardware masuk ke antrean yang sama.
  Future<void> _queue = Future<void>.value();
  Future<void>? _disposeFuture;
  bool _closing = false;

  String? lastError;

  Stream<CameraStatus> get statusStream => _statusCtrl.stream;
  CameraStatus get status => _status;
  CameraConfig? get config => _config;
  CameraService? get service => _service;
  CameraController? get controller => _service?.controller;

  Stream<Uint8List> get liveViewStream =>
      _service?.liveViewStream ?? const Stream.empty();

  void log(String msg) {
    debugPrint('[CameraManager] $msg');
    AppLogger.log('[CameraManager] $msg');
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    if (_closing) {
      return Future<T>.error(StateError('CameraManager sedang ditutup.'));
    }

    final completer = Completer<T>();

    _queue = _queue.then((_) async {
      try {
        completer.complete(await operation());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });

    return completer.future;
  }

  void setStatus(CameraStatus status) {
    _status = status;

    if (!_statusCtrl.isClosed) {
      _statusCtrl.add(status);
    }

    log('status: ${status.name}');
  }

  Future<void> start() {
    return _enqueue(_startInternal);
  }

  Future<void> _startInternal() async {
    final config = await _repo.load();
    await _applyConfigInternal(config, persist: false);

    if (_status == CameraStatus.error &&
        config.sourceType == CameraSourceType.winUsb) {
      log('WinUSB failed, falling back to webcam');

      await _applyConfigInternal(
        config.copyWith(sourceType: CameraSourceType.webcam),
        persist: false,
      );
    }
  }

  Future<void> applyConfig(
    CameraConfig config, {
    bool persist = true,
  }) {
    return _enqueue(
      () => _applyConfigInternal(config, persist: persist),
    );
  }

  Future<void> _applyConfigInternal(
    CameraConfig config, {
    required bool persist,
  }) async {
    setStatus(CameraStatus.connecting);
    lastError = null;

    try {
      if (persist) await _repo.save(config);

      if (_service == null ||
          _config?.sourceType != config.sourceType) {
        await _service?.dispose();
        _service = buildService(config);
      }

      _config = config;
      await _service!.connect(overrideConfig: config);

      setStatus(CameraStatus.ready);
    } catch (error) {
      lastError = error.toString();
      log('error: $error');
      setStatus(CameraStatus.error);
    }
  }

  Future<List<DetectedGphotoCamera>> detectCameras() {
    return _enqueue(() async {
      final current = _service;
      final isTemporary = current is! WinUsbCameraService;

      final winUsb = isTemporary
          ? WinUsbCameraService(
              config: _config ?? const CameraConfig(),
            )
          : current as WinUsbCameraService;

      try {
        return await winUsb.detectCameras();
      } finally {
        if (isTemporary) {
          await winUsb.dispose();
        }
      }
    });
  }

  CameraService buildService(CameraConfig config) {
    switch (config.sourceType) {
      case CameraSourceType.webcam:
        return WebcamCameraService(config: config);

      case CameraSourceType.winUsb:
        return WinUsbCameraService(config: config);
    }
  }

  Future<Uint8List> capture() {
    return _enqueue(() async {
      final service = _service;

      if (service == null || !service.isConnected) {
        throw StateError('Camera Not Ready');
      }

      return service.capturePhotoBytes();
    });
  }

  Future<void> dispose() {
    if (_disposeFuture != null) return _disposeFuture!;

    _closing = true;

    _disposeFuture = _queue.then((_) async {
      try {
        await _service?.dispose();
      } catch (error, stackTrace) {
        log('dispose error: $error\n$stackTrace');
      } finally {
        _service = null;

        if (!_statusCtrl.isClosed) {
          await _statusCtrl.close();
        }

        log('CameraManager disposed');
      }
    });

    _queue = _disposeFuture!;
    return _disposeFuture!;
  }
}