import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/auth/data/token_storage.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';

/// Overrides de [dioProvider] para invalidar sesión en 401 (sin imports circulares).
List<Override> buildDioOverrides() {
  return [
    dioProvider.overrideWith((ref) {
      final env = ref.watch(appEnvironmentProvider);
      final storage = ref.watch(tokenStorageProvider);
      return createAppDio(
        env: env,
        storage: storage,
        onUnauthorized: () => ref.invalidate(sessionProvider),
      );
    }),
  ];
}
