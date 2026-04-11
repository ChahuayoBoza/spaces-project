import 'dart:io';

import 'package:flutter/foundation.dart';

/// Configuración de entorno: URLs y flags.
///
/// Sobrescribe la API en build:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1`
class AppEnvironment {
  const AppEnvironment({required this.apiBaseUrl});

  final String apiBaseUrl;

  static AppEnvironment resolve() {
    const fromDefine = String.fromEnvironment('API_BASE_URL');
    if (fromDefine.isNotEmpty) {
      return AppEnvironment(apiBaseUrl: _normalizeBaseUrl(fromDefine));
    }
    if (kIsWeb) {
      return const AppEnvironment(apiBaseUrl: 'http://localhost:3000/api/v1');
    }
    if (Platform.isAndroid) {
      // Emulador Android → máquina host. En dispositivo físico usa --dart-define con tu IP LAN.
      return const AppEnvironment(apiBaseUrl: 'http://10.0.2.2:3000/api/v1');
    }
    return const AppEnvironment(apiBaseUrl: 'http://localhost:3000/api/v1');
  }

  static String _normalizeBaseUrl(String url) {
    var u = url.trim();
    if (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    return u;
  }
}
