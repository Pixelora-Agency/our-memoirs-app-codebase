import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';

import 'camera_config.dart';
import 'camera_service.dart';

class WebcamCameraService implements CameraService {
  WebcamCameraService({CameraConfig? config})
    : _config =
          config ?? const CameraConfig(sourceType: CameraSourceType.webcam);

  CameraConfig _config;
  CameraController? _controller;

  bool _isBusy = false;

  @override
  CameraConfig get config => _config;

  @override
  bool get isConnected =>
      _controller != null && _controller!.value.isInitialized;

  @override
  CameraController? get controller => _controller;

  @override
  Stream<Uint8List> get liveViewStream => const Stream.empty();

  String _cleanName(String rawName) =>
      rawName.split('<').first.trim().toLowerCase();

  CameraDescription? selectCamera(
    List<CameraDescription> cameras,
    String? preferredName,
  ) {
    if (cameras.isEmpty) return null;

    if (preferredName != null && preferredName.trim().isNotEmpty) {
      final cleanTarget = _cleanName(preferredName);
      for (final cam in cameras) {
        if (cam.name == preferredName || _cleanName(cam.name) == cleanTarget) {
          return cam;
        }
      }
    }
    return cameras.first;
  }

  Future<void> initController(
    CameraDescription description,
    ResolutionPreset preset,
  ) async {
    final next = CameraController(description, preset, enableAudio: false);

    await next.initialize();
    _controller = next;
  }

  @override
  Future<void> connect({CameraConfig? overrideConfig}) async {
    if (_isBusy) return;
    _isBusy = true;

    try {
      if (overrideConfig != null) {
        _config = overrideConfig;
      }

      await disconnect();

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('Camera Webcam not found at Windows!');
      }

      final selected = selectCamera(cameras, _config.preferredCameraName);
      if (selected == null) {
        throw StateError('Webcam not found or invalid');
      }

      final presetsToTry = <ResolutionPreset>[
        _config.resolutionPreset,
        if (_config.resolutionPreset != ResolutionPreset.high)
          ResolutionPreset.high,
        if (_config.resolutionPreset != ResolutionPreset.medium)
          ResolutionPreset.medium,
        if (_config.resolutionPreset != ResolutionPreset.low)
          ResolutionPreset.low,
      ];

      Object? lastError;

      for (final preset in presetsToTry) {
        try {
          await initController(selected, preset);
          return;
        } catch (e) {
          lastError = e;
          await disposeController();
        }
      }
      throw StateError('Failed to Initialize webcam: $lastError');
    } finally {
      _isBusy = false;
    }
  }

  @override
  Future<Uint8List> capturePhotoBytes() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      throw StateError('Webcam not Connected');
    }

    final file = await ctrl.takePicture();
    return file.readAsBytes();
  }

  Future<void> disposeController() async {
    final current = _controller;
    _controller = null;
    if (current != null) {
      await current.dispose();
    }
  }

  @override
  Future<void> disconnect() async {
    await disposeController();
  }

  @override
  Future<void> dispose() async {
    await disconnect();
  }
}
