import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/rental_model.dart';
import '../../../core/services/mock_data_service.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../calculator/presentation/owner_calculator_screen.dart';
import '../../calendar_booking/presentation/owner_calendar_screen.dart';
import '../../map_location/presentation/owner_store_location_screen.dart';
import '../../penalty_management/presentation/owner_return_penalty_screen.dart';
import '../../rental_management/presentation/rental_provider.dart';
import 'owner_inventory_screen.dart';

class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  bool _isStoreOpen = true;
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(authProvider);
    final rentals = ref
        .watch(rentalProvider)
        .where((r) => r.ownerId == (owner?.id ?? 'owner-1'))
        .toList();
    final users = ref.watch(mockUsersProvider);
    final games = ref.watch(mockBoardGamesProvider);
    final lateFeePerDay = ref.watch(lateFeePerDayProvider);
    final rentalNotifier = ref.read(rentalProvider.notifier);

    final dateFmt = DateFormat('dd/MM/yy');
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final activeCount =
        rentals.where((r) => r.status == RentalStatus.active).length;
    final overdueCount = rentals
        .where((r) =>
            r.status == RentalStatus.overdue ||
            rentalNotifier.calculateLateDays(r) > 0)
        .length;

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
                      owner?.storeName ?? 'Toko Board Game',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Text('Toko Buka',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                    Switch(
                      value: _isStoreOpen,
                      activeColor: Colors.greenAccent,
                      onChanged: (v) => setState(() => _isStoreOpen = v),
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
                    const Expanded(
                      child: _OwnerKpiCard(
                        title: 'Pendapatan',
                        value: 'Rp 8.42M',
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _OwnerKpiCard(
                        title: 'Aktif Disewa',
                        value: '$activeCount Game',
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
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tabel Peminjaman & Persetujuan',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    TextButton.icon(
                      onPressed: () => _showLateFeeDialog(context, lateFeePerDay),
                      icon: const Icon(Icons.edit, size: 16),
                      label: Text(
                        'Denda: ${currency.format(lateFeePerDay)}/hr',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 16,
                      columns: const [
                        DataColumn(label: Text('Penyewa')),
                        DataColumn(label: Text('Board Game')),
                        DataColumn(label: Text('Tanggal Sewa')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Denda')),
                        DataColumn(label: Text('Persetujuan / Aksi')),
                      ],
                      rows: rentals.map((r) {
                        final borrower = users.firstWhere(
                          (u) => u.id == r.userId,
                          orElse: () => users.first,
                        );
                        final game = games.firstWhere(
                          (g) => g.id == r.boardGameId,
                          orElse: () => games.first,
                        );
                        final lateDays = rentalNotifier.calculateLateDays(r);
                        final penalty = rentalNotifier.calculateLatePenalty(r);

                        return DataRow(
                          cells: [
                            DataCell(Text(borrower.name)),
                            DataCell(Text(game.title)),
                            DataCell(
                              Text(
                                '${dateFmt.format(r.startDate)} - ${dateFmt.format(r.endDate)}',
                              ),
                            ),
                            DataCell(
                              Chip(
                                label: Text(
                                  r.status.name.toUpperCase(),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                penalty > 0
                                    ? '${currency.format(penalty)} ($lateDays hr)'
                                    : '-',
                                style: TextStyle(
                                  color:
                                      penalty > 0 ? Colors.red : Colors.black54,
                                  fontWeight: penalty > 0
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (r.status == RentalStatus.pending) ...[
                                    FilledButton(
                                      onPressed: () =>
                                          rentalNotifier.approveRental(r.id),
                                      child: const Text('Setujui'),
                                    ),
                                    const SizedBox(width: 6),
                                    OutlinedButton(
                                      onPressed: () =>
                                          rentalNotifier.rejectRental(r.id),
                                      child: const Text('Tolak'),
                                    ),
                                  ] else if (r.status == RentalStatus.active ||
                                      r.status == RentalStatus.overdue) ...[
                                    FilledButton.tonal(
                                      onPressed: () =>
                                          rentalNotifier.markReturned(r.id),
                                      child: const Text('Tandai Kembali'),
                                    ),
                                  ] else
                                    const Text('-'),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading:
                        const Icon(Icons.calendar_month, color: Colors.red),
                    title: const Text('Kalender Ketersediaan & Reservasi'),
                    subtitle: const Text('Blokir tanggal libur atau maintenance'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerCalendarScreen()),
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
                        const Text('Hitung ROI/BEP & denda keterlambatan'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerCalculatorScreen()),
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
                    subtitle: const Text('Atur titik koordinat pickup toko'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerStoreLocationScreen()),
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
              icon: Icon(Icons.inventory), label: 'Inventaris'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Kalender'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calculate), label: 'Kalkulator'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_return), label: 'Denda'),
        ],
      ),
    );
  }

  void _showLateFeeDialog(BuildContext context, double currentFee) {
    final ctrl = TextEditingController(text: currentFee.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur Tarif Denda / Hari'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tarif Denda per Hari (Rp)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text);
              if (val != null) {
                ref.read(lateFeePerDayProvider.notifier).setLateFee(val);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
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
