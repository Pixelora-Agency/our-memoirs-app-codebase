import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/features/frame_selection/models/frame_models.dart';

import 'frame_selection_state.dart';

class FrameCubit extends Cubit<FrameState> {
  Timer? _timer;
  static const int _defaultSeconds = 60;

  FrameCubit() : super(const FrameState());

  void startTimer([int seconds = _defaultSeconds]) {
    _timer?.cancel();
    emit(state.copyWith(remainingSeconds: seconds, isExpired: false));

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 1) {
        emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
      } else {
        timer.cancel();
        emit(state.copyWith(remainingSeconds: 0, isExpired: true));
      }
    });
  }

  void selectFrame(FrameModel frame) {
    emit(state.copyWith(selectedFrame: frame));
  }

  void stopTimer() {
    _timer?.cancel();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
