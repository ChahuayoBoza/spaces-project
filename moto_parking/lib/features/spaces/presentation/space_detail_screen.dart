import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/config/app_environment.dart';
import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/core/routing/publish_space_navigation.dart';
import 'package:moto_parking/core/routing/redirect_utils.dart';
import 'package:moto_parking/core/routing/verification_navigation.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/bookings/data/booking_model.dart';
import 'package:moto_parking/features/bookings/presentation/bookings_screen.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/data/space_image_url.dart';
import 'package:moto_parking/features/spaces/data/spaces_repository.dart';
import 'package:moto_parking/features/spaces/l10n/parking_space_strings.dart';
import 'package:moto_parking/features/spaces/presentation/explore_screen.dart';
import 'package:moto_parking/features/spaces/providers/my_spaces_provider.dart';
import 'package:moto_parking/features/spaces/providers/parking_space_providers.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

/// Reservas del usuario en este espacio que aún aplican (no terminadas / canceladas).
bool userHasActiveBookingForSpace(List<BookingModel> mine, String spaceId) {
  final now = DateTime.now();
  for (final b in mine) {
    if (b.parkingSpaceId != spaceId) {
      continue;
    }
    if (b.status == 'cancelled' || b.status == 'completed') {
      continue;
    }
    if (b.endDate.isAfter(now)) {
      return true;
    }
  }
  return false;
}

class SpaceDetailScreen extends ConsumerStatefulWidget {
  const SpaceDetailScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<SpaceDetailScreen> createState() => _SpaceDetailScreenState();
}

class _SpaceDetailScreenState extends ConsumerState<SpaceDetailScreen> {
  bool _deleting = false;

  Future<void> _confirmAndDelete(ParkingSpace space) async {
    final l10n = AppLocalizations.of(context);
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.spaceDetailDeleteConfirmTitle),
        content: Text(l10n.spaceDetailDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.spaceDetailDeleteCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.spaceDetailDeleteConfirmAction),
          ),
        ],
      ),
    );
    if (go != true || !mounted) {
      return;
    }
    setState(() => _deleting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(spacesRepositoryProvider).deleteParkingSpace(space.id);
      ref.invalidate(parkingSpaceByIdProvider(space.id));
      ref.invalidate(myParkingSpacesProvider);
      ref.invalidate(parkingSpacesListProvider);
      if (!mounted) {
        return;
      }
      context.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.spaceDetailDeletedSnack)),
      );
    } on ApiException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _deleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncSpace = ref.watch(parkingSpaceByIdProvider(widget.spaceId));
    final session = ref.watch(sessionProvider).valueOrNull;
    final bookingsAsync = ref.watch(myBookingsProvider);

    final userHasBookingHere = asyncSpace.maybeWhen(
      data: (s) => bookingsAsync.maybeWhen(
        data: (list) => userHasActiveBookingForSpace(list, s.id),
        orElse: () => false,
      ),
      orElse: () => false,
    );

    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.spaceDetailTitle),
        actions: [
          asyncSpace.maybeWhen(
            data: (s) {
              final canEdit = session != null &&
                  session.user.canPublishParkingSpace &&
                  (session.user.id == s.ownerId || session.user.role == 'admin');
              if (!canEdit) {
                return const SizedBox.shrink();
              }
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l10n.spaceDetailEditTooltip,
                    onPressed: _deleting
                        ? null
                        : () => openEditSpaceScreen(context, s),
                  ),
                  PopupMenuButton<String>(
                    enabled: !_deleting,
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmAndDelete(s);
                      }
                    },
                    itemBuilder: (ctx) => [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(l10n.spaceDetailDelete),
                      ),
                    ],
                  ),
                ],
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: asyncSpace.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          final msg = e is ApiException ? e.message : l10n.genericError;
          return Center(child: Text(msg));
        },
        data: (s) => _DetailBody(
          space: s,
          env: ref.watch(appEnvironmentProvider),
          userHasActiveBooking: userHasBookingHere,
        ),
      ),
      bottomNavigationBar: asyncSpace.maybeWhen(
        data: (s) => _ReserveBottomBar(
          space: s,
          userHasActiveBooking: userHasBookingHere,
        ),
        orElse: () => null,
      ),
    );
  }
}

