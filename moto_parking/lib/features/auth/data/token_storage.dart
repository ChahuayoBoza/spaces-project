import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(const FlutterSecureStorage());
});

/// Persistencia segura de tokens (Keychain / Keystore).
class TokenStorage {
  TokenStorage(this._secure);

  final FlutterSecureStorage _secure;

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  Future<void> writeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _secure.write(key: _accessKey, value: accessToken),
      _secure.write(key: _refreshKey, value: refreshToken),
    ]);
  }

  Future<String?> readAccessToken() => _secure.read(key: _accessKey);

  Future<String?> readRefreshToken() => _secure.read(key: _refreshKey);

  Future<void> clear() async {
    await Future.wait([
      _secure.delete(key: _accessKey),
      _secure.delete(key: _refreshKey),
    ]);
  }
}
