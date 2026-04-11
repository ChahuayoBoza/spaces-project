import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/features/auth/domain/auth_roles.dart';

/// Paso 1 del registro: elegir si buscas estacionamiento o ofreces espacio.
class RegisterRoleScreen extends StatelessWidget {
  const RegisterRoleScreen({super.key});

  void _goToForm(BuildContext context, String role) {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    final uri = Uri(
      path: '/register/form',
      queryParameters: {
        'role': role,
        if (from != null && from.isNotEmpty) 'from': from,
      },
    );
    context.push(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear cuenta'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              '¿Cómo vas a usar Moto Parking?',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Elige una opción. Podrás iniciar sesión igual después; esto define qué puedes hacer en la app.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            _RoleOptionCard(
              icon: Icons.two_wheeler_rounded,
              title: 'Busco donde estacionar mi moto',
              subtitle:
                  'Ver espacios disponibles, reservar y gestionar tus reservas.',
              onTap: () => _goToForm(context, AuthRoles.motorcyclist),
            ),
            const SizedBox(height: 16),
            _RoleOptionCard(
              icon: Icons.local_parking_rounded,
              title: 'Ofrezco un espacio de estacionamiento',
              subtitle:
                  'Publicar y administrar tus espacios para que otros motociclistas reserven.',
              onTap: () => _goToForm(context, AuthRoles.spaceOwner),
            ),
            const SizedBox(height: 24),
            Center(
              child: TextButton(
                onPressed: () => context.pop(),
                child: const Text('Ya tengo cuenta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 32, color: cs.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.35,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Continuar',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: cs.primary,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: cs.primary,
                          size: 22,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
