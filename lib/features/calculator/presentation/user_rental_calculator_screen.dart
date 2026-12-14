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
  final TextEditingController _promoCtrl =
      TextEditingController(text: '10000');
  bool _isDelivery = true;
  String _selectedPromo = 'MEEPLE10';

  @override
  void initState() {
    super.initState();
    _priceCtrl = TextEditingController(
      text: widget.initialPricePerDay.toStringAsFixed(0),
    );
    _daysCtrl = TextEditingController(text: widget.initialDays.toString());
    _depositCtrl = TextEditingController(
      text: widget.initialDeposit.toStringAsFixed(0),
    );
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

  double get _rentalSubtotal {
    final price = double.tryParse(_priceCtrl.text) ?? 0;
    final days = int.tryParse(_daysCtrl.text) ?? 0;
    return price * days;
  }

  double get _shippingFee =>
      _isDelivery ? (double.tryParse(_shippingCtrl.text) ?? 0) : 0;

  double get _deposit => double.tryParse(_depositCtrl.text) ?? 0;

  double get _promoDiscount => double.tryParse(_promoCtrl.text) ?? 0;

  double get _total {
    final result = _rentalSubtotal + _deposit + _shippingFee - _promoDiscount;
    return result < 0 ? 0 : result;
  }

  void _applyPromoPreset(String code, double discount) {
    setState(() {
      _selectedPromo = code;
      _promoCtrl.text = discount.toStringAsFixed(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(title: const Text('Kalkulator Ongkir & Promo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF141E30), Color(0xFF2B4C7E)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Estimasi Pembayaran',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  currency.format(_total),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(color: Colors.white24, height: 22),
                _SummaryRow(
                  label: 'Biaya Sewa',
                  value: currency.format(_rentalSubtotal),
                ),
                _SummaryRow(
                  label: 'Ongkir (${_isDelivery ? "Kurir" : "Self-Pickup"})',
                  value: currency.format(_shippingFee),
                ),
                _SummaryRow(
                  label: 'Deposit Jaminan',
                  value: currency.format(_deposit),
                ),
                _SummaryRow(
                  label: 'Potongan Promo',
                  value: '- ${currency.format(_promoDiscount)}',
                  valueColor: Colors.greenAccent,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Sewa',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga / Hari',
                            prefixText: 'Rp ',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _daysCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Lama (Hari)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _depositCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Deposit Jaminan',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ongkos Kirim & Pengambilan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Antar via Kurir Toko'),
                    subtitle: const Text('Nonaktifkan jika Self-Pickup (Rp 0)'),
                    value: _isDelivery,
                    onChanged: (v) => setState(() => _isDelivery = v),
                  ),
                  if (_isDelivery) ...[
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('< 3 km (Rp 8rb)'),
                          onPressed: () {
                            _shippingCtrl.text = '8000';
                            setState(() {});
                          },
                        ),
                        ActionChip(
                          label: const Text('3-7 km (Rp 15rb)'),
                          onPressed: () {
                            _shippingCtrl.text = '15000';
                            setState(() {});
                          },
                        ),
                        ActionChip(
                          label: const Text('> 7 km (Rp 25rb)'),
                          onPressed: () {
                            _shippingCtrl.text = '25000';
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _shippingCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal Ongkir',
                        prefixText: 'Rp ',
                        prefixIcon: Icon(Icons.local_shipping_outlined),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Potongan Promo',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('MEEPLE10 (-10rb)'),
                        selected: _selectedPromo == 'MEEPLE10',
                        onSelected: (_) => _applyPromoPreset('MEEPLE10', 10000),
                      ),
                      ChoiceChip(
                        label: const Text('WEEKEND20 (-20rb)'),
                        selected: _selectedPromo == 'WEEKEND20',
                        onSelected: (_) => _applyPromoPreset('WEEKEND20', 20000),
                      ),
                      ChoiceChip(
                        label: const Text('GRATISONGKIR'),
                        selected: _selectedPromo == 'GRATISONGKIR',
                        onSelected: (_) =>
                            _applyPromoPreset('GRATISONGKIR', _shippingFee),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _promoCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal Potongan Promo',
                      prefixText: 'Rp ',
                      prefixIcon: Icon(Icons.discount_outlined),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {
                      _selectedPromo = 'CUSTOM';
                    }),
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
