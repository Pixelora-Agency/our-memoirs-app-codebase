import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_state.freezed.dart';

enum SessionPhase { idle, selectingFrame, preparing, shooting, reviewing, done }

@freezed
abstract class SessionState with _$SessionState {
  const SessionState._();
  const factory SessionState({
    @Default(SessionPhase.idle) SessionPhase phase,
    String? objectId,
    @Default(0) int sessionCount,
    @Default(0) int completedSessions,
    String? frameId,
    @Default([]) List<String> photoPaths,
    String? imageUrl,
    @Default(false) bool isAdmin,
  }) = _SessionState;

  int get remainingSessions => sessionCount - completedSessions;
  bool get hasRemainingSessions => remainingSessions > 0;
  bool get hasActiveSession => objectId != null;
}
