/// Ruta interna segura tras login/registro (evita open-redirect).
String? safePostAuthRedirect(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }
  var p = Uri.decodeComponent(raw).trim();
  if (!p.startsWith('/') || p.startsWith('//')) {
    return null;
  }
  if (p.contains('://') || p.contains('..')) {
    return null;
  }
  final q = p.indexOf('?');
  if (q >= 0) {
    p = p.substring(0, q);
  }
  const allowedExact = <String>{
    '/explore',
    '/bookings',
    '/profile',
    '/my-spaces',
    '/host-bookings',
    '/owner-verification',
    '/rider-vehicle-verification',
    '/location-map',
  };
  if (allowedExact.contains(p)) {
    return p;
  }
  if (RegExp(r'^/spaces/[^/]+/reserve$').hasMatch(p)) {
    return p;
  }
  if (RegExp(r'^/spaces/[^/]+$').hasMatch(p)) {
    return p;
  }
  return null;
}

/// Rutas accesibles sin sesión (explorar y ver detalle público).
bool isPublicAppPath(String path) {
  if (path == '/explore' || path == '/splash') {
    return true;
  }
  if (path == '/login' || path.startsWith('/register')) {
    return true;
  }
  if (RegExp(r'^/spaces/[^/]+$').hasMatch(path)) {
    return true;
  }
  return false;
}

String loginPathWithFrom(String path) {
  return '/login?from=${Uri.encodeQueryComponent(path)}';
}
