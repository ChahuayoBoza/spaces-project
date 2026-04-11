import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/verification/data/owner_property_verification.dart';

final ownerPropertyVerificationRepositoryProvider =
    Provider<OwnerPropertyVerificationRepository>((ref) {
  return OwnerPropertyVerificationRepository(ref.watch(dioProvider));
});

class OwnerPropertyVerificationRepository {
  OwnerPropertyVerificationRepository(this._dio);

  final Dio _dio;

  Future<OwnerPropertyVerification?> fetchMine() async {
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>('/owner-property-verification/me'),
    );
    final map = ApiResponseParser.parseObject(res);
    final raw = map['data'];
    if (raw == null) {
      return null;
    }
    if (raw is! Map) {
      return null;
    }
    return OwnerPropertyVerification.fromJson(
      Map<String, dynamic>.from(raw),
    );
  }

  Future<OwnerPropertyVerification> submit({
    required String dniNumber,
    required String dniFrontImageUrl,
    required String dniBackImageUrl,
    required List<String> utilityBillImageUrls,
  }) async {
    final res = await _dio.guard(
      () => _dio.put<Map<String, dynamic>>(
            '/owner-property-verification/me',
            data: {
              'dniNumber': dniNumber.trim(),
              'dniFrontImageUrl': dniFrontImageUrl.trim(),
              'dniBackImageUrl': dniBackImageUrl.trim(),
              'utilityBillImageUrls': utilityBillImageUrls,
            },
          ),
    );
    final m = ApiResponseParser.parseObject(res);
    return OwnerPropertyVerification.fromJson(
      Map<String, dynamic>.from(m['data'] as Map),
    );
  }
}

final ownerVerificationProvider =
    FutureProvider.autoDispose<OwnerPropertyVerification?>((ref) async {
  final session = ref.watch(sessionProvider).valueOrNull;
  if (session == null || !session.user.canPublishParkingSpace) {
    return null;
  }
  return ref.read(ownerPropertyVerificationRepositoryProvider).fetchMine();
});
