import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

Uint8List pngToJpeg(Uint8List pngBytes) {
  final decoded = img.decodeImage(pngBytes);
  if (decoded == null) throw Exception('Gagal decode gambar');
  return Uint8List.fromList(img.encodeJpg(decoded, quality: 90));
}

Future<Uint8List> convertToJpeg(Uint8List pngBytes) {
  return compute(pngToJpeg, pngBytes);
}
