import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';
import 'package:our_memoirs_codebase/core/session/session_cubit.dart';
import 'package:our_memoirs_codebase/core/utils/convert_image.dart';

class UploadPhotoDatabase {
  final Dio dio = DioClient.create();

  Future<List<String>> requestUploadUrls({
    required String secretKey,
    required String merchantCode,
    required String objectId,
    required int count,
  }) async {
    final res = await dio.post(
      'photo/upload-url',
      options: Options(
        headers: {'merchantCode': merchantCode, 'secretKey': secretKey},
      ),
      data: {
        'objectId': objectId,
        'merchantCode': merchantCode,
        'secretKey': secretKey,
        'contentType': 'image/jpeg',
        'count': count,
      },
    );

    final list = res.data as List;
    if (list.length < count) {
      throw Exception('Jumlah URL kurang: ${list.length} dari $count');
    }

    return list
        .map((e) => (e as Map<String, dynamic>)['uploadUrl'] as String)
        .toList();
  }
}

class UploadPhotoRepo {
  final Dio dio = Dio();
  final UploadPhotoDatabase _db = UploadPhotoDatabase();

  /// photos[0] = frame (main), sisanya foto slot.
  /// Foto ke-i di-PUT ke link ke-i.
  Future<void> uploadSession({
    required SessionCubit session,
    required String objectId,
    required List<Uint8List> photos,
  }) async {
    debugPrint('[UPLOAD] mulai: ${photos.length} foto, objectId=$objectId');

    if (photos.isEmpty) {
      debugPrint('[UPLOAD] photos kosong, skip');
      return;
    }

    // 1. Pastikan link ada (cuma nembak backend di sesi pertama)
    await _ensureUrls(session, objectId);

    // 2. Upload langsung
    final urls = session.urlsForPhotos(photos.length);
    if (urls == null) {
      debugPrint(
        '[UPLOAD] foto (${photos.length}) lebih banyak dari link yang tersedia',
      );
      return;
    }

    for (var i = 0; i < photos.length; i++) {
      debugPrint(
        '[UPLOAD] PUT ${i + 1}/${photos.length} (${photos[i].length} bytes)',
      );
      await uploadToUrl(uploadUrl: urls[i], bytes: photos[i]);
      debugPrint('[UPLOAD] sukses ${i + 1}/${photos.length}');
    }

    debugPrint('[UPLOAD] semua selesai');
  }

  Future<void> _ensureUrls(SessionCubit session, String objectId) async {
    if (session.hasUploadUrls) {
      debugPrint('[UPLOAD] pakai stok link (sesi 2+)');
      return;
    }

    debugPrint('[UPLOAD] sesi pertama, minta link');
    final urls = await _db.requestUploadUrls(
      secretKey: AppConfig.merchantSecretKey,
      merchantCode: AppConfig.merchantCode,
      objectId: objectId,
      count: SessionCubit.totalUploadUrls,
    );
    session.setUploadUrls(urls);
    debugPrint('[UPLOAD] link diterima: ${urls.length}');
  }

  Future<void> uploadToUrl({
    required String uploadUrl,
    required Uint8List bytes,
  }) async {
    try {
      final jpegBytes = await convertToJpeg(bytes);
      debugPrint(
        '[UPLOAD] jpeg ${jpegBytes.length} bytes, PUT ke ${uploadUrl.split('?').first}',
      );

      final res = await dio.put(
        uploadUrl,
        data: Stream.fromIterable([jpegBytes]),
        options: Options(
          headers: {
            'Content-Type': 'image/jpeg',
            Headers.contentLengthHeader: jpegBytes.length,
          },
        ),
      );
      debugPrint('[UPLOAD] status R2: ${res.statusCode}');
    } on DioException catch (e) {
      debugPrint(
        '[UPLOAD] gagal: ${e.response?.statusCode} ${e.response?.data}',
      );
      rethrow;
    } catch (e) {
      debugPrint('[UPLOAD] error: $e');
      rethrow;
    }
  }
}
