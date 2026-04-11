import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moto_parking/app.dart';
import 'package:moto_parking/bootstrap.dart';

void main() {
  testWidgets('MotoParkingApp construye sin errores', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: buildDioOverrides(),
        child: const MotoParkingApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
