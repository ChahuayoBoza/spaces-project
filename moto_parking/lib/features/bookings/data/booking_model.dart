import 'package:equatable/equatable.dart';

import 'package:moto_parking/features/spaces/data/parking_space.dart';

class BookingModel extends Equatable {
  const BookingModel({
    required this.id,
    required this.parkingSpaceId,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.pricePerDay,
    required this.totalPrice,
    required this.status,
    this.notes,
    this.parkingSpaceTitle,
  });

  final String id;
  final String parkingSpaceId;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final MoneyValue pricePerDay;
  final MoneyValue totalPrice;
  final String status;
  final String? notes;

  /// Solo en respuesta `GET /bookings/as-host`.
  final String? parkingSpaceTitle;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      parkingSpaceId: json['parkingSpaceId'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      totalDays: (json['totalDays'] as num).toInt(),
      pricePerDay: MoneyValue.fromJson(json['pricePerDay']),
      totalPrice: MoneyValue.fromJson(json['totalPrice']),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      parkingSpaceTitle: json['parkingSpaceTitle'] as String?,
    );
  }

  @override
  List<Object?> get props => [id];
}
