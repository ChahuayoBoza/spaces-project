import 'package:flutter/material.dart';

import 'package:moto_parking/l10n/app_localizations.dart';

/// Colores tenues por estado de reserva (huésped y anfitrión).
final class BookingStatusUi {
  BookingStatusUi._();

  static Color softCardColor(ThemeData theme, String status) {
    final dark = theme.brightness == Brightness.dark;
    switch (status) {
      case 'confirmed':
      case 'active':
        return dark ? const Color(0xFF15251C) : const Color(0xFFEEF6F0);
      case 'cancelled':
        return dark ? const Color(0xFF251818) : const Color(0xFFFAF0F0);
      case 'pending':
        return dark ? const Color(0xFF252218) : const Color(0xFFFAF6EE);
      case 'completed':
        // Finalizada: naranjita muy suave (cancelada sigue en rojo arriba)
        return dark ? const Color(0xFF2B2418) : const Color(0xFFFFF3E8);
      default:
        return theme.colorScheme.surfaceContainerLow;
    }
  }

  static String statusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'pending':
        return l10n.bookingStatusPending;
      case 'confirmed':
        return l10n.bookingStatusConfirmed;
      case 'active':
        return l10n.bookingStatusActive;
      case 'completed':
        return l10n.bookingStatusCompleted;
      case 'cancelled':
        return l10n.bookingStatusCancelled;
      default:
        return status;
    }
  }
}
