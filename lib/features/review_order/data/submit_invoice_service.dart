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
    try {
      final res = await dio.post(
        'payment/generate-payment-invoice',
        data: {'photoCount': photoCount, 'voucher': voucher},
        options: Options(
          headers: {'socketId': socketId, 'merchantCode': merchantCode},
        ),
      );

      if (res.data is Map) {
        return Map<String, dynamic>.from(res.data as Map);
      }
      return <String, dynamic>{};
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Gagal membuat invoice';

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
