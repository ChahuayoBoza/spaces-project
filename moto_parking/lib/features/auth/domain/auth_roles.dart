/// Roles que acepta el API en [POST /auth/register].
abstract final class AuthRoles {
  static const motorcyclist = 'motorcyclist';
  static const spaceOwner = 'space_owner';

  static bool isAllowed(String role) =>
      role == motorcyclist || role == spaceOwner;
}
