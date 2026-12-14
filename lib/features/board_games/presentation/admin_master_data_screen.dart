import 'package:flutter/material.dart';

class AdminMasterDataScreen extends StatefulWidget {
  const AdminMasterDataScreen({super.key});

  @override
  State<AdminMasterDataScreen> createState() => _AdminMasterDataScreenState();
}

class _AdminMasterDataScreenState extends State<AdminMasterDataScreen> {
  final List<String> _categories = ['Strategy', 'Party', 'Family', 'Co-op'];
  double _commissionPercent = 10;
  double _maxMapRadiusKm = 15;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Master Data')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Kategori Board Game',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _categories
                .map((c) => Chip(label: Text(c)))
                .toList(),
          ),
          const Divider(height: 32),
          Text(
            'Persentase Komisi Aplikasi: ${_commissionPercent.toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _commissionPercent,
            min: 5,
            max: 25,
            divisions: 20,
            label: '${_commissionPercent.toStringAsFixed(0)}%',
            onChanged: (v) => setState(() => _commissionPercent = v),
          ),
          const SizedBox(height: 16),
          Text(
            'Radius Maksimal Peta: ${_maxMapRadiusKm.toStringAsFixed(0)} km',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _maxMapRadiusKm,
            min: 5,
            max: 50,
            divisions: 9,
            label: '${_maxMapRadiusKm.toStringAsFixed(0)} km',
            onChanged: (v) => setState(() => _maxMapRadiusKm = v),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Konfigurasi Master Data disimpan.'),
                ),
              );
            },
            icon: const Icon(Icons.save),
            label: const Text('Simpan Konfigurasi'),
          ),
        ],
      ),
    );
  }
}
