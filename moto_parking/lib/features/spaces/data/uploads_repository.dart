import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';

final uploadsRepositoryProvider = Provider<UploadsRepository>((ref) {
  return UploadsRepository(ref.watch(dioProvider));
});

class UploadsRepository {
  UploadsRepository(this._dio);

  final Dio _dio;

  /// Sube una imagen (JPEG/PNG/WebP, máx. 5 MB en servidor). Devuelve URL absoluta.
  Future<String> uploadParkingImage({
    required List<int> bytes,
    required String filename,
  }) async {
    final res = await _dio.guard(
      () => _dio.post<Map<String, dynamic>>(
            '/uploads/image',
            data: FormData.fromMap({
              'file': MultipartFile.fromBytes(bytes, filename: filename),
            }),
          ),
    );
    final map = ApiResponseParser.parseObject(res);
    final data = map['data'];
    if (data is! Map) {
      throw StateError('Respuesta de subida inválida');
    }
    final url = Map<String, dynamic>.from(data)['url'] as String?;
    if (url == null || url.isEmpty) {
      throw StateError('URL de imagen no recibida');
    }
    return url;
  }
}
