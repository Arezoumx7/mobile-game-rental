import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/app_state_provider.dart';
import '../../weather_recommendation/presentation/weather_provider.dart';

class OwnerStoreLocationScreen extends ConsumerStatefulWidget {
  const OwnerStoreLocationScreen({super.key});

  @override
  ConsumerState<OwnerStoreLocationScreen> createState() =>
      _OwnerStoreLocationScreenState();
}

class _OwnerStoreLocationScreenState
    extends ConsumerState<OwnerStoreLocationScreen> {
  late LatLng _selectedPoint;

  @override
  void initState() {
    super.initState();
    final store = ref.read(storeConfigProvider);
    _selectedPoint = LatLng(store.latitude, store.longitude);
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeConfigProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Lokasi Toko (Map Pin)')),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _selectedPoint,
                initialZoom: 15.0,
                onTap: (_, point) => setState(() => _selectedPoint = point),
              ),
              children: [
                TileLayer(
                  urlTemplate: store.mapTileEndpoint,
                  userAgentPackageName: 'com.example.board_game_rental',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedPoint,
                      width: 48,
                      height: 48,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 42,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Koordinat Toko ${store.storeName}: '
                  '${_selectedPoint.latitude.toStringAsFixed(5)}, '
                  '${_selectedPoint.longitude.toStringAsFixed(5)}',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      ref.read(storeConfigProvider.notifier).updateLocation(
                            _selectedPoint.latitude,
                            _selectedPoint.longitude,
                          );
                      ref.read(activityLogProvider.notifier).addLog(
                            LogLevel.action,
                            'STORE_MAP',
                            'Lokasi toko diubah ke ${_selectedPoint.latitude.toStringAsFixed(4)}, ${_selectedPoint.longitude.toStringAsFixed(4)}',
                          );
                      ref.read(weatherProvider.notifier).fetchStoreWeather();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lokasi toko & cuaca berhasil diperbarui.'),
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Lokasi Toko'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
