import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';

class PhotoPublicService {
  final Dio dio = DioClient.create();

  Future<void> photoPublic(String objectId, bool isPublic) async {
    await dio.post(
      'photo/set-public',
      data: {'objectId': objectId, 'isPublic': isPublic},
      options: Options(
        headers: {
          'merchantCode': AppConfig.merchantCode,
          'secretKey': AppConfig.merchantSecretKey,
        },
      ),
    );
  }
}
