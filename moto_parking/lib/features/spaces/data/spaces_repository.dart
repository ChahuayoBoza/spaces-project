import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';

final spacesRepositoryProvider = Provider<SpacesRepository>((ref) {
  return SpacesRepository(ref.watch(dioProvider));
});

class SpacesRepository {
  SpacesRepository(this._dio);

  final Dio _dio;

  /// Espacios del usuario autenticado (`GET /parking-spaces/my/list`).
  Future<List<ParkingSpace>> fetchMine({
    int limit = 50,
    int offset = 0,
    String? status,
    bool? isAvailable,
  }) async {
    final qp = <String, dynamic>{
      'limit': limit,
      'offset': offset,
    };
    if (status != null && status.isNotEmpty) {
      qp['status'] = status;
    }
    if (isAvailable != null) {
      qp['isAvailable'] = isAvailable;
    }
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>(
            '/parking-spaces/my/list',
            queryParameters: qp,
          ),
    );
    return ApiResponseParser.dataAsList(res, ParkingSpace.fromJson);
  }

  /// Búsqueda general (sin filtros → lista disponible vía backend).
  Future<List<ParkingSpace>> search({int limit = 20, int offset = 0}) async {
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>(
        '/parking-spaces/search',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      ),
    );
    return ApiResponseParser.dataAsList(res, ParkingSpace.fromJson);
  }

  Future<ParkingSpace> getById(String id) async {
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>('/parking-spaces/$id'),
    );
    final map = ApiResponseParser.parseObject(res);
    return ParkingSpace.fromJson(map['data'] as Map<String, dynamic>);
  }

  /// Requiere sesión con rol `space_owner` o `admin`.
  Future<ParkingSpace> createParkingSpace(Map<String, dynamic> body) async {
    final res = await _dio.guard(
      () => _dio.post<Map<String, dynamic>>(
            '/parking-spaces',
            data: body,
          ),
    );
    final map = ApiResponseParser.parseObject(res);
    return ParkingSpace.fromJson(map['data'] as Map<String, dynamic>);
  }

  /// Actualiza un espacio (propietario o admin).
  Future<ParkingSpace> updateParkingSpace(
    String id,
    Map<String, dynamic> body,
  ) async {
    final res = await _dio.guard(
      () => _dio.put<Map<String, dynamic>>(
            '/parking-spaces/$id',
            data: body,
          ),
    );
    final map = ApiResponseParser.parseObject(res);
    return ParkingSpace.fromJson(map['data'] as Map<String, dynamic>);
  }

  /// Elimina un espacio (propietario o admin). El backend responde 204 con JSON opcional.
  Future<void> deleteParkingSpace(String id) async {
    final res = await _dio.guard(
      () => _dio.delete<dynamic>('/parking-spaces/$id'),
    );
    final raw = res.data;
    if (raw is Map) {
      final m = Map<String, dynamic>.from(raw);
      final ok = m['success'] as bool? ?? false;
      if (!ok) {
        throw ApiException(
          message: m['error']?.toString() ?? 'Error al eliminar',
          statusCode: res.statusCode,
        );
      }
    }
  }
}
