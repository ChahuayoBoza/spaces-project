import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:moto_parking/core/maps/map_embed_support.dart';
import 'package:moto_parking/core/maps/map_location_args.dart';
import 'package:moto_parking/core/maps/open_maps.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

/// Pantalla estilo “mapa + ficha inferior” (similar a apps de reservas).
class EmbeddedLocationMapScreen extends StatelessWidget {
  const EmbeddedLocationMapScreen({super.key, required this.args});

  final MapLocationArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!supportsEmbeddedGoogleMap) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.bookingsDirections)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.embeddedMapUnavailable,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => openDirectionsToLocation(
                    latitude: args.latitude,
                    longitude: args.longitude,
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.embeddedMapNavigateExternally),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final target = LatLng(args.latitude, args.longitude);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingsDirections)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: target,
              zoom: 15.5,
            ),
            markers: {
              Marker(
                markerId: const MarkerId('parking_space'),
                position: target,
                infoWindow: InfoWindow(
                  title: args.title ?? l10n.appTitle,
                  snippet: args.subtitle,
                ),
              ),
            },
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            compassEnabled: true,
            mapToolbarEnabled: false,
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.24,
            minChildSize: 0.16,
            maxChildSize: 0.5,
            builder: (context, scrollController) {
              return Material(
                elevation: 8,
                shadowColor: Colors.black26,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                color: Theme.of(context).colorScheme.surface,
                clipBehavior: Clip.antiAlias,
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (args.title != null && args.title!.trim().isNotEmpty)
                      Text(
                        args.title!.trim(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    if (args.subtitle != null &&
                        args.subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        args.subtitle!.trim(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => openDirectionsToLocation(
                        latitude: args.latitude,
                        longitude: args.longitude,
                      ),
                      icon: const Icon(Icons.navigation_outlined),
                      label: Text(l10n.embeddedMapNavigateExternally),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
