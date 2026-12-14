import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/board_game_model.dart';
import '../../../core/services/mock_data_service.dart';
import '../../calendar_booking/presentation/user_booking_calendar_screen.dart';

class UserCatalogScreen extends ConsumerStatefulWidget {
  final bool indoorOnly;

  const UserCatalogScreen({super.key, this.indoorOnly = false});

  @override
  ConsumerState<UserCatalogScreen> createState() => _UserCatalogScreenState();
}

class _UserCatalogScreenState extends ConsumerState<UserCatalogScreen> {
  String _selectedCategory = 'Semua';
  late bool _indoorOnly;

  @override
  void initState() {
    super.initState();
    _indoorOnly = widget.indoorOnly;
  }

  @override
  Widget build(BuildContext context) {
    final games = ref.watch(mockBoardGamesProvider);
    final categories = ['Semua', 'Strategy', 'Party', 'Family'];
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final filtered = games.where((g) {
      if (_indoorOnly && !g.isIndoorRecommended) return false;
      if (_selectedCategory != 'Semua' && g.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Board Game')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Indoor'),
                  selected: _indoorOnly,
                  onSelected: (v) => setState(() => _indoorOnly = v),
                ),
                const SizedBox(width: 8),
                ...categories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final BoardGameModel game = filtered[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.extension),
                    ),
                    title: Text(game.title),
                    subtitle: Text(
                      '${game.category} • ${game.minPlayers}-${game.maxPlayers} Pemain • ${game.durationMinutes} mnt\n'
                      '${currency.format(game.pricePerDay)}/hari • Deposit ${currency.format(game.depositAmount)}',
                    ),
                    isThreeLine: true,
                    trailing: FilledButton(
                      onPressed: game.isAvailable
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      UserBookingCalendarScreen(game: game),
                                ),
                              );
                            }
                          : null,
                      child: Text(game.isAvailable ? 'Sewa' : 'Penuh'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
