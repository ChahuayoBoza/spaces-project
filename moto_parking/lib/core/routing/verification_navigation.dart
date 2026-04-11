import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/routing/publish_space_navigation.dart';
import 'package:moto_parking/core/routing/redirect_utils.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/verification/data/owner_property_verification_repository.dart';
import 'package:moto_parking/features/verification/data/rider_vehicle_verification_repository.dart';

/// Publicar solo si la titularidad del inmueble está **aprobada** (o admin).
Future<void> openPublishSpaceIfVerified(
  BuildContext context,
  WidgetRef ref,
) async {
  final session = ref.read(sessionProvider).valueOrNull;
  if (session == null) {
    context.push(loginPathWithFrom('/explore'));
    return;
  }
  if (session.user.role == 'admin') {
    openPublishSpaceScreen(context);
    return;
  }
  if (!session.user.canPublishParkingSpace) {
    return;
  }
  final v = await ref.read(ownerPropertyVerificationRepositoryProvider).fetchMine();
  if (!context.mounted) {
    return;
  }
  if (v?.status == 'approved') {
    openPublishSpaceScreen(context);
    return;
  }
  context.push('/owner-verification');
}

/// Reservar solo si la verificación de moto está **aprobada** (o admin).
Future<void> openReserveIfRiderVerified(
  BuildContext context,
  WidgetRef ref,
  String spaceId,
) async {
  final reservePath = '/spaces/$spaceId/reserve';
  final session = ref.read(sessionProvider).valueOrNull;
  if (session == null) {
    context.push(loginPathWithFrom(reservePath));
    return;
  }
  if (session.user.role == 'admin') {
    context.push(reservePath);
    return;
  }
  final r = await ref.read(riderVehicleVerificationRepositoryProvider).fetchMine();
  if (!context.mounted) {
    return;
  }
  if (r?.status == 'approved') {
    context.push(reservePath);
    return;
  }
  context.push(
    Uri(
      path: '/rider-vehicle-verification',
      queryParameters: {'from': reservePath},
    ).toString(),
  );
}
