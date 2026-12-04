import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

import 'camera_config.dart';
import 'camera_service.dart';

class FakeWinUsbCameraService implements CameraService {
  FakeWinUsbCameraService({required CameraConfig config}) : _config = config;

  CameraConfig _config;
  Uint8List? _frame;
  Timer? _timer;
  final _controller = StreamController<Uint8List>.broadcast();

  @override
  CameraConfig get config => _config;

  @override
  bool get isConnected => _frame != null;

  @override
  CameraController? get controller => null;

  @override
  Stream<Uint8List> get liveViewStream => _controller.stream;

  @override
  Future<void> connect({CameraConfig? overrideConfig}) async {
    if (overrideConfig != null) _config = overrideConfig;

    final data = await rootBundle.load('assets/images/bg.jpg');
    _frame = data.buffer.asUint8List();

    _timer?.cancel();
    _timer = Timer.periodic(_config.liveViewPollInterval, (_) {
      final f = _frame;
      if (f != null && !_controller.isClosed) _controller.add(f);
    });
  }

  @override
  Future<Uint8List> capturePhotoBytes() async {
    final f = _frame;
    if (f == null) throw StateError('Fake camera belum connect');
    return f;
  }

  @override
  Future<void> disconnect() async {
    _timer?.cancel();
    _timer = null;
    _frame = null;
  }

  @override
  Future<void> dispose() async {
    await disconnect();
    await _controller.close();
  }
}
