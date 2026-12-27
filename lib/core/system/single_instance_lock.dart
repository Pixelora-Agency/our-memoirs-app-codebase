import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

class SingleInstanceLock {
  static const int _errorAlreadyExists = 183;

  static final DynamicLibrary _kernel32 =
      DynamicLibrary.open('kernel32.dll');

  static final int Function(Pointer<Void>, int, Pointer<Utf16>)
      _createMutex = _kernel32.lookupFunction<
          IntPtr Function(Pointer<Void>, Int32, Pointer<Utf16>),
          int Function(Pointer<Void>, int, Pointer<Utf16>)>(
    'CreateMutexW',
  );

  static final int Function() _getLastError = _kernel32.lookupFunction<
      Uint32 Function(),
      int Function()>('GetLastError');

  static final int Function(int) _closeHandle = _kernel32.lookupFunction<
      Int32 Function(IntPtr),
      int Function(int)>('CloseHandle');

  static int? _handle;

  static bool acquire() {
    if (!Platform.isWindows) return true;

    final name = 'Local\\OurMemoirs.SingleInstance'.toNativeUtf16();

    try {
      final handle = _createMutex(nullptr, 0, name);
      final error = _getLastError();

      if (handle == 0) {
        throw const OSError('Failed to create application mutex');
      }

      if (error == _errorAlreadyExists) {
        _closeHandle(handle);
        return false;
      }

      _handle = handle;
      return true;
    } finally {
      malloc.free(name);
    }
  }

  static void release() {
    final handle = _handle;
    if (handle == null) return;

    _closeHandle(handle);
    _handle = null;
  }
}