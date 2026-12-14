import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/models/board_game_model.dart';
import '../../../core/models/rental_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../calculator/presentation/user_rental_calculator_screen.dart';

class UserBookingCalendarScreen extends ConsumerStatefulWidget {
  final BoardGameModel game;

  const UserBookingCalendarScreen({super.key, required this.game});

  @override
  ConsumerState<UserBookingCalendarScreen> createState() =>
      _UserBookingCalendarScreenState();
}

class _UserBookingCalendarScreenState
    extends ConsumerState<UserBookingCalendarScreen> {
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

  void _createBooking() {
    final user = ref.read(authProvider);
    if (user == null || _rangeStart == null) return;
    final start = _rangeStart!;
    final end = _rangeEnd ?? _rangeStart!;
    final rentalPrice = widget.game.pricePerDay * _selectedDays;
    final total = rentalPrice + widget.game.depositAmount;

    ref.read(rentalsProvider.notifier).addRental(
          RentalModel(
            id: 'rent-${DateTime.now().millisecondsSinceEpoch}',
            userId: user.id,
            ownerId: widget.game.ownerId,
            boardGameId: widget.game.id,
            startDate: start,
            endDate: end,
            rentalPriceTotal: rentalPrice,
            depositAmount: widget.game.depositAmount,
            shippingFee: 0,
            totalPaid: total,
            status: RentalStatus.active,
            notes: 'Booking via MeepleGo App',
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Peminjaman ${widget.game.title} ($_selectedDays hari) berhasil dibuat!',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: Text('Pinjam: ${widget.game.title}')),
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
                  ? 'Pilih rentang tanggal pinjam (tanggal terblokir otomatis nonaktif).'
                  : 'Durasi: $_selectedDays hari • Estimasi Sewa: ${currency.format(widget.game.pricePerDay * _selectedDays)}',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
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
                    label: const Text('Hitung Ongkir'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _selectedDays > 0 ? _createBooking : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Pinjam Sekarang'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
