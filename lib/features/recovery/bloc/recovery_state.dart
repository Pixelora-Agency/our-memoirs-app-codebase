import 'package:freezed_annotation/freezed_annotation.dart';

part 'recovery_state.freezed.dart';

@freezed
class RecoveryState with _$RecoveryState {
  const factory RecoveryState.initial() = _Initial;
  const factory RecoveryState.loading() = _Loading;

  const factory RecoveryState.none() = _None;

  const factory RecoveryState.found({
    required String objectId,
    required int photoCount,
  }) = _Found;
}
