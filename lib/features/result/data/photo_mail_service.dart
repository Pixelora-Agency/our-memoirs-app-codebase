import 'package:dio/dio.dart';
import 'package:our_memoirs_codebase/core/network/dio_client.dart';

class PhotoMailService {
  final Dio dio = DioClient.create();

  Future<bool> sendMail(String email) async {
    final res = await dio.post('photo/send-mail', data: {'email': email});
    return res.data == true ||
        res.data.toString().trim().toLowerCase() == 'true';
  }
}
