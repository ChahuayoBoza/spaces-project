/// Argumentos para [EmbeddedLocationMapScreen] (pasados vía go_router `extra`).
class MapLocationArgs {
  const MapLocationArgs({
    required this.latitude,
    required this.longitude,
    this.title,
    this.subtitle,
  });

  final double latitude;
  final double longitude;
  final String? title;
  final String? subtitle;
}
