import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/mock_data_service.dart';
import '../../auth/presentation/auth_provider.dart';

class StoreMapScreen extends ConsumerWidget {
  const StoreMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authProvider);
    final owners = ref
        .watch(mockUsersProvider)
        .where((u) =>
            u.role == UserRole.owner &&
            u.latitude != null &&
            u.longitude != null)
        .toList();

    final userLat = currentUser?.latitude ?? -7.9553;
    final userLng = currentUser?.longitude ?? 112.6145;
    final userPoint = LatLng(userLat, userLng);
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Peta & Lokasi Toko Rental')),
      body: Column(
        children: [
          SizedBox(
            height: 280,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: userPoint,
                initialZoom: 13.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.board_game_rental',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: userPoint,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.person_pin_circle,
                        color: Colors.blue,
                        size: 38,
                      ),
                    ),
                    ...owners.map(
                      (owner) => Marker(
                        point: LatLng(owner.latitude!, owner.longitude!),
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.storefront,
                          color: Colors.red,
                          size: 34,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: owners.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final owner = owners[index];
                final meters = Geolocator.distanceBetween(
                  userLat,
                  userLng,
                  owner.latitude!,
                  owner.longitude!,
                );
                final km = meters / 1000;
                final estimatedShipping = (km * 3000).ceilToDouble();

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.storefront),
                    ),
                    title: Text(owner.storeName ?? owner.name),
                    subtitle: Text(
                      '${owner.address ?? "-"}\n'
                      'Jarak: ${km.toStringAsFixed(2)} km • '
                      'Ongkir: ${currency.format(estimatedShipping)} (atau Self-Pickup Rp 0)',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
