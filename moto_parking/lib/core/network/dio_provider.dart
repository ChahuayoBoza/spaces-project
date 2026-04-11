import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/config/app_environment.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/features/auth/data/token_storage.dart';

final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.resolve(),
);

/// Por defecto sin callback de sesión (evita imports circulares).
/// En [main.dart] se hace override con `onUnauthorized` que invalida la sesión.
final dioProvider = Provider<Dio>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  final storage = ref.watch(tokenStorageProvider);
  return createAppDio(env: env, storage: storage);
});
