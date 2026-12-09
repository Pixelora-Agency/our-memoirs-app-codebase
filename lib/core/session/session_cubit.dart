import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/socket_client.dart';
import 'package:our_memoirs_codebase/features/recovery/data/recovery_service.dart';

import 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit() : super(const SessionState());
  final RecoveryService recoveryService = RecoveryService();
  bool _hasCheckedInitialRecovery = false;

  Future<void> checkRecovery({bool force = false}) async {
    if (!force && _hasCheckedInitialRecovery) return;
    _hasCheckedInitialRecovery = true;
    try {
      await SocketClient.instance.ensureConnected();

      final recent = await recoveryService.checkRecentTransaction(
        secretKey: AppConfig.merchantSecretKey,
        merchantCode: AppConfig.merchantCode,
      );

      if (isClosed || recent == null) return;
      if (state.phase != SessionPhase.idle) return;

      final objectId = recent['objectId']?.toString();
      final photoCount = (recent['photoCount'] as num?)?.toInt();

      if (objectId != null &&
          objectId.isNotEmpty &&
          photoCount != null &&
          photoCount > 0) {
        emit(
          SessionState(
            phase: SessionPhase.selectingFrame,
            objectId: objectId,
            sessionCount: photoCount,
          ),
        );
      }
    } catch (e) {
      debugPrint('Failed check recovery: $e');
    }
  }

  void adminBypass({int sessionCount = 1}) {
    emit(
      SessionState(
        phase: SessionPhase.selectingFrame,
        objectId: null,
        sessionCount: sessionCount,
        isAdmin: true,
      ),
    );
  }

  void paid({required String objectId, required int sessionCount}) {
    emit(
      SessionState(
        phase: SessionPhase.selectingFrame,
        objectId: objectId,
        sessionCount: sessionCount,
      ),
    );
  }

  void pickFrame(String frameId) {
    emit(state.copyWith(frameId: frameId));
  }

  void confirmFrame() {
    if (state.frameId == null) return;
    emit(state.copyWith(phase: SessionPhase.preparing));
  }

  void startShooting() {
    emit(state.copyWith(phase: SessionPhase.shooting));
  }

  void addPhoto(String path) {
    emit(state.copyWith(photoPaths: [...state.photoPaths, path]));
  }

  void removePhotoAt(int index) {
    if (index < 0 || index >= state.photoPaths.length) return;
    final updated = [...state.photoPaths]..removeAt(index);
    emit(state.copyWith(photoPaths: updated));
  }

  void startReview() {
    emit(state.copyWith(phase: SessionPhase.reviewing));
  }

  void resultReady(String imageUrl) {
    emit(state.copyWith(phase: SessionPhase.done, imageUrl: imageUrl));
  }

  Future<bool> finishRound() async {
    final paths = [...state.photoPaths];
    final completed = state.completedSessions + 1;
    final hasMore = completed < state.sessionCount;

    emit(
      state.copyWith(
        phase: SessionPhase.selectingFrame,
        completedSessions: completed,
        frameId: null,
        photoPaths: const [],
        imageUrl: null,
      ),
    );
    await deleteFiles(paths);
    return hasMore;
  }

  Future<void> clear() async {
    final paths = [...state.photoPaths];
    emit(const SessionState());
    await deleteFiles(paths);
    _hasCheckedInitialRecovery = false;
  }

  Future<void> deleteFiles(List<String> paths) async {
    for (final p in paths) {
      try {
        final f = File(p);
        if (await f.exists()) await f.delete();
      } catch (e) {
        debugPrint('Gagal hapus file sesi: $e');
      }
    }
  }
}
