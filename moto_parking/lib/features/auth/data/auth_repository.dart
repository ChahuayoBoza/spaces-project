import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/auth/data/token_storage.dart';
import 'package:moto_parking/features/auth/domain/auth_session.dart';
import 'package:moto_parking/features/auth/domain/user_entity.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.watch(dioProvider),
    storage: ref.watch(tokenStorageProvider),
  );
});

class AuthRepository {
  AuthRepository({
    required Dio dio,
    required TokenStorage storage,
  })  : _dio = dio,
        _storage = storage;

  final Dio _dio;
  final TokenStorage _storage;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.guard(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      ),
    );
    final map = ApiResponseParser.parseObject(res);
    final data = map['data'] as Map<String, dynamic>;
    final user = UserEntity.fromJson(data['user'] as Map<String, dynamic>);
    final token = data['token'] as String;
    final refresh = data['refreshToken'] as String;
    await _storage.writeTokens(accessToken: token, refreshToken: refresh);
    return AuthSession(
      accessToken: token,
      refreshToken: refresh,
      user: user,
    );
  }

  Future<AuthSession> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
    String role = 'motorcyclist',
  }) async {
    final res = await _dio.guard(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'email': email.trim(),
          'password': password,
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          'role': role,
        },
      ),
    );
    final map = ApiResponseParser.parseObject(res);
    final data = map['data'] as Map<String, dynamic>;
    final user = UserEntity.fromJson(data['user'] as Map<String, dynamic>);
    final token = data['token'] as String;
    final refresh = data['refreshToken'] as String;
    await _storage.writeTokens(accessToken: token, refreshToken: refresh);
    return AuthSession(
      accessToken: token,
      refreshToken: refresh,
      user: user,
    );
  }

  Future<UserEntity> fetchProfile() async {
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>('/auth/profile'),
    );
    final map = ApiResponseParser.parseObject(res);
    final data = map['data'] as Map<String, dynamic>;
    return UserEntity.fromJson(data);
  }

  Future<void> logout() async {
    try {
      await _dio.guard(() => _dio.post<void>('/auth/logout'));
    } catch (_) {
      // Backend caído: igual limpiamos sesión local.
    }
    await _storage.clear();
  }
}
