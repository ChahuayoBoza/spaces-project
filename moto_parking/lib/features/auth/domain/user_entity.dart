import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.role,
    this.phone,
    this.profileImage,
    this.isEmailVerified = false,
    this.isActive = true,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final String role;
  final String? phone;
  final String? profileImage;
  final bool isEmailVerified;
  final bool isActive;

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      fullName: json['fullName'] as String? ??
          '${json['firstName']} ${json['lastName']}',
      role: json['role'] as String,
      phone: json['phone'] as String?,
      profileImage: json['profileImage'] as String?,
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  /// Propietario o administrador: puede crear/editar espacios ([POST /parking-spaces]).
  bool get canPublishParkingSpace =>
      role == 'space_owner' || role == 'admin';

  @override
  List<Object?> get props => [id, email, role];
}
