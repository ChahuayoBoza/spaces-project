import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/locale/app_locale.dart';
import 'package:moto_parking/core/routing/app_router.dart';
import 'package:moto_parking/core/theme/app_theme.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

class MotoParkingApp extends ConsumerWidget {
  const MotoParkingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final localeAsync = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'Moto Parking',
      onGenerateTitle: (context) =>
          AppLocalizations.maybeOf(context)?.appTitle ?? 'Moto Parking',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      locale: localeAsync.valueOrNull,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (deviceLocale, supported) {
        for (final locale in supported) {
          if (locale.languageCode == deviceLocale?.languageCode) {
            return locale;
          }
        }
        return const Locale('es');
      },
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
