import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/constants/app_typo.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_manager.dart';
import 'package:our_memoirs_codebase/core/utils/format_time.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_button.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/stable_camera_preview.dart';
import 'package:our_memoirs_codebase/features/frame_selection/models/frame_models.dart';
import 'package:our_memoirs_codebase/features/frame_selection/presentation/widgets/frame_preview.dart';

class CameraSessionView extends StatelessWidget {
  final CameraController? controller;
  final FrameModel frameConfig;
  final int slotCountdown;
  final int currentSlotIndex;
  final int totalSlots;
  final List<XFile?> capturedPhotos;
  final bool isTakingPicture;
  final int chanceRetake;
  final VoidCallback? onCapturePressed;
  final VoidCallback? onPrintPreview;
  final Function(int index)? onSlotTapped;
  final bool isWinUsb;
  final String? errorMessage;
  final bool isReconnecting;
  final VoidCallback? onReconnect;
  final VoidCallback? onBack;

  const CameraSessionView({
    super.key,
    this.controller,
    required this.frameConfig,
    required this.slotCountdown,
    required this.currentSlotIndex,
    required this.totalSlots,
    required this.capturedPhotos,
    required this.isTakingPicture,
    required this.chanceRetake,
    required this.isWinUsb,
    this.onPrintPreview,
    this.onSlotTapped,
    this.onCapturePressed,
    this.errorMessage,
    this.isReconnecting = false,
    this.onReconnect,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final CameraController? ctrl = controller;
    final bool hasWebcam =
        !isWinUsb && ctrl != null && ctrl.value.isInitialized;
    final double aspectRatio = hasWebcam && ctrl.value.aspectRatio > 0
        ? ctrl.value.aspectRatio
        : 16 / 9;
    final bool isLandscape =
        frameConfig.orientation == FrameOrientation.landscape;
    final int filledPhotosCount = capturedPhotos
        .where((photo) => photo != null)
        .length;
    final bool afterTakePhoto =
        (filledPhotosCount < totalSlots) || chanceRetake == 1;

    final List<String> imagePaths = capturedPhotos
        .where((photo) => photo != null)
        .map((photo) => photo!.path)
        .toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: Colors.black),

          Container(color: Colors.black.withValues(alpha: 0.3)),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 32.0,
                vertical: 24.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            width: 750,
                            height: 555,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: isWinUsb
                                  ? StableCameraPreview(
                                      frames: context
                                          .read<CameraManager>()
                                          .liveViewStream,
                                      fallback: const Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CircularProgressIndicator(
                                              color: Colors.white,
                                            ),
                                            SizedBox(height: 12),
                                            Text(
                                              'Waiting for camera preview...',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : hasWebcam
                                  ? FittedBox(
                                      fit: BoxFit.cover,
                                      child: SizedBox(
                                        width: aspectRatio,
                                        height: 1.0,
                                        child: CameraPreview(ctrl),
                                      ),
                                    )
                                  : Container(
                                      color: Colors.black.withValues(
                                        alpha: 0.6,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Camera Preview Unavailable',
                                        style: AppTypography.titleMedium,
                                      ),
                                    ),
                            ),
                          ),

                          Positioned.fill(
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: isTakingPicture ? 1.0 : 0.0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 24),
                      Container(
                        width: 400,
                        height: 555,
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,

                          children: [
                            Center(
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Opacity(
                                    opacity: afterTakePhoto ? 1.0 : 0.0,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Remaining Time",
                                          textAlign: TextAlign.center,
                                          style: AppTypography.titleMedium,
                                        ),
                                        SizedBox(height: 4),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 6,
                                            horizontal: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          child: Text(
                                            slotCountdown == 1
                                                ? "Cheese!"
                                                : formatTime(slotCountdown),
                                            textAlign: TextAlign.center,
                                            style: AppTypography.titleMedium,
                                          ),
                                        ),
                                        SizedBox(height: isLandscape ? 24 : 12),
                                      ],
                                    ),
                                  ),
                                  Opacity(
                                    opacity: chanceRetake == 2 ? 1.0 : 0.0,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Done!",
                                          textAlign: TextAlign.center,
                                          style: AppTypography.heading3,
                                        ),
                                        Text(
                                          "Please click the button below to continue.",
                                          textAlign: TextAlign.center,
                                          style: AppTypography.bodyMedium,
                                        ),
                                        SizedBox(height: isLandscape ? 24 : 12),
                                      ],
                                    ),
                                  ),
                                  Opacity(
                                    opacity:
                                        filledPhotosCount >= totalSlots &&
                                            chanceRetake == 0
                                        ? 1.0
                                        : 0.0,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Done!",
                                          textAlign: TextAlign.center,
                                          style: AppTypography.heading3,
                                        ),
                                        Text(
                                          "You can retake by simply click on image",
                                          textAlign: TextAlign.center,
                                          style: AppTypography.bodyMedium,
                                        ),
                                        SizedBox(height: isLandscape ? 24 : 12),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Container(
                              height: isLandscape ? 280 : 380,
                              width: isLandscape ? 365 : 280,
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: FramePreview(
                                frame: frameConfig,
                                capturedImagePaths: imagePaths,
                                onSlotTapped: onSlotTapped,
                                totalSlots: totalSlots,
                                chanceRetake: chanceRetake,
                              ),
                            ),
                            if (slotCountdown == 0 && !isTakingPicture) ...[
                              const SizedBox(height: 12),
                              AppButton(
                                label: "Retry Capture",
                                width: 170,
                                onTap: onCapturePressed ?? () {},
                              ),
                              if (errorMessage != null) ...[
                                const SizedBox(height: 12),

                                Text(
                                  errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 14,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                if (isReconnecting)
                                  const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                else
                                  AppButton(
                                    label: 'Reconnect Camera',
                                    width: 200,
                                    onTap: onReconnect ?? () {},
                                  ),

                                const SizedBox(height: 8),

                                AppButton(
                                  label: 'Back',
                                  width: 200,
                                  variant: AppButtonVariant.outline,
                                  onTap: onBack ?? () {},
                                ),
                              ],
                            ],
                            if ((filledPhotosCount >= totalSlots &&
                                    chanceRetake == 0) ||
                                chanceRetake == 2) ...[
                              SizedBox(height: isLandscape ? 24 : 12),
                              AppButton(
                                label: "I'm Done",
                                width: 170,
                                variant: AppButtonVariant.outline,
                                backgroundColor: AppColors.neutral100,
                                textColor: AppColors.primary700,
                                borderColor: AppColors.primary700,
                                borderRadius: 100,
                                padding: EdgeInsets.symmetric(
                                  vertical: 5,
                                  horizontal: 8,
                                ),
                                suffixIcon: Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 24,
                                  color: AppColors.primary700,
                                ),
                                onTap: onPrintPreview ?? () {},
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
