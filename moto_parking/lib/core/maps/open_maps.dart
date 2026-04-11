import 'package:url_launcher/url_launcher.dart';

/// Abre ruta hacia [latitude],[longitude] probando varios formatos (emulador / sin Maps).
Future<bool> openDirectionsToLocation({
  required double latitude,
  required double longitude,
}) async {
  final dest = '${latitude.toString()},${longitude.toString()}';

  Future<bool> tryOpen(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode);
    } catch (_) {
      return false;
    }
  }

  final uris = <Uri>[
    Uri.parse('geo:$dest'),
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': dest,
    }),
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': dest,
    }),
    Uri.https('maps.google.com', '/', {'daddr': dest}),
  ];

  for (final uri in uris) {
    if (await tryOpen(uri, LaunchMode.externalApplication)) {
      return true;
    }
  }
  for (final uri in uris) {
    if (await tryOpen(uri, LaunchMode.platformDefault)) {
      return true;
    }
  }
  return false;
}
