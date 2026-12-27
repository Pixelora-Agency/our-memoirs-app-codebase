import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:our_memoirs_codebase/app/routes/app_router.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/constants/app_icons.dart';
import 'package:our_memoirs_codebase/core/constants/app_typo.dart';
import 'package:our_memoirs_codebase/core/session/session_cubit.dart';
import 'package:our_memoirs_codebase/core/utils/format_time.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_button.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_card.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_dialog.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_icon.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_switchtab.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_textfield.dart';
import 'package:our_memoirs_codebase/core/widgets/virtual_keyboard_scaffold.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/utils/app_logger.dart';
import '../bloc/result_cubit.dart';
import '../bloc/result_state.dart';

typedef _ResultViewData = ({
  String imagePaths,
  String selectedAction,
  bool isQrMode,
  String? downloadUrl,
  String? shareUrl,
  int timerCountdown,
  bool isLandscape,
});

class ResultPage extends StatefulWidget {
  const ResultPage({super.key});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  late final TextEditingController _emailController;
  _ResultViewData? _lastData;
  bool _isLoadingDialogOpen = false;
  bool _isFinishingSession = false;

  void log(String msg) {
    debugPrint('[ResultPage] $msg');
    AppLogger.log('[ResultPage] $msg');
  }

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSessionFinish(BuildContext context) async {
    if (_isFinishingSession) return;
    _isFinishingSession = true;

    _closeLoadingDialogIfOpen(context);

    final sessionCubit = context.read<SessionCubit>();
    final hasMore = await sessionCubit.finishRound();

    if (!context.mounted) return;
    _isFinishingSession = false;

    if (hasMore) {
      context.go(AppRoutes.frameSelection);
    } else {
      await sessionCubit.clear();
      if (!context.mounted) return;
      context.go(AppRoutes.onboarding);
    }
  }

