import 'package:flutter/material.dart';

import 'package:moto_parking/l10n/app_localizations_en.dart';
import 'package:moto_parking/l10n/app_localizations_es.dart';

/// Strings de la app (inglés / español).
///
/// Generado manualmente a partir de [app_en.arb] / [app_es.arb].
/// En tu máquina puedes regenerar con: `flutter gen-l10n`
abstract class AppLocalizations {
  const AppLocalizations(this.localeName);

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// Evita fallos si el [context] aún no tiene delegados (p. ej. [MaterialApp.onGenerateTitle]).
  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('es'),
  ];

  String get appTitle;

  String get navExplore;
  String get navBookings;
  String get navProfile;

  String get spaceDetailTitle;
  String get spaceDetailEditTooltip;
  String get spaceDetailDelete;
  String get spaceDetailDeleteConfirmTitle;
  String get spaceDetailDeleteConfirmBody;
  String get spaceDetailDeleteConfirmAction;
  String get spaceDetailDeleteCancel;
  String get spaceDetailDeletedSnack;
  String get genericError;
  String get spaceMetaType;
  String get spaceMetaCapacity;
  String get spaceDetailPrices;
  String get spaceDetailPerHour;
  String get spaceDetailPerDay;
  String get spaceDetailPerWeek;
  String get spaceDetailPerMonth;
  String get spaceDetailFeatures;
  String get pricePerHourShort;

  /// Palabra “hora” en la línea de precio del listado (ej. `S/. 2.00 - hora`).
  String get explorePerHourUnit;

  String get parkingTypeGarage;
  String get parkingTypeCovered;
  String get parkingTypeOutdoor;
  String get parkingTypeSecure;
  String get parkingTypeStreet;
  String get parkingTypePrivate;

  String get parkingStatusAvailable;
  String get parkingStatusOccupied;
  String get parkingStatusMaintenance;
  String get parkingStatusUnavailable;

  String get exploreTitle;
  String get explorePublish;
  String get exploreRetry;
  String get exploreLoadError;
  String get exploreEmpty;
  String get exploreRefreshTooltip;

  String get profileTitle;
  String get profileNoSession;
  String get profileLanguage;
  String get profileLanguageSubtitle;
  String get profileLanguageSystem;
  String get profileLanguageEnglish;
  String get profileLanguageSpanish;
  String get profilePublishSpace;
  String get profilePublishSpaceSubtitle;
  String get profileMySpaces;
  String get profileMySpacesSubtitle;
  String get mySpacesTitle;
  String get mySpacesSubtitle;
  String get mySpacesEmpty;
  String get mySpacesLoadError;
  String get mySpacesRetry;
  String get mySpacesRefreshTooltip;
  String get mySpacesBookable;
  String get mySpacesNotBookable;
  String get profileHostBookings;
  String get profileHostBookingsSubtitle;
  String get profileOwnerVerification;
  String get profileOwnerVerificationSubtitle;
  String get ownerVerificationTitle;
  String get ownerVerificationIntro;
  String get ownerVerificationDniNumber;
  String get ownerVerificationDniNumberHint;
  String get ownerVerificationDniFront;
  String get ownerVerificationDniBack;
  String get ownerVerificationBills;
  String get ownerVerificationNeedTwoBills;
  String get ownerVerificationAddBill;
  String get ownerVerificationPickPhoto;
  String get ownerVerificationChangePhoto;
  String get ownerVerificationSubmit;
  String get ownerVerificationSubmitting;
  String get ownerVerificationSuccess;
  String get ownerVerificationLoadError;
  String get ownerVerificationRetry;
  String get ownerVerificationImageTooLarge;
  String get ownerVerificationStatusPending;
  String get ownerVerificationStatusApproved;
  String get ownerVerificationStatusRejected;
  String get ownerVerificationAdminNote;
  String get profileRiderVerification;
  String get profileRiderVerificationSubtitle;
  String get riderVerificationTitle;
  String get riderVerificationIntro;
  String get riderVerificationOwnershipCard;
  String get riderVerificationBrand;
  String get riderVerificationModel;
  String get riderVerificationYear;
  String get riderVerificationPlate;
  String get riderVerificationColor;
  String get riderVerificationSubmit;
  String get riderVerificationSubmitting;
  String get riderVerificationSuccess;
  String get riderVerificationLoadError;
  String get riderVerificationRetry;
  String get riderReserveBlockedTitle;
  String get riderReserveBlockedBody;
  String get riderReserveVerificationCta;
  String get profileLogout;

  String get bookingsTitle;
  String get bookingsLoadError;
  String get bookingsRetry;
  String get bookingsEmpty;
  String get bookingsDirections;
  String get bookingsDirectionsError;
  String get bookingsDirectionsBadLocation;
  String get bookingsDirectionsLoadError;
  String get bookingsDirectionsOpenFailed;

  String get embeddedMapNavigateExternally;
  String get embeddedMapUnavailable;

  String get hostBookingsTitle;
  String get hostBookingsSubtitle;
  String get hostBookingsEmpty;
  String get hostBookingsLoadError;
  String get hostBookingsRetry;
  String get hostBookingsAccept;
  String get hostBookingsReject;
  String get hostBookingsRefreshTooltip;
  String get hostBookingsAccepted;
  String get hostBookingsRejected;
  String get hostBookingsSectionPending;
  String get hostBookingsSectionHistory;

  String get bookingStatusPending;
  String get bookingStatusConfirmed;
  String get bookingStatusActive;
  String get bookingStatusCompleted;
  String get bookingStatusCancelled;

  String get spaceReserveCta;
  String get spaceReserveLogin;
  String get spaceReserveNotAvailable;
  String get spaceReserveOwnSpace;
  String get spaceReserveAlreadyBooked;
  String get spaceDetailYouHaveReservation;
  String get spaceReserveSheetTitle;
  String get spaceReserveStartDate;
  String get spaceReserveEndDate;
  String get spaceReservePickDate;
  String get spaceReserveSubmit;
  String get spaceReserveSubmitting;
  String get spaceReserveSuccess;
  String get spaceReserveViewBookings;
  String get spaceReserveErrorDates;

  /// Encabezado del selector de tipo de tarifa en la reserva.
  String get spaceReserveBillingMode;

  String get spaceReserveModeHour;
  String get spaceReserveModeDay;
  String get spaceReserveModeWeek;
  String get spaceReserveModeMonth;

  /// Día único (reserva por horas el mismo calendario).
  String get spaceReserveDate;

  String get spaceReserveStartTime;
  String get spaceReserveEndTime;
  String get spaceReservePickTime;

  /// Sufijos cortos en el resumen de coste (~2 h, ~3 d).
  String get spaceReserveHoursSuffix;
  String get spaceReserveDaysSuffix;
  String get spaceReserveWeeksSuffix;
  String get spaceReserveMonthsSuffix;

  /// Cuando el tramo horario es coherente pero no se puede confirmar (p. ej. inicio ya pasó hoy).
  String get spaceReserveHourlyInvalidHint;

  String get spaceReserveHourEndBeforeStart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales
          .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return lookupAppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
    case 'en':
    default:
      return AppLocalizationsEn();
  }
}
