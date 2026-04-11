# Moto Parking (Flutter)

Cliente móvil para la plataforma **Spaces** — conecta con `spaces-api` (`/api/v1`).

## Arquitectura

- **Feature-first** bajo `lib/features/` (auth, spaces, bookings, shell, profile).
- **Capas por feature**: `data` (repos + DTOs), `domain` (entidades), `presentation` (UI + Riverpod).
- **Core** (`lib/core/`): red (Dio + interceptores), routing (go_router), tema, config.
- **Estado**: [Riverpod](https://riverpod.dev) (`AsyncNotifier` para sesión, `FutureProvider` para listas).
- **Navegación**: [go_router](https://pub.dev/packages/go_router) con `StatefulShellRoute` (tabs) y rutas full-screen (detalle).
- **Sesión**: tokens en [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage); 401 limpia tokens e invalida sesión vía `bootstrap.dart` (sin imports circulares con Dio).

## Requisitos

- Flutter SDK (stable).
- Backend `spaces-api` en ejecución (p. ej. `npm run dev` en puerto `3000`).

## Configurar URL de la API

| Entorno | URL por defecto |
|--------|-------------------|
| Android emulador | `http://10.0.2.2:3000/api/v1` |
| iOS simulador / escritorio / web | `http://localhost:3000/api/v1` |
| Dispositivo físico | Tu IP LAN, p. ej. `http://192.168.1.20:3000/api/v1` |

Sobrescribir en build:

```bash
flutter run --dart-define=API_BASE_URL=http://TU_IP:3000/api/v1
```

## Comandos

```bash
cd moto_parking
flutter pub get
flutter run
```

Tests / análisis:

```bash
flutter test
dart analyze .
```

## Próximos pasos sugeridos

- Formulario **crear espacio** (rol `space_owner` / `admin`).
- **Reservar** (POST `/bookings`) desde detalle.
- Tests de **repositorios** con `http_mock_adapter` o similar.
- Internacionalización (`flutter gen-l10n`) si amplías mercado.
