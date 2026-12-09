import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';

class GetImageService {
  final Dio dio = DioClient.create();

  Future<String> getImageUrl(String objectId) async {
    try {
      final res = await dio.get(
        'web/get-image',
        queryParameters: {'object-id': objectId},
      );

      final data = res.data;
      if (data is Map && data['getUrl'] != null) {
        return data['getUrl'].toString();
      }
      if (data is String && data.isNotEmpty) {
        return data;
      }

      throw Exception('URL gambar tidak ditemukan');
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Gagal mengambil URL gambar';

      if (data is Map && data['message'] != null) {
        message = data['message'] is List
            ? (data['message'] as List).join(', ')
            : data['message'].toString();
      } else if (data is String && data.isNotEmpty) {
        message = data;
      } else if (e.message != null) {
        message = e.message!;
      }

      throw Exception(message);
    }
  }
}
