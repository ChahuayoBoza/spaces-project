import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/data/spaces_repository.dart';

final parkingSpaceByIdProvider =
    FutureProvider.autoDispose.family<ParkingSpace, String>((ref, id) {
  return ref.watch(spacesRepositoryProvider).getById(id);
});
