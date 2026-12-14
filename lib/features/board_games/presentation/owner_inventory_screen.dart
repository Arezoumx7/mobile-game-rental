import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/board_game_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/services/mock_data_service.dart';
import '../../../core/widgets/board_game_cover.dart';

class OwnerInventoryNotifier extends Notifier<List<BoardGameModel>> {
  @override
  List<BoardGameModel> build() {
    return List<BoardGameModel>.from(ref.read(mockBoardGamesProvider));
  }

  void addGame(BoardGameModel game) {
    state = [game, ...state];
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.action,
          'PRODUK_CRUD',
          'Owner menambah produk: ${game.title} (Stok: ${game.stock})',
        );
  }

  void updateGame(BoardGameModel updated) {
    state = [
      for (final g in state)
        if (g.id == updated.id) updated else g,
    ];
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.action,
          'PRODUK_CRUD',
          'Owner memperbarui produk: ${updated.title}',
        );
  }

  void toggleAvailability(String id) {
    state = [
      for (final g in state)
        if (g.id == id) g.copyWith(isAvailable: !g.isAvailable) else g,
    ];
  }

  void deleteGame(String id) {
    final target = state.where((g) => g.id == id).firstOrNull;
    state = state.where((g) => g.id != id).toList();
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.warn,
          'PRODUK_CRUD',
          'Owner menghapus produk: ${target?.title ?? id}',
        );
  }
}

final ownerInventoryProvider =
    NotifierProvider<OwnerInventoryNotifier, List<BoardGameModel>>(
  OwnerInventoryNotifier.new,
);

class OwnerInventoryScreen extends ConsumerWidget {
  const OwnerInventoryScreen({super.key});

  static const _genres = [
    'Strategy',
    'Party',
    'Family',
    'Co-op',
    'Card Game',
    'Deduction',
  ];

  static const _presetImages = {
    'Catan':
        'https://cf.geekdo-images.com/W3Bsga_uLP9kO91gZ7H8yw__itemrep/img/IzYEUm_gWFuRFOL8gDUPO4g1Y2Y=/fit-in/246x300/filters:strip_icc()/pic2419375.jpg',
    'Azul':
        'https://cf.geekdo-images.com/aPSHJO0d0XOpQR5X-wJonw__itemrep/img/6397331.jpg',
    'Ticket to Ride':
        'https://cf.geekdo-images.com/ZWJg0dCdrWHxVnc0eFXK8w__itemrep/img/iiTIuTkcC3b9T5e4s6N7rX8=/fit-in/246x300/filters:strip_icc()/pic38668.jpg',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(ownerInventoryProvider);
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Produk Toko (CRUD)')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: games.isEmpty
          ? const Center(child: Text('Belum ada board game di toko.'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: games.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final game = games[index];
                final inStock = game.isAvailable && game.stock > 0;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BoardGameCover(
                          imageUrl: game.imageUrl,
                          title: game.title,
                          category: game.category,
                          width: 72,
                          height: 92,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      game.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: inStock
                                          ? Colors.green.shade50
                                          : Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      inStock
                                          ? 'Stok: ${game.stock}'
                                          : 'Habis (${game.stock})',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: inStock
                                            ? Colors.green.shade700
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Genre: ${game.category} • Pemain: ${game.minPlayers}-${game.maxPlayers} orang',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${currency.format(game.pricePerDay)}/hari • Deposit ${currency.format(game.depositAmount)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF3F51B5),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Transform.scale(
                                    scale: 0.85,
                                    child: Switch(
                                      value: game.isAvailable,
                                      onChanged: (_) => ref
                                          .read(ownerInventoryProvider.notifier)
                                          .toggleAvailability(game.id),
                                    ),
                                  ),
                                  Text(
                                    game.isAvailable ? 'Aktif' : 'Nonaktif',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Edit Produk',
                                    icon: const Icon(Icons.edit,
                                        color: Colors.indigo),
                                    onPressed: () => _showProductDialog(
                                      context,
                                      ref,
                                      existing: game,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus Produk',
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => ref
                                        .read(ownerInventoryProvider.notifier)
                                        .deleteGame(game.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showProductDialog(
    BuildContext context,
    WidgetRef ref, {
    BoardGameModel? existing,
  }) {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final minPlayersCtrl =
        TextEditingController(text: '${existing?.minPlayers ?? 1}');
    final maxPlayersCtrl =
        TextEditingController(text: '${existing?.maxPlayers ?? 4}');
    final priceCtrl = TextEditingController(
      text: (existing?.pricePerDay ?? 30000).toStringAsFixed(0),
    );
    final depositCtrl = TextEditingController(
      text: (existing?.depositAmount ?? 100000).toStringAsFixed(0),
    );
    final stockCtrl = TextEditingController(text: '${existing?.stock ?? 3}');
    final imageCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    final descCtrl = TextEditingController(
      text: existing?.description ?? 'Board game seru untuk dimainkan bersama.',
    );
    String genre = _genres.contains(existing?.category)
        ? existing!.category
        : _genres.first;
    bool isAvailable = existing?.isAvailable ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Produk'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: genre,
                  decoration: const InputDecoration(labelText: 'Genre'),
                  items: _genres
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => genre = v);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: minPlayersCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Min Pemain'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: maxPlayersCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Max Pemain'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Harga / Hari'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Stok Unit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: depositCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Nominal Deposit (Rp)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: imageCtrl,
                  decoration: const InputDecoration(
                    labelText: 'URL Gambar Produk',
                    hintText: 'https://...',
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: _presetImages.entries
                      .map(
                        (e) => ActionChip(
                          label: Text(e.key, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            imageCtrl.text = e.value;
                            setDialogState(() {});
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tersedia untuk disewa'),
                  value: isAvailable,
                  onChanged: (v) => setDialogState(() => isAvailable = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                final minP = int.tryParse(minPlayersCtrl.text) ?? 1;
                final maxP = int.tryParse(maxPlayersCtrl.text) ?? 4;
                final stock = int.tryParse(stockCtrl.text) ?? 1;
                final price = double.tryParse(priceCtrl.text) ?? 30000;
                final deposit = double.tryParse(depositCtrl.text) ?? 100000;

                if (isEdit) {
                  ref.read(ownerInventoryProvider.notifier).updateGame(
                        existing.copyWith(
                          title: titleCtrl.text.trim(),
                          category: genre,
                          minPlayers: minP,
                          maxPlayers: maxP < minP ? minP : maxP,
                          pricePerDay: price,
                          depositAmount: deposit,
                          stock: stock,
                          isAvailable: isAvailable && stock > 0,
                          imageUrl: imageCtrl.text.trim().isEmpty
                              ? null
                              : imageCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                        ),
                      );
                } else {
                  ref.read(ownerInventoryProvider.notifier).addGame(
                        BoardGameModel(
                          id: 'game-${DateTime.now().millisecondsSinceEpoch}',
                          ownerId: 'owner-1',
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          category: genre,
                          minPlayers: minP,
                          maxPlayers: maxP < minP ? minP : maxP,
                          durationMinutes: 60,
                          pricePerDay: price,
                          depositAmount: deposit,
                          purchasePrice: 500000,
                          stock: stock,
                          isAvailable: isAvailable && stock > 0,
                          imageUrl: imageCtrl.text.trim().isEmpty
                              ? null
                              : imageCtrl.text.trim(),
                        ),
                      );
                }
                Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
