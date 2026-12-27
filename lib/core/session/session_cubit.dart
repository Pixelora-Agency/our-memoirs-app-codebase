import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/socket_client.dart';
import 'package:our_memoirs_codebase/core/utils/app_logger.dart';
import 'package:our_memoirs_codebase/features/camera_session/presentation/bloc/camera_session_cubit.dart';
import 'package:our_memoirs_codebase/features/recovery/data/recovery_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit() : super(const SessionState());
  final RecoveryService recoveryService = RecoveryService();
  bool _hasCheckedInitialRecovery = false;
  static const int totalUploadUrls = 9;

  List<String> uploadUrls = [];

  bool get hasUploadUrls => uploadUrls.isNotEmpty;

  void setUploadUrls(List<String> urls) => uploadUrls = urls;

  void clearUploadUrls() => uploadUrls = [];

  final List<Uint8List> pendingImages = [];

  List<Uint8List> get pendingImagesVar => List.unmodifiable(pendingImages);

  void setPendingImages(List<Uint8List> images) {
    pendingImages
      ..clear()
      ..addAll(images);
  }

  void log(String msg) {
    debugPrint('[SessionCubit] $msg');
    AppLogger.log('[SessionCubit] $msg');
  }

  void clearPendingImages() => pendingImages.clear();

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

  Future<void> adminBypass({int sessionCount = 1}) async {
    log('[ADMIN BYPASS] called');

    await clearUploadUrl();

    if (isClosed) return;

    emit(
      SessionState(
        phase: SessionPhase.selectingFrame,
        objectId: null,
        sessionCount: sessionCount,
        isAdmin: true,
      ),
    );
  }

  Future<void> paid({
    required String objectId,
    required int sessionCount,
  }) async {
    log('[PAID] cubit: ${identityHashCode(this)}');
    log('[PAID] incoming objectId: $objectId');

    if (objectId.isEmpty) {
      throw ArgumentError('objectId cannot be empty');
    }

    await clearUploadUrl();

    if (isClosed) {
      log('[PAID] Cubit already closed');
      return;
    }

    emit(
      SessionState(
        phase: SessionPhase.selectingFrame,
        objectId: objectId,
        sessionCount: sessionCount,
      ),
    );

    log('[PAID] emitted objectId: ${state.objectId}');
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

  void addPendingImage(Uint8List bytes) => pendingImages.add(bytes);

  void replacePendingImageAt(int index, Uint8List bytes) {
    if (index < pendingImages.length) {
      pendingImages[index] = bytes;
    } else {
      pendingImages.add(bytes);
    }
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

  List<String>? urlsForPhotos(int n) {
    if (n > uploadUrls.length) return null;
    return uploadUrls.sublist(0, n);
  }

  Future<bool> finishRound() async {
    final paths = [...state.photoPaths];
    final completed = state.completedSessions + 1;
    final hasMore = completed < state.sessionCount;
    clearPendingImages();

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

    if (!hasMore) {
      clearUploadUrl();
    }
    return hasMore;
  }

  Future<void> clearUploadUrl() async {
    clearUploadUrls();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(CameraSessionCubit.uploadUrlKey);
    } catch (e) {
      debugPrint('Failed to Clear: $e');
    }
  }

  Future<void> clear() async {
    log('[CLEAR] called. Previous objectId: ${state.objectId}');

    final paths = [...state.photoPaths];

    emit(const SessionState());

    log('[CLEAR] state reset. Current objectId: ${state.objectId}');

    await deleteFiles(paths);
    await clearUploadUrl();

    clearUploadUrls();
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
