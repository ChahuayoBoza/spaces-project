import 'package:equatable/equatable.dart';

import 'package:moto_parking/features/auth/domain/user_entity.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserEntity user;

  @override
  List<Object?> get props => [user.id, accessToken];
}
