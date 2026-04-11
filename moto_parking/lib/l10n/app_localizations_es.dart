import 'package:moto_parking/l10n/app_localizations.dart';

class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs() : super('es');

  @override
  String get appTitle => 'Moto Parking';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navBookings => 'Reservas';

  @override
  String get navProfile => 'Perfil';

  @override
  String get spaceDetailTitle => 'Detalle';

  @override
  String get spaceDetailEditTooltip => 'Editar espacio';

  @override
  String get spaceDetailDelete => 'Eliminar publicación';

  @override
  String get spaceDetailDeleteConfirmTitle => '¿Eliminar este espacio?';

  @override
  String get spaceDetailDeleteConfirmBody =>
      'No se puede deshacer. Si hay reservas activas, el servidor puede rechazar el borrado.';

  @override
  String get spaceDetailDeleteConfirmAction => 'Eliminar';

  @override
  String get spaceDetailDeleteCancel => 'Cancelar';

  @override
  String get spaceDetailDeletedSnack => 'Publicación eliminada';

  @override
  String get genericError => 'Error';

  @override
  String get spaceMetaType => 'Tipo';

  @override
  String get spaceMetaCapacity => 'Capacidad';

  @override
  String get spaceDetailPrices => 'Precios';

  @override
  String get spaceDetailPerHour => 'Por hora';

  @override
  String get spaceDetailPerDay => 'Por día';

  @override
  String get spaceDetailPerWeek => 'Por semana';

  @override
  String get spaceDetailPerMonth => 'Por mes';

  @override
  String get spaceDetailFeatures => 'Características';

  @override
  String get pricePerHourShort => '/h';

  @override
  String get explorePerHourUnit => 'hora';

  @override
  String get parkingTypeGarage => 'Garaje';

  @override
  String get parkingTypeCovered => 'Techado';

  @override
  String get parkingTypeOutdoor => 'Exterior';

  @override
  String get parkingTypeSecure => 'Seguro / cerrado';

  @override
  String get parkingTypeStreet => 'Calle';

  @override
  String get parkingTypePrivate => 'Privado';

  @override
  String get parkingStatusAvailable => 'Disponible';

  @override
  String get parkingStatusOccupied => 'Ocupado';

  @override
  String get parkingStatusMaintenance => 'Mantenimiento';

  @override
  String get parkingStatusUnavailable => 'No disponible';

  @override
  String get exploreTitle => 'Espacios disponibles';

  @override
  String get explorePublish => 'Publicar';

  @override
  String get exploreRetry => 'Reintentar';

  @override
  String get exploreLoadError => 'Error al cargar';

  @override
  String get exploreEmpty => 'No hay espacios publicados aún.';

  @override
  String get exploreRefreshTooltip => 'Actualizar';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileNoSession => 'Sin sesión';

  @override
  String get profileLanguage => 'Idioma';

  @override
  String get profileLanguageSubtitle => 'Idioma de la aplicación';

  @override
  String get profileLanguageSystem => 'Idioma del dispositivo';

  @override
  String get profileLanguageEnglish => 'Inglés';

  @override
  String get profileLanguageSpanish => 'Español';

  @override
  String get profilePublishSpace => 'Publicar espacio';

  @override
  String get profilePublishSpaceSubtitle =>
      'Crea un nuevo estacionamiento para motos';

  @override
  String get profileMySpaces => 'Mis espacios';

  @override
  String get profileMySpacesSubtitle =>
      'Lo que publicaste — toca para ver o editar';

  @override
  String get mySpacesTitle => 'Mis espacios';

  @override
  String get mySpacesSubtitle =>
      'El estado lo define el servidor; abre una tarjeta para editar.';

  @override
  String get mySpacesEmpty => 'Aún no has creado ningún espacio.';

  @override
  String get mySpacesLoadError => 'No se pudieron cargar tus espacios';

  @override
  String get mySpacesRetry => 'Reintentar';

  @override
  String get mySpacesRefreshTooltip => 'Actualizar';

  @override
  String get mySpacesBookable => 'Acepta reservas';

  @override
  String get mySpacesNotBookable => 'No acepta reservas';

  @override
  String get profileHostBookings => 'Reservas recibidas';

  @override
  String get profileHostBookingsSubtitle =>
      'Aceptar o rechazar en tus espacios';

  @override
  String get profileOwnerVerification => 'Sustento de titularidad';

  @override
  String get profileOwnerVerificationSubtitle =>
      'DNI y recibos de luz o agua del inmueble';

  @override
  String get ownerVerificationTitle => 'Documentos del propietario';

  @override
  String get ownerVerificationIntro =>
      'Sube fotos legibles de tu DNI (anverso y reverso), el número de documento y al menos dos recibos: uno de luz y otro de agua (u otros servicios del inmueble).';

  @override
  String get ownerVerificationDniNumber => 'Número de DNI';

  @override
  String get ownerVerificationDniNumberHint => 'Ej. 8 dígitos';

  @override
  String get ownerVerificationDniFront => 'DNI — anverso';

  @override
  String get ownerVerificationDniBack => 'DNI — reverso';

  @override
  String get ownerVerificationBills => 'Recibos de servicios (luz / agua)';

  @override
  String get ownerVerificationNeedTwoBills =>
      'Añade al menos dos fotos de recibos (por ejemplo luz y agua).';

  @override
  String get ownerVerificationAddBill => 'Añadir foto de recibo';

  @override
  String get ownerVerificationPickPhoto => 'Elegir foto';

  @override
  String get ownerVerificationChangePhoto => 'Cambiar';

  @override
  String get ownerVerificationSubmit => 'Enviar para revisión';

  @override
  String get ownerVerificationSubmitting => 'Enviando…';

  @override
  String get ownerVerificationSuccess =>
      'Documentos guardados (pendiente de revisión)';

  @override
  String get ownerVerificationLoadError => 'No se pudo cargar tu envío';

  @override
  String get ownerVerificationRetry => 'Reintentar';

  @override
  String get ownerVerificationImageTooLarge =>
      'La imagen debe pesar menos de 5 MB';

  @override
  String get ownerVerificationStatusPending => 'En revisión';

  @override
  String get ownerVerificationStatusApproved => 'Aprobado';

  @override
  String get ownerVerificationStatusRejected => 'Rechazado';

  @override
  String get ownerVerificationAdminNote => 'Comentario del revisor';

  @override
  String get profileRiderVerification => 'Mi motocicleta';

  @override
  String get profileRiderVerificationSubtitle =>
      'Tarjeta de propiedad y datos de la moto (obligatorio para reservar)';

  @override
  String get riderVerificationTitle => 'Verificación de motocicleta';

  @override
  String get riderVerificationIntro =>
      'Sube una foto legible de la tarjeta de propiedad del vehículo e indica los datos de tu moto. Un administrador debe aprobarlo antes de que puedas reservar.';

  @override
  String get riderVerificationOwnershipCard =>
      'Tarjeta de propiedad del vehículo (foto)';

  @override
  String get riderVerificationBrand => 'Marca';

  @override
  String get riderVerificationModel => 'Modelo';

  @override
  String get riderVerificationYear => 'Año';

  @override
  String get riderVerificationPlate => 'Placa';

  @override
  String get riderVerificationColor => 'Color';

  @override
  String get riderVerificationSubmit => 'Enviar para revisión';

  @override
  String get riderVerificationSubmitting => 'Enviando…';

  @override
  String get riderVerificationSuccess =>
      'Datos guardados (pendiente de revisión)';

  @override
  String get riderVerificationLoadError => 'No se pudieron cargar tus datos';

  @override
  String get riderVerificationRetry => 'Reintentar';

  @override
  String get riderReserveBlockedTitle => 'Verificación requerida';

  @override
  String get riderReserveBlockedBody =>
      'Para reservar necesitas un perfil de moto aprobado (tarjeta de propiedad y datos del vehículo).';

  @override
  String get riderReserveVerificationCta => 'Completar verificación de moto';

  @override
  String get profileLogout => 'Cerrar sesión';

  @override
  String get bookingsTitle => 'Mis reservas';

  @override
  String get bookingsLoadError => 'Error al cargar reservas';

  @override
  String get bookingsRetry => 'Reintentar';

  @override
  String get bookingsEmpty => 'Aún no tienes reservas.';

  @override
  String get bookingsDirections => 'Cómo llegar';

  @override
  String get bookingsDirectionsError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get bookingsDirectionsBadLocation =>
      'Este espacio no tiene coordenadas válidas.';

  @override
  String get bookingsDirectionsLoadError =>
      'No se pudo cargar la ubicación del espacio.';

  @override
  String get bookingsDirectionsOpenFailed =>
      'No se pudo abrir el mapa. En el emulador instala Chrome o Google Maps, o prueba en un teléfono real.';

  @override
  String get embeddedMapNavigateExternally => 'Navegar con otra app';

  @override
  String get embeddedMapUnavailable =>
      'El mapa integrado solo está en las apps Android e iOS. Usa el botón para abrir Maps en el navegador u otra app.';

  @override
  String get hostBookingsTitle => 'Reservas de mis espacios';

  @override
  String get hostBookingsSubtitle =>
      'Las que aceptes siguen en esta misma pantalla, abajo, como «Confirmada». '
      'La pestaña inferior «Mis reservas» es solo si tú reservas como motociclista.';

  @override
  String get hostBookingsEmpty =>
      'Nadie ha reservado tus espacios todavía.';

  @override
  String get hostBookingsLoadError => 'No se pudieron cargar las reservas';

  @override
  String get hostBookingsRetry => 'Reintentar';

  @override
  String get hostBookingsAccept => 'Aceptar';

  @override
  String get hostBookingsReject => 'Rechazar';

  @override
  String get hostBookingsRefreshTooltip => 'Actualizar';

  @override
  String get hostBookingsAccepted => 'Reserva aceptada';

  @override
  String get hostBookingsRejected => 'Reserva rechazada';

  @override
  String get hostBookingsSectionPending => 'Por confirmar';

  @override
  String get hostBookingsSectionHistory => 'Aceptadas y demás';

  @override
  String get bookingStatusPending => 'Pendiente';

  @override
  String get bookingStatusConfirmed => 'Confirmada';

  @override
  String get bookingStatusActive => 'En curso';

  @override
  String get bookingStatusCompleted => 'Finalizada';

  @override
  String get bookingStatusCancelled => 'Cancelada';

  @override
  String get spaceReserveCta => 'Reservar';

  @override
  String get spaceReserveLogin => 'Inicia sesión para reservar';

  @override
  String get spaceReserveNotAvailable => 'No disponible para reservar';

  @override
  String get spaceReserveOwnSpace => 'Es tu propio espacio';

  @override
  String get spaceReserveAlreadyBooked =>
      'Ya tienes una reserva en este espacio. Revisa «Mis reservas».';

  @override
  String get spaceDetailYouHaveReservation => 'Tienes una reserva';

  @override
  String get spaceReserveSheetTitle => 'Nueva reserva';

  @override
  String get spaceReserveStartDate => 'Inicio';

  @override
  String get spaceReserveEndDate => 'Fin';

  @override
  String get spaceReservePickDate => 'Elegir';

  @override
  String get spaceReserveSubmit => 'Confirmar reserva';

  @override
  String get spaceReserveSubmitting => 'Reservando…';

  @override
  String get spaceReserveSuccess => 'Reserva creada';

  @override
  String get spaceReserveViewBookings => 'Ver mis reservas';

  @override
  String get spaceReserveErrorDates =>
      'La fecha de fin debe ser posterior al inicio y ambas en el futuro.';

  @override
  String get spaceReserveBillingMode => 'Tipo de reserva';

  @override
  String get spaceReserveModeHour => 'Hora';

  @override
  String get spaceReserveModeDay => 'Día';

  @override
  String get spaceReserveModeWeek => 'Semana';

  @override
  String get spaceReserveModeMonth => 'Mes';

  @override
  String get spaceReserveDate => 'Día';

  @override
  String get spaceReserveStartTime => 'Hora inicio';

  @override
  String get spaceReserveEndTime => 'Hora fin';

  @override
  String get spaceReservePickTime => 'Elegir';

  @override
  String get spaceReserveHoursSuffix => 'h';

  @override
  String get spaceReserveDaysSuffix => 'd';

  @override
  String get spaceReserveWeeksSuffix => 'sem';

  @override
  String get spaceReserveMonthsSuffix => 'mes';

  @override
  String get spaceReserveHourlyInvalidHint =>
      'La hora de inicio debe ser posterior a la hora actual. El fin debe quedar en el futuro.';

  @override
  String get spaceReserveHourEndBeforeStart =>
      'La hora de fin debe ser posterior a la de inicio.';
}
