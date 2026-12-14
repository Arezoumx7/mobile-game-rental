import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OwnerCalculatorScreen extends StatefulWidget {
  const OwnerCalculatorScreen({super.key});

  @override
  State<OwnerCalculatorScreen> createState() => _OwnerCalculatorScreenState();
}

class _OwnerCalculatorScreenState extends State<OwnerCalculatorScreen> {
  final _buyPriceCtrl = TextEditingController(text: '750000');
  final _maintenanceCtrl = TextEditingController(text: '50000');
  final _targetRentalsCtrl = TextEditingController(text: '20');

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

  double get _totalModal {
    final buy = double.tryParse(_buyPriceCtrl.text) ?? 0;
    final maint = double.tryParse(_maintenanceCtrl.text) ?? 0;
    return buy + maint;
  }

  double get _bepPerRental {
    final target = int.tryParse(_targetRentalsCtrl.text) ?? 1;
    if (target <= 0) return 0;
    return _totalModal / target;
  }

  double get _recommendedPrice => _bepPerRental * 1.25;

  double get _grossPenalty {
    final days = int.tryParse(_lateDaysCtrl.text) ?? 0;
    final fee = double.tryParse(_lateFeeCtrl.text) ?? 0;
    final damage = double.tryParse(_damageCtrl.text) ?? 0;
    return (days * fee) + damage;
  }

  double get _netPenalty {
    final deposit = double.tryParse(_depositCtrl.text) ?? 0;
    final total = _grossPenalty - deposit;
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
        backgroundColor: const Color(0xFFF4F6FA),
        appBar: AppBar(
          title: const Text('Kalkulator Bisnis Owner'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.trending_up), text: 'ROI & BEP'),
              Tab(icon: Icon(Icons.gavel), text: 'Simulasi Denda'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF141E30), Color(0xFF283E51)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tarif Minimal BEP per Sewa',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currency.format(_bepPerRental),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Modal: ${currency.format(_totalModal)}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Saran +25%: ${currency.format(_recommendedPrice)}',
                              style: const TextStyle(
                                color: Colors.amberAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _buyPriceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga Beli Board Game',
                            prefixText: 'Rp ',
                            prefixIcon: Icon(Icons.shopping_bag_outlined),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _maintenanceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Biaya Perawatan / Sleeve',
                            prefixText: 'Rp ',
                            prefixIcon: Icon(Icons.build_outlined),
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
                            prefixIcon: Icon(Icons.repeat),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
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
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade800, Colors.deepOrange.shade600],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Denda Bersih Ditagihkan',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currency.format(_netPenalty),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Denda Kotor: ${currency.format(_grossPenalty)} • Potong Deposit: ${currency.format(double.tryParse(_depositCtrl.text) ?? 0)}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _lateDaysCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Hari Terlambat',
                            prefixIcon: Icon(Icons.schedule),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _lateFeeCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Tarif Denda Harian',
                            prefixText: 'Rp ',
                            prefixIcon: Icon(Icons.money_off),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _damageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Biaya Komponen Hilang/Rusak',
                            prefixText: 'Rp ',
                            prefixIcon: Icon(Icons.broken_image_outlined),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _depositCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Potongan Deposit',
                            prefixText: 'Rp ',
                            prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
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
