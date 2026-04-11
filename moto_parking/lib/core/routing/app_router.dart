import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/maps/map_location_args.dart';
import 'package:moto_parking/core/routing/redirect_utils.dart';
import 'package:moto_parking/core/routing/router_refresh.dart';
import 'package:moto_parking/features/auth/domain/auth_roles.dart';
import 'package:moto_parking/features/auth/presentation/login_screen.dart';
import 'package:moto_parking/features/auth/presentation/register_role_screen.dart';
import 'package:moto_parking/features/auth/presentation/register_screen.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/auth/presentation/splash_screen.dart';
import 'package:moto_parking/features/bookings/presentation/bookings_screen.dart';
import 'package:moto_parking/features/bookings/presentation/embedded_location_map_screen.dart';
import 'package:moto_parking/features/bookings/presentation/host_bookings_screen.dart';
import 'package:moto_parking/features/profile/presentation/profile_screen.dart';
import 'package:moto_parking/features/shell/main_shell.dart';
import 'package:moto_parking/features/spaces/presentation/explore_screen.dart';
import 'package:moto_parking/features/spaces/presentation/my_spaces_screen.dart';
import 'package:moto_parking/features/spaces/presentation/space_detail_screen.dart';
import 'package:moto_parking/features/spaces/presentation/space_reserve_screen.dart';
import 'package:moto_parking/features/verification/presentation/owner_property_verification_screen.dart';
import 'package:moto_parking/features/verification/presentation/rider_vehicle_verification_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(routerRefreshProvider);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    // Recupera "/" y rutas desconocidas (la UI por defecto de go_router enlaza a "/").
    onException: (context, state, router) {
      final session = ref.read(sessionProvider);
      if (session.isLoading) {
        router.go('/splash');
        return;
      }
      final path = state.uri.path;
      if (path.isEmpty || path == '/' || path == '') {
        router.go('/explore');
        return;
      }
      router.go('/explore');
    },
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final loc = state.matchedLocation;
      final path = state.uri.path;

      if (path.isEmpty || path == '/') {
        if (session.isLoading) {
          return '/splash';
        }
        return '/explore';
      }

      if (session.isLoading) {
        final onAuth =
            loc == '/login' || loc.startsWith('/register');
        if (onAuth) {
          return null;
        }
        if (loc == '/splash') {
          return null;
        }
        if (isPublicAppPath(path)) {
          return null;
        }
        return '/splash';
      }

      if (loc == '/splash') {
        return '/explore';
      }

      final loggedIn = session.hasValue && session.valueOrNull != null;
      final onAuth =
          loc == '/login' || loc.startsWith('/register');

      if (!loggedIn && !isPublicAppPath(path) && !onAuth) {
        return loginPathWithFrom(path);
      }
      if (loggedIn && onAuth) {
        final from = safePostAuthRedirect(state.uri.queryParameters['from']);
        return from ?? '/explore';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        // Builder por si el redirect no aplica en algún edge case (go_router exige poder resolver /).
        builder: (context, state) => const SizedBox.shrink(),
        redirect: (context, state) {
          final session = ref.read(sessionProvider);
          if (session.isLoading) {
            return '/splash';
          }
          return '/explore';
        },
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register/form',
        builder: (context, state) {
          final raw = state.uri.queryParameters['role'];
          final role = raw == AuthRoles.spaceOwner
              ? AuthRoles.spaceOwner
              : AuthRoles.motorcyclist;
          return RegisterScreen(role: role);
        },
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterRoleScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (context, state) => const BookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // Ruta más específica primero (evita que :id absorba "…/reserve").
      GoRoute(
        path: '/my-spaces',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MySpacesScreen(),
      ),
      GoRoute(
        path: '/host-bookings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HostBookingsScreen(),
      ),
      GoRoute(
        path: '/owner-verification',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OwnerPropertyVerificationScreen(),
      ),
      GoRoute(
        path: '/rider-vehicle-verification',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RiderVehicleVerificationScreen(),
      ),
      GoRoute(
        path: '/location-map',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is! MapLocationArgs) {
            return const _InvalidMapLocationScreen();
          }
          return EmbeddedLocationMapScreen(args: extra);
        },
      ),
      GoRoute(
        path: '/spaces/:id/reserve',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SpaceReserveScreen(spaceId: id);
        },
      ),
      GoRoute(
        path: '/spaces/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SpaceDetailScreen(spaceId: id);
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _InvalidMapLocationScreen extends StatelessWidget {
  const _InvalidMapLocationScreen();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        GoRouter.of(context).pop();
      }
    });
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
