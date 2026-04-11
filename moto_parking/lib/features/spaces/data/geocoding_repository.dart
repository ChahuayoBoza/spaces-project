import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/spaces/data/address_suggestion.dart';

final geocodingRepositoryProvider = Provider<GeocodingRepository>((ref) {
  return GeocodingRepository(ref.watch(dioProvider));
});

class GeocodingRepository {
  GeocodingRepository(this._dio);

  final Dio _dio;

  /// Autocompletado (Photon vía tu API). Mínimo 3 caracteres en backend.
  Future<List<AddressSuggestion>> suggest(String query, {int limit = 8}) async {
    final q = query.trim();
    if (q.length < 3) {
      return [];
    }
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>(
            '/geocoding/suggestions',
            queryParameters: {'q': q, 'limit': limit},
          ),
    );
    final map = ApiResponseParser.parseObject(res);
    final raw = map['data'];
    if (raw is! List) {
      throw ApiException(
        message: 'Se esperaba una lista en data',
        statusCode: res.statusCode,
      );
    }
    return raw
        .map((dynamic e) {
          if (e is! Map) {
            return null;
          }
          return AddressSuggestion.tryFromJson(Map<String, dynamic>.from(e));
        })
        .whereType<AddressSuggestion>()
        .toList();
  }
}
