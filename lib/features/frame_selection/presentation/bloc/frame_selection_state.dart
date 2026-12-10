import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:our_memoirs_codebase/features/frame_selection/models/frame_models.dart';

part 'frame_selection_state.freezed.dart';

@freezed
abstract class FrameState with _$FrameState {
  const factory FrameState({
    @Default(60) int remainingSeconds,
    FrameModel? selectedFrame,
    @Default(false) bool isExpired,
  }) = _FrameState;
}
