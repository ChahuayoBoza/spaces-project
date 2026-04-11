import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/features/auth/domain/auth_session.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';

/// Notifica a [GoRouter] cuando cambia la sesión (login / logout / 401).
final routerRefreshProvider = Provider<RouterRefresh>((ref) {
  final notifier = RouterRefresh(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

class RouterRefresh extends ChangeNotifier {
  RouterRefresh(this._ref) {
    _ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (_, _) {
      notifyListeners();
    });
  }

  final Ref _ref;
}
