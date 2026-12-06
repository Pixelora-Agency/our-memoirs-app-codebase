import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_config.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_manager.dart';

class CameraPreviewBox extends StatelessWidget {
  const CameraPreviewBox({super.key, required this.isReady});
  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final manager = context.read<CameraManager>();

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: Colors.black,
          child: isReady ? _buildPreview(manager) : _placeholder(),
        ),
      ),
    );
  }

  Widget _buildPreview(CameraManager manager) {
    final service = manager.service;
    if (service == null) return _placeholder();

    switch (service.config.sourceType) {
      case CameraSourceType.webcam:
        final ctrl = manager.controller;
        if (ctrl == null || !ctrl.value.isInitialized) return _placeholder();
        return CameraPreview(ctrl);

      case CameraSourceType.winUsb:
        return StreamBuilder<Uint8List>(
          stream: manager.liveViewStream,
          builder: (context, snap) {
            if (!snap.hasData) return _placeholder('Waiting for live view...');
            return Image.memory(
              snap.data!,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) =>
                  _placeholder('Waiting for live view...'),
            );
          },
        );
    }
  }

  Widget _placeholder([String text = 'No preview']) {
    return Center(
      child: Text(text, style: const TextStyle(color: Colors.white70)),
    );
  }
}
