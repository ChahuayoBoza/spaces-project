import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/features/auth/data/auth_repository.dart';
import 'package:moto_parking/features/auth/data/token_storage.dart';
import 'package:moto_parking/features/auth/domain/auth_session.dart';

final sessionProvider =
    AsyncNotifierProvider<SessionNotifier, AuthSession?>(SessionNotifier.new);

class SessionNotifier extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final storage = ref.read(tokenStorageProvider);
    final token = await storage.readAccessToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.fetchProfile();
      final refresh = await storage.readRefreshToken() ?? '';
      return AuthSession(
        accessToken: token,
        refreshToken: refresh,
        user: user,
      );
    } on Object {
      await storage.clear();
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.login(email: email, password: password);
    });
  }

  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
    String role = 'motorcyclist',
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        role: role,
      );
    });
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = const AsyncData(null);
  }

  /// Vuelve a "sin sesión" tras mostrar un error de login/registro (evita quedar en [AsyncError]).
  void dismissAuthError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }
}
