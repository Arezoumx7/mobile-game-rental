import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/models/board_game_model.dart';
import '../../calculator/presentation/user_rental_calculator_screen.dart';

class UserBookingCalendarScreen extends StatefulWidget {
  final BoardGameModel game;

  const UserBookingCalendarScreen({super.key, required this.game});

  @override
  State<UserBookingCalendarScreen> createState() =>
      _UserBookingCalendarScreenState();
}

class _UserBookingCalendarScreenState extends State<UserBookingCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  bool _isBlocked(DateTime day) {
    return widget.game.blockedDates.any(
      (b) => b.year == day.year && b.month == day.month && b.day == day.day,
    );
  }

  int get _selectedDays {
    if (_rangeStart == null) return 0;
    if (_rangeEnd == null) return 1;
    final diff = _rangeEnd!.difference(_rangeStart!).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pilih Tanggal: ${widget.game.title}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime.now().subtract(const Duration(days: 1)),
              lastDay: DateTime.now().add(const Duration(days: 180)),
              focusedDay: _focusedDay,
              rangeStartDay: _rangeStart,
              rangeEndDay: _rangeEnd,
              rangeSelectionMode: RangeSelectionMode.toggledOn,
              enabledDayPredicate: (day) => !_isBlocked(day),
              onRangeSelected: (start, end, focusedDay) {
                setState(() {
                  _rangeStart = start;
                  _rangeEnd = end;
                  _focusedDay = focusedDay;
                });
              },
              calendarStyle: CalendarStyle(
                disabledTextStyle: TextStyle(
                  color: Colors.red.shade300,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _rangeStart == null
                  ? 'Pilih rentang tanggal sewa (tanggal terblokir otomatis nonaktif).'
                  : 'Durasi terpilih: $_selectedDays hari',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _selectedDays > 0
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UserRentalCalculatorScreen(
                              initialPricePerDay: widget.game.pricePerDay,
                              initialDeposit: widget.game.depositAmount,
                              initialDays: _selectedDays,
                            ),
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.calculate),
                label: const Text('Lanjut ke Kalkulator Estimasi Sewa'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
