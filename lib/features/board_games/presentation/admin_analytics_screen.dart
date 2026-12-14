import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/mock_data_service.dart';

class AdminAnalyticsScreen extends ConsumerWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(mockUsersProvider);
    final rentals = ref.watch(mockRentalsProvider);
    final totalUsers = users.where((u) => u.role == UserRole.user).length;
    final totalOwners = users.where((u) => u.role == UserRole.owner).length;
    final totalRevenue =
        rentals.fold<double>(0, (sum, r) => sum + r.totalPaid);
    final platformCommission = totalRevenue * 0.10; // 10% komisi

    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Analitik Global')),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _StatCard(
            title: 'Total Transaksi',
            value: '${rentals.length}',
            icon: Icons.receipt_long,
            color: Colors.blue,
          ),
          _StatCard(
            title: 'User Aktif',
            value: '$totalUsers',
            icon: Icons.people,
            color: Colors.green,
          ),
          _StatCard(
            title: 'Total Owner',
            value: '$totalOwners',
            icon: Icons.storefront,
            color: Colors.orange,
          ),
          _StatCard(
            title: 'Komisi Platform (10%)',
            value: currency.format(platformCommission),
            icon: Icons.account_balance_wallet,
            color: Colors.purple,
          ),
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
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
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
