
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:window_manager/window_manager.dart';

import 'core/system/single_instance_lock.dart';
import 'package:our_memoirs_codebase/app/routes/app_router.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_config_repository.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_manager.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_config_repository.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_manager.dart';
import 'package:our_memoirs_codebase/core/session/session_cubit.dart';
import 'package:our_memoirs_codebase/core/theme/app_theme.dart';
import 'package:our_memoirs_codebase/core/utils/app_logger.dart';

Future<void> main() async {
  if (!SingleInstanceLock.acquire()) {
    exit(0);
  }

  WidgetsFlutterBinding.ensureInitialized();

  await AppLogger.init();

  FlutterError.onError = (details) {
    AppLogger.log(
      'FlutterError: ${details.exceptionAsString()}\n${details.stack}',
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.log('Uncaught: $error\n$stack');
    return true;
  };

  // Window configuration.
  final window = Platform.isWindows
      ? WindowManager.instance.getCurrent()!
      : null;

  if (window != null) {
    window.title = 'Our Memoirs';

    window.titleBarStyle = TitleBarStyle.hidden;
    window.setFrameless(true);
    window.isWindowControlButtonsVisible = false;

    window.isResizable = false;
    window.isMinimizable = false;
    window.isMaximizable = false;

    window.isFullScreen = true;

    window.show();
    window.focus();
  }

  final cameraManager = CameraManager(CameraConfigRepository());
  final printerManager = PrinterManager(PrinterConfigRepository());

  unawaited(cameraManager.start());
  unawaited(printerManager.start());

  var shutdownStarted = false;
  var allowClose = false;

  Future<void> shutdown() async {
    if (shutdownStarted) return;

    shutdownStarted = true;

    AppLogger.log('[Shutdown] Starting cleanup');

    try {
      await cameraManager.dispose();
      AppLogger.log('[Shutdown] Camera disposed');
    } catch (error, stack) {
      AppLogger.log(
        '[Shutdown] Camera cleanup failed: $error\n$stack',
      );
    }

    allowClose = true;

    window?.close();
  }

  // Single close listener.
  window?.addListener((event) {
    if (event is WindowCloseRequestedEvent && !allowClose) {
      event.request.cancel();
      unawaited(shutdown());
    }
  });

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CameraManager>.value(value: cameraManager),
        RepositoryProvider<PrinterManager>.value(value: printerManager),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>(
          create: (_) => SessionCubit(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Our Memories',
        theme: AppTheme.lightTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
