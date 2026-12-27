import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/constants/app_typo.dart';
import 'package:our_memoirs_codebase/core/hardware/camera/camera_manager.dart';
import 'package:our_memoirs_codebase/core/hardware/printer/printer_manager.dart';

import '../bloc/device_setting_cubit.dart';
import '../widgets/camera_tab.dart';
import '../widgets/other_tab.dart';
import '../widgets/printer_tab.dart';

class DeviceSettingPage extends StatelessWidget {
  const DeviceSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => DeviceSettingCubit(
        ctx.read<CameraManager>(),
        ctx.read<PrinterManager>(),
      )..initDevices(),
      child: const _DeviceSettingView(),
    );
  }
}

class _DeviceSettingView extends StatelessWidget {
  const _DeviceSettingView();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Device Settings',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary700,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          TabBar(
            labelColor: AppColors.primary700,
            unselectedLabelColor: AppColors.primary500,
            indicatorColor: AppColors.primary700,
            dividerColor: Colors.transparent,
            labelStyle: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: AppTypography.bodyMedium,

            tabs: [
              Tab(text: 'Camera'),
              Tab(text: 'Printer'),
              Tab(text: 'Other'),
            ],
          ),
          const SizedBox(
            height: 360,
            child: TabBarView(
              children: [CameraTab(), PrinterTab(), OtherTab()],
            ),
          ),
        ],
      ),
    );
  }
}
