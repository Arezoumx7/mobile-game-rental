import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_model.dart';
import 'auth_provider.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.casino_rounded,
                  size: 64,
                  color: Color(0xFF3F51B5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Board Game Rental',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pilih role untuk masuk (Mode Simulasi)',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () =>
                      ref.read(authProvider.notifier).loginAsRole(UserRole.user),
                  icon: const Icon(Icons.person),
                  label: const Text('Masuk sebagai User (Penyewa)'),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => ref
                      .read(authProvider.notifier)
                      .loginAsRole(UserRole.owner),
                  icon: const Icon(Icons.storefront),
                  label: const Text('Masuk sebagai Owner (Pemilik Toko)'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => ref
                      .read(authProvider.notifier)
                      .loginAsRole(UserRole.admin),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Masuk sebagai Admin (Platform)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
