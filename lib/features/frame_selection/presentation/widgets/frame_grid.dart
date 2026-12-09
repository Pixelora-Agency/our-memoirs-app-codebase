import 'package:flutter/material.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_card.dart';
import 'package:our_memoirs_codebase/features/frame_selection/data/frame_data.dart';
import 'package:our_memoirs_codebase/features/frame_selection/models/frame_models.dart';

class FrameGrid extends StatelessWidget {
  final String selectedId;
  final Function(FrameModel) onSelected;

  const FrameGrid({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final activeTag = activeEventTag(DateTime.now());
    final frames = sortedFrames(activeTag);

    return GridView.builder(
      itemCount: frames.length,
      physics: const AlwaysScrollableScrollPhysics(),
      shrinkWrap: false,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        final frame = frames[index];
        final isSelected = frame.id == selectedId;

        return GestureDetector(
          onTap: () => onSelected(frame),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppColors.primary700 : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: AppCard(
              style: CardStyle.linearGradient,
              borderRadius: 24,
              padding: EdgeInsets.all(24),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Center(
                      child: Image.asset(frame.imageAsset, fit: BoxFit.contain),
                    ),
                  ),
                  if (frame.tag == FrameTag.christmas)
                    Positioned(
                      top: -10,
                      right: 0,
                      child: Image.asset(
                        'assets/images/badges/christmas.png', // sesuaikan path asset badge lu
                        width: 76, // sesuaikan ukuran badge
                        height: 76,
                        fit: BoxFit.contain,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
