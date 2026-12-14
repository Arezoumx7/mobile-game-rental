import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/board_game_model.dart';
import '../../../core/services/mock_data_service.dart';
import '../../auth/presentation/auth_provider.dart';

class OwnerInventoryNotifier extends Notifier<List<BoardGameModel>> {
  @override
  List<BoardGameModel> build() {
    return List<BoardGameModel>.from(ref.read(mockBoardGamesProvider));
  }

  void addGame(BoardGameModel game) {
    state = [...state, game];
  }

  void toggleAvailability(String id) {
    state = [
      for (final g in state)
        if (g.id == id) g.copyWith(isAvailable: !g.isAvailable) else g,
    ];
  }

  void deleteGame(String id) {
    state = state.where((g) => g.id != id).toList();
  }
}

final ownerInventoryProvider =
    NotifierProvider<OwnerInventoryNotifier, List<BoardGameModel>>(
  OwnerInventoryNotifier.new,
);

class OwnerInventoryScreen extends ConsumerWidget {
  const OwnerInventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(authProvider);
    final allGames = ref.watch(ownerInventoryProvider);
    final myGames =
        allGames.where((g) => g.ownerId == owner?.id).toList();
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Barang & Harga')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, ref, owner?.id ?? 'owner-1'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Game'),
      ),
      body: myGames.isEmpty
          ? const Center(child: Text('Belum ada board game di toko Anda.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: myGames.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final game = myGames[index];
                return Card(
                  child: ListTile(
                    title: Text(game.title),
                    subtitle: Text(
                      '${game.category} • ${currency.format(game.pricePerDay)}/hari\n'
                      'Deposit: ${currency.format(game.depositAmount)}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: game.isAvailable,
                          onChanged: (_) => ref
                              .read(ownerInventoryProvider.notifier)
                              .toggleAvailability(game.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => ref
                              .read(ownerInventoryProvider.notifier)
                              .deleteGame(game.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref, String ownerId) {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '30000');
    final depositCtrl = TextEditingController(text: '100000');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Board Game'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Nama Board Game'),
            ),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga Sewa / Hari'),
            ),
            TextField(
              controller: depositCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nominal Deposit'),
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
              if (titleCtrl.text.trim().isEmpty) return;
              ref.read(ownerInventoryProvider.notifier).addGame(
                    BoardGameModel(
                      id: 'game-${DateTime.now().millisecondsSinceEpoch}',
                      ownerId: ownerId,
                      title: titleCtrl.text.trim(),
                      description: 'Board game baru',
                      category: 'Strategy',
                      minPlayers: 2,
                      maxPlayers: 4,
                      durationMinutes: 60,
                      pricePerDay: double.tryParse(priceCtrl.text) ?? 30000,
                      depositAmount:
                          double.tryParse(depositCtrl.text) ?? 100000,
                      purchasePrice: 500000,
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
