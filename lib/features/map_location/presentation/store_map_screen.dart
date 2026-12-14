import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/app_state_provider.dart';
import '../../weather_recommendation/presentation/weather_provider.dart';

class StoreMapScreen extends ConsumerWidget {
  const StoreMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeConfigProvider);
    final weather = ref.watch(weatherProvider);
    final storePoint = LatLng(store.latitude, store.longitude);

    return Scaffold(
      appBar: AppBar(title: const Text('Lokasi Toko & Cuaca')),
      body: Column(
        children: [
          SizedBox(
            height: 300,
            child: store.mapApiEnabled
                ? FlutterMap(
                    options: MapOptions(
                      initialCenter: storePoint,
                      initialZoom: 15.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: store.mapTileEndpoint,
                        userAgentPackageName: 'com.example.board_game_rental',
                      ),
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: storePoint,
                            radius: 55,
                            color: Colors.indigo.withValues(alpha: 0.15),
                            borderColor: Colors.indigo,
                            borderStrokeWidth: 2,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: storePoint,
                            width: 48,
                            height: 48,
                            child: const Icon(
                              Icons.storefront,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Text('Map API sedang dinonaktifkan oleh Admin'),
                    ),
                  ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF141E30),
                      child: Icon(Icons.storefront, color: Colors.amber),
                    ),
                    title: Text(
                      store.storeName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${store.address}\n'
                      'Jam Buka: ${store.openHours} • Status: ${store.isStoreOpen ? "Buka" : "Tutup"}\n'
                      'Koordinat: ${store.latitude.toStringAsFixed(4)}, ${store.longitude.toStringAsFixed(4)}',
                    ),
                    isThreeLine: true,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  color: weather.isRainy
                      ? Colors.indigo.shade50
                      : Colors.amber.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              weather.isRainy
                                  ? Icons.thunderstorm
                                  : Icons.wb_sunny,
                              size: 38,
                              color: weather.isRainy
                                  ? Colors.indigo
                                  : Colors.orange,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cuaca Daerah Toko',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  Text(
                                    '${weather.temperatureC.toStringAsFixed(1)}°C • ${weather.condition}',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Perbarui Cuaca Toko',
                              onPressed: weather.isLoading
                                  ? null
                                  : () => ref
                                      .read(weatherProvider.notifier)
                                      .fetchStoreWeather(),
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          weather.isRainy
                              ? 'Rekomendasi: Cuaca sekitar toko sedang hujan, gunakan kurir atau pilih game indoor.'
                              : 'Rekomendasi: Cuaca cerah di sekitar toko, nyaman untuk pickup langsung!',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sumber: ${weather.isLiveApi ? "Open-Meteo Live API" : "Fallback Lokal"}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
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
