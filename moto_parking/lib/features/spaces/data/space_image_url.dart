import 'package:moto_parking/core/config/app_environment.dart';

/// Origen del servidor (sin `/api/v1`).
String _apiOrigin(AppEnvironment env) {
  final u = Uri.parse(env.apiBaseUrl);
  return Uri(
    scheme: u.scheme,
    host: u.host,
    port: u.hasPort ? u.port : null,
  ).toString();
}

/// Convierte la ruta que venga del API en URL absoluta para [Image.network].
///
/// El backend suele devolver URLs completas; si alguna es relativa (`/uploads/...`),
/// se antepone el mismo host que la API.
String resolveSpaceImageUrl(String raw, AppEnvironment env) {
  final t = raw.trim();
  if (t.isEmpty) {
    return t;
  }
  if (t.startsWith('http://') || t.startsWith('https://')) {
    return t;
  }
  final origin = _apiOrigin(env);
  if (t.startsWith('/')) {
    return '$origin$t';
  }
  return '$origin/$t';
}
