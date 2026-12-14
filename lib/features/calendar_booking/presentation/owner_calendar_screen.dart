import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class OwnerCalendarScreen extends StatefulWidget {
  const OwnerCalendarScreen({super.key});

  @override
  State<OwnerCalendarScreen> createState() => _OwnerCalendarScreenState();
}

class _OwnerCalendarScreenState extends State<OwnerCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  final Set<DateTime> _blockedDates = {
    DateTime(2026, 12, 25),
    DateTime(2026, 12, 31),
  };

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kalender & Blokir Tanggal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime.now().subtract(const Duration(days: 30)),
              lastDay: DateTime.now().add(const Duration(days: 180)),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) =>
                  _blockedDates.contains(_normalize(day)),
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
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ketuk tanggal untuk memblokir / membuka jadwal libur atau maintenance.\n'
              'Total tanggal diblokir: ${_blockedDates.length}',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