class _ReserveBottomBar extends ConsumerWidget {
  const _ReserveBottomBar({
    required this.space,
    required this.userHasActiveBooking,
  });

  final ParkingSpace space;
  final bool userHasActiveBooking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).valueOrNull;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (!space.isAvailable || space.status != 'available') {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              l10n.spaceReserveNotAvailable,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    if (session == null) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: () => context.push(
              loginPathWithFrom('/spaces/${space.id}/reserve'),
            ),
            child: Text(l10n.spaceReserveLogin),
          ),
        ),
      );
    }

    if (session.user.id == space.ownerId) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              l10n.spaceReserveOwnSpace,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    if (userHasActiveBooking) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              l10n.spaceReserveAlreadyBooked,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton.icon(
          onPressed: () => openReserveIfRiderVerified(context, ref, space.id),
          icon: const Icon(Icons.event_available_rounded),
          label: Text(l10n.spaceReserveCta),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.space,
    required this.env,
    required this.userHasActiveBooking,
  });

  final ParkingSpace space;
  final AppEnvironment env;
  final bool userHasActiveBooking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final typeLabel = localizeParkingType(l10n, space.type);
    final statusLabel = localizeParkingStatus(l10n, space.status);
    final imageUrls = space.images
        .map((u) => resolveSpaceImageUrl(u, env))
        .where((u) => u.isNotEmpty)
        .toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (imageUrls.isNotEmpty) ...[
          _SpacePhotoCarousel(urls: imageUrls),
          const SizedBox(height: 20),
        ],
        Text(
          space.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          space.location.shortLabel,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (space.description != null && space.description!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(space.description!),
        ],
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              label: Text('${l10n.spaceMetaType}: $typeLabel'),
            ),
            Chip(
              label: Text('${l10n.spaceMetaCapacity}: ${space.capacity}'),
            ),
            Chip(label: Text(statusLabel)),
            if (userHasActiveBooking)
              Chip(
                label: Text(l10n.spaceDetailYouHaveReservation),
                visualDensity: VisualDensity.compact,
                backgroundColor: theme.colorScheme.secondaryContainer,
                labelStyle: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(l10n.spaceDetailPrices, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        _PriceRow(l10n.spaceDetailPerHour, space.pricePerHour),
        _PriceRow(l10n.spaceDetailPerDay, space.pricePerDay),
        _PriceRow(l10n.spaceDetailPerWeek, space.pricePerWeek),
        _PriceRow(l10n.spaceDetailPerMonth, space.pricePerMonth),
        if (space.features.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l10n.spaceDetailFeatures, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...space.features.map(
            (f) => ListTile(
              dense: true,
              leading: const Icon(Icons.check_circle_outline, size: 20),
              title: Text(f),
            ),
          ),
        ],
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.money);

  final String label;
  final MoneyValue money;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            money.formattedCompact(fractionDigits: 2),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SpacePhotoCarousel extends StatefulWidget {
  const _SpacePhotoCarousel({required this.urls});

  final List<String> urls;

  @override
  State<_SpacePhotoCarousel> createState() => _SpacePhotoCarouselState();
}

class _SpacePhotoCarouselState extends State<_SpacePhotoCarousel> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.urls.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                return Image.network(
                  widget.urls[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: cs.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 48,
                      color: cs.outline,
                    ),
                  ),
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) {
                      return child;
                    }
                    return Center(
                      child: SizedBox(
                        width: 32,
                        height: 32,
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
                );
              },
            ),
          ),
        ),
        if (widget.urls.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.urls.length, (i) {
              final active = i == _index;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: active ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? cs.primary
                        : cs.outline.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
