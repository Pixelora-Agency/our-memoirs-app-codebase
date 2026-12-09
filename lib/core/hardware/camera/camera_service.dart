import 'dart:typed_data';

import 'package:camera/camera.dart';

import 'camera_config.dart';

abstract class CameraService {
  CameraConfig get config;
  bool get isConnected;

  CameraController? get controller;
  Stream<Uint8List> get liveViewStream;

  Future<void> connect({CameraConfig? overrideConfig});
  Future<Uint8List> capturePhotoBytes();
  Future<void> disconnect();
  Future<void> dispose();
}
