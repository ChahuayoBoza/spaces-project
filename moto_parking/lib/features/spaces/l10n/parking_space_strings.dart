import 'package:moto_parking/l10n/app_localizations.dart';

/// Traduce valores del API (`type`, `status`) a la lengua de la UI.
String localizeParkingType(AppLocalizations l10n, String apiType) {
  return switch (apiType) {
    'garage' => l10n.parkingTypeGarage,
    'covered' => l10n.parkingTypeCovered,
    'outdoor' => l10n.parkingTypeOutdoor,
    'secure' => l10n.parkingTypeSecure,
    'street' => l10n.parkingTypeStreet,
    'private' => l10n.parkingTypePrivate,
    _ => apiType,
  };
}

String localizeParkingStatus(AppLocalizations l10n, String apiStatus) {
  return switch (apiStatus) {
    'available' => l10n.parkingStatusAvailable,
    'occupied' => l10n.parkingStatusOccupied,
    'maintenance' => l10n.parkingStatusMaintenance,
    'unavailable' => l10n.parkingStatusUnavailable,
    _ => apiStatus,
  };
}
