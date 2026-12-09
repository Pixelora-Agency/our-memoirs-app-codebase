import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';

class RecoveryService {
  final Dio dio = DioClient.create();

  Future<Map<String, dynamic>?> checkRecentTransaction({
    required String secretKey,
    required String merchantCode,
  }) async {
    final res = await dio.get(
      'payment/reconnect-transaction-check',
      options: Options(
        headers: {'secretKey': secretKey, 'merchantCode': merchantCode},
      ),
    );
    final data = res.data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }
}
