import 'package:camera/camera.dart';

enum CameraSourceType { webcam, winUsb }

class CameraConfig {
  final CameraSourceType sourceType;
  final String? preferredCameraName;
  final String? preferredCameraPort;
  final ResolutionPreset resolutionPreset;
  final Duration liveViewPollInterval;

  const CameraConfig({
    this.sourceType = CameraSourceType.webcam,
    this.preferredCameraName,
    this.preferredCameraPort,
    this.resolutionPreset = ResolutionPreset.high,
    this.liveViewPollInterval = const Duration(milliseconds: 100),
  });

  CameraConfig copyWith({
    CameraSourceType? sourceType,
    Object? preferredCameraName = _sentinel,
    Object? preferredCameraPort = _sentinel,
    ResolutionPreset? resolutionPreset,
    Duration? liveViewPollInterval,
  }) {
    return CameraConfig(
      sourceType: sourceType ?? this.sourceType,
      preferredCameraName: identical(preferredCameraName, _sentinel)
          ? this.preferredCameraName
          : preferredCameraName as String?,
      preferredCameraPort: identical(preferredCameraPort, _sentinel)
          ? this.preferredCameraPort
          : preferredCameraPort as String?,
      resolutionPreset: resolutionPreset ?? this.resolutionPreset,
      liveViewPollInterval: liveViewPollInterval ?? this.liveViewPollInterval,
    );
  }
}

const Object _sentinel = Object();
