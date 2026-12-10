import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:our_memoirs_codebase/app/routes/app_router.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/constants/app_typo.dart';
import 'package:our_memoirs_codebase/core/session/session_cubit.dart';
import 'package:our_memoirs_codebase/core/utils/format_time.dart';
import 'package:our_memoirs_codebase/core/widgets/tile_grid_painter.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_button.dart';

import '../../data/frame_data.dart';
import '../../models/frame_models.dart';
import '../bloc/frame_selection_cubit.dart';
import '../bloc/frame_selection_state.dart';
import '../widgets/frame_grid.dart';

class FrameSelectionPage extends StatelessWidget {
  const FrameSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeTag = activeEventTag(DateTime.now());
    final frames = sortedFrames(activeTag);
    final fallbackFrame = frames.first;

    return BlocListener<FrameCubit, FrameState>(
      listenWhen: (previous, current) =>
          !previous.isExpired && current.isExpired,
      listener: (context, state) {
        final targetFrame = state.selectedFrame ?? fallbackFrame;
        context.read<FrameCubit>().stopTimer();
        final session = context.read<SessionCubit>();
        session.pickFrame(targetFrame.id.toString());
        session.confirmFrame();
        context.go(AppRoutes.cameraSession, extra: targetFrame);
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.onPrimary,
        body: Stack(
          children: [
            Positioned.fill(
              top: 120.0,
              left: 0,
              right: 0,
              bottom: 0,
              child: CustomPaint(painter: TileGridPainter()),
            ),
            SafeArea(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 32.0,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Select the Frame",
                          style: AppTypography.titlePage.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: AppTypography.weightMedium,
                          ),
                        ),
                        const SizedBox(height: 36),
                        Row(
                          children: [
                            Container(
                              width: 904,
                              height: 644,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                color: const Color(0xFFFCFCFC),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.10),
                                    offset: const Offset(0, 4),
                                    blurRadius: 32.0,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child:
                                  BlocSelector<
                                    FrameCubit,
                                    FrameState,
                                    FrameModel
                                  >(
                                    selector: (state) =>
                                        state.selectedFrame ?? fallbackFrame,
                                    builder: (context, currentSelected) {
                                      return FrameGrid(
                                        selectedId: currentSelected.id,
                                        onSelected: (frame) {
                                          context
                                              .read<FrameCubit>()
                                              .selectFrame(frame);
                                        },
                                      );
                                    },
                                  ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              width: 346,
                              height: 644,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                color: const Color(0xFFFCFCFC),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.10),
                                    offset: const Offset(0, 4),
                                    blurRadius: 32.0,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: BlocSelector<FrameCubit, FrameState, FrameModel>(
                                selector: (state) =>
                                    state.selectedFrame ?? fallbackFrame,
                                builder: (context, currentSelected) {
                                  return Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        "Example",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: Image.asset(
                                            currentSelected.imageAsset,
                                            fit: BoxFit.contain,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Center(
                                                    child: Text(
                                                      currentSelected.name,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  );
                                                },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFCFCFC),
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.08,
                                              ),
                                              offset: const Offset(0, 4),
                                              blurRadius: 20.0,
                                            ),
                                          ],
                                        ),
                                        child:
                                            BlocSelector<
                                              FrameCubit,
                                              FrameState,
                                              int
                                            >(
                                              selector: (state) =>
                                                  state.remainingSeconds,
                                              builder: (context, remainingSeconds) {
                                                return Text(
                                                  "Auto-start in ${formatTime(remainingSeconds)}",
                                                  style: AppTypography
                                                      .titleMedium
                                                      .copyWith(
                                                        color: theme
                                                            .colorScheme
                                                            .primary,
                                                        fontWeight:
                                                            AppTypography
                                                                .weightBold,
                                                      ),
                                                );
                                              },
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      AppButton(
                                        label: "Start Take Photo",
                                        onTap: () {
                                          context
                                              .read<FrameCubit>()
                                              .stopTimer();
                                          final session = context
                                              .read<SessionCubit>();
                                          session.pickFrame(
                                            currentSelected.id.toString(),
                                          );
                                          session.confirmFrame();
                                          context.go(
                                            AppRoutes.cameraSession,
                                            extra: currentSelected,
                                          );
                                        },
                                        borderRadius: 100,
                                        suffixIcon: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 20,
                                          color: AppColors.neutral50,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
