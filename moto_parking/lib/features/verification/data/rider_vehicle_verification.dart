import 'package:equatable/equatable.dart';

class RiderVehicleVerification extends Equatable {
  const RiderVehicleVerification({
    required this.id,
    required this.userId,
    required this.ownershipCardImageUrl,
    required this.motorcycleBrand,
    required this.motorcycleModel,
    required this.motorcycleYear,
    required this.licensePlate,
    required this.motorcycleColor,
    required this.status,
    this.adminNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String ownershipCardImageUrl;
  final String motorcycleBrand;
  final String motorcycleModel;
  final int motorcycleYear;
  final String licensePlate;
  final String motorcycleColor;
  final String status;
  final String? adminNotes;
  final String createdAt;
  final String updatedAt;

  factory RiderVehicleVerification.fromJson(Map<String, dynamic> json) {
    return RiderVehicleVerification(
      id: json['id'] as String,
      userId: json['userId'] as String,
      ownershipCardImageUrl: json['ownershipCardImageUrl'] as String,
      motorcycleBrand: json['motorcycleBrand'] as String,
      motorcycleModel: json['motorcycleModel'] as String,
      motorcycleYear: (json['motorcycleYear'] as num).toInt(),
      licensePlate: json['licensePlate'] as String,
      motorcycleColor: json['motorcycleColor'] as String,
      status: json['status'] as String,
      adminNotes: json['adminNotes'] as String?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );
  }

  @override
  List<Object?> get props => [id, status, updatedAt];
}
