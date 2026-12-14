import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/models/rental_model.dart';
import '../../../core/services/app_state_provider.dart';

class OwnerCalendarScreen extends ConsumerStatefulWidget {
  const OwnerCalendarScreen({super.key});

  @override
  ConsumerState<OwnerCalendarScreen> createState() =>
      _OwnerCalendarScreenState();
}

class _OwnerCalendarScreenState extends ConsumerState<OwnerCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  final Set<DateTime> _blockedDates = {
    DateTime(2026, 12, 25),
    DateTime(2026, 12, 31),
  };

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _hasActiveRental(DateTime day, List<RentalModel> rentals) {
    final norm = _normalize(day);
    return rentals.any((r) {
      if (r.status == RentalStatus.returned || r.status == RentalStatus.cancelled) {
        return false;
      }
      final start = _normalize(r.startDate);
      final end = _normalize(r.endDate);
      return !norm.isBefore(start) && !norm.isAfter(end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rentals = ref.watch(rentalsProvider);
    final sortedBlocked = _blockedDates.toList()..sort();
    final dateFmt = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Toko & Jadwal Sewa'),
        actions: [
          IconButton(
            tooltip: 'Blokir Hari Ini',
            onPressed: () {
              setState(() => _blockedDates.add(_normalize(DateTime.now())));
            },
            icon: const Icon(Icons.event_busy),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _LegendBadge(color: Colors.red, label: 'Libur / Diblokir (${_blockedDates.length})'),
              const SizedBox(width: 12),
              const _LegendBadge(color: Colors.indigo, label: 'Ada Peminjaman Aktif'),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TableCalendar(
                firstDay: DateTime.now().subtract(const Duration(days: 30)),
                lastDay: DateTime.now().add(const Duration(days: 180)),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) =>
                    _blockedDates.contains(_normalize(day)),
                eventLoader: (day) =>
                    _hasActiveRental(day, rentals) ? ['rental'] : [],
                onDaySelected: (selectedDay, focusedDay) {
                  final norm = _normalize(selectedDay);
                  setState(() {
                    _focusedDay = focusedDay;
                    if (_blockedDates.contains(norm)) {
                      _blockedDates.remove(norm);
                    } else {
                      _blockedDates.add(norm);
                    }
                  });
                },
                calendarStyle: const CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: Colors.indigo,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tanggal Diblokir (${sortedBlocked.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (sortedBlocked.isNotEmpty)
                TextButton(
                  onPressed: () => setState(() => _blockedDates.clear()),
                  child: const Text('Buka Semua'),
                ),
            ],
          ),
          if (sortedBlocked.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Belum ada tanggal libur/maintenance yang diblokir.'),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: sortedBlocked
                  .map(
                    (d) => Chip(
                      label: Text(dateFmt.format(d)),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => setState(() => _blockedDates.remove(d)),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _LegendBadge extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendBadge({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
