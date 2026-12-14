import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UserRentalCalculatorScreen extends StatefulWidget {
  final double initialPricePerDay;
  final double initialDeposit;
  final int initialDays;

  const UserRentalCalculatorScreen({
    super.key,
    this.initialPricePerDay = 35000,
    this.initialDeposit = 100000,
    this.initialDays = 3,
  });

  @override
  State<UserRentalCalculatorScreen> createState() =>
      _UserRentalCalculatorScreenState();
}

class _UserRentalCalculatorScreenState
    extends State<UserRentalCalculatorScreen> {
  late final TextEditingController _priceCtrl;
  late final TextEditingController _daysCtrl;
  late final TextEditingController _depositCtrl;
  final TextEditingController _shippingCtrl =
      TextEditingController(text: '10000');
  final TextEditingController _promoCtrl = TextEditingController(text: '0');
  bool _isDelivery = true;

  @override
  void initState() {
    super.initState();
    _priceCtrl =
        TextEditingController(text: widget.initialPricePerDay.toStringAsFixed(0));
    _daysCtrl = TextEditingController(text: widget.initialDays.toString());
    _depositCtrl =
        TextEditingController(text: widget.initialDeposit.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _daysCtrl.dispose();
    _depositCtrl.dispose();
    _shippingCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  double get _total {
    final price = double.tryParse(_priceCtrl.text) ?? 0;
    final days = int.tryParse(_daysCtrl.text) ?? 0;
    final deposit = double.tryParse(_depositCtrl.text) ?? 0;
    final shipping = _isDelivery ? (double.tryParse(_shippingCtrl.text) ?? 0) : 0;
    final promo = double.tryParse(_promoCtrl.text) ?? 0;
    final result = (price * days) + deposit + shipping - promo;
    return result < 0 ? 0 : result;
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator Estimasi Sewa')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Harga Sewa / Hari (Rp)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _daysCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Jumlah Hari',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _depositCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Deposit Jaminan (Rp)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Gunakan Kurir Delivery'),
            subtitle: const Text('Matikan untuk Self-Pickup (Rp 0)'),
            value: _isDelivery,
            onChanged: (v) => setState(() => _isDelivery = v),
          ),
          if (_isDelivery) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _shippingCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Ongkir Kurir Lokal (Rp)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _promoCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Potongan Promo (Rp)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Total Estimasi Pembayaran'),
                  const SizedBox(height: 6),
                  Text(
                    currency.format(_total),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
