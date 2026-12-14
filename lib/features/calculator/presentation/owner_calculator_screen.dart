import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OwnerCalculatorScreen extends StatefulWidget {
  const OwnerCalculatorScreen({super.key});

  @override
  State<OwnerCalculatorScreen> createState() => _OwnerCalculatorScreenState();
}

class _OwnerCalculatorScreenState extends State<OwnerCalculatorScreen> {
  // Mode 1: ROI / BEP
  final _buyPriceCtrl = TextEditingController(text: '750000');
  final _maintenanceCtrl = TextEditingController(text: '50000');
  final _targetRentalsCtrl = TextEditingController(text: '20');

  // Mode 2: Denda
  final _lateDaysCtrl = TextEditingController(text: '2');
  final _lateFeeCtrl = TextEditingController(text: '15000');
  final _damageCtrl = TextEditingController(text: '25000');
  final _depositCtrl = TextEditingController(text: '50000');

  @override
  void dispose() {
    _buyPriceCtrl.dispose();
    _maintenanceCtrl.dispose();
    _targetRentalsCtrl.dispose();
    _lateDaysCtrl.dispose();
    _lateFeeCtrl.dispose();
    _damageCtrl.dispose();
    _depositCtrl.dispose();
    super.dispose();
  }

  double get _bepPerRental {
    final buy = double.tryParse(_buyPriceCtrl.text) ?? 0;
    final maint = double.tryParse(_maintenanceCtrl.text) ?? 0;
    final target = int.tryParse(_targetRentalsCtrl.text) ?? 1;
    if (target <= 0) return 0;
    return (buy + maint) / target;
  }

  double get _netPenalty {
    final days = int.tryParse(_lateDaysCtrl.text) ?? 0;
    final fee = double.tryParse(_lateFeeCtrl.text) ?? 0;
    final damage = double.tryParse(_damageCtrl.text) ?? 0;
    final deposit = double.tryParse(_depositCtrl.text) ?? 0;
    final total = (days * fee) + damage - deposit;
    return total < 0 ? 0 : total;
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kalkulator Bisnis & Denda'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'ROI & BEP'),
              Tab(text: 'Kalkulator Denda'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _buyPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Beli Board Game (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _maintenanceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Biaya Perawatan / Sleeve (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _targetRentalsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target Jumlah Sewa (Kali)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                Card(
                  color: Colors.indigo.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('Tarif Minimal BEP per Sewa'),
                        const SizedBox(height: 6),
                        Text(
                          currency.format(_bepPerRental),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _lateDaysCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Hari Terlambat',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _lateFeeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tarif Denda Harian (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _damageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Biaya Komponen Hilang/Rusak (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _depositCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Potongan Deposit (Rp)',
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
                        const Text('Total Denda Bersih'),
                        const SizedBox(height: 6),
                        Text(
                          currency.format(_netPenalty),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade700,
                              ),
                        ),
                      ],
                    ),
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
