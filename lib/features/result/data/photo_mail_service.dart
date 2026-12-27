import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';

class PhotoMailService {
  final Dio dio = DioClient.create();
  Future<bool> sendMail(String email, String objectId) async {
    try {
      final res = await dio.post(
        'photo/send-mail',
        data: {
          'email': email,
          'objectId': objectId,
        },
        options: Options(
          headers: {
            'merchantCode': AppConfig.merchantCode,
            'secretKey': AppConfig.merchantSecretKey,
          },
        ),
      );

      return res.data == true ||
          res.data.toString().trim().toLowerCase() == 'true';
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Gagal mengirim email';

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