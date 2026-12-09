import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';

class PaymentService {
  final Dio dio = DioClient.create();

  Future<bool> cancelPayment({
    required String secretKey,
    required String merchantCode,
    required String objectId,
  }) async {
    final res = await dio.put(
      'payment/transaction-cancel',
      data: {'objectId': objectId},
      options: Options(
        headers: {'secretKey': secretKey, 'merchantCode': merchantCode},
      ),
    );
    return res.statusCode == 200;
  }
}
