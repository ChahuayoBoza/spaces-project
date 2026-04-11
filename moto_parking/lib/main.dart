import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/app.dart';
import 'package:moto_parking/bootstrap.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: buildDioOverrides(),
      child: const MotoParkingApp(),
    ),
  );
}
