import 'package:equatable/equatable.dart';

class MoneyValue extends Equatable {
  const MoneyValue({required this.amount, required this.currency});

  final double amount;
  final String currency;

  factory MoneyValue.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return MoneyValue(
        amount: (json['amount'] as num).toDouble(),
        currency: json['currency'] as String,
      );
    }
    if (json is num) {
      return MoneyValue(amount: json.toDouble(), currency: 'USD');
    }
    return const MoneyValue(amount: 0, currency: 'USD');
  }

  @override
  List<Object?> get props => [amount, currency];
}

/// Etiqueta corta para listados (ej. PEN → S/).
extension MoneyValueDisplay on MoneyValue {
  String formattedCompact({int fractionDigits = 0}) {
    final sym = switch (currency) {
      'PEN' => 'S/',
      'USD' => r'$',
      'EUR' => '€',
      'MXN' => r'MX$',
      'BRL' => r'R$',
      'GBP' => '£',
      _ => '$currency ',
    };
    final a = amount.toStringAsFixed(fractionDigits);
    return sym.endsWith(' ') ? '$sym$a' : '$sym$a';
  }

  /// Precio por hora en tarjetas del listado (Perú: `S/. 2.00 - hora`).
  String formattedExploreListHour({required String hourUnit}) {
    final decimals = amount.toStringAsFixed(2);
    if (currency == 'PEN') {
      return 'S/. $decimals - $hourUnit';
    }
    return '${formattedCompact(fractionDigits: 2)} - $hourUnit';
  }
}

class LocationValue extends Equatable {
  const LocationValue({
    required this.latitude,
    required this.longitude,
    this.address,
    this.city,
    this.country,
    this.district,
  });

  final double latitude;
  final double longitude;
  final String? address;
  final String? city;
  final String? country;
  final String? district;

  factory LocationValue.fromJson(Map<String, dynamic> json) {
    return LocationValue(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      district: json['district'] as String?,
    );
  }

  String get shortLabel {
    final parts = [address, district, city].whereType<String>().where((s) => s.isNotEmpty);
    if (parts.isEmpty) {
      return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
    }
    return parts.first;
  }

  @override
  List<Object?> get props => [latitude, longitude];
}

class ParkingDimensions extends Equatable {
  const ParkingDimensions({
    required this.length,
    required this.width,
    this.height,
  });

  final double length;
  final double width;
  final double? height;

  factory ParkingDimensions.fromJson(Map<String, dynamic> json) {
    return ParkingDimensions(
      length: (json['length'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: json['height'] != null ? (json['height'] as num).toDouble() : null,
    );
  }

  @override
  List<Object?> get props => [length, width, height];
}

class ParkingSpace extends Equatable {
  const ParkingSpace({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.type,
    required this.capacity,
    required this.dimensions,
    required this.pricePerHour,
    required this.pricePerDay,
    required this.pricePerWeek,
    required this.pricePerMonth,
    required this.status,
    required this.isAvailable,
    this.description,
    this.features = const [],
    this.images = const [],
    this.location = const LocationValue(latitude: 0, longitude: 0),
    this.rules,
    this.accessInstructions,
  });

  final String id;
  final String ownerId;
  final String title;
  final String? description;
  final String type;
  final int capacity;
  final ParkingDimensions dimensions;
  final MoneyValue pricePerHour;
  final MoneyValue pricePerDay;
  final MoneyValue pricePerWeek;
  final MoneyValue pricePerMonth;
  final String status;
  final bool isAvailable;
  final List<String> features;
  final List<String> images;
  final LocationValue location;
  final String? rules;
  final String? accessInstructions;

  factory ParkingSpace.fromJson(Map<String, dynamic> json) {
    final ph = MoneyValue.fromJson(json['pricePerHour']);
    final pd = MoneyValue.fromJson(json['pricePerDay']);
    final pw = json['pricePerWeek'] != null
        ? MoneyValue.fromJson(json['pricePerWeek'])
        : MoneyValue(amount: pd.amount, currency: pd.currency);
    final pm = json['pricePerMonth'] != null
        ? MoneyValue.fromJson(json['pricePerMonth'])
        : MoneyValue(amount: pd.amount * 4, currency: pd.currency);
    final dimsRaw = json['dimensions'];
    final dims = dimsRaw is Map
        ? ParkingDimensions.fromJson(Map<String, dynamic>.from(dimsRaw as Map))
        : const ParkingDimensions(length: 2.5, width: 1.2);
    return ParkingSpace(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      type: json['type'] as String,
      capacity: (json['capacity'] as num).toInt(),
      dimensions: dims,
      pricePerHour: ph,
      pricePerDay: pd,
      pricePerWeek: pw,
      pricePerMonth: pm,
      status: json['status'] as String,
      isAvailable: json['isAvailable'] as bool? ?? true,
      features: (json['features'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      location: LocationValue.fromJson(
        Map<String, dynamic>.from(json['location'] as Map),
      ),
      rules: json['rules'] as String?,
      accessInstructions: json['accessInstructions'] as String?,
    );
  }

  @override
  List<Object?> get props => [id];
}
