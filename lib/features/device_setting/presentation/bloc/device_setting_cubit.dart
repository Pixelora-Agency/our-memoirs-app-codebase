import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_config.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_manager.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/detected_gphoto_camera.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_manager.dart';

import 'device_setting_state.dart';

class DeviceSettingCubit extends Cubit<DeviceSettingState> {
  DeviceSettingCubit(this._camera, this._printer)
    : super(const DeviceSettingState()) {
    _cameraSub = _camera.statusStream.listen(onStatus);
    onStatus(_camera.status);

    _printerSub = _printer.statusStream.listen(onPrinterStatus);
    onPrinterStatus(_printer.status);
  }

  final CameraManager _camera;
  final PrinterManager _printer;

  StreamSubscription<CameraStatus>? _cameraSub;
  StreamSubscription<PrinterStatus>? _printerSub;

  Future<void> initDevices() async {
    await Future.wait([loadCameras(), refreshPrinters()]);
  }

  void onStatus(CameraStatus s) {
    emit(
      state.copyWith(
        isInitializingCamera: s == CameraStatus.connecting,
        isCameraReady: s == CameraStatus.ready,
        cameraErrorMessage: s == CameraStatus.error ? _camera.lastError : null,
      ),
    );
  }

  void onPrinterStatus(PrinterStatus s) {
    final cfg = _printer.config ?? state.printerConfig;
    emit(
      state.copyWith(
        availablePrinters: _printer.availablePrinters,
        selectedPrinter: cfg.preferredPrinterName ?? state.selectedPrinter,
        printerConfig: cfg,
        isConnectingPrinter: s == PrinterStatus.connecting,
        isPrinterConnected: s == PrinterStatus.ready,
        printerErrorMessage: s == PrinterStatus.error
            ? _printer.lastError
            : null,
      ),
    );
  }

  Future<void> loadCameras() async {
    final cams = await availableCameras();
    emit(state.copyWith(cameras: cams));
  }

  Future<void> selectCamera(CameraDescription cam) async {
    emit(state.copyWith(selectedCamera: cam));
    final current = _camera.config ?? const CameraConfig();
    await _camera.applyConfig(current.copyWith(preferredCameraName: cam.name));
  }

  Future<void> setCameraMode(CameraConnectionMode mode) async {
    emit(state.copyWith(cameraMode: mode, gphotoErrorMessage: null));

    if (mode == CameraConnectionMode.winUsb) {
      await detectGphotoCameras();
    }

    final type = mode == CameraConnectionMode.webcam
        ? CameraSourceType.webcam
        : CameraSourceType.winUsb;

    final current = _camera.config ?? const CameraConfig();
    await _camera.applyConfig(current.copyWith(sourceType: type));
  }

  Future<void> detectGphotoCameras() async {
    emit(state.copyWith(isDetectingCameras: true, gphotoErrorMessage: null));
    try {
      final list = await (_camera as dynamic).detectCameras();
      final cameras = List<DetectedGphotoCamera>.from(list ?? const []);
      emit(
        state.copyWith(
          gphotoCameras: cameras,
          isDetectingCameras: false,
          gphotoErrorMessage: cameras.isEmpty
              ? 'Tidak ada kamera gphoto terdeteksi'
              : null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isDetectingCameras: false,
          gphotoErrorMessage: 'Gagal deteksi kamera: $e',
        ),
      );
    }
  }

  Future<void> selectGphotoCamera(DetectedGphotoCamera device) async {
    emit(state.copyWith(selectedGphotoCamera: device));
    final current = _camera.config ?? const CameraConfig();
    await _camera.applyConfig(
      current.copyWith(
        sourceType: CameraSourceType.winUsb,
        preferredCameraName: device.name,
        preferredCameraPort: device.port,
      ),
    );
  }

  Future<void> refreshPrinters() async {
    emit(state.copyWith(isConnectingPrinter: true, printerErrorMessage: null));
    try {
      final list = await _printer.scanPrinters();
      final cfg = _printer.config ?? state.printerConfig;
      final currentSelected = state.selectedPrinter ?? cfg.preferredPrinterName;
      final selected =
          (currentSelected != null && list.contains(currentSelected))
          ? currentSelected
          : (list.isNotEmpty ? list.first : null);

      emit(
        state.copyWith(
          availablePrinters: list,
          selectedPrinter: selected,
          isConnectingPrinter: false,
          printerErrorMessage: list.isEmpty
              ? 'Tidak ada printer terpasang'
              : null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isConnectingPrinter: false,
          printerErrorMessage: 'Gagal scan printer: $e',
        ),
      );
    }
  }

  Future<void> selectPrinter(String printerName) async {
    if (printerName.isEmpty) return;
    emit(
      state.copyWith(
        selectedPrinter: printerName,
        isConnectingPrinter: true,
        printerErrorMessage: null,
      ),
    );

    final current = _printer.config ?? state.printerConfig;
    await _printer.applyConfig(
      current.copyWith(preferredPrinterName: printerName),
    );
  }

  @override
  Future<void> close() {
    _cameraSub?.cancel();
    _printerSub?.cancel();
    return super.close();
  }
}
