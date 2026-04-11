import 'package:flutter/material.dart';

import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/presentation/create_space_screen.dart';

/// Abre el formulario de publicar espacio por encima del shell.
///
/// No usa [GoRouter] porque con [StatefulShellRoute.indexedStack] las rutas
/// hijas tipo `/explore/publish` no se resuelven bien en algunas versiones.
void openPublishSpaceScreen(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const CreateSpaceScreen(),
    ),
  );
}

/// Abre el mismo formulario en modo edición (`PUT`).
void openEditSpaceScreen(BuildContext context, ParkingSpace space) {
  Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => CreateSpaceScreen(existing: space),
    ),
  );
}
