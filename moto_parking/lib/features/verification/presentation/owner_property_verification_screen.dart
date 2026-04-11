import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/features/spaces/data/uploads_repository.dart';
import 'package:moto_parking/features/verification/data/owner_property_verification.dart';
import 'package:moto_parking/features/verification/data/owner_property_verification_repository.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

const _maxImageBytes = 5 * 1024 * 1024;
const _maxBills = 10;

class OwnerPropertyVerificationScreen extends ConsumerStatefulWidget {
  const OwnerPropertyVerificationScreen({super.key});

  @override
  ConsumerState<OwnerPropertyVerificationScreen> createState() =>
      _OwnerPropertyVerificationScreenState();
}

class _OwnerPropertyVerificationScreenState
    extends ConsumerState<OwnerPropertyVerificationScreen> {
  final _dniCtrl = TextEditingController();
  String? _frontUrl;
  String? _backUrl;
  final List<String> _billUrls = [];
  bool _submitting = false;

  @override
  void dispose() {
    _dniCtrl.dispose();
    super.dispose();
  }

  void _applyServer(OwnerPropertyVerification v) {
    _dniCtrl.text = v.dniNumber;
    _frontUrl = v.dniFrontImageUrl;
    _backUrl = v.dniBackImageUrl;
    _billUrls
      ..clear()
      ..addAll(v.utilityBillImageUrls);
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
    final picker = ImagePicker();
    final x = await picker.pickImage(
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
    final dni = _dniCtrl.text.trim();
    if (dni.length < 8) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.ownerVerificationDniNumberHint)),
      );
      return;
    }
    if (_frontUrl == null ||
        _frontUrl!.isEmpty ||
        _backUrl == null ||
        _backUrl!.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.ownerVerificationDniFront)),
      );
      return;
    }
    if (_billUrls.length < 2) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.ownerVerificationNeedTwoBills)),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(ownerPropertyVerificationRepositoryProvider).submit(
            dniNumber: dni,
            dniFrontImageUrl: _frontUrl!,
            dniBackImageUrl: _backUrl!,
            utilityBillImageUrls: List<String>.from(_billUrls),
          );
      ref.invalidate(ownerVerificationProvider);
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.ownerVerificationSuccess)),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _photoSlot({
    required String label,
    required String? url,
    required VoidCallback onPick,
  }) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 16 / 10,
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPick,
              child: url != null && url.isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(url, fit: BoxFit.cover),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: FilledButton.tonal(
                            onPressed: onPick,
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
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(ownerVerificationProvider, (prev, next) {
      if (!next.hasValue || next.value == null) return;
      final v = next.value!;
      final prevV = prev?.asData?.value;
      if (prevV != null &&
          prevV.id == v.id &&
          prevV.updatedAt == v.updatedAt) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _applyServer(v));
      });
    });
    final async = ref.watch(ownerVerificationProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ownerVerificationTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  e is ApiException ? e.message : l10n.ownerVerificationLoadError,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(ownerVerificationProvider),
                  child: Text(l10n.ownerVerificationRetry),
                ),
              ],
            ),
          ),
        ),
        data: (existing) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(ownerVerificationProvider);
              await ref.read(ownerVerificationProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (existing != null) ...[
                  Row(
                    children: [
                      Chip(
                        label: Text(_statusLabel(l10n, existing.status)),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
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
                  l10n.ownerVerificationIntro,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _dniCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.ownerVerificationDniNumber,
                    hintText: l10n.ownerVerificationDniNumberHint,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                ),
                const SizedBox(height: 16),
                _photoSlot(
                  label: l10n.ownerVerificationDniFront,
                  url: _frontUrl,
                  onPick: () async {
                    final u = await _pickAndUpload();
                    if (u != null && mounted) setState(() => _frontUrl = u);
                  },
                ),
                const SizedBox(height: 20),
                _photoSlot(
                  label: l10n.ownerVerificationDniBack,
                  url: _backUrl,
                  onPick: () async {
                    final u = await _pickAndUpload();
                    if (u != null && mounted) setState(() => _backUrl = u);
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.ownerVerificationBills,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                ..._billUrls.asMap().entries.map((e) {
                  final url = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          url,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text('#${e.key + 1}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            setState(() => _billUrls.remove(url)),
                      ),
                    ),
                  );
                }),
                if (_billUrls.length < _maxBills)
                  OutlinedButton.icon(
                    onPressed: () async {
                      final u = await _pickAndUpload();
                      if (u != null && mounted) {
                        setState(() => _billUrls.add(u));
                      }
                    },
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: Text(l10n.ownerVerificationAddBill),
                  ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? Text(l10n.ownerVerificationSubmitting)
                      : Text(l10n.ownerVerificationSubmit),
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
