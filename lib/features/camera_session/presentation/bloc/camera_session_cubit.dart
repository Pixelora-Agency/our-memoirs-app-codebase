import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_config.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_manager.dart';
import 'package:our_memoirs_codebase/core/session/session_cubit.dart';
import 'package:our_memoirs_codebase/core/utils/crop_photo_ratio.dart';
import 'package:our_memoirs_codebase/core/utils/photo_path.dart';
import 'package:our_memoirs_codebase/features/camera_session/data/upload_photo_service.dart';
import 'package:our_memoirs_codebase/features/frame_selection/models/frame_models.dart';

import 'camera_session_state.dart';

class CameraSessionCubit extends Cubit<CameraSessionState> {
  CameraSessionCubit(this.cameraManager, this.sessionCubit)
    : super(const CameraSessionState.initial());

  CameraController? get _activeController => cameraManager.controller;

  Timer? prepareTimer;

  Timer? cameraSessionTimer;
  final SessionCubit sessionCubit;

  FrameModel? currentFrame;
  static const String uploadUrlKey = 'upload_url';

  bool _isPreparing = false;
  bool _isWinUsb = false;
  String _activeCameraName = 'External Camera';
  final UploadPhotoDatabase servicePhoto = UploadPhotoDatabase();
  final UploadPhotoRepo serviceRepo = UploadPhotoRepo();

  final AudioPlayer? audioPlayer = AudioPlayer();

  final CameraManager cameraManager;

  void initialPrepare(FrameModel frame) async {
    if (_isPreparing) return;
    _isPreparing = true;

    currentFrame = frame;

    emit(const CameraSessionState.loading());

    try {
      CameraStatus currentStatus = cameraManager.status;
      if (currentStatus == CameraStatus.connecting) {
        currentStatus = await cameraManager.statusStream
            .firstWhere((s) => s != CameraStatus.connecting)
            .timeout(
              const Duration(seconds: 35),
              onTimeout: () => cameraManager.status,
            );
      }

      if (currentStatus != CameraStatus.ready) {
        emit(
          CameraSessionState.error(
            cameraManager.lastError ?? 'Camera initialization timed out. Check the USB connection and try again.',
          ),
        );
        return;
      }

      final cfg = cameraManager.config ?? const CameraConfig();
      final isWinUsb = cfg.sourceType == CameraSourceType.winUsb;
      final ctrl = isWinUsb ? null : cameraManager.controller;

      if (!isWinUsb && (ctrl == null || !ctrl.value.isInitialized)) {
        emit(const CameraSessionState.error('Camera  not found'));
        return;
      }

      _isWinUsb = isWinUsb;
      _activeCameraName =
          cfg.preferredCameraName ??
          ctrl?.description.name ??
          (isWinUsb ? 'WinUSB Camera' : 'Webcam');

      if (isClosed) return;

      emit(
        CameraSessionState.initial(
          prepareSeconds: 10,
          frameName: currentFrame?.name,
          controller: ctrl,
          isWinUsb: isWinUsb,
        ),
      );

      startPrepareCountdown();
    } catch (e) {
      debugPrint('Error prepare session: $e');
      if (!isClosed) {
        emit(const CameraSessionState.error('Failed Connect Camera'));
      }
    } finally {
      _isPreparing = false;
    }
  }

  void startPrepareCountdown() {
    int seconds = 10;

    prepareTimer?.cancel();

    prepareTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }

