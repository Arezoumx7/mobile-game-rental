import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/app_state_provider.dart';
import '../../../core/widgets/smooth_entrance.dart';
import '../../auth/presentation/admin_users_screen.dart';
import '../../auth/presentation/auth_provider.dart';
import 'admin_analytics_screen.dart';
import 'admin_log_console_screen.dart';
import 'admin_master_data_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(usersProvider);
    final rentals = ref.watch(rentalsProvider);
    final logs = ref.watch(activityLogProvider);
    final store = ref.watch(storeConfigProvider);
    final totalRevenue = rentals.fold<double>(0, (sum, r) => sum + r.totalPaid);
    final currency = NumberFormat.compactCurrency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 1,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF141E30),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MeepleGo Dev Console',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Admin Developer & Pengatur API (${store.storeName})',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: (store.weatherApiEnabled && store.mapApiEnabled)
                          ? Colors.greenAccent
                          : Colors.amberAccent,
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'API',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    IconButton(
                      tooltip: 'Keluar',
                      onPressed: () => ref.read(authProvider.notifier).logout(),
                      icon: const Icon(Icons.logout, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _AdminKpiCard(
                        label: 'Total User',
                        value: '${users.length}',
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _AdminKpiCard(
                        label: 'Pendapatan Toko',
                        value: currency.format(totalRevenue),
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _AdminKpiCard(
                        label: 'Log Events',
                        value: '${logs.length}',
                        color: Colors.deepOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SmoothEntrance(
                  index: 1,
                  child: Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(Icons.manage_accounts,
                          color: Colors.indigo),
                      title: const Text('Manajemen Pengguna'),
                      subtitle: const Text(
                          'Kelola akun pengguna, mitra toko, dan administrator'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminUsersScreen(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SmoothEntrance(
                  index: 2,
                  child: Card(
                    color: Colors.white,
                    child: ListTile(
                      leading:
                          const Icon(Icons.terminal, color: Colors.black87),
                      title: const Text('Log Console Aktivitas'),
                      subtitle: const Text(
                          'Pantau log API, autentikasi, dan aktivitas sistem'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminLogConsoleScreen(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SmoothEntrance(
                  index: 3,
                  child: Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(Icons.analytics, color: Colors.blue),
                      title: const Text('Analisis Toko MeepleGo'),
                      subtitle: const Text(
                          'Pendapatan toko, total transaksi, stok, & peminjaman'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminAnalyticsScreen(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(Icons.api, color: Colors.teal),
                    title: const Text('Pengatur API & Lokasi Toko'),
                    subtitle: const Text(
                        'Endpoint Map & Weather API, koordinat toko tunggal'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminMasterDataScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (idx) {
          setState(() => _navIndex = idx);
          if (idx == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
            );
          } else if (idx == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminLogConsoleScreen()),
            );
          } else if (idx == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen()),
            );
          } else if (idx == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminMasterDataScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.terminal), label: 'Console'),
          BottomNavigationBarItem(
              icon: Icon(Icons.analytics), label: 'Analitik'),
          BottomNavigationBarItem(icon: Icon(Icons.api), label: 'API'),
        ],
      ),
    );
  }
}

class _AdminKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AdminKpiCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
