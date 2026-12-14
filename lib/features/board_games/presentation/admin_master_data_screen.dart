import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/app_state_provider.dart';
import '../../weather_recommendation/presentation/weather_provider.dart';

class AdminMasterDataScreen extends ConsumerStatefulWidget {
  const AdminMasterDataScreen({super.key});

  @override
  ConsumerState<AdminMasterDataScreen> createState() =>
      _AdminMasterDataScreenState();
}

class _AdminMasterDataScreenState extends ConsumerState<AdminMasterDataScreen> {
  late final TextEditingController _storeNameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _weatherEndpointCtrl;
  late final TextEditingController _mapEndpointCtrl;
  late final TextEditingController _lateFeeCtrl;
  late bool _weatherEnabled;
  late bool _mapEnabled;

  @override
  void initState() {
    super.initState();
    final cfg = ref.read(storeConfigProvider);
    _storeNameCtrl = TextEditingController(text: cfg.storeName);
    _addressCtrl = TextEditingController(text: cfg.address);
    _latCtrl = TextEditingController(text: cfg.latitude.toString());
    _lngCtrl = TextEditingController(text: cfg.longitude.toString());
    _weatherEndpointCtrl = TextEditingController(text: cfg.weatherApiEndpoint);
    _mapEndpointCtrl = TextEditingController(text: cfg.mapTileEndpoint);
    _lateFeeCtrl =
        TextEditingController(text: cfg.lateFeePerDay.toStringAsFixed(0));
    _weatherEnabled = cfg.weatherApiEnabled;
    _mapEnabled = cfg.mapApiEnabled;
  }

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _addressCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _weatherEndpointCtrl.dispose();
    _mapEndpointCtrl.dispose();
    _lateFeeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weather = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan API & Toko')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Konfigurasi API Peta & Cuaca',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Aktifkan API Cuaca (Open-Meteo)'),
            subtitle: Text(
              'Status: ${weather.isLiveApi ? "Live Connected" : "Fallback"} • ${weather.temperatureC.toStringAsFixed(1)}°C (${weather.condition})',
            ),
            value: _weatherEnabled,
            onChanged: (v) => setState(() => _weatherEnabled = v),
          ),
          SwitchListTile(
            title: const Text('Aktifkan API Peta (OpenStreetMap)'),
            subtitle: const Text('Menampilkan peta lokasi toko tunggal MeepleGo'),
            value: _mapEnabled,
            onChanged: (v) => setState(() => _mapEnabled = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _weatherEndpointCtrl,
            decoration: const InputDecoration(
              labelText: 'Endpoint Weather API',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _mapEndpointCtrl,
            decoration: const InputDecoration(
              labelText: 'Endpoint Map Tile URL',
              border: OutlineInputBorder(),
            ),
          ),
          const Divider(height: 28),
          Text(
            'Identitas & Koordinat Toko Tunggal',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _storeNameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Toko',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(
              labelText: 'Alamat Toko',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _latCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(
                    labelText: 'Latitude Toko',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _lngCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(
                    labelText: 'Longitude Toko',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _lateFeeCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Tarif Denda Keterlambatan / Hari (Rp)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              final lat = double.tryParse(_latCtrl.text);
              final lng = double.tryParse(_lngCtrl.text);
              ref.read(storeConfigProvider.notifier).updateApiSettings(
                    weatherApiEnabled: _weatherEnabled,
                    mapApiEnabled: _mapEnabled,
                    weatherApiEndpoint: _weatherEndpointCtrl.text.trim(),
                    mapTileEndpoint: _mapEndpointCtrl.text.trim(),
                    storeName: _storeNameCtrl.text.trim(),
                    address: _addressCtrl.text.trim(),
                    lateFeePerDay: double.tryParse(_lateFeeCtrl.text) ?? 15000,
                  );
              if (lat != null && lng != null) {
                ref.read(storeConfigProvider.notifier).updateLocation(lat, lng);
              }
              ref.read(activityLogProvider.notifier).addLog(
                    LogLevel.api,
                    'ADMIN_API',
                    'Konfigurasi API & koordinat toko diperbarui',
                  );
              ref.read(weatherProvider.notifier).fetchStoreWeather();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Konfigurasi API & Toko berhasil disimpan.'),
                ),
              );
            },
            icon: const Icon(Icons.save),
            label: const Text('Simpan & Sinkronkan API'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(weatherProvider.notifier).fetchStoreWeather();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test koneksi Weather API selesai. Cek Log Console.'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.cloud_sync),
            label: const Text('Test Koneksi Weather API Sekarang'),
          ),
        ],
      ),
    );
  }
}
