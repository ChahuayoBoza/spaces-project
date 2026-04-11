import 'package:moto_parking/l10n/app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn() : super('en');

  @override
  String get appTitle => 'Moto Parking';

  @override
  String get navExplore => 'Explore';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navProfile => 'Profile';

  @override
  String get spaceDetailTitle => 'Details';

  @override
  String get spaceDetailEditTooltip => 'Edit space';

  @override
  String get spaceDetailDelete => 'Delete listing';

  @override
  String get spaceDetailDeleteConfirmTitle => 'Delete this listing?';

  @override
  String get spaceDetailDeleteConfirmBody =>
      'This cannot be undone. Active bookings may block deletion — the server will return an error if so.';

  @override
  String get spaceDetailDeleteConfirmAction => 'Delete';

  @override
  String get spaceDetailDeleteCancel => 'Cancel';

  @override
  String get spaceDetailDeletedSnack => 'Listing deleted';

  @override
  String get genericError => 'Error';

  @override
  String get spaceMetaType => 'Type';

  @override
  String get spaceMetaCapacity => 'Capacity';

  @override
  String get spaceDetailPrices => 'Prices';

  @override
  String get spaceDetailPerHour => 'Per hour';

  @override
  String get spaceDetailPerDay => 'Per day';

  @override
  String get spaceDetailPerWeek => 'Per week';

  @override
  String get spaceDetailPerMonth => 'Per month';

  @override
  String get spaceDetailFeatures => 'Features';

  @override
  String get pricePerHourShort => '/h';

  @override
  String get explorePerHourUnit => 'hour';

  @override
  String get parkingTypeGarage => 'Garage';

  @override
  String get parkingTypeCovered => 'Covered';

  @override
  String get parkingTypeOutdoor => 'Outdoor';

  @override
  String get parkingTypeSecure => 'Secure / gated';

  @override
  String get parkingTypeStreet => 'Street';

  @override
  String get parkingTypePrivate => 'Private';

  @override
  String get parkingStatusAvailable => 'Available';

  @override
  String get parkingStatusOccupied => 'Occupied';

  @override
  String get parkingStatusMaintenance => 'Maintenance';

  @override
  String get parkingStatusUnavailable => 'Unavailable';

  @override
  String get exploreTitle => 'Available spaces';

  @override
  String get explorePublish => 'Publish';

  @override
  String get exploreRetry => 'Retry';

  @override
  String get exploreLoadError => 'Could not load';

  @override
  String get exploreEmpty => 'No spaces published yet.';

  @override
  String get exploreRefreshTooltip => 'Refresh';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileNoSession => 'Not signed in';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLanguageSubtitle => 'App display language';

  @override
  String get profileLanguageSystem => 'Use device language';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageSpanish => 'Spanish';

  @override
  String get profilePublishSpace => 'Publish space';

  @override
  String get profilePublishSpaceSubtitle =>
      'Create a new motorcycle parking listing';

  @override
  String get profileMySpaces => 'My listings';

  @override
  String get profileMySpacesSubtitle =>
      'Spaces you created — tap to view or edit';

  @override
  String get mySpacesTitle => 'My listings';

  @override
  String get mySpacesSubtitle =>
      'Published and draft states follow the server; open a card to edit.';

  @override
  String get mySpacesEmpty => 'You have not created any listings yet.';

  @override
  String get mySpacesLoadError => 'Could not load your listings';

  @override
  String get mySpacesRetry => 'Retry';

  @override
  String get mySpacesRefreshTooltip => 'Refresh';

  @override
  String get mySpacesBookable => 'Open for bookings';

  @override
  String get mySpacesNotBookable => 'Not open for bookings';

  @override
  String get profileHostBookings => 'Incoming bookings';

  @override
  String get profileHostBookingsSubtitle =>
      'Accept or decline on your listings';

  @override
  String get profileOwnerVerification => 'Property proof';

  @override
  String get profileOwnerVerificationSubtitle =>
      'DNI and utility bills for your listing address';

  @override
  String get ownerVerificationTitle => 'Proof of ownership';

  @override
  String get ownerVerificationIntro =>
      'Upload a clear photo of your ID (front and back), your ID number, and at least two bills: one for electricity and one for water (or similar utilities) for the property.';

  @override
  String get ownerVerificationDniNumber => 'ID / DNI number';

  @override
  String get ownerVerificationDniNumberHint => 'e.g. 8 digits';

  @override
  String get ownerVerificationDniFront => 'ID — front';

  @override
  String get ownerVerificationDniBack => 'ID — back';

  @override
  String get ownerVerificationBills => 'Utility bills (water / power)';

  @override
  String get ownerVerificationNeedTwoBills =>
      'Add at least two bill photos (e.g. electricity and water).';

  @override
  String get ownerVerificationAddBill => 'Add bill photo';

  @override
  String get ownerVerificationPickPhoto => 'Choose photo';

  @override
  String get ownerVerificationChangePhoto => 'Change';

  @override
  String get ownerVerificationSubmit => 'Submit for review';

  @override
  String get ownerVerificationSubmitting => 'Sending…';

  @override
  String get ownerVerificationSuccess => 'Documents saved (pending review)';

  @override
  String get ownerVerificationLoadError => 'Could not load your submission';

  @override
  String get ownerVerificationRetry => 'Retry';

  @override
  String get ownerVerificationImageTooLarge => 'Image must be under 5 MB';

  @override
  String get ownerVerificationStatusPending => 'Pending review';

  @override
  String get ownerVerificationStatusApproved => 'Approved';

  @override
  String get ownerVerificationStatusRejected => 'Rejected';

  @override
  String get ownerVerificationAdminNote => 'Note from reviewer';

  @override
  String get profileRiderVerification => 'My motorcycle';

  @override
  String get profileRiderVerificationSubtitle =>
      'Ownership card and bike details (required to book)';

  @override
  String get riderVerificationTitle => 'Motorcycle verification';

  @override
  String get riderVerificationIntro =>
      'Upload a readable photo of your vehicle ownership card (tarjeta de propiedad) and enter your motorcycle details. An administrator must approve before you can reserve.';

  @override
  String get riderVerificationOwnershipCard =>
      'Vehicle ownership card (photo)';

  @override
  String get riderVerificationBrand => 'Brand';

  @override
  String get riderVerificationModel => 'Model';

  @override
  String get riderVerificationYear => 'Year';

  @override
  String get riderVerificationPlate => 'License plate';

  @override
  String get riderVerificationColor => 'Color';

  @override
  String get riderVerificationSubmit => 'Submit for review';

  @override
  String get riderVerificationSubmitting => 'Sending…';

  @override
  String get riderVerificationSuccess =>
      'Information saved (pending review)';

  @override
  String get riderVerificationLoadError => 'Could not load your data';

  @override
  String get riderVerificationRetry => 'Retry';

  @override
  String get riderReserveBlockedTitle => 'Verification required';

  @override
  String get riderReserveBlockedBody =>
      'To reserve a space you need an approved motorcycle profile (ownership card and bike data).';

  @override
  String get riderReserveVerificationCta => 'Complete motorcycle verification';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get bookingsTitle => 'My bookings';

  @override
  String get bookingsLoadError => 'Could not load bookings';

  @override
  String get bookingsRetry => 'Retry';

  @override
  String get bookingsEmpty => 'You have no bookings yet.';

  @override
  String get bookingsDirections => 'Directions';

  @override
  String get bookingsDirectionsError => 'Something went wrong. Try again.';

  @override
  String get bookingsDirectionsBadLocation =>
      'This listing has no valid coordinates.';

  @override
  String get bookingsDirectionsLoadError =>
      'Could not load the parking location from the server.';

  @override
  String get bookingsDirectionsOpenFailed =>
      'Could not open Maps. Install Google Maps or Chrome (emulators often need Chrome), or try on a physical device.';

  @override
  String get embeddedMapNavigateExternally => 'Navigate in another app';

  @override
  String get embeddedMapUnavailable =>
      'Embedded map is only available on the Android and iOS apps. Use the button below to open Maps in your browser or another app.';

  @override
  String get hostBookingsTitle => 'Bookings for my spaces';

  @override
  String get hostBookingsSubtitle =>
      'Accepted bookings stay on this screen below as «Confirmed». '
      'The bottom tab «My bookings» is only when you book as a rider.';

  @override
  String get hostBookingsEmpty =>
      'No bookings on your listings yet.';

  @override
  String get hostBookingsLoadError => 'Could not load host bookings';

  @override
  String get hostBookingsRetry => 'Retry';

  @override
  String get hostBookingsAccept => 'Accept';

  @override
  String get hostBookingsReject => 'Decline';

  @override
  String get hostBookingsRefreshTooltip => 'Refresh';

  @override
  String get hostBookingsAccepted => 'Booking accepted';

  @override
  String get hostBookingsRejected => 'Booking declined';

  @override
  String get hostBookingsSectionPending => 'Awaiting your action';

  @override
  String get hostBookingsSectionHistory => 'Accepted & other';

  @override
  String get bookingStatusPending => 'Pending';

  @override
  String get bookingStatusConfirmed => 'Confirmed';

  @override
  String get bookingStatusActive => 'Active';

  @override
  String get bookingStatusCompleted => 'Completed';

  @override
  String get bookingStatusCancelled => 'Cancelled';

  @override
  String get spaceReserveCta => 'Reserve';

  @override
  String get spaceReserveLogin => 'Sign in to reserve';

  @override
  String get spaceReserveNotAvailable => 'Not available for booking';

  @override
  String get spaceReserveOwnSpace => 'This is your listing';

  @override
  String get spaceReserveAlreadyBooked =>
      'You already have a booking for this space. See My bookings.';

  @override
  String get spaceDetailYouHaveReservation => 'You have a booking';

  @override
  String get spaceReserveSheetTitle => 'New booking';

  @override
  String get spaceReserveStartDate => 'Start';

  @override
  String get spaceReserveEndDate => 'End';

  @override
  String get spaceReservePickDate => 'Choose';

  @override
  String get spaceReserveSubmit => 'Confirm booking';

  @override
  String get spaceReserveSubmitting => 'Booking…';

  @override
  String get spaceReserveSuccess => 'Booking created';

  @override
  String get spaceReserveViewBookings => 'View my bookings';

  @override
  String get spaceReserveErrorDates => 'End must be after start and both in the future.';

  @override
  String get spaceReserveBillingMode => 'Booking type';

  @override
  String get spaceReserveModeHour => 'Hour';

  @override
  String get spaceReserveModeDay => 'Day';

  @override
  String get spaceReserveModeWeek => 'Week';

  @override
  String get spaceReserveModeMonth => 'Month';

  @override
  String get spaceReserveDate => 'Date';

  @override
  String get spaceReserveStartTime => 'Start time';

  @override
  String get spaceReserveEndTime => 'End time';

  @override
  String get spaceReservePickTime => 'Choose';

  @override
  String get spaceReserveHoursSuffix => 'h';

  @override
  String get spaceReserveDaysSuffix => 'd';

  @override
  String get spaceReserveWeeksSuffix => 'wk';

  @override
  String get spaceReserveMonthsSuffix => 'mo';

  @override
  String get spaceReserveHourlyInvalidHint =>
      'Start time must be after the current time. End time must be in the future.';

  @override
  String get spaceReserveHourEndBeforeStart =>
      'End time must be after start time.';
}
