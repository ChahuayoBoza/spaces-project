import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/data/space_image_url.dart';
import 'package:moto_parking/features/spaces/l10n/parking_space_strings.dart';
import 'package:moto_parking/features/spaces/providers/my_spaces_provider.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

class MySpacesScreen extends ConsumerWidget {
  const MySpacesScreen({super.key});

  static bool _isBookable(ParkingSpace s) =>
      s.isAvailable && s.status == 'available';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myParkingSpacesProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final env = ref.watch(appEnvironmentProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
        title: Text(l10n.mySpacesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.mySpacesRefreshTooltip,
            onPressed: () => ref.invalidate(myParkingSpacesProvider),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          final msg = e is ApiException ? e.message : l10n.mySpacesLoadError;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(msg, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.invalidate(myParkingSpacesProvider),
                    child: Text(l10n.mySpacesRetry),
                  ),
                ],
              ),
            ),
          );
        },
        data: (spaces) {
          if (spaces.isEmpty) {
            return Center(child: Text(l10n.mySpacesEmpty));
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myParkingSpacesProvider);
              await ref.read(myParkingSpacesProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.mySpacesSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                ...spaces.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _MySpaceCard(
                      space: s,
                      imageUrl: s.images.isEmpty
                          ? null
                          : resolveSpaceImageUrl(s.images.first, env),
                      typeLabel: localizeParkingType(l10n, s.type),
                      statusLabel: localizeParkingStatus(l10n, s.status),
                      bookable: _isBookable(s),
                      hourlyLine: s.pricePerHour.formattedExploreListHour(
                        hourUnit: l10n.explorePerHourUnit,
                      ),
                      l10n: l10n,
                      onTap: () => context.push('/spaces/${s.id}'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MySpaceCard extends StatelessWidget {
  const _MySpaceCard({
    required this.space,
    required this.imageUrl,
    required this.typeLabel,
    required this.statusLabel,
    required this.bookable,
    required this.hourlyLine,
    required this.l10n,
    required this.onTap,
  });

  final ParkingSpace space;
  final String? imageUrl;
  final String typeLabel;
  final String statusLabel;
  final bool bookable;
  final String hourlyLine;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 120,
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _imagePlaceholder(cs),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) {
                          return child;
                        }
                        return Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              value: progress.expectedTotalBytes != null
                                  ? progress.cumulativeBytesLoaded /
                                      progress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                    )
                  : _imagePlaceholder(cs),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    space.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    space.location.shortLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        label: Text(typeLabel),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        label: Text(statusLabel),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        label: Text(
                          bookable
                              ? l10n.mySpacesBookable
                              : l10n.mySpacesNotBookable,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hourlyLine,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _imagePlaceholder(ColorScheme cs) {
  return ColoredBox(
    color: cs.surfaceContainerHighest,
    child: Center(
      child: Icon(
        Icons.image_outlined,
        size: 40,
        color: cs.outline,
      ),
    ),
  );
}
