import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/verification/data/rider_vehicle_verification.dart';

final riderVehicleVerificationRepositoryProvider =
    Provider<RiderVehicleVerificationRepository>((ref) {
  return RiderVehicleVerificationRepository(ref.watch(dioProvider));
});

class RiderVehicleVerificationRepository {
  RiderVehicleVerificationRepository(this._dio);

  final Dio _dio;

  Future<RiderVehicleVerification?> fetchMine() async {
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>('/rider-vehicle-verification/me'),
    );
    final map = ApiResponseParser.parseObject(res);
    final raw = map['data'];
    if (raw == null) {
      return null;
    }
    if (raw is! Map) {
      return null;
    }
    return RiderVehicleVerification.fromJson(
      Map<String, dynamic>.from(raw),
    );
  }

  Future<RiderVehicleVerification> submit({
    required String ownershipCardImageUrl,
    required String motorcycleBrand,
    required String motorcycleModel,
    required int motorcycleYear,
    required String licensePlate,
    required String motorcycleColor,
  }) async {
    final res = await _dio.guard(
      () => _dio.put<Map<String, dynamic>>(
            '/rider-vehicle-verification/me',
            data: {
              'ownershipCardImageUrl': ownershipCardImageUrl.trim(),
              'motorcycleBrand': motorcycleBrand.trim(),
              'motorcycleModel': motorcycleModel.trim(),
              'motorcycleYear': motorcycleYear,
              'licensePlate': licensePlate.trim(),
              'motorcycleColor': motorcycleColor.trim(),
            },
          ),
    );
    final m = ApiResponseParser.parseObject(res);
    return RiderVehicleVerification.fromJson(
      Map<String, dynamic>.from(m['data'] as Map),
    );
  }
}

final riderVerificationProvider =
    FutureProvider.autoDispose<RiderVehicleVerification?>((ref) async {
  final session = ref.watch(sessionProvider).valueOrNull;
  if (session == null) {
    return null;
  }
  if (session.user.role == 'admin') {
    return null;
  }
  return ref.watch(riderVehicleVerificationRepositoryProvider).fetchMine();
});
