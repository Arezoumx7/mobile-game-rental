import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../auth/presentation/auth_provider.dart';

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
    final owner = ref.read(authProvider);
    _selectedPoint = LatLng(
      owner?.latitude ?? -7.9467,
      owner?.longitude ?? 112.6157,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Lokasi Toko (Map Pin)')),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _selectedPoint,
                initialZoom: 14.0,
                onTap: (_, point) => setState(() => _selectedPoint = point),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.board_game_rental',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedPoint,
                      width: 44,
                      height: 44,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 40,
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
                  'Koordinat Toko: ${_selectedPoint.latitude.toStringAsFixed(5)}, '
                  '${_selectedPoint.longitude.toStringAsFixed(5)}',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lokasi pickup toko berhasil disimpan.'),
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
