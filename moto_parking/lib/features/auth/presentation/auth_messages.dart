import 'package:moto_parking/core/network/api_exception.dart';

/// Mensajes claros para el usuario (la API suele responder en inglés).
String friendlyAuthFailureMessage(
  Object error, {
  String emptyFallback = 'No se pudo iniciar sesión.',
}) {
  if (error is ApiException) {
    final raw = error.message.trim();
    final m = raw.toLowerCase();
    if (m.contains('invalid') ||
        m.contains('credential') ||
        m.contains('unauthorized') ||
        m.contains('incorrect') ||
        m.contains('wrong') ||
        m == 'unauthorized') {
      return 'Correo o contraseña incorrectos.';
    }
    if (error.statusCode == 401) {
      return 'Correo o contraseña incorrectos.';
    }
    return raw.isEmpty ? emptyFallback : raw;
  }
  return 'No pudimos conectar con el servidor. ¿Está la API en marcha y la URL correcta?';
}