      if (seconds > 0) {
        seconds--;

        state.maybeMap(
          initial: (s) => emit(s.copyWith(prepareSeconds: seconds)),

          orElse: () {},
        );
      } else {
        timer.cancel();
        final frame = currentFrame;
        if (frame == null) return;
        final ctrl = _isWinUsb ? null : _activeController;

        emit(
          CameraSessionState.ready(
            controller: ctrl,
            isWinUsb: _isWinUsb,
            cameraName: _activeCameraName,
            frameConfig: frame,
            totalSlots: frame.slotCount,
          ),
        );

        startSlotCountdown();
      }
    });
  }

  void skipAndStart() {
    prepareTimer?.cancel();

    final frame = currentFrame;
    if (frame == null) return;
    final ctrl = _isWinUsb ? null : _activeController;

    emit(
      CameraSessionState.ready(
        controller: ctrl,
        isWinUsb: _isWinUsb,
        cameraName: _activeCameraName,
        frameConfig: frame,
        totalSlots: frame.slotCount,
      ),
    );

    startSlotCountdown();
  }

  void startSlotCountdown() {
    cameraSessionTimer?.cancel();

    state.maybeMap(
      ready: (currentState) {
        int countdown = 10;

        emit(currentState.copyWith(slotCountdown: countdown));

        cameraSessionTimer = Timer.periodic(const Duration(seconds: 1), (
          timer,
        ) async {
          if (isClosed) {
            timer.cancel();
            return;
          }

          if (countdown > 1) {
            countdown--;
            state.maybeMap(
              ready: (latestReady) {
                emit(latestReady.copyWith(slotCountdown: countdown));
              },
              orElse: () {},
            );
          } else {
            timer.cancel();
            await takePictureForCurrentSlot();
          }
        });
      },
      orElse: () {},
    );
  }

  Future<void> takePictureForCurrentSlot() async {
    final currentState = state.maybeMap(ready: (s) => s, orElse: () => null);
    if (currentState == null || currentState.isTakingPicture) return;

    emit(currentState.copyWith(isTakingPicture: true, errorMessage: null));

    final bool isWinUsb = currentState.isWinUsb || _isWinUsb;
    final CameraController? ctrl = isWinUsb
        ? null
        : (currentState.controller ?? _activeController);

    if (!isWinUsb && (ctrl == null || !ctrl.value.isInitialized)) {
      emit(
        currentState.copyWith(
          isTakingPicture: false,
          slotCountdown: 0,
          errorMessage: 'Camera is not initialized. Please reconnect.',
        ),
      );
      return;
    }

    emit(currentState.copyWith(isTakingPicture: true));

    try {
      try {
        await audioPlayer?.play(AssetSource('audio/camera-shutter.mp3'));
      } catch (error) {
        debugPrint('[CameraSession] Shutter sound unavailable: $error');
      }

      final String savePath = await getCachePhotoPath();

      if (isWinUsb) {
        final Uint8List winUsbBytes = await cameraManager.capture();
        if (isClosed) return;
        await File(savePath).writeAsBytes(winUsbBytes, flush: true);
      } else {
        final XFile rawImage = await ctrl!.takePicture();
        if (isClosed) return;
        await rawImage.saveTo(savePath);
      }

      if (isClosed) return;

      final slot = currentState
          .frameConfig
          .photoPositions[currentState.currentSlotIndex];

      final slotRatio = slot.width / slot.height;

      await cropToAspectRatio(savePath, slotRatio);

      final bytes = await File(savePath).readAsBytes();
      sessionCubit.replacePendingImageAt(currentState.currentSlotIndex, bytes);
      final updatePhotos = List<XFile?>.from(currentState.capturedPhotos);

      if (currentState.currentSlotIndex < updatePhotos.length) {
        updatePhotos[currentState.currentSlotIndex] = XFile(savePath);
      } else {
        updatePhotos.add(XFile(savePath));
      }

      final int nextIndex = currentState.currentSlotIndex + 1;

      state.maybeMap(
        ready: (s) {
          if (s.chanceRetake == 0 && nextIndex < s.totalSlots) {
            emit(
              s.copyWith(
                capturedPhotos: updatePhotos,

                currentSlotIndex: nextIndex,

                isTakingPicture: false,

                slotCountdown: 10,
              ),
            );

            startSlotCountdown();
          } else {
            emit(
              s.copyWith(
                capturedPhotos: updatePhotos,

                isTakingPicture: false,

                chanceRetake: s.chanceRetake == 1 ? 2 : 0,
              ),
            );

            debugPrint("🎉 Done, to fill the frame");
          }
        },

        orElse: () {},
      );
    } catch (e, stackTrace) {
      debugPrint('[CameraSession] Capture failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      state.maybeMap(
        ready: (s) {
          emit(
            s.copyWith(
              isTakingPicture: false,
              slotCountdown: 0,
              errorMessage: 'Capture failed: $e',
            ),
          );
        },
        orElse: () {},
      );
    }
  }

  void retakePhotoAt(int index) {
    state.maybeMap(
      ready: (currentState) {
        if (currentState.chanceRetake >= 2) return;

        cameraSessionTimer?.cancel();

        emit(
          currentState.copyWith(
            currentSlotIndex: index,

            slotCountdown: 10,

            chanceRetake: 1,
          ),
        );

        startSlotCountdown();
      },

      orElse: () {},
    );
  }

  void gotPrintPreview() {
    state.maybeMap(
      ready: (currentState) {
        cameraSessionTimer?.cancel();

        if (audioPlayer != null) {
          try {
            audioPlayer!.stop();
          } catch (e) {
            debugPrint("Audio Player already disposed or not ready");
          }

          emit(
            CameraSessionState.print(
              frameConfig: currentState.frameConfig,

              capturedPhotos: currentState.capturedPhotos,

              mirrorImg: false,
            ),
          );
        }
      },

      orElse: () {},
    );
  }

  void toggleMirrorImage() {
    state.maybeMap(
      print: (printState) {
        emit(printState.copyWith(mirrorImg: !printState.mirrorImg));
      },

      orElse: () {},
    );
  }

  @override
  Future<void> close() async {
    prepareTimer?.cancel();

    cameraSessionTimer?.cancel();

    await audioPlayer?.dispose();

    return super.close();
  }

  Future<void> reconnectCamera() async {
    final currentState = state.maybeMap(ready: (s) => s, orElse: () => null);

    if (currentState == null || currentState.isReconnecting) return;

    final config = cameraManager.config;
    if (config == null) return;

    cameraSessionTimer?.cancel();

    emit(
      currentState.copyWith(
        isReconnecting: true,
        errorMessage: null,
        slotCountdown: 0,
      ),
    );

    try {
      await cameraManager.applyConfig(config);

      if (isClosed) return;

      if (cameraManager.status != CameraStatus.ready) {
        throw StateError(cameraManager.lastError ?? 'Camera reconnect failed.');
      }

      state.maybeMap(
        ready: (s) {
          emit(
            s.copyWith(
              isReconnecting: false,
              errorMessage: null,
              controller: cameraManager.controller,
            ),
          );
        },
        orElse: () {},
      );

      startSlotCountdown();
    } catch (e) {
      if (isClosed) return;

      state.maybeMap(
        ready: (s) {
          emit(
            s.copyWith(
              isReconnecting: false,
              errorMessage: 'Reconnect failed: $e',
              slotCountdown: 0,
            ),
          );
        },
        orElse: () {},
      );
    }
  }
}
