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
  String? lastError;
  // static const bool _simulateWinUsb = true;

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

  void setStatus(CameraStatus s) {
    _status = s;
    _statusCtrl.add(s);
    log('status: ${s.name}');
  }

  Future<void> start() async {
    final config = await _repo.load();
    await applyConfig(config, persist: false);

    if (_status == CameraStatus.error &&
        config.sourceType == CameraSourceType.winUsb) {
      log('WinUSB Failed, back to webcam');
      await applyConfig(
        config.copyWith(sourceType: CameraSourceType.webcam),
        persist: false,
      );
    }
  }

  Future<void> applyConfig(CameraConfig config, {bool persist = true}) async {
    setStatus(CameraStatus.connecting);
    lastError = null;

    try {
      if (persist) await _repo.save(config);
      if (_service == null || _config?.sourceType != config.sourceType) {
        await _service?.dispose();
        _service = buildService(config);
      }

      _config = config;
      await _service!.connect(overrideConfig: config);
      setStatus(CameraStatus.ready);
    } catch (e) {
      lastError = e.toString();
      log('error: $e');
      setStatus(CameraStatus.error);
    }
  }

  Future<List<DetectedGphotoCamera>> detectCameras() {
    final current = _service;
    final winUsb = current is WinUsbCameraService
        ? current
        : WinUsbCameraService(config: _config ?? const CameraConfig());
    return winUsb.detectCameras();
  }

  CameraService buildService(CameraConfig config) {
    switch (config.sourceType) {
      case CameraSourceType.webcam:
        return WebcamCameraService(config: config);
      case CameraSourceType.winUsb:
        // if (kDebugMode && _simulateWinUsb) {
        //   return FakeWinUsbCameraService(config: config);
        // }
        return WinUsbCameraService(config: config);
    }
  }

  Future<Uint8List> capture() {
    final s = _service;
    if (s == null || !s.isConnected) {
      throw StateError('Camera Not Ready');
    }
    return s.capturePhotoBytes();
  }

  Future<void> dispose() async {
    await _service?.dispose();
    await _statusCtrl.close();
  }
}
