import 'package:dio/dio.dart';
import 'package:moto_parking/core/config/app_environment.dart';
import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/features/auth/data/token_storage.dart';

/// Rutas donde un 401 es fallo de credenciales, no sesión expirada.
bool isPublicAuthRequest(RequestOptions o) {
  final path = o.uri.path.toLowerCase();
  return path.contains('/auth/login') ||
      path.contains('/auth/register') ||
      path.contains('/auth/reset-password');
}

/// Crea [Dio] con base URL, timeouts e interceptores de token / 401.
///
/// No invalida la sesión ni borra tokens si el 401 viene de login/register
/// (evita recrear [sessionProvider] a mitad del intento y dejar la UI cargando).
Dio createAppDio({
  required AppEnvironment env,
  required TokenStorage storage,
  void Function()? onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Multipart: Dio debe fijar Content-Type con boundary (no application/json).
        if (options.data is FormData) {
          options.headers.remove(Headers.contentTypeHeader);
        }
        // No enviar token viejo en login/registro (evita 401 confusos del backend).
        if (isPublicAuthRequest(options)) {
          return handler.next(options);
        }
        final token = await storage.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final req = error.requestOptions;
          if (!isPublicAuthRequest(req)) {
            await storage.clear();
            onUnauthorized?.call();
          }
        }
        return handler.next(error);
      },
    ),
  );

  return dio;
}

extension DioGuardX on Dio {
  Future<Response<T>> guard<T>(Future<Response<T>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiResponseParser.fromDio(e);
    }
  }
}
