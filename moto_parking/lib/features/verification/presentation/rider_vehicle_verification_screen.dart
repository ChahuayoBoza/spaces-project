import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/core/routing/redirect_utils.dart';
import 'package:moto_parking/features/spaces/data/uploads_repository.dart';
import 'package:moto_parking/features/verification/data/rider_vehicle_verification.dart';
import 'package:moto_parking/features/verification/data/rider_vehicle_verification_repository.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

const _maxImageBytes = 5 * 1024 * 1024;

class RiderVehicleVerificationScreen extends ConsumerStatefulWidget {
  const RiderVehicleVerificationScreen({super.key});

  @override
  ConsumerState<RiderVehicleVerificationScreen> createState() =>
      _RiderVehicleVerificationScreenState();
}

class _RiderVehicleVerificationScreenState
    extends ConsumerState<RiderVehicleVerificationScreen> {
  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _plate = TextEditingController();
  final _color = TextEditingController();
  String? _ownershipUrl;
  var _submitting = false;

  @override
  void dispose() {
    _brand.dispose();
    _model.dispose();
    _year.dispose();
    _plate.dispose();
    _color.dispose();
    super.dispose();
  }

  void _apply(RiderVehicleVerification v) {
    _brand.text = v.motorcycleBrand;
    _model.text = v.motorcycleModel;
    _year.text = v.motorcycleYear.toString();
    _plate.text = v.licensePlate;
    _color.text = v.motorcycleColor;
    _ownershipUrl = v.ownershipCardImageUrl;
  }

  String _statusLabel(AppLocalizations l10n, String s) {
    switch (s) {
      case 'approved':
        return l10n.ownerVerificationStatusApproved;
      case 'rejected':
        return l10n.ownerVerificationStatusRejected;
      default:
        return l10n.ownerVerificationStatusPending;
    }
  }

  Future<String?> _pickAndUpload() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2200,
      imageQuality: 88,
    );
    if (x == null) return null;
    final bytes = await x.readAsBytes();
    if (bytes.length > _maxImageBytes) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.ownerVerificationImageTooLarge)),
      );
      return null;
    }
    final name = x.name.isNotEmpty ? x.name : 'upload.jpg';
    try {
      return await ref.read(uploadsRepositoryProvider).uploadParkingImage(
            bytes: bytes,
            filename: name,
          );
    } on ApiException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
      return null;
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (_ownershipUrl == null || _ownershipUrl!.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.riderVerificationOwnershipCard)),
      );
      return;
    }
    final y = int.tryParse(_year.text.trim());
    if (y == null || y < 1980 || y > DateTime.now().year + 1) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.riderVerificationYear)),
      );
      return;
    }
    if (_brand.text.trim().length < 2 ||
        _model.text.trim().isEmpty ||
        _plate.text.trim().length < 2 ||
        _color.text.trim().length < 2) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.genericError)),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(riderVehicleVerificationRepositoryProvider).submit(
            ownershipCardImageUrl: _ownershipUrl!,
            motorcycleBrand: _brand.text.trim(),
            motorcycleModel: _model.text.trim(),
            motorcycleYear: y,
            licensePlate: _plate.text.trim(),
            motorcycleColor: _color.text.trim(),
          );
      ref.invalidate(riderVerificationProvider);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.riderVerificationSuccess)),
      );
      final rawFrom = GoRouterState.of(context).uri.queryParameters['from'];
      final path = safePostAuthRedirect(rawFrom);
      if (path != null) {
        context.go(path);
      } else {
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(riderVerificationProvider, (prev, next) {
      final v = next.asData?.value;
      if (v == null) return;
      final prevV = prev?.asData?.value;
      if (prevV != null &&
          prevV.id == v.id &&
          prevV.updatedAt == v.updatedAt) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _apply(v));
      });
    });
    final async = ref.watch(riderVerificationProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.riderVerificationTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  e is ApiException ? e.message : l10n.riderVerificationLoadError,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(riderVerificationProvider),
                  child: Text(l10n.riderVerificationRetry),
                ),
              ],
            ),
          ),
        ),
        data: (existing) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(riderVerificationProvider);
              await ref.read(riderVerificationProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (existing != null) ...[
                  Chip(
                    label: Text(_statusLabel(l10n, existing.status)),
                    visualDensity: VisualDensity.compact,
                  ),
                  if (existing.adminNotes != null &&
                      existing.adminNotes!.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.ownerVerificationAdminNote,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(existing.adminNotes!.trim()),
                  ],
                  const SizedBox(height: 16),
                ],
                Text(
                  l10n.riderVerificationIntro,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.riderVerificationOwnershipCard,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Material(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () async {
                        final u = await _pickAndUpload();
                        if (u != null && mounted) setState(() => _ownershipUrl = u);
                      },
                      child: _ownershipUrl != null && _ownershipUrl!.isNotEmpty
                          ? Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(_ownershipUrl!, fit: BoxFit.cover),
                                Positioned(
                                  right: 8,
                                  bottom: 8,
                                  child: FilledButton.tonal(
                                    onPressed: () async {
                                      final u = await _pickAndUpload();
                                      if (u != null && mounted) {
                                        setState(() => _ownershipUrl = u);
                                      }
                                    },
                                    child: Text(l10n.ownerVerificationChangePhoto),
                                  ),
                                ),
                              ],
                            )
                          : Center(
                              child: Text(
                                l10n.ownerVerificationPickPhoto,
                                textAlign: TextAlign.center,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _brand,
                  decoration: InputDecoration(
                    labelText: l10n.riderVerificationBrand,
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _model,
                  decoration: InputDecoration(
                    labelText: l10n.riderVerificationModel,
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _year,
                  decoration: InputDecoration(
                    labelText: l10n.riderVerificationYear,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _plate,
                  decoration: InputDecoration(
                    labelText: l10n.riderVerificationPlate,
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.none,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _color,
                  decoration: InputDecoration(
                    labelText: l10n.riderVerificationColor,
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? Text(l10n.riderVerificationSubmitting)
                      : Text(l10n.riderVerificationSubmit),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
