import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/features/bookings/data/booking_model.dart';
import 'package:moto_parking/features/bookings/data/bookings_repository.dart';
import 'package:moto_parking/features/bookings/presentation/booking_status_ui.dart';
import 'package:moto_parking/features/bookings/presentation/bookings_screen.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

final hostBookingsProvider =
    FutureProvider.autoDispose<List<BookingModel>>((ref) {
  return ref.watch(bookingsRepositoryProvider).fetchAsHost();
});

class HostBookingsScreen extends ConsumerStatefulWidget {
  const HostBookingsScreen({super.key});

  @override
  ConsumerState<HostBookingsScreen> createState() => _HostBookingsScreenState();
}

class _HostBookingsScreenState extends ConsumerState<HostBookingsScreen> {
  final _busyIds = <String>{};

  static String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Widget _bookingCard(BookingModel b, AppLocalizations l10n, ThemeData theme) {
    final title = (b.parkingSpaceTitle != null &&
            b.parkingSpaceTitle!.trim().isNotEmpty)
        ? b.parkingSpaceTitle!
        : '${b.parkingSpaceId.substring(0, 8)}…';
    final pending = b.status == 'pending';
    final busy = _busyIds.contains(b.id);
    return Card(
      color: BookingStatusUi.softCardColor(theme, b.status),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_fmt(b.startDate)} → ${_fmt(b.endDate)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '${BookingStatusUi.statusLabel(l10n, b.status)} · ${b.totalPrice.formattedCompact(fractionDigits: 2)}',
              style: theme.textTheme.bodySmall,
            ),
            if (pending) ...[
              const SizedBox(height: 12),
              if (busy)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () => _reject(b.id),
                        child: Text(l10n.hostBookingsReject),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _confirm(b.id),
                        child: Text(l10n.hostBookingsAccept),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(String id) async {
    if (_busyIds.contains(id)) {
      return;
    }
    setState(() => _busyIds.add(id));
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(bookingsRepositoryProvider).confirmBookingHost(id);
      ref.invalidate(hostBookingsProvider);
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.hostBookingsAccepted)));
      }
    } on ApiException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(id));
      }
    }
  }

  Future<void> _reject(String id) async {
    if (_busyIds.contains(id)) {
      return;
    }
    setState(() => _busyIds.add(id));
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(bookingsRepositoryProvider).cancelBookingAsHost(id);
      ref.invalidate(hostBookingsProvider);
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.hostBookingsRejected)));
      }
    } on ApiException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(hostBookingsProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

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
        title: Text(l10n.hostBookingsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.hostBookingsRefreshTooltip,
            onPressed: () => ref.invalidate(hostBookingsProvider),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          final msg = e is ApiException ? e.message : l10n.hostBookingsLoadError;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(msg, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.invalidate(hostBookingsProvider),
                    child: Text(l10n.hostBookingsRetry),
                  ),
                ],
              ),
            ),
          );
        },
        data: (list) {
          if (list.isEmpty) {
            return Center(child: Text(l10n.hostBookingsEmpty));
          }
          int byDateDesc(BookingModel a, BookingModel b) =>
              b.startDate.compareTo(a.startDate);

          int historyRank(String status) {
            switch (status) {
              case 'confirmed':
                return 0;
              case 'active':
                return 1;
              case 'completed':
                return 2;
              case 'cancelled':
                return 3;
              default:
                return 4;
            }
          }

          final pendingList = list.where((b) => b.status == 'pending').toList()
            ..sort(byDateDesc);
          final historyList = list.where((b) => b.status != 'pending').toList()
            ..sort((a, b) {
              final byState = historyRank(a.status).compareTo(historyRank(b.status));
              if (byState != 0) {
                return byState;
              }
              return byDateDesc(a, b);
            });

          final sectionChildren = <Widget>[
            Text(
              l10n.hostBookingsSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
          ];

          if (pendingList.isNotEmpty) {
            sectionChildren.add(
              Text(
                l10n.hostBookingsSectionPending,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
            sectionChildren.add(const SizedBox(height: 8));
            for (final b in pendingList) {
              sectionChildren.add(_bookingCard(b, l10n, theme));
            }
          }

          if (historyList.isNotEmpty) {
            sectionChildren.add(const SizedBox(height: 8));
            sectionChildren.add(
              Text(
                l10n.hostBookingsSectionHistory,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
            sectionChildren.add(const SizedBox(height: 8));
            for (final b in historyList) {
              sectionChildren.add(_bookingCard(b, l10n, theme));
            }
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(hostBookingsProvider);
              await ref.read(hostBookingsProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: sectionChildren,
            ),
          );
        },
      ),
    );
  }
}
