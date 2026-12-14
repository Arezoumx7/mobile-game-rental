import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/board_game_model.dart';
import '../../../core/widgets/board_game_cover.dart';
import '../../calendar_booking/presentation/user_booking_calendar_screen.dart';
import 'owner_inventory_screen.dart';

class UserCatalogScreen extends ConsumerStatefulWidget {
  final bool indoorOnly;

  const UserCatalogScreen({super.key, this.indoorOnly = false});

  @override
  ConsumerState<UserCatalogScreen> createState() => _UserCatalogScreenState();
}

class _UserCatalogScreenState extends ConsumerState<UserCatalogScreen> {
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  late bool _indoorOnly;
  bool _onlyInStock = false;

  @override
  void initState() {
    super.initState();
    _indoorOnly = widget.indoorOnly;
  }

  @override
  Widget build(BuildContext context) {
    final games = ref.watch(ownerInventoryProvider);
    final categories = ['Semua', 'Strategy', 'Party', 'Family', 'Co-op'];
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final filtered = games.where((g) {
      if (_indoorOnly && !g.isIndoorRecommended) return false;
      if (_onlyInStock && (!g.isAvailable || g.stock <= 0)) return false;
      if (_selectedCategory != 'Semua' && g.category != _selectedCategory) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!g.title.toLowerCase().contains(q) &&
            !g.category.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Cek Barang Toko')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari board game di toko...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Stok Ada'),
                  selected: _onlyInStock,
                  onSelected: (v) => setState(() => _onlyInStock = v),
                ),
                const SizedBox(width: 8),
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
            child: filtered.isEmpty
                ? const Center(child: Text('Barang tidak ditemukan.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final BoardGameModel game = filtered[index];
                      final available = game.isAvailable && game.stock > 0;
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              BoardGameCover(
                                imageUrl: game.imageUrl,
                                title: game.title,
                                category: game.category,
                                width: 68,
                                height: 84,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      game.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${game.category} • ${game.minPlayers}-${game.maxPlayers} Pemain',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${currency.format(game.pricePerDay)}/hari • Stok: ${game.stock}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: available
                                            ? const Color(0xFF3F51B5)
                                            : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton(
                                onPressed: available
                                    ? () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                UserBookingCalendarScreen(
                                              game: game,
                                            ),
                                          ),
                                        )
                                    : null,
                                child: Text(available ? 'Sewa' : 'Habis'),
                              ),
                            ],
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
