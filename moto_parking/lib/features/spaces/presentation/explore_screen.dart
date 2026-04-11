import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/core/routing/redirect_utils.dart';
import 'package:moto_parking/core/routing/verification_navigation.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/data/space_image_url.dart';
import 'package:moto_parking/features/spaces/data/spaces_repository.dart';
import 'package:moto_parking/features/spaces/l10n/parking_space_strings.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

final parkingSpacesListProvider = FutureProvider.autoDispose<List<ParkingSpace>>((ref) {
  return ref.watch(spacesRepositoryProvider).search();
});

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSpaces = ref.watch(parkingSpacesListProvider);
    final session = ref.watch(sessionProvider).valueOrNull;
    final canPublish = session?.user.canPublishParkingSpace ?? false;
    final showPublishFab = session == null || canPublish;
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(appEnvironmentProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exploreTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.exploreRefreshTooltip,
            onPressed: () => ref.invalidate(parkingSpacesListProvider),
          ),
        ],
      ),
      floatingActionButton: showPublishFab
          ? FloatingActionButton.extended(
              onPressed: () {
                if (session == null) {
                  context.push(loginPathWithFrom('/explore'));
                  return;
                }
                openPublishSpaceIfVerified(context, ref);
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.explorePublish),
            )
          : null,
      body: asyncSpaces.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          final msg = e is ApiException ? e.message : l10n.exploreLoadError;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(msg, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.invalidate(parkingSpacesListProvider),
                    child: Text(l10n.exploreRetry),
                  ),
                ],
              ),
            ),
          );
        },
        data: (spaces) {
          if (spaces.isEmpty) {
            return Center(
              child: Text(l10n.exploreEmpty),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(parkingSpacesListProvider);
              await ref.read(parkingSpacesListProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: spaces.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final s = spaces[i];
                final thumbUrl = s.images.isEmpty
                    ? null
                    : resolveSpaceImageUrl(s.images.first, env);
                return _SpaceCard(
                  space: s,
                  imageUrl: thumbUrl,
                  typeLabel: localizeParkingType(l10n, s.type),
                  hourlyPriceLine: s.pricePerHour.formattedExploreListHour(
                    hourUnit: l10n.explorePerHourUnit,
                  ),
                  onTap: () => context.push('/spaces/${s.id}'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _SpaceCard extends StatelessWidget {
  const _SpaceCard({
    required this.space,
    required this.imageUrl,
    required this.typeLabel,
    required this.hourlyPriceLine,
    required this.onTap,
  });

  final ParkingSpace space;
  final String? imageUrl;
  final String typeLabel;
  final String hourlyPriceLine;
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
              height: 140,
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(cs),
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(
                space.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                space.location.shortLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Chip(
                    label: Text(typeLabel),
                    visualDensity: VisualDensity.compact,
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      hourlyPriceLine,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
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
        size: 48,
        color: cs.outline,
      ),
    ),
  );
}
