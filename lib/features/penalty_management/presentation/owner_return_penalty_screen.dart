import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/rental_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../board_games/presentation/owner_inventory_screen.dart';

class OwnerReturnPenaltyScreen extends ConsumerWidget {
  const OwnerReturnPenaltyScreen({super.key});

  int _overdueDays(RentalModel r) {
    if (r.status == RentalStatus.returned || r.status == RentalStatus.cancelled) {
      return 0;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(r.endDate.year, r.endDate.month, r.endDate.day);
    final diff = today.difference(due).inDays;
    return diff > 0 ? diff : 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rentals = ref.watch(rentalsProvider);
    final users = ref.watch(usersProvider);
    final games = ref.watch(ownerInventoryProvider);
    final store = ref.watch(storeConfigProvider);
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFmt = DateFormat('dd MMM yyyy');

    final overdueList = rentals
        .where((r) => _overdueDays(r) > 0 || r.status == RentalStatus.overdue)
        .toList();
    final activeCount =
        rentals.where((r) => r.status == RentalStatus.active).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Peminjaman User')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryBox(
                  label: 'Total Peminjaman',
                  value: '${rentals.length}',
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryBox(
                  label: 'Sedang Aktif',
                  value: '$activeCount',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryBox(
                  label: 'Terlambat (Denda)',
                  value: '${overdueList.length}',
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Daftar Peminjaman Masuk',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (rentals.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Belum ada peminjaman user.'),
              ),
            )
          else
            ...rentals.map((r) {
              final game = games.where((g) => g.id == r.boardGameId).firstOrNull;
              final borrower = users.where((u) => u.id == r.userId).firstOrNull;
              final lateDays = _overdueDays(r);
              final isLate = lateDays > 0 || r.status == RentalStatus.overdue;
              final effectiveLateDays = lateDays > 0 ? lateDays : (isLate ? 1 : 0);
              final autoPenalty = effectiveLateDays * store.lateFeePerDay;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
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
                              game?.title ?? r.boardGameId,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(
                              isLate && r.status != RentalStatus.returned
                                  ? 'TERLAMBAT'
                                  : r.status.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isLate
                                    ? Colors.red.shade800
                                    : (r.status == RentalStatus.returned
                                        ? Colors.green.shade800
                                        : Colors.indigo.shade800),
                              ),
                            ),
                            backgroundColor: isLate
                                ? Colors.red.shade50
                                : (r.status == RentalStatus.returned
                                    ? Colors.green.shade50
                                    : Colors.indigo.shade50),
                          ),
                        ],
                      ),
                      Text(
                        'Peminjam: ${borrower?.name ?? r.userId} (${borrower?.phone ?? "-"})',
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jadwal: ${dateFmt.format(r.startDate)} - ${dateFmt.format(r.endDate)} (${r.durationDays} hari)',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total Bayar: ${currency.format(r.totalPaid)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (isLate && r.status != RentalStatus.returned) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            'Melewati batas waktu $effectiveLateDays hari • Denda otomatis: ${currency.format(autoPenalty)} (${currency.format(store.lateFeePerDay)}/hari)',
                            style: TextStyle(
                              color: Colors.red.shade800,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                      if (r.status != RentalStatus.returned) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (!isLate)
                              TextButton(
                                onPressed: () => ref
                                    .read(rentalsProvider.notifier)
                                    .updateStatus(r.id, RentalStatus.overdue),
                                child: const Text('Tandai Terlambat'),
                              ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              onPressed: () => _showReturnDialog(
                                context,
                                ref,
                                r,
                                autoPenalty,
                                currency,
                              ),
                              icon: const Icon(Icons.assignment_turned_in,
                                  size: 18),
                              label: const Text('Proses Kembali'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  void _showReturnDialog(
    BuildContext context,
    WidgetRef ref,
    RentalModel rental,
    double autoPenalty,
    NumberFormat currency,
  ) {
    final damageCtrl = TextEditingController(text: '0');
    bool componentsComplete = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final damage = double.tryParse(damageCtrl.text) ?? 0;
          final total = autoPenalty + damage;
          return AlertDialog(
            title: const Text('Proses Pengembalian'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Komponen & dadu lengkap'),
                  value: componentsComplete,
                  onChanged: (v) =>
                      setDialogState(() => componentsComplete = v ?? true),
                ),
                Text('Denda keterlambatan: ${currency.format(autoPenalty)}'),
                const SizedBox(height: 8),
                TextField(
                  controller: damageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Denda Kerusakan Tambahan (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
                const SizedBox(height: 10),
                Text(
                  'Total Denda: ${currency.format(total)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  ref.read(rentalsProvider.notifier).updateStatus(
                        rental.id,
                        RentalStatus.returned,
                        returnedDate: DateTime.now(),
                      );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Peminjaman diselesaikan. Total denda: ${currency.format(total)}',
                      ),
                    ),
                  );
                },
                child: const Text('Selesaikan'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
