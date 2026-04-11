import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/data/spaces_repository.dart';

final myParkingSpacesProvider =
    FutureProvider.autoDispose<List<ParkingSpace>>((ref) {
  return ref.watch(spacesRepositoryProvider).fetchMine();
});
