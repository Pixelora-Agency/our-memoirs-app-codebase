import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';

import '../../data/get_image_service.dart';
import '../../data/photo_mail_service.dart';
import 'result_state.dart';

class ResultCubit extends Cubit<ResultState> {
  String? currentUrl;
  String? token;
  Timer? timer;
  final PhotoMailService mailService = PhotoMailService();
  final GetImageService imageService = GetImageService();

  bool get isPublic => _isPublic;

  String _imagePaths = '';
  String _selectedAction = 'download';
  bool _isQrMode = true;
  String? _downloadUrl;
  String? _shareUrl;
  int _timerCountdown = 120;
  bool _isLandscape = false;
  bool _isPublic = true;

  ResultCubit() : super(const ResultState(imagePaths: ''));

  void _emitResult() {
    emit(
      ResultState(
        imagePaths: _imagePaths,
        selectedAction: _selectedAction,
        isQrMode: _isQrMode,
        downloadUrl: _downloadUrl,
        shareUrl: _shareUrl,
        timerCountdown: _timerCountdown,
        isLandscape: _isLandscape,
        isPublic: _isPublic,
      ),
    );
  }

  void backToResult() {
    _emitResult();
  }

  Future<void> initialRender(
    String imagePaths,
    bool isLandscape,
    String? objectId,
  ) async {
    emit(const ResultState.loading());

    try {
      // final downloadUrl = await downloadImageUrl(objectId ?? '');
      final sendUrl = await sendImageUrl();

      _imagePaths = imagePaths;
      _selectedAction = 'download';
      _isQrMode = true;
      _downloadUrl = sendUrl;
      _shareUrl = "downloadUrl";
      _timerCountdown = 120;
      _isLandscape = isLandscape;

      _emitResult();
      startCoundown();
    } catch (e) {
      debugPrint("Error is :$e");
      _emitResult();
    }
  }

  void startCoundown() {
    timer?.cancel();
    _timerCountdown = 120;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timerCountdown <= 0) {
        t.cancel();
        return;
      }
      _timerCountdown--;

      state.maybeMap((_) => _emitResult(), orElse: () {});
    });
  }

  Future<String> uploadImageToStorage(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('File gambar tidak ditemukan: $imagePath');
    }

    return 'https://ourmemoirs.com/photos/hasil.jpg';
  }

  // Future<String> downloadImageUrl(String objectId) async {
  //   if (objectId.isEmpty) return '';

  //   return imageService.getImageUrl(objectId);
  // }

  Future<String> sendImageUrl() async {
    return AppConfig.webUrl;
  }

  Future<void> sendMail(String rawEmail) async {
    final email = rawEmail.trim();
    if (email.isEmpty || !email.contains('@')) {
      emit(
        const ResultState.error(message: 'Please enter a valid email address.'),
      );
      return;
    }
    emit(const ResultState.loading());

    try {
      final ok = await mailService.sendMail(email);

      if (!ok) {
        emit(
          const ResultState.error(
            message: 'Failed to send email. Please try again.',
          ),
        );
        return;
      }

      emit(const ResultState.success());
    } catch (e) {
      debugPrint('Send mail error: $e');
      emit(
        const ResultState.error(
          message: 'Unable to send email. Please check your connection or try again.',
        ),
      );
    }
  }

  void changeAction(String action) {
    _selectedAction = action;
    _emitResult();
  }

  void setPublic(bool value) {
    if (_isPublic == value) return;
    debugPrint("CHECK $value");
    _isPublic = value;
    _emitResult();
  }

  void toggleAction(int index) {
    _isQrMode = index == 0;
    _emitResult();
  }

  @override
  Future<void> close() {
    timer?.cancel();
    return super.close();
  }
}
