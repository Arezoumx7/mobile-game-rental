import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/mock_data_service.dart';
import '../../auth/presentation/auth_provider.dart';
import 'rental_provider.dart';

class UserOrdersScreen extends ConsumerWidget {
  const UserOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final rentals = ref
        .watch(rentalProvider)
        .where((r) => r.userId == (user?.id ?? 'user-1'))
        .toList();
    final games = ref.watch(mockBoardGamesProvider);
    ref.watch(lateFeePerDayProvider);
    final rentalNotifier = ref.read(rentalProvider.notifier);

    final dateFmt = DateFormat('dd MMM yyyy');
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Rincian Pesanan & Denda')),
      body: rentals.isEmpty
          ? const Center(child: Text('Belum ada riwayat sewa.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: rentals.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final rental = rentals[index];
                final game = games.firstWhere(
                  (g) => g.id == rental.boardGameId,
                  orElse: () => games.first,
                );
                final lateDays = rentalNotifier.calculateLateDays(rental);
                final latePenalty = rentalNotifier.calculateLatePenalty(rental);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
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
                        const SizedBox(height: 6),
                        Text(
                          'Tanggal: ${dateFmt.format(rental.startDate)} - ${dateFmt.format(rental.endDate)} (${rental.durationDays} hari)',
                        ),
                        Text(
                          'Biaya Sewa: ${currency.format(rental.rentalPriceTotal)} • Deposit: ${currency.format(rental.depositAmount)}',
                        ),
                        Text(
                          'Ongkir: ${currency.format(rental.shippingFee)} • Total Dibayar: ${currency.format(rental.totalPaid)}',
                        ),
                        if (latePenalty > 0) ...[
                          const Divider(height: 16),
                          Text(
                            'Denda Keterlambatan ($lateDays hari): ${currency.format(latePenalty)}',
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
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
