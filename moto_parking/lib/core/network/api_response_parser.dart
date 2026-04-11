import 'package:dio/dio.dart';

import 'package:moto_parking/core/network/api_exception.dart';

/// Formato estándar del backend: `{ success, data?, message?, error?, errors? }`.
class ApiResponseParser {
  static Map<String, dynamic> parseObject(Response<dynamic> response) {
    final data = response.data;
    // Dio puede deserializar como Map<dynamic, dynamic>, no Map<String, dynamic>.
    if (data is! Map) {
      throw ApiException(
        message: 'Respuesta inválida del servidor',
        statusCode: response.statusCode,
      );
    }
    final map = Map<String, dynamic>.from(data);
    final success = map['success'] as bool? ?? false;
    if (!success) {
      final err = map['error'] as String? ?? 'Error desconocido';
      final rawErrors = map['errors'];
      Map<String, List<String>>? fieldErrors;
      if (rawErrors is Map<String, dynamic>) {
        fieldErrors = rawErrors.map(
          (k, v) => MapEntry(
            k,
            v is List ? v.map((e) => e.toString()).toList() : [v.toString()],
          ),
        );
      }
      throw ApiException(
        message: err,
        statusCode: response.statusCode,
        fieldErrors: fieldErrors,
      );
    }
    return map;
  }

  static T dataAs<T>(
    Response<dynamic> response,
    T Function(dynamic json) fromJson,
  ) {
    final map = parseObject(response);
    final raw = map['data'];
    return fromJson(raw);
  }

  static List<T> dataAsList<T>(
    Response<dynamic> response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final map = parseObject(response);
    final raw = map['data'];
    if (raw is! List) {
      throw ApiException(
        message: 'Se esperaba una lista en data',
        statusCode: response.statusCode,
      );
    }
    return raw
        .map((dynamic e) {
          if (e is! Map) {
            throw ApiException(
              message: 'Elemento de lista inválido',
              statusCode: response.statusCode,
            );
          }
          return fromJson(Map<String, dynamic>.from(e));
        })
        .toList();
  }

  static ApiException fromDio(DioException e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;
    if (data is Map) {
      final m = Map<String, dynamic>.from(data);
      final msg = m['error'] as String? ??
          m['message'] as String? ??
          e.message ??
          'Error de red';
      return ApiException(message: msg, statusCode: code);
    }
    return ApiException(
      message: e.message ?? 'Sin conexión con el servidor',
      statusCode: code,
    );
  }
}
