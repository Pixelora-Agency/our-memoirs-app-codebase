import 'dart:ffi';
import 'dart:io';

import 'package:dart_libusb/dart_libusb.dart';

class LibusbLoader {
  LibusbLoader._();

  static Libusb? _instance;

  static Libusb get instance {
    return _instance ??= Libusb(_openLibrary());
  }

  static DynamicLibrary _openLibrary() {
    if (!Platform.isWindows) {
      throw UnsupportedError('WinUSB via libusb-1.0.dll hanya untuk windows');
    }

    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final candidates = <String>[
      '$exeDir\\libusb-1.0.dll',
      '${Directory.current.path}\\windows\\libs\\libusb-1.0.dll',
      'libusb-1.0.dll',
    ];

    for (final path in candidates) {
      if (File(path).existsSync()) {
        return DynamicLibrary.open(path);
      }
    }

    return DynamicLibrary.open('libusb-1.0.dll');
  }
}
