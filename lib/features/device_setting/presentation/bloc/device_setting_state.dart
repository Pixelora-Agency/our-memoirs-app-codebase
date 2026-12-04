import 'package:camera/camera.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/detected_gphoto_camera.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_config.dart';

part 'device_setting_state.freezed.dart';

enum CameraConnectionMode { webcam, winUsb }

@freezed
abstract class DeviceSettingState with _$DeviceSettingState {
  const factory DeviceSettingState({
    @Default(0) int activeTabIndex,

    @Default(CameraConnectionMode.webcam) CameraConnectionMode cameraMode,
    @Default([]) List<CameraDescription> cameras,
    CameraDescription? selectedCamera,
    @Default(false) bool isCameraReady,
    @Default(false) bool isInitializingCamera,
    String? cameraErrorMessage,

    @Default([]) List<String> availablePrinters,
    String? selectedPrinter,
    @Default(PrinterConfig()) PrinterConfig printerConfig,
    @Default(false) bool isPrinterConnected,
    @Default(false) bool isConnectingPrinter,
    String? printerErrorMessage,

    @Default([]) List<DetectedGphotoCamera> gphotoCameras,
    DetectedGphotoCamera? selectedGphotoCamera,
    @Default(false) bool isDetectingCameras,
    String? gphotoErrorMessage,
  }) = _DeviceSettingState;
}
