import 'package:equatable/equatable.dart';

class OwnerPropertyVerification extends Equatable {
  const OwnerPropertyVerification({
    required this.id,
    required this.userId,
    required this.dniNumber,
    required this.dniFrontImageUrl,
    required this.dniBackImageUrl,
    required this.utilityBillImageUrls,
    required this.status,
    this.adminNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String dniNumber;
  final String dniFrontImageUrl;
  final String dniBackImageUrl;
  final List<String> utilityBillImageUrls;
  final String status;
  final String? adminNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory OwnerPropertyVerification.fromJson(Map<String, dynamic> json) {
    final bills = json['utilityBillImageUrls'];
    return OwnerPropertyVerification(
      id: json['id'] as String,
      userId: json['userId'] as String,
      dniNumber: json['dniNumber'] as String,
      dniFrontImageUrl: json['dniFrontImageUrl'] as String,
      dniBackImageUrl: json['dniBackImageUrl'] as String,
      utilityBillImageUrls: bills is List
          ? bills.map((e) => e.toString()).toList()
          : const [],
      status: json['status'] as String? ?? 'pending',
      adminNotes: json['adminNotes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, status, updatedAt];
}
