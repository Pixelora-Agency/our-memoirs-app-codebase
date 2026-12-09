import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/app/routes/app_router.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_config_repository.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_manager.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_config_repository.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_manager.dart';
import 'package:our_memoirs_codebase/core/session/session_cubit.dart';
import 'package:our_memoirs_codebase/core/theme/app_theme.dart';
import 'package:our_memoirs_codebase/core/utils/app_logger.dart';

// import 'package:our_memoirs_codebase/core/widgets/testing/frame_screen_test.dart';

Future<void> main() async {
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

  final cameraManager = CameraManager(CameraConfigRepository());
  unawaited(cameraManager.start());

  final printerManager = PrinterManager(PrinterConfigRepository());
  unawaited(printerManager.start());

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
      providers: [BlocProvider<SessionCubit>(create: (_) => SessionCubit())],
      child: MaterialApp.router(
        title: 'Our Memories',
        theme: AppTheme.lightTheme,
        routerConfig: appRouter,
      ),
    );
  }

  ///FOR TESTING FRAME
  // @override
  // Widget build(BuildContext context) {
  //   return MaterialApp(
  //     title: 'test frame preview',
  //     debugShowCheckedModeBanner: false,
  //     theme: ThemeData.dark(),
  //     home: const TestFrameScreen(),
  //   );
  // }
}
