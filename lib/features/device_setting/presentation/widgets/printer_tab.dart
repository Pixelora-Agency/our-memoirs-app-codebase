import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/constants/app_typo.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_dropdown.dart';

import '../bloc/device_setting_cubit.dart';
import '../bloc/device_setting_state.dart';

class PrinterTab extends StatelessWidget {
  const PrinterTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceSettingCubit, DeviceSettingState>(
      builder: (context, state) {
        final cubit = context.read<DeviceSettingCubit>();

        final printerItems = state.availablePrinters
            .map((name) => Item(label: name, value: name))
            .toList();

        final selectedValue =
            (state.selectedPrinter != null &&
                state.availablePrinters.contains(state.selectedPrinter))
            ? state.selectedPrinter!
            : (printerItems.isNotEmpty ? printerItems.first.value : '');

        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Printer',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary700,
                ),
              ),
              const SizedBox(height: 6),
              if (state.isConnectingPrinter && printerItems.isEmpty)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (printerItems.isEmpty)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Printer not found',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.primary700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: cubit.refreshPrinters,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: AppDropdown(
                        key: ValueKey('printer_$selectedValue'),
                        item: printerItems,
                        initialValue: selectedValue,
                        onSelected: (value) {
                          if (value == null || value.isEmpty) return;
                          cubit.selectPrinter(value);
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: state.isConnectingPrinter
                          ? null
                          : cubit.refreshPrinters,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              if (state.isConnectingPrinter)
                Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Connecting Printer...',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.primary700,
                      ),
                    ),
                  ],
                )
              else if (state.isPrinterConnected)
                Text(
                  'Printer ready (${state.selectedPrinter ?? '-'})',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.primary700,
                  ),
                ),
              if (state.printerErrorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  state.printerErrorMessage!,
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
