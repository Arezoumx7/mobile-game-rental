import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/rental_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/app_state_provider.dart';
import 'owner_inventory_screen.dart';

class AdminAnalyticsScreen extends ConsumerWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeConfigProvider);
    final users = ref.watch(usersProvider);
    final rentals = ref.watch(rentalsProvider);
    final games = ref.watch(ownerInventoryProvider);

    final totalCustomers = users.where((u) => u.role == UserRole.user).length;
    final totalRevenue = rentals.fold<double>(0, (sum, r) => sum + r.totalPaid);
    final activeRentals = rentals
        .where((r) =>
            r.status == RentalStatus.active || r.status == RentalStatus.overdue)
        .length;
    final overdueCount =
        rentals.where((r) => r.status == RentalStatus.overdue).length;
    final totalStock = games.fold<int>(0, (sum, g) => sum + g.stock);
    final avgTransaction =
        rentals.isEmpty ? 0.0 : totalRevenue / rentals.length;

    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: Text('Analisis Toko ${store.storeName}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF141E30), Color(0xFF243B55)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.storeName,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currency.format(totalRevenue),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total Pendapatan Toko • Rata-rata ${currency.format(avgTransaction)}/transaksi',
                  style: const TextStyle(color: Colors.amberAccent, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.35,
            children: [
              _StatCard(
                title: 'Total Transaksi',
                value: '${rentals.length}',
                icon: Icons.receipt_long,
                color: Colors.blue,
              ),
              _StatCard(
                title: 'Pelanggan Terdaftar',
                value: '$totalCustomers',
                icon: Icons.people,
                color: Colors.green,
              ),
              _StatCard(
                title: 'Sedang Dipinjam',
                value: '$activeRentals',
                icon: Icons.sports_esports,
                color: Colors.indigo,
              ),
              _StatCard(
                title: 'Melewati Batas Waktu',
                value: '$overdueCount',
                icon: Icons.warning_amber_rounded,
                color: Colors.red,
              ),
              _StatCard(
                title: 'Jumlah Judul Game',
                value: '${games.length}',
                icon: Icons.casino,
                color: Colors.deepPurple,
              ),
              _StatCard(
                title: 'Total Stok Unit',
                value: '$totalStock',
                icon: Icons.inventory_2,
                color: Colors.teal,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Transaksi Terbaru Toko',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...rentals.take(5).map((r) {
            final game = games.where((g) => g.id == r.boardGameId).firstOrNull;
            final renter = users.where((u) => u.id == r.userId).firstOrNull;
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.receipt)),
                title: Text(game?.title ?? r.boardGameId),
                subtitle: Text(
                  '${renter?.name ?? r.userId} • ${DateFormat('dd MMM').format(r.startDate)} - ${DateFormat('dd MMM').format(r.endDate)}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currency.format(r.totalPaid),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      r.status.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        color: r.status == RentalStatus.overdue
                            ? Colors.red
                            : Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
