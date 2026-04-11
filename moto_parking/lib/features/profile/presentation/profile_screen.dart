import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/locale/app_locale.dart';
import 'package:moto_parking/core/routing/verification_navigation.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static String _languageSummary(AppLocalizations l10n, Locale? chosen) {
    if (chosen == null) {
      return l10n.profileLanguageSystem;
    }
    return chosen.languageCode == 'es'
        ? l10n.profileLanguageSpanish
        : l10n.profileLanguageEnglish;
  }

  static Future<void> _openLanguageSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final l10n = AppLocalizations.of(context);
              final asyncLoc = ref.watch(appLocaleProvider);
              final selected = asyncLoc.valueOrNull == null
                  ? 'system'
                  : asyncLoc.valueOrNull!.languageCode;

              Future<void> pick(String code) async {
                await ref.read(appLocaleProvider.notifier).setLanguageCode(code);
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                }
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: Text(l10n.profileLanguageSystem),
                    value: 'system',
                    groupValue: selected,
                    onChanged: (_) => pick('system'),
                  ),
                  RadioListTile<String>(
                    title: Text(l10n.profileLanguageEnglish),
                    value: 'en',
                    groupValue: selected,
                    onChanged: (_) => pick('en'),
                  ),
                  RadioListTile<String>(
                    title: Text(l10n.profileLanguageSpanish),
                    value: 'es',
                    groupValue: selected,
                    onChanged: (_) => pick('es'),
                  ),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).valueOrNull;
    final l10n = AppLocalizations.of(context);
    final localeAsync = ref.watch(appLocaleProvider);
    final localeSummary =
        _languageSummary(l10n, localeAsync.valueOrNull);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.language_rounded),
              title: Text(l10n.profileLanguage),
              subtitle: Text(
                localeAsync.isLoading
                    ? '…'
                    : '${l10n.profileLanguageSubtitle} · $localeSummary',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openLanguageSheet(context, ref),
            ),
          ),
          if (session == null) ...[
            const SizedBox(height: 32),
            Center(child: Text(l10n.profileNoSession)),
          ] else ...[
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 40,
              child: Text(
                session.user.firstName.isNotEmpty
                    ? session.user.firstName[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 32),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              session.user.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              session.user.email,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Center(
              child: Chip(label: Text(session.user.role)),
            ),
            if (session.user.role != 'admin') ...[
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.two_wheeler_outlined),
                  title: Text(l10n.profileRiderVerification),
                  subtitle: Text(l10n.profileRiderVerificationSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/rider-vehicle-verification'),
                ),
              ),
            ],
            if (session.user.canPublishParkingSpace) ...[
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.garage_outlined),
                  title: Text(l10n.profileMySpaces),
                  subtitle: Text(l10n.profileMySpacesSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/my-spaces'),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.add_business_outlined),
                  title: Text(l10n.profilePublishSpace),
                  subtitle: Text(l10n.profilePublishSpaceSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openPublishSpaceIfVerified(context, ref),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.inbox_outlined),
                  title: Text(l10n.profileHostBookings),
                  subtitle: Text(l10n.profileHostBookingsSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/host-bookings'),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.folder_shared_outlined),
                  title: Text(l10n.profileOwnerVerification),
                  subtitle: Text(l10n.profileOwnerVerificationSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/owner-verification'),
                ),
              ),
            ],
            const SizedBox(height: 32),
            FilledButton.tonal(
              onPressed: () async {
                await ref.read(sessionProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/explore');
                }
              },
              child: Text(l10n.profileLogout),
            ),
          ],
        ],
      ),
    );
  }
}
