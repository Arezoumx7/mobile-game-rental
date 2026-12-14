import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OwnerReturnPenaltyScreen extends StatefulWidget {
  const OwnerReturnPenaltyScreen({super.key});

  @override
  State<OwnerReturnPenaltyScreen> createState() =>
      _OwnerReturnPenaltyScreenState();
}

class _OwnerReturnPenaltyScreenState extends State<OwnerReturnPenaltyScreen> {
  bool _diceOk = true;
  bool _cardsOk = true;
  bool _boardOk = true;
  bool _tokensOk = true;

  final TextEditingController _lateDaysCtrl = TextEditingController(text: '2');
  final TextEditingController _lateFeeCtrl =
      TextEditingController(text: '15000');
  final TextEditingController _damageFeeCtrl =
      TextEditingController(text: '0');

  @override
  void dispose() {
    _lateDaysCtrl.dispose();
    _lateFeeCtrl.dispose();
    _damageFeeCtrl.dispose();
    super.dispose();
  }

  double get _totalPenalty {
    final days = int.tryParse(_lateDaysCtrl.text) ?? 0;
    final feePerDay = double.tryParse(_lateFeeCtrl.text) ?? 0;
    final damage = double.tryParse(_damageFeeCtrl.text) ?? 0;
    return (days * feePerDay) + damage;
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Pengembalian & Manajemen Denda')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Checklist Kelengkapan Komponen',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          CheckboxListTile(
            title: const Text('Dadu Lengkap'),
            value: _diceOk,
            onChanged: (v) => setState(() => _diceOk = v ?? true),
          ),
          CheckboxListTile(
            title: const Text('Kartu Lengkap & Tidak Rusak'),
            value: _cardsOk,
            onChanged: (v) => setState(() => _cardsOk = v ?? true),
          ),
          CheckboxListTile(
            title: const Text('Papan Permainan Baik'),
            value: _boardOk,
            onChanged: (v) => setState(() => _boardOk = v ?? true),
          ),
          CheckboxListTile(
            title: const Text('Token / Bidak Lengkap'),
            value: _tokensOk,
            onChanged: (v) => setState(() => _tokensOk = v ?? true),
          ),
          const Divider(height: 24),
          TextField(
            controller: _lateDaysCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Keterlambatan (Hari)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _lateFeeCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Tarif Denda / Hari (Rp)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _damageFeeCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Biaya Kerusakan / Komponen Hilang (Rp)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Total Tagihan Denda'),
                  const SizedBox(height: 6),
                  Text(
                    currency.format(_totalPenalty),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Tagihan denda ${currency.format(_totalPenalty)} diterbitkan ke User.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.send),
            label: const Text('Terbitkan Tagihan Denda'),
          ),
        ],
      ),
    );
  }
}
