import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/rental_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../calculator/presentation/owner_calculator_screen.dart';
import '../../calendar_booking/presentation/owner_calendar_screen.dart';
import '../../map_location/presentation/owner_store_location_screen.dart';
import '../../penalty_management/presentation/owner_return_penalty_screen.dart';
import 'owner_inventory_screen.dart';

class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeConfigProvider);
    final rentals = ref.watch(rentalsProvider);
    final games = ref.watch(ownerInventoryProvider);
    final totalRevenue = rentals.fold<double>(0, (sum, r) => sum + r.totalPaid);
    final activeCount =
        rentals.where((r) => r.status == RentalStatus.active).length;
    final overdueCount =
        rentals.where((r) => r.status == RentalStatus.overdue).length;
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
                      'Owner Dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      store.storeName,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      store.isStoreOpen ? 'Toko Buka' : 'Tutup',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Switch(
                      value: store.isStoreOpen,
                      activeColor: Colors.greenAccent,
                      onChanged: (v) => ref
                          .read(storeConfigProvider.notifier)
                          .toggleStoreOpen(v),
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
                      child: _OwnerKpiCard(
                        title: 'Pendapatan',
                        value: currency.format(totalRevenue),
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _OwnerKpiCard(
                        title: 'Aktif Disewa',
                        value: '$activeCount Unit',
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _OwnerKpiCard(
                        title: 'Terlambat',
                        value: '$overdueCount',
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading:
                        const Icon(Icons.inventory_2, color: Colors.indigo),
                    title: const Text('Kelola Produk Toko (CRUD)'),
                    subtitle: Text(
                        '${games.length} produk terdaftar • Nama, genre, pemain, harga, stok, gambar'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OwnerInventoryScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading:
                        const Icon(Icons.calendar_month, color: Colors.red),
                    title: const Text('Kalender Ketersediaan & Reservasi'),
                    subtitle: const Text('Jadwal sewa aktif & blokir tanggal libur'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OwnerCalendarScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading:
                        const Icon(Icons.calculate, color: Colors.deepOrange),
                    title: const Text('Kalkulator Bisnis & Denda'),
                    subtitle:
                        const Text('Hitung ROI/BEP & simulasi denda keterlambatan'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OwnerCalculatorScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(Icons.assignment_late,
                        color: Colors.teal),
                    title: const Text('Dashboard Peminjaman User'),
                    subtitle: const Text(
                        'Pantau peminjaman & denda otomatis jika melewati waktu'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OwnerReturnPenaltyScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading:
                        const Icon(Icons.location_on, color: Colors.green),
                    title: const Text('Pengaturan Lokasi Toko (Map Pin)'),
                    subtitle: Text(store.address),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OwnerStoreLocationScreen(),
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
              MaterialPageRoute(builder: (_) => const OwnerInventoryScreen()),
            );
          } else if (idx == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OwnerCalendarScreen()),
            );
          } else if (idx == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OwnerCalculatorScreen()),
            );
          } else if (idx == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const OwnerReturnPenaltyScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.inventory), label: 'Produk'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Kalender'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calculate), label: 'Kalkulator'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment), label: 'Peminjaman'),
        ],
      ),
    );
  }
}

class _OwnerKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _OwnerKpiCard({
    required this.title,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
