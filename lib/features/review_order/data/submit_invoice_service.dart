import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';

class SubmitInvoiceService {
  final Dio dio = DioClient.create();

  Future<dynamic> submitInvoice({
    required int photoCount,
    required String voucher,
    required String socketId,
    required String merchantCode,
  }) async {
    final res = await dio.post(
      'payment/generate-payment-invoice',
      data: {'photoCount': photoCount, 'voucher': voucher},
      options: Options(
        headers: {'socketId': socketId, 'merchantCode': merchantCode},
      ),
    );
    return Map<String, dynamic>.from(res.data);
  }
}
