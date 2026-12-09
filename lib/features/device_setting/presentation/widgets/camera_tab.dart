import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/constants/app_typo.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_dropdown.dart';

import '../bloc/device_setting_cubit.dart';
import '../bloc/device_setting_state.dart';
import 'camera_preview_box.dart';

class CameraTab extends StatelessWidget {
  const CameraTab({super.key});

  String _formatCameraLabel(String rawName, String fallbackLens) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return 'Camera ($fallbackLens)';

    final cleaned = trimmed.split('<').first.split('(').first.trim();
    return cleaned.isNotEmpty ? cleaned : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceSettingCubit, DeviceSettingState>(
      builder: (context, state) {
        final cubit = context.read<DeviceSettingCubit>();

        final cameraItems = state.cameras
            .map(
              (cam) => Item(
                label: _formatCameraLabel(cam.name, cam.lensDirection.name),
                value: cam.name,
              ),
            )
            .toList();

        final selectedValue =
            state.selectedCamera?.name ??
            (cameraItems.isNotEmpty ? cameraItems.first.value : '');

        final gphotoItems = state.gphotoCameras
            .map(
              (cam) =>
                  Item(label: '${cam.name} (${cam.port})', value: cam.port),
            )
            .toList();

        final selectedGphotoPort =
            state.selectedGphotoCamera?.port ??
            (gphotoItems.isNotEmpty ? gphotoItems.first.value : '');

        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<CameraConnectionMode>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: AppColors.primary700,
                    selectedBackgroundColor: AppColors.primary700,
                    selectedForegroundColor: Colors.white,
                    side: BorderSide(color: AppColors.primary700),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  segments: const [
                    ButtonSegment(
                      value: CameraConnectionMode.webcam,
                      label: Text('Webcam'),
                      icon: Icon(Icons.videocam),
                    ),
                    ButtonSegment(
                      value: CameraConnectionMode.winUsb,
                      label: Text('WinUSB'),
                      icon: Icon(Icons.usb),
                    ),
                  ],
                  selected: {state.cameraMode},
                  onSelectionChanged: (set) => cubit.setCameraMode(set.first),
                ),
              ),
              const SizedBox(height: 16),
              if (state.cameraMode == CameraConnectionMode.webcam) ...[
                Text(
                  'Camera',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary700,
                  ),
                ),
                const SizedBox(height: 6),

                if (cameraItems.isEmpty)
                  Text(
                    state.isInitializingCamera
                        ? 'Mount Camera...'
                        : 'Camera Not Found',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.primary700,
                    ),
                  )
                else
                  AppDropdown(
                    key: ValueKey('cam_$selectedValue'),
                    item: cameraItems,
                    initialValue: selectedValue,
                    onSelected: (value) {
                      if (value == null) return;
                      final matched = state.cameras.where(
                        (c) => c.name == value,
                      );
                      if (matched.isNotEmpty) cubit.selectCamera(matched.first);
                    },
                  ),
              ],
              if (state.cameraMode == CameraConnectionMode.winUsb) ...[
                Text(
                  'WinUSB Camera',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary700,
                  ),
                ),
                const SizedBox(height: 6),

                if (state.isDetectingCameras)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (gphotoItems.isEmpty)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Camera not found',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.primary700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: cubit.detectGphotoCameras,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: AppDropdown(
                          key: ValueKey('gphoto_$selectedGphotoPort'),
                          item: gphotoItems,
                          initialValue: selectedGphotoPort,
                          onSelected: (value) {
                            if (value == null) return;
                            final matched = state.gphotoCameras.where(
                              (c) => c.port == value,
                            );
                            if (matched.isNotEmpty) {
                              cubit.selectGphotoCamera(matched.first);
                            }
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: cubit.detectGphotoCameras,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),

                if (state.gphotoErrorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.gphotoErrorMessage!,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 12),

              CameraPreviewBox(isReady: state.isCameraReady),
              const SizedBox(height: 12),

              if (state.isInitializingCamera)
                Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Initializing Camera...',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.primary700,
                      ),
                    ),
                  ],
                )
              else if (state.isCameraReady)
                Text(
                  'Camera ready',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.primary700,
                  ),
                ),

              if (state.cameraErrorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  state.cameraErrorMessage!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
