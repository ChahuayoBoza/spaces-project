/// Resultado de [GeocodingRepository.suggest] (API `/geocoding/suggestions`).
class AddressSuggestion {
  const AddressSuggestion({
    required this.label,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.country,
    required this.district,
  });

  final String label;
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String country;
  final String district;

  static double? _toDouble(dynamic v) {
    if (v == null) {
      return null;
    }
    if (v is num) {
      return v.toDouble();
    }
    if (v is String) {
      return double.tryParse(v.trim().replaceAll(',', '.'));
    }
    return null;
  }

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    final lat = _toDouble(json['latitude']);
    final lng = _toDouble(json['longitude']);
    if (lat == null || lng == null) {
      throw FormatException('latitude/longitude inválidos en sugerencia');
    }
    return AddressSuggestion(
      label: json['label'] as String? ?? '',
      latitude: lat,
      longitude: lng,
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      country: json['country'] as String? ?? '',
      district: json['district'] as String? ?? '',
    );
  }

  /// No lanza si falta una fila mal formada (Photon/OSM a veces devuelve basura).
  static AddressSuggestion? tryFromJson(Map<String, dynamic> json) {
    try {
      return AddressSuggestion.fromJson(json);
    } on Object {
      return null;
    }
  }
}
