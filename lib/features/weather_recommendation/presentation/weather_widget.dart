import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'weather_provider.dart';

class WeatherRecommendationCard extends ConsumerWidget {
  final VoidCallback? onTapIndoorGames;

  const WeatherRecommendationCard({
    super.key,
    this.onTapIndoorGames,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: weather.isRainy ? Colors.indigo.shade50 : Colors.amber.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  weather.isRainy ? Icons.thunderstorm : Icons.wb_sunny,
                  size: 40,
                  color: weather.isRainy ? Colors.indigo : Colors.orange,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${weather.temperatureC.toStringAsFixed(1)}°C • ${weather.condition}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lokasi: ${weather.locationName}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Perbarui Cuaca Toko',
                  onPressed: () =>
                      ref.read(weatherProvider.notifier).fetchStoreWeather(),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
        ),
        if (weather.isRainy) ...[
          const SizedBox(height: 8),
          Card(
            color: Colors.blue.shade700,
            child: ListTile(
              leading: const Icon(Icons.home_work, color: Colors.white),
              title: const Text(
                'Rekomendasi Cuaca Hujan',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'Cocok main "Indoor Party & Strategy Games" di rumah!',
                style: TextStyle(color: Colors.white70),
              ),
              trailing: const Icon(Icons.arrow_forward_ios,
                  color: Colors.white, size: 16),
              onTap: onTapIndoorGames,
            ),
          ),
        ],
      ],
    );
  }
}
