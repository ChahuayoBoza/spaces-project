import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:moto_parking/core/network/api_response_parser.dart';
import 'package:moto_parking/core/network/dio_factory.dart';
import 'package:moto_parking/core/network/dio_provider.dart';
import 'package:moto_parking/features/bookings/data/booking_model.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository(ref.watch(dioProvider));
});

class BookingsRepository {
  BookingsRepository(this._dio);

  final Dio _dio;

  Future<List<BookingModel>> fetchMine({int limit = 30, int offset = 0}) async {
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>(
        '/bookings/my',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      ),
    );
    return ApiResponseParser.dataAsList(res, BookingModel.fromJson);
  }

  /// Reservas en espacios del anfitrión (`space_owner` / `admin`).
  Future<List<BookingModel>> fetchAsHost({
    String? status,
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await _dio.guard(
      () => _dio.get<Map<String, dynamic>>(
        '/bookings/as-host',
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
          'limit': limit,
          'offset': offset,
        },
      ),
    );
    return ApiResponseParser.dataAsList(res, BookingModel.fromJson);
  }

  Future<BookingModel> confirmBookingHost(String bookingId) async {
    final res = await _dio.guard(
      () => _dio.post<Map<String, dynamic>>('/bookings/$bookingId/confirm'),
    );
    final map = ApiResponseParser.parseObject(res);
    return BookingModel.fromJson(
      Map<String, dynamic>.from(map['data'] as Map),
    );
  }

  Future<BookingModel> cancelBookingAsHost(
    String bookingId, {
    String? reason,
  }) async {
    final res = await _dio.guard(
      () => _dio.post<Map<String, dynamic>>(
        '/bookings/$bookingId/cancel',
        data: reason != null && reason.trim().isNotEmpty
            ? {'reason': reason.trim()}
            : <String, dynamic>{},
      ),
    );
    final map = ApiResponseParser.parseObject(res);
    return BookingModel.fromJson(
      Map<String, dynamic>.from(map['data'] as Map),
    );
  }

  /// Crea reserva (requiere JWT). El API exige `startDate` & `endDate` en el futuro (ISO 8601).
  Future<BookingModel> createBooking({
    required String parkingSpaceId,
    required DateTime startDate,
    required DateTime endDate,
    String? notes,
  }) async {
    final res = await _dio.guard(
      () => _dio.post<Map<String, dynamic>>(
        '/bookings',
        data: {
          'parkingSpaceId': parkingSpaceId,
          'startDate': startDate.toUtc().toIso8601String(),
          'endDate': endDate.toUtc().toIso8601String(),
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      ),
    );
    final map = ApiResponseParser.parseObject(res);
    return BookingModel.fromJson(
      Map<String, dynamic>.from(map['data'] as Map),
    );
  }
}
