import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/rental_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../board_games/presentation/owner_inventory_screen.dart';

class UserOrdersScreen extends ConsumerWidget {
  const UserOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final rentals = ref
        .watch(rentalsProvider)
        .where((r) => r.userId == user?.id)
        .toList();
    final games = ref.watch(ownerInventoryProvider);
    final store = ref.watch(storeConfigProvider);
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFmt = DateFormat('dd MMM yyyy');

    final latestRental = rentals.isNotEmpty ? rentals.first : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Profil & Peminjaman'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              ref.read(authProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF141E30), Color(0xFF243B55)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.amber,
                  child: Icon(Icons.person, size: 34, color: Color(0xFF141E30)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Pengguna MeepleGo',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '-',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${user?.phone ?? "-"} • ${user?.address ?? "-"}',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Informasi Peminjaman Terakhir',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (latestRental == null)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Anda belum memiliki riwayat peminjaman.'),
              ),
            )
          else ...[
            _RentalCard(
              rental: latestRental,
              gameTitle: games
                      .where((g) => g.id == latestRental.boardGameId)
                      .firstOrNull
                      ?.title ??
                  latestRental.boardGameId,
              currency: currency,
              dateFmt: dateFmt,
              lateFeePerDay: store.lateFeePerDay,
              isHighlighted: true,
            ),
            if (rentals.length > 1) ...[
              const SizedBox(height: 16),
              Text(
                'Riwayat Peminjaman Sebelumnya',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...rentals.skip(1).map(
                    (r) => _RentalCard(
                      rental: r,
                      gameTitle: games
                              .where((g) => g.id == r.boardGameId)
                              .firstOrNull
                              ?.title ??
                          r.boardGameId,
                      currency: currency,
                      dateFmt: dateFmt,
                      lateFeePerDay: store.lateFeePerDay,
                    ),
                  ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RentalCard extends StatelessWidget {
  final RentalModel rental;
  final String gameTitle;
  final NumberFormat currency;
  final DateFormat dateFmt;
  final double lateFeePerDay;
  final bool isHighlighted;

  const _RentalCard({
    required this.rental,
    required this.gameTitle,
    required this.currency,
    required this.dateFmt,
    required this.lateFeePerDay,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdueDays = rental.status == RentalStatus.returned
        ? 0
        : now.difference(rental.endDate).inDays;
    final isLate =
        overdueDays > 0 || rental.status == RentalStatus.overdue;
    final effectiveDays = overdueDays > 0 ? overdueDays : (isLate ? 1 : 0);
    final penalty = effectiveDays * lateFeePerDay;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isHighlighted
            ? const BorderSide(color: Color(0xFF3F51B5), width: 1.5)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    gameTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    isLate && rental.status != RentalStatus.returned
                        ? 'TERLAMBAT'
                        : rental.status.name.toUpperCase(),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            Text(
              'Periode: ${dateFmt.format(rental.startDate)} - ${dateFmt.format(rental.endDate)} (${rental.durationDays} hari)',
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Dibayar: ${currency.format(rental.totalPaid)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (isLate && rental.status != RentalStatus.returned) ...[
              const SizedBox(height: 8),
              Text(
                'Denda Keterlambatan ($effectiveDays hari): ${currency.format(penalty)}',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
