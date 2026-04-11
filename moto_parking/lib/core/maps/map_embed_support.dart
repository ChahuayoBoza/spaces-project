import 'package:flutter/foundation.dart';

/// Mapa nativo de Google (SDK) solo en Android/iOS; web/escritorio usan `url_launcher`.
bool get supportsEmbeddedGoogleMap =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);
