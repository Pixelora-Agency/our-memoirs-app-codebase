import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';

class DioClient {
  DioClient._();

  static Dio create({String baseUrl = AppConfig.apiBaseUrl}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));

    return dio;
  }
}