  void _closeLoadingDialogIfOpen(BuildContext context) {
    if (_isLoadingDialogOpen &&
        Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
      _isLoadingDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final objectId = context.select(
      (SessionCubit cubit) => cubit.state.objectId,
    );
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final cubit = context.read<ResultCubit>();

    return VirtualKeyboardScaffold(
      backgroundColor: theme.colorScheme.onPrimary,
      body: BlocConsumer<ResultCubit, ResultState>(
        listener: (context, state) {
          state.maybeMap(
            (s) {
              if (s.timerCountdown == 0) {
                _handleSessionFinish(context);
              }
            },
            loading: (_) {
              if (_isLoadingDialogOpen) return;
              _isLoadingDialogOpen = true;
              AppDialog.show(
                context,
                barrierDismissible: false,
                icon: Image.asset(
                  'assets/images/placeholder/loading.gif',
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
                message: 'Sending email...',
                type: DialogType.loading,
              );
            },
            success: (_) {
              _closeLoadingDialogIfOpen(context);
              AppDialog.show(
                context,
                title: 'Sent!',
                message: 'Email has been sent successfully.',
                type: DialogType.success,
                onError: () {
                  Navigator.pop(context);
                  cubit.backToResult();
                },
              );
            },
            error: (err) {
              _closeLoadingDialogIfOpen(context);
              AppDialog.show(
                context,
                title: 'Failed!',
                message: err.message,
                type: DialogType.error,
                onError: () {
                  Navigator.pop(context);
                  cubit.backToResult();
                },
              );
            },
            orElse: () {},
          );
        },
        builder: (context, state) {
          final currentData = state.maybeMap(
            (value) => (
              imagePaths: value.imagePaths,
              selectedAction: value.selectedAction,
              isQrMode: value.isQrMode,
              downloadUrl: value.downloadUrl,
              shareUrl: value.shareUrl,
              timerCountdown: value.timerCountdown,
              isLandscape: value.isLandscape,
            ),
            orElse: () => null,
          );

          if (currentData != null) {
            _lastData = currentData;
          }

          final data = currentData ?? _lastData;
          if (data == null) {
            return const SizedBox.shrink();
          }

          final imagePath = data.imagePaths;
          final selectedAction = data.selectedAction;
          final baseUrl = selectedAction == 'download'
            ? data.downloadUrl
            : data.shareUrl;

          final qrCodeUrl = (objectId != null &&
              objectId.isNotEmpty &&
              baseUrl != null &&
              baseUrl.isNotEmpty)
            ? '$baseUrl/$objectId'
            : '';

          log('[QR] selectedAction: $selectedAction');
          log('[QR] objectId: $objectId');
          log('[QR] baseUrl: $baseUrl');
          log('[QR] qrCodeUrl: $qrCodeUrl');
          log('[QR] selectedAction: $selectedAction');
          log('[QR] objectId: $objectId');
          log('[QR] qrCodeUrl: $qrCodeUrl');

          final toggleQrcode = data.isQrMode;
          final timer = data.timerCountdown;
          final isLandscape = data.isLandscape;

          return Stack(
            children: [
              Positioned.fill(
                child: OverflowBox(
                  maxWidth: 2574,
                  maxHeight: 1524,
                  child: SizedBox(
                    width: 2574,
                    height: 1524,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 0.5,
                          colors: [
                            AppColors.primary500.withValues(alpha: 0.3),
                            AppColors.primary500.withValues(alpha: 0.0),
                          ],
                          stops: const [0, 0.5],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: isLandscape ? 100 : 50,
                left: isLandscape ? 450 : 150,
                child: Transform.rotate(
                  angle: -0.2,
                  child: SizedBox(
                    height: isLandscape ? 260 : 450,
                    width: isLandscape ? 450 : 260,
                    child: AspectRatio(
                      aspectRatio: isLandscape ? 1800 / 1200 : 1200 / 1800,
                      child: Image.file(File(imagePath)),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: isLandscape ? 100 : 50,
                left: isLandscape ? 10 : 450,
                child: Transform.rotate(
                  angle: 0.2,
                  child: SizedBox(
                    height: isLandscape ? 260 : 450,
                    width: isLandscape ? 450 : 260,
                    child: AspectRatio(
                      aspectRatio: isLandscape ? 1800 / 1200 : 1200 / 1800,
                      child: Image.file(File(imagePath)),
                    ),
                  ),
                ),
              ),
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                child: Container(
                  color: AppColors.neutral50.withValues(alpha: 0.1),
                ),
              ),
              Positioned(
                bottom: isLandscape ? 90 : 30,
                left: isLandscape ? -20 : -35,
                child: Transform.rotate(
                  angle: 0,
                  child: SizedBox(
                    width: size.width * 0.7,
                    height: size.height * (isLandscape ? 0.7 : 0.9),
                    child: AspectRatio(
                      aspectRatio: isLandscape ? 1800 / 1200 : 1200 / 1800,
                      child: Image.file(File(imagePath)),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 48,
                    horizontal: 48,
                  ),
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 700),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Final",
                                style: AppTypography.titlePage.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              Transform.translate(
                                offset: const Offset(10, 9),
                                child: Text(
                                  "Magic",
                                  style: AppTypography.titleScriptPage.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: 300,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // AppDropdown(
                                //   item: const [
                                //     Item(
                                //       label: 'Download Image',
                                //       value: 'download',
                                //     ),
                                //     Item(label: 'Send Image', value: 'send'),
                                //   ],
                                //   initialValue: selectedAction,
                                //   onSelected: (String? selectedValue) {
                                //     if (selectedValue != null) {
                                //       cubit.changeAction(selectedValue);
                                //     }
                                //   },
                                // ),
                                const SizedBox(height: 8),
                                AppSwitchTab(
                                  labels: const ['QR Code', 'Send to Email'],
                                  initialIndex: toggleQrcode ? 0 : 1,
                                  onSelectedIndexChanged: (int index) {
                                    cubit.toggleAction(index);
                                  },
                                ),
                              ],
                            ),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeInOutCubic,
                            alignment: Alignment.topCenter,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 320),
                              switchOutCurve: const Interval(
                                0.0,
                                0.3,
                                curve: Curves.easeOut,
                              ),
                              switchInCurve: const Interval(
                                0.3,
                                1.0,
                                curve: Curves.easeIn,
                              ),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              layoutBuilder: (currentChild, previousChildren) {
                                return Stack(
                                  alignment: Alignment.topCenter,
                                  children: [
                                    ...previousChildren,
                                    ?currentChild,
                                  ],
                                );
                              },
                              child: toggleQrcode
                                  ? Padding(
                                      key: const ValueKey('qr_view'),
                                      padding: const EdgeInsets.only(top: 24),
                                      child: AppCard(
                                        padding: const EdgeInsets.all(24),
                                        child: qrCodeUrl.isNotEmpty
                                          ? QrImageView(
                                              data: qrCodeUrl,
                                              version: QrVersions.auto,
                                              size: 250,
                                              foregroundColor: theme.colorScheme.primary,
                                            )
                                          : const Text('QR Code unavailable'),
                                      ),
                                    )
                                  : Padding(
                                      key: const ValueKey('email_view'),
                                      padding: const EdgeInsets.only(top: 24),
                                      child: SizedBox(
                                        width: 300,
                                        child: AppTextfield(
                                          controller: _emailController,
                                          hintText: 'example@gmail.com',
                                          height: 46,
                                          borderRadius: 16,
                                          borderColor: AppColors.neutral200,
                                          padding: const EdgeInsets.only(
                                            left: 12,
                                            top: 6,
                                            bottom: 6,
                                            right: 6,
                                          ),
                                          style: AppTypography.bodyMedium
                                              .copyWith(
                                                color: AppColors.primary700,
                                                fontWeight: FontWeight.w600,
                                              ),
                                          hintStyle: AppTypography.bodyMedium
                                              .copyWith(
                                                color: AppColors.neutral200,
                                                fontWeight: FontWeight.w600,
                                              ),
                                          align: TextAlign.start,
                                          suffixWidget: AppButton(
                                            label: "",
                                            width: 34,
                                            height: 36,
                                            borderRadius: 12,
                                            backgroundColor:
                                                AppColors.neutral200,
                                            padding: const EdgeInsets.only(
                                              left: 0,
                                              top: 0,
                                              bottom: 0,
                                              right: 3,
                                            ),
                                            onTap: () {
                                              cubit.sendMail(
                                                _emailController.text,
                                                objectId ?? '',
                                              );
                                            },
                                            suffixIcon: Icon(
                                              Icons.send,
                                              size: 12,
                                              color: AppColors.primary700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Back in ${formatTime(timer)}",
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.primary700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 24),
                              AppButton(
                                width: 140,
                                height: 44,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 6,
                                ),
                                label: "I'm Done",
                                suffixIcon: Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 20,
                                  color: theme.colorScheme.onPrimary,
                                ),
                                onTap: () {
                                  AppDialog.show(
                                    context,
                                    title: "Are you sure?",
                                    message: "Scan or save the link first, if not, you can't get the QR back",
                                    confirmText: "Continue",
                                    cancelText: "Back",
                                    icon: AppIcon(
                                      AppIcons.outlineWarning,
                                      size: 64,
                                      color: AppColors.primary700,
                                    ),
                                    onConfirm: () =>
                                        _handleSessionFinish(context),
                                    type: DialogType.confirm,
                                  );
                                },
                                borderRadius: 100,
                                textStyle: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.neutral200,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
