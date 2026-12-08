import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';
import 'package:our_memoirs_codebase/core/utils/convert_image.dart'; // sesuaikan path

class UploadPhotoService {
  final Dio dio = DioClient.create();

  Future<void> uploadPhoto({
    required String secretKey,
    required String merchantCode,
    required String objectId,
    required Uint8List bytes,
    int count = 1,
  }) async {
    try {
      final jpegBytes = await convertToJpeg(bytes);

      final res = await dio.post(
        'photo/upload-url',
        options: Options(
          headers: {'merchantCode': merchantCode, 'secretKey': secretKey},
        ),
        data: {
          'objectId': objectId,
          'contentType': 'image/jpeg',
          'count': count,
        },
      );
      final uploadUrl = (res.data as List).first['uploadUrl'] as String;

      await Dio().put(
        uploadUrl,
        data: Stream.fromIterable([jpegBytes]),
        options: Options(
          headers: {
            'Content-Type': 'image/jpeg',
            Headers.contentLengthHeader: jpegBytes.length,
          },
        ),
      );
    } catch (e) {
      debugPrint('upload failed: $e');
    }
  }
}
