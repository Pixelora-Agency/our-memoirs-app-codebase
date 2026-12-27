import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Keeps the last valid camera frame visible while newer frames are delayed
/// or the stream reports an error.
class StableCameraPreview extends StatefulWidget {
  const StableCameraPreview({
    super.key,
    required this.frames,
    this.fallback,
    this.fit = BoxFit.cover,
  });

  final Stream<Uint8List> frames;
  final Widget? fallback;
  final BoxFit fit;

  @override
  State<StableCameraPreview> createState() => _StableCameraPreviewState();
}

class _StableCameraPreviewState extends State<StableCameraPreview> {
  StreamSubscription<Uint8List>? _subscription;
  Uint8List? _lastFrame;
  int _streamGeneration = 0;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(covariant StableCameraPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.frames != widget.frames) {
      _subscription?.cancel();
      _listen();
    }
  }

  void _listen() {
    final generation = ++_streamGeneration;
    _subscription = widget.frames.listen(
      (bytes) {
        if (!mounted ||
            generation != _streamGeneration ||
            bytes.length < 4 ||
            bytes[0] != 0xFF ||
            bytes[1] != 0xD8 ||
            bytes[bytes.length - 2] != 0xFF ||
            bytes[bytes.length - 1] != 0xD9) {
          return;
        }

        // WinUsbCameraService already validates JPEG decoding before emission.
        setState(() => _lastFrame = bytes);
      },
      onError: (Object error, StackTrace stack) {
        // Do not clear the last image when the stream temporarily errors.
        debugPrint('[StableCameraPreview] stream error: $error');
      },
      cancelOnError: false,
    );
  }

  @override
  void dispose() {
    _streamGeneration++;
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _lastFrame;

    if (bytes == null) {
      return widget.fallback ??
          const ColoredBox(color: Colors.black);
    }

    return Image.memory(
      bytes,
      fit: widget.fit,
      gaplessPlayback: true,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) =>
          widget.fallback ?? const ColoredBox(color: Colors.black),
    );
  }
}
