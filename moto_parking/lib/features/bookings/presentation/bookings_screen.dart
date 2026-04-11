import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/maps/map_embed_support.dart';
import 'package:moto_parking/core/maps/map_location_args.dart';
import 'package:moto_parking/core/maps/open_maps.dart';
import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/bookings/data/booking_model.dart';
import 'package:moto_parking/features/bookings/data/bookings_repository.dart';
import 'package:moto_parking/features/bookings/presentation/booking_status_ui.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/data/spaces_repository.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

final myBookingsProvider = FutureProvider.autoDispose<List<BookingModel>>((ref) async {
  final session = ref.watch(sessionProvider).valueOrNull;
  if (session == null) {
    return [];
  }
  return ref.read(bookingsRepositoryProvider).fetchMine();
});

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  static String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// Mapa / ruta: solo excluimos finalizada o cancelada. La vigencia se mide por el
  /// **día calendario local** del fin (evita fallos con `endDate` a medianoche UTC,
  /// horas reales de fin, etc.).
  static bool _showDirectionsCta(BookingModel b) {
    final s = b.status.toLowerCase().trim();
    if (s == 'completed' || s == 'cancelled') return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(b.endDate.year, b.endDate.month, b.endDate.day);
    return !endDay.isBefore(today);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myBookingsProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookingsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(myBookingsProvider),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          final msg = e is ApiException ? e.message : l10n.bookingsLoadError;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(msg, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.invalidate(myBookingsProvider),
                    child: Text(l10n.bookingsRetry),
                  ),
                ],
              ),
            ),
          );
        },
        data: (list) {
          if (list.isEmpty) {
            return Center(child: Text(l10n.bookingsEmpty));
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myBookingsProvider);
              await ref.read(myBookingsProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final b = list[i];
                return _RiderBookingCard(
                  booking: b,
                  dateFmt: _fmt,
                  showDirections: _showDirectionsCta(b),
                  theme: theme,
                  l10n: l10n,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _RiderBookingCard extends ConsumerStatefulWidget {
  const _RiderBookingCard({
    required this.booking,
    required this.dateFmt,
    required this.showDirections,
    required this.theme,
    required this.l10n,
  });

  final BookingModel booking;
  final String Function(DateTime) dateFmt;
  final bool showDirections;
  final ThemeData theme;
  final AppLocalizations l10n;

  @override
  ConsumerState<_RiderBookingCard> createState() => _RiderBookingCardState();
}

class _RiderBookingCardState extends ConsumerState<_RiderBookingCard> {
  bool _openingMap = false;

  Future<void> _onDirections() async {
    if (_openingMap) return;
    setState(() => _openingMap = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = widget.l10n;
    final id = widget.booking.parkingSpaceId;
    try {
      final space = await ref.read(spacesRepositoryProvider).getById(id);
      final loc = space.location;
      final invalid =
          loc.latitude.abs() < 1e-6 && loc.longitude.abs() < 1e-6;
      if (invalid) {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.bookingsDirectionsBadLocation)),
          );
        }
        return;
      }
      if (supportsEmbeddedGoogleMap && mounted) {
        context.push(
          '/location-map',
          extra: MapLocationArgs(
            latitude: loc.latitude,
            longitude: loc.longitude,
            title: space.title,
            subtitle: loc.shortLabel,
          ),
        );
        return;
      }
      final ok = await openDirectionsToLocation(
        latitude: loc.latitude,
        longitude: loc.longitude,
      );
      if (!ok && mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.bookingsDirectionsOpenFailed)),
        );
      }
    } on ApiException {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.bookingsDirectionsLoadError)),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.bookingsDirectionsError)));
      }
    } finally {
      if (mounted) setState(() => _openingMap = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final theme = widget.theme;
    final l10n = widget.l10n;

    return Card(
      color: BookingStatusUi.softCardColor(theme, b.status),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                b.id.length > 8
                    ? 'Reserva ${b.id.substring(0, 8)}…'
                    : 'Reserva ${b.id}',
              ),
              subtitle: Text(
                '${widget.dateFmt(b.startDate)} → ${widget.dateFmt(b.endDate)} · '
                '${BookingStatusUi.statusLabel(l10n, b.status)}',
              ),
              trailing: Text(
                b.totalPrice.formattedCompact(fractionDigits: 2),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (widget.showDirections) ...[
              const SizedBox(height: 4),
              FilledButton.tonalIcon(
                onPressed: _openingMap ? null : _onDirections,
                icon: _openingMap
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.directions_outlined),
                label: Text(l10n.bookingsDirections),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
