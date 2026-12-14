import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/mock_data_service.dart';
import '../../auth/presentation/auth_provider.dart';

class UserOrdersScreen extends ConsumerWidget {
  const UserOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final rentals = ref
        .watch(mockRentalsProvider)
        .where((r) => r.userId == user?.id)
        .toList();
    final games = ref.watch(mockBoardGamesProvider);
    final penalties = ref.watch(mockPenaltiesProvider);
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan & Riwayat Sewa')),
      body: rentals.isEmpty
          ? const Center(child: Text('Belum ada riwayat sewa.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: rentals.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final rental = rentals[index];
                final game = games.firstWhere(
                  (g) => g.id == rental.boardGameId,
                  orElse: () => games.first,
                );
                final rentalPenalties = penalties
                    .where((p) => p.rentalId == rental.id)
                    .toList();

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              game.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Chip(label: Text(rental.status.name.toUpperCase())),
                          ],
                        ),
                        Text(
                          'Durasi: ${rental.durationDays} hari • Total: ${currency.format(rental.totalPaid)}',
                        ),
                        if (rentalPenalties.isNotEmpty) ...[
                          const Divider(),
                          ...rentalPenalties.map(
                            (p) => Text(
                              'Denda: ${currency.format(p.totalPenalty)} (${p.description ?? p.type.name}) - ${p.isPaid ? "Lunas" : "Belum Lunas"}',
                              style: TextStyle(
                                color: p.isPaid ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
